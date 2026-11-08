# dupefind

List the files in a folder that have identical contents. The Rust twin of `captures dupes`, built to be
faster on big folders. Standard library only, no dependencies.

```console
$ dupefind demo
a.png
sub/b.png

$ echo $?
1
```

(A real terminal screenshot goes here: `docs/screenshot.png`, taken with `grim` on your own desktop.)

## Use

```sh
cargo build --release
./target/release/dupefind ~/Pictures/Screenshots   # exit 1 when copies exist, 2 on an error
```

## How it decides

A file is read only as far as needed to tell it apart:

1. equal size (from the directory entry, nothing read);
2. equal first 4 KiB (one small read);
3. equal hash of the whole file;
4. a byte-for-byte comparison, so a hash collision can never call different files copies.

Empty files are copies of each other. Symbolic links are ignored.

## Benchmark

```sh
./bench.sh 3000      # 3000 files of about 20 KB, every tenth copied, a 4 MB file copied six times
```

On the author's PC (Ryzen, release build, warm cache): dupefind 74 ms, `captures dupes` 186 ms.
Both find the same groups; the Rust one skips the whole-file read for most files because step 2 already
separates them.

## Tests

```sh
cargo test
```

## Licence

MIT, see `LICENSE`.
