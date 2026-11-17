# The default wallpapers and the theme switch (S173, Tue 17 Nov 2026)

Owner, 17 Nov 2026 13:27: "create 2 custom wallpapers those will be the new default wallpapers i like pixel art and minimalism and contrasty colors that fit fedokawaii do 1 light and 1 dark that compliment each other and fit and transition each other nicely. and upgrade the dark to light and vice versa animation if u think u can do something better."

## The pair: one view, by day and by night

- `lantern-lake-day.png` is the default for the light theme and `lantern-lake-night.png` for the dark. They are the same picture pixel for pixel in its shapes: a lake, a snow-capped mountain, a far range, a mound on the left with two pines and the system's stone lantern. Only the colours and three details change: the sun becomes the moon in the same place and size, the birds become stars, and the lantern is lit at night.
- They are original pixel art for this project, drawn by `lantern-lake.py` (Pillow only; `python3 lantern-lake.py OUTDIR`). No outside source, nothing to credit.
- The art is 320 x 180 and is shown 6x on a 1920 x 1080 screen, the same pixel size as the lock's lantern and sun. The masters are `lantern-lake-day-320x180.png` and `lantern-lake-night-320x180.png`.
- **Never smoothed.** On another screen size use the smallest whole multiple that covers the screen, scaled by nearest neighbour, and crop it centred. No fractional scaling.
- Their colours are the system's: the day sky is the light lock's ground, the sun is the lock's sun (206, 72, 30), the moon is the dark theme's ink (231, 207, 161), the lantern's flame is the accent, the silhouettes are the light theme's ink.
- The two earlier defaults (`road-dusk-pines`, `sketch-street`) stay in the pack like every other wallpaper; they are only no longer the defaults.

## The theme switch: day spreads from the sun, night from the moon

Shown in `theme-switch-iris.mp4` (60 frames a second): first on an empty desktop, then with windows.

- The sun and the moon sit at the same spot: art pixel (226, 62), which is (1359, 375) on a 1920 x 1080 screen.
- On a switch, the new theme (wallpaper, bar, windows, everything, already drawn in its new colours) appears inside a circle that starts at that spot with radius 0 and grows until it covers the farthest corner. So the sun rises inside the moon and day spreads out from it, and the other way round.
- **Time:** 700 ms, one move, smootherstep. **Edge:** hard and stepped on the wallpaper's 6 px grid, like the art. Nothing fades.
- While another wallpaper is set, the circle starts from the middle of the screen.
- It replaces the theme switch's present dissolve. One way to build it in the compositor: keep the last frame of the old theme as a picture on top, switch the theme underneath, then cut the growing circle out of the old picture row by row (a list of spans per 6 px row is enough; no shader is needed).
- **If it cannot run without a dropped frame** at the display's refresh rate (`tools/framestat.py` on a recording), use the system's one motion instead: the old theme rolls up like the lock's scroll, on its rod, in 700 ms. Say which one was built.
