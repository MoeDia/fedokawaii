# snake

Snake in C for the terminal, no libraries. The rules (`game.c`) know nothing about the terminal; `main.c`
draws with plain escape codes and reads keys in raw mode.

![snake: the 40 by 20 board, a snake of three cells and the food](docs/screenshot.png)

## Build and play

```sh
make
./snake
```

Arrows or `w a s d` turn, `q` quits. The board is 40 by 20; the snake dies on a wall or on itself.

## Tests

```sh
make test
```

The tests build `game.c` with `-std=c23 -Wall -Wextra -Werror` and AddressSanitizer plus UBSan, and stop
at the first finding. They cover start, moving, no reversing, eating, walls, self-collision, the tail
cell moving away, and a long scripted game.

UBSan needs `libubsan` (Fedora package `libubsan`); without it run `make test SANFLAGS=-fsanitize=address`.
