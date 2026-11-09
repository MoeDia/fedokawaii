---
id: c-dwl-patch
title: A patch to dwl: a change kept as a file
part: 2
minutes: 25
needs: [c-dwl-config]
standard: 2
software: gcc 16.2
---
## remember
```quiz
q: Which kind of type lets its members share one place in memory?
a: union
q: Which file does dwl's make copy once, from config.def.h?
a: config.h
```

## example
Today's patch paints a band across the bottom third of dwl's background. The band needs a y and a height, from the screen's height, in whole pixels. This compares two ways to write it.

```c
#include <stdio.h>

#define LENGTH(X) (sizeof X / sizeof X[0])

struct box {
    int y;
    int height;
};

static struct box third_naive(int screen)
{
    return (struct box){.y = screen * 2 / 3, .height = screen / 3};
}

static struct box third(int screen)
{
    return (struct box){.y = screen - screen / 3, .height = screen / 3};
}

int main(void)
{
    const int screens[] = {720, 1080, 1081};
    for (size_t i = 0; i < LENGTH(screens); i++) {
        struct box a = third_naive(screens[i]);
        struct box b = third(screens[i]);
        printf("%d: naive ends at %d, patch ends at %d\n",
               screens[i], a.y + a.height, b.y + b.height);
    }
    return 0;
}
```

```output
720: naive ends at 720, patch ends at 720
1080: naive ends at 1080, patch ends at 1080
1081: naive ends at 1080, patch ends at 1081
```

## idea
Integer division drops the remainder: 1081 / 3 is 360. The naive band starts at 720 and is 360 high. It ends at 1080, and the screen's last row stays bare: a 1 px gap. Starting at height minus the band's height ends the band at the screen's edge, always.

`(struct box){.y = screen - screen / 3, .height = screen / 3}` is a compound literal: a struct made in place, with designated initializers.

```term compound literal
a value of a struct or array type written in place, as (struct box){.y = 2}
```

A patch is a file that lists changes to other files, made by diff and read by git apply.

```term patch
a file listing changes to files: lines removed with -, lines added with +, between unchanged lines
```
```term hunk
one block of a diff or a patch: an @@ line with where it starts, then its lines
```

`@@ -2626,6 +2627,7 @@` says: in the old file, six lines from line 2626; in the new, seven from 2627. The unchanged lines around a change are its context. If dwl.c moves by a few lines, git apply finds the context nearby. If the context itself changed, it stops and applies nothing.

```term context lines
the unchanged lines a patch shows around a change, so the place can be found
```

## exercise
Warm-up: In ~/dojo/dwl, make the change. updatemons() runs whenever the screens change; sgeom is the box around all of them, so the band is sized there, not in setup(). nvim dwl.c. Below `static struct wlr_scene_rect *root_bg;`, add this line.

```text
static struct wlr_scene_rect *horizon;
```

In setup(), below the line that makes root_bg, add this one.

```text
	horizon = wlr_scene_rect_create(&scene->tree, 0, 0, horizoncolor);
```

In updatemons(), below `wlr_scene_rect_set_size(root_bg, sgeom.width, sgeom.height);`, add these two.

```text
	wlr_scene_node_set_position(&horizon->node, sgeom.x, sgeom.y + sgeom.height - sgeom.height / 3);
	wlr_scene_rect_set_size(horizon, sgeom.width, sgeom.height / 3);
```

dwl indents with tabs. In config.def.h, below rootcolor, add `static const float horizoncolor[] = COLOR(0xeb5324ff);`. Run dojo run make. Read the error, then add the same line to config.h. Build again, run dojo run sh nest.sh, and open shot.png in yazi.

Real: Keep the change as a file. Run dojo run sh -c 'git diff dwl.c config.def.h > horizon.patch'. Then put both files back as they came: dojo run git checkout dwl.c config.def.h. Apply your patch with dojo run git apply horizon.patch, as your desktop's setup applies src/dwl/dwl.patch. Build and run nest.sh. The check asks git whether the patch is in, then reads the pixels. It must print exactly:

```text
y=0 #181715
y=719 #eb5324
```

Stretch: Make the band a quarter of the screen: change both 3s in updatemons to 4. In nest.sh's loop, read rows 539 and 540 as well. Predict both colours, then run it. Then put the day's state back, so the check finds your patch. Run dojo run git checkout dwl.c config.def.h and dojo run git apply horizon.patch. Take rows 539 and 540 out of nest.sh, and run dojo run make.

```hint
The error is horizoncolor undeclared: config.h was copied from config.def.h on day 108, before the new line existed. Every new setting goes into both files.
```
```hint
git checkout FILE puts back the version of the last commit. After git apply, git diff dwl.c config.def.h shows the same five lines again. In the stretch, the band starts at 720 - 180 = 540: row 539 is #181715, row 540 #eb5324.
```

## check
```check
run: dojo run sh -c 'git apply --check -R horizon.patch && sh nest.sh'
in: dwl
expect: y=0 #181715
expect: y=719 #eb5324
```

## answer
From day 108's end, before the warm-up: the patch, applied to the clean files, and the one line config.h needs by hand.

```file horizon.patch
diff --git a/config.def.h b/config.def.h
index 13c5322..2c221e6 100644
--- a/config.def.h
+++ b/config.def.h
@@ -9,6 +9,7 @@ static const int bypass_surface_visibility = 0;  /* 1 means idle inhibitors will
 static const unsigned int borderpx         = 1;  /* border pixel of windows */
 static const unsigned int snap             = 32; /* snap pixel */
 static const float rootcolor[]             = COLOR(0x222222ff);
+static const float horizoncolor[]          = COLOR(0xeb5324ff);
 static const float bordercolor[]           = COLOR(0x444444ff);
 static const float focuscolor[]            = COLOR(0x005577ff);
 static const float urgentcolor[]           = COLOR(0xff0000ff);
diff --git a/dwl.c b/dwl.c
index 4cfd0fd..eda0803 100644
--- a/dwl.c
+++ b/dwl.c
@@ -415,6 +415,7 @@ static struct wlr_cursor *cursor;
 static struct wlr_xcursor_manager *cursor_mgr;
 
 static struct wlr_scene_rect *root_bg;
+static struct wlr_scene_rect *horizon;
 static struct wlr_session_lock_manager_v1 *session_lock_mgr;
 static struct wlr_scene_rect *locked_bg;
 static struct wlr_session_lock_v1 *cur_lock;
@@ -2626,6 +2627,7 @@ setup(void)
 	/* Initialize the scene graph used to lay out windows */
 	scene = wlr_scene_create();
 	root_bg = wlr_scene_rect_create(&scene->tree, 0, 0, rootcolor);
+	horizon = wlr_scene_rect_create(&scene->tree, 0, 0, horizoncolor);
 	for (i = 0; i < NUM_LAYERS; i++)
 		layers[i] = wlr_scene_tree_create(&scene->tree);
 	drag_icon = wlr_scene_tree_create(&scene->tree);
@@ -3065,6 +3067,8 @@ updatemons(struct wl_listener *listener, void *data)
 
 	wlr_scene_node_set_position(&root_bg->node, sgeom.x, sgeom.y);
 	wlr_scene_rect_set_size(root_bg, sgeom.width, sgeom.height);
+	wlr_scene_node_set_position(&horizon->node, sgeom.x, sgeom.y + sgeom.height - sgeom.height / 3);
+	wlr_scene_rect_set_size(horizon, sgeom.width, sgeom.height / 3);
 
 	/* Make sure the clients are hidden when dwl is locked */
 	wlr_scene_node_set_position(&locked_bg->node, sgeom.x, sgeom.y);
```
```do
dojo run git checkout dwl.c config.def.h
dojo run git apply horizon.patch
sed -i '/^static const float rootcolor/a static const float horizoncolor[]          = COLOR(0xeb5324ff);' config.h
dojo run make
```

## behind
wlroots keeps what dwl shows in a scene graph: a tree of nodes, drawn in order, later ones on top. root_bg is made first, so it lies at the bottom. horizon is made next, above it; the layer trees for windows, bars and the lock come after, above both. A window would still cover the band, and on your desktop the wallpaper, on the background layer, covers it too.

```term scene graph
the tree of everything on screen; wlroots draws it in order and redraws only what changed
```

When updatemons moves the band, wlroots marks the old and new rectangles as damaged and repaints only those pixels.

```term damage
the part of the screen that changed and must be drawn again
```

```picture
<svg viewBox="0 0 440 132" role="img" aria-label="The scene tree: root_bg at the bottom, horizon above it, then the layer trees for windows and bars; the screen shows ink above and the vermilion band below">
<g data-step="1"><text class="soft" x="4" y="16">scene</text><rect class="line" x="4" y="100" width="168" height="28" rx="2"/><text class="ink" x="88" y="119" text-anchor="middle">root_bg #181715</text></g>
<g data-step="2"><rect class="mark" x="4" y="64" width="168" height="28" rx="2"/><text class="mark" x="88" y="83" text-anchor="middle">horizon #eb5324</text></g>
<g data-step="3"><rect class="line" x="4" y="28" width="168" height="28" rx="2"/><text class="ink" x="88" y="47" text-anchor="middle">layers: windows, bars</text><path class="line" d="M184 114 H220 M184 78 H220 M212 72 L220 78 L212 84 M212 108 L220 114 L212 120"/><rect class="line" x="224" y="28" width="212" height="100" rx="2"/><rect class="mark" x="224" y="95" width="212" height="33" rx="2"/><text class="soft" x="330" y="64" text-anchor="middle">1280x720</text><text class="mark" x="330" y="116" text-anchor="middle">y 480 to 719</text></g>
</svg>
```

Your desktop's dwl is this, at scale: ~/repos/fedokawaii/src/dwl/dwl.patch holds over a hundred hunks, applied over dwl 0.9 when the desktop is themed. Before applying, theme.sh asks git apply --reverse --check, as today's check does, to see whether it is in already.

The peek asks git to sum up your patch without applying it.

```peek
dojo run git apply --stat horizon.patch
```

## mistakes
- A new setting in config.def.h only: config.h, copied earlier, lacks it; horizoncolor undeclared.
- Spaces where dwl uses tabs: the patch still applies, but its lines no longer match dwl's style.
- `git diff > horizon.patch` without file names: config.mk's flags land in the patch too.
- Applying the patch twice: git apply stops, as the lines are already there.

## quiz
```quiz
q: What is one @@ block of a patch called?
a: hunk
q: Which short git apply option undoes a patch, or with --check tests that it is in?
a: -R
q: 1081 / 3 in C's integer division is what?
a: 360
```

## next
Next: Rust. A second language that compiles to machine code, whose compiler checks the memory rules C leaves to you.

## checked
- git apply, --check, --reverse, --stat, 2.56: https://git-scm.com/docs/git-apply
- git diff, the unified diff format, 2.56: https://git-scm.com/docs/git-diff
- GNU diffutils manual, unified format and hunks, 3.12: https://www.gnu.org/software/diffutils/manual/html_node/Detailed-Unified.html
- wlroots wlr_scene.h (scene graph, rects, damage), 0.20.0: https://gitlab.freedesktop.org/wlroots/wlroots/-/blob/0.20.0/include/wlr/types/wlr_scene.h
- dwl 0.9 (98bea2c), dwl.c setup() and updatemons(), v0.9: https://codeberg.org/dwl/dwl/src/tag/v0.9/dwl.c
- cppreference, compound literals, arithmetic operators (integer division), 2026-11: https://en.cppreference.com/w/c/language/compound_literal
- GCC manual, C dialect options (-std=c23), 16.2: https://gcc.gnu.org/onlinedocs/gcc/C-Dialect-Options.html
- Jens Gustedt, Modern C, C23 edition, 2025: https://gustedt.gitlabpages.inria.fr/modern-c/
- Beej's Guide to C Programming, 2025: https://beej.us/guide/bgc/
