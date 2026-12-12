#!/usr/bin/env bash
# tools/iso-final.sh — the installer that ships, in one command: built from one commit, proven in a fresh VM, released.
#   bash tools/iso-final.sh COMMIT                 the build, the owner's whole path (tools/vm-iso-test.sh whole), the refusals,
#                                                  a second install over the finished disk, its snapshots on it (over)
#   bash tools/iso-final.sh --release COMMIT       after a green proof of that commit: the ISO + sha256 into ~/fedokawaii-installer-TAG/,
#                                                  its tag pushed, the GitHub release with the ISO and its sha256 on it (one file to download)
# It tags the commit vYYYY.MM.DD (its own date; a v… tag already on it is kept: v1.0) here before the build, for the toolkit in the ISO to know which release it is;
# the tag leaves this PC only with --release, because the update button adopts every v… tag it finds on GitHub. The tools run
# from a copy of the commit (bash reads a running script from disk), the ISO and the record go under ~/VM/iso/final/SHORT/.
# Exit: 0 green · 1 red (the record says where) · 2 misuse.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
release=0
if [[ ${1:-} == --release ]]; then release=1; shift; fi
commit=$(git -C "$repo" rev-parse --verify "${1:-}^{commit}" 2>/dev/null) || { sed -n '2,3p' "$0" >&2; exit 2; }
short=${commit:0:7}
dir=$HOME/VM/iso/final/$short
tag=$(git -C "$repo" describe --tags --exact-match --match 'v[0-9]*' "$commit" 2>/dev/null) ||   # (a release's own tag: v1.0)
  tag=v$(TZ=UTC git -C "$repo" log -1 --date=format-local:%Y.%m.%d --format=%cd "$commit")

if ((release)); then
  [[ -s $dir/green ]] || { echo "iso-final: no green proof of $short in $dir" >&2; exit 1; }
  iso=$(cat "$dir/green")
  # (S122.6, 13 Nov 2026: the ISO itself is on the release of the repository (MoeDia/FK1.0, public: gh repo view, 9 Dec 2026), one file to download; a copy
  # waits in one folder here too. GitHub: "Each file included in a release must be under 2 GiB" —
  # docs.github.com/en/repositories/releasing-projects-on-github/about-releases, read 13 Nov 2026)
  (($(stat -c %s "$iso") < 2147483648)) || { echo "iso-final: ${iso##*/} is 2 GiB or more: GitHub takes no release file that large — nothing pushed, nothing released" >&2; exit 1; }
  keep=$HOME/fedokawaii-installer-$tag
  mkdir -p "$keep" && cp --reflink=auto "$iso" "$iso.sha256" "$keep/" && (cd "$keep" && sha256sum --quiet -c "${iso##*/}.sha256") || exit 1
  git -C "$repo" push origin "refs/tags/$tag" || exit 1
  gh release create "$tag" "$iso" "$iso.sha256" --repo MoeDia/FK1.0 --title "FK ${tag#v}" \
    --notes "The installer, built from $short: README, Install from the ISO. Download ${iso##*/} below and write it to a USB stick. sha256: $(cut -d' ' -f1 "$iso.sha256"). Proven whole: $(sed -n 's/^.*GREEN: //p' "$dir/record" | tail -n1)" || exit 1
  echo "iso-final: the ISO is on the release $tag; $keep holds a copy and its sha256"
  exit 0
fi

mkdir -p "$dir"
exec > >(tee -a "$dir/record") 2>&1
say() { printf '%s %s\n' "$(date +%T)" "$*"; }
say "commit $commit, tag $tag"
[[ $(git -C "$repo" rev-parse -q --verify "refs/tags/$tag^{commit}") == "$commit" ]] || git -C "$repo" tag -f "$tag" "$commit" >/dev/null || exit 1
frozen=$dir/tools
rm -rf "$frozen"; mkdir -p "$frozen"
git -C "$repo" archive "$commit" tools art docs/known-messages.md configs/setup lib iso bin/kawa-carry fedokawaii.conf \
  configs/home/.config/fedokawaii/icons.sh configs/home/.config/fedokawaii/carry.list \
  configs/home/.config/fedokawaii/keytile.tsv configs/home/.local/lib/fedokawaii/keytile.py | tar -xf - -C "$frozen" || exit 1
FK_ISO_REPO=$repo nice -n 10 bash "$frozen/tools/build-iso.sh" --ref "$commit" --out "$dir" || { say "RED: the build"; exit 1; }
iso=$(compgen -G "$dir/FK-${tag#v}.iso" || compgen -G "$dir/fedokawaii-*-$short.iso") || { say "RED: no ISO in $dir"; exit 1; }
say "built: $(cat "$iso.sha256")"
vm=(bash "$frozen/tools/vm-iso-test.sh")
"${vm[@]}" carry-make "$dir/carry.qcow2" >/dev/null || { say "RED: the drive of test things"; exit 1; }
"${vm[@]}" whole r27-iso "$iso" "$dir/carry.qcow2"; rc=$?
cp -a "$HOME/VM/iso/vm/r27-iso/run" "$dir/run" 2>/dev/null
"${vm[@]}" stop r27-iso >/dev/null 2>&1
((rc == 0)) || { say "RED: the whole path, exit $rc: $dir/run/log"; exit 1; }
"${vm[@]}" matrix "$iso" "$dir/matrix" >/dev/null; n=$(grep -c '^green' "$dir/matrix/matrix.txt")
reds=$(grep -c '^RED' "$dir/matrix/matrix.txt")
((reds == 0)) || { say "RED: the refusals, $reds of them: $dir/matrix/matrix.txt"; exit 1; }
# (his PC, a second time over what is on it: years of snapshots, the power pulled, a slow line: the same disk)
FK_RESET_PHASE=2 FK_SLOW_BEFORE=2 "${vm[@]}" over r27-iso "$iso"; rc=$?
cp -a "$HOME/VM/iso/vm/r27-iso/run/log" "$dir/run/log-over" 2>/dev/null
"${vm[@]}" stop r27-iso >/dev/null 2>&1
((rc == 0)) || { say "RED: the install over a finished disk, exit $rc: $dir/run/log-over"; exit 1; }
printf '%s\n' "$iso" >"$dir/green"
say "GREEN: the whole path, $n refusals, the install over a finished disk, $(sed -n 's/^.*verify after the update: //p' "$dir/run/log" | tail -n1): $iso"
