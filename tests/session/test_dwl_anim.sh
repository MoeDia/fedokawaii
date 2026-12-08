#!/usr/bin/env bash
# tests/session/test_dwl_anim.sh — dwl's motion (src/dwl/dwl.patch, config.h; docs/design-system.md §11,
# S225.18, the owner, 8 Dec 2026: "only windows opening and closing (unroll and roll back). Every other animation
# is removed: the workspace slide, the lock roll, the theme circle, menu and notice unrolls. Those all appear and
# disappear at once. Nothing fades"): a window shown unrolls from its top edge (a popup between its rods), closed
# or put away it rolls back up into it, on one curve, de 1 − (1 − p)³, stepped by the screen's own refreshes (the
# k-th frame at p = k·r/D, a missed refresh skipped), every edge a whole pixel; only scene nodes moved and cut.
# The rest — a workspace, a layout change, the lock, the saver, a theme switch, a menu, a notice, the login's
# picture — at once; the code of those moves is gone, and dwl no longer links GLES.
. "$(dirname "$0")/../lib/harness.sh"

P=$REPO/src/dwl/dwl.patch CH=$REPO/src/dwl/config.h
added() { sed -n "/^+$1(/,/^+}/p" "$P"; }

case_ "config.h and config.def.h: on; the unroll 180 ms and its roll-up 140; a theme switch's cover held 3 s at most; no other move's time (S225.18)"
for c in "$(cat "$CH")" "$(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//')"; do
  grep -q '^static const int animations *= 1;' <<<"$c" && grep -q "^static const unsigned int anim_open_ms *= 180;" <<<"$c" \
    && grep -q "^static const unsigned int anim_close_ms *= 140;" <<<"$c" && grep -q '^static const unsigned int anim_wash_hold_ms *= 3000;' <<<"$c" \
    && ! grep -q 'anim_slide_ms\|anim_tag_ms\|anim_lock_ms\|anim_unlock_ms\|anim_wash_ms\|layeranims\|anim_tag_wave\|anim_unroll_ms\|anim_rollup_ms' <<<"$c" && _ok || _no "animations, anim_*_ms"
done
case_ "one curve, de 1 − (1 − p)³ (the unroll and the roll-up); no second curve, no spring, no bounce, no linear move; every other move's code gone"
has "$(added de)" 'return 1.0 - (1.0 - p) * (1.0 - p) * (1.0 - p);'
for gone in nagare stripmove stripstart tagdx tagleaving slidenow slideok layerroll layerstop layerpicture layeranim layerok ghostrollup lockroll washinit washframe glshader glprogram spring scrollopen scrollshut cellease smooth tagwave clientdissolve layerdissolve dissolveshow; do
  [[ -z $(added "$gone") ]] && _ok || _no "$gone() is still in the patch"
done
! grep -q '^+.*\(AnimTag\|AnimSlide\|stripon\|lockroll\|washprog\|gl[A-Z][a-zA-Z]*(\|LayerAnim\|ROLL_FOOT\|wlr/render/gles2.h\)' "$P" && _ok || _no "a name of the removed moves is left"
case_ "the frame clock: a move's start is set at its first frame, a refresh before it (the k-th frame at p = k·r/D: the first refresh after the event is k = 1), each frame drawn for the refresh it lands on (presentmon), a refresh missed skipped, the last exactly at rest; the next frame asked only while one runs (no timer)"
has "$(added animat)" '*t0 = at - monrefresh(m);'
has "$(added animat)" 'return ms > 0 ? MIN(1.0, MAX(0.0, (at - *t0) / ms)) : 1.0;'
has "$(added monrefresh)" 'return m->wlr_output->refresh > 0 ? 1e6 / m->wlr_output->refresh : 1000.0 / 60;'
grep -q '^+			animframe(m, at, held);' "$P" && grep -q 'm->shown_ms + m->refresh_ms \* ceil(' "$P" \
  && grep -q '^+	LISTEN(&wlr_output->events.present, &m->present, presentmon);' "$P" && grep -q 'm->refresh_ms = ev->refresh / 1e6;' "$P" \
  && grep -q '^+	if (left)$' <(added animframe) && ! grep -q 'animtick\|animtimer' "$P" \
  && _ok || _no "animations not frame-driven"
grep -qF 'c->animt0 = c->animlast = 0;' "$P" && _ok || _no "a move's clock set at its first frame"
case_ "a new window unrolls only once it has drawn itself at its size (showclient from the commit that acks it): an app's window its own frame the edge (hairline and stair, tiled or floating: S222), its foot travelling down from closed (its two edges one on the other: the stairs' 12 px); a popup (a warm or float window) between its two rods; the picture uncovered, never scaled"
grep -q '^+		showclient(c, 1);' "$P" && grep -q '^+	showclient(data, 0);' "$P" && _ok || _no "the unroll not tied to the acked first frame"
s=$(added showclient)
has "$s" 'animstart(c, AnimUnroll);   /* (a warm window its key started, a popup: it unrolls) */'
has "$s" 'animstart(c, AnimUnroll);   /* (an app'"'"'s window: its frame the edge; its first step set'
has "$(added rolledheight)" 'return popup ? MIN(h, 2 * ROD_T) : MIN(h, 2 * STAIR_N);' "closed: a window's two stairs (12), floating too (S222)"
has "$(added drawnheight)" 'lo = rolledheight(ispopup(c), h);'
has "$(added drawnheight)" 'return lo + (int)lround((h - lo) * unrollopen(c));'
has "$(added unrollopen)" 'return c->rollfrom + (1.0 - c->rollfrom) * de(c->animp);'
f=$(added applyframe)
has "$f" 'int w = c->geom.width, h = drawnheight(c), o = c->bw ? 1 : 0, j;'
has "$f" 'framelayout(w, h, o, r);'
has "$f" 'if (c->anim == AnimUnroll && ispopup(c))   /* (a popup is a scroll: its rods) */'
has "$f" 'scrollrods(&c->rods, c->scene, 0, 0, w, c->geom.height, unrollopen(c), 1.0);'
has "$f" 'wlr_scene_node_set_enabled(&c->scene_surface->node, 0);' "an empty cut: the picture off"
grep -q '^+	applyframe(c);$' <(sed -n '/^ resize(Client \*c/,/^ }/p;/^+resize(/,/^+}/p' "$P"; grep -A2 'the scene: the window at its place' "$P") && _ok || _no "a relayout mid-move is followed"
has "$(added warmanimok)" 'return animations && !locked && c && c->mon;'
has "$(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P")" 'animstart(c, AnimUnroll);'
has "$(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P")" 'f = c->rolling ? ghostopen(c->rolling) : 0;' "shown again while it rolled up: it unrolls from there"

case_ "closed or put away: a ghost of its last pictures rolls up into its top edge (de), from as far as it was open, in that share of anim_close_ms — the same buffers kept by the scene, cut each frame (partcut: their own part of the buffer, never scaled), its frame and stair laid out where it ends (a popup between its rods); the window itself gone at once"
g=$(added ghostscroll)
has "$g" 'g->ms = anim_close_ms * g->from;'
has "$g" 'g->popup = ispopup(c), g->w = c->geom.width, g->h = c->geom.height, g->o = c->bw ? 1 : 0;'
has "$g" 'wlr_scene_node_for_each_buffer(&c->scene_surface->node, ghostbuffer, g);'
has "$g" 'g->stair[i] = wlr_scene_buffer_create(g->tree, c->stair[i]->buffer)'
a=$(added ghostapply)
has "$a" 'double open = g->from * (1.0 - de(t));'
has "$a" 'int n = STAIR_N, lo = rolledheight(g->popup, g->h);'
has "$a" 'framelayout(g->w, hv, g->o, r);' "a closing window's frame the one it wore"
has "$a" 'ghostcut(g, &(struct wlr_box){ g->o, g->o, g->w - 2 * g->o, MAX(hv - 2 * g->o, 0) });'
has "$a" 'scrollrods(&g->rods, g->tree, 0, 0, g->w, g->h, open, 1.0);'
has "$(added ghostopen)" 'return g->from * (1.0 - de(animnow(g->t0, g->ms)));'
p=$(added partcut)
has "$p" 'wlr_fbox_transform(&t, &n, wlr_output_transform_invert(b->transform), 1, 1);'
has "$p" 'wlr_scene_buffer_set_dest_size(b, v.width, v.height);'
has "$(added ghostbuffer)" 'wlr_scene_buffer_create(g->tree, b->buffer)'
has "$(added ghostbuffer)" 'n->point_accepts_input = ghostinput;'
u=$(cat "$P")   # (upstream functions: their lines in the hunks)
has "$u" 'if (c->scene->node.enabled && !c->awaitmap && VISIBLEON(c, c->mon)'
has "$u" 'ghostscroll(c, c->anim == AnimUnroll ? unrollopen(c) : 1.0);'
w=$(added warmhide)
has "$w" 'f = c->anim == AnimUnroll ? unrollopen(c) : 1.0;'
has "$w" 'ghostscroll(c, f);'
has "$w" 'wlr_scene_node_set_enabled(&c->scene->node, 0);'
has "$(added ghostfree)" 'g->of->rolling = NULL;'
lacks "$(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P")" "ghostscroll" "shown: never a ghost"
case_ "cheap (§11): the unroll and the roll-up only move and cut scene nodes and size the rods' rects — no buffer of their own, no shader; dwl linked without GLES (the circle and its shader gone)"
for fn in applyframe ghostapply ghostscroll; do
  lacks "$(added $fn)" 'wlr_renderer_begin_buffer_pass' "$fn composes a picture"
done
[[ $(grep -c '^+.*wlr_renderer_begin_buffer_pass' "$P") == 3 ]] && _ok || _no "a buffer pass other than the stair's, a theme switch's cover and the login's picture (once, at setup)"
grep -q '"XLIBS=xcb xcb-icccm pixman-1"' "$REPO/lib/manifest.sh" && grep -q 'XLIBS="xcb xcb-icccm pixman-1"' "$REPO/tools/hl-dwl.sh" && _ok || _no "glesv2 still linked"
has "$(added animok)" 'return animations && !locked && c && c->mon && !c->isfullscreen'
case_ "the stair on every framed window: four scene buffers per window over its frame (never under the pointer), the art composed once per theme (stairbuild), the ink from dwl.colors; they ride an unrolling window's foot"
has "$(added stairbuild)" 'stairbuf[k] = stairpicture(k);'
has "$(added stairpicture)" 'struct wlr_buffer *buf = ownbuffer(STAIR_N, STAIR_N);'
has "$(added applyframe)" 'struct wlr_box b = { j & 1 ? w - n : 0, j & 2 ? h - n : 0, n, n };'
grep -q 'c->stair\[i\]->point_accepts_input = ghostinput;' "$P" && _ok || _no "a stair takes the pointer"
has "$(added ghostapply)" 'i & 2 ? hv - n : 0);' "a closing window's fittings ride its foot"
case_ "S221 (his pick A, 6 Dec 2026), S222 (8 Dec): every app window wears the bar's frame, tiled or floating — the corner pixels drawn, the stair 4 3 2 1 a pixel inside in yellow, no shadow; the brass and its shadow only on our own panels and notices (kawa-panel, mako), none in dwl"
l=$(added framelayout)
has "$l" '{ 0, 0, w, o }, { 0, h - o, w, o },' "square: the top and bottom lines whole"
has "$l" '{ 0, o, o, h - 2 * o }, { w - o, o, o, h - 2 * o },'
lacks "$(cat "$P")" 'framestair' "a frame chosen by tiled or floating"
lacks "$(grep '^+' "$P")" 'kanagu' "the brass on an app window"
lacks "$(grep '^+' "$P")" 'border[7]' "the shadow's three pieces on a window"
has "$(grep -A1 '^+static const char \*const stair_art' "$P")" '"......", "......", "..yyyy", "..yyy.", "..yy..", "..y..."' "the stair: 4 3 2 1 from 2,2"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" 'if (!strcmp(key, "stair")) {' "the stair's ink from dwl.colors"
for t in dark light; do
  y=$(sed -n 's/^@define-color yellow *#\([0-9a-f]*\);/\1/p' "$REPO/configs/home/.config/fedokawaii/themes/$t/waybar.css")
  eq "$(sed -n 's/^stair //p' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")" "${y:-none}" "$t: the windows' stair the bar's yellow"
done
eq "$(sed -n 's/^stair //p' "$REPO/configs/home/.config/fedokawaii/themes/dark/dwl.colors") $(sed -n 's/^stair //p' "$REPO/configs/home/.config/fedokawaii/themes/light/dwl.colors")" "e2b540 986f2d" "the inks he said yes to (mock A)"

case_ "a workspace, a layout change: at once (S225.18) — view sets the tags, focuses and arranges, no strip; resize puts a tiled window at its place and size"
v=$(sed -n '/^[ +]view(const Arg \*arg)$/,/^[ +]}$/p' "$P")
lacks "$v" 'animstart' "a workspace move animates"
has "$(cat "$P")" '/* the workspace shown at once (S225.18: no slide) */'
has "$(cat "$P")" '/* a tiled window the layout moves or sizes is at its new place and size at once (S225.18) */'
case_ "layer surfaces — menus, dialogs, notices, the saver, the level display: shown and gone at once (S225.18); a menu (config.h mounts: kawa-panel) framed as a scroll while shown, its rods gone with it"
for c in "$(cat "$CH")" "$(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//')"; do
  grep -q '^static const Mount mounts\[\] = {' <<<"$c" && grep -Eq '^	\{ "kawa-panel" \},' <<<"$c" && _ok || _no "mounts"
done
has "$(added ismount)" 'if (!strcmp(mounts[i].namespace, namespace))'
has "$(added layermount)" 'scrollrods(&l->mount, l->scene->node.parent, box.x, box.y, box.width - 1, box.height - 2, 1.0, 1.0);'
has "$(cat "$P")" 'rodsend(&l->mount);               /* (gone at once, its frame with it) */'
case_ "a scroll's two rods and silk edges lead every unroll and roll-up at full strength from the first frame to the last (no fade, S162), gone with it"
! grep -q 'smooth(.*/ 0\.22)' "$P" && _ok || _no "a fade term (/ 0.22) is back"
has "$(added scrollrods)" 'rodbar(d, parent, 11, 0, x, foot, w, -1, room, a);'
has "$(added rodsend)" 'wlr_scene_node_destroy(&d->rod[i]->node);'
case_ "x02: the silk runs between the rods, never over the top rod's ends (border-check --rods: the top rod's lacquer 779..1140 against the bottom one's 777..1142, its knob 6 px against 4)"
has "$(added scrollrods)" 'rodpart(d, parent, 22, 1, y + ROD_T, x - 2, foot - y - ROD_T, 2, silk, a);'
has "$(added scrollrods)" 'rodpart(d, parent, 23, 1, y + ROD_T, x + w, foot - y - ROD_T, 2, silk, a);'
case_ "x02: a scroll's open height runs from its rods closed (2 x ROD_T) to whole, the cut and the rods on one count — no stall at the end of a roll-up (a 268 px menu: the rods lay closed and still for its last 50 ms of 140, recorded 24 Nov), no shade row without paper under it (closed, the lower rod's shade lay on the upper rod)"
has "$(added scrollrods)" 'int lo = MIN(h, 2 * ROD_T), hv = lo + (int)lround((h - lo) * f), foot = y + MAX(hv - ROD_T, ROD_T),'
has "$(added scrollrods)" 'room = foot - y - ROD_T;'
has "$(sed -n '/^+rolledheight(/,/^+}/p' "$P")" 'return popup ? MIN(h, 2 * ROD_T) : MIN(h, 2 * STAIR_N);'
has "$(sed -n '/^+rodbar(/,/^+}/p' "$P")" 'rodshade(d, parent, i + 8, vert, from, side > 0 ? at + ROD_T : at - 1, room > 1 ? len : 0, bordercolor[1], a);'
has "$(sed -n '/^+rodbar(/,/^+}/p' "$P")" 'rodshade(d, parent, i + 9, vert, from, side > 0 ? at + ROD_T + 1 : at - 2, room > 3 ? len : 0, bordercolor[2], a);'
case_ "the rod's shadow on the paper is every frame's (§4: dwl.colors' shadow1 then shadow2), never the ink thinned (B4 G2-01: a grey-green smudge on light paper)"
! sed -n '/^+rodbar(/,/^+}/p' "$P" | grep -q 'washink, a \*' && _ok || _no "a rod's shadow row is the ink thinned"
case_ "a ghost never takes the pointer, is freed with its monitor and at exit, and stays above the window that takes the focus after it"
grep -q '^+		if (g->mon == m)$' "$P" && grep -A1 '^+	wl_list_for_each_safe(g, gtmp, &ghosts, link)$' "$P" | grep -q 'ghostfree(g);' \
  && grep -q 'rodsend(&g->rods);' <(added ghostfree) && _ok || _no "ghost lifecycle"
grep -q '^+		wl_list_for_each_reverse(g, &ghosts, link)' "$P" && _ok || _no "a focused neighbour is raised over the ghost"
case_ "tearing (async) flips only while FreeSync is on for the screen (vrr 1)"
grep -q '^+	if (m->vrr == 1 && (c = focustop(m)) && c->isfullscreen && client_surface(c)$' "$P" && _ok || _no "async flips without FreeSync"
case_ "never a full-screen window, a warm one, an unmanaged one, or under the lock"
grep -q '!locked && c && c->mon && !c->isfullscreen' <(added animok) && grep -q '!iswarm(c) && !client_is_unmanaged(c)' <(added animok) \
  && _ok || _no "an exclusion is missing"
case_ "a move waits while its monitor is held for a window to draw its new size (its clock moved on: nothing lost to an unshown frame)"
grep -q '^+		held = pending && m->holding && !m->holdover;' "$P" && [[ $(grep -c 'animheld(' <(added animframe)) == 2 ]] \
  && has "$(added animheld)" 'if (*t0 > 0)' "a clock not yet started is not moved" \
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
case_ "the lock comes and goes at once (S225.18): no rod, no roll — locking shows it once it has drawn itself (lockhold), the right password takes it off"
lacks "$(cat "$P")" 'm->lockroll' "the lock's roll"
has "$(cat "$P")" '/* the lock screen gone at once (S225.18: nothing rolls but a window) */'
has "$(cat "$P")" 'm->lockhold = 0;          /* the lock has drawn itself here: shown at once */'
lacks "$(cat "$P")" 'LOCK_ROD' "the lock's rod"
case_ "the screensaver over the lock: its own scene layer above the lock's, for the user's own kawa-saver alone (/proc/PID/exe); the lock holds no frame under it; a saver that does not go is taken off within SAVER_GUARD_MS"
grep -q '^+	LyrIMPopup, LyrWash, LyrWashOver, LyrBlock, LyrSaver, NUM_LAYERS }; ' "$P" && _ok || _no "LyrSaver above LyrBlock"
f=$(added issaver)
grep -q 'strcmp(ls->namespace, "kawa-saver")' <<<"$f" && grep -q 'snprintf(link, sizeof(link), "/proc/%d/exe", (int)pid);' <<<"$f" \
  && grep -q 'return b && !strcmp(b + 1, "kawa-saver");' <<<"$f" && grep -q 'if (uid != getuid())' <<<"$f" && _ok || _no "issaver"
grep -q '^+		if (saverup(m))$' "$P" && grep -q '^+#define SAVER_GUARD_MS 1500$' "$P" && (($(grep -c '^+[[:space:]]*saverinput(.*);' "$P") == 4)) && _ok || _no "lockhold, guard, input"
case_ "after a long time away (the screens dark): the first input lights them at once, gives the keyboard back to the saver before the key is sent (lighting them sent it to the lock), and the guard waits for the screen to come back"
grep -q '^+	woke = saverwake();$' "$P" && grep -Pzq '\+	if \(woke\)\n\+		saverkeys\(\);' "$P" && grep -q '^+#define SAVER_WAKE_MS 4000$' "$P" \
  && grep -q 'SAVER_GUARD_MS + (woke ? SAVER_WAKE_MS : 0)' "$P" && _ok || _no "wake, keys back, longer guard"
case_ "popups (warm windows, \"float\" ones) in their own scene layer above any full-screen window — Super+V over a film (bug 9); a floating layout leaves them there"
grep -q '^+enum { LyrBg, LyrBottom, LyrTile, LyrFloat, LyrTop, LyrFS, LyrPopup, LyrUnmanaged, LyrOverlay,$' "$P" \
  && grep -q 'return c->isfullscreen ? LyrFS : ispopup(c) ? LyrPopup : c->isfloating ? LyrFloat : LyrTile;' <(added clientlayer) \
  && grep -q '|| c->scene->node.parent == layers\[LyrPopup\])' "$P" \
  && grep -q 'wlr_scene_node_reparent(&c->scene->node, layers\[clientlayer(c)\]);' "$P" && _ok || _no "the popup layer"
case_ "a theme switch, a new ground (kawa-wash): instant — the screen as it was laid over everything (the cover), the change made under it, then the cover gone at once on \"go\" (or after 3 s); no circle"
grep -q '^+	LyrIMPopup, LyrWash, LyrWashOver, LyrBlock, LyrSaver, NUM_LAYERS }; ' "$P" \
  && grep -q 'if (node == &layers\[LyrWash\]->node)' <(added washcover) && grep -q 'washwalk(pass, node, -m->m.x, -m->m.y);' <(added washcover) \
  && grep -q 'wlr_scene_node_reparent(&g->tree->node, layers\[LyrWashOver\]);' <(added ghostlift) \
  && grep -q 'wlr_scene_buffer_set_buffer(w->node, w->snap);' <(added washcover) \
  && grep -q '!drw || locked || !m->wlr_output->enabled' <(added washcover) \
  && _ok || _no "the cover"
has "$(added washtimeout)" 'washdrop();' "go: the cover off at once"
w=$(sed -n '/^+washreply(/,/^+}/p' "$P")
has "$w" 'strncmp(path, run, n) || path[n] != '"'"'/'"'"' || strstr(path, "/../")' "the answer only into the runtime folder"
has "$w" 'O_WRONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW' "never blocking on a fifo no one reads"
has "$w" 'S_ISFIFO(st.st_mode) && st.st_uid == getuid()' "a fifo of this user's"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" 'if (!strcmp(key, "ink")) {' "the rods' ink from dwl.colors"
for t in dark light; do lacks "$(cat "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")" 'kanagu' "$t: brass in dwl.colors (no window wears it: S222)"; done
for t in dark light; do grep -q '^ink [0-9a-f]\{6\}ff$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors" && _ok || _no "$t: no ink in dwl.colors"; done
case_ "a window's hairline is opaque in both themes: seen through, it took the wallpaper's tone under it and no two windows' borders were alike (S114.7, measured: 128 117 95 over one part of the wallpaper, 153 141 120 over another)"
for t in dark light; do grep -q '^border [0-9a-f]\{6\}ff$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors" && _ok || _no "$t: the border is seen through: $(grep '^border' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")"; done
case_ "an unfocused window's border is the bar's: the thin rules' ink (v9-spec 2, FINAL-dark-desktop.png: 60281e, b07864; B4 G1-03: the windows' was the panels' hairline, 80735b and 343a35)"
for t in dark light; do
  eq "$(sed -n 's/^border //p' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")" "$(sed -n 's/^@define-color rule *#\([0-9a-f]*\);/\1ff/p' "$REPO/configs/home/.config/fedokawaii/themes/$t/waybar.css")" "$t"
done
has "$(cat "$REPO/src/dwl/config.h")" "#define HAIR      0x60281eff"
grep -q '^#define HAIR  *0x[0-9a-f]\{6\}ff ' "$REPO/src/dwl/config.h" && _ok || _no "config.h: HAIR is seen through"
case_ "dwl.colors: a value of hex digits only — %x alone took \"0x12ab\", \"-12345\", \"12zz56\" as some other colour (s60f7)"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" '|| val[strspn(val, "0123456789abcdefABCDEF")] || sscanf(val, "%x", &hex) != 1)' "the digits checked before %x"
case_ "vrr: the file removed is the default (games) again, not the last word read (s60f7)"
has "$(sed -n '/^+updatevrr(/,/^+}/p' "$P")" $'if (stat(path, &st) != 0) {           /* (gone: the default again, not the last word read) */\n+\t\tmode = 1;' "a gone file resets the mode"
case_ "a theme switch's new pointer: read under the cover (cursorready), put in as the cover goes; the theme it replaced freed then"
has "$(sed -n '/^+reloadcursors(/,/^+}/p' "$P")" 'if (washing())' "under a cover: it waits"
has "$(added reloadcursors)" $'cursorready();\n+\t\twashcursor = 1;' "read under the cover"
c=$(added cursorload)
has "$c" 'cursor_mgr = washmgr ? washmgr : wlr_xcursor_manager_create(NULL, 24);' "put in, not read"
has "$(added washend)" 'if (washcursor && !washing()) {'
has "$(added washend)" $'if (washold && !washing()) {\n+\t\twlr_xcursor_manager_destroy(washold);'
case_ "the fifo: \"wash cover PATH\", \"wash go\", \"wash drop\"; locking drops it; a GPU reset and a monitor going end it"
has "$(sed -n '/^+warmcmd(/,/^+}/p' "$P")" 'washcmd(line + 5);'
c=$(added washcmd)
has "$c" 'wl_event_source_timer_update(washtimer, any ? anim_wash_hold_ms : 0);'; has "$c" 'washtimeout(NULL);'; has "$c" 'washdrop();'
grep -q '^+	washdrop();                       /\* (under the lock: nothing to wash) \*/' "$P" && _ok || _no "locking drops it"
grep -q '^+	washend(m);' "$P" && _ok || _no "a monitor gone"
# the stepped clock (tools/motion-exact.sh) only in a test build: nothing of it in the shipped dwl's make
[[ $(grep -c '^+#ifdef ANIM_STEPCLOCK' "$P") == 2 ]] && _ok || _no "the stepped clock's two places, each behind ANIM_STEPCLOCK"
grep -q 'ANIM_STEPCLOCK' "$REPO/lib/manifest.sh" "$REPO/setup.sh" "$REPO/theme.sh" && _no "the stepped clock in a real build" || _ok

case_ "§11 login → desktop: the greeter's last picture (KAWA_LOGIN_PICTURE, read once and deleted, its variable not handed on) over it all from dwl's first frame, on each screen in its middle, never under the pointer; once the bar is drawn it is gone at once (S225.18), 5 s without a bar all the same, and on a GPU reset"
f=$(added loginload)
has "$f" 'if (fscanf(f, "kawa-login %d %d", &w, &h) == 2 && fgetc(f) =='
has "$f" 'tex = wlr_texture_from_pixels(drw, DRM_FORMAT_XRGB8888, w * 4, w, h, px);'
has "$f" 'unlink(path);'
has "$f" 'unsetenv("KAWA_LOGIN_PICTURE");'
grep -q '^+#define LOGIN_HOLD_MS 5000$' "$P" && _ok || _no "no guard for a bar that never comes"
has "$(added loginplace)" 'b->point_accepts_input = ghostinput;'
lacks "$(added logingo)" 'ghostrollup' "the login's picture rolls"
grep -Pzq '\+	if \(!l->mapped && layer_surface->surface->mapped && !l->saver\n\+			&& layer_surface->current.exclusive_zone > 0\)\n\+		logingo\(\);' "$P" && _ok || _no "the bar's mapping does not start it"
grep -q '^+	loginload();' "$P" && grep -q '^+		loginplace(m);$' "$P" && grep -q '^+	logingo();                        /\* (the login' "$P" && _ok || _no "not loaded at setup, placed per screen, or dropped on a GPU reset"
case_ "keypress hides the pointer, a move, press or scroll shows it; nothing draws it while hidden (S73)"
grep -q '^+		cursorhide(group->keysyms\[0\]);' "$P" && _ok || _no "keypress hides the pointer"
[[ $(grep -c '^+	cursorshow();\|^+		cursorshow();' "$P") == 3 ]] && _ok || _no "move, press and scroll show the pointer"
[[ $(grep -c 'focused_client && !cursorhidden' "$P") == 2 ]] && _ok || _no "client cursor requests dropped while hidden"

done_
