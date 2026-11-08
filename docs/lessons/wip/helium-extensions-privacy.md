---
id: helium-extensions-privacy
title: Few extensions, few leaks
part: 1
minutes: 12
needs: [helium-search-tabs]
standard: 2
software: helium 0.20
---
## remember
```quiz
q: What do you type before words to search Wikipedia straight away?
a: !w
```

## example
Helium's privacy settings, opened from the address bar. The output is the heading at the top of the page.

```keys
Super+B                             Helium opens a window
Ctrl+L                              the address is selected
chrome://settings/privacy, Enter    the privacy settings
```
```output
Privacy and security
```

## idea
Helium starts with very little added, on purpose. One extension you will meet comes built in: uBlock Origin.

```term extension
a small program added to a browser, that can see and change the pages you open
```

```term tracker
a hidden part of a page that tells another company what you read
```

uBlock Origin stops ads and trackers before they load. Pages open faster, and fewer companies follow you.

Each extension you add asks for its rights first.

```term permission
what an extension may see or do; Helium lists them before you add it
```

The widest says "Read and change all your data on all websites". An extension with it sees every page: your mail, your bank. So the rule here is few. Add one only for a job nothing else does, and read its permissions first.

When a site breaks, uBlock Origin is the first suspect. Its icon, right of the address bar, opens a panel. The big power button there turns blocking off for that one site.

## exercise
Warm-up: Predict first. An extension paints every site in your colours. Which permission must it ask for? What else could it then read?

Real: Press [[Super+B]]: a Helium window opens. Press [[Ctrl+L]], type chrome://settings/privacy and press [[Enter]]: Privacy and security. Read each switch's line under it; change nothing. Press [[Ctrl+L]], type chrome://extensions and press [[Enter]]: the extensions you added, each with an on/off switch. Press [[Ctrl+W]]: the tab closes, and with it the window.

Stretch: Choose and say why. Two extensions both save pages to read later. One asks for "Read and change all your data on all websites". The other asks only for the page in front, when you click it. Then find the bug: a shop's checkout button does nothing. What do you try first, and what do you do after?

```hint
In the warm-up, think about which pages it must change. In the stretch, ask which one sees your bank when you never asked it to.
```
```hint
The warm-up: all your data on all websites, so it could read every page, mail too. The stretch: the second, it sees one page and only when asked. Turn uBlock Origin off for that one site and press [[F5]]; done, turn it back on.
```

## check
```check
ask: Which extension comes built into Helium and blocks ads and trackers?
answer: uBlock Origin
proof: grep -q 'uBlock Origin is built in' docs/fedokawaii-guide.md
```

## behind
A page asks for many more files than you see: pictures, scripts, fonts, often from other companies. uBlock Origin checks every address against filter lists, long lists of known ad and tracker addresses. A file on a list is never fetched. The rest load as usual.

```picture
<svg viewBox="0 0 400 120" role="img" aria-label="a page asks for three files; the filter list stops the tracker and lets the picture and the font through">
<g data-step="1"><rect class="line" x="8" y="40" width="80" height="40" rx="2"/><text class="ink" x="48" y="64" text-anchor="middle">page</text><text class="ink" x="120" y="28">picture</text><text class="ink" x="120" y="64">tracker</text><text class="ink" x="120" y="100">font</text></g>
<g data-step="2"><rect class="line" x="200" y="12" width="64" height="96" rx="2"/><text class="soft" x="232" y="64" text-anchor="middle">list</text></g>
<g data-step="3"><path class="mark" d="M264 24 H344"/><text class="ink" x="352" y="28">loads</text><text class="mark" x="280" y="64">stopped</text><path class="mark" d="M264 96 H344"/><text class="ink" x="352" y="100">loads</text></g>
</svg>
```

Peek: the extensions your Helium profile holds. Two hidden helpers show too: they run Helium's own pages.

```peek
python3 -c 'import json, pathlib; p = pathlib.Path.home() / ".config/net.imput.helium/Default/Preferences"; [print(e["manifest"]["name"]) for e in json.loads(p.read_text())["extensions"]["settings"].values() if "manifest" in e]'
```

## mistakes
- Adding an extension for a job Helium already does: one more program that sees every page.
- Blaming the browser for a broken site before turning blocking off for that site.
- Leaving blocking off for a site after it worked: turn it back on.

## quiz
```quiz
q: Which permission lets an extension see every page you open?
a: Read and change all your data on all websites
q: What does uBlock Origin check each address against?
a: filter lists
q: Which address opens Helium's privacy settings?
a: chrome://settings/privacy
```

## next
Next: syncplay and mpv, watching together, and what to do when a stream fails.

## checked
- Helium (uBlock Origin, Helium's fork, built in), 0.20.3.1: https://github.com/imputnet/helium
- Chromium source (generated_resources.grd, the permission wording), 156: https://chromium.googlesource.com/chromium/src/+/refs/heads/main/chrome/app/generated_resources.grd
- uBlock Origin wiki (Quick guide: popup user interface), 1.75.0: https://github.com/gorhill/uBlock/wiki/Quick-guide:-popup-user-interface
- The fedokawaii Guide §14.2, r28: https://github.com/MoeDia/fedokawaii/blob/main/docs/fedokawaii-guide.md
