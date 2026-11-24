---
id: firefox-keys
title: Firefox without the mouse
part: 1
minutes: 12
needs: [when-a-notice-asks]
standard: 2
software: firefox 160.0
---
## remember
```quiz
q: Which chord closes every notice on screen at once?
a: Super+Shift+N
```

## example
One browser tab opened, closed by mistake, and brought back, all from the keyboard. The output is the tab's title.

```keys
Super+B                    Firefox opens a window
Ctrl+T                     a new tab, the cursor in its address bar
fedoraproject.org, Enter   Fedora's page in that tab
Ctrl+W                     the tab is gone
Ctrl+Shift+T               the tab is back, on the same page
```
```output
Fedora Linux | The Fedora Project
```

## idea
[[Super+B]] opens Firefox, the only browser here. Each page sits in a browser tab of its own.

```term browser tab
one page in a browser window, shown in the strip at the top; no relation to the Tab key
```

```term address bar
the box at the top of a browser: the page's address, and where you type another, or words to search
```

Five keys do most of the work. [[Ctrl+T]] opens a new tab, the cursor already in its address bar. [[Ctrl+W]] closes the browser tab in front. [[Ctrl+Shift+T]] brings back the last one closed; pressed again, the one before. [[Ctrl+L]] jumps to the address bar and selects the whole address. [[Ctrl+Tab]] moves to the next tab, [[Ctrl+Shift+Tab]] to the one before.

Tabs also have numbers, from the left. [[Alt+1]] to [[Alt+8]] go to that tab. [[Alt+9]] goes to the last tab, however many there are.

One key closes more. [[Super+Q]] closes the whole window, with every tab in it, and asks nothing first. Treat it with care: [[Ctrl+Shift+N]] brings a closed window back, tabs and all.

## exercise
Warm-up: Predict first. Four tabs are open: A, B, C, D. You press [[Alt+9]], then [[Ctrl+W]] twice, then [[Ctrl+Shift+T]] once. Which tab comes back?

Real: Press [[Super+B]]: a Firefox window opens. Press [[Ctrl+L]]: the address bar is selected. Type fedoraproject.org and press [[Enter]]. Press [[Ctrl+T]]: a second tab, the cursor in its address bar. Type kernel.org and press [[Enter]]. Press [[Alt+1]]: Fedora's page is in front. Press [[Alt+2]]: the kernel's page. Press [[Ctrl+W]]: that tab closes, and Fedora's is in front. Press [[Ctrl+Shift+T]]: the kernel's tab is back. Press [[Ctrl+L]], type docs.fedoraproject.org and press [[Enter]]: the same tab, a new page. Leave the window open for the next lesson.

Stretch: Fill in the keys. Twelve tabs are open, and you want the eleventh. Which is quicker: from [[Alt+8]], or from [[Alt+9]]? Then choose and say why: you are done with one tab of twelve. [[Ctrl+W]] or [[Super+Q]]?

```hint
In the warm-up, [[Alt+9]] puts D in front; follow which tab is in front after each close. In the stretch, count from each starting tab.
```
```hint
The warm-up: C comes back, the last one closed. The stretch: [[Alt+9]], then [[Ctrl+Shift+Tab]] once; from [[Alt+8]] it is three presses of [[Ctrl+Tab]]. Then [[Ctrl+W]]: [[Super+Q]] closes all twelve.
```

## check
```check
ask: Which key chord brings back the tab you just closed?
answer: Ctrl+Shift+T
proof: grep -q 'Ctrl+T · Ctrl+W · Ctrl+Shift+T' docs/fedokawaii-guide.md
```

## behind
Firefox keeps a list of what you closed, newest on top: the last 25 tabs. [[Ctrl+Shift+T]] takes the top one off and opens it again, with its page and its history.

A copy of the list is kept in your profile, Firefox's own folder.

```term profile
a browser's own folder of your settings, history, logins and open tabs
```

While Firefox runs, it writes your tabs and the closed ones to a file in the profile, recovery.jsonlz4 in the folder sessionstore-backups. That is how it can bring them back even after a crash.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="closed tabs stack up, newest on top; Ctrl+Shift+T takes the top one back into the window">
<g data-step="1"><rect class="line" x="8" y="72" width="112" height="24" rx="2"/><text class="ink" x="64" y="89" text-anchor="middle">D</text><text class="soft" x="8" y="112">closed first</text></g>
<g data-step="2"><rect class="mark" x="8" y="40" width="112" height="24" rx="2"/><text class="mark" x="64" y="57" text-anchor="middle">C</text><text class="soft" x="8" y="28">closed last, on top</text></g>
<g data-step="3"><path class="mark" d="M120 52 H248"/><text class="soft" x="140" y="44">Ctrl+Shift+T</text><rect class="line" x="248" y="32" width="144" height="40" rx="2"/><text class="ink" x="320" y="57" text-anchor="middle">A  B  C</text></g>
</svg>
```

Peek: the session files in your profile, while Firefox runs.

```peek
ls ~/.mozilla/firefox/*/sessionstore-backups ~/.config/mozilla/firefox/*/sessionstore-backups 2>/dev/null
```

## mistakes
- Pressing [[Super+Q]] to close one tab: it closes the window and every tab.
- Clicking into the address bar: [[Ctrl+L]] is quicker, and selects the whole address.
- Reaching for [[Ctrl+1]] to pick a tab: in Firefox on Linux it is [[Alt+1]].

## quiz
```quiz
q: Which chord jumps to the address bar?
a: Ctrl+L
q: Which chord goes to the last tab, however many there are?
a: Alt+9
q: Which chord closes one tab?
a: Ctrl+W
```

## next
Next: finding things fast: the address bar as a search, a word in the page, your history and downloads.

## checked
- Firefox's own key table, as installed (browser/omni.ja: browser.xhtml's keys and localization/en-US/browser/browserSets.ftl; Alt+1 to Alt+9 on Linux; read 23 Nov 2026), 160.0: https://searchfox.org/firefox-release/source/browser/base/content/browser-sets.inc.xhtml
- Firefox's defaults (browser.sessionstore.max_tabs_undo 25, browser.tabs.warnOnClose false, browser.ctrlTab.sortByRecentlyUsed false), 160.0: https://searchfox.org/firefox-release/source/browser/app/profile/firefox.js
- Firefox keyboard shortcuts (support.mozilla.org served a robot check to every fetch on 23 Nov 2026; the installed files above are the source), 160: https://support.mozilla.org/kb/keyboard-shortcuts-perform-firefox-tasks-quickly
- The fedokawaii Guide §14.2, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
