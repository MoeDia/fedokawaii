/*
 * kawa-lockmod — the lock screen's own part of gtklock (a gtklock 4 module; kawa-lock loads it
 * with -m ~/.local/lib/fedokawaii/kawa-lockmod.so). His card (S239, S241.1, 10 Dec 2026; tools/build-lock4.py):
 *
 *  The scene. KAWA_LOCK_ART/lock-ground.png (the desk, 1920 x 1080), lock-card-back.png and lock-card-face.png (his
 *  drawing, 71 and 70 x 101 art px, drawn 4 screen px each, centred, its top at y 230; its own border, no frame round
 *  it), lock-box.png (284 x 40, frame A with the desk inside, 32 px under the card), lock-dot.png (8 x 8, round, the
 *  accent: one per key, 16 px apart, the row centred, never more than 14 shown) and lock-caret.png (2 x 16, after the
 *  dots). The ground covers the screen (a whole number of times its size, centred).
 *  Wrong: the card shakes sideways, -10 10 -8 8 -5 5 -2 0 px, a step every 40 ms, stepped; then the dots clear. It
 *  stays face down. Right: gtklock has the password's yes before anything moves (it quits its application, and
 *  unlocks in the application's shutdown); this module's hook on that shutdown runs first, while the lock still
 *  stands: the card turns — narrowed to its edge in 6 steps of 34 ms, columns sampled nearest so every pixel stays
 *  whole, then widened to the face in 6 more —, the face holds 1.2 s, and the hook returns: gtklock unlocks, the
 *  desktop at once. Nothing fades (design-system §11: the lock card's shake and turn are two of its three moves).
 *
 *  gtklock's own line stays for the keys, unseen (opacity 0). What PAM says on the way (an expiring
 *  password, a finger to place) is one line of words below the box, the newest try's, each once.
 *
 *  The screens. Nothing touched for 5 s while the lock shows — the screensaver not over it —, the
 *  screens go dark (kawa-lock --screens off); any key, click, scroll or move lights them again straight
 *  onto the lock (--screens on). kawa-lock notes them in $XDG_RUNTIME_DIR/kawa-screens — "off" before
 *  they go dark, "on" once lit, "resumed" once lit as the computer wakes, the file's time the moment. The
 *  key that lights screens dark for longer than 2 s only wakes; after a sleep, every key and click in the
 *  first 2 s only wakes. An Enter in an empty box is never a try.
 *
 * Without its art only the guard runs: gtklock's plain line. Built by theme.sh (Makefile) against GTK 3.
 */
#define _GNU_SOURCE
#include <fcntl.h>
#include <limits.h>
#include <math.h>
#include <stdio.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>
#include <gtk/gtk.h>

/* gtklock 4's window, as its modules see it (gtklock-module.h, MIT, Jovan Lanik) — the
 * fields must stay in this order: gtklock hands us its own */
struct Window {
	GdkMonitor *monitor;
	GtkWidget *window;
	GtkWidget *overlay;
	GtkWidget *window_box;
	GtkWidget *body_revealer;
	GtkWidget *body_grid;
	GtkWidget *input_label;
	GtkWidget *input_field;
	GtkWidget *message_revealer;
	GtkWidget *message_scrolled_window;
	GtkWidget *message_box;
	GtkWidget *unlock_button;
	GtkWidget *error_label;
	GtkWidget *warning_label;
	GtkWidget *info_box;
	GtkWidget *time_box;
	GtkWidget *clock_label;
	GtkWidget *date_label;
	void *module_data[];
};
struct GtkLock;

const gchar module_name[] = "kawa";
const guint module_major_version = 4;
const guint module_minor_version = 0;

#define GUARD_US (2 * G_USEC_PER_SEC)
#define DARK_AFTER_US (5 * G_USEC_PER_SEC)

static int self_id;
static char screens[PATH_MAX], saver[PATH_MAX];   /* kawa-lock's note; the screensaver's lock */
static gint64 touched_at;                 /* the last input (µs, real time), the lock's start first */
static gint64 woken;                      /* the "off" note already answered (its time) */
static guint waking_key;                  /* the key that woke them, swallowed until it is let go */
static gboolean saver_was_up;
enum { NONE, OFF, ON, RESUMED };

/* kawa-lock's note: what it says, and *when (µs, real time) it was written */
static int note(gint64 *when)
{
	char buf[16] = { 0 };
	struct stat st;
	int fd = open(screens, O_RDONLY | O_CLOEXEC);
	if (fd < 0)
		return NONE;
	ssize_t n = read(fd, buf, sizeof buf - 1);
	int r = fstat(fd, &st);
	close(fd);
	if (n <= 0 || r < 0)
		return NONE;
	*when = (gint64)st.st_mtim.tv_sec * G_USEC_PER_SEC + st.st_mtim.tv_nsec / 1000;
	return !strncmp(buf, "off", 3) ? OFF : !strncmp(buf, "on", 2) ? ON : !strncmp(buf, "resumed", 7) ? RESUMED : NONE;
}
static void screens_set(const char *how)
{
	gchar *argv[] = { "kawa-lock", "--screens", (gchar *)how, NULL };
	g_spawn_async(NULL, argv, NULL, G_SPAWN_SEARCH_PATH | G_SPAWN_STDOUT_TO_DEV_NULL |
			G_SPAWN_STDERR_TO_DEV_NULL, NULL, NULL, NULL, NULL);
}
/* the screensaver shows (it holds its lock file while it runs): the lock under it is not idle */
static gboolean saver_up(void)
{
	int fd = open(saver, O_RDONLY | O_CLOEXEC);
	if (fd < 0)
		return FALSE;
	gboolean up = flock(fd, LOCK_SH | LOCK_NB) < 0;
	close(fd);
	return up;
}

static void scene_sleep(gboolean sleep);

/* every input on the lock, before the lock sees it: the 5 s clock set again; dark screens lit.
 * True when the input only wakes (above) — then it goes no further */
static gboolean waking(void)
{
	gint64 mt = 0, now = g_get_real_time();
	int n = note(&mt);
	touched_at = now;
	if (n == OFF && mt != woken) {
		woken = mt;
		screens_set("on");
		scene_sleep(FALSE);
		return now - mt > GUARD_US;
	}
	return n == RESUMED && now >= mt && now - mt < GUARD_US;
}
/* four times a second: nothing touched for 5 s on lit screens, the screensaver not over the lock — dark */
static gboolean idle_tick(gpointer data)
{
	gint64 mt = 0, now = g_get_real_time();
	int n = note(&mt);
	gboolean up = saver_up();
	(void)data;
	if (saver_was_up && !up)
		touched_at = now;                 /* (the saver washed off: the lock seen from now) */
	saver_was_up = up;
	scene_sleep((n == OFF && mt != woken) || up);   /* (asked to light: alive as the picture comes) */
	if (n == OFF || up)
		return G_SOURCE_CONTINUE;
	if (now - MAX(touched_at, mt) >= DARK_AFTER_US) {
		touched_at = now;
		screens_set("off");
	}
	return G_SOURCE_CONTINUE;
}

static gboolean on_key(GtkWidget *w, GdkEventKey *ev, gpointer data)
{
	struct Window *win = data;
	(void)w;
	if (waking_key && ev->hardware_keycode == waking_key) {   /* (its repeats, then its release) */
		if (ev->type == GDK_KEY_RELEASE)
			waking_key = 0;
		return TRUE;
	}
	if (waking()) {
		if (ev->type == GDK_KEY_PRESS) {
			waking_key = ev->hardware_keycode;
		}
		return TRUE;
	}
	if (ev->type == GDK_KEY_PRESS && win->input_field && gtk_widget_has_focus(win->input_field) &&
			(ev->keyval == GDK_KEY_Return || ev->keyval == GDK_KEY_KP_Enter ||
			 ev->keyval == GDK_KEY_ISO_Enter) &&
			gtk_entry_get_text_length(GTK_ENTRY(win->input_field)) == 0)
		return TRUE;                      /* an empty box: nothing to try */
	return FALSE;
}

static gboolean on_button(GtkWidget *w, GdkEventButton *ev, gpointer data)
{
	(void)w, (void)ev, (void)data;
	return waking();
}
static gboolean on_move(GtkWidget *w, GdkEvent *ev, gpointer data)   /* a move or a scroll */
{
	(void)w, (void)ev, (void)data;
	waking();
	return FALSE;
}

/* gtklock puts an eye on the line's end each time the keyboard moves to another screen's lock (a
 * monitor off and on): never drawn here — taken off as it is set, before any picture of it loads
 * (an icon that fails to load aborts GTK 3: a lock screen gone) */
static void no_icon(GObject *o, GParamSpec *p, gpointer data)
{
	(void)p, (void)data;
	if (gtk_entry_get_icon_name(GTK_ENTRY(o), GTK_ENTRY_ICON_SECONDARY))
		gtk_entry_set_icon_from_icon_name(GTK_ENTRY(o), GTK_ENTRY_ICON_SECONDARY, NULL);
}


/* ── the scene ────────────────────────────────────────────────────────────────────────── */
#define SCENE_W 1920
#define SCENE_H 1080
#define CARD_S 4                          /* screen px per art px */
#define CARD_TOP 230
#define BOX_GAP 32
#define PITCH 16
#define MAX_SHOWN 14
#define SHAKE_MS 40
#define TURN_MS 34
#define TURN_STEPS 6
#define FACE_MS 1200

static cairo_surface_t *ground, *box, *dot, *caret, *back, *face, *rim;   /* rim: 1 x 1, the light desk's hairline ink (absent in dark) */
static int bw, bh, dw, dh, cw, ch, kw, kh, fcw, fch;
static gboolean asleep;
static GList *looks;
static const int shake[] = { -10, 10, -8, 8, -5, 5, -2, 0 };

struct look {
	struct Window *win;
	GtkWidget *area, *words;
	int shown;                            /* the dots in the box (the line, until a try is answered) */
	gboolean trying;                      /* Enter pressed, PAM answering: the line's clearing is no delete */
	int dx;                               /* the card's shake: px from its place */
	cairo_surface_t *card;                /* the card as drawn now: the back, the face, or a step of the turn */
	guint words_src;
	int seen[2];
};
static int shake_at = -1;                 /* the shake's step (-1: still); one clock for every screen */
static guint shake_src;

static cairo_surface_t *load(const char *dir, const char *name, int *w, int *h)
{
	char *p = g_build_filename(dir, name, NULL);
	cairo_surface_t *s = cairo_image_surface_create_from_png(p);
	g_free(p);
	if (cairo_surface_status(s) != CAIRO_STATUS_SUCCESS) {
		cairo_surface_destroy(s);
		return NULL;
	}
	if (w)
		*w = cairo_image_surface_get_width(s), *h = cairo_image_surface_get_height(s);
	return s;
}
static gboolean scene_load(const char *dir)
{
	int w, h;
	ground = load(dir, "lock-ground.png", &w, &h);
	box = load(dir, "lock-box.png", &bw, &bh);
	dot = load(dir, "lock-dot.png", &dw, &dh);
	caret = load(dir, "lock-caret.png", &cw, &ch);
	back = load(dir, "lock-card-back.png", &kw, &kh);
	face = load(dir, "lock-card-face.png", &fcw, &fch);
	rim = load(dir, "lock-card-rim.png", NULL, NULL);
	return ground && box && dot && caret && back && face && w == SCENE_W && h == SCENE_H && kh == fch;
}
/* the scene's scale on this screen (whole, so every pixel stays one block) and its origin */
static int fit(GtkWidget *a, int *ox, int *oy)
{
	int W = gtk_widget_get_allocated_width(a), H = gtk_widget_get_allocated_height(a);
	int n = MAX(1, MAX((W + SCENE_W - 1) / SCENE_W, (H + SCENE_H - 1) / SCENE_H));
	if (W < SCENE_W && H < SCENE_H)
		n = 1;
	*ox = (W - SCENE_W * n) / 2, *oy = (H - SCENE_H * n) / 2;
	return n;
}
static void put(cairo_t *cr, cairo_surface_t *s, int x, int y, int n)
{
	cairo_save(cr);
	cairo_translate(cr, x, y);
	cairo_scale(cr, n, n);
	cairo_set_source_surface(cr, s, 0, 0);
	cairo_pattern_set_filter(cairo_get_source(cr), CAIRO_FILTER_NEAREST);
	cairo_paint(cr);
	cairo_restore(cr);
}
/* a side of the card narrowed to frac of its width, every column one of its own, sampled nearest (the turn) */
static cairo_surface_t *narrowed(cairo_surface_t *side, double frac)
{
	int w = cairo_image_surface_get_width(side), h = cairo_image_surface_get_height(side);
	int cols = MAX(1, (int)lround(w * frac));
	cairo_surface_flush(side);
	cairo_surface_t *o = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, cols, h);
	unsigned char *src = cairo_image_surface_get_data(side), *dst = cairo_image_surface_get_data(o);
	int ss = cairo_image_surface_get_stride(side), ds = cairo_image_surface_get_stride(o);
	for (int c = 0; c < cols; c++) {
		int from = MIN(w - 1, (int)((c + 0.5) * w / cols));
		for (int y = 0; y < h; y++)
			memcpy(dst + y * ds + 4 * c, src + y * ss + 4 * from, 4);
	}
	cairo_surface_mark_dirty(o);
	return o;
}
/* the card's 1 px hairline (light only: its cream rim is lost on the light desk, S245.1), on its outermost screen pixels
   and along its rounded corners, so the card keeps its 284 px and the box under it stays its full width: a strip n px
   thick inside every exposed side of an opaque art pixel, and a square n px in each inner corner of a step, where two
   strips would only touch at a point (the line 4-connected all round, as a window's hairline) */
static void rimmed(cairo_t *cr, cairo_surface_t *s, double x, double y, int sc, int n)
{
	int w = cairo_image_surface_get_width(s), h = cairo_image_surface_get_height(s);
	int st = cairo_image_surface_get_stride(s);
	unsigned char *d, *r = cairo_image_surface_get_data(rim);
	cairo_surface_flush(s);
	cairo_surface_flush(rim);
	d = cairo_image_surface_get_data(s);
	cairo_set_source_rgb(cr, r[2] / 255.0, r[1] / 255.0, r[0] / 255.0);
#define SOLID(i, j) ((i) >= 0 && (j) >= 0 && (i) < w && (j) < h && d[(j) * st + 4 * (i) + 3])
	for (int j = 0; j < h; j++)
		for (int i = 0; i < w; i++) {
			if (!SOLID(i, j))
				continue;
			double px = x + i * sc, py = y + j * sc;
			gboolean u = !SOLID(i, j - 1), dn = !SOLID(i, j + 1), l = !SOLID(i - 1, j), rt = !SOLID(i + 1, j);
			if (u)
				cairo_rectangle(cr, px, py, sc, n);
			if (dn)
				cairo_rectangle(cr, px, py + sc - n, sc, n);
			if (l)
				cairo_rectangle(cr, px, py, n, sc);
			if (rt)
				cairo_rectangle(cr, px + sc - n, py, n, sc);
			if (!u && !l && !SOLID(i - 1, j - 1))
				cairo_rectangle(cr, px, py, n, n);
			if (!u && !rt && !SOLID(i + 1, j - 1))
				cairo_rectangle(cr, px + sc - n, py, n, n);
			if (!dn && !l && !SOLID(i - 1, j + 1))
				cairo_rectangle(cr, px, py + sc - n, n, n);
			if (!dn && !rt && !SOLID(i + 1, j + 1))
				cairo_rectangle(cr, px + sc - n, py + sc - n, n, n);
		}
#undef SOLID
	cairo_fill(cr);
}
static gboolean draw(GtkWidget *a, cairo_t *cr, gpointer data)
{
	struct look *l = data;
	int ox, oy, n = fit(a, &ox, &oy);
	cairo_surface_t *card = l->card ? l->card : back;
	int cardw = cairo_image_surface_get_width(card);
	int bx = ox + (SCENE_W - bw) / 2 * n, by = oy + (CARD_TOP + kh * CARD_S + BOX_GAP) * n;
	put(cr, ground, ox, oy, n);
	/* the card: centred on the screen's middle, its top at y 230; the narrowed turn stays centred */
	put(cr, card, ox + (SCENE_W / 2 + l->dx) * n - cardw * CARD_S * n / 2, oy + CARD_TOP * n, CARD_S * n);
	if (rim)
		rimmed(cr, card, ox + (SCENE_W / 2 + l->dx) * n - cardw * CARD_S * n / 2, oy + CARD_TOP * n, CARD_S * n, n);
	put(cr, box, bx, by, n);
	int k = MIN(l->shown, MAX_SHOWN);
	gboolean typing = !l->card && shake_at < 0 && gtk_widget_has_focus(l->win->input_field);
	int row = k * PITCH + (typing ? 6 : 0);  /* the dots, then the caret: the row centred in the box */
	int sx = bx + ((bw - row) / 2 + PITCH / 2) * n, my = by + bh * n / 2;
	for (int i = 0; i < k; i++)
		put(cr, dot, sx + (i * PITCH - dw / 2) * n, my - dh * n / 2, n);
	if (typing)
		put(cr, caret, sx + (k * PITCH - 4 + (k ? 2 : 0)) * n - (k ? 0 : cw * n / 2), my - ch * n / 2, n);
	return TRUE;
}
static void redraw_all(void)
{
	for (GList *g = looks; g; g = g->next)
		gtk_widget_queue_draw(((struct look *)g->data)->area);
}
/* no frames wanted (the screens dark, the saver over it): no timer wakes this process */
static void scene_sleep(gboolean sleep)
{
	if (sleep == asleep || !ground)
		return;
	asleep = sleep;
	if (!sleep)
		redraw_all();
}
/* the wrong password's shake: a step every 40 ms on every screen, then the dots gone */
static gboolean shake_step(gpointer data)
{
	(void)data;
	shake_at++;
	for (GList *g = looks; g; g = g->next) {
		struct look *l = g->data;
		if (shake_at < (int)G_N_ELEMENTS(shake))
			l->dx = shake[shake_at];
		else
			l->dx = 0, l->shown = 0;
	}
	redraw_all();
	if (shake_at < (int)G_N_ELEMENTS(shake))
		return G_SOURCE_CONTINUE;
	shake_at = -1;
	shake_src = 0;
	return G_SOURCE_REMOVE;
}
/* the right password: the turn and the face, played while the lock still stands (the hook below) */
struct turn { GMainLoop *loop; int at; };
static gboolean turn_step(gpointer data)
{
	struct turn *t = data;
	int i = ++t->at;                      /* 1..6: the back narrowing; 7..12: the face widening; 13: the face held */
	cairo_surface_t *side = i <= TURN_STEPS ? back : face;
	double frac = i <= TURN_STEPS ? cos(i * G_PI / 2 / TURN_STEPS) : cos((2 * TURN_STEPS - i) * G_PI / 2 / TURN_STEPS);
	for (GList *g = looks; g; g = g->next) {
		struct look *l = g->data;
		if (l->card && l->card != back && l->card != face)
			cairo_surface_destroy(l->card);
		l->card = i > 2 * TURN_STEPS ? face : narrowed(side, frac);
		l->dx = 0;
	}
	redraw_all();
	if (i <= 2 * TURN_STEPS) {
		g_timeout_add(i == 2 * TURN_STEPS ? FACE_MS : TURN_MS, turn_step, t);
		return G_SOURCE_REMOVE;
	}
	g_main_loop_quit(t->loop);
	return G_SOURCE_REMOVE;
}
static gboolean on_unlock(GSignalInvocationHint *hint, guint n, const GValue *v, gpointer data)
{
	(void)hint, (void)n, (void)v, (void)data;
	gboolean yes = FALSE;
	for (GList *g = looks; g; g = g->next)
		yes |= ((struct look *)g->data)->trying;   /* (a try answered by nothing but the quit: the password's yes) */
	if (!yes || asleep || !ground)
		return FALSE;                     /* (a quit by a signal, or nothing on screen: unlocked as it comes) */
	if (shake_src)
		g_source_remove(shake_src), shake_src = 0, shake_at = -1;
	struct turn t = { g_main_loop_new(NULL, FALSE), 0 };
	g_timeout_add(TURN_MS, turn_step, &t);
	g_main_loop_run(t.loop);
	g_main_loop_unref(t.loop);
	return FALSE;                         /* (once: the hook goes with the lock) */
}
static void on_changed(GtkEditable *e, gpointer data)
{
	struct look *l = data;
	int len = (int)gtk_entry_get_text_length(GTK_ENTRY(e));
	if (!l->trying && shake_at < 0)       /* (the line emptied for PAM, or a shake: its dots stay until it ends) */
		l->shown = len;
	gtk_widget_queue_draw(l->area);
}
static void on_state(GObject *o, GParamSpec *p, gpointer data)
{
	(void)o, (void)p;
	gtk_widget_queue_draw(((struct look *)data)->area);
}
/* what PAM said: gtklock's info bars in its unseen box — every try's so far, errors first, each
 * try's after the ones before it — counted into n; with s, the words of those past l->seen, each once */
static void bars_read(struct look *l, int n[2], GString *s)
{
	GList *bars = gtk_container_get_children(GTK_CONTAINER(l->win->message_box));
	n[0] = n[1] = 0;
	for (GList *b = bars; b; b = b->next) {
		if (!GTK_IS_INFO_BAR(b->data))
			continue;
		int k = gtk_info_bar_get_message_type(b->data) == GTK_MESSAGE_INFO;
		if (n[k]++ < l->seen[k] || !s)
			continue;
		GList *ws = gtk_container_get_children(GTK_CONTAINER(gtk_info_bar_get_content_area(b->data)));
		for (GList *w = ws; w; w = w->next) {
			const char *t = GTK_IS_LABEL(w->data) ? gtk_label_get_text(w->data) : NULL;
			if (t && *t && !strstr(s->str, t))
				g_string_append_printf(s, "%s%s", s->len ? "\n" : "", t);
		}
		g_list_free(ws);
	}
	g_list_free(bars);
}
static gboolean words_show(gpointer data)
{
	struct look *l = data;
	int n[2];
	GString *s = g_string_new(NULL);
	l->words_src = 0;
	bars_read(l, n, s);
	gtk_label_set_text(GTK_LABEL(l->words), s->str);
	g_string_free(s, TRUE);
	return G_SOURCE_REMOVE;
}
/* the line's place: across the screen's middle, 32 px (the scene's) under the box */
static gboolean place_words(GtkOverlay *o, GtkWidget *w, GdkRectangle *r, gpointer data)
{
	struct look *l = data;
	int ox, oy, W, h, n;
	if (w != l->words)
		return FALSE;
	n = fit(l->area, &ox, &oy);
	W = gtk_widget_get_allocated_width(GTK_WIDGET(o));
	gtk_widget_get_preferred_width(w, NULL, &r->width);
	r->width = MIN(r->width, W);
	gtk_widget_get_preferred_height_for_width(w, r->width, NULL, &h);
	r->height = h;
	r->x = (W - r->width) / 2;
	r->y = oy + (CARD_TOP + kh * CARD_S + BOX_GAP + bh + 32) * n;
	return TRUE;
}
static void on_bars(GtkContainer *box_, GtkWidget *bar, gpointer data)
{
	struct look *l = data;
	(void)box_, (void)bar;
	if (!l->words_src)
		l->words_src = g_idle_add(words_show, l);
}
static void on_try(GtkEntry *e, gpointer data)   /* Enter: after gtklock's own handler */
{
	struct look *l = data;
	l->trying = gtk_entry_get_text_length(e) > 0;
	if (l->words) {
		int n[2];
		bars_read(l, n, NULL);
		l->seen[0] = n[0], l->seen[1] = n[1];
		gtk_label_set_text(GTK_LABEL(l->words), "");
	}
}
static void on_error(GObject *o, GParamSpec *p, gpointer data)   /* gtklock's error line: a wrong one */
{
	struct look *l = data;
	const char *t = gtk_label_get_text(GTK_LABEL(o));
	(void)p;
	if (!t || !*t)
		return;
	for (GList *g = looks; g; g = g->next)
		((struct look *)g->data)->trying = FALSE;
	(void)l;
	if (!shake_src) {                     /* the card shakes; the dots go when it is still again */
		shake_at = -1;
		shake_src = g_timeout_add(SHAKE_MS, shake_step, NULL);
		shake_step(NULL);
	}
}

void on_activation(struct GtkLock *gtklock, int id)
{
	(void)gtklock;
	self_id = id;
	const char *run = g_getenv("XDG_RUNTIME_DIR"), *art = g_getenv("KAWA_LOCK_ART");
	g_snprintf(screens, sizeof screens, "%s/kawa-screens", run && *run ? run : "/nonexistent");
	g_snprintf(saver, sizeof saver, "%s/kawa-saver.lock", run && *run ? run : "/nonexistent");
	touched_at = g_get_real_time();
	saver_was_up = saver_up();
	g_timeout_add(250, idle_tick, NULL);   /* (dark 5.0–5.25 s after the last input) */
	if (!art || !*art || !scene_load(art))
		ground = NULL;
	else
		g_signal_add_emission_hook(g_signal_lookup("shutdown", G_TYPE_APPLICATION), 0, on_unlock, NULL, NULL);
}

void on_window_create(struct GtkLock *gtklock, struct Window *win)
{
	(void)gtklock;
	/* every key and click passes here first (a window's handlers run before its own) */
	g_signal_connect(win->window, "key-press-event", G_CALLBACK(on_key), win);
	g_signal_connect(win->window, "key-release-event", G_CALLBACK(on_key), win);
	g_signal_connect(win->window, "button-press-event", G_CALLBACK(on_button), win);
	g_signal_connect(win->window, "button-release-event", G_CALLBACK(on_button), win);
	gtk_widget_add_events(win->window, GDK_POINTER_MOTION_MASK | GDK_SCROLL_MASK | GDK_SMOOTH_SCROLL_MASK);
	g_signal_connect(win->window, "motion-notify-event", G_CALLBACK(on_move), win);
	g_signal_connect(win->window, "scroll-event", G_CALLBACK(on_move), win);
	if (win->input_field)
		g_signal_connect(win->input_field, "notify::secondary-icon-name", G_CALLBACK(no_icon), NULL);
	if (!ground || !win->overlay || !GTK_IS_OVERLAY(win->overlay) || !win->window_box || !win->input_field)
		return;
	/* the scene under the layout: the overlay's main child, gtklock's box over it */
	struct look *l = g_new0(struct look, 1);
	l->win = win;
	l->area = gtk_drawing_area_new();
	gtk_widget_set_can_focus(l->area, FALSE);
	g_signal_connect(l->area, "draw", G_CALLBACK(draw), l);
	g_object_ref(win->window_box);
	gtk_container_remove(GTK_CONTAINER(win->overlay), win->window_box);
	gtk_container_add(GTK_CONTAINER(win->overlay), l->area);
	gtk_overlay_add_overlay(GTK_OVERLAY(win->overlay), win->window_box);
	g_object_unref(win->window_box);
	if (win->message_box && GTK_IS_CONTAINER(win->message_box)) {
		l->words = gtk_label_new(NULL);
		gtk_widget_set_name(l->words, "error-label");
		gtk_label_set_line_wrap(GTK_LABEL(l->words), TRUE);
		gtk_label_set_max_width_chars(GTK_LABEL(l->words), 60);
		gtk_label_set_justify(GTK_LABEL(l->words), GTK_JUSTIFY_CENTER);
		gtk_overlay_add_overlay(GTK_OVERLAY(win->overlay), l->words);
		gtk_overlay_set_overlay_pass_through(GTK_OVERLAY(win->overlay), l->words, TRUE);
		g_signal_connect(win->overlay, "get-child-position", G_CALLBACK(place_words), l);
		g_signal_connect(win->message_box, "add", G_CALLBACK(on_bars), l);
		g_signal_connect(win->message_box, "remove", G_CALLBACK(on_bars), l);
	}
	gtk_style_context_add_class(gtk_widget_get_style_context(win->window), "kawa");
	gtk_widget_set_opacity(win->window_box, 0);
	g_signal_connect(win->input_field, "changed", G_CALLBACK(on_changed), l);
	g_signal_connect(win->input_field, "notify::has-focus", G_CALLBACK(on_state), l);
	g_signal_connect(win->input_field, "notify::sensitive", G_CALLBACK(on_state), l);
	g_signal_connect_after(win->input_field, "activate", G_CALLBACK(on_try), l);
	if (win->error_label)
		g_signal_connect(win->error_label, "notify::label", G_CALLBACK(on_error), l);
	win->module_data[self_id] = l;
	looks = g_list_prepend(looks, l);
}

void on_window_destroy(struct GtkLock *gtklock, struct Window *win)
{
	(void)gtklock;
	struct look *l = win->module_data[self_id];
	if (!l)
		return;
	looks = g_list_remove(looks, l);
	if (l->words_src)
		g_source_remove(l->words_src);
	/* (gtklock destroys the window's insides after this: no signal of theirs may still reach l) */
	g_signal_handlers_disconnect_by_data(win->input_field, l);
	if (win->error_label)
		g_signal_handlers_disconnect_by_data(win->error_label, l);
	if (l->words) {
		g_signal_handlers_disconnect_by_data(win->message_box, l);
		g_signal_handlers_disconnect_by_data(win->overlay, l);
	}
	g_free(l);
	win->module_data[self_id] = NULL;
}
