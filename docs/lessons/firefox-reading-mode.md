---
id: firefox-reading-mode
title: Long reading, calm
part: 1
minutes: 11
needs: [firefox-extensions-privacy]
standard: 2
software: firefox 160.0
---
## remember
```quiz
q: What does uBlock Origin check each address against?
a: filter lists
```

## example
A long article, made calm in three steps: its text alone, the browser out of the way, the letters larger. The output is the article's title, at the top of Reader View.

```keys
Super+B, Ctrl+L                  Firefox, the address selected
en.wikipedia.org/wiki/Hokusai    the article on the old master
Ctrl+Alt+R                       Reader View: the text alone
F11                              no tabs, no toolbar
Text and layout, Text size +     its letters one step larger
```
```output
Hokusai
```

## idea
A long page is mostly not text: menus, pictures, boxes at the side. Firefox can take that away in two ways, and they go together.

```term Reader View
the page's article alone, in the font, size and colours you choose, in place of the page
```

[[Ctrl+Alt+R]] turns Reader View on: the article's text takes the page's place, with its headings, paragraphs and links, nothing else. The address bar shows a Reader View button while a page has an article to offer. A column of buttons at the left sets the rest. Text and layout holds the font, the text size and the spacing. Theme holds the colours; Auto follows the desktop's dark or light. That text size is one setting, for every article. [[Ctrl+Alt+R]] again, or the ✕ at the column's top, brings the page back.

[[F11]] makes Firefox fullscreen: no tabs, no address bar, only the page. [[Super+F]] does the same from the desktop's side. Press either again to leave.

[[Ctrl+Plus]] (Ctrl and the = key) makes the page itself larger, one step a press; [[Ctrl+Minus]] smaller; [[Ctrl+0]] back to its own size.

[[Ctrl+F]] finds your place again if you lose it, in Reader View too.

## exercise
Warm-up: Predict first. In Reader View you make the text two steps larger on one article, then open Reader View on a second article. Is the second one larger too?

Real: Press [[Super+B]]: a Firefox window opens. Press [[Ctrl+L]], type en.wikipedia.org/wiki/Hokusai and press [[Enter]]. Press [[Ctrl+Alt+R]]: the article's text, alone. In the column at the left, open Text and layout and make the text size two steps larger: the letters grow. Open Theme and pick Sepia, then Auto again. Press [[F11]]: the tabs and the toolbar are gone. Press [[Ctrl+F]], type Great Wave: the page jumps to it as you type. Press [[Esc]], then [[F11]] to leave fullscreen. Press [[Ctrl+Alt+R]]: the page as it was. Press [[Ctrl+Plus]] twice: the page grows. Press [[Ctrl+0]]: its own size again.

Stretch: Choose and say why. An article of two thousand words, at night, with a sidebar of adverts. Reader View, fullscreen, or both? Then fill in the keys: you made a page much too large. Which one chord puts it back at once?

```hint
In the warm-up, ask where Firefox keeps Reader View's text size: with the article, or once for all? In the stretch, ask what each one takes away.
```
```hint
The warm-up: yes, Reader View's text size is one setting for every article. The stretch: both; Reader View takes away the adverts, fullscreen the browser. [[Ctrl+0]].
```

## check
```check
ask: Which key makes Firefox fullscreen, and leaves it again?
answer: F11
proof: grep -q 'F11 or Super+F' docs/fedokawaii-guide.md
```

## behind
Reader View does not ask the site for a plain version. Firefox reads the page it already has, guesses which part is the article by its shape, and lays that out again. On pages that are not articles, a shop or a search, it finds none, and the Reader View button does not show.

The part that guesses is Readability, Mozilla's own open code, which reads each page as it loads.

```picture
<svg viewBox="0 0 400 112" role="img" aria-label="a busy page with menus and a sidebar; Reader View keeps only the article's text, in its place">
<g data-step="1"><rect class="line" x="8" y="16" width="208" height="80" rx="2"/><rect class="line" x="16" y="24" width="192" height="12" rx="1"/><rect class="line" x="160" y="44" width="48" height="44" rx="1"/><text class="soft" x="16" y="108">menus, sidebar, text</text></g>
<g data-step="2"><path class="line" d="M24 52 H148 M24 64 H148 M24 76 H120"/></g>
<g data-step="3"><path class="mark" d="M216 56 H248"/><rect class="mark" x="248" y="16" width="144" height="80" rx="2"/><path class="mark" d="M260 36 H380 M260 52 H380 M260 68 H344"/><text class="soft" x="248" y="108">the text alone</text></g>
</svg>
```


Peek: Firefox's version, as installed.

```peek
firefox --version
```

## mistakes
- Zooming every article by hand at night: Reader View's text size is one setting for all.
- Looking for the ✕ of fullscreen: there is none; [[F11]] leaves it.
- Pressing [[Ctrl+Alt+R]] on a shop page: there is no article to find, so nothing happens.

## quiz
```quiz
q: Which chord turns Reader View on and off?
a: Ctrl+Alt+R
q: Which chord puts a page back at its own size?
a: Ctrl+0
q: Which chord finds a word in the page?
a: Ctrl+F
```

## next
Next: the play world a month on: its disk, its snapshots, its walls.

## checked
- Firefox's own key table, as installed (Ctrl+Alt+R: reader-mode-toggle-shortcut-other, Linux; F11; Ctrl+Plus, Ctrl+Minus, Ctrl+0; read 23 Nov 2026), 160.0: https://searchfox.org/firefox-release/source/browser/locales/en-US/browser/browserSets.ftl
- Firefox's Reader View toolbar (Text and layout, Theme, Close Reader View; reader.font_size one preference), 160.0: https://searchfox.org/firefox-release/source/toolkit/locales/en-US/toolkit/about/aboutReader.ftl
- Readability, Mozilla's article finder used by Reader View, 160.0: https://github.com/mozilla/readability
- The fedokawaii Guide §14.2, r29: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
