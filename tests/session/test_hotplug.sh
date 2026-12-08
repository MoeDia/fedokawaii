#!/usr/bin/env bash
# tests/session/test_hotplug.sh — a monitor dropping off the cable and coming back
# (src/dwl/dwl.patch): switched off at its button, or asleep long enough, the LG drops off
# HDMI and comes back as a new output. dwl crashed on that on 26 Oct 12:22 (configurex11
# read c->mon with no monitor there: the session ended, "a random restart"), and every time
# the monitor came back on tag 1. Kept here as the code that fixes it; the real thing — a test
# dwl on the other graphics card, its socket forced on and off by the kernel's own hotplug —
# is tools/hotplug-proof.sh (root), which the old dwl fails at its first check.
. "$(dirname "$0")/../lib/harness.sh"

P=$REPO/src/dwl/dwl.patch
added() { sed -n "/^+$1(/,/^+}/p" "$P"; }

case_ "an X11 window asking for a size while no monitor is there: configured as it asks (no c->mon read)"
grep -Pzq '\+			\|\| client_is_unmanaged\(c\) \|\| !c->mon\) \{\n[ +]		wlr_xwayland_surface_configure' "$P" \
  && _ok || _no "configurex11 guard"

case_ "the other paths that run with no monitor: focusmon/dirtomon, the move's snap, an animation's start"
grep -Pzq '\+	if \(!selmon\)\n\+		return NULL;' "$P" && grep -Pzq '\+	if \(!selmon\)    /\* \(every monitor off or gone\) \*/\n\+		return;' "$P" \
  && grep -q '^+		if (selmon) {   /\* (the edges it snaps to' "$P" \
  && grep -Pzq '\+animstart\(Client \*c, int kind\)\n\+\{\n\+	if \(!c->mon\)\n\+		return;' "$P" \
  && _ok || _no "NULL monitor guards"

case_ "kept under its name as it goes (cleanupmon → monkeep): tags, layouts, sizes, mode, focus, off"
f=$(added monkeep)
grep -q 'snprintf(k->name, sizeof(k->name), "%s", m->wlr_output->name);' <<<"$f" \
  && grep -q 'k->tagset\[0\] = m->tagset\[0\];' <<<"$f" && grep -q 'k->sellt = m->sellt;' <<<"$f" \
  && grep -q 'k->mfact = m->mfact;' <<<"$f" && grep -q 'k->refresh = m->wlr_output->current_mode->refresh;' <<<"$f" \
  && grep -q 'k->wassel = m == selmon;' <<<"$f" && grep -q 'k->off = m->asleep || !m->wlr_output->enabled;' <<<"$f" \
  && grep -Pzq '\+	monkeep\(m\);\n\+	washend\(m\);' "$P" && _ok || _no "monkeep"

case_ "its ghosts go with it, last: after its layer surfaces closed (each leaves one as it unmaps — a notice showing as the screen dropped off stayed, drawn by nothing, 2 Nov); the runtime check exists"
grep -Pzq ' 	closemon\(m\);\n(\+	[/ ]\*[^\n]*\n){3}\+	wl_list_for_each_safe\(g, gtmp, &ghosts, link\)\n\+		if \(g->mon == m\)\n\+			ghostfree\(g\);\n 	wlr_scene_node_destroy\(&m->fullscreen_bg->node\);' "$P" \
  && (($(grep -A1 '^+[[:space:]]*if (g->mon == m)$' "$P" | grep -c 'ghostfree(g);') == 1)) \
  && [[ -f $REPO/tools/regress/notice-unplug.sh ]] && bash -n "$REPO/tools/regress/notice-unplug.sh" && _ok || _no "the ghosts last"

case_ "back as it was (createmon): its tags and layout, the mode it had, the focus; one turned off stays off, asleep"
grep -q '^+		if (monkept\[i\].name\[0\] && !strcmp(monkept\[i\].name, wlr_output->name))' "$P" \
  && grep -q '^+		m->tagset\[0\] = k->tagset\[0\];' "$P" && grep -q '^+				m->wakemode = mode;' "$P" \
  && grep -Pzq '\+	if \(k && k->off\) \{\n\+		m->asleep = m->fresh = 1;' "$P" \
  && grep -Pzq '\+		if \(k->wassel && wlr_output->enabled\) \{\n\+			selmon = m;' "$P" \
  && grep -q '^+	if (child_pid > 0 && !m->fresh)' "$P" && _ok || _no "createmon restore"

case_ "lit by a key pressed, a button, a move — never by a key let go; at its mode, kawa-display as it lights"
f=$(added monpower)
grep -q 'if (on && !m->wlr_output->current_mode)' <<<"$f" && grep -q 'wlr_output_state_set_mode(&state, m->wakemode ? m->wakemode' <<<"$f" \
  && grep -q '"kawa-display", "--hotplug"' <<<"$f" && grep -Pzq '\+		if \(press\)\n\+			saverwake\(\);' "$P" \
  && grep -q '^+	saverinput(event->state == WL_KEYBOARD_KEY_STATE_PRESSED);' "$P" \
  && grep -q '^+	saverinput(event->state == WL_POINTER_BUTTON_STATE_PRESSED);' "$P" && _ok || _no "wake on press"

case_ "windows moved between monitors in a batch keep the focus order (monbatch): the focused one is focused again"
grep -Pzq '\+	if \(!monbatch\)\n\+		focusclient\(focustop\(selmon\), 1\);' "$P" \
  && (($(grep -c '^+[[:space:]]*monbatch = 1;' "$P") == 2)) && (($(grep -c '^+[[:space:]]*monbatch = 0;' "$P") == 2)) \
  && _ok || _no "monbatch"

case_ "back after it dropped off, its first picture waits for its wallpaper and bar, drawn and done (T02b: wlroots shows clients no output without a mode, so they are made anew only once it is lit)"
f=$(added monwhole) g=$(added wholearm) h=$(added wholesettle)
grep -q 'w |= WHOLE_WALL;' <<<"$f" && grep -q 'l->layer_surface->current.exclusive_zone > 0' <<<"$f" \
  && grep -q 'k->whole = m->fresh || m->wholehold ? m->whole : monwhole(m);' <<<"$(added monkeep)" \
  && grep -q 'holdmon(m, WHOLE_CAP_MS);' <<<"$g" && grep -qF 'm->lockhold = 1;                  /* (locked already: the lock at once) */' <<<"$g" \
  && grep -q 'WHOLE_SETTLE_MS' <<<"$h" && grep -q '^+#define WHOLE_CAP_MS 1000 ' "$P" \
  && grep -Pzq '\+		m->wakemode = NULL;\n\+		wholearm\(m\);' "$P" \
  && grep -Pzq '\+		if \(wlr_output->enabled\)    /\* \(lit by the cable; one kept dark: as it is woken\) \*/\n\+			wholearm\(m\);' "$P" \
  && grep -q '^+		if (m->wholehold == 1 && (monwhole(m) & m->whole) == m->whole && (!locked' "$P" \
  && grep -Pzq '\+		if \(l->mon->wholehold == 2 && part\)\n\+			wholesettle\(l->mon\);' "$P" \
  && grep -Pzq '\+	m->wholehold = 0;\n\+	wl_list_for_each\(c, &clients, link\)\n\+		if \(c->mon == m\)\n\+			c->resizeserial = 0;' "$P" \
  && _ok || _no "the whole-desktop hold"

case_ "the hold's settle waits only for new pictures of the wallpaper and the bar, its frames answered once a refresh, every way of lighting held (the master's T02b should-fixes 3 and 4)"
t=$(added wholetick) g=$(added wholearm)
grep -Pzq '\+		int part = !l->saver && \(layer_surface->current.layer\n\+					== ZWLR_LAYER_SHELL_V1_LAYER_BACKGROUND\n\+				\|\| layer_surface->current.exclusive_zone > 0\)\n\+				&& layer_surface->surface->current.committed & WLR_SURFACE_STATE_BUFFER;' "$P" \
  && grep -q 'wlr_layer_surface_v1_for_each_surface(l->layer_surface, heldframedone, &now);' <<<"$t" \
  && grep -q 'wl_event_source_timer_update(m->wholetick, m->wlr_output->refresh > 0' <<<"$t" \
  && grep -Pzq '\+		if \(m->wholehold\)\n\+			pending = 1;\n' "$P" \
  && grep -Pzq '\+	holdmon\(m, WHOLE_CAP_MS\);\n\+	if \(!m->holding\)\n\+		return;' "$P" \
  && grep -q 'wl_event_source_timer_update(m->wholetick, 1);' <<<"$g" \
  && grep -q '^+	m->wholetick = wl_event_loop_add_timer(event_loop, wholetick, m);' "$P" \
  && grep -q '^+	wl_event_source_remove(m->wholetick);' "$P" \
  && grep -Pzq '\+			m->wakemode = NULL;\n\+			wholearm\(m\);' "$P" \
  && _ok || _no "the settle, the paced frames, the client's light"

case_ "the runtime check exists and fails the old way: tools/hotplug-proof.sh (root, a free card)"
t=$REPO/tools/hotplug-proof.sh
[[ -f $t && -f $REPO/tools/xconf.c ]] && grep -q 'kill -USR1' "$t" && grep -q 'echo 1 >"$dbg/trigger_hotplug"' "$t" && grep -q 'focus $want_title · C at $want_c' "$t" \
  && grep -q "ok = s\[1\] == 'settled' and h\['F'\] == 0" "$t" && grep -q "dbus-run-session --config-file=\"\$T/bus.conf\" -- sh -c 'waybar -c \"\$1/bar.json\"" "$t" \
  && grep -q '"custom/late": { "exec": "sleep 0.04; echo late"' "$t" \
  && grep -q 'wl wlr-randr --output "$conn" --on --mode' "$t" && grep -q '"exclusive": false' "$t" \
  && grep -q '#custom-spin { animation: spin 0.5s linear infinite; }' "$t" && grep -q 'client gtklock -s "$T/lock.css"' "$t" \
  && grep -q "paced = h\['L'\] <= ms(s\[0\]) \* hz / 1000 + 15" "$t" && grep -q "h\['lock'\] <= h\['whole'\]" "$t" \
  && bash -n "$t" && _ok || _no "tools/hotplug-proof.sh"
done_
