#!/usr/bin/env bash
# tests/content/test_asobi_game.sh — kawa-asobi-game (S193), against a stand-in umu: names refused, a prefix per
# game with the home folder as a drive, the exe list filtered, a Proton per game remembered, every launch with a
# full PROTONPATH and no runtime update (nothing downloads), remove.
. "$(dirname "$0")/../lib/harness.sh"

G=$REPO/bin/kawa-asobi-game
sandbox
export KAWA_GAMES=$TMP/games KAWA_UMU=$TMP/umu-run KAWA_PROTON_DIRS=$TMP/p1:$TMP/p2
for p in p1/Proton-9 p1/Proton-10 p2/GE-Proton11-12; do mkdir -p "$TMP/$p"; printf '#!/bin/sh\n' >"$TMP/$p/proton"; chmod +x "$TMP/$p/proton"; done
mkdir -p "$TMP/p1/notproton" "$HOME/downloads"
printf '#!/bin/sh\nprintf "umu %%s|%%s|%%s|%%s\\n" "$*" "$WINEPREFIX" "$PROTONPATH" "$UMU_RUNTIME_UPDATE" >>"%s"\nmkdir -p "$WINEPREFIX/drive_c"\n' "$CALLS" >"$KAWA_UMU"
chmod +x "$KAWA_UMU"; mkdir -p "$TMP/steamrt4/steamrt4_platform_1"

case_ "protons: the folders with a proton script, nothing else"
OUT=$(bash "$G" protons); has "$OUT" Proton-9; has "$OUT" GE-Proton11-12; lacks "$OUT" notproton
case_ "no umu runtime installed: a launch refuses (the update fetches it), never downloads"
mv "$TMP/steamrt4" "$TMP/steamrt4.off"; rc 1 bash "$G" new "NoRt"; mv "$TMP/steamrt4.off" "$TMP/steamrt4"
case_ "names refused"
rc 1 bash "$G" new '../x'; rc 1 bash "$G" new ''; rc 1 bash "$G" run nothing; rc 2 bash "$G" bogus
case_ "new: a prefix, the home folder and downloads as drives, the desktop opened, no runtime update"
bash "$G" new "Test Game" >/dev/null 2>&1
eq "$(readlink "$KAWA_GAMES/Test Game/prefix/dosdevices/h:")" "$HOME"
eq "$(readlink "$KAWA_GAMES/Test Game/prefix/dosdevices/d:")" "$HOME/downloads"
called 'umu explorer /desktop=asobi,1280x720 winefile\|.*/Test Game/prefix\|.*GE-Proton11-12\|0'
rc 1 bash "$G" new "Test Game"
eq "$(bash "$G" list)" "Test Game"
case_ "exes: installers, uninstallers and redistributables left out, the rest by size"
C=$KAWA_GAMES/Test\ Game/prefix/drive_c; mkdir -p "$C/Games/X" "$C/windows/system32"
head -c 5000 /dev/zero >"$C/Games/X/game.exe"; head -c 900 /dev/zero >"$C/Games/X/launcher.exe"
head -c 9000 /dev/zero >"$C/Games/X/unins000.exe"; head -c 9000 /dev/zero >"$C/Games/X/vcredist_x64.exe"; head -c 9000 /dev/zero >"$C/windows/system32/notepad.exe"
eq "$(bash "$G" exes "Test Game" | sed "s|$C||" | tr '\n' ' ')" "/Games/X/game.exe /Games/X/launcher.exe "
case_ "pick, proton per game, run: a full PROTONPATH, remembered"
rc 1 bash "$G" pick "Test Game" /etc/passwd; rc 0 bash "$G" pick "Test Game" "$C/Games/X/game.exe"
rc 1 bash "$G" proton "Test Game" "$TMP/p1/notproton"; rc 0 bash "$G" proton "Test Game" "$TMP/p1/Proton-9"
eq "$(bash "$G" proton "Test Game")" "$TMP/p1/Proton-9"
reset_calls; bash "$G" run "Test Game"; called "umu $C/Games/X/game.exe\|.*\|$TMP/p1/Proton-9\|0"
case_ "a Proton gone: the newest installed takes its place, never a download"
rm -rf "$TMP/p1/Proton-9"; reset_calls; bash "$G" run "Test Game"; called "GE-Proton11-12\|0"
case_ "network off: a launch in an empty network namespace still runs (nothing to fetch)"
if unshare -rn true 2>/dev/null; then
  mkdir -p "$TMP/p1/Proton-9"; printf '#!/bin/sh\n' >"$TMP/p1/Proton-9/proton"; chmod +x "$TMP/p1/Proton-9/proton"
  reset_calls; unshare -rn bash "$G" run "Test Game"; called "umu $C/Games/X/game.exe\|.*\|$TMP/p1/Proton-9\|0"
else _ok; fi
case_ "no umu: said, exit 1"
rm "$KAWA_UMU"; rc 1 bash "$G" run "Test Game"
case_ "remove: the prefix gone"
bash "$G" remove "Test Game"; eq "$(bash "$G" list)" ""; [[ -e $KAWA_GAMES/Test\ Game ]] && _no "folder left" || _ok
done_
