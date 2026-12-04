---
id: proj-snake
title: The snake game and make test
part: 2
minutes: 25
needs: [proj-habits]
standard: 2
software: python 3.15
---
## remember
```quiz
q: In a Makefile, which line says that test is not the name of a file?
a: .PHONY: test
q: Does .gitignore hide a file that is already committed?
a: no
```

## example
One rule of the snake game, a test for it, and a Makefile that builds and runs the test at one command:

```file game.c
bool hits_wall(int x, int y)
{
    return x < 0 || x >= 40 || y < 0 || y >= 20;
}
```
```file test.c
#include <assert.h>
#include <stdio.h>

bool hits_wall(int x, int y);

int main(void)
{
    assert(hits_wall(-1, 5));
    assert(!hits_wall(39, 19));
    puts("ok");
    return 0;
}
```
```bash
printf 'test: test.c game.c\n\tgcc -std=c23 -o test-run test.c game.c\n\t./test-run\n' > Makefile
make test
```
```output
gcc -std=c23 -o test-run test.c game.c
./test-run
ok
```

## idea
A project has one command that proves it works. In C that is often make test, which builds and runs the tests. Nobody has to remember the steps, so everybody runs them.

C's assert is the twin of Python's, from day 72. True: nothing happens. False: the program stops and says which line.

A test can be small or big.

```term unit test
a test of one small piece alone, such as one function
```

assert(hits_wall(-1, 5)) belongs to a unit test. When it fails, you know which function is wrong. But every piece can be right, and the pieces still not fit.

```term integration test
a test of the pieces together, such as the whole program run the way a user runs it
```

Running ./snake and looking at what it prints is an integration test. It says less about where a fault is, and more about whether the game works. So a project has many unit tests, which are quick, and a few integration tests.

make stops at the first command whose exit code is not 0. A failed assert ends that way, and so does a grep that finds nothing.

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Make ~/dojo/projects/snake a repository as on day 130: mkdir, cd, git init, the two git config lines. Write .gitignore with two lines, snake and test-run. Commit it as "add .gitignore". Predict: is x 40, y 19 in the wall? And x 39?

Real: The tests first. Write game.h and test.c:

```c
#ifndef GAME_H
#define GAME_H

bool hits_wall(int x, int y);

#endif
```

```c
#include <assert.h>
#include <stdio.h>
#include "game.h"

int main(void)
{
    assert(hits_wall(-1, 5));
    assert(hits_wall(40, 19));
    assert(!hits_wall(39, 19));
    puts("ok");
    return 0;
}
```

Write the Makefile. Each recipe line starts with [[Tab]]:

```make
CFLAGS = -std=c23 -Wall -Wextra -Werror

snake: main.c game.c game.h
	gcc $(CFLAGS) -o snake main.c game.c

test: test.c game.c game.h snake
	gcc $(CFLAGS) -o test-run test.c game.c
	./test-run
	./snake | grep -x "board 40 by 20"

.PHONY: test
```

Commit the three as "add tests". Type dojo run make test and press [[Enter]]: No rule to make target, as game.c is missing. Write game.c: the example's lines, with #include "game.h" above them. Write main.c, a program that prints board 40 by 20 and a newline. Type dojo run make test and press [[Enter]]: the last lines are ok and board 40 by 20, each below its command. Commit both as "add code". Write a README.md as on day 128: make && ./snake under Run, make test under Tests. Commit it as "add README".

Stretch: Predict first. In game.c, change >= 40 to > 40. Which test fails: the unit test, the integration test, or both? Type dojo run make test and press [[Enter]]. Then change it back and run the tests once more.

```hint
grep -x wants the whole line to match, letter for letter. Compare main.c's text with the Makefile's.
```
```hint
The warm-up: x 40 is in the wall, x 39 is the last free column. main.c is hello.c from day 107 with another text: printf("board 40 by 20\n");

The stretch: the unit test fails, Assertion `hits_wall(40, 19)' failed, and make stops there. The integration test never runs. It would pass: the board is still 40 by 20.
```

## check
```check
run: cd snake && git log --reverse --format=%s | grep -x -e 'add .gitignore' -e 'add tests' -e 'add code' -e 'add README' && dojo run make -s test
in: projects
expect: add .gitignore
expect: add tests
expect: add code
expect: add README
expect: ok
expect: board 40 by 20
```

## answer
One command, a unit test and an integration test.

```do
mkdir -p snake
git -C snake init -q -b main
git -C snake config user.name "Dia"
git -C snake config user.email "dia@example.org"
printf 'snake\ntest-run\n' > snake/.gitignore
git -C snake add .gitignore
git -C snake commit -q -m "add .gitignore"
```
```file snake/game.h
#ifndef GAME_H
#define GAME_H

bool hits_wall(int x, int y);

#endif
```
```file snake/test.c
#include <assert.h>
#include <stdio.h>
#include "game.h"

int main(void)
{
    assert(hits_wall(-1, 5));
    assert(hits_wall(40, 19));
    assert(!hits_wall(39, 19));
    puts("ok");
    return 0;
}
```
```file snake/Makefile
CFLAGS = -std=c23 -Wall -Wextra -Werror

snake: main.c game.c game.h
	gcc $(CFLAGS) -o snake main.c game.c

test: test.c game.c game.h snake
	gcc $(CFLAGS) -o test-run test.c game.c
	./test-run
	./snake | grep -x "board 40 by 20"

.PHONY: test
```
```do
git -C snake add game.h test.c Makefile
git -C snake commit -q -m "add tests"
```
```file snake/game.c
#include "game.h"

bool hits_wall(int x, int y)
{
    return x < 0 || x >= 40 || y < 0 || y >= 20;
}
```
```file snake/main.c
#include <stdio.h>

int main(void)
{
    printf("board 40 by 20\n");
    return 0;
}
```
```do
git -C snake add game.c main.c
git -C snake commit -q -m "add code"
```
```file snake/README.md
# snake

Snake in the terminal, its first step: the board.

## Run

    make && ./snake

## Tests

    make test
```
```do
git -C snake add README.md
git -C snake commit -q -m "add README"
```

## behind
assert is a macro. The preprocessor pastes code in its place. When the claim is false, that code prints the file, the line and the words, then calls abort, which ends the program. Built with `-DNDEBUG`, every assert is left out, as python -O does.

`.PHONY` matters here. Without it, a file named test could stop make test: make would say it is up to date, and test nothing.

```picture
<svg viewBox="0 0 440 136" role="img" aria-label="make test: build, then the unit test of hits_wall, then the integration test of the whole game; each must end with 0 for the next to run">
<g data-step="1"><rect class="line" x="8" y="8" width="130" height="28" rx="2"/><text class="ink" x="73" y="27" text-anchor="middle">build</text><text class="ink" x="154" y="27">gcc makes test-run</text></g>
<g data-step="2"><path class="line" d="M73 36V52M68 47L73 52L78 47"/><rect class="line" x="8" y="54" width="130" height="28" rx="2"/><text class="ink" x="73" y="73" text-anchor="middle">unit</text><text class="ink" x="154" y="73">one function: hits_wall</text></g>
<g data-step="3"><path class="line" d="M73 82V98M68 93L73 98L78 93"/><rect class="mark" x="8" y="100" width="130" height="28" rx="2"/><text class="mark" x="73" y="119" text-anchor="middle">integration</text><text class="ink" x="154" y="119">the whole program: ./snake</text></g>
</svg>
```

The finished snake has eight unit tests behind the same command. The peek lists their names.

```peek
grep '^static void test_' /usr/local/lib/fedokawaii/docs/projects/snake/test.c
```

## mistakes
- Spaces in front of a recipe line: make says missing separator. It wants a Tab.
- Only integration tests: one fails, and you search the whole program for the fault.
- A test that prints FAIL and ends with exit code 0: make goes on as if all were well.

## quiz
```quiz
q: Which command builds and runs a C project's tests?
a: make test
q: What do you call a test of one function alone?
a: a unit test
q: What do you call a test of the whole program, run as a user runs it?
a: an integration test
```

## next
Next: the duplicate finder and its benchmark.

## checked
- GNU make manual, phony targets, errors in recipes, 4.4.1: https://www.gnu.org/software/make/manual/make.html
- Linux man-pages, assert(3), 6.19: https://man7.org/linux/man-pages/man3/assert.3.html
- The Rust Book ch. 11.3 Test Organization (unit and integration tests), 1.99: https://doc.rust-lang.org/book/ch11-03-test-organization.html
- GNU grep manual, -x and the exit status, 3.12: https://www.gnu.org/software/grep/manual/grep.html
