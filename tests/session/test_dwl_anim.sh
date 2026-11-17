#!/usr/bin/env bash
# tests/session/test_dwl_anim.sh — dwl's animations (src/dwl/dwl.patch, config.h; docs/design-system.md
# §11; the owner: "more movement, fluid like water, calm"): springs — a new window rises from well below
# its place, growing, and settles; a closed one sinks away; a workspace switch moves both
# workspaces on one strip, a lacquer rail between them, a wave through the windows; every popup
# (panels' menus, warm windows, "float" ones) unrolls and rolls up behind its rod — every frame the screen
# shows, drawn for the moment that frame reaches the screen, never a full-screen window, never one
# not yet drawn at its size; tearing flips only with FreeSync on.
# The dissolve: each frame the picture composed by wlroots' render pass into a buffer of its own,
# the cells not there yet cleared by one quad of a GLES 2 shader in the same pass, the scene
# showing that buffer while the window itself stays where it is at opacity 0 (pointer, keys and
# frame callbacks go on). What a headless dwl showed (frames recorded through an open, a switch
# and a close: every cell 3 × 3 on the screen's grid, rank 0 first at (0,0), rank 1 at (2,2);
# 250 µs a frame at most with two windows dissolving; rounds under ASan clean), kept here as the
# code that does it.
. "$(dirname "$0")/../lib/harness.sh"

P=$REPO/src/dwl/dwl.patch CH=$REPO/src/dwl/config.h
added() { sed -n "/^+$1(/,/^+}/p" "$P"; }

case_ "config.h and config.def.h: on, opening 300 ms and closing 220 (mozaiku), a move 360 with no wave (heya), the lock leaving 420; no switch, no hop's rise or sink"
for c in "$(cat "$CH")" "$(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//')"; do
  grep -q '^static const int animations *= 1;' <<<"$c" && grep -q "^static const unsigned int anim_open_ms *= 300;" <<<"$c" \
    && grep -q "^static const unsigned int anim_close_ms *= 220;" <<<"$c" && grep -q "^static const unsigned int anim_tag_ms *= 360;" <<<"$c" \
    && grep -q '^static const unsigned int anim_unlock_ms *= 900;' <<<"$c" && grep -q "^static const unsigned int anim_tag_wave *= 0;" <<<"$c" \
    && ! grep -q 'anim_hop\|anim_fall\|anim_motion\|anim_tag_motion\|anim_scroll_motion\|anim_rise\|anim_drift\|anim_tag_each_ms\|anim_tag_back' <<<"$c" && _ok || _no "animations, anim_*_ms, no switch"
done

case_ "driven by the screen's frames: each frame drawn for the moment it reaches the screen (the last one shown + the refresh: presentmon), the next asked only while one runs (no timer)"
grep -q '^+			animframe(m, at, held);' "$P" && grep -q 'm->shown_ms + m->refresh_ms \* ceil(' "$P" \
  && grep -q '^+	LISTEN(&wlr_output->events.present, &m->present, presentmon);' "$P" && grep -q 'm->refresh_ms = ev->refresh / 1e6;' "$P" \
  && grep -q '^+	if (left)$' <(added animframe) && ! grep -q 'animtick\|animtimer' "$P" \
  && _ok || _no "animations not frame-driven"

case_ "a new window hops in only once it has drawn itself at its size (showclient from the commit that acks it)"
grep -q '^+		showclient(c, 1);' "$P" && grep -q '^+	showclient(data, 0);' "$P" \
  && grep -q '^+		animstart(c, AnimOpen, 0);' <(added showclient) && _ok || _no "open animation not tied to the acked first frame"

case_ "opening: the window stays at its place (a relayout mid-animation is followed) and shows its mosaic of the moment, coarse to fine, over anim_open_ms"
f=$(added applyframe)
! grep -q 'hoppos\|alpha\|clientfade\|fadeease' <<<"$f" \
  && ! grep -q '^+.*\(clientfade\|fadeease\|c->faded\|hoppos\|hopscale\|hopalpha\)' "$P" && ! grep -q 'h \* e' <<<"$f" \
  && grep -q '^+	applyframe(c);$' <(sed -n '/^ resize(Client \*c/,/^ }/p;/^+resize(/,/^+}/p' "$P"; grep -A2 'the scene: the window at its place' "$P") \
  && grep -q 'mozaikushow(&c->dis, pass, 0, 0, w, h, c->animp);' <(added clientdissolve) \
  && _ok || _no "applyframe: not a mosaic"

case_ "the cells (a notice, the level display, the lock): a smoothstep (gentle at both ends, every one of the sixteen steps seen), shown = 16 × s(p) in, 16 − that out"
grep -q 'return p \* p \* (3 - 2 \* p);' <(added cellease) \
  && grep -q 'moncell(l->mon), 16.0 \* cellease(p));' <(added layerdissolve) \
  && grep -q 'moncell(g->mon), 16.0 \* (1.0 - cellease(t)));' <(added ghostapply) && _ok || _no "the curve"

case_ "the punch: one quad of a GLES 2 shader inside the pass — a cell's rank 4·m(low bits) + m(next bits), m = [[0 2] [3 1]] (build-masters.py's Bayer matrix), cells of moncell px on the screen's grid (origin = the buffer's corner on the screen), cleared to nothing where the rank is not yet reached"
f=$(sed -n '/^+punchinit(void)$/,/^+}/p' "$P")
grep -q 'float m(vec2 a) { return mod(2.0 \* a.x + 3.0 \* a.y, 4.0); }' <<<"$f" \
  && grep -q 'vec2 c = floor((gl_FragCoord.xy + origin) / cell);' <<<"$f" \
  && grep -q 'float rank = 4.0 \* m(mod(c, 2.0)) + m(mod(floor(c / 2.0), 2.0));' <<<"$f" \
  && grep -q 'float there = clamp(shown - rank, 0.0, 1.0);' <<<"$f" && grep -q 'if (there >= 1.0) discard;' <<<"$f" \
  && grep -q 'gl_FragColor = vec4(0.0, 0.0, 0.0, there);' <<<"$f" && grep -q 'glBlendFunc(GL_ZERO, GL_SRC_ALPHA);' <(added dissolveshow) \
  && grep -q 'glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);' <(added dissolveshow) \
  && grep -q 'glDisable(GL_BLEND);' <(added dissolveshow) && grep -q 'glDisableVertexAttribArray(punchpos);' <(added dissolveshow) \
  && grep -q 'wlr_render_pass_submit(pass);' <(added dissolveshow) \
  && grep -q 'wlr_scene_buffer_set_buffer_with_damage(d->node, d->buf, NULL);' <(added dissolveshow) \
  && grep -q 'while (m && (640 \* k < m->m.width || 360 \* k < m->m.height))' <(added moncell) \
  && _ok || _no "the punch"
# the matrix the shader computes is build-masters.py's, cell for cell
python3 - "$REPO/tools/build-masters.py" <<'EOF' && _ok || _no "the shader's ranks are not the wallpapers' Bayer matrix"
import re, sys
src = open(sys.argv[1]).read()
B = eval(re.search(r"BAYER = np\.array\((\[\[.*?\]\])\)", src).group(1))
m = lambda x, y: (2 * x + 3 * y) % 4
for y in range(4):
    for x in range(4):
        assert 4 * m(x % 2, y % 2) + m((x // 2) % 2, (y // 2) % 2) == B[y][x], (x, y)
EOF

case_ "the picture composed as the scene draws it: each surface from its own texture (the client buffer's), its part, size and turn, at its own opacity (the alpha-modifier's, never the hiding 0); the frame's pieces in their colours"
f=$(added dissolvepart)
grep -q 'wlr_client_buffer_get(b->buffer)' <<<"$f" && grep -q '.src_box = b->src_box, .dst_box = { x, y, w, h },' <<<"$f" \
  && grep -q '.transform = b->transform, .filter_mode = b->filter_mode,' <<<"$f" && grep -q 'WLR_RENDER_BLEND_MODE_PREMULTIPLIED' <<<"$f" \
  && grep -q 'wlr_alpha_modifier_v1_get_surface_state(ss->surface)' <(sed -n '/^+bufalpha(/,/^+}/p' "$P") \
  && grep -q 'wlr_scene_node_for_each_buffer(&c->scene_surface->node, dissolvesurface, pass);' <(added clientdissolve) \
  && grep -q 'c->border\[j\]->color);' <(added clientdissolve) && _ok || _no "the composition"

case_ "the window itself stays where it is, out of sight: its surfaces at opacity 0 (hidden again every frame: its own commits set them back), its frame's pieces off; back as they were when the dissolve ends"
f=$(added clienthide)
grep -q 'wlr_scene_node_for_each_buffer(&c->scene_surface->node, fadebuffer, &a);' <<<"$f" \
  && grep -q 'wlr_scene_node_set_enabled(&c->border\[i\]->node, !hide);' <<<"$f" \
  && grep -q 'clienthide(c, 1);' <(added clientdissolve) && grep -q 'clienthide(c, 0);' <(added animdrop) \
  && grep -q 'animdrop(c);' <(added animstop) && _ok || _no "clienthide"

case_ "the dissolve's buffer: ARGB8888, linear, from dwl's own allocator, made anew when the window changes size, dropped at the end (and with the renderer on a GPU reset); GLES 2 only (dissolveok), dwl linked with glesv2"
f=$(added dissolvebegin; added dissolvebuffer)
grep -q 'uint64_t linear = DRM_FORMAT_MOD_LINEAR;' <<<"$f" && grep -q '.format = DRM_FORMAT_ARGB8888' <<<"$f" \
  && grep -q 'wlr_allocator_create_buffer(alloc, w, h, &fmt)' <<<"$f" && grep -q 'd->node->point_accepts_input = ghostinput;' <<<"$f" \
  && grep -q 'wlr_buffer_drop(d->buf);' <(added dissolveend) && grep -q 'wlr_buffer_drop(d->mos);' <(added dissolveend) && grep -q 'return drw && wlr_renderer_is_gles2(drw);' <(added dissolveok) \
  && grep -q 'animations && dissolveok() && !locked' <(added animok) \
  && grep -q '^+	punchprog = washprog = 0;$' "$P" \
  && grep -q '"XLIBS=xcb xcb-icccm pixman-1 glesv2"' "$REPO/lib/manifest.sh" && grep -q 'XLIBS="xcb xcb-icccm pixman-1 glesv2"' "$REPO/tools/hl-dwl.sh" \
  && _ok || _no "the buffer's life"

case_ "a workspace move: both on one strip, the screen long, wall to wall, the old windows out and the new in over anim_tag_ms at one speed; all of the strip one body: a switch during a move goes on from where each stands, at the strip's speed, by the same way"
f=$(added applyframe)
grep -q 'dx = tagdx(c);' <<<"$f" \
  && grep -q 'return x1 + (x0 - x1) \* (1.0 - p);' <(sed -n '/^+tagat(int x0, int x1, double v, double p)$/,/^+}/p' "$P") \
  && grep -q 'anim_tag_wave \* 0.5 \* (in + (dir > 0 ? n : 1.0 - n));' <(sed -n '/^+tagwave(Client \*c, int dir, int in)$/,/^+}/p' "$P") \
  && grep -q 'return m->m.width;' <(sed -n '/^+stripw(Monitor \*m)$/,/^+}/p' "$P") \
  && grep -q ': kind == AnimSlide ? anim_slide_ms : anim_tag_ms;' "$P" \
  && grep -q 'tagmove(c, after ? AnimIn : AnimOut, x, after ? 0 : (int)lround((double)(x + m->stripd) / w) \* w,' "$P" \
  && grep -q 'm->stripx0 = (int)lround(X) + dir \* stripw(m);' <(sed -n '/^+stripstart(Monitor \*m, int dir, uint32_t was)$/,/^+}/p' "$P") \
  && ! grep -q 'animturn\|animrev\|anim_drift\|Rail\|railstart\|railplace\|TAGRAIL\|TAGCUT' "$P" \
  && _ok || _no "the strip"

case_ "layer surfaces by namespace (config.h layeranims; v9-spec 8, S162: one motion, the scroll): the panels' menus, dialogs and notices unroll over 200 ms and roll up over 130 (a menu mounted), the level display at once both ways, the saver out 180; any other at once (config.def.h: dwl's own table as the patch leaves it)"
c=$(cat "$CH")
grep -Eq '^	\{ "kawa-panel", +200, +130, +1, +1 \},' <<<"$c" && grep -Eq '^	\{ "kawa-dialog", +200, +130, +1, +0 \},' <<<"$c" \
  && grep -Eq '^	\{ "notifications", +200, +130, +1, +0 \},' <<<"$c" && grep -Eq '^	\{ "kawa-saver", +0, +900, +0, +0 \},' <<<"$c" \
  && _ok || _no "layeranims"
lacks "$(sed -n '/^static const LayerAnim layeranims/,/^};/p' "$CH")" '"kawa-level"' "the level display: no entry — at once, in and out (nothing dissolves)"
lacks "$(sed -n '/^static const LayerAnim layeranims/,/^};/p' "$CH")" '"kawa-dim"' "no dim layer (the power menu dims nothing: v9-spec 4)"
c=$(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//')
grep -Eq '^	\{ "kawa-panel", +300, +240, +1, +1 \},' <<<"$c" && grep -Eq '^	\{ "kawa-dialog", +300, +240, +1, +0 \},' <<<"$c" && _ok || _no "config.def.h's layeranims"
case_ "no opacity ramp anywhere in the patch's animations: the rods take no fade term"
! grep -q 'smooth(.*/ 0\.22)' "$P" && _ok || _no "a fade term (/ 0.22) is back"
case_ "a scroll's two rods and silk edges lead every unroll and roll-up, the panels' and the warm windows', at full strength from the first frame to the last (no fade, S162), gone with it"
grep -q 'scrollrods(&c->dis, c->scene, 0, 0, w, c->geom.height, scrollopen(c->animp),' <(added applyframe) \
  && grep -q 'scrollrods(&g->dis, g->tree, 0, 0, g->w, g->h, scrollshut(t), 1.0);' <(added ghostapply) \
  && grep -q 'scrollrods(&l->dis, l->scene->node.parent, k.box.x, k.box.y, k.box.width - 1, k.box.height - 2,' <(added layerdissolve) \
  && ! grep -q 'rodshow\|rollside' "$P" \
  && grep -q 'wlr_scene_node_destroy(&d->rod\[i\]->node);' <(added dissolveend) && _ok || _no "the rods"
grep -q 'wlr_scene_node_set_enabled(&c->scene_surface->node, 0);' <(added applyframe) && _ok || _no "empty clip not handled"

case_ "a closed window's ghost goes in its mosaic the other way over anim_close_ms, its parts kept out of sight in a box of their own"
f=$(added ghostapply)
grep -q 'mozaikushow(&g->dis, pass, g->box.x, g->box.y, g->box.width, g->box.height, 1.0 - t);' <<<"$f" \
  && grep -q 'dissolvepart(pass, g->parts\[i\].node, g->parts\[i\].node->x - g->box.x,' <<<"$f" \
  && grep -q '^+	g->ms = anim_close_ms, g->fall = 1;' "$P" && grep -q '^+		if ((now - g->t0) >= g->ms) {' "$P" \
  && ! grep -q 'fallpos\|fallscale\|fallalpha\|g->alpha' "$P" \
  && grep -q 'wlr_scene_node_set_enabled(node, 0);' <(sed -n '/^+ghostadd(/,/^+}/p' "$P") \
  && grep -q '^+	float color\[4\];' "$P" && grep -q '^+	int x, y; ' "$P" && _ok || _no "ghostapply / GhostPart / Ghost"
case_ "a closed window leaves a ghost of its own buffers that never takes the pointer, freed (its dissolve with it) with its monitor and at exit"
grep -q 'wlr_scene_buffer_create(g->tree, b->buffer)' "$P" && grep -q 'n->point_accepts_input = ghostinput;' "$P" \
  && grep -q '^+		if (g->mon == m)$' "$P" && grep -A1 '^+	wl_list_for_each_safe(g, gtmp, &ghosts, link)$' "$P" | grep -q 'ghostfree(g);' \
  && grep -q 'dissolveend(&g->dis);' <(added ghostfree) && _ok || _no "ghost lifecycle"

case_ "the ghost stays above the window that takes the focus after it"
grep -q '^+		wl_list_for_each_reverse(g, &ghosts, link)' "$P" && _ok || _no "a focused neighbour is raised over the ghost"

case_ "the switch: out to one side and in from the other, focus and layout at once; a window drifting out is not under the pointer"
v=$(sed -n '/^[ +]view(const Arg \*arg)$/,/^[ +]}$/p' "$P")
grep -q 'animstart(c, AnimOut, dir);' <<<"$v" && grep -q 'animstart(c, AnimIn, dir);' <<<"$v" \
  && grep -q '__builtin_ctz(now) > __builtin_ctz(was)' <<<"$v" && grep -q '(\*pc)->anim == AnimOut' "$P" \
  && _ok || _no "view() slide"

case_ "tearing (async) flips only while FreeSync is on for the screen (vrr 1)"
grep -q '^+	if (m->vrr == 1 && (c = focustop(m)) && c->isfullscreen && client_surface(c)$' "$P" && _ok || _no "async flips without FreeSync"
case_ "never a full-screen window, a warm one, an unmanaged one, or under the lock"
grep -q '!locked && c && c->mon && !c->isfullscreen' <(added animok) && grep -q '!iswarm(c) && !client_is_unmanaged(c)' <(added animok) \
  && grep -q 'if (c->mon == m && c->isfullscreen && (c->tags & (was | now)))' "$P" && _ok || _no "an exclusion is missing"

case_ "an animation waits while its monitor is held for a window to draw its new size (its clock moved on: nothing lost to an unshown frame)"
grep -q '^+		held = pending && m->holding && !m->holdover;' "$P" && [[ $(grep -c 't0 += now - .*last;' <(added animframe)) == 3 ]] \
  && ! sed -n '/if (held)/,/continue;/p' <(added animframe) | grep -q 'left = 1' \
  && _ok || _no "animframe ignores holdmon, or asks for frames while held (a held screen answering its own frames: dwl ran out of memory)"

case_ "after the unlock the pointer's surface and image are found once the lock has left the scene (no busy cursor left behind)"
d=$(grep -A9 '^ 	wlr_scene_node_destroy(&lock->scene->node);$' "$P")
grep -q '^-	motionnotify(0, NULL, 0, 0, 0, 0);$' <(grep -B12 '^ 	wlr_scene_node_destroy(&lock->scene->node);$' "$P") \
  && grep -q '^+	if (unlock)$' <<<"$d" && grep -q '^+		motionnotify(0, NULL, 0, 0, 0, 0);$' <<<"$d" \
  && _ok || _no "destroylock asks for the pointer before the lock is gone"

# ── beside the animations, in the same patch: full screen and X11 windows ──
case_ "focustop: a visible full-screen window first (a window it hides never takes the keys on a return to its workspace), else the latest focused one shown"
f=$(sed -n '/^ focustop(Monitor \*m)$/,/^ }$/p' "$P")
grep -q '^+		if (c->isfullscreen || (!top && ispopup(c)))$' <<<"$f" && grep -q '^+		if (!top)$' <<<"$f" && grep -q '^+			continue;$' <<<"$f" \
  && _ok || _no "focustop does not prefer the full-screen window"
case_ "arrange: an X11 window shown again is told it is not minimised (a Wine game black on returning to its workspace)"
grep -q '^+			if (VISIBLEON(c, m) && client_is_x11(c) && !client_is_unmanaged(c)$' "$P" \
  && grep -q '^+				wlr_xwayland_surface_set_minimized(c->surface.xwayland, 0);$' "$P" && _ok || _no "arrange leaves it minimised"

case_ "Super+Q on a warm window (notes, the clipboard, the system menu) puts it away, its page saved — never ends it mid-line"
k=$(sed -n '/^[ +]killclient(const Arg \*arg)$/,/^[ +]}$/p' "$P")
grep -q 'if (sel && iswarm(sel))' <<<"$k" && grep -q 'warmhide(sel, 1);' <<<"$k" && _ok || _no "killclient closes a warm window"
case_ "windows 8 px from the screen's edges and from the bar's lower hairline (outergappx: their edges on the bar's outer tiles' hairlines, x 8 and 1911; their tops on y 44), 8 apart (gappx)"
grep -q '^static const unsigned int outergappx *= 8;' "$CH" && grep -q '^static const unsigned int gappx *= 8;' "$CH" \
  && grep -q 'int n = 0, gap = (int)outergappx;' "$P" && _ok || _no "the edge gap"

case_ "unlocked: the lock screen rolls up off the desktop, a hanging scroll (design v9: anim_unlock_ms 900, a ghost of each screen's lock over it all, its picture never moved or faded, cut at a 12-row lacquer rod with gold ends that rises to the top); locking: the same scroll comes down over the desktop once the lock has drawn itself, the lock and its ground out of sight until it is down — never over a desktop locked already"
grep -q '^static const unsigned int anim_unlock_ms   = 900;' "$REPO/src/dwl/config.h" && grep -q '^+	if (animations && dissolveok()) {$' "$P" \
  && _ok || _no "anim_unlock_ms"
f=$(added ghostrollup)
grep -q 'g->tree = wlr_scene_tree_create(parent);' <<<"$f" && grep -q 'g->rollup = mounted >= 2 ? mounted + 1 :' <<<"$f" \
  && grep -q '^+				ghostrollup(m, m->lock_surface->surface->data, layers\[LyrBlock\],$' "$P" \
  && grep -q '^+						anim_unlock_ms, 1.0, 2);$' "$P" && _ok || _no "ghostrollup for the lock"
f=$(added lockroll)
grep -q '^#define LOCK_ROD 12$' <(sed 's/^+//' "$P") && grep -q 'int foot = (int)lround((h + LOCK_ROD) \* open) - LOCK_ROD, top = foot < 0 ? 0 : foot > h ? h : foot, i, y;' <<<"$f" \
  && grep -q 'static const int rows\[6\] = { 1, 2, 4, 2, 2, 1 };' <<<"$f" && grep -q '{ 63 / 255.f, 11 / 255.f, 0 }' <<<"$f" \
  && grep -q 'static const float gold\[3\] = { 226 / 255.f, 181 / 255.f, 64 / 255.f };' <<<"$f" \
  && grep -q 'rodpart(&g->dis, g->tree, 7, 0, x + w - 8, g->box.y + foot + 1, 8, LOCK_ROD - 2, gold, 1.0);' <<<"$f" \
  && grep -q 'lockroll(g, g->rollup == 4 ? smooth(t) : 1.0 - smooth(t));' "$P" && _ok || _no "the lock's rod: 12 rows in the spec's inks, an 8 x 10 gold block at each end"
grep -q '^+		m->lockroll = !locked && animations && dissolveok() && !saverup(m);' "$P" \
  && grep -q '^+			if (m->lockroll && m->lock_surface->surface->data)$' "$P" && grep -q '^+						anim_unlock_ms, 1.0, 3);$' "$P" \
  && grep -q '^+	if (g->rollup == 4 && cur_lock) {' "$P" && grep -q '^+	if (g->rollup == 4 && locked) {' "$P" && _ok || _no "the scroll coming down on locking"
grep -q '^+		m->lockhold = 1, m->lockroll = 0;' "$P" && grep -q '&& !saverup(m);' "$P" && _ok || _no "never over a locked desktop, nor under the saver"
case_ "the screensaver leaves as the lock's scroll (design v9): rolled up off the desktop over 900 ms; over the lock — the same picture, awake — at once"
grep -Pzq '\+		if \(l->saver\) \{\n(\+.*\n){2}\+			if \(!locked\)\n\+				ghostrollup\(l->mon, l->scene, l->scene->node.parent, l->la->out_ms, 1.0, 2\);' "$P" && _ok || _no "the saver's leaving"
case_ "the screensaver over the lock: its own scene layer above the lock's, for the user's own kawa-saver alone (/proc/PID/exe); the lock holds no frame under it; a saver that does not go is taken off within SAVER_GUARD_MS"
grep -q '^+	LyrIMPopup, LyrWash, LyrWashOver, LyrBlock, LyrSaver, NUM_LAYERS }; ' "$P" && _ok || _no "LyrSaver above LyrBlock"
f=$(added issaver)
grep -q 'strcmp(ls->namespace, "kawa-saver")' <<<"$f" && grep -q 'snprintf(link, sizeof(link), "/proc/%d/exe", (int)pid);' <<<"$f" \
  && grep -q 'return b && !strcmp(b + 1, "kawa-saver");' <<<"$f" && grep -q 'if (uid != getuid())' <<<"$f" && _ok || _no "issaver"
grep -q '^+		if (saverup(m))$' "$P" && grep -q '^+#define SAVER_GUARD_MS 1500$' "$P" && (($(grep -c '^+[[:space:]]*saverinput(.*);' "$P") == 4)) && _ok || _no "lockhold, guard, input"
case_ "after a long time away (the screens dark): the first input lights them at once, gives the keyboard back to the saver before the key is sent (lighting them sent it to the lock), and the guard waits for the screen to come back"
grep -q '^+	woke = saverwake();$' "$P" && grep -Pzq '\+	if \(woke\)\n\+		saverkeys\(\);' "$P" && grep -q '^+#define SAVER_WAKE_MS 4000$' "$P" \
  && grep -q 'SAVER_GUARD_MS + (woke ? SAVER_WAKE_MS : 0)' "$P" && _ok || _no "wake, keys back, longer guard"
case_ "a warm window (Super+U, N, V) shown unrolls from its top edge over anim_unroll_ms — its rod (the frame's foot: bottom hairline and shadow) travelling down, the picture cut above it (drawnheight, framelayout) — and one its key started unrolls as it maps"
grep -q '^static const unsigned int anim_unroll_ms   = 200;' "$CH" && grep -q '^static const unsigned int anim_rollup_ms   = 130;' "$CH" \
  && grep -q 'return (int)lround(c->geom.height \* e);' <(added drawnheight) \
  && grep -q 'int w = c->geom.width, h = drawnheight(c), o = c->bw ? 1 : 0, j, dx = 0, dy = 0;' <(added applyframe) \
  && grep -q 'framelayout(w, h, o, r);' <(added applyframe) \
  && grep -q 'animstart(c, AnimUnroll, 0);' <(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P") \
  && grep -q 'animstart(c, AnimUnroll, 0);   /\* (a warm window its key started, a popup: it unrolls) \*/' <(added showclient) \
  && grep -q 'return animations && !locked && c && c->mon;' <(added warmanimok) && _ok || _no "the unroll"
case_ "put away: a ghost of it rolls up into its top edge over anim_rollup_ms — its picture frozen as it stood (composed once: whatever the window draws once away is never seen), its frame laid out where the scroll ends; from as far as it had unrolled; shown again meanwhile: it unrolls from there"
f=$(added warmhide)
grep -q 'ghostscroll(c, f);' <<<"$f" && grep -q 'wlr_scene_node_set_enabled(&c->scene->node, 0);' <<<"$f" && grep -q 'animdrop(c);' <<<"$f" \
  && grep -q 'dissolveshow(&g->dis, pass, 0, 0, 1, 16.0);' <(added ghostscroll) && grep -q 'g->ms = anim_rollup_ms;' <(added ghostscroll) \
  && grep -q 'g->t0 = g->last = nowms() - scrollshutat(f) \* g->ms;' <(added ghostscroll) \
  && grep -q 'int hv = (int)lround(g->h \* scrollshut(t)), ih = MAX(hv - 2 \* g->o, 0);' <(added ghostapply) \
  && grep -q 'wlr_scene_buffer_set_source_box(g->dis.node, &(struct wlr_fbox){ ix, 0, iw, ih });' <(added ghostapply) \
  && grep -q 'f = c->rolling ? ghostopen(c->rolling) : 0;' "$P" && grep -q 'g->of->rolling = NULL;' <(added ghostfree) \
  && _ok || _no "the roll-up"
lacks "$(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P")" "ghostclient" "shown: never a ghost"
case_ "popups (warm windows, \"float\" ones) in their own scene layer above any full-screen window — Super+V over a film (bug 9); a floating layout leaves them there"
grep -q '^+enum { LyrBg, LyrBottom, LyrTile, LyrFloat, LyrTop, LyrFS, LyrPopup, LyrUnmanaged, LyrOverlay,$' "$P" \
  && grep -q 'return c->isfullscreen ? LyrFS : ispopup(c) ? LyrPopup : c->isfloating ? LyrFloat : LyrTile;' <(added clientlayer) \
  && grep -q '|| c->scene->node.parent == layers\[LyrPopup\])' "$P" \
  && grep -q 'wlr_scene_node_reparent(&c->scene->node, layers\[clientlayer(c)\]);' "$P" && _ok || _no "the popup layer"
case_ "the wash (a theme switch, a new wallpaper — kawa-wash): config.h 700 ms, a cover never told to go goes after 3 s"
grep -q '^static const unsigned int anim_wash_ms *= 700;' "$CH" && grep -q '^static const unsigned int anim_wash_hold_ms *= 3000;' "$CH" \
  && _ok || _no "anim_wash_ms, anim_wash_hold_ms"
case_ "the wash's cover: each screen composed once, as the scene draws it, up to its own layer (LyrWash: over the desktop, under the drag icon, the lock and the saver) — what was going away lifted above it first (ghostlift) — then \"covered\" into the caller's fifo"
grep -q '^+	LyrIMPopup, LyrWash, LyrWashOver, LyrBlock, LyrSaver, NUM_LAYERS }; ' "$P" \
  && grep -q 'if (node == &layers\[LyrWash\]->node)' <(added washcover) && grep -q 'washwalk(pass, node, -m->m.x, -m->m.y);' <(added washcover) \
  && grep -q 'wlr_scene_node_reparent(&g->tree->node, layers\[LyrWashOver\]);' <(added ghostlift) \
  && [[ $(grep -n 'w->on = 1;' <(added washcover) | cut -d: -f1) -lt $(grep -n 'ghostlift(g);' <(added washcover) | cut -d: -f1) ]] \
  && grep -q 'wlr_scene_buffer_set_buffer(w->dis.node, w->snap);' <(added washcover) \
  && grep -q '!animations || !dissolveok() || locked || !m->wlr_output->enabled || m->asleep' <(added washcover) \
  && _ok || _no "the cover"
w=$(sed -n '/^+washreply(/,/^+}/p' "$P")
has "$w" 'strncmp(path, run, n) || path[n] != '"'"'/'"'"' || strstr(path, "/../")' "the answer only into the runtime folder"
has "$w" 'O_WRONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW' "never blocking on a fifo no one reads"
has "$w" 'S_ISFIFO(st.st_mode) && st.st_uid == getuid()' "a fifo of this user's"
case_ "the iris: each cell's moment is its distance from the sun/moon's place (art pixel 226, 62 of 320 x 180) over the farthest corner's, 16 bits a cell (moncell); one quad of a GLES 2 shader — cleared once its moment is past (a hard edge on the cell grid, no rim, no ink), the old picture elsewhere; smootherstep over anim_wash_ms, each frame drawn for its refresh"
has "$(added washnoise)" 'n[(size_t)y * gw + x] = MIN(sqrtf(ex * ex + ey * ey) / rmax, 0.9999f);' "the distance from the sun, normalised"
has "$(added washnoise)" 'float sx = (226.5f / 320.0f) * gw * cell, sy = (62.5f / 180.0f) * gh * cell, rmax = 0;' "the sun's place"
has "$(added washcover)" 'px[i] = 0xff000000u | (v & 0xff) << 8 | v >> 8;'
has "$(added washcover)" 'wlr_texture_from_pixels(drw, DRM_FORMAT_ABGR8888,'
f=$(sed -n '/^+washinit(/,/^+}/p' "$P")
has "$f" 'if (v >= p + rim) discard;'; has "$f" 'gl_FragColor = vec4(0.0);'
has "$(added washframe)" 't = t * t * t * (t * (t * 6 - 15) + 10);' "smootherstep"
has "$(added washframe)" 'p = (float)(t * (1.0 + 2 * WASH_RIM) - WASH_RIM);'
has "$(added animframe)" 'left |= washframe(m, now, held);' "driven by the screen's frames, held with the rest"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" 'if (!strcmp(key, "ink")) {' "the ink from dwl.colors"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" '"kanagu_rivet"' "the kanagu brass from dwl.colors"
for t in dark light; do grep -q '^kanagu_rivet [0-9a-f]\{6\}$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors" && _ok || _no "$t: no kanagu in dwl.colors"; done
for t in dark light; do grep -q '^ink [0-9a-f]\{6\}ff$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors" && _ok || _no "$t: no ink in dwl.colors"; done
case_ "a window's hairline is opaque in both themes: seen through, it took the wallpaper's tone under it and no two windows' borders were alike (S114.7, measured: 128 117 95 over one part of the wallpaper, 153 141 120 over another)"
for t in dark light; do grep -q '^border [0-9a-f]\{6\}ff$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors" && _ok || _no "$t: the border is seen through: $(grep '^border' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")"; done
grep -q '^#define HAIR  *0x[0-9a-f]\{6\}ff ' "$REPO/src/dwl/config.h" && _ok || _no "config.h: HAIR is seen through"
case_ "dwl.colors: a value of hex digits only — %x alone took \"0x12ab\", \"-12345\", \"12zz56\" as some other colour (s60f7)"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" '|| val[strspn(val, "0123456789abcdefABCDEF")] || sscanf(val, "%x", &hex) != 1)' "the digits checked before %x"
case_ "vrr: the file removed is the default (games) again, not the last word read (s60f7)"
has "$(sed -n '/^+updatevrr(/,/^+}/p' "$P")" $'if (stat(path, &st) != 0) {           /* (gone: the default again, not the last word read) */\n+\t\tmode = 1;' "a gone file resets the mode"
case_ "the pointer takes a theme switch's new pointer as the ink reaches it (washcursor), or as the wash ends; none waits without a wash"
has "$(sed -n '/^+reloadcursors(/,/^+}/p' "$P")" 'if (washing())' "under a wash: it waits"
grep -A2 'if (washcursor && cursor->x >= m->m.x' <(added washframe) | grep -q 'w->noise\[(size_t)cy \* w->gw + cx\] < p' <(added washframe) && _ok || _no "the ink at the pointer"
has "$(added washend)" 'if (washcursor && !washing()) {'
case_ "the fifo: \"wash cover PATH\", \"wash go\", \"wash drop\"; locking drops it; a GPU reset and a monitor going end it"
has "$(sed -n '/^+warmcmd(/,/^+}/p' "$P")" 'washcmd(line + 5);'
case_ "a window comes and goes in a mosaic (his pick a-5 mozaiku): big pixels sampled and shown at a whole number, the others gone with their code"
c=$(added mozaikushow)
has "$c" '.filter_mode = WLR_SCALE_FILTER_NEAREST'; has "$c" '(double)w / k, (double)h / k'; has "$c" 'wlr_scene_buffer_set_dest_size(d->node, w, h);'
has "$(added cropshow)" 'wlr_scene_buffer_set_dest_size(d->node, cw, ch);'
! grep -q 'Motion[A-Z]\|shojishow\|madoshow\|kushishow\|monshow\|gameshow\|combprog\|combinit' "$P" && _ok || _no "a switch or a motion not picked left in the patch"

case_ "a workspace moves like a dungeon's next room (his pick b-4 heya): one speed, wall to wall, in whole cells, no rail; the others gone with their code"
has "$(added tagat)" 'return x1 + (x0 - x1) * (1.0 - p);'
has "$(added tagsnap)" 'return (int)lround(x / cell) * cell;'
! grep -q 'Tag\(Strip\|Hayate\|Scroll\|Fusuma\|Heya\|Hitomi\|Hishi\|Suna\)\|cutprog\|cutinit\|cutshow\|dust\[\|tagside\|DUST' "$P" && _ok || _no "a workspace motion not picked left in the patch"

case_ "a menu, a panel, a warm window come as a hanging scroll (his pick c-2 omori): a weight, falling, bouncing; all sites by one ease; a scroll put away mid-way goes from where it is; the others gone with their code"
! grep -q 'Scroll\(Rod\|Kakejiku\|Omori\|Makimono\)\|anim_scroll_motion' "$P" && _ok || _no "a scroll motion not picked left in the patch"
c=$(added scrollrods); has "$c" 'rodbar(d, parent, 11, 0, x, foot, w, -1, a);'
has "$(added dissolveend)" 'for (int i = 0; i < (int)LENGTH(d->rod); i++)'
has "$(added warmhide)" 'f = c->anim == AnimUnroll ? scrollopen(c->animp) : 1.0;'
grep -q '^+					scrollopen(1.0 - (from < 0 ? 0 : from)), l->la->mount);' "$P" && _ok || _no "a panel put away mid-way: from where it is"

c=$(added washcmd)
has "$c" 'wl_event_source_timer_update(washtimer, any ? anim_wash_hold_ms : 0);'; has "$c" 'washtimeout(NULL);'; has "$c" 'washdrop();'
grep -q '^+	washdrop();                       /\* (under the lock: nothing to wash) \*/' "$P" && _ok || _no "locking drops it"
grep -q '^+	punchprog = washprog = 0;' "$P" && grep -q '^+	washend(m);' "$P" && _ok || _no "GPU reset, monitor gone"

# the stepped clock (tools/motion-exact.sh) only in a test build: nothing of it in the shipped dwl's make
[[ $(grep -c '^+#ifdef ANIM_STEPCLOCK' "$P") == 2 ]] && _ok || _no "the stepped clock's two places, each behind ANIM_STEPCLOCK"
grep -q 'ANIM_STEPCLOCK' "$REPO/lib/manifest.sh" "$REPO/setup.sh" "$REPO/theme.sh" && _no "the stepped clock in a real build" || _ok

case_ "keypress hides the pointer, a move, press or scroll shows it; nothing draws it while hidden (S73)"
grep -q '^+		cursorhide(group->keysyms\[0\]);' "$P" && _ok || _no "keypress hides the pointer"
[[ $(grep -c '^+	cursorshow();\|^+		cursorshow();' "$P") == 3 ]] && _ok || _no "move, press and scroll show the pointer"
[[ $(grep -c 'focused_client && !cursorhidden' "$P") == 2 ]] && _ok || _no "client cursor requests dropped while hidden"

done_
