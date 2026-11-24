# Firefox policy — every setting and why

File: `configs/system/etc/firefox/policies/policies.json` (placed at `/etc/firefox/policies/` by Theme).
Policy names and meanings (the hardening rows of S180 too) read at https://mozilla.github.io/policy-templates/ on 17 Nov 2026.
Add-ons read at https://addons.mozilla.org on 17 Nov 2026: uBlock Origin 1.76.4 (`uBlock0@raymondhill.net`),
Proton Pass 1.43.1 (`78272b6fa58f4a1abaac99321d503a20@proton.me`), each pinned by its file URL.

| Setting | Why | What it would break |
|---|---|---|
| DisableAppUpdate, ExtensionUpdate false | nothing updates by itself; Super+U updates the package | add-on fixes wait for Super+U |
| DisableTelemetry, DisableFirefoxStudies, DisableFeedbackCommands | no phoning home, no experiments | nothing he uses |
| FirefoxHome all off, NewTabPage false, Homepage none | the empty start page, no feeds or sponsors (no DisablePocket: Firefox 160 has no Pocket and no handler for it, its omni.ja's modules/policies/Policies.sys.mjs read 23 Nov 2026) | nothing |
| FirefoxSuggest, SearchSuggestEnabled off | typed text is not sent while typing | no live suggestions |
| UserMessaging off, OverrideFirstRunPage/PostUpdatePage "" | no nags, no welcome or what's-new tabs | nothing |
| DisableFirefoxAccounts, DisableProfileImport | signed out, no import prompt | no Firefox Sync |
| DontCheckDefaultBrowser | the desktop sets it (mimeapps.list) | nothing |
| GenerativeAI off | no AI panels | nothing |
| OfferToSaveLogins, PasswordManagerEnabled off | Proton Pass is the one password tool | no built-in saved logins |
| EnableTrackingProtection Category strict, HttpsOnlyMode | Firefox's own Strict: social, cross-site and cryptomining trackers, fingerprinters, email trackers, third-party cookies kept per site; https only (the Category key: the installed Firefox 160's own policies-schema.json and Policies.sys.mjs in omni.ja, read 23 Nov 2026; the old hand-picked set was "custom" to Firefox and let social trackers through) | an embedded login or video now and then: the shield in the address bar turns it off for that site; a few http-only sites ask first |
| EncryptedMediaExtensions on | Widevine (Firefox fetches it itself) for protected video | — |
| NetworkPrediction, CaptivePortal off | no DNS prefetch of links you did not click, no connectivity pings to Mozilla | a captive-portal login page is not announced: open any http page |
| DisableFormHistory, AutofillCreditCard/Address off, DisableMasterPasswordCreation | nothing typed into forms is kept by the browser; Proton Pass is the one store | no form autofill |
| DisableSystemAddonUpdate | no built-in add-on fetches new code by itself | — |
| DisableSecurityBypass (certificate, safe browsing) | an invalid certificate or a flagged site cannot be clicked through | a site with a broken certificate does not open |
| Permissions: notifications and location blocked and locked, autoplay blocks audio and video | no site asks to notify or locate; nothing plays on load (camera and microphone stay askable: Meet needs them) | a site that wants a push or your position cannot get it |
| Preferences: privacy.globalprivacycontrol.enabled locked on | sites are told not to sell or share data | — |
| ExtensionSettings: block all, force two | exactly uBlock Origin and Proton Pass, kept in the extensions button (default_area menupanel, S184) | other add-ons cannot be installed |
| DisplayBookmarksToolbar never, ShowHomeButton off | fewest toolbar icons (S183); names read at https://mozilla.github.io/policy-templates/ on 19 Nov 2026 | no bookmarks bar, no home button |

Not yet proven (row s117): Widevine video, Meet share sound (Stoat's voice and a shared tone: proved 25 Nov 2026 by tools/webrtc-proof.sh, Firefox 160.0, a private pipewire), Arabic text, signed-out Proton Pass.

| Preferences browser.uiCustomization.state (status default), browser.toolbarbuttons.introduced.sidebar-button | the default toolbar: back, forward, reload, address bar, extensions button (uBlock Origin and Proton Pass inside it), menu; no Firefox View, account, downloads, sidebar or tab-list button | a profile that already has its own layout keeps it |

Toolbar layout proven 19 Nov 2026 on Firefox 160 in a fresh scratch profile (`firefox --profile DIR`, headless, prefs.js read): nav-bar = back, forward, reload, address bar, extensions button; TabsToolbar = tabs, new tab; the two add-ons in unified-extensions-area. `/etc/firefox/pref/*.js` is not read by this build (tried), so the policy's Preferences carries it. Not yet done: the colour theme, 2x shots on his profile.
