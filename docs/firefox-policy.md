# Firefox policy — every setting and why

File: `configs/system/etc/firefox/policies/policies.json` (placed at `/etc/firefox/policies/` by Theme).
Policy names and meanings (the hardening rows of S180 too) read at https://mozilla.github.io/policy-templates/ on 17 Nov 2026.
Add-ons read at https://addons.mozilla.org on 17 Nov 2026: uBlock Origin 1.76.4 (`uBlock0@raymondhill.net`),
Proton Pass 1.43.1 (`78272b6fa58f4a1abaac99321d503a20@proton.me`), each pinned by its file URL.

| Setting | Why | What it would break |
|---|---|---|
| DisableAppUpdate, ExtensionUpdate false | nothing updates by itself; Super+U updates the package | add-on fixes wait for Super+U |
| DisableTelemetry, DisableFirefoxStudies, DisableFeedbackCommands | no phoning home, no experiments | nothing he uses |
| DisablePocket, FirefoxHome all off, NewTabPage false, Homepage none | the empty start page, no feeds or sponsors | nothing |
| FirefoxSuggest, SearchSuggestEnabled off | typed text is not sent while typing | no live suggestions |
| UserMessaging off, OverrideFirstRunPage/PostUpdatePage "" | no nags, no welcome or what's-new tabs | nothing |
| DisableFirefoxAccounts, DisableProfileImport | signed out, no import prompt | no Firefox Sync |
| DontCheckDefaultBrowser | the desktop sets it (mimeapps.list) | nothing |
| GenerativeAI off | no AI panels | nothing |
| OfferToSaveLogins, PasswordManagerEnabled off | Proton Pass is the one password tool | no built-in saved logins |
| EnableTrackingProtection (strict set), HttpsOnlyMode | blocks trackers and fingerprinting; https only | a few http-only sites ask first |
| EncryptedMediaExtensions on | Widevine (Firefox fetches it itself) for protected video | — |
| NetworkPrediction, CaptivePortal off | no DNS prefetch of links you did not click, no connectivity pings to Mozilla | a captive-portal login page is not announced: open any http page |
| DisableFormHistory, AutofillCreditCard/Address off, DisableMasterPasswordCreation | nothing typed into forms is kept by the browser; Proton Pass is the one store | no form autofill |
| DisableSystemAddonUpdate | no built-in add-on fetches new code by itself | — |
| DisableSecurityBypass (certificate, safe browsing) | an invalid certificate or a flagged site cannot be clicked through | a site with a broken certificate does not open |
| Permissions: notifications and location blocked and locked, autoplay blocks audio and video | no site asks to notify or locate; nothing plays on load (camera and microphone stay askable: Meet needs them) | a site that wants a push or your position cannot get it |
| Preferences: privacy.globalprivacycontrol.enabled locked on | sites are told not to sell or share data | — |
| ExtensionSettings: block all, force two | exactly uBlock Origin and Proton Pass, pinned in the toolbar | other add-ons cannot be installed |

Not yet proven (row s117): Widevine video, Meet and Stoat share sound, Arabic text, signed-out Proton Pass.
