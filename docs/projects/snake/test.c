#include "game.h"

#include <stdio.h>
#include <stdlib.h>

static int failed;

#define CHECK(c) do { if (!(c)) { printf("FAIL %s:%d %s\n", __FILE__, __LINE__, #c); failed++; } } while (0)

static void test_start(void)
{
	struct game *g = game_new(10, 10, 1);
	CHECK(g && g->len == 3 && game_score(g) == 0);
	CHECK(g->food.x >= 0 && g->food.x < 10);
	game_free(g);
	CHECK(game_new(3, 10, 1) == NULL);
}

static void test_move(void)
{
	struct game *g = game_new(10, 10, 1);
	g->food = (struct point){ 0, 0 };
	struct point head = g->body[0];
	CHECK(game_step(g));
	CHECK(g->body[0].x == head.x + 1 && g->len == 3);
	game_free(g);
}

static void test_no_reverse(void)
{
	struct game *g = game_new(10, 10, 1);
	game_turn(g, LEFT);
	CHECK(g->dir == RIGHT);
	game_turn(g, UP);
	CHECK(g->dir == UP);
	game_free(g);
}

static void test_eat(void)
{
	struct game *g = game_new(10, 10, 1);
	g->food = (struct point){ g->body[0].x + 1, g->body[0].y };
	CHECK(game_step(g));
	CHECK(g->len == 4 && game_score(g) == 1);
	CHECK(!(g->food.x == g->body[0].x && g->food.y == g->body[0].y));
	game_free(g);
}

static void test_wall(void)
{
	struct game *g = game_new(6, 6, 1);
	g->food = (struct point){ 0, 0 };
	int steps = 0;
	while (game_step(g) && steps < 100)
		steps++;
	CHECK(g->dead && steps == 2);
	CHECK(!game_step(g));
	game_free(g);
}

static void test_self(void)
{
	struct game *g = game_new(10, 10, 1);
	g->len = 5;
	for (int i = 0; i < 5; i++)
		g->body[i] = (struct point[]){ {5,5}, {5,6}, {4,6}, {4,5}, {4,4} }[i];
	g->dir = DOWN; /* head (5,5) moves into (5,6), its own neck */
	g->food = (struct point){ 0, 0 };
	CHECK(!game_step(g));
	game_free(g);
}

static void test_tail_follows(void)
{
	struct game *g = game_new(10, 10, 1);
	g->len = 4;
	g->body[0] = (struct point){ 5, 5 };
	g->body[1] = (struct point){ 5, 6 };
	g->body[2] = (struct point){ 6, 6 };
	g->body[3] = (struct point){ 6, 5 };
	g->dir = RIGHT; /* into (6,5): the tail cell, which moves away */
	g->food = (struct point){ 0, 0 };
	CHECK(game_step(g));
	game_free(g);
}

static void test_play(void)
{
	struct game *g = game_new(8, 8, 7);
	for (int i = 0; i < 1000 && !g->dead; i++) {
		game_turn(g, (enum dir)(i / 3 % 4));
		game_step(g);
	}
	CHECK(g->len <= (size_t)g->w * g->h);
	game_free(g);
}

int main(void)
{
	test_start();
	test_move();
	test_no_reverse();
	test_eat();
	test_wall();
	test_self();
	test_tail_follows();
	test_play();
	puts(failed ? "FAILED" : "8 tests passed");
	return failed != 0;
}
