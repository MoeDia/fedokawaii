# site

A personal page: plain HTML and CSS, one small canvas game (catch the falling dots with the mouse or a
finger), light and dark by the reader's setting. No build step, no framework, no trackers.

![the page: the catch game on top, the name, projects and about, light scheme](docs/screenshot.png)

## Use

```sh
python3 -m http.server -d . 8000   # then open http://localhost:8000
```

Put the folder on any static host (GitHub Pages: push, then Settings, Pages).

## Notes

- `prefers-color-scheme` picks the palette; the canvas reads the same CSS variables.
- `prefers-reduced-motion` stops the game and leaves one still frame.
- Pointer events cover mouse, pen and touch with one handler; `touch-action: none` keeps the page from scrolling under a finger.

## Tests

```sh
python3 -m unittest discover -s tests -t .
```

Needs `node` only to check that `game.js` parses.

## Licence

MIT, see `LICENSE`.
