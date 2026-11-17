/*
 * src/kawa-saver/world.h — what kawa-saver shows, with no screen in it: the painting's light and air, computed into plain
 * pictures (premultiplied ARGB) that kawa-saver hands to the compositor as layers and render.c lays over each other in
 * software for the tests and the renders. Every picture but the painting is small or mostly empty, and the compositor
 * scales and blends them on the GPU: a step costs next to nothing.
 *
 *   the painting   static, full size, the lock's own with its figure asleep: the lock's file and a patch over it (saver-scene.txt: wall, patch)
 *   the shade      1/8 size, scaled up smooth: the darkness over the painting, open round the fires and breathing with them; the figure's own breath, slower
 *   the anims      the lock's own strips (flames, light on the stones), the same frames in the same places
 *   the haze       1/4 size: smoke off each flame, curling up to the beam and creeping along it (the dark mood, unless the lock's strips carry smoke)
 *   the air        1/2 size: embers rising (dark), gold dust and petals falling (light)
 *   the seal       the time, stamped at another third of the frame every minute, its digits cut out: the painting shows faintly through them
 *
 * A scene that says `plain` (design v9, 17 Nov 2026: tools/build-lock.py — the night with its lantern out but for an ember,
 * the sun a ring) is the painting and its strips and nothing else: no shade, haze, air or seal, nothing soft. It comes as
 * the lock does (dwl's lockroll: the same rod, the same inks, PLAIN_FALL_MS), unrolled from the screen's top, and leaves
 * at once: dwl rolls it up off the desktop, or lets the lock under it — the same picture, awake — show.
 */
#include <math.h>
#include <png.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define SHADE_DIV 8
#define HAZE_DIV 4
#define AIR_DIV 2
#define MAXTORCH 4
#define MAXANIM 8
#define MAXPATCH 4
#define MAXSPOT 4
#define MAXRECT 256      /* what the air redraws in a step */
#define NSPARK 64        /* embers, gold dust */
#define NPETAL 24        /* petals, near and far */
#define STEP_MS 83       /* 12 steps a second */
#define WAKE_MS 440      /* the world wakes (§11: 400–450) */
#define FALL_MS 1200     /* it falls asleep (the wash's own time) */
#define RAMP_PX 150      /* the soft edge of the opening, in pixels */
#define BREATH_STEPS 86  /* the figure's breath: a little over 7 s, far slower than the fires' */
#define SEAL_ASIDE 56    /* how far the seal lands from its spot, in pixels */
#define SEAL_COOL 12     /* steps a seal takes to cool from the ink it is struck in */
#define PLAIN_FALL_MS 900 /* a plain scene's coming: the lock's scroll (dwl: anim_unlock_ms) */
#define PLAIN_ROD 12     /* …its rod's rows (dwl: LOCK_ROD) */
#define SEAL_THROUGH 190 /* the digits cut out: this much (of 256) their ink, the rest the painting showing through */

/* ── the inks (current/saver.conf) ──────────────────────────────────────────────────── */
enum { SPARK_HOT, SPARK, SPARK_COOL, SPARK_DIM, DRIFT, DRIFT_LO, SEAL_INK, SEAL_HOT, SEAL_CUT, SHADE_INK, NCOL };
static const char *colour_names[NCOL] = {
	"spark_hot", "spark", "spark_cool", "spark_dim", "drift", "drift_lo", "seal", "seal_hot", "seal_cut", "shade",
};
static uint32_t pal[NCOL];

/* the mood: how its dark falls */
static const struct mood {
	float floor;      /* the shade where no fire reaches */
	float edge;       /* how much of a pool's reach is already wholly lit */
	float gamma;      /* the shade's fall towards the fire: above 1, harder */
	float rest, deep; /* what the sleeping figure's own light gives at its middle: on the breath out, how much more on the breath in */
} moods[2] = {
	{ 0.86f, 0.62f, 1.25f, 0.13f, 0.06f },     /* the dark: hard, a dungeon carved out of black by its fire, the mask a dim shape breathing in it */
	{ 0.18f, 0.70f, 1.0f, 0.20f, 0.10f },      /* the light: the gold hour in the sky, the lanterns warm against it */
};
static const struct mood *M;

struct picture { uint32_t *px; int w, h; };
struct rect { int x, y, w, h; };

struct anim {
	char file[64];
	int x, y, w, h, n, ms;
	uint32_t *frames;     /* side by side, premultiplied */
	int frame;
	double next;
};

struct torch {
	int x, y, reach;              /* the fire's middle, how far its pool reaches, in pixels */
	uint8_t *fall;                /* its pool on the shade's grid, a texel round it spare */
	float slow, quick, flick;     /* the breath's phases, the flame's flicker */
	float k;                      /* the light it gives now */
	int gust;                     /* steps to its next gust (under 0: in it) */
	int sway, sway_y;             /* where the pool leans, in the shade's texels */
};

static struct {
	int w, h;                     /* the painting's size */
	bool light;                   /* the light mood: dust and petals, not embers and smoke */
	bool haze;                    /* smoke of our own */
	bool plain;                   /* the painting and its strips alone; it comes as a scroll */
	char wall[64];                /* its file */
	int cx, cy;                   /* the figure's place: where the world opens */
	int ceiling;                  /* the beam the smoke stops at */
	int nt, na, np, ns;
	int spots[MAXSPOT][2];        /* where the seal lands: at the thirds of the frame, clear of the figure */
	int seal_w, seal_h, digit_w, digit_h;   /* saver-seal.png: the seal, a digit's cell */
	uint8_t *seal;                /* … its alpha: the seal, then the ten digits */
	struct torch torches[MAXTORCH];
	struct torch rest;            /* the figure's own light: a pool with no fire */
	struct anim anims[MAXANIM];
	struct { char file[64]; int x, y; } patches[MAXPATCH];   /* the figure asleep, over the lock's painting */
	char dir[4096];
} art;

struct spark { bool live; float x, y, vx, vy, ph; int age, life; bool big; };
struct petal { bool live; float x, y, x0, vy, amp, w, ph; int frame, turn, rest; bool far; };
static struct spark sparks[NSPARK];
static struct petal petals[NPETAL];

static struct picture shade, haze, air, sealp;
static uint32_t shade_table[256];     /* a pool's light → the shade's pixel */
static uint16_t *shade_dist;          /* each shade texel's distance from the figure's place, in pixels */
static struct rect air_was[MAXRECT], air_now[MAXRECT];
static int nair_was, nair_now;
static int haze_rect[MAXTORCH][4];
static uint32_t smoke_table[256];
static long tick;                     /* steps since the start */
static int pace = STEP_MS;            /* ms a step */
static unsigned rng;
static bool waking;                   /* the world opens onto the lock */
static float wake_p;                  /* how far */
static long seal_minute = -1;
static int seal_x, seal_y, seal_struck;
static bool seal_changed;
static char seal_digits[5];
static time_t (*world_time)(void);

static unsigned rnd(unsigned n)
{
	rng ^= rng << 13, rng ^= rng >> 17, rng ^= rng << 5;
	return n ? rng % n : 0;
}

static float frnd(float a, float b)
{
	return a + (b - a) * (float)rnd(10000) / 10000.0f;
}

/* premultiplied: k/255 of ink c */
static uint32_t ink_at(uint32_t c, int a)
{
	uint32_t r = (c >> 16 & 255) * (uint32_t)a / 255, g = (c >> 8 & 255) * (uint32_t)a / 255, b = (c & 255) * (uint32_t)a / 255;
	return (uint32_t)a << 24 | r << 16 | g << 8 | b;
}

/* a premultiplied pixel times m/256 */
static inline uint32_t scale_px(uint32_t p, uint32_t m)
{
	uint32_t rb = ((p & 0x00ff00ffu) * m >> 8) & 0x00ff00ffu;
	uint32_t ag = ((p >> 8 & 0x00ff00ffu) * m) & 0xff00ff00u;
	return ag | rb;
}

/* src over dst, both premultiplied */
static inline uint32_t over_px(uint32_t s, uint32_t d)
{
	uint32_t a = 256 - (s >> 24);
	uint32_t rb = ((d & 0x00ff00ffu) * a >> 8) & 0x00ff00ffu;
	uint32_t ag = ((d >> 8 & 0x00ff00ffu) * a) & 0xff00ff00u;
	return s + (ag | rb);
}

/* a spring, no bounce: starts at no speed, flows, settles — the whole way in t = 1 */
static double spring(double t)
{
	if (t >= 1)
		return 1;
	double a = 5.2 * t;
	return (1 - exp(-a) * (1 + a)) / (1 - exp(-5.2) * (1 + 5.2));
}

/* ── its files ──────────────────────────────────────────────────────────────────────── */
/* a PNG into w × h premultiplied ARGB words (NULL if it cannot be read) */
static uint32_t *read_png(const char *path, int *w, int *h, uint32_t *into)
{
	png_image im;
	memset(&im, 0, sizeof im);
	im.version = PNG_IMAGE_VERSION;
	if (!png_image_begin_read_from_file(&im, path))
		return NULL;
	im.format = PNG_FORMAT_BGRA;
	if (*w && (*w != (int)im.width || *h != (int)im.height)) {
		png_image_free(&im);
		return NULL;
	}
	*w = (int)im.width, *h = (int)im.height;
	uint32_t *px = into ? into : malloc((size_t)im.width * im.height * 4);
	if (!px || !png_image_finish_read(&im, NULL, px, 0, NULL)) {
		png_image_free(&im);
		if (!into)
			free(px);
		return NULL;
	}
	size_t n = (size_t)im.width * im.height;
	for (size_t i = 0; i < n; i++) {
		uint32_t c = px[i], a = c >> 24;
		if (a != 255)
			px[i] = a << 24 | ((c >> 16 & 255) * a / 255) << 16 | ((c >> 8 & 255) * a / 255) << 8 | ((c & 255) * a / 255);
	}
	return px;
}

static bool read_palette(const char *home)
{
	char p[4096], line[256];
	snprintf(p, sizeof p, "%s/.config/fedokawaii/current/saver.conf", home ? home : "");
	FILE *f = fopen(p, "r");
	if (!f) {
		fprintf(stderr, "kawa-saver: %s: %m (fedokawaii repair puts it back)\n", p);
		return false;
	}
	unsigned have = 0;
	while (fgets(line, sizeof line, f)) {
		char *eq = strchr(line, '=');
		if (line[0] == '#' || !eq)
			continue;
		*eq = 0;
		for (int i = 0; i < NCOL; i++)
			if (!strcmp(line, colour_names[i])) {
				pal[i] = 0xff000000u | (uint32_t)strtoul(eq + 1, NULL, 16);
				have |= 1u << i;
			}
	}
	fclose(f);
	if (have != (1u << NCOL) - 1) {
		fprintf(stderr, "kawa-saver: %s lacks a colour (fedokawaii repair puts it back)\n", p);
		return false;
	}
	return true;
}

/* the mood (current's link), its words (saver-scene.txt: tools/build-saver.py) and its strips */
static bool read_art(const char *home)
{
	char cur[4096], link[64], p[4200], line[256];
	snprintf(cur, sizeof cur, "%s/.config/fedokawaii/current", home ? home : "");
	ssize_t n = readlink(cur, link, sizeof link - 1);
	if (n <= 0)
		return false;
	link[n] = 0;
	const char *mood = strrchr(link, '/'), *asked = getenv("KAWA_SAVER_MOOD");
	mood = mood ? mood + 1 : link;
	if (asked && (!strcmp(asked, "dark") || !strcmp(asked, "light")))
		mood = asked;                     /* (kawa-idle: the lock's mood, by the clock — it is the lock asleep) */
	art.light = !strcmp(mood, "light");
	art.haze = !art.light;
	M = &moods[art.light];
	snprintf(art.dir, sizeof art.dir, "%s/.local/share/fedokawaii/%s", home ? home : "", mood);
	snprintf(p, sizeof p, "%s/saver-scene.txt", art.dir);
	FILE *f = fopen(p, "r");
	if (!f)
		return false;
	while (fgets(line, sizeof line, f)) {
		struct torch *t = &art.torches[art.nt];
		struct anim *a = &art.anims[art.na];
		if (sscanf(line, "size %d %d", &art.w, &art.h) == 2) ;
		else if (!strncmp(line, "plain", 5)) art.plain = true;
		else if (sscanf(line, "wall %63s", art.wall) == 1) ;
		else if (art.np < MAXPATCH && sscanf(line, "patch %63s %d %d", art.patches[art.np].file, &art.patches[art.np].x, &art.patches[art.np].y) == 3)
			art.np++;
		else if (sscanf(line, "centre %d %d", &art.cx, &art.cy) == 2) ;
		else if (sscanf(line, "rest %d", &art.rest.reach) == 1) ;
		else if (art.ns < MAXSPOT && sscanf(line, "spot %d %d", &art.spots[art.ns][0], &art.spots[art.ns][1]) == 2)
			art.ns++;
		else if (sscanf(line, "ceiling %d", &art.ceiling) == 1) ;
		else if (!strncmp(line, "haze off", 8)) art.haze = false;
		else if (sscanf(line, "seal %d %d %d %d", &art.seal_w, &art.seal_h, &art.digit_w, &art.digit_h) == 4) ;
		else if (art.nt < MAXTORCH && sscanf(line, "torch %d %d %d", &t->x, &t->y, &t->reach) == 3)
			art.nt++;
		else if (art.na < MAXANIM && sscanf(line, "anim %63s %d %d %d %d %d %d", a->file, &a->x, &a->y, &a->w, &a->h, &a->n, &a->ms) == 7)
			art.na++;
	}
	fclose(f);
	if (art.plain) {                  /* (no light to place, no seal to stamp: their pictures a pixel or two, empty) */
		art.haze = false, art.nt = 0, art.ns = 1;
		art.cx = art.w / 2, art.cy = art.h / 2, art.rest.reach = 1;
		art.seal_w = art.seal_h = 2, art.digit_w = art.digit_h = 0;
	}
	if (art.w <= 0 || art.h <= 0 || !art.wall[0] || art.cx <= 0 || art.rest.reach <= 0 || art.seal_w <= 0 || !art.ns)
		return false;
	art.rest.x = art.cx, art.rest.y = art.cy;
	int sw = art.seal_w + 10 * art.digit_w, sh = art.seal_h;
	snprintf(p, sizeof p, "%s/saver-seal.png", art.dir);
	uint32_t *atlas = art.plain ? calloc((size_t)sw * (size_t)sh, 4) : read_png(p, &sw, &sh, NULL);
	art.seal = malloc((size_t)sw * (size_t)sh);
	if (!atlas || !art.seal)
		return false;
	for (size_t i = 0; i < (size_t)sw * (size_t)sh; i++)
		art.seal[i] = (uint8_t)(atlas[i] >> 24);
	free(atlas);
	for (int i = 0; i < art.na; i++) {
		struct anim *a = &art.anims[i];
		int w = a->w * a->n, h = a->h;
		snprintf(p, sizeof p, "%s/%s", art.dir, a->file);
		if (a->n < 1 || a->ms < 1 || !(a->frames = read_png(p, &w, &h, NULL))) {
			fprintf(stderr, "kawa-saver: %s: not the strip saver-scene.txt says\n", p);
			return false;
		}
	}
	return true;
}

/* the painting into PX (art.w × art.h words): the lock's own file, the figure's sleep patched over it */
static bool paint_read(uint32_t *px)
{
	char p[4200];
	int w = art.w, h = art.h;
	snprintf(p, sizeof p, "%s/%s", art.dir, art.wall);
	if (!read_png(p, &w, &h, px))
		return false;
	for (int i = 0; i < art.np; i++) {
		int pw = 0, ph = 0, x0 = art.patches[i].x, y0 = art.patches[i].y;
		snprintf(p, sizeof p, "%s/%s", art.dir, art.patches[i].file);
		uint32_t *patch = read_png(p, &pw, &ph, NULL);
		if (!patch || x0 < 0 || y0 < 0 || x0 + pw > art.w || y0 + ph > art.h) {
			free(patch);
			return false;
		}
		for (int y = 0; y < ph; y++)
			memcpy(px + (size_t)(y0 + y) * (size_t)art.w + (size_t)x0, patch + (size_t)y * (size_t)pw, (size_t)pw * 4);
		free(patch);
	}
	return true;
}

/* ── the light ──────────────────────────────────────────────────────────────────────── */
/* a pool's fall on the shade's grid, a texel round it spare */
static uint8_t *pool_make(const struct torch *c)
{
	uint8_t *fall = malloc((size_t)(shade.w + 2) * (size_t)(shade.h + 2));
	if (!fall)
		return NULL;
	for (int y = -1; y <= shade.h; y++)
		for (int x = -1; x <= shade.w; x++) {
			float d = hypotf((float)(x * SHADE_DIV + SHADE_DIV / 2 - c->x), (float)(y * SHADE_DIV + SHADE_DIV / 2 - c->y));
			float v = 1 - d / (float)c->reach;
			fall[(size_t)(y + 1) * (size_t)(shade.w + 2) + (size_t)(x + 1)] = (uint8_t)(v <= 0 ? 0 : v * 255);
		}
	return fall;
}

static bool world_setup(void)
{
	shade.w = art.w / SHADE_DIV, shade.h = art.h / SHADE_DIV;
	haze.w = art.w / HAZE_DIV, haze.h = art.h / HAZE_DIV;
	air.w = art.w / AIR_DIV, air.h = art.h / AIR_DIV;
	sealp.w = art.seal_w, sealp.h = art.seal_h;
	size_t n = (size_t)shade.w * (size_t)shade.h;
	shade_dist = malloc(n * sizeof *shade_dist);
	if (!shade_dist || !(art.rest.fall = pool_make(&art.rest)))
		return false;
	for (int t = 0; t < art.nt; t++) {
		struct torch *c = &art.torches[t];
		if (!(c->fall = pool_make(c)))
			return false;
		c->slow = (float)t * 2.1f, c->quick = (float)t * 0.9f;
		c->k = 1;
		c->gust = 140 + (int)rnd(240);
	}
	for (int y = 0; y < shade.h; y++)
		for (int x = 0; x < shade.w; x++)
			shade_dist[(size_t)y * (size_t)shade.w + (size_t)x] =
				(uint16_t)hypotf((float)(x * SHADE_DIV + SHADE_DIV / 2 - art.cx), (float)(y * SHADE_DIV + SHADE_DIV / 2 - art.cy));
	for (int l = 0; l < 256; l++) {           /* (a pool's value → the shade) */
		float v = (float)l / 255 / M->edge;
		v = v > 1 ? 1 : v;
		float a = M->floor * powf(1 - v * v * (3 - 2 * v), M->gamma);
		shade_table[l] = ink_at(pal[SHADE_INK], (int)(a * 255));
	}
	for (int a = 0; a < 256; a++)
		smoke_table[a] = ink_at(pal[DRIFT], a * 110 / 255);
	return true;
}

static void torch_step(struct torch *t)
{
	t->slow += 0.034f, t->quick += 0.097f;
	t->flick += (frnd(-1, 1) - t->flick) * 0.32f;
	float k = 1 + 0.05f * sinf(t->slow) + 0.03f * sinf(t->quick) + 0.04f * t->flick;
	/* now and then a draught: the fire ducks, then flares and throws sparks */
	if (--t->gust < 0) {
		float g = (float)-t->gust / 16.0f;
		k += g < 0.3f ? -0.14f * g / 0.3f : 0.24f * sinf((g - 0.3f) / 0.7f * (float)M_PI) - 0.14f * (1 - (g - 0.3f) / 0.7f);
		if (t->gust == -5 && !art.light)
			for (int s = 0, thrown = 0; s < NSPARK && thrown < 6; s++)
				if (!sparks[s].live) {
					sparks[s] = (struct spark){ .live = true, .x = (float)t->x + frnd(-14, 14), .y = (float)t->y - 40, .vx = frnd(-2.2f, 2.2f),
						.vy = frnd(-4.6f, -2.4f), .ph = frnd(0, 6), .life = 28 + (int)rnd(40), .big = thrown == 0 };
					thrown++;
				}
		if (t->gust <= -16)
			t->gust = 160 + (int)rnd(380);
	}
	t->k = k;
	/* (the pool leans with the flame, a texel of the shade at most) */
	if (rnd(5) == 0)
		t->sway = (int)rnd(3) - 1;
	if (rnd(9) == 0)
		t->sway_y = (int)rnd(3) - 1;
}

/* the figure's breath: in, a little quicker than out; 0 … 1 */
static float breath(void)
{
	float ph = (float)(tick % BREATH_STEPS) / BREATH_STEPS * 2 * (float)M_PI;
	return 0.5f + 0.5f * sinf(ph + 0.55f * sinf(ph));
}

/* the shade: each texel the fires' light and the figure's, through the table; while the world opens, less and less of it from the middle out */
static void shade_step(float open_r)
{
	if (art.plain)
		return;
	int sw = shade.w, sh = shade.h, nt = art.nt;
	const uint8_t *fall[MAXTORCH + 1];
	int k[MAXTORCH + 1];
	float boost = waking ? 1 + 3 * wake_p : 1;
	for (int t = 0; t < nt; t++) {
		const struct torch *c = &art.torches[t];
		fall[t] = c->fall + (size_t)(1 + c->sway_y) * (size_t)(sw + 2) + (size_t)(1 + c->sway);
		k[t] = (int)(c->k * boost * 256);
	}
	fall[nt] = art.rest.fall;
	k[nt] = (int)((M->rest + M->deep * breath()) * boost * 256);
	nt++;
	uint32_t *px = shade.px;
	for (int y = 0; y < sh; y++) {
		for (int x = 0; x < sw; x++, px++) {
			int l = 0;
			for (int t = 0; t < nt; t++)
				l += *fall[t]++ * k[t];
			l >>= 8;
			*px = shade_table[l > 255 ? 255 : l];
		}
		for (int t = 0; t < nt; t++)
			fall[t] += 2;
	}
	if (open_r > 0) {
		size_t n = (size_t)sw * (size_t)sh;
		for (size_t i = 0; i < n; i++) {
			float m = ((float)shade_dist[i] - (open_r - RAMP_PX)) / RAMP_PX;
			if (m >= 1)
				continue;
			shade.px[i] = m <= 0 ? 0 : scale_px(shade.px[i], (uint32_t)(m * 256));
		}
	}
}

/* ── the air: a sheet of plain pixels, what a step drew noted so the next can take it off ─ */
static void air_note(int x, int y, int w, int h)
{
	if (x < 0) w += x, x = 0;
	if (y < 0) h += y, y = 0;
	if (x + w > air.w) w = air.w - x;
	if (y + h > air.h) h = air.h - y;
	if (w <= 0 || h <= 0 || nair_now == MAXRECT)
		return;
	air_now[nair_now++] = (struct rect){ x, y, w, h };
}

static inline void plot(int x, int y, uint32_t c)
{
	if (x >= 0 && y >= 0 && x < air.w && y < air.h) {
		uint32_t *p = air.px + (size_t)y * (size_t)air.w + (size_t)x;
		*p = over_px(c, *p);
	}
}

/* a soft dot, R texels, ink c at its middle with alpha a (0–255) */
static void glow(float fx, float fy, float r, uint32_t c, int a)
{
	int x0 = (int)fx, y0 = (int)fy, n = (int)ceilf(r);
	air_note(x0 - n, y0 - n, 2 * n + 1, 2 * n + 1);
	for (int y = -n; y <= n; y++)
		for (int x = -n; x <= n; x++) {
			float d = hypotf((float)x, (float)y) / r;
			if (d < 1)
				plot(x0 + x, y0 + y, ink_at(c, (int)((float)a * (1 - d) * (1 - d))));
		}
}

/* dark: embers rise from the fires, cooling, swaying in the draught */
static void embers_step(void)
{
	for (int t = 0; t < art.nt; t++) {
		if (rnd(3))
			continue;
		for (int s = 0; s < NSPARK; s++)
			if (!sparks[s].live) {
				sparks[s] = (struct spark){ .live = true, .x = (float)art.torches[t].x + frnd(-22, 22), .y = (float)art.torches[t].y - frnd(10, 70),
					.vx = frnd(-0.8f, 0.8f), .vy = frnd(-3.8f, -1.5f), .ph = frnd(0, 6.28f), .life = 50 + (int)rnd(90), .big = rnd(6) == 0 };
				break;
			}
	}
	for (int s = 0; s < NSPARK; s++) {
		struct spark *e = &sparks[s];
		if (!e->live)
			continue;
		if (++e->age > e->life) {
			e->live = false;
			continue;
		}
		e->ph += 0.21f;
		e->vx += frnd(-0.1f, 0.1f);
		e->x += e->vx + 0.9f * sinf(e->ph);
		e->y += e->vy;
		e->vy *= 0.995f;
		int a = 4 * e->age / (e->life + 1);
		float x = e->x / AIR_DIV, y = e->y / AIR_DIV;
		uint32_t c = pal[a == 0 ? SPARK_HOT : a == 1 ? SPARK : a == 2 ? SPARK_COOL : SPARK_DIM];
		glow(x, y, e->big ? 5.0f : 3.4f, pal[a < 2 ? SPARK : SPARK_COOL], a == 3 ? 120 : 230);
		plot((int)x, (int)y, c);
		if (a < 3)
			plot((int)x + 1, (int)y, c), plot((int)x, (int)y + 1, c), plot((int)x + 1, (int)y + 1, c);
	}
}

/* light: gold dust hanging in the air, catching the light now and then */
static void dust_step(void)
{
	for (int k = 0; k < 3; k++) {
		if (rnd(5))
			continue;
		for (int s = 0; s < NSPARK; s++)
			if (!sparks[s].live) {
				int t = art.nt ? (int)rnd((unsigned)art.nt) : 0;
				bool near = art.nt && rnd(2);
				sparks[s] = (struct spark){ .live = true,
					.x = near ? (float)art.torches[t].x + frnd(-260, 260) : frnd(0, (float)art.w),
					.y = near ? (float)art.torches[t].y + frnd(-180, 220) : frnd(0, (float)art.h),
					.vx = frnd(-0.3f, 0.3f), .vy = frnd(-0.34f, 0.1f), .ph = frnd(0, 6.28f), .life = 90 + (int)rnd(170) };
				break;
			}
	}
	for (int s = 0; s < NSPARK; s++) {
		struct spark *e = &sparks[s];
		if (!e->live)
			continue;
		if (++e->age > e->life) {
			e->live = false;
			continue;
		}
		e->ph += 0.17f;
		e->x += e->vx + 0.16f * sinf(e->ph * 0.4f), e->y += e->vy;
		float tw = sinf(e->ph);
		if (tw < 0.05f)
			continue;                         /* (it turns away: not seen) */
		float x = e->x / AIR_DIV, y = e->y / AIR_DIV;
		glow(x, y, tw > 0.8f ? 3.2f : 2.0f, pal[SPARK], (int)(tw * 230));
		if (tw > 0.75f)
			plot((int)x, (int)y, pal[SPARK_HOT]);
	}
}

/* a petal, turned and seen at an angle: PETAL_S texels, drawn soft once for all at the start */
#define PETAL_S 15
#define PETAL_FRAMES 24
static uint32_t petal_near[PETAL_FRAMES][PETAL_S * PETAL_S], petal_far[PETAL_FRAMES][PETAL_S * PETAL_S];

static void petal_draw(uint32_t *out, int frame, float size, uint32_t body, uint32_t edge)
{
	float th = (float)frame / PETAL_FRAMES * 2 * (float)M_PI;
	float tumble = fabsf(cosf(th * 2 + 0.7f)) * 0.82f + 0.18f;
	float cs = cosf(th), sn = sinf(th);
	for (int y = 0; y < PETAL_S; y++)
		for (int x = 0; x < PETAL_S; x++) {
			int inside = 0, rim = 0;
			for (int j = 0; j < 4; j++)
				for (int i = 0; i < 4; i++) {
					float px = (float)x + (float)i / 4 + 0.125f - PETAL_S / 2.0f, py = (float)y + (float)j / 4 + 0.125f - PETAL_S / 2.0f;
					float u = (cs * px + sn * py) / size, v = (-sn * px + cs * py) / (size * tumble);
					/* (long, narrow at the root, a notch in its tip) */
					float w = 0.64f * sqrtf(fmaxf(0, 1 - u * u)) * (1 + 0.28f * u);
					bool in = fabsf(v) < w && !(u > 0.72f && fabsf(v) < 0.16f);
					inside += in;
					rim += in && (fabsf(v) > w - 0.17f || u < -0.8f || u > 0.82f);
				}
			float a = (float)inside / 16;
			uint32_t c = rim * 2 > inside ? edge : body;
			out[y * PETAL_S + x] = inside ? ink_at(c, (int)(a * (rim * 2 > inside ? 215 : 240))) : 0;
		}
}

static void petals_step(void)
{
	for (int s = 0; s < NPETAL; s++) {
		struct petal *p = &petals[s];
		if (!p->live) {
			if (rnd(30))
				continue;
			bool far = s % 5 >= 3;
			*p = (struct petal){ .live = true, .far = far, .x0 = frnd(-60, (float)art.w + 60), .y = -16,
				.vy = far ? frnd(0.8f, 1.2f) : frnd(1.5f, 2.4f), .amp = far ? frnd(9, 22) : frnd(18, 46), .w = frnd(0.05f, 0.11f),
				.ph = frnd(0, 6.28f), .frame = (int)rnd(PETAL_FRAMES), .turn = 1 + (int)rnd(2) };
			p->x = p->x0;
		}
		if (p->rest > 0) {                    /* (landed: a moment on the ground, then gone) */
			if (--p->rest == 0) {
				p->live = false;
				continue;
			}
		} else {
			p->ph += p->w;
			p->x = p->x0 + p->amp * sinf(p->ph);
			p->y += p->vy * (0.8f + 0.2f * cosf(p->ph * 2));
			p->frame += p->turn;
			if (p->y >= (float)art.h - 12 - (float)(s * 19 % 34)) {
				p->rest = 40 + (int)rnd(60);
				if (p->far)
					p->live = false;
			}
		}
		const uint32_t *f = (p->far ? petal_far : petal_near)[p->frame % PETAL_FRAMES];
		int x0 = (int)(p->x / AIR_DIV) - PETAL_S / 2, y0 = (int)(p->y / AIR_DIV) - PETAL_S / 2;
		air_note(x0, y0, PETAL_S, PETAL_S);
		for (int y = 0; y < PETAL_S; y++)
			for (int x = 0; x < PETAL_S; x++)
				if (f[y * PETAL_S + x])
					plot(x0 + x, y0 + y, f[y * PETAL_S + x]);
	}
}

static void air_step(void);

/* the sprites; and the air already moving at the first picture, as if it had always been */
static void air_setup(void)
{
	if (art.plain)
		return;                       /* (no air) */
	if (art.light)
		for (int f = 0; f < PETAL_FRAMES; f++) {
			petal_draw(petal_near[f], f, 6.4f, pal[DRIFT], pal[DRIFT_LO]);
			petal_draw(petal_far[f], f, 3.8f, pal[DRIFT], pal[DRIFT_LO]);
		}
	for (int s = 0; s < 340; s++) {
		tick++;
		air_step();
	}
}

/* what the last step drew off the sheet, this step's on it; the damage: both */
static void air_step(void)
{
	if (art.plain)
		return;
	for (int k = 0; k < nair_now; k++)
		air_was[k] = air_now[k];
	nair_was = nair_now, nair_now = 0;
	for (int k = 0; k < nair_was; k++) {
		const struct rect *r = &air_was[k];
		for (int y = r->y; y < r->y + r->h; y++)
			memset(air.px + (size_t)y * (size_t)air.w + (size_t)r->x, 0, (size_t)r->w * 4);
	}
	if (art.light) {
		dust_step();
		petals_step();
	} else {
		embers_step();
	}
}

/* ── the smoke: a thread off each flame's tip, in two strands: it curls up to the beam, spreads and creeps along under it,
 * thinning to nothing. A soft brush along each strand, on the haze (scaled up smooth): no state but the flame's time ── */
static void haze_step(void)
{
	float tf = (float)tick;
	for (int t = 0; t < art.nt; t++) {
		const struct torch *c = &art.torches[t];
		int top = c->y - art.anims[0].h / 2;   /* (a flame's tip: the fire's middle, half a strip up) */
		int rw = 480 / HAZE_DIV * 2, rh = (top - art.ceiling + 80) / HAZE_DIV;
		int ox = c->x / HAZE_DIV - rw / 2, oy = (art.ceiling - 60) / HAZE_DIV;
		if (ox < 0) ox = 0;
		if (oy < 0) oy = 0;
		if (ox + rw > haze.w) rw = haze.w - ox;
		if (oy + rh > haze.h) rh = haze.h - oy;
		if (rw <= 0 || rh <= 0)
			continue;
		haze_rect[t][0] = ox, haze_rect[t][1] = oy, haze_rect[t][2] = rw, haze_rect[t][3] = rh;
		for (int y = 0; y < rh; y++)
			memset(haze.px + (size_t)(oy + y) * (size_t)haze.w + (size_t)ox, 0, (size_t)rw * 4);
		for (int w = 0; w < 2; w++) {
			float x0 = (float)c->x / HAZE_DIV + (w ? 1.0f : -1.0f), y0 = (float)top / HAZE_DIV;
			float rise = y0 - (float)art.ceiling / HAZE_DIV;
			float side = w ? 1.0f : -1.0f, ph = tf * 0.15f + (float)t * 1.7f + (float)w * 2.4f;
			float len = rise + 50 + 16 * sinf(tf * 0.011f + (float)t + (float)w);
			for (float d = 0; d < len; d += 1.0f) {
				float u = d / len;
				float amp = 0.6f + 4.2f * u;
				float wig = amp * sinf(0.2f * d - ph) + 0.45f * amp * sinf(0.083f * d - ph * 0.57f + (float)w);
				float past = d > rise ? d - rise : 0;
				float x = x0 + wig + side * past, y = y0 - (d < rise ? d : rise) + (past > 0 ? 0.25f * wig * (past > 20 ? 1 : past / 20) : 0);
				float r = 1.2f + 4.2f * u;
				float dens = (1 - u * u) * (0.66f + 0.34f * sinf(0.1f * d - ph * 1.3f));
				int n = (int)ceilf(r);
				for (int j = -n; j <= n; j++)
					for (int i = -n; i <= n; i++) {
						int sx = (int)x + i, sy = (int)y + j;
						if (sx < ox || sy < oy || sx >= ox + rw || sy >= oy + rh)
							continue;
						float e = ((float)i * (float)i + (float)j * (float)j) / (r * r);
						if (e >= 1)
							continue;
						uint32_t v = smoke_table[(int)(dens * (1 - e) * 255)];
						uint32_t *q = haze.px + (size_t)sy * (size_t)haze.w + (size_t)sx;
						if ((v >> 24) > (*q >> 24))
							*q = v;
					}
			}
		}
	}
}

/* ── the time: a seal, hakubun, its digits cut out of the red, the painting faintly through them; at another third of the frame every minute ── */
/* a's share (0 … 256) of ink h, the rest of ink l */
static uint32_t ink_mix(uint32_t h, uint32_t l, uint32_t a)
{
	uint32_t rb = (((h & 0x00ff00ffu) * a + (l & 0x00ff00ffu) * (256 - a)) >> 8) & 0x00ff00ffu;
	uint32_t g = (((h & 0x0000ff00u) * a + (l & 0x0000ff00u) * (256 - a)) >> 8) & 0x0000ff00u;
	return 0xff000000u | rb | g;
}

/* changes the picture only at the minute, and the steps after it, while the struck ink cools; says so in seal_changed */
static void seal_step(void)
{
	seal_changed = false;
	if (waking)
		return;
	time_t now = world_time();
	long minute = (long)(now / 60);
	if (minute != seal_minute) {
		struct tm tm;
		localtime_r(&now, &tm);
		strftime(seal_digits, sizeof seal_digits, "%I%M", &tm);
		seal_minute = minute;
		/* the spots in turn, a little aside each time (Vogel's spiral, the golden angle): the same pixels only after hours */
		const int *c = art.spots[minute % art.ns];
		int k = (int)(minute % 23);
		float r = SEAL_ASIDE * sqrtf(((float)k + 0.5f) / 23.0f), a = (float)k * 2.39996f;
		seal_x = c[0] + (int)(r * cosf(a)) - sealp.w / 2;
		seal_y = c[1] + (int)(r * sinf(a)) - sealp.h / 2;
		seal_struck = SEAL_COOL;
	}
	if (!seal_struck)
		return;
	seal_changed = true;
	seal_struck--;
	uint32_t ink = ink_mix(pal[SEAL_HOT], pal[SEAL_INK], (uint32_t)(seal_struck * seal_struck * 256 / (SEAL_COOL * SEAL_COOL)));
	int atlas = art.seal_w + 10 * art.digit_w;
	for (int y = 0; y < sealp.h; y++)
		for (int x = 0; x < sealp.w; x++)
			sealp.px[y * sealp.w + x] = ink_at(ink, art.seal[y * atlas + x]);
	/* the digits cut out: two rows of two, centred */
	int x0 = (sealp.w - 2 * art.digit_w) / 2, y0 = (sealp.h - 2 * art.digit_h) / 2;
	for (int d = 0; d < 4; d++) {
		int gx = x0 + (d & 1) * art.digit_w, gy = y0 + (d >> 1) * art.digit_h;
		const uint8_t *g = art.seal + art.seal_w + (seal_digits[d] & 15) * art.digit_w;
		for (int y = 0; y < art.digit_h; y++)
			for (int x = 0; x < art.digit_w; x++) {
				int m = g[y * atlas + x];
				if (m) {
					uint32_t *q = &sealp.px[(gy + y) * sealp.w + gx + x];
					*q = ink_at(pal[SEAL_CUT], m * SEAL_THROUGH / 256) + scale_px(*q, (uint32_t)(256 - m));
				}
			}
	}
}

/* the strips: a frame each its own time */
static void anims_step(double now)
{
	for (int i = 0; i < art.na; i++) {
		struct anim *a = &art.anims[i];
		if (now >= a->next) {
			a->next = now + a->ms;
			a->frame = (a->frame + 1) % a->n;
		}
	}
}

/* one step of the world; open_r: how far from the figure's place it has opened, in pixels: wholly, up to RAMP_PX less (0: shut) */
static void world_step(double now, float open_r)
{
	if (art.plain) {                  /* (the strips alone) */
		anims_step(now);
		return;
	}
	for (int t = 0; t < art.nt; t++)
		torch_step(&art.torches[t]);
	shade_step(open_r);
	if (art.haze)
		haze_step();
	air_step();
	anims_step(now);
	seal_step();
}

/* the painting, opening: dst = paint, clear up to r - RAMP_PX from the figure's place, whole beyond r, on the rows and spans
 * between where that soft edge was and where it is (a ring: all that changed). was: r at the last call; TILES marks what
 * changed, TILE × TILE pixels */
#define TILE 64
static long open_changed;
/* (gentle at both ends: dwl's smooth) */
static double smooth(double q)
{
	q = q < 0 ? 0 : q > 1 ? 1 : q;
	return q * q * (3 - 2 * q);
}
/* a plain scene's, r of far still open: the painting from the top down to the rod — the lock's own, its six inks and
 * a gold block 8 × 10 at each end —, clear under it; the rows between where the rod was and where it is */
static void plain_open(const uint32_t *paint, uint32_t *dst, uint8_t *tiles, float r, float was, float far)
{
#define ROD_INK(r, g, b) (0xff000000u | (uint32_t)(r) << 16 | (uint32_t)(g) << 8 | (uint32_t)(b))   /* (v9-spec 6's own, as dwl's lockroll) */
	static const uint32_t band[PLAIN_ROD] = { ROD_INK(63, 11, 0), ROD_INK(150, 73, 63), ROD_INK(150, 73, 63),
		ROD_INK(127, 38, 34), ROD_INK(127, 38, 34), ROD_INK(127, 38, 34), ROD_INK(127, 38, 34), ROD_INK(116, 41, 36),
		ROD_INK(116, 41, 36), ROD_INK(74, 23, 19), ROD_INK(74, 23, 19), ROD_INK(32, 14, 12) };
	int W = art.w, H = art.h, tw = (W + TILE - 1) / TILE;
	float q = r / far, qw = was / far;
	int foot = (int)lround((H + PLAIN_ROD) * (1 - (q < 0 ? 0 : q > 1 ? 1 : q))) - PLAIN_ROD;
	int foot_was = (int)lround((H + PLAIN_ROD) * (1 - (qw < 0 ? 0 : qw > 1 ? 1 : qw))) - PLAIN_ROD;
	int a = foot < foot_was ? foot : foot_was, b = (foot > foot_was ? foot : foot_was) + PLAIN_ROD;
	if (waking)
		return;                       /* (it leaves whole) */
	for (int y = a < 0 ? 0 : a; y < b && y < H; y++) {
		uint32_t *d = dst + (size_t)y * (size_t)W;
		if (y < foot) {
			memcpy(d, paint + (size_t)y * (size_t)W, (size_t)W * 4);
		} else if (y < foot + PLAIN_ROD) {
			int k = y - foot;
			for (int x = 0; x < W; x++)
				d[x] = k >= 1 && k <= PLAIN_ROD - 2 && (x < 8 || x >= W - 8) ? ROD_INK(226, 181, 64) : band[k];
		} else {
			memset(d, 0, (size_t)W * 4);
		}
		open_changed += W;
		memset(tiles + (size_t)(y / TILE) * (size_t)tw, 1, (size_t)tw);
	}
}
static void paint_open(const uint32_t *paint, uint32_t *dst, uint8_t *tiles, float r, float was)
{
	int W = art.w, H = art.h, cx = art.cx, cy = art.cy, tw = (W + TILE - 1) / TILE;
	if (art.plain) {                  /* (how far the far corner is: front_max's own) */
		float fw = fmaxf((float)cx, (float)(W - cx)), fh = fmaxf((float)cy, (float)(H - cy));
		plain_open(paint, dst, tiles, r, was, hypotf(fw, fh) + RAMP_PX + 2);
		return;
	}
	float lo = fminf(r, was) - RAMP_PX, hi = fmaxf(r, was);
	if (lo < 0) lo = 0;
	for (int y = 0; y < H; y++) {
		float dy = (float)y + 0.5f - (float)cy, ady = fabsf(dy);
		if (ady >= hi)
			continue;
		float xo = sqrtf(hi * hi - dy * dy), xi = lo > ady ? sqrtf(lo * lo - dy * dy) : 0;
		for (int side = 0; side < 2; side++) {
			int a = side ? (int)((float)cx + xi) : (int)((float)cx - xo), b = side ? (int)((float)cx + xo) + 1 : (int)((float)cx - xi) + 1;
			if (a < 0) a = 0;
			if (b > W) b = W;
			if (a >= b)
				continue;
			const uint32_t *s = paint + (size_t)y * (size_t)W;
			uint32_t *d = dst + (size_t)y * (size_t)W;
			for (int x = a; x < b; x++) {
				float dx = (float)x + 0.5f - (float)cx;
				float m = (sqrtf(dx * dx + dy * dy) - (r - RAMP_PX)) / RAMP_PX;
				d[x] = m >= 1 ? s[x] : m <= 0 ? 0 : scale_px(s[x], (uint32_t)(m * 256));
			}
			open_changed += b - a;
			for (int t = a / TILE; t <= (b - 1) / TILE; t++)
				tiles[(size_t)(y / TILE) * (size_t)tw + (size_t)t] = 1;
		}
	}
}
