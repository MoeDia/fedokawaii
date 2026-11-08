---
id: helium-reading-mode
title: Long reading, calm
part: 1
minutes: 11
needs: [helium-extensions-privacy]
standard: 2
software: helium 0.20
---
## remember
```quiz
q: What does uBlock Origin check each address against?
a: filter lists
```

## example
A long article, made calm in three steps: its text alone, the browser out of the way, the letters larger. The output is the first line of the reading panel.

```keys
Super+B, Ctrl+L                  Helium, the address selected
en.wikipedia.org/wiki/Hokusai    the article on the old master
Shift+F10                        the page's menu, without the mouse
Open in reading mode, Enter      the text alone, in a panel on the right
F11                              no tabs, no toolbar
the panel's font size, larger    its letters one step larger
```
```output
Hokusai
```

## idea
A long page is mostly not text: menus, pictures, boxes at the side. Helium can take that away in two ways, and they go together.

```term reading mode
a panel beside the page that shows only its text, in the font, size and colours you choose
```

[[Shift+F10]] opens the page's menu, the same one a right click opens. Its row Open in reading mode puts the article's text in a panel on the right: headings, paragraphs and links, nothing else. The panel's own row of buttons at its top sets the font, the size of its letters, the space between lines and the colours. That size is one setting, for every page. The ✕ beside them closes it.

[[F11]] makes Helium fullscreen: no tabs, no address bar, only the page. [[Super+F]] does the same from the desktop's side. Press either again to leave.

[[Ctrl+Plus]] (Ctrl and the = key) makes the page itself larger, one step a press; [[Ctrl+Minus]] smaller; [[Ctrl+0]] back to its own size. Helium remembers the size for each site.

Many sites follow the desktop's dark or light mood, and Helium's own colours change with it, so reading at night is already gentle. [[Ctrl+F]] finds your place again if you lose it.

## exercise
Warm-up: Predict first. You press [[Ctrl+Plus]] three times on one site, then open a second site. Is the second one larger too? And when you come back to the first?

Real: Press [[Super+B]]: a Helium window opens. Press [[Ctrl+L]], type en.wikipedia.org/wiki/Hokusai and press [[Enter]]. Press [[Shift+F10]]: the page's menu opens. Press [[Down]] until Open in reading mode is lit, then [[Enter]]: the article's text, alone, in a panel on the right. In the panel's top row, make the font size two steps larger: its letters grow, and stay so for every page. Press [[F11]]: the tabs and the toolbar are gone. Press [[Ctrl+Plus]] twice: the page grows. Press [[Ctrl+0]]: its own size again. Press [[Ctrl+F]], type Great Wave: the page jumps to it as you type. Press [[Esc]], then [[F11]] to leave fullscreen.

Stretch: Choose and say why. An article of two thousand words, at night, with a sidebar of adverts. Reading mode, fullscreen, or both? Then fill in the keys: you made a page much too large. Which one chord puts it back at once?

```hint
In the warm-up, read where Helium keeps the size: for the page, or for the site? In the stretch, ask what each one takes away.
```
```hint
The warm-up: no, the second site stays at its size; the first keeps its larger size when you come back. The stretch: both; reading mode takes away the adverts, fullscreen the browser. [[Ctrl+0]].
```

## check
```check
ask: Which key makes Helium fullscreen, and leaves it again?
answer: F11
proof: grep -q 'F11 or Super+F' docs/fedokawaii-guide.md
```

## behind
Reading mode does not ask the site for a plain version. Helium reads the page it already has, guesses which part is the article by its shape, and lays that out again in the panel. On pages that are not articles, a shop or a search, it may find little to show.

The reading panel is not Helium's own: it comes from Chromium, the open browser Helium is built on, as do the keys in this lesson.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="a busy page with menus and a sidebar; reading mode keeps only the article's text in a panel beside it">
<g data-step="1"><rect class="line" x="8" y="16" width="208" height="80" rx="2"/><rect class="line" x="16" y="24" width="192" height="12" rx="1"/><rect class="line" x="160" y="44" width="48" height="44" rx="1"/><text class="soft" x="16" y="108">menus, sidebar, text</text></g>
<g data-step="2"><path class="line" d="M24 52 H148 M24 64 H148 M24 76 H120"/></g>
<g data-step="3"><path class="mark" d="M216 56 H248"/><rect class="mark" x="248" y="16" width="144" height="80" rx="2"/><path class="mark" d="M260 36 H380 M260 52 H380 M260 68 H344"/><text class="soft" x="248" y="108">the text alone</text></g>
</svg>
```

Peek: Helium's version, and the Chromium under it.

```peek
helium --version
```

## mistakes
- Zooming every site by hand at night: reading mode's own size is one setting for all.
- Looking for the ✕ of fullscreen: there is none; [[F11]] leaves it.
- Opening reading mode on a shop page: there is no article to find.

## quiz
```quiz
q: Which chord opens the page's menu without the mouse?
a: Shift+F10
q: Which chord puts a page back at its own size?
a: Ctrl+0
q: Which chord finds a word in the page?
a: Ctrl+F
```

## next
Next: the play world a month on: its disk, its snapshots, its walls.

## checked
- Chrome Help (reading mode in the side panel; Helium 0.20.3.1 holds Open in reading mode), 156: https://support.google.com/chrome/answer/14218344
- Chrome keyboard shortcuts (Shift+F10, F11, Ctrl+Plus, Ctrl+0), 156: https://support.google.com/chrome/answer/157179
- Chrome Help (change text, image and video sizes; zoom kept per site), 156: https://support.google.com/chrome/answer/96810
- The fedokawaii Guide §14.2, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
