# Round 29 — report to the owner (p01, Fri 20 Nov 2026)

You look before any release. Tags so far: v2026.11.18, v2026.11.19. Shots: `~/.local/share/r29/report/gallery-index.png`
(contact sheet, 29 surfaces; dark and light shots in `/dev/shm/r29/gallery/{dark,light}/`).

| Area | Checked | Passed | Failed | Fixed / moved |
|---|---|---|---|---|
| Whole test suite (k1) | 189 files | 181 | 8 (Wed 18 Nov run): lessons_course, status, report_rows, report, torture, verify, autostart, keybinds_meaning | report, torture, report_rows fixed since (t05, m01); lessons_course and status are test-side, in ROUGH.md |
| Gallery (k2) | 29 surfaces x 2 themes | all open and shot | none | login/boot/splash/installer shots need the ISO VM |
| Measuring (k3) | 17 shots x 2 themes | centred ones 0.0 off; air 8 px on quick and calendar | 1 FAIL line (notice: left 18, right 163, text left-aligned by design); btop 11 px cell grid | listed, not broken |
| Function sweep (k4) | 23 surfaces, dark | 23 ok | 0 | bar-element clicks not swept (ROUGH.md) |
| Release (r01) | tag + ISO built, VM install | green after the 0755-home fix in `kawa-carry back` | — | fixed with a test |
| Design rows (w1-w6, va-vn) | done in the plan | done | — | iris centre on other wallpapers, boot/login scene: after release |
| Audit rows a01-a17, v01, i04, i10 | by script instead | — | — | moved after release (docs/ROUGH.md) |
| Not started | s140 ultrareview, s153 feature list, r02 PC update, r03 tooling removal, asobi games (S193-S195), firewall port 6881 and the security check (S196) | | | waits for your look |

What I would do next, in order: close port 6881 and the security check (S196), asobi games, the ultrareview
(your word), then r02 and r03.
