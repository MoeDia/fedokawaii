#!/usr/bin/env bash
# tests/engine/test_inventory.sh — fedokawaii inventory (kawa-inventory): the table of
# every app, read from the manifest and the pins — versions from dnf, never a list of its own.
. "$(dirname "$0")/lib.sh"
sandbox
INV=$REPO/bin/kawa-inventory
stub dnf5 'printf "%s\n" "neovim|0.12.6|updates" "ffmpeg|8.1.3|rpmfusion-free-updates" "lact|0.10.1|copr:copr.fedorainfracloud.org:ilyaz:LACT" "claude-code|2.1.309|@stored_transaction(claude-code)" "git|2.50|anaconda" "not-ours|1|fedora"'
export PATH=$STUBS:$PATH KAWA_TOOLKIT=$REPO
out=$("$INV" --tsv); eq "$?" 0 "the table is made"
case_ "every row has four fields, the manifest's apps only"
bad=$(awk -F'\t' 'NF != 4' <<<"$out" | wc -l); eq "$bad" 0 "four fields a row"
has "$out" $'neovim\t0.12.6\tFedora\t' "a Fedora package"
has "$out" $'ffmpeg\t8.1.3\tRPM Fusion\t' "RPM Fusion's"
has "$out" $'lact\t0.10.1\tCOPR ilyaz/LACT\t' "a COPR's"
has "$out" $'git\t2.50\tFedora\t' "the installer's own means Fedora"
has "$out" $'claude-code\t2.1.309\tits repository (claude-code)\t' "a vendor repository by its name"
lacks "$out" "not-ours" "a package the manifest does not list"
case_ "the pinned releases and Steam"
has "$out" $'yazi\t' "a pinned release"; has "$out" "GitHub sxyazi/yazi" "its source"
has "$out" $'steam\t-\tFlathub (com.valvesoftware.Steam)\tfedokawaii update (flatpak)' "Steam, Flathub's"
case_ "the aligned table and misuse"
has "$("$INV")" "pinned with the desktop" "the aligned form"
eq "$("$INV" | sed -n 1p | tr -s ' ')" "APP VERSION FROM UPDATED BY" "the apps' table has its heading, as the other two"
case_ "every table fits the window (120 columns less the 2 the caller indents), the last column wrapped at words"
for t in "" modified menus; do
  w=$(KAWA_INVENTORY_WIDTH=80 "$INV" $t | LC_ALL=C.UTF-8 awk '{ if (length > x) x = length } END { print x + 0 }')
  eq "$(( w <= 80 ))" 1 "kawa-inventory $t at 80 columns ($w)"
done
wrap=$(printf 'a\tb\tone two three four five six seven\n' | KAWA_INVENTORY_WIDTH=14 "$INV" --align)
eq "$wrap" "$(printf '%s\n' 'a  b  one two' '      three' '      four' '      five six' '      seven')" "wrapped at words, under its column"
case_ "what we changed and the menus of our own"
mod=$("$INV" modified); has "$mod" "yazi" "a patched app"; has "$mod" "patched," "how"; has "$mod" "kawa-saver" "a program written here"
has "$mod" "after the window you copied it from is closed" "a description is its whole sentence, joined across the header's lines"
lacks "$mod" "kawa-saver.*(the owner" "a long one cut at its last clause outside brackets"
men=$("$INV" menus); has "$men" "kawa-power" "a menu"; lacks "$men" "kawa-dwlstatus" "a script that only mentions menus"
rc 2 "$INV" --x
rc 0 "$INV" --help
done_
