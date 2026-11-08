#include "game.h"

#include <stdlib.h>

static unsigned rnd(struct game *g)
{
	g->seed = g->seed * 1103515245u + 12345u;
	return (g->seed >> 16) & 0x7fff;
}

static bool on_snake(const struct game *g, struct point p, size_t skip_tail)
{
	for (size_t i = 0; i + skip_tail < g->len; i++)
		if (g->body[i].x == p.x && g->body[i].y == p.y)
			return true;
	return false;
}

static void place_food(struct game *g)
{
	if (g->len >= (size_t)g->w * g->h)
		return;
	do {
		g->food.x = rnd(g) % g->w;
		g->food.y = rnd(g) % g->h;
	} while (on_snake(g, g->food, 0));
}

struct game *game_new(int w, int h, unsigned seed)
{
	if (w < 4 || h < 4)
		return NULL;
	struct game *g = calloc(1, sizeof *g);
	if (!g)
		return NULL;
	g->cap = (size_t)w * h;
	g->body = malloc(g->cap * sizeof *g->body);
	if (!g->body) {
		free(g);
		return NULL;
	}
	g->w = w;
	g->h = h;
	g->seed = seed;
	g->dir = RIGHT;
	g->len = 3;
	for (int i = 0; i < 3; i++)
		g->body[i] = (struct point){ w / 2 - i, h / 2 };
	place_food(g);
	return g;
}

void game_free(struct game *g)
{
	if (!g)
		return;
	free(g->body);
	free(g);
}

void game_turn(struct game *g, enum dir d)
{
	if (((int)d + 2) % 4 == (int)g->dir)
		return;
	g->dir = d;
}

bool game_step(struct game *g)
{
	static const int dx[] = { 0, 1, 0, -1 }, dy[] = { -1, 0, 1, 0 };

	if (g->dead)
		return false;
	struct point n = { g->body[0].x + dx[g->dir], g->body[0].y + dy[g->dir] };
	bool eat = n.x == g->food.x && n.y == g->food.y;

	if (n.x < 0 || n.y < 0 || n.x >= g->w || n.y >= g->h ||
	    on_snake(g, n, eat ? 0 : 1)) {
		g->dead = true;
		return false;
	}
	size_t keep = eat ? g->len : g->len - 1;
	for (size_t i = keep; i > 0; i--)
		g->body[i] = g->body[i - 1];
	g->body[0] = n;
	g->len = keep + 1;
	if (eat)
		place_food(g);
	return true;
}

int game_score(const struct game *g)
{
	return (int)g->len - 3;
}
