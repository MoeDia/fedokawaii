#ifndef GAME_H
#define GAME_H

#include <stdbool.h>
#include <stddef.h>

enum dir { UP, RIGHT, DOWN, LEFT };

struct point {
	int x, y;
};

struct game {
	int w, h;
	struct point *body; /* body[0] is the head */
	size_t len, cap;
	enum dir dir;
	struct point food;
	bool dead;
	unsigned seed;
};

/* Returns NULL when w or h is under 4 or memory runs out. */
struct game *game_new(int w, int h, unsigned seed);
void game_free(struct game *g);
/* Turns the snake; a turn straight back onto itself is ignored. */
void game_turn(struct game *g, enum dir d);
/* One move. Returns false once the snake has died. */
bool game_step(struct game *g);
int game_score(const struct game *g);

#endif
