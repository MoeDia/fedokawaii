---
id: firefox-search-tabs
title: Finding things fast
part: 1
minutes: 12
needs: [firefox-keys]
standard: 2
software: firefox 160.0
---
## remember
```quiz
q: Which chord jumps to the address bar and selects the whole address?
a: Ctrl+L
```

## example
A word sent straight to Wikipedia, then found inside the page, all from the keyboard. The output is the page's title.

```keys
Super+B                     Firefox opens a window
Ctrl+L                      the address is selected
@wikipedia Kokoro, Enter    Wikipedia's page on Soseki's novel
Ctrl+F                      a find bar, along the bottom
Sensei, Enter               the next place Sensei is found, selected
Esc                         the find bar closes
```
```output
Kokoro - Wikipedia
```

## idea
The address bar takes two kinds of text. An address, such as kernel.org, opens that page. Anything else is a search.

```term search engine
the site that answers what you type in the address bar; set in Settings, Search
```

```term search shortcut
a word with @ in front, such as @wikipedia, that sends a search straight to one site
```

```term MDN
Mozilla's free web docs site, the reference web developers read
```

Type @ alone in the address bar: Firefox lists its search shortcuts. @wikipedia goes to Wikipedia, @mdn to MDN's web docs, @ddg to DuckDuckGo. Type the shortcut, a space, then your words.

Inside a page, [[Ctrl+F]] opens the find bar along the bottom of the window. It counts as you type: 3 of 14 matches means the third place of fourteen. [[Enter]] goes to the next, [[Shift+Enter]] back one. [[Esc]] closes it. Case does not count, and parts of words are found too, unless you tick Match Case or Whole Words in the bar.

Two more lists are one chord away. [[Ctrl+H]] opens your history at the side of the window: every page you saw, newest first; [[Ctrl+H]] again closes it. [[Ctrl+Shift+Y]] opens your downloads in a window of their own.

## exercise
Warm-up: Predict first. You type each of these into the address bar and press [[Enter]]. Which opens a page, and which searches: kernel.org, kernel org, @wikipedia kernel?

Real: Press [[Super+B]]: a Firefox window opens. Press [[Ctrl+L]]: the address is selected. Type @wikipedia Kokoro and press [[Enter]]: Wikipedia's page on the novel. Press [[Ctrl+F]]: the find bar opens along the bottom. Type Sensei. The count shows in the bar: the place you are on, then how many. Press [[Enter]] twice: the count says 3. Press [[Shift+Enter]]: back to 2. Press [[Esc]]: the bar closes. Press [[Ctrl+H]]: your history at the side, Kokoro at the top. Press [[Ctrl+H]] again: it closes. Press [[Ctrl+Shift+Y]]: your downloads, in a window of their own. Press [[Super+Q]] there: that window closes, and Kokoro's page is in front.

Stretch: Find the bug. On a long page you find tab, and the count says 1 of 9 matches. Yet the page never says tab on its own. Where are the nine? Then choose and say why: you want a recipe you read last week. [[Ctrl+H]] or a new search?

```hint
In the warm-up, look for a dot, for a space and for the @. In the stretch, remember what the find bar ignores, and what it finds inside.
```
```hint
The warm-up: kernel.org opens a page; kernel org searches your engine; @wikipedia kernel searches Wikipedia. The stretch: words like table or stable, and Tab: case does not count. [[Ctrl+H]]: you saw the page, so it is in your history.
```

## check
```check
ask: Which key chord finds a word inside the page?
answer: Ctrl+F
proof: grep -q 'Ctrl+Shift+Y · Ctrl+H · Ctrl+F' docs/fedokawaii-guide.md
```

## behind
The engine is stored as an address with a hole in it. Firefox puts your words in the hole, a + for each space, and opens the result. A search shortcut picks another address first.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="the words fill the hole in the search engine's address, a plus for each space, and that address opens">
<g data-step="1"><rect class="line" x="8" y="12" width="168" height="28" rx="2"/><text class="ink" x="20" y="31">fedora schedule</text><text class="soft" x="8" y="56">what you typed</text></g>
<g data-step="2"><path class="mark" d="M176 26 H208"/><rect class="line" x="208" y="12" width="184" height="28" rx="2"/><text class="ink" x="216" y="31">?search={searchTerms}</text><text class="soft" x="208" y="56">the engine's address</text></g>
<g data-step="3"><rect class="mark" x="8" y="76" width="384" height="28" rx="2"/><text class="mark" x="20" y="95">?search=fedora+schedule</text><text class="soft" x="300" y="95">opens</text></g>
</svg>
```

Peek: Wikipedia's address with the hole, from the list of engines Firefox ships with.

```peek
7z x -so /usr/lib64/firefox/browser/omni.ja defaults/settings/main/search-config-v2.json 2>/dev/null | python3 -c 'import json, sys; u = [r for r in json.load(sys.stdin)["data"] if r.get("identifier") == "wikipedia"][0]["base"]["urls"]["search"]; print(u["base"] + "?" + u["searchTermParamName"] + "={searchTerms}")'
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
a: @wikipedia
q: Which chord opens your downloads?
a: Ctrl+Shift+Y
```

## next
Next: extensions, what each one may see, and the settings that keep your browsing yours.

## checked
- Firefox's own key table, as installed (browser/omni.ja; Ctrl+H the history sidebar, Ctrl+Shift+Y downloads on Linux; read 23 Nov 2026), 160.0: https://searchfox.org/firefox-release/source/browser/locales/en-US/browser/browserSets.ftl
- Firefox's find bar (its labels and the match count), 160.0: https://searchfox.org/firefox-release/source/toolkit/locales/en-US/toolkit/main-window/findbar.ftl
- Firefox's search shortcuts (each engine's alias gets an @: ConfigSearchEngine; the engines and their addresses: search-config-v2.json in omni.ja), 160.0: https://searchfox.org/firefox-release/source/toolkit/components/search/ConfigSearchEngine.sys.mjs
- The fedokawaii Guide §14.2, r29: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
