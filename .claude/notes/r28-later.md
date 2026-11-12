# Round 28: rows cut at Wed 11 Nov 18:00 Dubai, for later (inbox S106.3)

Cut because each needs the VM, which is lane B's alone until the end-game (s66c2, s59d, s66d)
is done, and none is a must for the release. None was started: nothing is half-built.
Each is written so a later round can run it as it stands.

| id | task | what it needs | where it would start |
|---|---|---|---|
| s60d3 | break-it: full disk and no network in the VM; apply, update and lesson-save fail clearly, nothing corrupt | a fresh f45 VM; fill / with fallocate, cut the net (virsh domif-setlink) | tools/vm-run.sh; results beside .claude/notes/r28-s60-report.md |
| s60d4 | break-it: wrong clock (past and future) and corrupt configs and saves; a clear message or recovery, never a crash loop | the same VM; timedatectl set-ntp false + set-time; truncate configs and the Learn saves | as above |
| s60d5 | break-it: Super+Q spam and Super+U update plus rollback in the VM session | the VM's own dwl session, wtype | as above |
| s60d6 | 8 h soak in the VM (memory, fds, journal errors sampled) | 8 h of the VM as its own systemd-run --user unit | as above |
| s68b2 | VM baselines, the rest: Helium cold and warm (10 runs), Super+U update and rollback times (10 runs, seeded) | tools/perf-vm.sh, after r28-s68b's numbers | docs/performance.md |
| s68c | intensity in the VM: stress-ng, fio, a compile and Helium tabs under load, frame and latency metrics; launcher keys 20 times each | the VM, tools/perf-vm.sh | docs/performance.md |
| s68d | PC glass runs (only idle and locked, tools/away.sh, stop on input or hwmon crit): frames and press-to-glass, then the before/after table | his PC idle; PC rules of S68.4 | docs/performance.md |
| s69 | randomised performance and robustness testing: seeds logged, shuffled order, random conditions; 4 h monkey session and chaos runs | the VM, 4 h or more | a report beside r28-s60-report.md |

Not cut (musts, in this order): s60d2b (merge two finished branches), s66c2 (VM install with
GitHub blocked), s59d (release), S103 (Fable check), s104c (the rewrite), s66d (FINAL REPORT,
S-CLOSE, teardown). s60cx, s66c1b, s66c1c are finishing in their units.

## s67d6b, the mako D-Bus name: written up for later (inbox S107.2; Thu 12 Nov 2026)

The warning (dbus-broker-launch, each session start): `Service file '/usr/share/dbus-1/services/fr.emersion.mako.service' is not named after the D-Bus name 'org.freedesktop.Notifications'`.
Not harmless: it is a real spec mismatch, shown in every boot's journal (report NOTE-05).

Evidence, read 12 Nov 2026:
- Upstream installs that name on purpose: https://raw.githubusercontent.com/emersion/mako/master/meson.build (lines 114-116: `fr.emersion.mako.service.in` → `datadir/dbus-1/services`); no meson option to rename or skip it.
- Upstream's answer: https://github.com/emersion/mako/issues/429 (closed): "We can't change the filename, that would conflict with other notification daemons." The root is in dbus-broker and the D-Bus spec (a file per well-known name; several daemons can provide org.freedesktop.Notifications): https://github.com/bus1/dbus-broker/issues/339, /242, /39, /38.
- Fedora ships upstream's file as is: https://src.fedoraproject.org/rpms/mako/raw/rawhide/f/mako.spec (`%{_datadir}/dbus-1/services/fr.emersion.mako.service`); here `rpm -ql mako-1.11.0-1.fc44` lists it, its body is Name=org.freedesktop.Notifications, Exec=/usr/bin/mako, SystemdService=mako.service.

Why not fixed downstream this round: two tries (Tue 10 Nov, VM proofs red, rolled back) with rpm `%_netsharedpath` to skip Fedora's file plus our own `/usr/local/share/dbus-1/services/org.freedesktop.Notifications.service`. A clean install would take it, but an installed machine has to reinstall mako to drop the file, and that fails whenever its build has left the mirrors ("installed, but not available"); deleting the file by hand breaks `rpm -V`. The cut rule (S73) says never half-built.

What would fix it, for a later round: (a) mako built in setup (beside build_mako) installing only `org.freedesktop.Notifications.service`, replacing Fedora's package (one tool still: it is mako); or (b) `%_netsharedpath` from the first install on (the ISO sets the macro before dnf installs mako), with the reinstall only on the next mako update, so no reinstall of a vanished build is ever needed. (b) is smaller; it needs a VM proof of a clean install and of one mako update.

## s67h, Helium's 1 px lines: written up for later (inbox S107.2; Thu 12 Nov 2026)

The ask (S67.B2-4): Helium flat and square, its 1 px lines at 7:1 or more in both moods.
Measured on the built look (Tue 10 Nov, headless dwl, both moods): light #c8c7ab on its
surface 1.29:1 (tab list edge) and 1.51:1 (toolbar edge); dark #37322a 1.38-1.41:1.
Before shots (dark, light, top crops): `~/.local/share/r28/s67h-before/` (copied from /dev/shm/s67h/before).
No after shots: nothing could change the lines, so nothing shipped changed.

Evidence (chromium.googlesource.com, tag 157.0.8103.38 = Helium 0.21.1.1's Chromium, read 10 Nov 2026):
- `chrome/browser/ui/color/material_chrome_color_mixer.cc` (line 539): kColorToolbarContentAreaSeparator = kColorSysSurfaceVariant; `chrome/browser/ui/color/chrome_color_mixer.cc`: the other edge is AlphaBlend(icon, toolbar, 0x3A). Chromium mixes both itself.
- `ui/gtk/gtk_color_mixers.cc`: the GTK nodes Chromium samples in GTK mode; none feeds these two colours. Tried: GTK overrides on `separator.chromium` and `frame.chromium > border`, re-shot: unchanged, rolled back.

Why not fixed this round: the owner's rule is no patched build; GTK mode cannot reach the colours.

What would fix it, for a later round (questionnaire E66 asks him which): (a) Helium built with a
one-line colour mixer patch (kColorToolbarContentAreaSeparator and the tab list edge from the
theme's line token); or (b) a theme extension in place of GTK mode, with a light and a dark
build swapped by the theme switch (it loses live dark/light following). Widevine and screen-share
audio need a re-test after either.
