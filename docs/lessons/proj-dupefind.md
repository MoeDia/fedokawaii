---
id: proj-dupefind
title: The duplicate finder and its benchmark
part: 2
minutes: 25
needs: [proj-snake]
standard: 2
software: python 3.15
---
## remember
```quiz
q: What do you call a test of the whole program, run as a user runs it?
a: an integration test
```

## example
A command that takes a little over a second, timed in whole seconds:

```bash
start=$(date +%s%N)
sleep 1.2
end=$(date +%s%N)
echo "$(( (end - start) / 1000000000 )) s"
```
```output
1 s
```

## idea
A claim in a README, such as fast, needs a number with its date, from a command anyone can run.

```term benchmark
a measurement of how long a program takes, made by a command anyone can run again
```

date +%s%N prints the time as one long number: nanoseconds since the start of 1970. Read it before and after, and subtract. Divide by 1000000000 for seconds, by 1000000 for milliseconds. $(( )) is bash doing whole-number sums, so the rest is dropped.

One run proves little. The first may wait for the disk; the next finds the file in memory. Another program may be busy. So run it three times or more, and keep the middle number.

A good line says four things: the date, the number, the command, and on what it ran. Then next year you, or anyone, can run it again and compare.

Only compare what is alike: the same PC, the same files, the same build. rustc alone makes a build for trying; rustc -O works longer, and often makes a faster program. Measure the second: it is the one people run.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type time sleep 0.3 and press [[Enter]]. real is the time that passed: a little over 0.3 seconds. Make ~/dojo/projects/dupefind a repository as on day 124. Write .gitignore with two lines, dupefind and *.bin. Commit it as "add .gitignore".

Real: The test first, test.sh:

```bash
head -c 1000000 /dev/zero > a.bin
cp a.bin b.bin
./dupefind
echo x >> b.bin
./dupefind
```

head -c takes the first million bytes; /dev/zero gives zeros without end. Commit it as "add tests". Then main.rs:

```rust
fn same(a: &str, b: &str) -> bool {
    std::fs::read(a).unwrap() == std::fs::read(b).unwrap()
}

fn main() {
    println!("{}", same("a.bin", "b.bin"));
}
```

Type rustc -O -o dupefind main.rs and press [[Enter]], then bash test.sh and [[Enter]]: true, then false. Commit it as "add code". Then bench.sh:

```bash
head -c 200000000 /dev/zero > a.bin
cp a.bin b.bin
for run in 1 2 3; do
  start=$(date +%s%N)
  ./dupefind
  end=$(date +%s%N)
  echo "$(( (end - start) / 1000000 )) ms"
done
```

Type bash bench.sh and press [[Enter]]. Commit it as "add benchmark". Write README.md: # dupefind, a sentence, then your own line of this shape, with today's date and your middle number:

```text
On 2026-11-24: 85 ms, the middle of 3 runs of bash bench.sh, on a Ryzen PC
```

Commit it as "add README".

Stretch: Explain it back in nvim ~/notes/explain-proj-dupefind.md and press i. In your own words: why is fast no claim, and what makes a number one? Save, then read the second hint.

```hint
bash test.sh: ./dupefind: No such file means rustc has not built it yet. The middle of 90, 85, 120 is 90.
```
```hint
If test.sh says false twice, compare same with the exercise: both reads, one ==.

Your words should say: fast has no number, so nobody can check it; a number needs its date; the command that made it can be run again; several runs, the middle kept; the same PC, files and build, or the two numbers cannot be compared.
```

## check
```check
run: cd dupefind && git log --reverse --format=%s | grep -x -e 'add .gitignore' -e 'add tests' -e 'add code' -e 'add benchmark' -e 'add README' && bash test.sh && grep -cE '^On 20[0-9]{2}-[01][0-9]-[0-3][0-9]: [0-9]+ ms, .*bash bench.sh' README.md
in: projects
expect: add .gitignore
expect: add tests
expect: add code
expect: add benchmark
expect: add README
expect: true
expect: false
expect: 1
```

## answer
The number stands in the README with its date and its command.

```do
mkdir -p dupefind
git -C dupefind init -q -b main
git -C dupefind config user.name "Dia"
git -C dupefind config user.email "dia@example.org"
printf 'dupefind\n*.bin\n' > dupefind/.gitignore
git -C dupefind add .gitignore
git -C dupefind commit -q -m "add .gitignore"
```
```file dupefind/test.sh
head -c 1000000 /dev/zero > a.bin
cp a.bin b.bin
./dupefind
echo x >> b.bin
./dupefind
```
```do
git -C dupefind add test.sh
git -C dupefind commit -q -m "add tests"
```
```file dupefind/main.rs
fn same(a: &str, b: &str) -> bool {
    std::fs::read(a).unwrap() == std::fs::read(b).unwrap()
}

fn main() {
    println!("{}", same("a.bin", "b.bin"));
}
```
```do
cd dupefind
rustc -O -o dupefind main.rs
git add main.rs
git commit -q -m "add code"
```
```file dupefind/bench.sh
head -c 200000000 /dev/zero > a.bin
cp a.bin b.bin
for run in 1 2 3; do
  start=$(date +%s%N)
  ./dupefind
  end=$(date +%s%N)
  echo "$(( (end - start) / 1000000 )) ms"
done
```
```file dupefind/README.md
# dupefind

Says if two files hold the same bytes.

On 2026-11-24: 85 ms, the middle of 3 runs of bash bench.sh, on a Ryzen PC
```
```do
cd dupefind
git add bench.sh
git commit -q -m "add benchmark"
git add README.md
git commit -q -m "add README"
```

## behind
The kernel keeps what it read from the disk in memory that nothing else needs: the page cache. So the second read of a file is far quicker than the first. bench.sh writes its files just before it reads them, so every run finds them there. Its number is for a file in memory, and says nothing of the disk.

```term page cache
the part of RAM where the kernel keeps file contents it read or wrote, to have them at once again
```

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="a number on its own; then its date; then the command that made it: three parts of a claim others can check">
<g data-step="1"><rect class="line" x="8" y="20" width="96" height="36" rx="2"/><text class="ink" x="56" y="43" text-anchor="middle">85 ms</text></g>
<g data-step="2"><path class="line" d="M104 38H124"/><rect class="line" x="124" y="20" width="120" height="36" rx="2"/><text class="ink" x="184" y="43" text-anchor="middle">2026-11-24</text></g>
<g data-step="3"><path class="line" d="M244 38H264"/><rect class="mark" x="264" y="20" width="168" height="36" rx="2"/><text class="mark" x="348" y="43" text-anchor="middle">bash bench.sh</text></g>
</svg>
```

The finished dupefind is not content to say the same bytes. It finds all copies in a folder, and reads as little as it can. The peek shows its steps.

```peek
sed -n '/^## How/,/^## Bench/p' /usr/local/lib/fedokawaii/docs/projects/dupefind/README.md
```

## mistakes
- A number with no date: nobody knows which program, or which PC, it was.
- The best of three runs kept: it was luck. The middle is nearer the truth.
- A build without -O measured: nobody runs that one.

## quiz
```quiz
q: What does a claim such as fast need besides a number and a command?
a: a date
q: Of three runs, which number do you keep?
a: the middle one
q: Which flag asks rustc for a faster program?
a: -O
```

## next
Next: the twenty daily jobs of Neovim, one Space key each.

## checked
- GNU coreutils manual, date (%s, %N), 9.11: https://man7.org/linux/man-pages/man1/date.1.html
- Bash Reference Manual, arithmetic expansion, pipelines (time), 5.3: https://www.gnu.org/software/bash/manual/bash.html
- rustc book, command-line arguments (-O), 1.99: https://doc.rust-lang.org/rustc/command-line-arguments.html
- Rust standard library, std::fs::read, 1.99: https://doc.rust-lang.org/std/fs/fn.read.html
- Linux kernel documentation, memory concepts (page cache), 7.3: https://www.kernel.org/doc/html/v7.3/admin-guide/mm/concepts.html
