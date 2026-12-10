#!/usr/bin/env bash
# tools/bluetui-patch.sh — src/bluetui/bluetui.patch regenerated from an edited bluetui tree: a checkout of BLUETUI_COMMIT
# (fedokawaii.conf) with your edits in its working tree. Its first lines say what the patch is (git apply reads past them).
#   bash tools/bluetui-patch.sh BLUETUI_TREE
# Exit: 0 written · 1 not a checkout of the pinned commit.
set -eu
tree=${1:?usage: bluetui-patch.sh BLUETUI_TREE}
repo=$(cd "$(dirname "$0")/.." && pwd)
pin=$(sed -n 's/^BLUETUI_COMMIT="\([0-9a-f]\{40\}\)".*/\1/p' "$repo/fedokawaii.conf")
[[ $(git -C "$tree" rev-parse HEAD 2>/dev/null) == "$pin" ]] || { echo "bluetui-patch: $tree is not a checkout of $pin" >&2; exit 1; }
out=$repo/src/bluetui/bluetui.patch
{
  cat <<'HEAD'
src/bluetui/bluetui.patch — the desktop's bluetui (setup.sh: build_bluetui), against BLUETUI_TAG/BLUETUI_COMMIT (fedokawaii.conf).
bluetui 0.8.3 gives the name column of its device tables a fixed width (Max(25), Length(20)) and cuts a longer name
mid-word ("Xbox Wireless Controll"). Here the name's column takes what the values leave (Fill(1)): a name whole.
Its panes are framed as the desktop frames its windows (S223): one plain line, the one with the keys in the focused
window's edge, the others in the quiet edge, heads muted, the chosen row the band with the pointer (foot's own 16-25).
S232/S233 canon: its pop-ups in frame A drawn in cells (U+FF003.., the stair beside each corner; the accent where they
hold the keys, `rule` where not), a switch the panels' (U+FF013..16) for yes/no and on/off, a level as pips, a field
what is typed and the caret (U+FF012), an answer chosen as a list's row (band and pointer); no other colour, no bold.
It speaks the desktop's voice (pf3, 10 Dec 2026): its titles, heads and values lower case (paired, found, adapter;
yes/no, on/off), its prompts short, and its keys one line as every text screen shows them (docs/design-system.md §7
Keys): a tile and its word, muted, three columns between, whole keys only, the arrows left out.
The release binary (lib/upstream.sh) is no longer installed. The tree: tools/bluetui-patch.sh.

HEAD
  git -C "$tree" add -N . >/dev/null
  git -C "$tree" diff --no-color
} >"$out.$$" && mv -f "$out.$$" "$out"
echo "bluetui-patch: $(grep -c '^diff ' "$out") files → src/bluetui/bluetui.patch"
