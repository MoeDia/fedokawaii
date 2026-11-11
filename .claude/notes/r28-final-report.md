# Round 28 — FINAL REPORT (s66d, Thu 12 Nov 03:56)

Round 28 ran from Fri 6 Nov 00:30 to Thu 12 Nov (Dubai). Plan: 627 rows done, 10 blocked, 13 split into child rows, 4 standing or after-round (counted Thu 12 Nov 02:47).

## The release
- Tag: v2026.11.11 (https://github.com/MoeDia/fedokawaii/releases/tag/v2026.11.11, sha256 only). ISO: ~/fedokawaii-installer-v2026.11.11/ (sha256 8713020e98d4c86302d68a17e0b2ce10262be11d193100814c72d3f7dc782829). Two builds of 47ec3dd came out byte-identical (r28-s59e), and that exact file's clean VM install green: verify 278 passed, 0 unknown boot lines (r28-s59f).
- Install proven offline too: the same commit, built before its tag, installed in a VM with GitHub blocked (r28-s59d). Records: ~/VM/iso/final/47ec3dd/.

## Still blocked (each row's note says what unblocks it)
su13d, su14, m09, s45a2 (VM test harness) · sb13q (Helium FAQ) · s67d6b (mako D-Bus name), s67d6c7 (foot warning, harmless) · s67h (Helium look) · s66c (superseded by s66c2, green) · t04 (folded into this report).

## [you] list
1. FIRST: copy ~/fedokawaii-installer-v2026.11.11/ (ISO + sha256) to a USB stick and a backup drive BEFORE you wipe the PC.
2. Fill in .claude/notes/r28-questionnaire.md (each line says what was assumed).
3. Teardown items the run cannot do without sudo: listed at teardown.
