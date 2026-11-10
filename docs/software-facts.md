# Software facts (S48)

Rule (CLAUDE.md): a fact about software is read from the first-party source on the day, with its URL.
Third-party pages and memory are leads only. Columns: item, ours, latest stable, source, checked on, finding.

## Pinned release downloads (lib/upstream.sh) — audited 2026-11-10

Source for every row: `git ls-remote --tags` of the project's own repository (the URL in the row) and,
where marked R, `gh api repos/<repo>/releases/latest` (the project's GitHub releases).

| Item | Ours | Latest stable | Source | Checked | Finding |
|---|---|---|---|---|---|
| lazygit | 0.66.3 | v0.66.3 (R, 2026-11-07) | https://github.com/jesseduffield/lazygit/releases | 2026-11-10 | was 0.66.2: pin, sha256, key file and guide moved to 0.66.3 (fixes only; keybinding docs unchanged per the compare view) |
| xdg-desktop-portal-termfilechooser | v1.4.3 | v1.5.0 (R, 2026-10-24) | https://github.com/hunkyburrito/xdg-desktop-portal-termfilechooser/releases | 2026-11-10 | BEHIND: 1.5.0 fixes a command injection (#78). Not bumped here: tests/menus/portal.py emulates 1.4.3 and the pin needs the tag's commit ed89c164c28f353d636a8ac68c7e35ce37f882bd checked in a build. Plan row s48d |
| yazi | v26.9.1 | v26.9.1 (R, 2026-09-01) | https://github.com/sxyazi/yazi/releases | 2026-11-10 | current |
| bluetui | v0.8.2 | v0.8.2 | https://github.com/pythops/bluetui/tags | 2026-11-10 | current |
| herdr (TUI) | v0.9.5 | v0.9.5 | https://github.com/herdrdev/herdr/tags | 2026-11-10 | current |
| herdr-app (native desktop app) | not installed | v0.1.14, tag only (no GitHub "latest" release: the API answers 404) | https://github.com/herdrdev/herdr-app/tags | 2026-11-10 | weighed in S47.C; its release file and checksum still to be read from herdr.dev |
| LocalSend | v1.18.2 | v1.18.2 | https://github.com/localsend/localsend/tags | 2026-11-10 | current |
| UDEV Gothic | v2.2.0 | v2.2.0 | https://github.com/yuru7/udev-gothic/tags | 2026-11-10 | current |
| Satty | v0.22.0 | v0.22.0 | https://github.com/gabm/Satty/tags | 2026-11-10 | current |
| Syncplay | v1.7.6 | v1.7.6 | https://github.com/Syncplay/syncplay/tags | 2026-11-10 | current |
| Stoat (for-desktop) | v1.5.4 | v1.5.4 | https://github.com/stoatchat/for-desktop/tags | 2026-11-10 | current |
| dwl | v0.9 | v0.9 | https://codeberg.org/dwl/dwl/tags | 2026-11-10 | current (v0.9 is the newest tag) |
| ble.sh | commit d81fd54 | v0.4.0-devel3 is the newest tag; the project's master is the maintained line | https://github.com/akinomyoga/ble.sh/tags | 2026-11-10 | by design a commit (guide §27.7) |

## Not yet audited (honest list)

Still to do, one pass each, in later passes: Fedora packages against their upstreams (PACKAGES.md "F" rows),
COPR/vendor rows (Helium, Claude Code), every "has no X / only does Y" sentence in README, docs/, the lessons,
configs comments and tools/. Until a row above exists for an item, its version is unverified for S48.
