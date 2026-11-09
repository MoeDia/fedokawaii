---
id: helium-search-tabs
title: Finding things fast
part: 1
minutes: 12
needs: [helium-keys]
standard: 2
software: helium 0.20
---
## remember
```quiz
q: Which chord jumps to the address bar and selects the whole address?
a: Ctrl+L
```

## example
A word sent straight to Wikipedia, then found inside the page, all from the keyboard. The output is the page's title.

```keys
Super+B             Helium opens a window
Ctrl+L              the address is selected
!w Kokoro, Enter    Wikipedia's page on Soseki's novel
Ctrl+F              a find bar, top right
Sensei, Enter       the next place Sensei is found, in orange
Esc                 the find bar closes
```
```output
Kokoro - Wikipedia
```

## idea
The address bar takes two kinds of text. An address, such as kernel.org, opens that page. Anything else is a search.

```term search engine
the site that answers what you type in the address bar; set in Settings, Search engine
```

```term bang
a word with ! in front, such as !w, that sends a search straight to one site
```

!w goes to Wikipedia, !gh to GitHub, !yt to YouTube. A bang works from the address bar like any search.

Inside a page, [[Ctrl+F]] opens the find bar. It counts as you type: 3/14 means the third place of fourteen. [[Enter]] goes to the next, [[Shift+Enter]] back one. [[Esc]] closes it. Case does not count, and parts of words are found too.

Two more pages are one chord away. [[Ctrl+H]] opens your history in a new tab: every page you saw, newest first. [[Ctrl+J]] opens your downloads the same way. [[Ctrl+W]] closes either when you are done.

## exercise
Warm-up: Predict first. You type each of these into the address bar and press [[Enter]]. Which opens a page, and which searches: kernel.org, kernel org, !w kernel?

Real: Press [[Super+B]]: a Helium window opens. Press [[Ctrl+L]]: the address is selected. Type !w Kokoro and press [[Enter]]: Wikipedia's page on the novel. Press [[Ctrl+F]]: the find bar opens, top right. Type Sensei. The count shows at the bar's right: the place you are on, then how many. Press [[Enter]] twice: the count says 3. Press [[Shift+Enter]]: back to 2. Press [[Esc]]: the bar closes. Press [[Ctrl+H]]: your history, Kokoro at the top. Press [[Ctrl+W]]. Press [[Ctrl+J]]: your downloads. Press [[Ctrl+W]] again: Kokoro's page is in front.

Stretch: Find the bug. On a long page you find tab, and the count says 1/9. Yet the page never says tab on its own. Where are the nine? Then choose and say why: you want a recipe you read last week. [[Ctrl+H]] or a new search?

```hint
In the warm-up, look for a dot and for a space. In the stretch, remember what the find bar ignores, and what it finds inside.
```
```hint
The warm-up: kernel.org opens a page; kernel org searches your engine; !w kernel searches Wikipedia. The stretch: words like table or stable, and Tab: case does not count. [[Ctrl+H]]: you saw the page, so it is in your history.
```

## check
```check
ask: Which key chord finds a word inside the page?
answer: Ctrl+F
proof: grep -q 'Ctrl+J · Ctrl+H · Ctrl+F' docs/fedokawaii-guide.md
```

## behind
The engine is stored as an address with a hole in it. Helium puts your words in the hole, a + for each space, and opens the result. A bang picks another address first.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the words fill the hole in the search engine's address, a plus for each space, and that address opens">
<g data-step="1"><rect class="line" x="8" y="12" width="168" height="28" rx="2"/><text class="ink" x="20" y="31">fedora schedule</text><text class="soft" x="8" y="56">what you typed</text></g>
<g data-step="2"><path class="mark" d="M176 26 H208"/><rect class="line" x="208" y="12" width="184" height="28" rx="2"/><text class="ink" x="216" y="31">?q={searchTerms}</text><text class="soft" x="208" y="56">the engine's address</text></g>
<g data-step="3"><rect class="mark" x="8" y="76" width="384" height="28" rx="2"/><text class="mark" x="20" y="95">?q=fedora+schedule</text><text class="soft" x="300" y="95">opens</text></g>
</svg>
```

Peek: the address with the hole, from your profile.

```peek
python3 -c 'import json, pathlib; p = pathlib.Path.home() / ".config/net.imput.helium/Default/Preferences"; print(json.loads(p.read_text())["default_search_provider_data"]["mirrored_template_url_data"]["url"])'
```

## mistakes
- Typing an address with a space in it: it becomes a search.
- Scrolling a long page for a word: [[Ctrl+F]] finds it at once.
- Searching again for a page you saw: [[Ctrl+H]] has it.

## quiz
```quiz
q: Which chord goes to the place before in the find bar?
a: Shift+Enter
q: What do you type before words to search Wikipedia straight away?
a: !w
q: Which chord opens your downloads?
a: Ctrl+J
```

## next
Next: extensions, what each one may see, and the settings that keep your browsing yours.

## checked
- Chrome keyboard shortcuts (Helium 0.20.3.1 is Chromium 156), 156: https://support.google.com/chrome/answer/157179
- Helium (bangs are a Helium service), 0.20.3.1: https://github.com/imputnet/helium
- DuckDuckGo bangs, 2026-11: https://duckduckgo.com/bangs
- The fedokawaii Guide §14.2, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
