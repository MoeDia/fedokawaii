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
