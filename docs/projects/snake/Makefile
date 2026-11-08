CC      = gcc
CFLAGS  = -std=c23 -Wall -Wextra -Werror -g
SANFLAGS = -fsanitize=address,undefined -fno-sanitize-recover=all

snake: main.c game.c game.h
	$(CC) $(CFLAGS) -O2 -o $@ main.c game.c

test: test.c game.c game.h
	$(CC) $(CFLAGS) $(SANFLAGS) -o test-run test.c game.c
	./test-run

clean:
	rm -f snake test-run

.PHONY: test clean
