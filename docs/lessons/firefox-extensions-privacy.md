---
id: firefox-extensions-privacy
title: Few extensions, few leaks
part: 1
minutes: 12
needs: [firefox-search-tabs]
standard: 2
software: firefox 160.0
---
## remember
```quiz
q: What do you type before words to search Wikipedia straight away?
a: @wikipedia
```

## example
Firefox's privacy settings, opened from the address bar. The output is the heading at the top of the page.

```keys
Super+B                                 Firefox opens a window
Ctrl+L                                  the address is selected
about:preferences#privacy, Enter        the privacy settings
```
```output
Privacy and security
```

## idea
Firefox here holds two extensions, and only two: uBlock Origin and Proton Pass. The desktop put them there, and its rules for Firefox let no other in.

```term extension
a small program added to a browser, that can see and change the pages you open
```

```term tracker
a hidden part of a page that tells another company what you read
```

uBlock Origin stops ads and trackers before they load. Pages open faster, and fewer companies follow you. Proton Pass keeps your passwords; Firefox's own password store is off, so there is one place for them.

Each extension asks for its rights.

```term permission
what an extension may see or do; Firefox lists them in its extension's page
```

The widest says "Access your data for all websites". An extension with it sees every page: your mail, your bank. That is why the rule here is few, and why the rules are written down: about:policies lists every one the desktop set.

Firefox blocks trackers by itself too. The shield at the left of the address bar shows what it stopped on this page.

When a site breaks, uBlock Origin is the first suspect. The extensions button, right of the address bar, holds it; its panel's big power button turns blocking off for that one site.

## exercise
Warm-up: Predict first. An extension paints every site in your colours. Which permission must it ask for? What else could it then read?

Real: Press [[Super+B]]: a Firefox window opens. Press [[Ctrl+L]], type about:preferences#privacy and press [[Enter]]: Privacy and security. Read the lines under Enhanced Tracking Protection; change nothing. Press [[Ctrl+L]], type about:addons and press [[Enter]], then choose Extensions at the left: uBlock Origin and Proton Pass, each with its switch. Press [[Ctrl+L]], type about:policies and press [[Enter]]: the desktop's rules, ExtensionSettings among them. Press [[Ctrl+W]]: the tab closes.

Stretch: Choose and say why. Two extensions both save pages to read later. One asks to access your data for all websites. The other asks only for the page in front, when you click it. Which do you keep? Now explain it in your own words: type nvim ~/notes/explain-extensions.md and press [[Enter]], then i. Write why the desktop keeps only two extensions, what a permission is, and what you do when a site breaks. Press [[Ctrl+S]], type :q and press [[Enter]].

```hint
In the warm-up, think about which pages it must change. In the stretch, ask which one sees your bank when you never asked it to.
```
```hint
The warm-up: access to your data for all websites, so it could read every page, mail too. The stretch: the second, it sees one page and only when asked. Your note says: only two get in, because a wide permission sees every page; a permission is what an extension may see or do; for a broken site, turn uBlock Origin off for it, press [[F5]], then turn it back on.
```

## check
```check
ask: Which extension blocks ads and trackers in Firefox here?
answer: uBlock Origin
proof: grep -q 'uBlock Origin and Proton Pass' docs/fedokawaii-guide.md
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

Peek: the extensions your Firefox profile holds. Firefox's own built-in helpers are left out.

```peek
python3 -c 'import glob, json, os; [print(a["defaultLocale"]["name"]) for f in glob.glob(os.path.expanduser("~/.mozilla/firefox/*/extensions.json")) + glob.glob(os.path.expanduser("~/.config/mozilla/firefox/*/extensions.json")) for a in json.load(open(f))["addons"] if a["type"] == "extension" and a["location"] == "app-profile"]'
```

## mistakes
- Looking for a way to add a third extension: the desktop's rules keep it to two, on purpose.
- Blaming the browser for a broken site before turning blocking off for that site.
- Leaving blocking off for a site after it worked: turn it back on.

## quiz
```quiz
q: Which permission lets an extension see every page you open?
a: Access your data for all websites
q: What does uBlock Origin check each address against?
a: filter lists
q: Which address lists the rules the desktop set for Firefox?
a: about:policies
```

## next
Next: syncplay and mpv, watching together, and what to do when a stream fails.

## checked
- Firefox's permission wording (webext-perms-host-description-all-urls) and the privacy page's heading (pane-privacy-section), as installed; read 23 Nov 2026, 160.0: https://searchfox.org/firefox-release/source/toolkit/locales/en-US/toolkit/global/extensions.ftl
- Mozilla's policy templates (ExtensionSettings, EnableTrackingProtection, PasswordManagerEnabled), 160: https://mozilla.github.io/policy-templates/
- The desktop's policy and each setting's reason: docs/firefox-policy.md, 1: https://github.com/MoeDia/fedokawaii/blob/main/docs/firefox-policy.md
- uBlock Origin wiki (Quick guide: popup user interface), 1.76.4: https://github.com/gorhill/uBlock/wiki/Quick-guide:-popup-user-interface
