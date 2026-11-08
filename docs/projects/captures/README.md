# captures

Tidy a folder of screenshots and recordings: name every file by when it was taken, file it in a folder
per month, and find the copies. Standard library only, Python 3.12 or newer.

```console
$ captures dupes demo
Screenshot_20261108_140322.png
copy.png
copy2.png

$ captures organise -n demo
Screenshot_20261108_140322.png -> 2026-11/2026-11-08_140322.png
copy.png -> 2026-11/2026-11-08_184934.png
copy2.png -> 2026-11/2026-11-08_184934-2.png
grim-2026-10-30_09-15-00.PNG -> 2026-10/2026-10-30_091500.png
rec_20261108_140322.mp4 -> 2026-11/2026-11-08_140322.mp4
```

(A real terminal screenshot goes here: `docs/screenshot.png`, taken with `grim` on your own desktop.)

## Use

```sh
python3 -m venv .venv && . .venv/bin/activate && pip install .
captures organise -n ~/Pictures/Screenshots   # show the moves, change nothing
captures organise ~/Pictures/Screenshots      # do them
captures dupes ~/Pictures/Screenshots         # exit 1 when copies exist, so scripts can react
```

## How it decides

- The date in the file name wins (`grim`, `wf-recorder` and phones write one); otherwise the modification time.
- Two files from the same second get `-2`, `-3`. Nothing is ever overwritten.
- Only png, jpg, jpeg, webp, gif, mp4, mkv and webm are moved; every other file stays.
- Duplicates: files of equal size are hashed with SHA-256, so a big folder reads few bytes.

## Tests

```sh
python3 -m unittest discover -s tests -t .
```

## Licence

MIT, see `LICENSE`.
