# Learning sources: the audit (S61, s61b)

Every source behind a lesson (`docs/lessons/*.md`, their `checked` lines), a chess lesson or drill
(`docs/learn/chess/`), a typing exercise (`docs/learn/typing/`) or the method itself
(`docs/lesson-standard.md`), judged on S61's bar. Audited Tue 10 Nov 2026. The 264 `checked` lines of the
110 lessons were collected by a script (`awk` on each lesson's `checked` section) and grouped by document.

**Newest release** means what Fedora 45 ships, read today with
`dnf repoquery --releasever=45 --latest-limit=1`: bash 5.3.15, readline 8.3, coreutils 9.11, grep 3.12,
git 2.56.0, neovim 0.12.6, btrfs-progs 7.1, **python3 3.15.2, lua 5.5.1**.

**Licence:** nothing below is bundled except the typed texts and the puzzle bank (rows T7, C7). Every
other source is cited by name and URL, and its facts are retold in our own words (S61.5), so its licence
only rules out copying. No source text is copied anywhere.

**Accuracy, in general:** every code example in a lesson runs in the test suite with its expected output
(sb04, `tests/content/test_lessons.sh`). A fact in the prose is held to the cited section by the
fresh-context review of `docs/lesson-standard.md` and by S60's re-check, which uses this list.

**Verdicts:** *kept* (top tier), *re-check* (top tier but cited at an older version than Fedora 45's:
the lessons must be re-checked against the new one), *rejected* (must leave the lessons), *best available*
(no top-tier source exists for the job; per S73 it is taught from the best one and marked in the lesson
as not top tier, with this critique).

## 1. Language and tool references (the lessons)

| # | Source, as cited | Who, standing | Version cited / newest | Weaknesses | Verdict |
|---|---|---|---|---|---|
| L1 | The Python Tutorial, Language Reference, Standard Library, Glossary (docs.python.org), 68 lines, 33 lessons | the Python core developers, PSF: the language's own docs | **3.15 / 3.15.2** | the Tutorial skips edge cases; the Reference is terse for a beginner | **keep**, re-checked at 3.15 (s61b1, 10 Nov): every example and every error message the prose quotes run in Fedora 45's python3 3.15.0 (podman fedora:45) as written; UTF-8 mode (PEP 686) is on there, and `open()` reads UTF-8 even under LANG=C: the lessons name no encoding, so nothing changes; all 68 links exist at docs.python.org/3.15, one anchor renamed (stdtypes `#mapping-types-dict-frozendict`, PEP 814's frozendict) |
| L2 | Lua 5.4 Reference Manual (lua.org/manual/5.4), 19 lines, 9 lessons | R. Ierusalimschy, L. H. de Figueiredo, W. Celes, PUC-Rio: the language's authors | **5.4.8 / 5.5.1** | the manual is a spec, not a course | **re-check** at 5.5 (s61b2): the dojo's `lua` on Fedora 45 is 5.5; `docs/lua-track.md` says 5.4.8 throughout and must follow |
| L3 | Lua 5.1 Reference Manual, 1 line (lua-nvim-options-keymaps) | the same authors | 5.1: the interface Neovim's LuaJIT keeps (`:help lua-compat`) | none for that use | **kept**: 5.1 is the version that code runs on, not an old one |
| L4 | *Programming in Lua*, 1st edition (lua.org/pil), 4 lines: lua-functions-closures, lua-iterators-metatables, lua-modules-require, lua-errors-pcall | R. Ierusalimschy, the language's author | **Lua 5.0 (2003)**; the newest edition, the 4th, covers 5.3 | written for a version two majors old (module system, `arg`, varargs differ) | **rejected** (older version, S61.3): the four lessons rest on the 5.5 manual alone (s61b2) |
| L5 | *Programming in Lua*, 4th edition, 1 line (lua-values-nil) | the same author | Lua 5.3 (2016) / 5.5 | older version; print book, only the first chapter is online | **rejected** for the same reason (s61b2) |
| L6 | Bash Reference Manual (gnu.org), 27 lines, 14 lessons | Chet Ramey (bash's maintainer), Brian Fox, FSF | 5.3 / 5.3.15 | none for these topics | **kept** |
| L7 | GNU Readline user manual (tiswww.cwru.edu / .case.edu), 2 lines | Chet Ramey, its maintainer | bash-moves 8.3; **tab-history-ctrl-r 8.2** / 8.3 | two host names for one page | **kept**; the 8.2 line moves to 8.3 (s61b3) |
| L8 | GNU coreutils manual (chmod, cp/mv/rm, sort, wc), 4 lines | the GNU coreutils maintainers | **9.10 / 9.11** | none | **re-check** the four invocations at 9.11 (s61b3) |
| L9 | GNU grep manual, exit status | the GNU grep maintainers | 3.12 / 3.12 | none | **kept** |
| L10 | Git manual pages (git-scm.com/docs), 17 lines, 6 lessons | the Git project (the pages are git's own Documentation/) | 2.56 / 2.56.0 | none | **kept** |
| L11 | *Pro Git*, 2nd edition (git-scm.com/book), 2 lines: git-branches, git-log-diff | S. Chacon, B. Straub; hosted by the Git project | 2nd ed. (2014, the newest edition, kept up online) | not by git's authors; written for Git 2.0 | **rejected** as a source (S61.2: the tool's own docs, books by its authors): git's own `gitglossary`, `gitcore-tutorial` and `git-cat-file` pages replace it (s61b3) |
| L12 | Neovim manual and API reference (neovim.io/doc), 10 lines | the Neovim core team | 0.12 and 0.12.6 / 0.12.6 | none | **kept** |
| L13 | Linux man pages (man7.org): man(1), namei(1), shadow(5), ss(8) | Michael Kerrisk's mirror of each project's own pages | man-db 2.13, util-linux 2.42, shadow-utils 4.20, iproute2 7.0 | a mirror, not the project | **kept**; re-checked by S60 (s60e4, 11 Nov 2026) in the pages of Fedora 45's own packages (`dnf download --releasever=45`: man-db 2.13.1, util-linux 2.42.4, shadow-utils 4.20.0, iproute 7.0.0): namei's description, shadow(5)'s hash field, ss's -t -u -l -n -p hold as the lessons teach them |
| L14 | kernel docs (cgroup-v2), Btrfs docs, DNF5 docs, firewalld docs, GIO, Linux-PAM, snapper, restic, OpenSSH ssh-keygen(1) | each project's own documentation | kernel 7.3, btrfs-progs 7.1, DNF5 5.4, firewalld 2.5, GLib 2.90, PAM 1.7.2, snapper 0.13, restic 0.19.1, OpenSSH 10.5p1, Qalculate 5.11 | none | **kept**; re-read by S60 (s60e4, 11 Nov 2026) at Fedora 45's versions (`dnf repoquery --releasever=45`): cgroup.freeze in docs.kernel.org's cgroup-v2 page, `gio trash` and `--list` in gio(1) 2.90.1, `firewall-cmd --zone --list-ports` in firewalld 2.5.2, `ssh-keygen -q -t ed25519 -N -C -f` and the id_ed25519 name in OpenSSH 10.5p1, and qalc 5.11.0 (podman fedora:45) answering 0.3, 15240 mm² and 152.4 cm as the calculator lesson says; the eight `checked` lines moved to these versions |
| L15 | the desktop's own tools: yazi, fzf, fd, ripgrep, bat, eza, zoxide, cliphist, grim, Satty, mako, mpv, Syncplay, Qalculate!, zathura, Waybar, dwl | each project's own README, manual or wiki, by its authors | as cited | a README is shorter than a manual; Waybar's wiki is edited by users, but it is the project's own documentation | **kept** |
| L16 | Firefox: Mozilla's own source of the installed build (searchfox.org/firefox-release: the key tables, the find bar, Reader View, the DevTools strings; the same files read in the PC's omni.ja) and Mozilla's policy templates | Mozilla | **Firefox 160.0** | support.mozilla.org served a robot check to every fetch on 23 Nov 2026, so its pages were not read; what a lesson says it does was tried in the installed Firefox (headless) where it could be | **keep**: the vendor's own source of the very build installed; the four Firefox lessons and the web lessons cite it |
| L17 | uBlock Origin wiki, DuckDuckGo bangs, GitHub Docs (SSH) | the vendors and the author (R. Hill) themselves | uBO 1.75.0; pages of Nov 2026 | none | **kept** |
| L18 | MDN Web Docs, "An overview of HTTP" (http-basics) | Mozilla and Open Web Docs, edited by named reviewers | Nov 2026 | not the standard | **kept as the reading**, the standard added beside it: RFC 9110, HTTP Semantics (IETF, 2022), which is what the facts are checked against (s61b3) |
| L19 | the fedokawaii Guide, `src/dwl/config.h`, kawa-fixer, dwl's `config.def.h` (55 + 3 lines) | this project and dwl's authors | r28 / dwl v0.9 | the Guide is our own writing: it is right only where the tests hold it | **kept**: for this desktop's own keys and behaviour the code is the primary source, and S60 re-reads each named key in `config.h`: done 11 Nov 2026 (s60e4b), all 39 Super keys the lessons name are bound there, the nine desk keys through TAGKEYS |

## 2. Chess

| # | Source | Who, standing | Weaknesses | Verdict |
|---|---|---|---|---|
| C1 | FIDE Laws of Chess (handbook.fide.com), the rules, notation (Appendix C), draws | FIDE, the world body | the edition in force: the Laws taking effect from 1 January 2023 (approved by the General Assembly 7 Aug 2022), still the newest in the Handbook's E.01 list (handbook.fide.com/chapter/E012023, read 11 Nov 2026, S60 s60e4b) | **kept**: the rules in `board.py` cite it (9.2, 5.2.2); both articles re-read there: 9.2's third occurrence of the same position with the en passant condition (9.2.3), 5.2.2's position where neither player can checkmate |
| C2 | Y. Seirawan, *Winning Chess* series (Microsoft Press, later Everyman) | grandmaster, four-time US champion | read through publisher and catalogue pages only (D28 to D31), not the book | **kept as the order of topics**; every fact taught is a rule or an engine-checked position, never a quote |
| C3 | J. Silman, *Silman's Complete Endgame Course* (Silman-James, 2007) | international master, chess author | as C2 (D32, D33: the Library of Congress contents) | **kept**, as C2 |
| C4 | R. Brunia, C. van Wijgerden, the Steps Method (stappenmethode.nl) | Dutch federation trainers; the national method of the Netherlands | read from the method's own site and a sample of the trainer's handbook | **kept** |
| C5 | A. Yusupov, *Chess Evolution* / *Revision & Exam* (Quality Chess) | grandmaster, FIDE senior trainer | read from the publisher's excerpt PDFs | **kept** |
| C6 | D. Heisman, *Everyone's 2nd Chess Book* and his articles | national master, long-time coach | his site is his own writing, not peer-reviewed | **kept** (a titled, established author: S61.2) |
| C6b | I. Chernev, *Logical Chess: Move by Move* (1957) | prolific author, never titled | untitled; older notation | **best available** for the move-by-move format it is used for; marked in those lessons |
| C7 | Lichess puzzle database (database.lichess.org), the puzzle bank | lichess.org; every puzzle generated and verified by Stockfish, then voted on | positions are engine-made, themes are machine tags | **kept** as data (CC0, recorded in SOURCES B1 on 4 Nov), bundled |
| C8 | Stockfish docs and source (A1 to A7), Stockfish 19 | the Stockfish team | none for the engine's options | **kept** for the levels (`ladder.md`), measured here, not quoted |
| C9 | chess.com help pages, forums, TalkChess, lichess forums, blogs (A13 to A17, C1 to C19, D13, D17, D35 to D37, F1) | vendors, users, marketing | not traceable to a named expert, or marketing | **rejected** as sources: they appear only in the research digest as background; nothing taught rests on them (`ladder.md` cites only A4 and C6, the latter only to say chess.com's ratings cannot be converted) |
| C10 | Wikipedia (D27, D30, E10) | anonymous editors | not traceable to a named expert | **rejected**: E10's four stages re-sourced by S60 (s60e4b, 11 Nov 2026) to de Groot, *Thought and Choice in Chess*, 2nd ed. 1978 (Mouton; reissued by Amsterdam University Press), read in the book itself: the four Phases of orientation, exploration, investigation and proof (Section 52, p. 269), and "the depth of calculation cannot be the prime distinguishing characteristic between the grandmaster and the expert player" (p. 319); the candidate-moves lesson holds as written |
| C11 | peer-reviewed chess and learning studies (E1 to E9, E11 to E23) | named researchers, peer-reviewed journals | some read from abstracts only (as SOURCES.md says) | **kept**; only what the abstract or the read pages state is used |

## 3. Typing

| # | Source | Who, standing | Weaknesses | Verdict |
|---|---|---|---|---|
| T1 | Soukoreff & MacKenzie, CHI 2003 (text-entry metrics) | York University HCI researchers, peer-reviewed | defined for text-entry research, not a typing tutor | **kept**: the error measures |
| T2 | Dhakal, Feit, Kristensson, Oulasvirta, CHI 2018; Feit, Weir, Oulasvirta, CHI 2016 | Aalto and Cambridge researchers, peer-reviewed | volunteers, online | **kept**: rollover, the speed bands |
| T3 | Yechiam et al. 2003; Baddeley & Longman 1978; Keith & Ericsson 2007; Ericsson et al. 1993; Logan & Crump; Salmoni et al. 1984; Winstein & Schmidt 1990; Salthouse 1986 | named researchers, peer-reviewed | Baddeley read from a mirror (cite its DOI 10.1080/00140137808931774); Salthouse and the two motor-learning papers read only as cited | **kept**; only the claims read are used |
| T4 | TypingClub / EdClub *Typing Jungle Teacher Handbook* (key order, minimum and goal speeds) | a commercial school typing program | vendor material, no named expert, no study behind the speeds | **best available**: no university course or standard sets a key order; marked in the course as not top tier |
| T5 | keybr.com source (adaptive practice, α = 0.1) | one author, open source (AGPL) | not peer-reviewed | **best available** for the adaptive smoothing; marked |
| T6 | Monkeytype source (raw speed, consistency) | community project (GPL) | not peer-reviewed | **best available**: the measure he compares himself against elsewhere; net wpm itself is the standard 5-character word of T1's field; marked |
| T7 | Project Gutenberg texts (Okakura, Hearn, Nitobe) | the authors, public domain in the US | none | **kept**, bundled |
| T8 | foot-ctlseqs(7), Redragon's product page | the vendors | none | **kept** |

## 4. The learning method (`docs/lesson-standard.md`)
| Source | Standing | Verdict |
|---|---|---|
| Sweller & Cooper 1985 (*Cognition and Instruction*); Renkl & Atkinson 2003 (*Educational Psychologist*) | peer-reviewed: worked examples, fading | **kept** |
| Roediger & Karpicke 2006 (*Psychological Science*) | peer-reviewed: retrieval practice | **kept** |
| Cepeda et al. 2006 (*Psychological Bulletin*), 2008 (*Psychological Science*) | a peer-reviewed meta-analysis and study: spacing | **kept** |
| Mayer, *Multimedia Learning* (Cambridge University Press) | the theory's own author, from his peer-reviewed experiments | **kept**; the newest edition is the 3rd (Cambridge University Press 2020; ISBN 9781107187504 hardback, 9781316638088 paperback), marked "current edition" at cambridge.org/highereducation/books/multimedia-learning/FB7E79A165D24D47CEACEB4D2C426ECD (read 11 Nov 2026, S60 s60e4b) |
| Rohrer & Taylor 2007 (*Instructional Science*) | peer-reviewed: interleaving | **kept** |

## What follows from it (plan rows)
- **s61b1**: the 33 Python lessons re-checked against Python 3.15 (UTF-8 default, messages), `checked` lines moved to 3.15.
- **s61b2**: the Lua track moved to Lua 5.5 (`docs/lua-track.md`, lessons 1 to 7: the dojo's `lua`), *Programming in Lua* removed from five lessons.
- **s61b3**: small ones: readline 8.2 to 8.3, coreutils 9.11, *Pro Git* replaced by git's own pages, RFC 9110 added to http-basics.
- The "best available" rows (L16, C6b, T4 to T6) get their mark in the lesson or course page: s73k.
- No topic was left without any usable source, so there is no question for the owner (and S73 forbids asking).

- Agents lessons (days 130 on, row s149): the facts and their pages are in docs/research/agents-facts.md, read 25 Nov 2026.
