# The learning TUI: its library and its pictures (S63.A.4, s61d)

The owner (9 Nov, 14:17): learning is TUI only; "make the TUI support images and pixel art and all
that within the terminal, as best you can." S63.A.4: the TUI library is chosen by evidence from its
own docs (latest release, maintained, fast), preferring what the project already ships. Written
Tue 10 Nov 2026; every fact below was read that day from the source named next to it.

## Decision

**No TUI library: the project's own Python standard-library layer** (`termios`, `tty`, `select`), the
one kawa-chess, kawatype and kawa-torrents already run on. The learning TUI (s61e) uses one shared
`term.py` (made from the three copies, which have drifted 597 diff lines apart) and kawa-chess's
`canvas.py` sixel writer. **No new dependency** (nothing for the report's new-dependency list).

## Candidates, as read

| Option | Release and source | What it gives | Cost |
|---|---|---|---|
| Own layer (`kawa-chess/term.py` + `canvas.py`) | ships in this repo, Python stdlib only | Kitty keyboard protocol (real presses and releases), mode 2026 synchronized frames, theme and focus reports, sixel output from a palette canvas | import 7.3 ms (`perf_counter` around the import, 3 runs: 7.4, 7.4, 7.3) |
| Python `curses` (stdlib, ncurses) | `curses.version` 2.2 on this PC (Python 3.14.8) | windows, colour pairs, terminfo keys | 0.3 ms import, but its key reader knows no Kitty keyboard protocol, no mode 2026, and it owns the screen so sixel bytes go behind its back |
| Textual | Fedora 45 repo `python3-textual` 8.1.1 (`dnf info --releasever=45`); PyPI latest 8.2.8 (`uv run --with textual`, 10 Nov) | widgets, CSS, async | 239 ms import of `textual.app` (textual and eight more: rich, pygments, markdown-it-py among them); no sixel of its own: pixel art would still need our writer |

Textual is maintained and current, but it is 30 times slower to start than the layer we have, ships in
Fedora 45 a release behind PyPI, adds eight packages, and does not draw images: it would cost the
startup budget (S63.A.3) and still need `canvas.py`. curses is free to load but fights the two things
the desktop's TUIs depend on (Kitty keyboard events, synchronized frames). What already ships wins.

## Pictures: what foot supports, by its own docs

The system's terminal is foot 1.27.0 (`foot --version`; `rpm -q foot` on the PC: foot-1.27.0-1).
- **Sixel: yes.** `/usr/share/doc/foot/README.md` lists "Sixel image support"; `man foot.ini`,
  `[tweak] sixel`: "When enabled, foot will process sixel images. Default: yes" (our foot.ini does
  not change it); `man foot-ctlseqs`: `DCS q <sixel data> ST` emits a sixel at the cursor, DA1 answers
  "a VT220 with sixel", mode 2026 synchronized updates, private colour registers per sixel.
- **Kitty graphics protocol: no.** `man foot-ctlseqs` names Kitty only for the keyboard protocol
  (query, push, pop, set flags) and its notification and text-sizing sequences; no graphics escape.
- So: **real images and pixel-art sprites go out as sixel**, drawn at whole-pixel scale in
  `canvas.py` (an integer factor per sprite pixel: no resampling, no blur), each frame inside mode
  2026 so a sprite never shows half drawn.

## The block-character form

Where no sixel can be shown (the text console: `fedokawaii learn` on a VT, which is not foot), the
same canvases draw as truecolor Unicode half blocks: `▀` with the upper pixel as foreground and the
lower as background, two pixels per cell. It is the same art at half the resolution, through the same
palette tokens, finished on its own (S63.A.2), not a broken image. The TUI decides once at start from
`TERM` and the DA1 answer (`man foot-ctlseqs`: foot answers "a VT220 with sixel and ANSI color
support"; the sixel attribute in that answer is what is read), never by trying one and then the other.

## Measured next (s61e)

Startup to first frame, frame time of animations at 144 Hz (dwl's commit log, not wf-recorder), and
the too-small screen: on the TUI itself, both moods.
