#!/usr/bin/env bash
# tests/session/test_dwl_anim.sh — dwl's motion (src/dwl/dwl.patch, config.h; docs/design-system.md §11, S206:
# "all animations fresh, brand new, nothing at all from the old ones, smooth, complementing each other"): one
# family of five moves — the unroll and its roll-up (a window, a menu, a notice, a popup between its rods), the
# slide (a workspace, tiled windows making room), the roll (the lock, the saver), the circle (a theme switch) —
# on two curves, de 1 − (1 − p)³ for the desk and nagare (smootherstep) for the whole screen; stepped by the
# screen's own refreshes (the k-th frame at p = k·r/D, a missed refresh skipped), every edge a whole pixel and an
# object (a rod, a window's frame, a rim); only scene nodes moved and cut — nothing composed each frame but the
# circle's one quad. What a headless dwl on the GPU showed (23 Nov 2026, A2): every move 0 steps skipped in
# framestat --anim --strict (the unroll 180, the roll-up 140, the slide 180, the workspace 260, the lock 713/720
# and 597/600 ms first step to last, the circle 636/640), the circle's rim 2 px of the accent, centred on
# (960, 540); kept here as the code that does it, with the old motions' code gone.
. "$(dirname "$0")/../lib/harness.sh"

P=$REPO/src/dwl/dwl.patch CH=$REPO/src/dwl/config.h
added() { sed -n "/^+$1(/,/^+}/p" "$P"; }

case_ "config.h and config.def.h: on; the unroll 180 ms and its roll-up 140, tiled windows making room 180, a workspace 260, the lock down 720 and up 600, the circle 640 (S206.4); no wave, no unroll/rollup pair of their own"
for c in "$(cat "$CH")" "$(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//')"; do
  grep -q '^static const int animations *= 1;' <<<"$c" && grep -q "^static const unsigned int anim_open_ms *= 180;" <<<"$c" \
    && grep -q "^static const unsigned int anim_close_ms *= 140;" <<<"$c" && grep -q "^static const unsigned int anim_slide_ms *= 180;" <<<"$c" \
    && grep -q "^static const unsigned int anim_tag_ms *= 260;" <<<"$c" && grep -q '^static const unsigned int anim_lock_ms *= 720;' <<<"$c" \
    && grep -q '^static const unsigned int anim_unlock_ms *= 600;' <<<"$c" && grep -q '^static const unsigned int anim_wash_ms *= 640;' <<<"$c" \
    && ! grep -q 'anim_tag_wave\|anim_unroll_ms\|anim_rollup_ms\|anim_hop\|anim_fall\|anim_motion\|anim_rise\|anim_drift' <<<"$c" && _ok || _no "animations, anim_*_ms"
done
case_ "the two curves: de 1 − (1 − p)³ (the desk: the unroll, the roll-up, the slide), nagare p³(6p² − 15p + 10) (the whole screen: the roll, the circle); no spring, no bounce, no linear move, no cell grid"
has "$(added de)" 'return 1.0 - (1.0 - p) * (1.0 - p) * (1.0 - p);'
has "$(added nagare)" 'return p * p * p * (p * (p * 6 - 15) + 10);'
for gone in spring scrollopen scrollshut scrollshutat cellease smooth moncell tagsnap tagat tagwave tagspeed tagprogress mozaikushow cropshow clientdissolve layerdissolve dissolveshow dissolvebegin dissolvepass dissolveend dissolveok punchinit washnoise ghostclient ghosttree clienthide fadebuffer rollshow; do
  [[ -z $(added "$gone") ]] && _ok || _no "$gone() is still in the patch"
done
! grep -q 'Dissolve\|punchprog\|anim_tag_wave\|AnimOpen\|AnimIn\b\|AnimOut\|SLIDE_W\|stripwave\|stripv\b' "$P" && _ok || _no "a name of the old motions is left"

case_ "the frame clock: a move's start is set at its first frame, a refresh before it (the k-th frame at p = k·r/D: the first refresh after the event is k = 1), each frame drawn for the refresh it lands on (presentmon), a refresh missed skipped, the last exactly at rest; the next frame asked only while one runs (no timer)"
has "$(added animat)" '*t0 = at - monrefresh(m);'
has "$(added animat)" 'return ms > 0 ? MIN(1.0, MAX(0.0, (at - *t0) / ms)) : 1.0;'
has "$(added monrefresh)" 'return m->wlr_output->refresh > 0 ? 1e6 / m->wlr_output->refresh : 1000.0 / 60;'
grep -q '^+			animframe(m, at, held);' "$P" && grep -q 'm->shown_ms + m->refresh_ms \* ceil(' "$P" \
  && grep -q '^+	LISTEN(&wlr_output->events.present, &m->present, presentmon);' "$P" && grep -q 'm->refresh_ms = ev->refresh / 1e6;' "$P" \
  && grep -q '^+	if (left)$' <(added animframe) && ! grep -q 'animtick\|animtimer' "$P" \
  && _ok || _no "animations not frame-driven"
for t0 in 'c->animt0 = c->animlast = 0;' 'm->stript0 = m->striplast = 0;'; do grep -qF "$t0" "$P" && _ok || _no "$t0"; done
case_ "a new window unrolls only once it has drawn itself at its size (showclient from the commit that acks it): an app's window its own frame the edge (tiled: hairline and stair; floating: hairline, kanagu, shadow), its foot travelling down from closed (its two edges one on the other: the stairs' 12 px, the kanagu's 24); a popup (a warm or float window) between its two rods; the picture uncovered, never scaled"
grep -q '^+		showclient(c, 1);' "$P" && grep -q '^+	showclient(data, 0);' "$P" && _ok || _no "the unroll not tied to the acked first frame"
s=$(added showclient)
has "$s" 'animstart(c, AnimUnroll, 0);   /* (a warm window its key started, a popup: it unrolls) */'
has "$s" 'animstart(c, AnimUnroll, 0);   /* (an app'"'"'s window: its frame the edge; its first step set'
has "$(added rolledheight)" 'return popup ? MIN(h, 2 * ROD_T) : MIN(h, 2 * n);'
has "$(added drawnheight)" 'lo = rolledheight(ispopup(c), framestair(c) ? STAIR_N : KANAGU_N, h);' "closed: a tiled window's two stairs (12), a floating one's kanagu (24)"
has "$(added drawnheight)" 'return lo + (int)lround((h - lo) * unrollopen(c));'
has "$(added unrollopen)" 'return c->rollfrom + (1.0 - c->rollfrom) * de(c->animp);'
f=$(added applyframe)
has "$f" 'int w = c->geom.width, h = drawnheight(c), o = c->bw ? 1 : 0, j, dx = 0, dy = 0, dw = 0, dh = 0;'
has "$f" 'framelayout(w, h, o, st, r);'
has "$f" 'if (c->anim == AnimUnroll && ispopup(c))   /* (a popup is a scroll: its rods) */'
has "$f" 'scrollrods(&c->rods, c->scene, 0, 0, w, c->geom.height, unrollopen(c), 1.0);'
has "$f" 'wlr_scene_node_set_enabled(&c->scene_surface->node, 0);' "an empty cut: the picture off"
grep -q '^+	applyframe(c);$' <(sed -n '/^ resize(Client \*c/,/^ }/p;/^+resize(/,/^+}/p' "$P"; grep -A2 'the scene: the window at its place' "$P") && _ok || _no "a relayout mid-move is followed"
has "$(added warmanimok)" 'return animations && !locked && c && c->mon;'
has "$(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P")" 'animstart(c, AnimUnroll, 0);'
has "$(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P")" 'f = c->rolling ? ghostopen(c->rolling) : 0;' "shown again while it rolled up: it unrolls from there"

case_ "closed or put away: a ghost of its last pictures rolls up into its top edge (de), from as far as it was open, in that share of anim_close_ms — the same buffers kept by the scene, cut each frame (partcut: their own part of the buffer, never scaled), its frame and kanagu laid out where it ends (a popup between its rods); the window itself gone at once; one sliding away just goes"
g=$(added ghostscroll)
has "$g" 'g->ms = anim_close_ms * g->from;'
has "$g" 'g->scroll = 1, g->popup = ispopup(c), g->w = c->geom.width, g->h = c->geom.height, g->o = c->bw ? 1 : 0;'
has "$g" 'wlr_scene_node_for_each_buffer(&c->scene_surface->node, ghostbuffer, g);'
has "$g" 'g->kanagu[i] = wlr_scene_buffer_create(g->tree, c->kanagu[i]->buffer)'
a=$(added ghostapply)
has "$a" 'double open = g->from * (1.0 - de(t));'
has "$a" 'int n = g->stair ? STAIR_N : KANAGU_N, lo = rolledheight(g->popup, n, g->h);'
has "$a" 'framelayout(g->w, hv, g->o, g->stair, r);' "a closing window's frame the one it wore"
has "$g" 'g->stair = c->stair;'
has "$a" 'ghostcut(g, &(struct wlr_box){ g->o, g->o, g->w - 2 * g->o, MAX(hv - 2 * g->o, 0) });'
has "$a" 'scrollrods(&g->rods, g->tree, 0, 0, g->w, g->h, open, 1.0);'
has "$(added ghostopen)" 'return g->from * (1.0 - de(animnow(g->t0, g->ms)));'
p=$(added partcut)
has "$p" 'wlr_fbox_transform(&t, &n, wlr_output_transform_invert(b->transform), 1, 1);'
has "$p" 'wlr_scene_buffer_set_dest_size(b, v.width, v.height);'
has "$(added ghostbuffer)" 'wlr_scene_buffer_create(g->tree, b->buffer)'
has "$(added ghostbuffer)" 'n->point_accepts_input = ghostinput;'
u=$(cat "$P")   # (upstream functions: their lines in the hunks)
has "$u" 'if (c->scene->node.enabled && !c->awaitmap && VISIBLEON(c, c->mon) && c->anim != AnimTag'
has "$u" 'ghostscroll(c, c->anim == AnimUnroll ? unrollopen(c) : 1.0);'
w=$(added warmhide)
has "$w" 'f = c->anim == AnimUnroll ? unrollopen(c) : 1.0;'
has "$w" 'ghostscroll(c, f);'
has "$w" 'wlr_scene_node_set_enabled(&c->scene->node, 0);'
has "$(added ghostfree)" 'g->of->rolling = NULL;'
lacks "$(sed -n '/^+warmshow(Client \*c)$/,/^+}/p;/^ warmshow(Client \*c)$/,/^ }/p' "$P")" "ghostscroll" "shown: never a ghost"
case_ "cheap (§11): an unroll, a roll-up, a slide and the roll only move and cut scene nodes and size the rods' rects — no buffer of their own, no shader; the circle one quad over its cover; dwl linked with glesv2 for it"
for fn in applyframe layerroll ghostapply lockroll ghostscroll ghostrollup; do
  lacks "$(added $fn)" 'wlr_renderer_begin_buffer_pass' "$fn composes a picture"
done
[[ $(grep -c '^+.*wlr_renderer_begin_buffer_pass' "$P") == 4 ]] && _ok || _no "a buffer pass other than the kanagu's, the cover's, the circle's frame and the login's picture (once, at setup)"
grep -q '"XLIBS=xcb xcb-icccm pixman-1 glesv2"' "$REPO/lib/manifest.sh" && grep -q 'XLIBS="xcb xcb-icccm pixman-1 glesv2"' "$REPO/tools/hl-dwl.sh" && _ok || _no "glesv2"
has "$(added animok)" 'return animations && !locked && c && c->mon && !c->isfullscreen'
case_ "fittings on every framed window: four scene buffers per window over its frame (never under the pointer), the art composed once per theme (kanagubuild), the inks from dwl.colors; they ride an unrolling window's foot"
has "$(added kanagubuild)" 'kanagubuf[k] = fittingpicture(k, KANAGU_N, kanagu_art);'
has "$(added kanagubuild)" 'stairbuf[k] = fittingpicture(k, STAIR_N, stair_art);'
has "$(added fittingpicture)" 'struct wlr_buffer *buf = ownbuffer(n, n);'
has "$(added applyframe)" 'struct wlr_box b = { j & 1 ? w - n : 0, j & 2 ? h - n : 0, n, n };'
grep -q 'c->kanagu\[i\]->point_accepts_input = ghostinput;' "$P" && _ok || _no "a fitting takes the pointer"
has "$(added ghostapply)" 'i & 2 ? hv - n : 0);' "a closing window's fittings ride its foot"
case_ "S221 (his pick A, 6 Dec 2026): a tiled window wears the bar's frame — the corner pixels drawn, the stair 4 3 2 1 a pixel inside in yellow, no shadow; a floating one (a rule, Super+Shift+Space, the floating layout) keeps the kanagu and the shadow, changed in the same frame"
has "$(added framestair)" 'return !c->isfloating && c->mon && c->mon->lt[c->mon->sellt]->arrange;'
f=$(added applyframe)
has "$f" 'int st = framestair(c), n = st ? STAIR_N : KANAGU_N;'
has "$f" 'wlr_scene_buffer_set_buffer(c->kanagu[j], st ? stairbuf[j] : kanagubuf[j]);'
l=$(added framelayout)
has "$l" 'const int e = sq ? 0 : o, s = sq ? 0 : o;' "square: the top and bottom lines whole, no shadow"
has "$l" '{ e, 0, w - 2 * e, o }, { e, h - o, w - 2 * e, o },'
has "$l" '{ o, h, (w - 1) * s, s }, { 2 * o, h + 1, (w - 1) * s, s }, { w, 2 * o, s, (h - 2) * s },'
has "$(grep -A1 '^+static const char \*const stair_art' "$P")" '"......", "......", "..yyyy", "..yyy.", "..yy..", "..y..."' "the stair: 4 3 2 1 from 2,2"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" 'if (!strcmp(key, "stair")) {' "the stair's ink from dwl.colors"
for t in dark light; do
  y=$(sed -n 's/^@define-color yellow *#\([0-9a-f]*\);/\1/p' "$REPO/configs/home/.config/fedokawaii/themes/$t/waybar.css")
  eq "$(sed -n 's/^stair //p' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")" "${y:-none}" "$t: the windows' stair the bar's yellow"
done
eq "$(sed -n 's/^stair //p' "$REPO/configs/home/.config/fedokawaii/themes/dark/dwl.colors") $(sed -n 's/^stair //p' "$REPO/configs/home/.config/fedokawaii/themes/light/dwl.colors")" "e2b540 986f2d" "the inks he said yes to (mock A)"

case_ "a workspace move slides (de, anim_tag_ms): the next lies a screen's width beyond the one in front, a higher one on the right; every window of both one body, moved by the same pixels each refresh (one number for the strip: stripmove), each with its frame; a switch during a move goes on from where the strip stands, at the full duration; a window on both stays"
has "$(added stripmove)" 'return (int)lround(m->stripd * de(p));'
has "$(added tagdx)" 'return c->tagx0 + stripmove(c->mon, c->animp);'
s=$(added stripstart)
has "$s" 'int done = m->stripon ? stripmove(m, animnow(m->stript0, anim_tag_ms)) : 0;'
has "$s" 'm->stripx0 = front + dir * m->m.width;'
has "$s" 'm->stripd = -m->stripx0;'
has "$(added animframe)" 'c->animp = c->anim == AnimTag ? m->stripp : animat(m, &c->animt0, now, animlen(c));'
has "$(added applyframe)" 'dx = tagdx(c);'
v=$(sed -n '/^[ +]view(const Arg \*arg)$/,/^[ +]}$/p' "$P")
has "$v" 'animstart(c, AnimTag, c->tagx0 + done);'
has "$v" 'animstart(c, AnimTag, 0);'
has "$v" 'animstart(c, AnimTag, m->stripx0);'
has "$v" '__builtin_ctz(now) > __builtin_ctz(was)'
grep -q 'tagleaving(\*pc)' "$P" && _ok || _no "a window sliding away is not under the pointer"

case_ "tiled windows making room slide (de, anim_slide_ms) from where they are drawn to their places, starting with the event (whole pixels)"
f=$(added applyframe)
has "$f" 'slidenow(c, &dx, &dy, &dw, &dh);'
has "$(added slidenow)" 'double k = 1.0 - de(c->animp);'
has "$(added slidenow)" '*dw = (int)lround((c->slidex + c->slidew) * k) - *dx;'
has "$(added slidenow)" '*dh = (int)lround((c->slidey + c->slideh) * k) - *dy;'
has "$(cat "$P")" 'c->anim == AnimSlide ? MAX(c->geom.width, c->geom.width + c->slidew) : c->geom.width,'
has "$(cat "$P")" 'c->slidew = from.width - c->geom.width, c->slideh = from.height - c->geom.height;'
has "$(added animlen)" 'return c->anim == AnimUnroll ? anim_open_ms : c->anim == AnimSlide ? anim_slide_ms : anim_tag_ms;'
case_ "layer surfaces by namespace (config.h layeranims): menus, dialogs and notices unroll (de, 180) and roll up (140), a menu mounted; the saver out 600 (the lock's roll); the level display and anything else at once (config.def.h the same table)"
for c in "$(cat "$CH")" "$(sed -n '/^+++ b\/config.def.h/,/^--- /p' "$P" | sed 's/^+//')"; do
  grep -Eq '^	\{ "kawa-panel", +180, +140, +1 \},' <<<"$c" && grep -Eq '^	\{ "kawa-dialog", +180, +140, +0 \},' <<<"$c" \
    && grep -Eq '^	\{ "notifications", +180, +140, +0 \},' <<<"$c" && grep -Eq '^	\{ "kawa-saver", +0, +600, +0 \},' <<<"$c" \
    && _ok || _no "layeranims"
done
lacks "$(sed -n '/^static const LayerAnim layeranims/,/^};/p' "$CH")" '"kawa-level"' "the level display: no entry — at once, in and out"
lacks "$(sed -n '/^static const LayerAnim layeranims/,/^};/p' "$CH")" '"kawa-dim"' "no dim layer (the power menu dims nothing: v9-spec 4)"
case_ "a layer surface unrolls live (layerroll): its own surface tree cut where the scroll is open (the scene's clip), its foot (the frame's last ROLL_FOOT rows) a twin of its picture under the cut, its two rods over it; at its end the cut taken off; put away, a ghost rolls up from as far as it had unrolled"
l=$(added layerroll)
has "$l" 'wlr_scene_subsurface_tree_set_clip(st, &(struct wlr_box){ 0, 0, W, top });'
has "$l" 'partcut(&l->footpart, &(struct wlr_box){ x, y + H - ROLL_FOOT, W, ROLL_FOOT }, hv - H);'
has "$l" 'scrollrods(&l->rods, l->scene->node.parent, x, y, W - 1, H - 2, de(p), 1.0);'
has "$(added layerstop)" 'wlr_scene_subsurface_tree_set_clip(st, NULL);'
has "$(added layermount)" 'scrollrods(&l->mount, l->scene->node.parent, box.x, box.y, box.width - 1, box.height - 2, 1.0, 1.0);'
u=$(cat "$P")
has "$u" 'from = de(animnow(l->animt0, l->la->in_ms));'
has "$u" 'l->la->mount ? 2 : 1);'
has "$u" 'rodsend(&l->mount);               /* (the ghost rolling up draws its rods from here) */'
grep -A4 '^@@ .* destroylayersurfacenotify(struct wl_list' "$P" | grep -q '^+	layerstop(l);' && _ok || _no "a layer surface destroyed mid-unroll leaves its foot and rods behind"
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
has "$(added layerroll)" 'hv = lo + (int)lround((H - lo) * de(p));'
has "$(sed -n '/^+rolledheight(/,/^+}/p' "$P")" 'return popup ? MIN(h, 2 * ROD_T) : MIN(h, 2 * n);'
grep -q '^+		int lo = MIN(g->box.height, 2 \* ROD_T), hv = lo + (int)lround((g->box.height - lo) \* open), top = MAX(hv - ROLL_FOOT, 0);$' "$P" \
  && _ok || _no "a panel's roll-up (ghostapply) counts its open height from 0, not from its rods closed"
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
  && grep -q 'if (c->mon == m && c->isfullscreen && (c->tags & (was | now)))' "$P" && _ok || _no "an exclusion is missing"
case_ "a move waits while its monitor is held for a window to draw its new size (its clock moved on: nothing lost to an unshown frame)"
grep -q '^+		held = pending && m->holding && !m->holdover;' "$P" && [[ $(grep -c 'animheld(' <(added animframe)) == 4 ]] \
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
case_ "the lock rolls down over the desktop (nagare, anim_lock_ms 720) once it has drawn itself, and up off it, the password right (nagare, anim_unlock_ms 600): a ghost of each screen's lock, its picture never moved, scaled or faded, cut at a 12-row lacquer rod with gold ends; the lock and its ground out of sight until it is down — never over a desktop locked already, nor under the saver"
has "$(cat "$P")" 'anim_unlock_ms, 1.0, 3);'
grep -q '^+						anim_lock_ms, 1.0, 4);$' "$P" && grep -q '^+			if (m->lockroll && m->lock_surface->surface->data)$' "$P" && _ok || _no "the lock coming"
f=$(added lockroll)
grep -q '^#define LOCK_ROD 12$' <(sed 's/^+//' "$P") && has "$f" 'int foot = (int)lround((h + LOCK_ROD) * open) - LOCK_ROD, top = foot < 0 ? 0 : foot > h ? h : foot, i, y;'
has "$f" 'static const int rows[6] = { 1, 2, 4, 2, 2, 1 };'
has "$f" 'static const float gold[3] = { 226 / 255.f, 181 / 255.f, 64 / 255.f };'
has "$f" 'ghostcut(g, &(struct wlr_box){ x, g->box.y, w, top });'
has "$f" 'rodpart(&g->rods, g->tree, 7, 0, x + w - 8, g->box.y + foot + 1, 8, LOCK_ROD - 2, gold, 1.0);'
has "$(added ghostapply)" 'lockroll(g, g->rollup == 4 ? nagare(t) : 1.0 - nagare(t));'
grep -q '^+		m->lockroll = !locked && animations && !saverup(m);' "$P" \
  && grep -q '^+	if (g->rollup == 4 && cur_lock) {' "$P" && grep -q '^+	if (g->rollup == 4 && locked) {' "$P" && _ok || _no "the scroll coming down on locking"
grep -q '^+		m->lockhold = 1, m->lockroll = 0;' "$P" && _ok || _no "never over a locked desktop"
case_ "the screensaver leaves as the lock's roll (600 ms); over the lock — the same picture, awake — at once"
grep -Pzq '\+		if \(l->saver\) \{\n(\+.*\n){2}\+			if \(!locked\)\n\+				ghostrollup\(l->mon, l->scene, l->scene->node.parent, l->la->out_ms, 1.0, 3\);' "$P" && _ok || _no "the saver's leaving"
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
case_ "the circle (a theme switch, a new ground — kawa-wash): config.h 640 ms, a cover never told to go goes after 3 s"
grep -q '^static const unsigned int anim_wash_ms *= 640;' "$CH" && grep -q '^static const unsigned int anim_wash_hold_ms *= 3000;' "$CH" \
  && _ok || _no "anim_wash_ms, anim_wash_hold_ms"
case_ "the circle's cover: each screen composed once, as the scene draws it, up to its own layer (LyrWash: over the desktop, under the drag icon, the lock and the saver) — what was going away lifted above it first (ghostlift) — then \"covered\" into the caller's fifo"
grep -q '^+	LyrIMPopup, LyrWash, LyrWashOver, LyrBlock, LyrSaver, NUM_LAYERS }; ' "$P" \
  && grep -q 'if (node == &layers\[LyrWash\]->node)' <(added washcover) && grep -q 'washwalk(pass, node, -m->m.x, -m->m.y);' <(added washcover) \
  && grep -q 'wlr_scene_node_reparent(&g->tree->node, layers\[LyrWashOver\]);' <(added ghostlift) \
  && [[ $(grep -n 'w->on = 1;' <(added washcover) | cut -d: -f1) -lt $(grep -n 'ghostlift(g);' <(added washcover) | cut -d: -f1) ]] \
  && grep -q 'wlr_scene_buffer_set_buffer(w->node, w->snap);' <(added washcover) \
  && grep -q '!animations || !drw || !wlr_renderer_is_gles2(drw) || locked || !m->wlr_output->enabled' <(added washcover) \
  && _ok || _no "the cover"
w=$(sed -n '/^+washreply(/,/^+}/p' "$P")
has "$w" 'strncmp(path, run, n) || path[n] != '"'"'/'"'"' || strstr(path, "/../")' "the answer only into the runtime folder"
has "$w" 'O_WRONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW' "never blocking on a fifo no one reads"
has "$w" 'S_ISFIFO(st.st_mode) && st.st_uid == getuid()' "a fifo of this user's"
case_ "the circle: the new mood grows from the screen's centre (960, 540 at 1920 × 1080) until it covers the farthest corner, on nagare over anim_wash_ms; each pixel wholly old or new by its centre; its rim 2 px of the new mood's accent (dwl.colors' focus); one quad of a GLES 2 shader over the cover"
f=$(sed -n '/^+washinit(/,/^+}/p' "$P")
has "$f" 'float d = distance(gl_FragCoord.xy, centre);'
has "$f" 'if (d >= r + rim) discard;'
has "$f" 'gl_FragColor = d < r ? vec4(0.0) : vec4(ink, 1.0);'
grep -q '^+#define WASH_RIM 2.0f' "$P" && _ok || _no "the rim: 2 px"
x=$(added washframe)
has "$x" 'cx = m->m.width / 2.0, cy = m->m.height / 2.0;'
has "$x" 'rmax = sqrt(cx * cx + cy * cy);'
has "$x" 'r = nagare(t) * rmax;'
has "$x" 't = animat(m, &w->t0, now, anim_wash_ms);'
has "$x" 'glUniform3f(washinku, focuscolor[0][0], focuscolor[0][1], focuscolor[0][2]);'
has "$(added animframe)" 'left |= washframe(m, now, held);' "driven by the screen's frames, held with the rest"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" 'if (!strcmp(key, "ink")) {' "the rods' ink from dwl.colors"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" '"kanagu_rivet"' "the kanagu brass from dwl.colors"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" 'if (!strcmp(key, "ink")) {' "the ink from dwl.colors"
has "$(sed -n '/^+loadcolours(/,/^+}/p' "$P")" '"kanagu_rivet"' "the kanagu brass from dwl.colors"
for t in dark light; do grep -q '^kanagu_rivet [0-9a-f]\{6\}$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors" && _ok || _no "$t: no kanagu in dwl.colors"; done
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
case_ "the pointer takes a theme switch's new pointer the moment the circle reaches it (washcursor), or as the circle ends; none waits without one"
has "$(sed -n '/^+reloadcursors(/,/^+}/p' "$P")" 'if (washing())' "under a cover: it waits"
has "$(added washframe)" '&& hypot(floor(cursor->x - m->m.x) + 0.5 - cx, floor(cursor->y - m->m.y) + 0.5 - cy) < r) {' "the circle at the pointer"
has "$(added washend)" 'if (washcursor && !washing()) {'
case_ "O41: the circle never reads the pointer's theme from disk in a step — read as the signal comes, under the cover (cursorready), only put in when the ink reaches the pointer; the theme it replaced freed after the circle (anim-check.sh: the switch with its SIGUSR1, no step skipped)"
has "$(added reloadcursors)" $'cursorready();\n+\t\twashcursor = 1;' "read under the cover"
c=$(added cursorready)
has "$c" 'washmgr = wlr_xcursor_manager_create(NULL, 24);'; has "$c" 'wlr_xcursor_manager_load(washmgr, m->wlr_output->scale);'
c=$(added cursorload)
has "$c" 'cursor_mgr = washmgr ? washmgr : wlr_xcursor_manager_create(NULL, 24);' "put in, not read"
has "$c" $'if (washing()) {\n+\t\twlr_xcursor_manager_destroy(washold);\n+\t\twashold = old;' "the old one freed after the circle"
has "$(added washend)" $'if (washold && !washing()) {\n+\t\twlr_xcursor_manager_destroy(washold);'
grep -q 'kill -USR1 "$me"; sleep 0.3' "$REPO/tools/anim-check.sh" && _ok || _no "anim-check's circle without the switch's SIGUSR1"
case_ "the fifo: \"wash cover PATH\", \"wash go\", \"wash drop\"; locking drops it; a GPU reset and a monitor going end it"
has "$(sed -n '/^+warmcmd(/,/^+}/p' "$P")" 'washcmd(line + 5);'
c=$(added washcmd)
has "$c" 'wl_event_source_timer_update(washtimer, any ? anim_wash_hold_ms : 0);'; has "$c" 'washtimeout(NULL);'; has "$c" 'washdrop();'
grep -q '^+	washdrop();                       /\* (under the lock: nothing to wash) \*/' "$P" && _ok || _no "locking drops it"
grep -q '^+	washprog = 0;' "$P" && grep -q '^+	washend(m);' "$P" && _ok || _no "GPU reset, monitor gone"
# the stepped clock (tools/motion-exact.sh) only in a test build: nothing of it in the shipped dwl's make
[[ $(grep -c '^+#ifdef ANIM_STEPCLOCK' "$P") == 2 ]] && _ok || _no "the stepped clock's two places, each behind ANIM_STEPCLOCK"
grep -q 'ANIM_STEPCLOCK' "$REPO/lib/manifest.sh" "$REPO/setup.sh" "$REPO/theme.sh" && _no "the stepped clock in a real build" || _ok

case_ "§11 login → desktop: the greeter's last picture (KAWA_LOGIN_PICTURE, read once and deleted, its variable not handed on) over it all from dwl's first frame, on each screen in its middle, never under the pointer; once the bar is drawn it rolls up on the lock's rod (nagare, anim_unlock_ms 600), 5 s without a bar all the same; animations off, locked or a GPU reset: gone at once"
f=$(added loginload)
has "$f" 'if (fscanf(f, "kawa-login %d %d", &w, &h) == 2 && fgetc(f) =='
has "$f" 'tex = wlr_texture_from_pixels(drw, DRM_FORMAT_XRGB8888, w * 4, w, h, px);'
has "$f" 'unlink(path);'
has "$f" 'unsetenv("KAWA_LOGIN_PICTURE");'
grep -q '^+#define LOGIN_HOLD_MS 5000$' "$P" && _ok || _no "no guard for a bar that never comes"
has "$(added loginplace)" 'b->point_accepts_input = ghostinput;'
f=$(added logingo)
has "$f" 'if (roll && animations && !locked && m->wlr_output->enabled)'
has "$f" 'ghostrollup(m, m->login, layers[LyrBlock], anim_unlock_ms, 1.0, 3);'
grep -Pzq '\+	if \(!l->mapped && layer_surface->surface->mapped && !l->saver\n\+			&& layer_surface->current.exclusive_zone > 0\)\n\+		logingo\(1\);' "$P" && _ok || _no "the bar's mapping does not start it"
grep -q '^+	loginload();' "$P" && grep -q '^+		loginplace(m);$' "$P" && grep -q '^+	logingo(0);' "$P" && _ok || _no "not loaded at setup, placed per screen, or dropped on a GPU reset"
case_ "keypress hides the pointer, a move, press or scroll shows it; nothing draws it while hidden (S73)"
grep -q '^+		cursorhide(group->keysyms\[0\]);' "$P" && _ok || _no "keypress hides the pointer"
[[ $(grep -c '^+	cursorshow();\|^+		cursorshow();' "$P") == 3 ]] && _ok || _no "move, press and scroll show the pointer"
[[ $(grep -c 'focused_client && !cursorhidden' "$P") == 2 ]] && _ok || _no "client cursor requests dropped while hidden"

done_
