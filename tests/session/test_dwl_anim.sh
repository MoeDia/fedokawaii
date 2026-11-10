#!/usr/bin/env bash
# tests/session/test_dwl_anim.sh — dwl's animations (src/dwl/dwl.patch, config.h; docs/design-system.md
# §11; the owner: "more movement, fluid like water, calm"): springs — a new window rises from well below
# its place, growing, and settles; a closed one sinks away, fading; a workspace switch moves both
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

case_ "config.h and config.def.h: on, opening 300 ms and closing 220 (mozaiku), a move 360 with no wave (heya; config.def.h the hop's 450 and 400, the strip's 450 and 48), the lock leaving 420; how far a window rises and sinks"
for u in "300 220 360 0 $CH" "450 400 450 48"; do
  if [[ $u == "450 400 450 48" ]]; then c=$(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//'); else c=$(cat "${u##* }"); fi
  read -r o x t w _ <<<"$u"
  grep -q '^static const int animations *= 1;' <<<"$c" && grep -q "^static const unsigned int anim_open_ms *= $o;" <<<"$c" \
    && grep -q "^static const unsigned int anim_close_ms *= $x;" <<<"$c" && grep -q "^static const unsigned int anim_tag_ms *= $t;" <<<"$c" \
    && grep -q '^static const unsigned int anim_unlock_ms *= 420;' <<<"$c" \
    && grep -q '^static const int anim_hop_low *= 120;' <<<"$c" && grep -q '^static const int anim_fall *= 64;' <<<"$c" \
    && grep -q "^static const unsigned int anim_tag_wave *= $w;" <<<"$c" \
    && ! grep -q 'anim_rise\|anim_drift\|anim_tag_each_ms\|anim_hop_over\|anim_tag_back' <<<"$c" && _ok || _no "animations, anim_*_ms, the rise, the sink, the wave"
done

case_ "driven by the screen's frames: each frame drawn for the moment it reaches the screen (the last one shown + the refresh: presentmon), the next asked only while one runs (no timer)"
grep -q '^+			animframe(m, at, held);' "$P" && grep -q 'm->shown_ms + m->refresh_ms \* ceil(' "$P" \
  && grep -q '^+	LISTEN(&wlr_output->events.present, &m->present, presentmon);' "$P" && grep -q 'm->refresh_ms = ev->refresh / 1e6;' "$P" \
  && grep -q '^+	if (left)$' <(added animframe) && ! grep -q 'animtick\|animtimer' "$P" \
  && grep -q 'return 1.0 - (1.0 - p) \* (1.0 - p) \* (1.0 - p);' <(added animease) \
  && _ok || _no "animations not frame-driven"

case_ "a new window hops in only once it has drawn itself at its size (showclient from the commit that acks it)"
grep -q '^+		showclient(c, 1);' "$P" && grep -q '^+	showclient(data, 0);' "$P" \
  && grep -q '^+		animstart(c, AnimOpen, 0);' <(added showclient) && _ok || _no "open animation not tied to the acked first frame"

case_ "opening: the window rises to its place in whole pixels, at its current place (a relayout mid-animation is followed): a spring from no speed, past its place a little, its picture smaller at first, clear within its first frames"
f=$(added applyframe)
grep -q 'dy = (int)lround(hoppos(c->animp));' <<<"$f" && ! grep -q 'alpha\|clientfade\|fadeease' <<<"$f" \
  && ! grep -q '^+.*\(clientfade\|fadeease\|c->faded\)' "$P" && ! grep -q 'h \* e' <<<"$f" \
  && grep -q '^+	applyframe(c);$' <(sed -n '/^ resize(Client \*c/,/^ }/p;/^+resize(/,/^+}/p' "$P"; grep -A2 'the scene: the window at its place' "$P") \
  && grep -q 'return anim_hop_low \* spring(p, HOP_W, HOP_Z);' <(sed -n '/^+hoppos(double p)$/,/^+}/p' "$P") \
  && grep -q 'return exp\|return k \* exp(-z \* w \* p)' <(sed -n '/^+spring(double p, double w, double z)$/,/^+}/p' "$P") \
  && grep -q 'wlr_scene_buffer_set_opacity(c->dis.node, hopalpha(c->animp));' <(added clientdissolve) \
  && grep -q 'wlr_scene_buffer_set_dest_size(c->dis.node, dw, dh);' <(added clientdissolve) \
  && _ok || _no "applyframe: not a hop"

case_ "the cells (a notice, the level display, the lock): a smoothstep (gentle at both ends, every one of the sixteen steps seen), shown = 16 × s(p) in, 16 − that out"
grep -q 'return p \* p \* (3 - 2 \* p);' <(added cellease) \
  && grep -q 'moncell(l->mon), 16.0 \* cellease(p));' <(added layerdissolve) \
  && grep -q 'moncell(g->mon), 16.0 \* (1.0 - cellease(t)));' <(added ghostapply) && _ok || _no "the curve"

case_ "the punch: one quad of a GLES 2 shader inside the pass — a cell's rank 4·m(low bits) + m(next bits), m = [[0 2] [3 1]] (build-masters.py's Bayer matrix), cells of moncell px on the screen's grid (origin = the buffer's corner on the screen), cleared to nothing where the rank is not yet reached"
f=$(sed -n '/^+punchinit(void)$/,/^+}/p' "$P")
grep -q 'float m(vec2 a) { return mod(2.0 \* a.x + 3.0 \* a.y, 4.0); }' <<<"$f" \
  && grep -q 'vec2 c = floor((gl_FragCoord.xy + origin) / cell);' <<<"$f" \
  && grep -q 'float rank = 4.0 \* m(mod(c, 2.0)) + m(mod(floor(c / 2.0), 2.0));' <<<"$f" \
  && grep -q 'if (rank < shown) discard;' <<<"$f" && grep -q 'gl_FragColor = vec4(0.0);' <<<"$f" \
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
  && grep -q '^+	punchprog = washprog = combprog = cutprog = 0;$' "$P" \
  && grep -q '"XLIBS=xcb xcb-icccm pixman-1 glesv2"' "$REPO/lib/manifest.sh" && grep -q 'XLIBS="xcb xcb-icccm pixman-1 glesv2"' "$REPO/tools/hl-dwl.sh" \
  && _ok || _no "the buffer's life"

case_ "a workspace move: both on one strip, the screen and a rail long, the old windows out and the new in over anim_tag_ms on a spring, a wave split round the rail; the rail of three pieces between them; freed with its monitor; all of the strip one body: a switch during a move goes on from where each stands, at the strip's speed, by the same way, a move back on the rail already there"
f=$(added applyframe)
grep -q 'dx = tagdx(c);' <<<"$f" \
  && grep -q 'return x1 + (x0 - x1) \* spring(p, TAG_W, TAG_Z) + v \* springv(p, TAG_W, TAG_Z);' <(sed -n '/^+tagat(int x0, int x1, double v, double p)$/,/^+}/p' "$P") \
  && grep -q 'anim_tag_wave \* 0.5 \* (in + (dir > 0 ? n : 1.0 - n));' <(sed -n '/^+tagwave(Client \*c, int dir, int in)$/,/^+}/p' "$P") \
  && grep -q 'return (anim_tag_motion == TagScroll ? m->m.height : m->m.width) + RAIL_CELLS \* moncell(m);' <(sed -n '/^+stripw(Monitor \*m)$/,/^+}/p' "$P") \
  && grep -q ': kind == AnimSlide ? anim_slide_ms : anim_tag_ms;' "$P" && grep -q '^+			railstart(m, dir, was, now);' "$P" \
  && grep -q 'tagmove(c, after ? AnimIn : AnimOut, x, after ? 0 : (int)lround((double)(x + m->stripd) / w) \* w,' "$P" \
  && grep -q 'm->stripx0 = (int)lround(X) + dir \* stripw(m);' <(sed -n '/^+stripstart(Monitor \*m, int dir, uint32_t was)$/,/^+}/p' "$P") \
  && grep -q 'r->x1 = r->x0 + m->stripd;' "$P" \
  && grep -q 'back |= r->tags == was && r->from == now;' "$P" \
  && grep -q 'railfree(r);' <(added cleanupmon; sed -n '/^ cleanupmon(/,/^ }/p' "$P"; grep -A3 'wl_list_for_each_safe(r, rtmp, &rails, link)' "$P") \
  && ! grep -q 'animturn\|animrev\|anim_drift' "$P" \
  && _ok || _no "the strip"

case_ "layer surfaces by namespace (config.h layeranims): the panels' menus and dialogs unroll over 460 ms (omori; config.def.h 300) and roll up over 240 (a menu mounted), a notice 240 · 200, the level display at once and out 300, the saver out 180; any other at once"
for u in "460 $CH" "300"; do
  if [[ $u == 300 ]]; then c=$(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//'); else c=$(cat "${u#* }"); fi
  u=${u%% *}
  grep -Eq "^	\\{ \"kawa-panel\", +$u, +240, +1, +1 \\}," <<<"$c" && grep -Eq "^	\\{ \"kawa-dialog\", +$u, +240, +1, +0 \\}," <<<"$c" \
    && grep -Eq '^	\{ "notifications", +240, +200, +0, +0 \},' <<<"$c" \
    && grep -Eq '^	\{ "kawa-dim", +180, +120, +0, +0 \},' <<<"$c" && grep -Eq '^	\{ "kawa-level", +0, +300, +0, +0 \},' <<<"$c" && grep -Eq '^	\{ "kawa-saver", +0, +180, +0, +0 \},' <<<"$c" \
    && _ok || _no "layeranims"
done
case_ "a scroll's rod (a lacquer bar, ink caps) leads every unroll and roll-up, the panels' and the warm windows', fading in and out, gone with it"
grep -q 'rodshow(&c->dis, c->scene, 0, h - 3, w, smooth((1.0 - c->animp) / 0.3));' <(added applyframe) \
  && grep -q 'rodshow(&g->dis, g->tree, 0, hv - 3, g->w, smooth(t / 0.3));' <(added ghostapply) \
  && grep -q 'rodshow(&l->dis, l->scene->node.parent, k.box.x, k.box.y + hv - 4, k.box.width - 1, smooth((1.0 - p) / 0.3));' <(added layerdissolve) \
  && grep -q 'wlr_scene_node_destroy(&d->rod\[i\]->node);' <(added dissolveend) && _ok || _no "the rod"
case_ "a layer surface comes in from the frame after it maps (its picture reaches the scene after dwl's listener), unrolling or cell by cell, the surface itself there at opacity 0; on unmap its last picture rolls up or dissolves away, from as far as it had come; its dissolve freed with it"
f=$(sed -n '/^ commitlayersurfacenotify(/,/^ }/p;/^+commitlayersurfacenotify(/,/^+}/p' "$P")
grep -q 'if (!l->mapped && layer_surface->surface->mapped && l->la && l->la->in_ms && layerok(l)) {' "$P" \
  && grep -q 'rollshow(&l->dis, k.box.x, k.box.y, k.box.width, k.box.height,' <(added layerdissolve) \
  && grep -q 'wlr_scene_node_for_each_buffer(&l->scene->node, fadebuffer, &zero);' <(added layerdissolve) \
  && grep -q 'ghosttree(l->mon, l->scene, l->scene->node.parent, l->la->out_ms, from < 0 ? 0 : from);' "$P" \
  && grep -q 'ghostrollup(l->mon, l->scene, l->scene->node.parent, l->la->out_ms,' "$P" \
  && grep -q 'return animations && dissolveok() && (l->saver || !locked) && l->mon;' <(added layerok) \
  && grep -A4 '^@@ .* destroylayersurfacenotify(' "$P" | grep -q '^+	dissolveend(&l->dis);$' \
  && grep -q 'ghosttree(m, m->lock_surface->surface->data, layers\[LyrBlock\],' "$P" \
  && _ok || _no "the layer surfaces' animations"

case_ "tiled windows making room (a neighbour gone, the master swapped, its share changed) flow from where they are drawn to their places over anim_slide_ms, on a spring; a new place mid-slide goes on from where it is, the same place again changes nothing (no restart, no jolt)"
grep -q '^static const unsigned int anim_slide_ms    = 300;' "$CH" \
  && grep -q 'if (!interact && slideok(c) && (wasx != c->geom.x || wasy != c->geom.y)' "$P" \
  && grep -q '&& (fromx != c->geom.x || fromy != c->geom.y)) {' "$P" \
  && grep -q 'c->slidex = fromx - c->geom.x, c->slidey = fromy - c->geom.y;' "$P" \
  && grep -q 'dx = (int)lround(c->slidex \* spring(c->animp, SLIDE_W, 1.0));' <(added applyframe) \
  && grep -q '&& (c->anim == AnimNone || c->anim == AnimSlide)' <(added slideok) \
  && grep -q '!c->isfloating && !c->isfullscreen && !iswarm(c)' <(added slideok) && _ok || _no "the slide"

case_ "tearing (async) flips only while FreeSync is on for the screen (vrr 1)"
grep -q '^+	if (m->vrr == 1 && (c = focustop(m)) && c->isfullscreen && client_surface(c)$' "$P" && _ok || _no "async flips without FreeSync"
case_ "an empty cut hides the picture (wlroots takes an empty clip for none)"
grep -q 'wlr_scene_node_set_enabled(&c->scene_surface->node, 0);' <(added applyframe) && _ok || _no "empty clip not handled"

case_ "a closed window's ghost sinks anim_fall px, fading (its own time: anim_close_ms), its parts kept out of sight in a box of their own; one closed while it hopped in: as clear as it was"
f=$(added ghostapply)
grep -q 'wlr_scene_node_set_position(&g->tree->node, g->x, g->y + (int)lround(fallpos(t)));' <<<"$f" \
  && grep -q 'wlr_scene_buffer_set_opacity(g->dis.node, g->alpha \* fallalpha(t));' <<<"$f" \
  && grep -q 'dissolvepart(pass, g->parts\[i\].node, g->parts\[i\].node->x - g->box.x,' <<<"$f" \
  && grep -q '^+	g->ms = anim_close_ms, g->fall = 1;' "$P" && grep -q '^+		if ((now - g->t0) >= g->ms) {' "$P" \
  && grep -q 'g->alpha = c->anim == AnimOpen ? hopalpha(c->animp) : 1.0f;' <(added ghostclient) \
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

case_ "never a full-screen window, a warm one, an unmanaged one, or under the lock"
grep -q '!locked && c && c->mon && !c->isfullscreen' <(added animok) && grep -q '!iswarm(c) && !client_is_unmanaged(c)' <(added animok) \
  && grep -q 'if (c->mon == m && c->isfullscreen && (c->tags & (was | now)))' "$P" && _ok || _no "an exclusion is missing"

case_ "an animation waits while its monitor is held for a window to draw its new size (its clock moved on: nothing lost to an unshown frame)"
grep -q '^+		held = pending && m->holding && !m->holdover;' "$P" && [[ $(grep -c 't0 += now - .*last;' <(added animframe)) == 5 ]] \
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

case_ "unlocked: the lock screen dissolves off the desktop (anim_unlock_ms, a ghost of each screen's lock over it all, no sinking); locking: at once"
grep -q '^static const unsigned int anim_unlock_ms   = 420;' "$REPO/src/dwl/config.h" && grep -q '^+	if (animations && dissolveok()) {$' "$P" \
  && _ok || _no "anim_unlock_ms"
f=$(added ghosttree)
grep -q 'g->tree = wlr_scene_tree_create(parent);' <<<"$f" && grep -q 'g->ms = ms;' <<<"$f" \
  && grep -q '^+				ghosttree(m, m->lock_surface->surface->data, layers\[LyrBlock\],$' "$P" \
  && grep -q '^+						anim_unlock_ms, 0);$' "$P" && _ok || _no "ghosttree for the lock"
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
grep -q '^static const unsigned int anim_unroll_ms   = 460;' "$CH" && grep -q '^static const unsigned int anim_rollup_ms   = 240;' "$CH" \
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
  && grep -q 'int hv = side ? g->h : (int)lround(g->h \* scrollshut(t)), ih = MAX(hv - 2 \* g->o, 0);' <(added ghostapply) \
  && grep -q 'wlr_scene_buffer_set_source_box(g->dis.node, &(struct wlr_fbox){ ix, 0, iw, ih });' <(added ghostapply) \
  && grep -q 'f = c->rolling ? ghostopen(c->rolling) : 0;' "$P" && grep -q 'g->of->rolling = NULL;' <(added ghostfree) \
  && _ok || _no "the roll-up"
lacks "$(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P")" "ghostclient" "shown: never a ghost"
case_ "popups (warm windows, \"float\" ones) in their own scene layer above any full-screen window — Super+V over a film (bug 9); a floating layout leaves them there"
grep -q '^+enum { LyrBg, LyrBottom, LyrTile, LyrFloat, LyrTop, LyrFS, LyrPopup, LyrUnmanaged, LyrOverlay,$' "$P" \
  && grep -q 'return c->isfullscreen ? LyrFS : ispopup(c) ? LyrPopup : c->isfloating ? LyrFloat : LyrTile;' <(added clientlayer) \
  && grep -q '|| c->scene->node.parent == layers\[LyrPopup\])' "$P" \
  && grep -q 'wlr_scene_node_reparent(&c->scene->node, layers\[clientlayer(c)\]);' "$P" && _ok || _no "the popup layer"
case_ "the wash (a theme switch, a new wallpaper — kawa-wash): config.h 1200 ms, a cover never told to go goes after 3 s"
grep -q '^static const unsigned int anim_wash_ms *= 1200;' "$CH" && grep -q '^static const unsigned int anim_wash_hold_ms *= 3000;' "$CH" \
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
case_ "the bleed: five ink drops' moments, 16 bits a cell (moncell), spread over the whole range; one quad of a GLES 2 shader — cleared once its moment is past, the wet rim (55 % of dwl.colors' ink) just behind the front, the old picture elsewhere; smootherstep over anim_wash_ms, each frame drawn for its refresh"
has "$(added washnoise)" 'n[i] = hi > lo ? (n[i] - lo) / (hi - lo) : 0;' "normalised: the bleed lasts all its time"
has "$(added washcover)" 'px[i] = 0xff000000u | (v & 0xff) << 8 | v >> 8;'
has "$(added washcover)" 'wlr_texture_from_pixels(drw, DRM_FORMAT_ABGR8888,'
f=$(sed -n '/^+washinit(/,/^+}/p' "$P")
has "$f" 'if (v >= p + rim) discard;'; has "$f" 'gl_FragColor = v < p ? vec4(0.0) : vec4(ink * 0.55, 0.55);'
has "$(added washframe)" 't = t * t * t * (t * (t * 6 - 15) + 10);' "smootherstep"
has "$(added washframe)" 'p = (float)(t * (1.0 + 2 * WASH_RIM) - WASH_RIM);'
has "$(added animframe)" 'left |= washframe(m, now, held);' "driven by the screen's frames, held with the rest"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" 'if (!strcmp(key, "ink")) {' "the ink from dwl.colors"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" '"kanagu_rivet"' "the kanagu brass from dwl.colors"
for t in dark light; do grep -q '^kanagu_rivet [0-9a-f]\{6\}$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors" && _ok || _no "$t: no kanagu in dwl.colors"; done
for t in dark light; do grep -q '^ink [0-9a-f]\{6\}ff$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors" && _ok || _no "$t: no ink in dwl.colors"; done
case_ "the pointer takes a theme switch's new pointer as the ink reaches it (washcursor), or as the wash ends; none waits without a wash"
has "$(sed -n '/^+reloadcursors(/,/^+}/p' "$P")" 'if (washing())' "under a wash: it waits"
grep -A2 'if (washcursor && cursor->x >= m->m.x' <(added washframe) | grep -q 'w->noise\[(size_t)cy \* w->gw + cx\] < p' <(added washframe) && _ok || _no "the ink at the pointer"
has "$(added washend)" 'if (washcursor && !washing()) {'
case_ "the fifo: \"wash cover PATH\", \"wash go\", \"wash drop\"; locking drops it; a GPU reset and a monitor going end it"
has "$(sed -n '/^+warmcmd(/,/^+}/p' "$P")" 'washcmd(line + 5);'
case_ "a window's motion is one switch: mozaiku (his pick a-5), the hop, seal, shoji, kasumi and the others a word away; shoji cuts whole pixels, kasumi uses the dissolve's cells"
grep -q '^static const int anim_motion *= MotionMozaiku;' "$CH" && _ok || _no "anim_motion, his pick a-5 mozaiku (sa28)"
grep -q '^static const int anim_motion *= MotionHop;' <(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//') && _ok || _no "config.def.h: the hop"
grep -q '^+enum { MotionHop, MotionSeal, MotionShoji, MotionKasumi, ' "$P" && grep -q '^+	MotionMado, MotionMozaiku, MotionKushi, MotionMon };' "$P" && _ok || _no "the eight motions"
c=$(added shojishow)
has "$c" 'wlr_scene_buffer_set_source_box(d->node, &(struct wlr_fbox){ x, 0, cw, h });'; has "$c" 'wlr_scene_buffer_set_dest_size(d->node, cw, h);'
grep -q '^+				16.0 \* cellease(c->animp));' "$P" && grep -q '^+				moncell(g->mon), 16.0 \* (1.0 - cellease(t)));' "$P" && _ok || _no "kasumi comes and goes by the cells"

case_ "the game-like ones cut whole pixels: mado and mon crop, mozaiku's big pixels sampled and shown at a whole number, kushi's rows the wallpapers' cells; each closes through the same function"
c=$(added mozaikushow)
has "$c" '.filter_mode = WLR_SCALE_FILTER_NEAREST'; has "$c" '(double)w / k, (double)h / k'; has "$c" 'wlr_scene_buffer_set_dest_size(d->node, w, h);'
has "$(added cropshow)" 'wlr_scene_buffer_set_dest_size(d->node, cw, ch);'
has "$(added gameshow)" 'kushishow(d, pass, ox, oy, w, h, moncell(m), f);'
has "$(added monshow)" 'int step = 4 * cell'
has "$(added ghostapply)" 'anim_motion == MotionMon ? 1.0 - t * t : 1.0 - t'

case_ "a workspace's motion is one switch: heya (his pick b-4), the strip, hayate, the scroll, the doors and the others a word away; the doors part over the next room, nothing crossing"
grep -q '^static const int anim_tag_motion *= TagHeya;' "$CH" && _ok || _no "anim_tag_motion, his pick b-4 heya (sa29)"
grep -q '^static const int anim_tag_motion *= TagStrip;' <(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//') && _ok || _no "config.def.h: the strip"
grep -q '^+enum { TagStrip, TagHayate, TagScroll, TagFusuma, ' "$P" && grep -q '^+	TagHeya, TagHitomi, TagHishi, TagSuna };' "$P" && _ok || _no "the eight motions"
has "$(added tagat)" 'if (anim_tag_motion == TagHeya) '
has "$(added tagsnap)" 'return (int)lround(x / cell) * cell;'
grep -q '^+	if (anim_tag_motion == TagHeya)   /\* (rooms wall to wall: no rail) \*/$' "$P" && grep -q '^+		if (TAGRAIL)$' "$P" && _ok || _no "the rooms: wall to wall, no rail"
has "$(added cutshow)" 'cropshow(&c->dis, pass, 0, 0, 0, 0, w, h);'
grep -q '^+					if (TAGCUT) {   /\* (on or back from what of it is there) \*/$' "$P" && grep -q 'punchprog = washprog = combprog = cutprog = 0;' "$P" && _ok || _no "a cut turned back from where it is; its program gone with a GPU reset"
has "$(added railplace)" 'wlr_scene_rect_set_size(r->dust[i], size, size);'
c=$(added railplace); has "$c" 'if (anim_tag_motion == TagScroll) {'
grep -q '^+					wlr_scene_node_raise_to_top(&c->scene->node);$' "$P" && grep -q "^+			} else if (!before && after && (anim_tag_motion != TagFusuma || !leaving)) {" "$P" && _ok || _no "the room left over the next; the next closes in only when nothing leaves"

case_ "a scroll's motion is one switch: omori (his pick c-2), the rod, kakejiku and makimono a word away, all four sites by one ease; a scroll put away mid-way goes from where it is"
grep -q '^static const int anim_scroll_motion *= ScrollOmori;' "$CH" && _ok || _no "anim_scroll_motion, his pick c-2 omori (sa27)"
grep -q '^static const int anim_scroll_motion *= ScrollRod;' <(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//') && _ok || _no "config.def.h: the rod"
grep -q '^+enum { ScrollRod, ScrollKakejiku, ScrollOmori, ScrollMakimono };' "$P" && _ok || _no "the four motions"
c=$(added scrollrods); has "$c" 'rodbar(d, parent, 11, 1, y, x0 + wv - MIN(wv / 2, ROD_T), h, -1, a);'; has "$c" 'rodbar(d, parent, 11, 0, x, foot, w, -1, a);'
has "$(added dissolveend)" 'for (int i = 0; i < (int)LENGTH(d->rod); i++)'
has "$(added warmhide)" 'f = c->anim == AnimUnroll ? scrollopen(c->animp) : 1.0;'
grep -q '^+					scrollopen(1.0 - (from < 0 ? 0 : from)), l->la->mount);' "$P" && _ok || _no "a panel put away mid-way: from where it is"

c=$(added washcmd)
has "$c" 'wl_event_source_timer_update(washtimer, any ? anim_wash_hold_ms : 0);'; has "$c" 'washtimeout(NULL);'; has "$c" 'washdrop();'
grep -q '^+	washdrop();                       /\* (under the lock: nothing to wash) \*/' "$P" && _ok || _no "locking drops it"
grep -q '^+	punchprog = washprog = combprog = cutprog = 0;' "$P" && grep -q '^+	washend(m);' "$P" && _ok || _no "GPU reset, monitor gone"

# the stepped clock (tools/motion-exact.sh) only in a test build: nothing of it in the shipped dwl's make
[[ $(grep -c '^+#ifdef ANIM_STEPCLOCK' "$P") == 2 ]] && _ok || _no "the stepped clock's two places, each behind ANIM_STEPCLOCK"
grep -q 'ANIM_STEPCLOCK' "$REPO/lib/manifest.sh" "$REPO/setup.sh" "$REPO/theme.sh" && _no "the stepped clock in a real build" || _ok

case_ "keypress hides the pointer, a move, press or scroll shows it; nothing draws it while hidden (S73)"
grep -q '^+		cursorhide(group->keysyms\[0\]);' "$P" && _ok || _no "keypress hides the pointer"
[[ $(grep -c '^+	cursorshow();\|^+		cursorshow();' "$P") == 3 ]] && _ok || _no "move, press and scroll show the pointer"
[[ $(grep -c 'focused_client && !cursorhidden' "$P") == 2 ]] && _ok || _no "client cursor requests dropped while hidden"

done_
