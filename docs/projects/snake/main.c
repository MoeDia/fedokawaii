#include "game.h"

#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <termios.h>
#include <time.h>
#include <unistd.h>

#define W 40
#define H 20

static struct termios saved;

static void restore(void)
{
	tcsetattr(STDIN_FILENO, TCSANOW, &saved);
	fputs("\033[?25h\033[?1049l", stdout);
	fflush(stdout);
}

static void draw(const struct game *g)
{
	fputs("\033[H", stdout);
	printf("score %d   arrows or wasd, q quits\033[K\r\n", game_score(g));
	for (int y = -1; y <= g->h; y++) {
		for (int x = -1; x <= g->w; x++) {
			char c = ' ';
			if (x < 0 || y < 0 || x == g->w || y == g->h)
				c = '#';
			else if (x == g->food.x && y == g->food.y)
				c = '*';
			for (size_t i = 0; i < g->len; i++)
				if (g->body[i].x == x && g->body[i].y == y)
					c = i ? 'o' : '@';
			putchar(c);
		}
		fputs("\r\n", stdout);
	}
	if (g->dead)
		fputs("game over, any key leaves\033[K\r\n", stdout);
	fflush(stdout);
}

/* Reads pending keys for ms milliseconds; returns false on quit. */
static bool input(struct game *g, int ms)
{
	struct pollfd p = { STDIN_FILENO, POLLIN, 0 };

	if (poll(&p, 1, ms) <= 0)
		return true;
	char buf[16];
	ssize_t n = read(STDIN_FILENO, buf, sizeof buf);
	for (ssize_t i = 0; i < n; i++) {
		if (buf[i] == 'q')
			return false;
		if (buf[i] == '\033' && i + 2 < n && buf[i + 1] == '[') {
			switch (buf[i + 2]) {
			case 'A': game_turn(g, UP); break;
			case 'B': game_turn(g, DOWN); break;
			case 'C': game_turn(g, RIGHT); break;
			case 'D': game_turn(g, LEFT); break;
			}
			i += 2;
		} else switch (buf[i]) {
		case 'w': game_turn(g, UP); break;
		case 's': game_turn(g, DOWN); break;
		case 'd': game_turn(g, RIGHT); break;
		case 'a': game_turn(g, LEFT); break;
		}
	}
	return !g->dead || n <= 0;
}

int main(void)
{
	if (!isatty(STDIN_FILENO)) {
		fputs("snake needs a terminal\n", stderr);
		return 1;
	}
	struct game *g = game_new(W, H, (unsigned)time(NULL));
	if (!g)
		return 1;
	tcgetattr(STDIN_FILENO, &saved);
	struct termios raw = saved;
	raw.c_lflag &= ~(ICANON | ECHO);
	tcsetattr(STDIN_FILENO, TCSANOW, &raw);
	atexit(restore);
	fputs("\033[?1049h\033[?25l\033[2J", stdout);

	while (input(g, 100)) {
		game_step(g);
		draw(g);
	}
	int score = game_score(g);
	game_free(g);
	restore();
	printf("score %d\n", score);
	return 0;
}
