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
