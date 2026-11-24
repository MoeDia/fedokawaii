---
id: web-speed-a11y
title: Light and open to all, measured
part: 2
minutes: 25
needs: [htmx-fastapi]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which function turns < into text before it goes into HTML?
a: escape
```

## example
How far apart are two colours for the eye? WCAG gives a formula: each colour's light, then their ratio.

```python
def luminance(hex_colour):
    rgb = [int(hex_colour[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    r, g, b = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a, b):
    light, dark = sorted([luminance(a), luminance(b)], reverse=True)
    return (light + 0.05) / (dark + 0.05)


print(f"{contrast('000000', 'ffffff'):.2f}:1")
print(f"{contrast('777777', 'ffffff'):.2f}:1")
```
```output
21.00:1
4.48:1
```

## idea
A page is good when it comes fast and everyone can read and use it. Both can be measured, so measure them; never guess.

Speed is bytes and requests. Every file the page names is one more request, and every byte has to travel. A web font is both: one more file to fetch, and text may wait for it. Your site has none: it uses the font the reader already has. One font at most, if ever.

```term request
the browser asking the server for one file; a page plus each file it names
```

Contrast is how far text stands from its background, from 1:1, the same colour, to 21:1, black on white.

```term AA
WCAG's middle level of three; for text it asks a contrast of 4.5:1
```
```term AAA
WCAG's highest level; for text it asks a contrast of 7:1
```
 WCAG asks 4.5:1 for text (AA), 7:1 for the best (AAA), and 3:1 for large text and for the lines of a control. The ratio is never rounded: 4.48 fails 4.5.

```term WCAG
the Web Content Accessibility Guidelines, W3C's rules for pages everyone can use; 2.2 is current
```

```term contrast ratio
(L1 + 0.05) / (L2 + 0.05), the lighter colour's light over the darker's; 1:1 to 21:1
```

`luminance` reads a colour as three numbers from 0 to 1 and turns each into light. Then it weighs them: green counts most, blue least.

```term luminance
how much light a colour gives, from 0, black, to 1, white
```

Keys: some readers never touch a mouse. [[Tab]] moves to the next link or button, [[Shift+Tab]] back, [[Enter]] follows a link. Whatever has the keys must show it. `:focus-visible` styles exactly that.

```css
:focus-visible {
  outline: 3px solid var(--seal);
  outline-offset: 2px;
}
```

```term outline
a line drawn around an element, outside its box; it takes no room, so nothing moves
```

## exercise
Warm-up: Press [[Super+Return]] twice. In one terminal: dojo db, cd ~/dojo/sql, then dojo run -t 0 uvicorn app:app --host 0.0.0.0 --port 8000. In the other: cd ~/dojo/site, then wc -c *.html *.css *.js *.svg: the bytes of each file. Which one is most of the total? Then gzip -c htmx.min.js | wc -c: what a server that compresses sends. Yours does not. Type dojo open and press [[Ctrl+Shift+E]]. Tick Disable Cache. Predict first: how many requests? Then reload.

Real: Type cd ~/dojo/py, then nvim contrast.py. Write the example's two functions. Below them, read two colours from sys.argv and print the ratio with two decimals, then AAA, AA, AA large or fails: test from the highest. Save and quit with :wq. Your colours are at the top of ../site/style.css; type them without the #, as # starts a comment in bash. Ink on paper: python3 contrast.py 3b3228 f2e8d5. Seal on paper: python3 contrast.py a8322d f2e8d5. Then open ../site/style.css and add the idea's :focus-visible rule at the end. Save, reload the page, click the page beside the text and press [[Tab]] until the red ring shows on Home.

Stretch: The seal turns when a nav link is under the pointer. To some readers, motion makes them ill. At the end of ../site/style.css, add `@media (prefers-reduced-motion: reduce) { header img { transition: none; } }`. Save, reload and press [[Ctrl+Shift+C]]. Press the @ button above the rules: under prefers-reduced-motion choose Reduce. Is the turn gone, or does it only stop moving?

```term :.2f
f"{ratio:.2f}" writes ratio with two decimals: 4.4789 as 4.48
```

```term prefers-reduced-motion
a media feature: reduce when the reader asked the system for less motion
```

```hint
Seven: the page, style.css, htmx.min.js, main.js, seal.svg, /books and favicon.ico, the tab's icon: a 404, you have none. htmx.min.js is 52 182 of about 55 500 bytes; gzip makes it 16 861. Network shows all 52 kB.
```
```hint
In contrast.py: import sys at the top, ratio = contrast(sys.argv[1], sys.argv[2]), then if ratio >= 7, elif >= 4.5, elif >= 3, else. Seal on paper is 5.47:1, AA for text, and more than 3:1 for the ring. With reduced motion the seal still tilts, at once: the sign stays, the motion goes.
```

## check
```check
run: python3 contrast.py 3b3228 f2e8d5; python3 contrast.py a8322d f2e8d5; python3 contrast.py 777777 ffffff; grep -c 'outline: 3px solid var(--seal)' ../site/style.css
in: py
expect: 10.33:1 AAA
expect: 5.47:1 AA
expect: 4.48:1 AA large
expect: 1
```

## answer
contrast.py grades any two colours; the keys show where they are.

```file contrast.py
import sys


def luminance(hex_colour):
    rgb = [int(hex_colour[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    r, g, b = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a, b):
    light, dark = sorted([luminance(a), luminance(b)], reverse=True)
    return (light + 0.05) / (dark + 0.05)


ratio = contrast(sys.argv[1], sys.argv[2])
if ratio >= 7:
    grade = "AAA"
elif ratio >= 4.5:
    grade = "AA"
elif ratio >= 3:
    grade = "AA large"
else:
    grade = "fails"
print(f"{ratio:.2f}:1 {grade}")
```
```do
printf '\n:focus-visible {\n  outline: 3px solid var(--seal);\n  outline-offset: 2px;\n}\n' >> ../site/style.css
```

## behind
Why the odd steps in luminance? Screens store colour bent, more numbers for the dark tones the eye tells apart best. The `** 2.4` bends it back to real light, and 0.04045 is where the curve starts. The weights 0.2126, 0.7152 and 0.0722 are how bright the eye finds red, green and blue.

Why `:focus-visible`, not `:focus`? A click focuses a button too, and a ring after every click looks like a fault. The browser shows :focus-visible when the keys moved there, so a click on a link or button never shows it.

Never `outline: none` with no ring in its place: a keyboard reader is then lost on the page.

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="Tab moves from Home to Log to the Stamp button; the one with the keys has a ring">
<g data-step="1"><path class="line" d="M20 36H110V68H20Z"/><text class="ink" x="40" y="57">Home</text></g>
<g data-step="2"><path class="line" d="M170 36H260V68H170Z"/><text class="ink" x="198" y="57">Log</text><path class="mark" d="M110 52H170"/></g>
<g data-step="3"><path class="mark" d="M312 28H428V76H312Z"/><path class="line" d="M318 34H422V70H318Z"/><text class="ink" x="336" y="57">Stamp</text><path class="mark" d="M260 52H312"/><text class="ink" x="194" y="96">Tab, Tab, Tab</text></g>
</svg>
```

Your colours:

```peek
grep -o -e '--[a-z]*: #[0-9a-f]*' ../site/style.css
```

## mistakes
- Rounding before you compare: 4.48 shown as 4.5 still fails AA.
- `outline: none` on links to look clean: the keys lose their place.
- A web font for the title alone: one more request, and the title may wait for it.

## quiz
```quiz
q: Fill the gap: WCAG asks ___:1 for normal text at AA.
a: 4.5
q: Which pseudo-class styles what has the keys, but not what was clicked?
a: :focus-visible
q: Which key moves to the next link or button?
a: Tab
```

## next
Next: your site as a folder of plain files, checked, ready to go online.

## checked
- WCAG 2.2, relative luminance and contrast ratio, 2026-11: https://www.w3.org/TR/WCAG22/
- Understanding SC 1.4.3 Contrast (Minimum), not rounded, 2026-11: https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html
- Understanding SC 1.4.6 Contrast (Enhanced), 2026-11: https://www.w3.org/WAI/WCAG22/Understanding/contrast-enhanced.html
- Understanding SC 1.4.11 Non-text Contrast, 2026-11: https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html
- Understanding SC 2.1.1 Keyboard, 2026-11: https://www.w3.org/WAI/WCAG22/Understanding/keyboard.html
- Understanding SC 2.4.7 Focus Visible, 2026-11: https://www.w3.org/WAI/WCAG22/Understanding/focus-visible.html
- MDN, :focus-visible, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Selectors/:focus-visible
- MDN, outline, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/outline
- MDN, prefers-reduced-motion, 2026-11: https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/At-rules/@media/prefers-reduced-motion
- MDN, Compression in HTTP, 2026-11: https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Compression
- Firefox DevTools, Network Monitor, 2026-11: https://firefox-source-docs.mozilla.org/devtools-user/network_monitor/index.html
- Firefox DevTools, the Inspector's CSS emulation (inspector-emulation-panel), 160.0: https://searchfox.org/firefox-release/source/devtools/client/locales/en-US/inspector.ftl
