# s128 — keep, merge or remove (decided Thu 19 Nov by rule: opened by name = keep; a helper or duplicate = hide or merge)

## Launcher entries (~/.local/share/applications)

| id | name | decision |
|---|---|---|
| Blasphemous | Blasphemous | keep |
| btop | System monitor | keep |
| claude-code-url-handler | Claude Code URL Handler | hidden already |
| foot-server | Foot Server | hidden already |
| foot | Foot | hidden already |
| footclient | Terminal | hidden: Super+Return opens it |
| kawa-agents | Agents | keep |
| kawa-asobi | ASOBI | hidden already |
| kawa-backup | Backup | hidden: quick settings, more, backup |
| kawa-bluetooth | Bluetooth | hidden: quick settings, more, devices |
| kawa-books | Books | keep |
| kawa-calc | Calculator | keep |
| kawa-chess | Chess | hidden already |
| kawa-clip | Clipboard | hidden: Super+V |
| kawa-disk | Disk usage | keep |
| kawa-dojo | Dojo | keep: reached by Super+U too; entry stays (opened by name) |
| kawa-edit | Editor | keep |
| kawa-file | File tools | keep: the only way to choose files first (Super+D works on what you copied) |
| kawa-files | Files | keep |
| kawa-git | Git | keep |
| kawa-learn | Lessons | hidden already |
| kawa-mixer | Volume mixer | hidden: Super+A, then x |
| kawa-network | Network | hidden: quick settings, network |
| kawa-notes | Notes | keep |
| kawa-play | Play in mpv | hidden already |
| kawa-prowlarr | Prowlarr | keep |
| kawa-tables | Tables | keep |
| kawa-torrents | Torrents | keep |
| kawa-typing | Typing | hidden already |
| kawa-wallpaper | Wallpaper | hidden: Super+W, and quick settings, more |
| localsend | LocalSend | keep |
| mpv | mpv Media Player | hidden already |
| nvim | Neovim | hidden already |
| org.mozilla.firefox | Firefox | keep |
| org.pwmt.zathura | Zathura | hidden already |
| qt6ct | Qt6 Settings | hidden already |
| spotify | Spotify | keep |
| stoat | Stoat | keep |
| syncplay | Syncplay | keep |
| visidata | VisiData | hidden already |
| jellyfin | Jellyfin | keep (S204.2) |
| jellyfin-names | how to name files | keep (S204.2b: its second line) |

The rule (S128.1, test_launcher's `~` entries): an entry is listed for an app he opens by its name; a setting or a helper
with a home of its own — a chord of the key sheet, a row of quick settings — is not, and the test holds that home to be there.
Before, on this PC (Tue 24 Nov, Gio's list): 34 — Agents, Backup, Bluetooth, Books, Calculator, Clipboard, Disk usage, Dojo,
Editor, File tools, Files, Firefox, Git, how to name files, Jellyfin, LACT, LibreOffice Calc, Impress and Writer, LocalSend,
Network, Notes, Prowlarr, qBittorrent, Spotify, Stoat, Syncplay, System monitor, Tables, Terminal, Torrents, Volume mixer,
Wallpaper, Xournal++. After: 27 — the same less Backup, Bluetooth, Clipboard, Network, Terminal, Volume mixer, Wallpaper
(qBittorrent and the LACT, LibreOffice and Xournal++ entries are their packages'; qBittorrent is his own install).

## Keys

86 lines of `configs/home/.config/fedokawaii/keybinds.txt`: keep all; each is on the cheat sheet, none duplicates another (no change).

## Settings

Quick settings 25 actions (bin/kawa-quick), FreeSync already removed (S182): keep.

## Settings keys (fedokawaii.conf, read Sat 5 Dec from the file itself)

| key | decision |
|---|---|
| USERNAME, GPU, SSH_SERVER | keep: install-time facts nothing else knows |
| MONITOR_HZ, KB_LAYOUTS, KB_TOGGLE, TIMEZONE | keep: his machine's values, one place (the config's "settings" row) |
| WEATHER_CITY, NIGHT_LIGHT | keep: two keys, two jobs (a name shown, a latitude:longitude used); kawa-weather says so when unset |
| THEME | keep: only what a new install starts in |
| WALLPAPER_PACK | keep: the one 590 MB choice |
| BOOT_MENU_SECONDS | keep |
| DNF_PARALLEL | keep: one number, a real limit on slow lines |
| BACKUP_TARGET, BACKUP_REMIND_DAYS | keep: the backup's two knobs (0 = off) |
| DWL_*, TFC_*, MAKO_*, FOOT_*, YAZI_*, BLUETUI_* (tag and commit) | keep: pins, the tag must resolve to the commit; not settings to touch, no menu shows them |

No key is merged or removed: none repeats another, and each has a reader (grep of bin, lib, setup.sh, theme.sh).

## The config's rows (bin/kawa-config, 21 rows under 5 headings)

| row | decision |
|---|---|
| look: colours, bar, bar look, icons, notices, menus-launcher, transparency | keep; bar and bar look are two files (config.jsonc, style.css), one job each: left apart, a merged row would open two files |
| use: keys, terminal, shell, files, drives, autostart | keep: each opens one file that is the setting |
| system: settings, packages, yours alone | keep |
| history: what changed, history, apply, update fedokawaii | keep: the copy's whole loop (see, commit, apply, pull) |
| help: learn | keep |

## Menus, one line each (bin/kawa-calendar, -timer, -drives, -downloads, -record, -sharesound)

| menu | decision |
|---|---|
| calendar (Super+C, the date) | keep: month grid, no extra rows |
| timer (the time) | keep: 5 10 25 45 60 min, stopwatch, cancel only while one runs |
| drives (the bar's mark, yazi M) | keep: appears only while a drive is plugged in; eject the one action |
| downloads (the bar's mark) | keep: hidden while nothing comes in; one row a download, torrents last |
| record (Super+Shift+R) | keep: screen or region, sound or none; stop is the same key |
| sound sharing (quick settings row) | keep: its one row, no menu of its own |
| quick settings, second page | keep (25 actions above) |

Verdict: keep all; nothing to remove from code, config, docs, tests or keys. Sources: the files named, read Sat 5 Dec 2026.

## Super+U

6 rows (bin/kawa-system): keep.

## Counts, before (v2026.11.13) and after (S154.5)

| screen | before | after |
|---|---|---|
| Super+U | 26 rows on five tabs: status, verify, repair, drift, change the desktop, asobi, the theme anew, settings, reminders, log, inventory · update, held back · go back, a file back · back up now, restore, the drive, before you wipe, the installer, bring back · lessons, chess, typing, keys | 6: update, undo last update / learn, typing, chess, play (the others: row su2 names each one's home) |
| the lessons' room | 9: start, lessons, review, the week, progress, badges, concept map, first tour, handbook, each with its bare letter, a footer | 5: start, lessons, review, progress, handbook (the first tour a sixth until it was seen); the week w, the badges b, the map m, the tour f by their letters (Super+/); no footer |
| ASOBI | 7: enter, bottles, close, snapshot now, reset to a snapshot, disk use, drop folder, and a page of snapshots | 2 and the games: enter, install a game (close while it runs) |
| quick settings | 20 rows in five sections | 7, and more: its second page |
| the launcher | 46 entries (row s141) | 27 (above) |

## The launcher, pixel by pixel (S141.3)

| element | asked | outcome |
|---|---|---|
| the frame (rods, hairline, brass corners) | every panel's one frame (v9-spec 1.4) | keep |
| the inset and its 1 px rule | where what you type stands | keep |
| the find sign | says the inset is a search, with no placeholder word | keep |
| the block cursor | where the next letter goes | keep |
| a row's icon | found by eye before its name is read | keep |
| a row's name | what it is | keep |
| the band and the pointer | what Enter starts (the one cursor) | keep |
| a sum's "copy" | what Enter does there, not what it does elsewhere | keep |
| the heading and its rule, the counts, the ten fixed rows | said nothing | removed (S141) |
