#!/usr/bin/env bash
# ═════════════════════════════════════════════════════════════════════════════
#  setup.sh — the software half of Fedokawaii. Normally started from the menu:
#  sudo bash fedokawaii.sh    (or: sudo bash fedokawaii.sh setup | all)
#
#    sudo bash setup.sh            build (3 phases; resumes itself after each reboot)
#    sudo bash setup.sh --update   the season's update: fedokawaii.conf's system values again,
#                                  dnf upgrade (snapshotted), the desktop's own tools, verify
#    sudo bash setup.sh --upgrade [--now]   move to the next Fedora release, once it has settled
#    sudo bash setup.sh --repair   verify, fix what can be fixed (packages, services, session,
#                                  release tools, torrents, Prowlarr, theme), verify again
#    sudo bash setup.sh --after-dnf   after a dnf transaction (the guard's unit runs it): dwl
#                                  starts, rebuilt where a library changed, checked, told
#    sudo bash setup.sh --layout   the disk's flat layout: armed for the next start, or its old
#                                  copies removed once it is made (repair does it too)
#    sudo bash setup.sh --toolkit  from a working copy: it becomes the toolkit, your saved
#                                  settings merged in (fedokawaii.sh apply runs this, then theme)
#  (after setup, all of these run from the `fedokawaii` command / menu, Super+U)
#    sudo bash setup.sh --status   progress          --reset   forget progress
#    sudo bash setup.sh --no-reboot  run the current phase without rebooting
#    bash setup.sh --trial         the package steps only, inside the container trial's
#                                  container (tools/container-trial.sh) — refused elsewhere
#
#  Installs software only. Configs, colours and keybindings are theme.sh's job;
#  it runs near the end only when you chose "Both" (state file: with-theme).
#  Exit: 0 done (or rebooting to go on) · 1 stopped: the line above says why · 2 misuse ·
#        3 repair or update ran, and something still needs you
# ═════════════════════════════════════════════════════════════════════════════
set -Eeuo pipefail
IFS=$'\n\t'
export LC_ALL=C.UTF-8      # every tool's output in one language and format, whatever yours is
REPO_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
STATE_DIR=/var/lib/fedokawaii
LOG_FILE=/var/log/fedokawaii.log
RESUME_UNIT=fedokawaii-resume.service
TOOLKIT=/usr/local/lib/fedokawaii
MODE=build NO_REBOOT=0 UPGRADE_FLAG="" RESUMED=0 STARTED_FROM=""

# (the options first: --help needs neither sudo nor a valid fedokawaii.conf, and a mistyped
# option stops the run before anything is touched)
for a in "$@"; do
  case $a in
    --resume) RESUMED=1 ;;
    --update) MODE=update ;;  --repair) MODE=repair ;;  --status) MODE=status ;;  --reset) MODE=reset ;;
    --toolkit) MODE=toolkit ;;  --kernels) MODE=kernels ;;  --layout) MODE=layout ;;  --home-snapshots) MODE=home-snapshots ;;
    --upgrade) MODE=upgrade ;;  --now) UPGRADE_FLAG=--now ;;  --after-upgrade) MODE="after-upgrade" ;;
    --after-dnf) MODE="after-dnf" ;;  --update-resume) MODE=update-resume ;;  --boot-good) MODE=boot-good ;;
    --scrub-said) MODE=scrub-said ;;  --smart-said) MODE=smart-said ;;
    --trial) MODE=trial ;;     # (tools/container-trial.sh's, inside its container only)
    --no-reboot) NO_REBOOT=1 ;;
    -h|--help) sed -n '3,/^# ═/p' "$0" | sed '$d'; exit 0 ;;
    *) echo "unknown option: $a (sudo bash setup.sh --help lists them)" >&2; exit 2 ;;
  esac
done
[[ $EUID -eq 0 ]] || { echo "run with sudo: sudo bash fedokawaii.sh" >&2; exit 2; }
mkdir -p "$STATE_DIR"
# the log, root's alone (it records every command): past 8 MB the old one is kept as
# fedokawaii.log.1 and a new one begins — never more than two, so years of updates fit
if [[ -f $LOG_FILE && $(stat -c %s "$LOG_FILE" 2>/dev/null || echo 0) -gt 8388608 ]]; then mv -f "$LOG_FILE" "$LOG_FILE.1"; fi
touch "$LOG_FILE"; chmod 600 "$LOG_FILE"
source "$REPO_DIR/lib/common.sh"
source "$REPO_DIR/lib/manifest.sh"
source "$REPO_DIR/lib/upstream.sh"
source "$REPO_DIR/lib/hygiene.sh"
source "$REPO_DIR/lib/claude.sh"
source "$REPO_DIR/lib/hardware.sh"
source "$REPO_DIR/lib/net.sh"
source "$REPO_DIR/lib/guard.sh"
source "$REPO_DIR/lib/pace.sh"
source "$REPO_DIR/lib/update/update.sh"
source "$REPO_DIR/lib/update/fixer.sh"
source "$REPO_DIR/lib/update/move.sh"
source "$REPO_DIR/lib/asobi.sh"
load_conf "$REPO_DIR"

# The error report, on stderr. Inside a $(…), a <(…) or a pipeline (errtrace hands the trap
# down) it only ends that piece, silently: what a $(…) captures, or a <(…) feeds a loop, is
# then never the report itself — and the command that used it reports, here, with its line.
# (a command run or retry saw fail is named, not the helper's own return: failed_what)
# shellcheck disable=SC2154  # rc is assigned inside the trap string
trap 'rc=$?; ((BASH_SUBSHELL == 0)) || exit $rc; failed_what "${FUNCNAME[0]:-main}:$LINENO"
      _out "${C_RED}✘${C_RESET} line $LINENO${FUNCNAME[0]:+ in ${FUNCNAME[0]}(), called from line ${BASH_LINENO[-2]}}: ${FAILED_SHOW:0:160} (exit $rc)" >&2
      _out "  log: $LOG_FILE — fix the cause, then run the same command again (finished steps are skipped)" >&2; exit $rc' ERR
# Ctrl+C (130), or a stop from outside — a shutdown, systemctl stop (143): said as that, the
# status not 0 (the update's report takes this line as its reason). Only the install's own end
# — its reboot stops it once it is built — is no interruption
on_signal() {
  if [[ $MODE == build && $(head -n1 "${STATE_DIR:-/var/lib/fedokawaii}/phase" 2>/dev/null) == "done" ]]; then
    _out ""; _out "${C_OK:-}✔ Fedokawaii is built — reboot into the login screen: sudo systemctl reboot${C_RESET}"; exit 0
  fi
  _out ""; _out "${C_RED}✘${C_RESET} interrupted — $([[ $MODE == update ]] && echo "press update again (Super+U)" || echo "run the same command again") to continue"; exit "$1"
}
trap 'on_signal 130' INT
trap 'on_signal 143' TERM
if [[ $MODE == status ]]; then        # read-only, so it works while another run holds the lock
  # shellcheck disable=SC1091
  source /etc/os-release
  echo "phase $(cat "$STATE_DIR/phase" 2>/dev/null || echo 1) · user $(cat "$STATE_DIR/user" 2>/dev/null || echo '(not chosen yet)') · Fedora $VERSION_ID · theme $([[ -f $STATE_DIR/with-theme ]] && echo 'with setup' || echo separate)"
  find "$STATE_DIR" -name 'done.*' -printf '  ✔ %f\n' | sed 's/done\.//' | sort; exit 0
fi
if [[ $MODE == @(kernels|home-snapshots|update-resume) ]]; then     # (the boot's own runs: never wait — another run is on, so next start)
  exec 9<>"$STATE_DIR/lock"; flock -n 9 || exit 0; lock_hand_over
elif [[ $MODE == @(scrub-said|smart-said) ]]; then :                # (reads a status and leaves a notice: never in anyone's way)
elif [[ $MODE == @(after-dnf|boot-good) ]]; then   # (after a dnf run, a start marked good: waits for an update or repair to end first)
  exec 9<>"$STATE_DIR/lock"; flock 9; lock_hand_over
else take_lock "$STATE_DIR/lock"; fi
printf '%s\n' "$MODE" 2>/dev/null >"$STATE_DIR/lock" || true   # (which run holds it: the system menu marks its row — a full disk says so below)
make_tmp
# A run resumed after a reboot (fedokawaii-resume.service) that stops: nobody typed a command
# to "run again", and tty1, the service's own screen, has no login of its own until you
# switch away and back. So it ends by saying how to carry on (the reason is above it).
if ((RESUMED)); then
  resume_hint() {
    _out ""
    if [[ $(phase) == 'done' ]]; then    # (the final check: the build is in place)
      _out "${C_GOLD}  The desktop is installed, but its last steps found a problem (above).${C_RESET}"
      _out "${C_GOLD}  Restart the computer, log in, then run:  fedokawaii repair${C_RESET}"
      return 0
    fi
    _out "${C_GOLD}  Setup stopped — the reason is above. Once it is put right, carry on either way:${C_RESET}"
    _out "${C_GOLD}    · restart the computer: setup continues by itself${C_RESET}"
    _out "${C_GOLD}    · or press Alt+F2, log in, and run:  sudo bash $TOOLKIT/setup.sh${C_RESET}"
  }
  trap 'rc=$?; rm -rf "$KAWA_TMP"; [[ -n ${FOLLOWER:-} ]] && kill "$FOLLOWER" 2>/dev/null
        ((rc == 0)) || resume_hint; true' EXIT
fi

# shellcheck disable=SC1091
source /etc/os-release
FEDORA_VER=$VERSION_ID

if [[ -f $STATE_DIR/user ]]; then
  TARGET_USER=$(head -n1 "$STATE_DIR/user" | tr -d '[:space:]')
  # (the record of who the desktop is for: a user that is not there — the file damaged, the
  # user renamed — would make every step fail somewhere far from the cause)
  [[ -n $TARGET_USER && $TARGET_USER != root ]] && getent passwd "$TARGET_USER" >/dev/null \
    || die "$STATE_DIR/user names '$TARGET_USER', who is not a user of this machine — write the desktop user's name in it (or delete it: setup then takes USERNAME, or whoever ran sudo)"
else
  TARGET_USER=${USERNAME:-${SUDO_USER:-}}
  [[ -n $TARGET_USER && $TARGET_USER != root ]] || die "cannot tell who the desktop user is — run with sudo from your user, or set USERNAME"
fi
TARGET_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6)
TARGET_UID=$(id -u "$TARGET_USER"); TARGET_GID=$(id -g "$TARGET_USER")
export TARGET_USER TARGET_HOME TARGET_UID TARGET_GID

detect_gpu() {   # the GPU the desktop is built for: GPU in fedokawaii.conf, else the cards'
  # (lib/hardware.sh, hw_gpu: amd, intel — or nvidia, vm, none, which it is not built for)
  [[ $GPU != auto ]] && { echo "$GPU"; return; }
  hw_gpu
}
phase() {   # the phase setup is in: 1 when none is recorded (a line end from another editor is no matter)
  local p; p=$(head -n1 "$STATE_DIR/phase" 2>/dev/null | tr -d '[:space:]') || p=""
  echo "${p:-1}"
}
set_phase() { printf '%s\n' "$1" | write_file "$STATE_DIR/phase" 0644; }   # (whole or not at all)

# ── the toolkit: this repository, installed for good ──────────────────────────
# Root runs it, often with nobody watching (the resume after a reboot, every update), so
# never from your clone — anything running as you could change a script there: from a
# root-owned copy in /usr/local/lib/fedokawaii, made at the first reboot and used from then
# on by everything (the `fedokawaii` command, Super+U, setup's later phases). Your clone
# can go once setup is done. A newer clone, run once (sudo bash fedokawaii.sh update, or
# repair), replaces the copy — its fedokawaii.conf merged with your saved settings (conf_merge).
install_toolkit() {
  local sum b
  # (the folder this run was started from — your clone or download: once the run is through
  # it goes, as the very last thing; clone_done. A build records it for its later phases,
  # across the restarts; an update or a repair keeps it for this run alone. `--toolkit` —
  # what `fedokawaii apply` runs from your working copy — never: that folder is yours to keep)
  if [[ $REPO_DIR != "$TOOLKIT" && $REPO_DIR == "$TARGET_HOME"/?* ]]; then
    case $MODE in
      build)         [[ $(phase) == 'done' ]] || printf '%s\n' "$REPO_DIR" | write_file "$STATE_DIR/started-from" 0644 ;;
      update|repair) STARTED_FROM=$REPO_DIR ;;
    esac
  fi
  if [[ $REPO_DIR != "$TOOLKIT" ]]; then
    # (from now on the button leaves fedokawaii itself alone: lib/update/update.sh up_toolkit; a build and
    # the button's own move are not your copy)
    [[ $MODE == build || -n ${UP_TK:-} ]] || record toolkit-from-copy "$(date +%s)"
    # (a release's toolkit says which it is — RELEASE, the ISO writes it: the button then fetches only a newer one)
    if [[ -s $REPO_DIR/RELEASE ]]; then record toolkit-release "$(sed -n 1p "$REPO_DIR/RELEASE")"; fi
    toolkit_back
    rm -rf "$TOOLKIT.new" "$TOOLKIT.old"
    mkdir -p "${TOOLKIT%/*}"
    # copied inside a folder only root can enter, root's own from the first byte: nothing
    # running as you can reach the copy while it is made and checked
    mkdir -m 0700 "$TOOLKIT.new"
    mkdir "$TOOLKIT.new/t"
    copy_project "$REPO_DIR" "$TOOLKIT.new/t" || { rm -rf "$TOOLKIT.new"; die "the project folder could not be copied"; }
    # (the settings the copy was made with, kept by `fedokawaii copy` in its .git: read from
    # this copy of root's, never from your folder — conf_merge measures the copy against them)
    b=$TOOLKIT.new/t/.git/fedokawaii-conf-base
    if [[ -d $TOOLKIT.new/t/.git && ! -L $TOOLKIT.new/t/.git && -f $b && ! -L $b ]]; then
      cp -p -- "$b" "$TOOLKIT.new/conf-base"
    fi
    rm -rf "$TOOLKIT.new/t/.git"
    for b in "${ROUND_ONLY[@]}"; do rm -rf -- "${TOOLKIT:?}.new/t/$b"; done
    # (Python's byte-code caches, which a tool run in the copy leaves: no file of the project)
    find "$TOOLKIT.new/t" -name __pycache__ -type d -prune -exec rm -rf {} +
    chown -R root:root "$TOOLKIT.new/t"; chmod -R u=rwX,go=rX "$TOOLKIT.new/t"   # (no set-id bits)
    # plain files and folders only: a link would point root's toolkit at a file of yours. The
    # copy itself is checked, once made — the clone could have changed while it was read
    sum=$(find "$TOOLKIT.new/t" ! -type f ! -type d -print -quit)
    if [[ -n $sum ]]; then
      rm -rf "$TOOLKIT.new"
      die "the project folder holds a link or other special file (${sum#"$TOOLKIT.new/t/"}) — the toolkit is made only of plain files"
    fi
    cp -p "$TOOLKIT.new/t/fedokawaii.conf" "$TOOLKIT.new/copy.conf"   # (as this copy has it)
    conf_merge "$TOOLKIT.new/t/fedokawaii.conf"
    # (two renames, a moment apart: cut off between them, the old toolkit is still whole in
    # $TOOLKIT.old, and toolkit_back puts it back before anything else looks)
    if [[ -d $TOOLKIT ]]; then mv -T "$TOOLKIT" "$TOOLKIT.old"; fi
    mv -T "$TOOLKIT.new/t" "$TOOLKIT"
    write_file "$STATE_DIR/conf-from-copy.conf" 0644 <"$TOOLKIT.new/copy.conf"
    rm -rf "$TOOLKIT.new" "$TOOLKIT.old"
  fi
  install -m 0755 "$TOOLKIT/configs/setup/fedokawaii" /usr/local/bin/fedokawaii
  install -m 0755 "$TOOLKIT/configs/setup/fedokawaii-report" /usr/local/bin/fedokawaii-report
  restorecon -R "$TOOLKIT" /usr/local/bin/fedokawaii /usr/local/bin/fedokawaii-report 2>/dev/null || true
}

# toolkit_back — the toolkit, should a power cut have come between install_toolkit's two
# renames: its old copy, whole, put back (nothing deletes $TOOLKIT.old while it is the only one)
toolkit_back() {
  [[ ! -e $TOOLKIT && -d $TOOLKIT.old && ! -L $TOOLKIT.old ]] || return 0
  mv -T -- "$TOOLKIT.old" "$TOOLKIT" && log "the toolkit put back from $TOOLKIT.old (an update was cut off as it replaced it)"
}

# conf_merge NEW — fedokawaii.conf, key by key, for the toolkit about to be made from this copy
# (NEW is this copy's, and becomes the merge). What the menu's settings saved in the toolkit is
# kept, unless this copy changed that key since the toolkit was last made from a copy: then
# that edit is what you mean. With no earlier copy on record, the pins (DWL_*, TFC_*) are this
# copy's and every setting the toolkit's. A key new here comes from here. (By content, never
# by date: a fresh clone or download is always "newer".) A saved value replaced is logged,
# and the toolkit's file before is kept: /var/lib/fedokawaii/fedokawaii.conf.before.
conf_merge() {
  local new=$1 old=$TOOLKIT/fedokawaii.conf last line k v had=0 win s
  last=$(conf_base "$TOOLKIT.new/conf-base"); [[ -n $last ]] || last=$STATE_DIR/conf-from-copy.conf
  local -A tv=() tl=() lv=()
  local -a out=() taken=()
  [[ -f $old ]] || return 0
  while IFS= read -r line || [[ -n $line ]]; do
    if [[ $line =~ $CONF_RE ]]; then
      k=${BASH_REMATCH[1]}; tv[$k]=${BASH_REMATCH[3]}${BASH_REMATCH[4]}${BASH_REMATCH[5]}; tl[$k]=$line
    fi
  done <"$old"
  [[ -f $last ]] && had=1
  if ((had)); then
    while IFS= read -r line || [[ -n $line ]]; do
      if [[ $line =~ $CONF_RE ]]; then lv[${BASH_REMATCH[1]}]=${BASH_REMATCH[3]}${BASH_REMATCH[4]}${BASH_REMATCH[5]}; fi
    done <"$last"
  fi
  while IFS= read -r line || [[ -n $line ]]; do
    if [[ $line =~ $CONF_RE ]]; then
      k=${BASH_REMATCH[1]} v=${BASH_REMATCH[3]}${BASH_REMATCH[4]}${BASH_REMATCH[5]}
      [[ " ${CONF_RETIRED[*]} " == *" $k "* ]] && continue   # (a setting gone since: its line out)
      if [[ -v tv[$k] && ${tv[$k]} != "$v" ]]; then
        if ((had)) && [[ -v lv[$k] ]]; then
          if [[ ${lv[$k]} == "$v" ]]; then win=toolkit; else win=copy; fi
        elif [[ $k == DWL_* || $k == TFC_* || $k == MAKO_* || $k == FOOT_* ]]; then win=copy
        else win=toolkit; fi
        if [[ $win == toolkit ]]; then line=${tl[$k]}; else taken+=("$k=\"$v\" (was \"${tv[$k]}\")"); fi
      fi
    fi
    out+=("$line")
  done <"$new"
  printf '%s\n' "${out[@]}" >"$new"
  # a saved value this copy no longer accepts: that key is this copy's (each problem line
  # starts with its key's name); should anything still not pass, the whole file is
  local bad=() i
  mapfile -t bad < <(conf_problems "$new" | awk '{ print $1 }' | sort -u)
  if ((${#bad[@]})); then
    for k in "${bad[@]}"; do
      [[ $k =~ ^[A-Z_]+$ ]] || continue
      line=$(grep -m1 -E "^[[:space:]]*$k=" "$TOOLKIT.new/copy.conf") || continue
      for i in "${!out[@]}"; do if [[ ${out[i]} =~ ^[[:space:]]*$k= ]]; then out[i]=$line; fi; done
      taken+=("$k (the saved value no longer passes)")
    done
    printf '%s\n' "${out[@]}" >"$new"
    if [[ -n $(conf_problems "$new") ]]; then
      cp -p "$TOOLKIT.new/copy.conf" "$new"; taken=("every setting: the saved ones do not pass this copy's checks")
    fi
  fi
  if ((${#taken[@]})); then
    cp -p "$old" "$STATE_DIR/fedokawaii.conf.before"
    printf -v s '%s · ' "${taken[@]}"
    log "fedokawaii.conf, from this copy: ${s% · } — the toolkit's file before: $STATE_DIR/fedokawaii.conf.before"
  fi
}
# an update or repair run from a copy: the copy becomes the toolkit first, and the rest of
# the run is the toolkit's — its fedokawaii.conf (your saved settings with this copy's
# changes) and its files (verify.sh, theme.sh, the session launcher read them). A copy the
# toolkit refuses stops the run there, before anything is applied: never a run on the
# copy's settings, which would undo what you saved through the menu.
toolkit_first() {
  [[ $REPO_DIR != "$TOOLKIT" ]] || return 0
  install_toolkit
  settings_from_toolkit
}
settings_from_toolkit() {
  [[ $REPO_DIR != "$TOOLKIT" && -f $TOOLKIT/fedokawaii.conf ]] || return 0
  local bad
  bad=$(conf_problems "$TOOLKIT/fedokawaii.conf")
  [[ -z $bad ]] || die "the toolkit's fedokawaii.conf has problems — nothing applied: ${bad//$'\n'/ · }"
  read_conf "$TOOLKIT/fedokawaii.conf"
  REPO_DIR=$TOOLKIT
}

# ── resume across reboots: a one-shot unit takes tty1 and re-runs this script ──
install_resume_unit() {
  install_toolkit
  write_file "/etc/systemd/system/$RESUME_UNIT" <<EOF
[Unit]
Description=Fedokawaii setup — resume after reboot
After=network-online.target systemd-user-sessions.service
Wants=network-online.target
# (greetd too: enabled near the very end, it must not take tty1 from a run that resumes there)
Conflicts=getty@tty1.service kmsconvt@tty1.service greetd.service

[Service]
Type=oneshot
ExecStart=/usr/bin/bash $TOOLKIT/setup.sh --resume
StandardInput=tty-force
StandardOutput=tty
StandardError=tty
TTYPath=/dev/tty1
TTYReset=yes
TTYVHangup=yes
TimeoutStartSec=0
Environment=TERM=linux

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload; systemctl enable "$RESUME_UNIT" >/dev/null 2>&1
}
remove_resume_unit() {
  systemctl disable "$RESUME_UNIT" >/dev/null 2>&1 || true
  # (the run the unit started is this one, at a build's end: the unit is only switched off
  # here — taking its file away and reloading systemd stops the unit, this very run with it,
  # before its last check and the reboot into the login screen. The file goes at the end:
  # unit_file_out, right before that reboot)
  ((RESUMED)) && [[ -n ${INVOCATION_ID:-} ]] && return 0
  unit_file_out
}
unit_file_out() { rm -f "/etc/systemd/system/$RESUME_UNIT"; systemctl daemon-reload; }
reboot_to() {
  set_phase "$1"; install_resume_unit
  run_summary "phase $(( $1 - 1 )) of 3 done"
  (( NO_REBOOT )) && { log "reboot when ready — phase $1 starts by itself"; exit 0; }
  hdr "rebooting in 10 s → phase $1 continues on this screen"; sleep 10; systemctl reboot; exit 0
}
# wait_for_network — the network, given time to come up: minutes for a run the resume unit
# started at boot (Wi-Fi and DHCP may still be on their way), half a minute for one you typed
# (it is either there or not). A wait, said once — no "attempt" lines: nothing failed
online() { curl -sS -o /dev/null --proto '=https' --max-time 8 https://mirrors.fedoraproject.org/ 2>/dev/null; }
online_rc() { online; NET_RC=$?; return "$NET_RC"; }   # (…its last answer kept: NET_RC)
wait_for_network() {
  local secs=30 rc=0 was t0=$SECONDS; ((RESUMED)) && secs=150
  online && return 0
  log "waiting for the network (at most $secs s)"
  if WAIT_STEP=5 wait_until "$secs" online_rc; then log "the network is up (after $(took "$t0"))"; return 0; fi
  rc=$NET_RC
  if ((rc == 60)); then
    # the network answers, but every certificate is refused (curl's 60): a clock years off —
    # the RTC left on local time by Windows, or its battery flat — fails every https download
    # the same way, and "no network" would send you to the wrong place. chrony is asked to
    # set it from the network now, then one more try; failing that, the clock is named
    was=$(date '+%F %H:%M')
    # (makestep acts on a measurement chrony already has; waitsync gives it up to 20 s for a
    # first one; then once more, should its own stepping allowance be used up)
    chronyc -a makestep >/dev/null 2>&1 || true
    chronyc waitsync 4 0 0 5 >/dev/null 2>&1 || true
    chronyc -a makestep >/dev/null 2>&1 || true
    if online; then log "the clock was wrong ($was) — set from the network: $(date '+%F %H:%M')"; return 0; fi
    die "online, but every site's certificate is refused: the clock is probably wrong ($was) — set it (sudo timedatectl set-time 'YYYY-MM-DD HH:MM'; timedatectl shows it), then run it again"
  fi
  die "no network — connect to one (nmtui), then run it again"
}

# contained FN [ARG…] — run FN in a subshell with errexit really on, so a failure ends FN
# alone (the line that failed is reported); its status lands in CONTAINED_RC, and contained
# itself returns 0 — a halt inside ends the run. (`set +e; ( set -e; FN ); set -e` is not
# enough: with errtrace, the subshell's failure also sets off this script's ERR trap, which
# ends the whole run.)
CONTAINED_RC=0
contained() {
  local saved; saved=$(trap -p ERR)
  trap - ERR; set +e
  # shellcheck disable=SC2154  # rc is assigned inside the trap string
  # shellcheck disable=SC2034  # lvl is read inside the trap string
  ( set -e; lvl=$BASH_SUBSHELL       # (deeper: a $(…) or <(…) inside FN — it just ends, as above)
    # (a function that returned its own failure has said why: no "return 1" line after it —
    # but a command run or retry saw fail is named)
    trap 'rc=$?; ((BASH_SUBSHELL == lvl)) || exit $rc; failed_what "${FUNCNAME[0]:-main}:$LINENO"
          [[ $FAILED_SHOW == return* ]] && exit $rc
          _out "${C_RED}✘${C_RESET} line $LINENO${FUNCNAME[0]:+ in ${FUNCNAME[0]}()}: ${FAILED_SHOW:0:160} (exit $rc)" >&2; exit $rc' ERR
    "$@" )
  CONTAINED_RC=$?
  set -e; eval "$saved"
  pass_halt
  return 0
}

# ═════════════════════════════════════════════════════════════════════════════
#  PHASE 1 — readiness, package manager, boot policy, update, base, trim
# ═════════════════════════════════════════════════════════════════════════════
s_ready() {
  bash "$REPO_DIR/check.sh" || die "this machine is not ready — see the ✘ items above (log: /var/log/fedokawaii-check.log)"
  printf '%s\n' "$TARGET_USER" | write_file "$STATE_DIR/user" 0644
}

s_baseline() {          # what the installer + you put there, so verify.sh can spot extras later
  dnf repoquery --userinstalled --qf '%{name}\n' | sort -u | write_file "$STATE_DIR/baseline-userinstalled" 0644
  log "$(wc -l <"$STATE_DIR/baseline-userinstalled") packages were user-installed before setup"
}

s_dnf() {
  write_file /etc/dnf/libdnf5.conf.d/90-fedokawaii.conf <<EOF
# Fedokawaii — only values that differ from Fedora's defaults (guide: "DNF's settings on this desktop")
[main]
max_parallel_downloads=$DNF_PARALLEL
fastestmirror=True
minrate=5k
timeout=20
installonly_limit=2
defaultyes=True
# never as a weak dependency: Node 22 (neovim recommends tree-sitter-cli, which recommends
# "nodejs": Fedora's selector package, which owns /usr/bin/node as nodejs24-bin does and would
# stop the media step). One Node.js: the manifest's 24.
# Nor PackageKit, the background updater of software centres (forbidden: dnf only), which
# PackageKit-Qt6, a library some Qt programs link, recommends. Nor what LibreOffice recommends
# beyond Writer, Calc and Impress: Java (for its database and old macros — some 200 MB) and
# its offline help (F1 opens the same help online, in Firefox). Nor p11-kit-server (flatpak
# recommends it; FORBIDDEN_PKGS: the fresh-install run c0e had verify red on it)
exclude_from_weak=nodejs,nodejs22*,PackageKit,java-*-openjdk-headless,libreoffice-help-*,p11-kit-server
EOF
  local k want v dump; dump=$(dnf --dump-main-config 2>/dev/null) || dump=""
  # checked, and reported — never a reason to stop: a later dnf may print a value its own way
  # (minrate is shown in bytes: 5k = 5120 — low enough for a slow phone tether, a stalled
  # mirror still dropped after timeout=20 s; a list may be shown with a space after each
  # comma: spaces are no difference)
  for k in "max_parallel_downloads:$DNF_PARALLEL" fastestmirror:1 minrate:5120 timeout:20 installonly_limit:2 defaultyes:1 \
           'exclude_from_weak:nodejs,nodejs22*,PackageKit,java-*-openjdk-headless,libreoffice-help-*,p11-kit-server'; do
    want=${k#*:}; v=$(sed -n "s/^${k%%:*} *= *//p" <<<"$dump"); v=${v// /}
    [[ $v == "$want" || ( $want == 1 && $v == [Tt]rue ) || ( $want == 5120 && $v == 5[kK] ) ]] \
      || log "dnf shows ${k%%:*}='$v' where the drop-in sets $want — /etc/dnf/dnf.conf may override it"
  done
  # (no protected list of our own: dnf also refuses a protected package's replacement — a
  # sudo-rs, a retired greetd — and would then hold every later update back for good. The
  # manifest's packages are marked as yours instead, so dnf's clean-up never takes them.)
  # package metadata is fetched when you update (`dnf upgrade --refresh`), not every hour or
  # so in the background by dnf's makecache timer: no downloads and no work between updates
  # Masked, not disabled: a mask holds through dnf updates and whatever a preset says, where a
  # `disable` lasts only until the next one; `systemctl unmask` undoes it. Both are
  # masked whether installed yet or not: on a minimal install the timer arrives with a later
  # package (the first verify found it running), and a mask made ahead holds it from the start
  local u
  for u in dnf5-makecache.timer dnf-makecache.timer; do
    [[ $(systemctl is-enabled "$u" 2>/dev/null) == masked ]] && continue
    run systemctl mask "$u"
    if systemctl is-active --quiet "$u"; then run systemctl stop "$u"; fi
  done
  # nor does anything else update by itself (dnf-automatic, fwupd's refresh, podman's image
  # update): Super+U's "Update everything" is the one way, once in three months
  for u in "${NO_AUTO_TIMERS[@]}"; do
    [[ $(systemctl is-enabled "$u" 2>/dev/null) == masked ]] && continue
    run systemctl mask "$u"
    if systemctl is-active --quiet "$u"; then run systemctl stop "$u"; fi
  done
  # no mDNS responder either: nothing here resolves or announces .local names
  for u in "${NO_MDNS_UNITS[@]}"; do
    [[ $(systemctl is-enabled "$u" 2>/dev/null) == masked ]] && continue
    run systemctl mask "$u"
    if systemctl is-active --quiet "$u"; then run systemctl stop "$u"; fi
  done
  return 0
}

# other_os → the other systems this machine starts (Windows Boot Manager…), one per line: what
# os-prober finds, as GRUB's menu does (Fedora keeps it on). Recorded for verify.
other_os() {
  command -v os-prober >/dev/null || return 0
  os-prober 2>/dev/null | cut -d: -f2 | grep . | sort -u || true
}
s_boot() {
  # Hidden menu at every start (menu_auto_hide=2, Fedora's 12_menu_auto_hide): =1 would show it
  # after any start that did not reach two minutes of desktop — a quick restart, a shutdown from
  # the login screen — which is the menu-with-countdown seen on a fresh boot. Shift, Esc or F8
  # shows it. The timer marks a boot successful — two minutes
  # after the desktop starts it (autostart.sh), never at boot: with linger your own systemd
  # starts at boot, desktop or not, so Fedora's every-session timer would count any boot
  # that got that far, one whose desktop never came up as well. Once the
  # theme is applied, BOOT_MENU_SECONDS decides instead (theme.sh shows the themed menu).
  # Beside another system (dual boot) it stays shown, as Fedora's installer leaves it: a
  # hidden menu would look as if that system were gone.
  local others; others=$(other_os)
  if [[ -n $others ]]; then
    printf '%s\n' "$others" | write_file "$STATE_DIR/other-os" 0644
    log "this machine also starts $(paste -sd, - <<<"$others" | sed 's/,/, /g') — the boot menu stays shown"
    run grub2-editenv - unset menu_auto_hide
  elif [[ -f $TARGET_HOME/.local/state/fedokawaii/theme-applied ]] && ((BOOT_MENU_SECONDS > 0)); then
    rm -f "$STATE_DIR/other-os"
    log "boot menu: left to the theme (shown for $BOOT_MENU_SECONDS s)"
  else
    rm -f "$STATE_DIR/other-os"
    run grub2-editenv - set menu_auto_hide=2
  fi
  run systemctl --global disable grub-boot-success.timer
  s_kernels
}

# ── one kernel ────────────────────────────────────────────────────────────────
# One kernel at rest: the newest. dnf keeps two while an update installs one (installonly_limit=2,
# its minimum; the one running is never taken), and the one before goes once the newest has
# proven itself: it is the one running and — for the run at boot — this start has reached the
# desktop for two minutes (grubenv's boot_success: GRUB clears it at every start, the
# desktop's grub-boot-success timer sets it). Until then the one before stays in the boot menu
# as the way back. Update and repair ask the same of the start they run in: repair is what the
# rescue screen sends you to when the desktop does not start, and then the kernel before is the
# one that works. Setup alone (the installer's kernel, before any desktop) needs only the first.
KERNEL_PKGS=(kernel kernel-core kernel-modules kernel-modules-core kernel-modules-extra kernel-devel kernel-devel-matched)
old_kernels_out() {   # old_kernels_out [desktop]
  local now v n vers=() pk=()
  now=$(uname -r)
  mapfile -t vers < <(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core 2>/dev/null | grep -v 'not installed' | sort -V)
  ((${#vers[@]} > 1)) || return 0
  if [[ ${vers[-1]} != "$now" ]]; then
    log "kernel ${vers[-1]} is installed and waits for a restart — $now stays until it runs"; return 0
  fi
  if [[ ${1:-} == desktop ]] && ! grep -qx boot_success=1 < <(grub2-editenv - list 2>/dev/null); then
    log "this start has not reached the desktop for two minutes — the kernel before $now stays as the way back"; return 0
  fi
  # (a kernel still on trial — its probation not closed: GRUB may yet need the one before)
  if awk '$2 != "-" { f = 1 } END { exit !f }' "$UPD/probation" 2>/dev/null; then
    log "a kernel is still on trial (the update's probation) — the one before $now stays"; return 0
  fi
  for v in "${vers[@]:0:${#vers[@]}-1}"; do
    for n in "${KERNEL_PKGS[@]}"; do rpm -q "$n-$v" >/dev/null 2>&1 && pk+=("$n-$v"); done
  done
  ((${#pk[@]})) || return 0
  log "one kernel: $now stays, the one before it goes — ${pk[*]}"
  # (no repository needed to remove: none is asked, so it works offline too)
  run dnf -y --disable-repo='*' remove "${pk[@]}"
}
# on_the_system — this start is the system itself: / is the root subvolume as fstab mounts it, not
# a snapshot started from the boot menu (there the real /boot is mounted, but the kernels' modules
# are the snapshot's: the kernel rules below would take the system's own kernels out of /boot)
on_the_system() {
  local t; t=$(findmnt --fstab -no OPTIONS / 2>/dev/null | tr ',' '\n' | sed -n 's/^subvol=\/\{0,1\}//p' | sed -n 1p)
  [[ $(findmnt -no FSTYPE / 2>/dev/null) == btrfs && $(findmnt -no FSROOT / 2>/dev/null) == "/${t:-root}" ]] \
    && ! grep -qw 'systemd.volatile=overlay' /proc/cmdline
}
# kernel_match — the running kernel has no modules in this system (a restore cut in the instant
# between its exchange and the new default): the newest kernel that has them, whole in /boot, is
# made the default, and the next start uses it
kernel_match() {
  local m v
  [[ -d /usr/lib/modules/$(uname -r) ]] && return 0
  v=$(for m in /usr/lib/modules/*/vmlinuz; do
        m=${m%/vmlinuz}; m=${m##*/}
        if [[ -f /boot/vmlinuz-$m && -s /boot/initramfs-$m.img ]] && compgen -G "/boot/loader/entries/*-$m.conf" >/dev/null; then echo "$m"; fi
      done | sort -V | tail -n1)
  if [[ -z $v ]]; then log "kernel $(uname -r) has no modules in this system, and no kernel that has is whole in /boot"
  elif grubby --set-default "/boot/vmlinuz-$v" >/dev/null 2>&1; then
    log "kernel $(uname -r) has no modules in this system — $v is the default again (from the next start)"
    as_user notify-send -a upkeep -u critical -- upkeep "restart when you can: this start used a kernel the system has no modules for — the right one ($v) is the default again" 2>/dev/null || true
  else log "kernel $(uname -r) has no modules in this system, and $v could not be made the default (grubby)"; fi
}
# orphan_kernels_out [desktop] — kernels in /boot this system has no modules for (a restore leaves
# them: the restored rpm database never had them, so dnf cannot take them) go, by kernel-install —
# once this start has reached the desktop (kawa-snap restore keeps them until then: design §3.1)
orphan_kernels_out() {
  local e v now
  now=$(uname -r)
  if [[ ${1:-} == desktop ]] && ! grep -qx boot_success=1 < <(grub2-editenv - list 2>/dev/null); then return 0; fi
  for e in /boot/loader/entries/*.conf; do
    [[ -f $e ]] || continue
    v=$(sed -n 's/^version[[:space:]]\{1,\}//p;T;q' "$e")   # (the first version line: sed stops there, no pipe)
    [[ -n $v && $v != *rescue* && $v != "$now" && ! -d /usr/lib/modules/$v ]] || continue
    log "kernel $v has no modules in this system (left by a restore) — out of /boot"
    kernel-install remove "$v" >/dev/null 2>&1 || log "kernel-install could not remove kernel $v — the boot menu still lists it"
  done
}
one_kernel() { s_kernels; old_kernels_out; }   # (setup: the installer's kernel, once the newest runs)
# s_kernels — the rule at every start: a quarter of an hour in, the boot's own run
s_kernels() {
  write_file /etc/systemd/system/fedokawaii-kernels.service <<UNIT
# installed by setup.sh — one kernel: the ones before the newest go once it has reached the
# desktop (handbook §29.5)
[Unit]
Description=Fedokawaii: one kernel — the one before the newest removed once the newest has proven itself
# (never in a snapshot started from the boot menu: its modules are not the system's)
ConditionKernelCommandLine=!systemd.volatile

[Service]
Type=oneshot
ExecStart=/usr/bin/bash $TOOLKIT/setup.sh --kernels
Nice=19
UNIT
  write_file /etc/systemd/system/fedokawaii-kernels.timer <<'UNIT'
# installed by setup.sh — a quarter of an hour after every start (the desktop marks a good
# start after two minutes)
[Unit]
Description=Fedokawaii: one kernel, checked after every start

[Timer]
OnBootSec=15min

[Install]
WantedBy=timers.target
UNIT
  # /boot's and the ESP's drivers loaded in the boot image itself: a start whose kernel has no
  # modules in the system (kernel_match's case) still mounts /boot, so it can be put right — the
  # images there are made again once, when this is new (a kernel installed later has it anyway)
  local dc=/etc/dracut.conf.d/fedokawaii.conf
  if ! grep -qx 'force_drivers+=" xfs vfat "' "$dc" 2>/dev/null; then
    write_file "$dc" <<'CONF'
# installed by setup.sh — /boot (XFS) and the ESP (FAT) mountable by every boot image, even under
# a kernel whose modules the system lacks (a cut restore: kawa-snap, setup.sh kernel_match)
force_drivers+=" xfs vfat "
CONF
    run dracut -f --regenerate-all || log "dracut could not make the boot images again — the next kernel's has /boot's drivers"
    sync -f /boot 2>/dev/null || true   # (on disk at once: they are the only way to start)
  fi
  systemctl daemon-reload
  systemctl is-enabled --quiet fedokawaii-kernels.timer || systemctl enable fedokawaii-kernels.timer
}

s_update() { wait_for_network; tidy_after_cut; dnf_do upgrade --refresh; }   # (a mirror's bad minute: tried again)

s_base() {
  dnf_install "${PKG_BASE[@]}"
  timedatectl set-timezone "$TIMEZONE"; timedatectl set-ntp true
  # a name of the machine's own: without one, NetworkManager takes whatever the network hands
  # out, and a browser running when it changes refuses its next window ("profile in use on
  # another computer" — the profile lock records the name). The installer's name is kept.
  local h; h=$(hostnamectl --static 2>/dev/null) || h=""
  if [[ -z $h || $h == localhost || $h == localhost.localdomain ]]; then
    # (a nicety, never a reason to stop: hostnamed may not answer on a damaged system)
    if hostnamectl set-hostname fedokawaii; then log "the machine's name: fedokawaii (none was set)"
    else log "could not name the machine (hostnamectl) — name it later: sudo hostnamectl set-hostname NAME"; fi
  fi
}

s_trim() {              # one editor (neovim), no rescue kernel image
  local p rm=() others
  for p in "${PKG_REMOVE[@]}"; do pkg_installed "$p" && rm+=("$p"); done
  if ((${#rm[@]})); then
    others=$(dnf -q repoquery --installed --whatrequires="$(IFS=,; echo "${rm[*]}")" --qf '%{name}\n' \
             | grep -vxF -f <(printf '%s\n' "${PKG_REMOVE[@]}") || true)
    [[ -z $others ]] || die "removing $(IFS=' '; echo "${rm[*]}") would take these with it: $others"
    run dnf -y remove "${rm[@]}"
  fi
  editor_policy
}

# ── a quiet boot ──────────────────────────────────────────────────────────────
# From the power button to the login screen nothing but the splash and then the login — and
# from the desktop back to the login screen at a logout. Two parts:
# · the boot's own arguments on every entry (BOOT_ARGS, lib/common.sh): rhgb — the splash
#   (the installer adds it with quiet, but not on every install: a text-mode one leaves them
#   out); quiet loglevel=3 rd.udev.log_level=3 — the kernel's and the initramfs' messages only
#   when critical; systemd.show_status=false — no status lines ("[FAILED] …") over the
#   console; vt.global_cursor_default=0 — no cursor blinking on it; and
#   systemd.tty.term.console=dumb: systemd 257 and later asks the console for its size as
#   PID 1 starts, and waits for the answer; with Plymouth holding the screen it sometimes
#   never comes, and about one boot in ten stops on a black screen at "Starting Switch Root"
#   until a key is pressed (systemd mends it in 261). A dumb console TERM makes systemd skip
#   the question: nothing visible changes, and the login consoles set their own TERM (linux).
# · why the console matters at all: greetd switches tty1 to text and clears it before every
#   login screen and every session (its design: text programs may run there), so for a moment
#   — after the splash at boot, after the desktop at logout — the screen shows tty1 itself.
#   Blank (nothing is written there: the greeter's command keeps its output off it) and with
#   no cursor, that moment is a plain ground like the frames either side of it (the theme's
#   console palette makes the console's black sumi ink).
# The cursor the boot hides comes back for a login on a text console (Ctrl+Alt+F2…, the
# rescue shell): /etc/profile.d/fedokawaii-console.sh. The messages all stay in the journal
# (journalctl -b), and Esc during the splash shows the start-up as text.
s_quiet_boot() {
  console_boot_arg
  write_file /etc/profile.d/fedokawaii-console.sh <<'EOF'
# /etc/profile.d/fedokawaii-console.sh — installed by setup.sh. The boot hides the text
# consoles' cursor (vt.global_cursor_default=0: none blinks on tty1, the console the login
# screen shares); a login on a text console (Ctrl+Alt+F2…, the rescue shell) shows it again
[ "$TERM" = linux ] && [ -t 1 ] && printf '\033[?25h'
EOF
}
console_boot_arg() {   # each on every boot entry (only one an entry lacks: grubby is not run for nothing)
  local a want
  a=$(grubby --info=ALL 2>/dev/null | grep '^args=') || a=""
  for want in "${BOOT_ARGS[@]}"; do
    [[ -n $a ]] && ! grep -vqE -- "[\" ]$want([\" ]|\$)" <<<"$a" && continue
    run grubby --update-kernel=ALL --args="$want"
  done
  # (and an argument gone since — lib/common.sh, BOOT_ARGS_GONE — off every entry: only when
  # one still has it)
  for want in "${BOOT_ARGS_GONE[@]}"; do
    grep -qE -- "[\" ]$want([\" ]|\$)" <<<"$a" || continue
    run grubby --update-kernel=ALL --remove-args="$want"
  done
}
# kernel_images — every kernel at rest has its boot image (/boot/initramfs-VERSION.img). dracut
# makes it from a scriptlet of the kernel's package, and a scriptlet that fails does not fail
# dnf: the update ends well, and the new entry does not boot (the kernel before it still does,
# from the menu). Made again here; verify names any still missing
kernel_images() {
  local v rc=0
  for v in $(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core 2>/dev/null | grep -v 'not installed'); do
    # (no kernel file either: /boot is not where it should be — nothing is written into a stand-in)
    [[ -s /boot/vmlinuz-$v ]] || { log "no /boot/vmlinuz-$v — is /boot mounted? (findmnt /boot) nothing made"; rc=1; continue; }
    [[ -s /boot/initramfs-$v.img ]] && continue
    log "kernel $v has no boot image (initramfs) — dracut makes it now"
    run dracut -f --kver "$v" || { log "dracut could not make the boot image for $v — that kernel would not start (the one before it still does); sudo dracut -f --kver $v shows why"; rc=1; }
  done
  return "$rc"
}
editor_policy() {       # neovim is the editor (EDITOR, VISUAL, vi); no rescue kernel image
  rm -f /boot/vmlinuz-0-rescue-* /boot/initramfs-0-rescue-* /boot/loader/entries/*-0-rescue*.conf
  write_file /etc/profile.d/editor.sh <<'EOF'
export EDITOR=nvim
export VISUAL=nvim
EOF
  # vi is a two-line script that runs nvim — never a link to it: dracut puts vi into every
  # boot image (its rescue shell's editor) and follows a link to the program itself, then
  # fails on nvim's Lua libraries ("could not locate dependency …/lpeg.so"): no boot image
  # for a new kernel, and none with the splash. A script brings only itself and /bin/sh
  write_file /usr/local/bin/vi 0755 <<'EOF'
#!/bin/sh
exec nvim "$@"
EOF
}

s_tuning() {   # an always-plugged desktop: the CPU at full speed, Wi-Fi and Bluetooth never napping
  local new=0
  cmp -s "$REPO_DIR/configs/setup/tuned.conf" /etc/tuned/profiles/fedokawaii/tuned.conf || new=1
  install -D -m 0644 "$REPO_DIR/configs/setup/tuned.conf" /etc/tuned/profiles/fedokawaii/tuned.conf
  systemctl enable --now tuned.service
  # (applied when it is new or another is active — not again on every run)
  if ((new)) || [[ $(tuned-adm active 2>/dev/null) != *": fedokawaii" ]]; then run tuned-adm profile fedokawaii; fi
  [[ $(tuned-adm active 2>/dev/null) == *fedokawaii* ]] \
    || log "tuned does not show the fedokawaii profile yet (tuned-adm active) — verify checks it; update and repair apply it again"
  write_file /etc/NetworkManager/conf.d/90-fedokawaii.conf <<'EOF'
# Fedokawaii — Wi-Fi power saving off (2 = disable): a desktop is always plugged in, and a
# radio that naps between packets adds lag to games, calls and screen sharing
[connection]
wifi.powersave = 2
EOF
  nmcli general reload conf >/dev/null 2>&1 || true
  # zram, the swap in compressed memory: half the RAM (16 GB at most) and zstd — about 3:1,
  # where Fedora's default (8 GB, lzo-rle) keeps less in the same room. From the next start
  write_file /etc/systemd/zram-generator.conf <<'EOF'
# Fedokawaii — swap in compressed memory: half the RAM (16 GB at most), zstd (from the next start)
[zram0]
zram-size = min(ram / 2, 16384)
compression-algorithm = zstd
EOF
  write_file /etc/modprobe.d/fedokawaii-btusb.conf <<'EOF'
# Fedokawaii — Bluetooth power saving off: a controller on a USB Bluetooth dongle lags or
# drops when the dongle sleeps between packets, and a desktop has no battery to save.
# Read when btusb loads: from the next start
options btusb enable_autosuspend=0
EOF
  # no Wi-Fi radio, no cfg80211: NetworkManager asks the kernel for the nl80211 netlink family,
  # which loads cfg80211 (1.7 MB) and makes it look for regulatory.db, a file only a Wi-Fi
  # machine has (wireless-regdb). A radio's own driver still loads cfg80211 as its dependency
  write_file /etc/modprobe.d/fedokawaii-nl80211.conf <<'EOF'
# Fedokawaii — a netlink request for nl80211 no longer loads cfg80211 by itself (no Wi-Fi
# radio means no regulatory.db to find); a Wi-Fi driver loads it as its dependency
install net-pf-16-proto-16-family-nl80211 /bin/true
EOF
  # the sound card's codec never napping: Fedora's kernel lets it power down after a second
  # of silence (power_save=1), and it clicks in the speakers as it wakes — at every volume
  # change, every notice. Off when the driver loads, and off now (no restart needed)
  write_file /etc/modprobe.d/fedokawaii-audio.conf <<'EOF'
# Fedokawaii — the sound card's codec never powers down between sounds: waking, it clicks in
# the speakers (a desktop has no battery to save). Read when snd_hda_intel loads
options snd_hda_intel power_save=0
EOF
  if [[ -w /sys/module/snd_hda_intel/parameters/power_save ]]; then
    echo 0 >/sys/module/snd_hda_intel/parameters/power_save || true
  fi
  # sleep is suspend alone — never hibernation (memory written to disk), nor its mixes: a
  # desktop that sleeps only when asked, with its swap in compressed memory (zram), has no use
  # for them, and a hibernation that cannot resume loses the session
  write_file /etc/systemd/sleep.conf.d/90-fedokawaii.conf <<'EOF'
# Fedokawaii — suspend only: no hibernation, hybrid sleep or suspend-then-hibernate
[Sleep]
AllowHibernation=no
AllowHybridSleep=no
AllowSuspendThenHibernate=no
EOF
  # every sleep is locked first: a keyboard's Sleep key is dwl's (kawa-power sleep: the lock,
  # then the sleep), not logind's, which would sleep first and lock as it wakes; any other
  # sleep waits for the lock (swayidle's before-sleep: kawa-lock waits up to 10 s).
  # (Some keyboards' Sleep key sends KEY_SUSPEND, which logind takes for the hibernate key:
  # that one is dwl's too.)
  write_file /etc/systemd/logind.conf.d/90-fedokawaii.conf <<'EOF'
# Fedokawaii — the Sleep key is the desktop's (locked, then asleep), whichever key code it
# sends (KEY_SLEEP: logind's suspend key; KEY_SUSPEND: its hibernate key); a sleep from
# elsewhere waits for the lock. Read by systemd-logind when it starts: from the next start
[Login]
HandleSuspendKey=ignore
HandleSuspendKeyLongPress=ignore
HandleHibernateKey=ignore
HandleHibernateKeyLongPress=ignore
InhibitDelayMaxSec=25
EOF
}

# trial_leftovers_out — what an older `fedokawaii trial` left in your home besides its results
# (~/fedokawaii-trial.txt, the file you hand on, stays): its lock and its folder of logs — the
# trial keeps both out of the home now, and removes them as it ends. Removed as you
trial_leftovers_out() {
  local f gone=()
  for f in "$TARGET_HOME/fedokawaii-trial.lock" "$TARGET_HOME/fedokawaii-trial.d"; do
    [[ -e $f || -L $f ]] || continue
    as_user rm -rf --one-file-system -- "$f" && gone+=("${f/#$TARGET_HOME/\~}")
  done
  ((${#gone[@]} == 0)) || log "the container trial's old leftovers removed: $(IFS=' '; echo "${gone[*]}") (its results, ~/fedokawaii-trial.txt, stay)"
  return 0
}

# The project's earlier name was Scriptorium. What an install under that name put on the
# system is taken out, so none of it runs beside this one: its kernel-prune timer and resume
# service, its dnf hooks (a second snapshot per transaction), its dconf defaults (another
# GTK theme and a close button in every title bar). Its greeter goes once the login points
# at kawa-greet. Only those exact paths; nothing in your home (README lists those).
retire_old_name() {
  local u f found=0
  trial_leftovers_out
  for u in scrip-kernel-prune.timer scrip-kernel-prune.service scriptorium-resume.service; do
    [[ -e /etc/systemd/system/$u ]] || continue
    found=1; systemctl disable --now "$u" >/dev/null 2>&1 || true; rm -f "/etc/systemd/system/$u"
  done
  for f in /etc/dnf/libdnf5.conf.d/90-scriptorium.conf \
           /etc/dnf/libdnf5-plugins/actions.d/scriptorium-snapper.actions \
           /etc/dconf/db/local.d/00-scriptorium /usr/local/sbin/scrip-kernel-prune /usr/local/sbin/scrip-snap; do
    [[ -e $f ]] || continue
    found=1; rm -f "$f"
  done
  # its records and logs (kawa-tidy takes what it left in your home)
  for f in /var/lib/scriptorium /var/log/scriptorium*.log; do
    [[ -e $f ]] || continue
    found=1; rm -rf -- "$f"
  done
  if [[ -e /usr/local/bin/scrip-greeter ]] && ! grep -qs scrip-greeter /etc/greetd/config.toml; then
    found=1; rm -f /usr/local/bin/scrip-greeter
  fi
  ((found)) || return 0
  systemctl daemon-reload
  command -v dconf >/dev/null && dconf update
  log "Scriptorium (this project's old name): its system files are out — kawa-tidy takes what it left in your home"
}

phase1() {
  retire_old_name
  step "1.0 readiness check"                       s_ready
  step "1.1 record user-installed packages"        s_baseline
  step "1.2 dnf5 tuning"                           s_dnf
  step "1.3 boot menu"                              s_boot
  step "1.4 full system update"                    s_update
  step "1.5 base packages"                         s_base
  step "1.5b performance: tuned profile, Wi-Fi"      s_tuning
  step "1.6 remove nano, vim, rescue kernel"       s_trim
  step "1.6b a quiet boot: kernel arguments, blank console" s_quiet_boot
  step "1.7 inbound SSH ($SSH_SERVER)"               s_ssh
  step "1.7b the firewall, the kernel's network settings, names over TLS" s_network
  reboot_to 2
}

# ═════════════════════════════════════════════════════════════════════════════
#  PHASE 2 — repositories, GPU drivers, media (drivers before their consumers)
# ═════════════════════════════════════════════════════════════════════════════
# ── what waits for a repository to catch up with this Fedora ──────────────────
# RPM Fusion builds its freeworld drivers and libheif-freeworld for one exact version of the
# Fedora package they go with (their specs: mesa-filesystem = VERSION, libheif = VERSION):
# for a few days around a release, or a Mesa update, one is ahead of the other and dnf cannot
# install them. A COPR may have no build for a new release yet. Neither stops setup: the rest
# is installed, what waits is recorded (lib/manifest.sh, waiting), said once, and verify warns
# while it waits; update and repair try again and clear the record. Any other failure stops.
wait_add() { { waiting "$1"; echo "$2"; } | grep . | sort -u | write_file "$STATE_DIR/pending-$1" 0644; }
wait_del() {
  local rest; rest=$(waiting "$1" | grep -vxF -- "$2" || true)
  if [[ -n $rest ]]; then printf '%s\n' "$rest" | write_file "$STATE_DIR/pending-$1" 0644; else rm -f "$STATE_DIR/pending-$1"; fi
}
rf_base() {   # rf_base PKG → the Fedora package RPM Fusion's PKG is made for, version for version
  case ${1%.i686} in libheif-freeworld) echo libheif ;; mesa-*-freeworld) echo mesa-filesystem ;; esac
}
# rf_behind PKG — 0 when RPM Fusion's newest PKG is made for another version of its Fedora
# package than the newest Fedora has: the two out of step. 1 otherwise — the versions agree, or
# the repositories could not be asked (a failure is then something else)
rf_behind() {
  local base want have
  base=$(rf_base "$1"); [[ -n $base ]] || return 1
  want=$(dnf -q repoquery --latest-limit=1 --qf '%{version}\n' "${1%.i686}" 2>/dev/null | sed -n 1p) || return 1
  have=$(dnf -q repoquery --latest-limit=1 --qf '%{version}\n' "$base" 2>/dev/null | sed -n 1p) || return 1
  [[ -n $want && -n $have && $want != "$have" ]]
}
RF_SAID=""
rf_said() {   # rf_said PKG — why it waits, in plain words with both versions, once a run for each
  local base want have
  [[ " $RF_SAID " == *" ${1%.i686} "* ]] && return 0
  RF_SAID+=" ${1%.i686}"
  base=$(rf_base "$1")
  want=$(dnf -q repoquery --latest-limit=1 --qf '%{version}\n' "${1%.i686}" 2>/dev/null | sed -n 1p)
  have=$(dnf -q repoquery --latest-limit=1 --qf '%{version}\n' "$base" 2>/dev/null | sed -n 1p)
  log "${1%.i686} ${want:-?} from RPM Fusion is made for $base ${want:-?}; Fedora has $base ${have:-?} — it installs itself with the update or repair after Fedora's $base reaches ${want:-it} (Fedora's own $base works meanwhile)"
}
# rf_pair PKG — RPM Fusion's PKG made for a NEWER Fedora package than Fedora's stable updates
# have (RPM Fusion builds against the version in Fedora's testing updates, days before it
# reaches everyone): that one package, at exactly that version, taken from testing — for each
# architecture installed — and then PKG. Nothing else comes from testing. 0 done · 1 not
# possible (testing does not have that version: RPM Fusion is behind, or ahead of testing too)
rf_pair() {
  local p=${1%.i686} base want have test a mine pkgs=()
  base=$(rf_base "$p"); [[ -n $base ]] || return 1
  want=$(dnf -q repoquery --latest-limit=1 --qf '%{version}\n' "$p" 2>/dev/null | sed -n 1p)
  have=$(dnf -q repoquery --latest-limit=1 --qf '%{version}\n' "$base" 2>/dev/null | sed -n 1p)
  [[ -n $want && -n $have && $want != "$have" ]] || return 1
  [[ $(printf '%s\n%s\n' "$have" "$want" | sort -V | tail -n1) == "$want" ]] || return 1   # (RPM Fusion behind: wait)
  test=$(dnf -q repoquery --enablerepo=updates-testing --latest-limit=1 --qf '%{version}\n' "$base-$want" 2>/dev/null | sed -n 1p)
  [[ $test == "$want" ]] || return 1
  for a in x86_64 i686; do rpm -q "$base.$a" >/dev/null 2>&1 && pkgs+=("$base-$want.$a"); done
  ((${#pkgs[@]})) || pkgs=("$base-$want.x86_64")
  log "$p $want needs $base $want; Fedora's stable updates have $have — $base $want taken from Fedora's testing updates (that package only), then $p"
  # (named on dnf's line, Fedora's package would become yours; it stays what it was — needed
  # by something — so verify never takes it for something you added)
  mine=$(dnf repoquery --userinstalled --qf '%{name}\n' 2>/dev/null | grep -cx "$base" || true)
  run dnf -y install --enablerepo=updates-testing "${pkgs[@]}" || return 1
  if ((mine == 0)); then run dnf -y mark dependency "$base" || true; fi
  dnf_install "$1"
}
# rf_get PKG [DNF ARG…] — RPM Fusion's PKG: 0 installed (paired with Fedora's package from its
# testing updates when RPM Fusion is a step ahead: rf_pair) · 2 out of step with Fedora,
# recorded to wait · 1 any other failure
rf_get() {
  local p=$1; shift
  # (out of step asked first: an install that cannot work is never tried — nor said as failed)
  if rf_behind "$p"; then
    if rf_pair "$p"; then wait_del rpmfusion "$p"; return 0; fi
    wait_add rpmfusion "$p"; rf_said "$p"; return 2
  fi
  dnf_install "$@" "$p" || return 1
  wait_del rpmfusion "$p"
}
rf_need() {   # rf_need PKG [DNF ARG…] — rf_get, where any failure but waiting stops the run
  local rc=0; rf_get "$@" || rc=$?
  ((rc != 1)) || die "could not install $1 (the lines above say why)"
}
# copr_on OWNER/PROJECT — the COPR enabled: 0 · 2 no build for this Fedora yet (dnf: "Chroot not
# found"), recorded to wait — its packages are left out, said once · 1 any other failure. COPR's
# server has its slow minutes: a failure a new try can mend (the network, a timeout) is tried
# again, three times in all
copr_on() {
  local out rc i why
  for ((i = 1; ; i++)); do
    rc=0; out=$(run dnf -y copr enable "$1") || rc=$?
    printf '%s\n' "$out"
    if ((rc == 0)); then wait_del copr "$1"; return 0; fi
    if grep -qi 'Chroot not found in the given Copr project' <<<"$out"; then
      wait_add copr "$1"
      log "the COPR $1 has no build for Fedora $FEDORA_VER yet — $(copr_pkgs "$1" | tr '\n' ' ')left out until it has; update or repair adds it then"
      return 2
    fi
    why=$(dnf_why "$out")
    { ((i < 3)) && [[ $why == @(net|other) ]]; } || return 1
    log "dnf attempt $i/3 failed ($why) — again in $((15 * i))s"; sleep $((15 * i))
  done
}
# copr_all — every COPR of the manifest enabled, or recorded as waiting for a build: 0, else 1.
# Update and repair ask it too: a COPR whose enable was lost (or one added to the manifest after
# setup ran) is enabled again, never its packages called "not in this Fedora" (grub-btrfs was)
copr_all() {
  local c r rc=0 on
  on=$(repos_enabled) || return 1
  for c in "${COPRS[@]}"; do
    grep -qxF "copr:copr.fedorainfracloud.org:${c/\//:}" <<<"$on" && continue
    grep -qxF -- "$c" < <(waiting copr) && continue
    r=0; copr_on "$c" || r=$?
    ((r != 1)) || { log "could not enable the COPR $c (the lines above say why)"; rc=1; }
  done
  return "$rc"
}
not_waiting() {   # not_waiting PKG… → those not waiting for a repository, one per line
  local w; w=$(waiting_pkgs | grep . || true)
  if [[ -z $w ]]; then printf '%s\n' "$@"; else printf '%s\n' "$@" | grep -vxF -f <(printf '%s\n' "$w") || true; fi
}
# waiting_retry — what waits, tried again (by update and repair, in manifest_sync): what is in
# leaves the record. RPM Fusion's is tried only once the versions agree
waiting_retry() {
  local c p r rc=0
  while IFS= read -r c; do
    [[ -n $c ]] || continue
    r=0; copr_on "$c" || r=$?
    if ((r == 0)); then log "the COPR $c has a build for Fedora $FEDORA_VER now — enabled"; elif ((r == 1)); then rc=1; fi
  done < <(waiting copr)
  while IFS= read -r p; do
    [[ -n $p ]] || continue
    # (no longer wanted: another GPU now, the 32-bit ones host Steam took, or RPM Fusion's
    # Vulkan driver, which Fedora's replaced — vulkan_fedora)
    if [[ ( $p == mesa-* && $(cat "$STATE_DIR/gpu" 2>/dev/null) != amd ) || $p == *.i686 \
          || $p == mesa-vulkan-drivers-freeworld* ]]; then
      wait_del rpmfusion "$p"; continue
    fi
    r=0; rf_get "$p" || r=$?
    if ((r == 0)); then log "$p from RPM Fusion: in now"; elif ((r == 1)); then rc=1; fi
  done < <(waiting rpmfusion)
  return "$rc"
}

# rpmfusion_release — RPM Fusion's two release packages for this Fedora (they set up its
# repositories and their signing keys), each fetched and checked first, then both installed
# from the files. From RPM Fusion's own server; should it not answer, through RPM Fusion's
# mirror list — mirrors.rpmfusion.org sends a download to a mirror picked by place, and one dead
# mirror (ftp.cc.uoc.gr: dnf's every try timed out on it) once stopped setup there, so it is the
# second source, never the only one. Each must be an RPM signed with RPM Fusion's key
# (rpmfusion_signed): a Wi-Fi sign-in page, or a mirror's file that is not RPM Fusion's own, is
# refused. dnf checks the signature again as it installs (localpkg_gpgcheck): nothing is
# installed unchecked, and dnf has no "skipped OpenPGP checks" to say. The repositories they set
# up go through the mirror list (with dnf's own failover) from then on
RPMFUSION_SOURCES=(https://download1.rpmfusion.org https://mirrors.rpmfusion.org)
is_rpm() { [[ $(head -c4 -- "$1" 2>/dev/null | od -An -tx1 | tr -d ' \n') == edabeedb ]]; }   # (an RPM's lead)
rpmfusion_release() {
  local r s f files=()
  for r in free nonfree; do
    pkg_installed "rpmfusion-$r-release" && continue
    f=$KAWA_TMP/rpmfusion-$r-release-$FEDORA_VER.noarch.rpm
    for s in "${RPMFUSION_SOURCES[@]}"; do
      if "${CURL[@]}" -o "$f" "$s/$r/fedora/rpmfusion-$r-release-$FEDORA_VER.noarch.rpm" && is_rpm "$f" \
         && rpmfusion_signed "$f" "$r" "$s"; then break; fi
      rm -f -- "$f"
      log "RPM Fusion's $r release package did not come from ${s#https://}$([[ $s != "${RPMFUSION_SOURCES[-1]}" ]] && echo ' — the next source')"
    done
    [[ -s $f ]] || return 1
    files+=("$f")
  done
  ((${#files[@]} == 0)) || dnf_install --setopt=localpkg_gpgcheck=1 "${files[@]}"
}
# rpmfusion_signed FILE free|nonfree SOURCE — FILE is signed with RPM Fusion's key: the one key
# file the package carries for it (a single key, its fingerprint the one lib/manifest.sh pins)
# imported into rpm's keyring — where dnf would put it at RPM Fusion's first install anyway —
# and the package's own signature checked by rpm against it. A key other than the pinned one is
# taken only from RPM Fusion's own server, and said (RPM Fusion making a new key one day:
# the documented way of setting it up trusts that server so); never from a mirror
rpmfusion_signed() {
  local f=$1 r=$2 src=$3 d k n fpr want out
  want=RPMFUSION_${r^^}_FPR; want=${!want}
  d=$(mktemp -d "$KAWA_TMP/rpmfusion-key.XXXXXX") || return 1
  rpm2archive - <"$f" 2>/dev/null | tar -xzf - -C "$d" --no-same-owner 2>/dev/null || true
  for k in "$d"/usr/share/pki/rpm-gpg/RPM-GPG-KEY-rpmfusion-"$r"-*; do
    [[ -f $k && ! -L $k ]] || continue
    n=$(gpg --show-keys --with-colons "$k" 2>/dev/null | grep -c '^pub:') || n=0
    fpr=$(gpg --show-keys --with-colons "$k" 2>/dev/null | awk -F: '/^pub:/ { w = 1; next } w && /^fpr:/ { print $10; exit }') || fpr=""
    ((n == 1)) && [[ -n $fpr ]] || continue
    if [[ $fpr != "$want" ]]; then
      [[ $src == "${RPMFUSION_SOURCES[0]}" ]] || continue
      log "RPM Fusion's $r packages are signed with a key this toolkit does not pin yet ($fpr, not $want) — taken from RPM Fusion's own server"
    fi
    rpm --import "$k" || break
    out=$(rpmkeys -K "$f" 2>&1) || true
    rm -rf -- "$d"
    if [[ $out == *"signatures OK"* ]]; then return 0; fi
    log "RPM Fusion's $r release package from ${src#https://} does not carry RPM Fusion's signature: ${out:-rpm could not check it}"
    return 1
  done
  rm -rf -- "$d"
  log "RPM Fusion's $r release package from ${src#https://} carries no key of RPM Fusion's that could check it"
  return 1
}

s_repos() {
  wait_for_network
  local r repos c
  rpmfusion_release || die "RPM Fusion's release packages for Fedora $FEDORA_VER could not be fetched (the lines above say why) — run setup again once download1.rpmfusion.org answers (it carries on here)"

  rm -f /etc/yum.repos.d/brave-browser.repo         # (an earlier setup's browser)

  # Claude Code: official signed repo. The key file must hold exactly one key, the one the
  # docs name (a second key appended to it would otherwise be trusted too); it is kept
  # locally, so dnf never fetches a key again, and the repo may only provide claude-code.
  if [[ ! -f /etc/yum.repos.d/claude-code.repo ]]; then
    local key=$KAWA_TMP/claude-code.asc keys pins
    retry 3 10 "${CURL[@]}" -o "$key" "$CLAUDE_KEY_URL"
    # (a file that is no key at all — a Wi-Fi sign-in page — holds 0 keys: said below)
    keys=$(gpg --show-keys --with-colons "$key" 2>/dev/null | grep -c '^pub:' || true)
    pins=$(gpg --show-keys --with-colons "$key" 2>/dev/null \
             | awk -F: '/^pub:/ { want = 1; next } want && /^fpr:/ { print $10; want = 0 }') || pins=""
    [[ $keys == 1 && $pins == "$CLAUDE_KEY_FPR" ]] \
      || die "Claude Code signing key: expected only $CLAUDE_KEY_FPR, the file holds $keys key(s): ${pins//$'\n'/ }"
    install -D -m 0644 "$key" /etc/pki/rpm-gpg/RPM-GPG-KEY-claude-code
    rpm --import /etc/pki/rpm-gpg/RPM-GPG-KEY-claude-code
    write_file /etc/yum.repos.d/claude-code.repo <<EOF
[claude-code]
name=Claude Code
baseurl=$CLAUDE_REPO_BASEURL
enabled=1
gpgcheck=1
gpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-claude-code
includepkgs=claude-code
EOF
  fi
  copr_all || die "a COPR could not be enabled (the lines above say why)"
  # (RPM Fusion's builds now match the base libraries)
  dnf_do upgrade --refresh || die "the update with the new repositories did not go through (the lines above say why) — run setup again (it carries on here)"
  repos=$(repos_enabled) || die "dnf could not list its repositories"
  for r in rpmfusion-free rpmfusion-nonfree claude-code; do
    grep -qx "$r" <<<"$repos" || die "repository $r is not enabled"
  done
}

# vulkan_fedora — RPM Fusion's Vulkan driver (an earlier setup's), 64- and 32-bit, swapped for
# Fedora's own: the two conflict, so each is one dnf swap (lib/manifest.sh says why Fedora's)
vulkan_fedora() {
  local p
  for p in mesa-vulkan-drivers-freeworld mesa-vulkan-drivers-freeworld.i686; do
    wait_del rpmfusion "$p"
    pkg_installed "$p" || continue
    dnf_do swap --allowerasing "$p" "mesa-vulkan-drivers${p#mesa-vulkan-drivers-freeworld}" || return 1
  done
}

# (AMDGPU_ARG, the kernel argument LACT needs: lib/common.sh)
amd_arg_everywhere() {   # every boot entry carries it
  local a; a=$(grubby --info=ALL 2>/dev/null | grep '^args=') || return 1
  ! grep -vqF -- "$AMDGPU_ARG" <<<"$a"
}
s_gpu() {
  local gpu; gpu=$(detect_gpu); echo "$gpu" | write_file "$STATE_DIR/gpu" 0644
  [[ $gpu == amd || $gpu == intel ]] \
    || die "no AMD or Intel GPU found (the cards are: $gpu) — the desktop is built on their open drivers; a card the kernel does not drive yet: set GPU= in fedokawaii.conf"
  log "GPU: $gpu"
  vulkan_fedora || die "could not put Fedora's Vulkan driver in place of RPM Fusion's (the lines above say why)"
  dnf_install "${PKG_GPU_COMMON[@]}"
  if [[ $gpu == amd ]]; then
    # RPM Fusion's freeworld drivers (H.264 and HEVC) wait while they are out of step with
    # Fedora's Mesa (rf_get): Fedora's own work meanwhile, and update or repair swaps them in.
    # VA: Fedora's VA drivers live inside mesa-dri-drivers, and RPM Fusion's build installs beside
    # it. Never --allowerasing for it: a conflict must stop the run, not take mesa-dri-drivers —
    # and the desktop — with it
    rf_need mesa-va-drivers-freeworld
    # (Vulkan: Fedora's own, in PKG_GPU_COMMON above — lib/manifest.sh says why)
    # (and LACT, from its COPR — left out while that has no build for this Fedora: s_repos)
    local amd_pkgs; mapfile -t amd_pkgs < <(not_waiting "${PKG_GPU_amd[@]}")
    dnf_install "${amd_pkgs[@]}"
    if pkg_installed lact; then systemctl enable lactd.service; fi
    run grubby --update-kernel=ALL --args="$AMDGPU_ARG"
  else
    dnf_install --allowerasing "${PKG_GPU_intel[@]}"
  fi
}

# s_hardware — what this machine's own hardware needs (lib/hardware.sh: the firmware the
# kernel did not find, the CPU's microcode, Wi-Fi's parts, the sound DSP's firmware),
# installed and recorded as part of the manifest; then the device firmware updates fwupd
# knows of, listed (never applied: fwupdmgr update is yours to run)
s_hardware() {
  local want=() need=() p rc=0 fw
  mapfile -t want < <(hw_wanted | grep . | sort -u)
  for p in "${want[@]}"; do pkg_installed "$p" || need+=("$p"); done
  if ((${#need[@]})); then
    log "this machine needs: $(IFS=' '; echo "${need[*]}")"
    # (each one a repository has — hw_wanted asks them — so a failure is the network's or a
    # mirror's: tried again as every install is)
    dnf_install "${need[@]}" || rc=1
  fi
  { cat "$STATE_DIR/hardware-pkgs" 2>/dev/null; for p in "${want[@]}"; do pkg_installed "$p" && echo "$p"; done; } \
    | grep . | sort -u | write_file "$STATE_DIR/hardware-pkgs" 0644 || true
  for p in "${need[@]}"; do pkg_installed "$p" || { log "$p could not be installed — repair tries again"; rc=1; }; done
  # new microcode is loaded early, from the initramfs: made again now, not at the next kernel
  for p in "${need[@]}"; do
    if [[ $p == microcode_ctl || $p == amd-ucode-firmware ]] && pkg_installed "$p"; then
      log "the CPU's microcode: the boot images made again, so the next start loads it early"
      run dracut -f --regenerate-all || rc=1; break
    fi
  done
  # NetworkManager's Wi-Fi part, new: NetworkManager takes up its plugins only as it starts —
  # restarted now (if it runs), so the radio is managed before verify looks; the connection
  # it drops meanwhile is waited for
  for p in "${need[@]}"; do
    if [[ $p == NetworkManager-wifi ]] && pkg_installed "$p"; then
      log "NetworkManager's Wi-Fi part is in: NetworkManager restarted, so it manages the radio now"
      run systemctl try-restart NetworkManager.service || rc=1
      wait_for_network; break
    fi
  done
  # a device driver missing altogether is a kernel matter: said, so it is known
  while IFS= read -r p; do [[ -n $p ]] && log "no driver holds this device: $p (lspci -nnk names it)"; done < <(hw_driverless)
  if command -v fwupdmgr >/dev/null; then
    # (never a question waiting on a screen nobody sees — its output goes to the log — and never
    # more than two minutes: the LVFS slow or down is no reason for an update to stand still)
    fwupdmgr() { timeout 120 command fwupdmgr --assume-yes "$@" </dev/null; }
    fwupdmgr refresh >>"$LOG_FILE" 2>&1 || true     # (2: already fresh — fine)
    fw=$(hw_fw_updates)
    unset -f fwupdmgr
    printf '%s\n' "$fw" | grep . | write_file "$STATE_DIR/fw-updates" 0644 || : >"$STATE_DIR/fw-updates"
    [[ -z $fw ]] || log "firmware updates for this machine's devices: $(tr '\n' ';' <<<"$fw") — fwupdmgr update applies them, when you choose"
  fi
  return "$rc"
}

# (in setup, a driver package that will not install yet never stops the build: the desktop
# comes up without it, and update and repair try again)
s_hardware_setup() { s_hardware || log "some of this machine's drivers or firmware are not in yet — update and repair try again"; }

s_media() {
  # full ffmpeg first, so mpv & co. link against it instead of pulling ffmpeg-free
  if pkg_installed ffmpeg-free; then dnf_do swap ffmpeg-free ffmpeg --allowerasing
  else dnf_install --allowerasing ffmpeg; fi
  local media; mapfile -t media < <(printf '%s\n' "${PKG_MEDIA[@]}" | grep -vx libheif-freeworld)
  dnf_install "${media[@]}"
  # HEVC for HEIF photos: RPM Fusion's, made for one exact libheif — it waits like the drivers
  rf_need libheif-freeworld
  local e enc
  enc=$(ffmpeg -hide_banner -encoders 2>/dev/null) \
    || die "ffmpeg does not start (ffmpeg -version says why) — when RPM Fusion's build is behind one of Fedora's libraries, run setup again in a day or two"
  for e in libx264 libx265 libsvtav1 libaom-av1; do grep -qw "$e" <<<"$enc" || die "ffmpeg lacks encoder $e"; done
}

phase2() {
  wait_for_network; tidy_after_cut
  step "2.1 repositories (RPM Fusion, Claude Code, COPR)" s_repos
  step "2.2 GPU drivers + amdgpu kernel argument"                s_gpu
  step "2.2b this machine's drivers and firmware"                s_hardware_setup
  step "2.3 ffmpeg (RPM Fusion) + media tools"                   s_media
  reboot_to 3
}

# ═════════════════════════════════════════════════════════════════════════════
#  PHASE 3 — compositor, session, desktop, apps, upstream tools, gate, finish
# ═════════════════════════════════════════════════════════════════════════════
s_build() {
  dnf_install "${PKG_BUILD[@]}"
  # dwl's own copy of wlroots (lib/common.sh: wlr_keep), kept for good from here on
  wlr_keep || die "wlroots $DWL_WLROOTS is not in this Fedora (it has $(wlr_has)) — install Fedora $FEDORA_RELEASE, which ships it"
  ok "wlroots $DWL_WLROOTS kept for dwl: $(wlr_home)"
}

# dwl_keep_yours SRC — before dwl's folder is put back to the pin, your own work in it is set
# aside, never thrown away: a HEAD of yours as a branch, edits beyond src/dwl/dwl.patch and
# new files as a stash (cd ~/.local/src/dwl; git branch · git stash list). The patch's own
# changes are told apart by their lines.
dwl_keep_yours() {
  local src=$1 head stamp mine patch
  [[ -d $src/.git ]] || return 0
  stamp=$(date +%Y%m%d-%H%M%S)
  head=$(as_user git -C "$src" rev-parse HEAD 2>/dev/null) || return 0
  # (upstream's own commits — a fresh clone stands on its newest — are not yours)
  if [[ $head != "$DWL_COMMIT" && -z $(as_user git -C "$src" branch -r --contains HEAD 2>/dev/null) ]]; then
    as_user git -C "$src" branch -f "before-fedokawaii-$stamp" HEAD
    log "dwl: your HEAD ${head:0:12} kept as the branch before-fedokawaii-$stamp (~/.local/src/dwl)"
  fi
  [[ -n $(as_user git -C "$src" status --porcelain 2>/dev/null) ]] || return 0
  mine=$(as_user git -C "$src" diff HEAD | grep -E '^[-+]' | grep -vE '^(\+\+\+|---) ' | LC_ALL=C sort | sha256sum) || mine=""
  patch=$(grep -E '^[-+]' "$REPO_DIR/src/dwl/dwl.patch" | grep -vE '^(\+\+\+|---) ' | LC_ALL=C sort | sha256sum)
  if [[ $mine != "$patch" || -n $(as_user git -C "$src" ls-files --others --exclude-standard 2>/dev/null) ]]; then
    as_user git -C "$src" -c user.name=fedokawaii -c user.email=fedokawaii@localhost \
      stash push --quiet --include-untracked -m "before fedokawaii $stamp"   # (a stash needs a name)
    log "dwl: your changes in ~/.local/src/dwl kept as a stash (git stash list there)"
  fi
}
# checkout_sound SRC — a source folder whose .git is no repository (a clone a stopped run cut
# off in its first moment, a home put back from a backup that left .git out) would fail
# every later fetch, for good, with a message about the network: it is moved aside, said,
# and the line after clones afresh. (One git can still read is left alone, whatever its state:
# fetch and checkout put it right.)
checkout_sound() {
  local src=$1 aside
  [[ -d $src/.git ]] || return 0
  as_user git -C "$src" rev-parse --git-dir >/dev/null 2>&1 && return 0
  aside="$src.damaged-$(date +%Y%m%d-%H%M%S)"
  as_user mv -- "$src" "$aside" || die "${src/#$TARGET_HOME/\~}/.git is no git repository (a clone a stopped run cut off?) — move the folder away, then run again"
  log "${src/#$TARGET_HOME/\~}/.git was no git repository (a clone a stopped run cut off?) — moved to ${aside/#$TARGET_HOME/\~}; cloning again"
}
s_dwl() {
  local src=$TARGET_HOME/.local/src/dwl
  as_user mkdir -p "$TARGET_HOME/.local/src"
  checkout_sound "$src"
  # (Codeberg has its slow minutes: a transfer slower than 1 KB/s for a minute is given up
  # and tried again — a stalled connection would otherwise hold the clone for ever)
  local slow=(-c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60)
  [[ -d $src/.git ]] || retry 3 10 as_user git "${slow[@]}" clone --quiet https://codeberg.org/dwl/dwl.git "$src"
  retry 3 10 as_user git -C "$src" "${slow[@]}" fetch --quiet --tags --force \
    || die "could not fetch dwl from codeberg.org — try again in a while (reachable, and still refused: the checkout may be damaged — move ${src/#$TARGET_HOME/\~} away, then run again)"
  [[ $(as_user git -C "$src" rev-parse "$DWL_TAG^{commit}") == "$DWL_COMMIT" ]] \
    || die "dwl tag $DWL_TAG does not point at the pinned commit $DWL_COMMIT — refusing to build"
  dwl_keep_yours "$src"
  as_user git -C "$src" checkout --quiet --force "$DWL_COMMIT"
  as_user git -C "$src" clean -fdxq -e config.h
  # src/dwl/dwl.patch: keybindings read the first layout (us), so Super+Q etc. keep working
  # while Arabic is active; gappx pixels of gap between tiled windows; full window
  # borders, on one window at a time; floating windows open centred; a click outside a
  # menu closes it; a monitor plugged in later is set up again (kawa-display --hotplug);
  # a new mode on one monitor leaves the others side by side; the active keyboard layout
  # is printed for the bar; on SIGUSR1 (kawa-theme, when the theme
  # switches) the borders take the theme's colours and the pointers are loaded again.
  # git apply refuses (and setup stops) if upstream ever changes the lines it touches.
  # (the patch is fed on stdin, so the repo may live where the user cannot read it)
  as_user git -C "$src" apply --check - <"$REPO_DIR/src/dwl/dwl.patch" \
    || die "src/dwl/dwl.patch no longer applies to $DWL_COMMIT — review before building"
  as_user git -C "$src" apply - <"$REPO_DIR/src/dwl/dwl.patch"
  # upstream defaults until theme.sh installs src/dwl/config.h; both define what the patch adds
  [[ -f $src/config.h ]] || as_user cp "$src/config.def.h" "$src/config.h"
  if ! { grep -q '^static const unsigned int gappx' "$src/config.h" && grep -q 'bordercolor\[3\]\[4\]' "$src/config.h"; }; then
    die "$src/config.h predates src/dwl/dwl.patch (gaps, frames) — run Theme, or delete it to start from upstream defaults"
  fi
  local args; mapfile -t args < <(dwl_make_args)
  # built by you from clean (make does not see a changed WLR_LIBS); installed by root as a
  # copy of the one file (take_built): root runs nothing in your folders
  as_user make -C "$src" clean >>"$LOG_FILE" 2>&1
  as_user make -C "$src" -j"$(nproc)" "${args[@]}" >>"$LOG_FILE" 2>&1
  take_built "$src/dwl" /usr/local/bin/dwl 0755 || die "dwl was not built (see $LOG_FILE)"
  rm -f /usr/local/bin/dwl.prev                           # (the build before it, an earlier version kept: one dwl)
  [[ $(as_user /usr/local/bin/dwl -v 2>&1) == *"${DWL_TAG#v}"* ]] || die "installed dwl is not $DWL_TAG"
  grep -q libxcb <<<"$(as_user ldd /usr/local/bin/dwl)" || die "dwl was built without XWayland"
  grep -qF "$(wlr_home)/lib/libwlroots" <<<"$(as_user ldd /usr/local/bin/dwl)" || die "dwl is not linked to its own wlroots"
}

install_start_dwl() {   # the session launcher, with the keyboard from fedokawaii.conf
  install_home_env      # (it reads /etc/profile.d/fedokawaii-home.sh)
  local t; t=$(mktemp)
  sed "s|@KB_LAYOUTS@|$KB_LAYOUTS|; s|@KB_TOGGLE@|$KB_TOGGLE|" "$REPO_DIR/configs/setup/start-dwl" >"$t"
  install -m 0755 "$t" /usr/local/bin/start-dwl; rm -f "$t"
}

s_session() {
  dnf_install "${PKG_SESSION[@]}"
  # (a power cut inside the transaction leaves greetd-selinux installed with its %post, the module load, undone)
  grep -qw greetd <<<"$(semodule -l)" || { log "greetd SELinux module not loaded — greetd-selinux reinstalled to load it"; dnf reinstall -y greetd-selinux; }
  grep -qw greetd <<<"$(semodule -l)" || die "greetd SELinux module not loaded"
  id greetd >/dev/null 2>&1 || die "greetd user missing"
  install_start_dwl
  greetd_config
  # greetd is enabled only in the last step, after verify.sh has passed
}
# lock_pam — the lock screen's password check: a wrong password said in about 0.3 s, not 2
# (configs/setup/gtklock.pam). The file is gtklock's own, not a config file to rpm: an update of
# gtklock writes its version back — the update and the after-dnf follow-up call this again
lock_pam() { cmp -s "$REPO_DIR/configs/setup/gtklock.pam" /etc/pam.d/gtklock || install -m 0644 "$REPO_DIR/configs/setup/gtklock.pam" /etc/pam.d/gtklock; }
greetd_config() {   # the login: the greeter, its look, and greetd pointed at our own file of it
  local t d
  install -m 0755 "$REPO_DIR/configs/setup/kawa-greet" "$REPO_DIR/bin/kawa-sun" /usr/local/bin/
  rm -f /usr/local/bin/kawa-greeter                      # (the text login before it)
  # its look, both themes (the greeter's own user reads them): the lock's pictures (tools/build-lock4.py),
  # gtklock.css and its scroll for a login without them, the words' face — the old look's padlock and
  # seals and the scenes of before (greet-*, the lock-* copies) gone
  for t in dark light; do
    d=/usr/local/share/fedokawaii/greeter/$t
    install -d -m 0755 "$d"
    find "$d" -maxdepth 1 \( -name 'greet-*' -o -name 'lock-*' \) -delete
    install -m 0644 "$REPO_DIR/configs/home/.config/fedokawaii/themes/$t/gtklock.css" \
      "$REPO_DIR/configs/home/.config/fedokawaii/themes/$t/"lock-{scroll,fibre}.png \
      "$REPO_DIR/configs/home/.local/share/fedokawaii/$t/"lock-{ground,box,flower,flower-new,caret}.png \
      "$REPO_DIR/configs/home/.local/share/fonts/SumiFace.ttf" "$d/"
    rm -f "$d/padlock.png" "$d"/seal-[1-7].png
  done
  rm -f /var/lib/fedokawaii-greeter/lock-{dark,light}.png   # (the wallpaper shaded: the login before its scene)
  # which theme it wears: a folder of yours, where kawa-theme notes the one you switch to
  install -d -m 0755 -o "$TARGET_UID" -g "$TARGET_GID" /var/lib/fedokawaii-greeter
  # the theme it wears from the start (THEME); kawa-theme keeps it the one you last had
  [[ -s /var/lib/fedokawaii-greeter/theme ]] \
    || printf '%s\n' "$THEME" | install -m 0644 -o "$TARGET_UID" -g "$TARGET_GID" /dev/stdin /var/lib/fedokawaii-greeter/theme
  # the login's last picture, handed to the desktop (design-system §11: it rolls up off it on the
  # lock's rod): the greeter writes it here, dwl reads it and deletes it — a folder of the greeter's
  # that your group may read and empty, in RAM, made again at every boot
  write_file /etc/tmpfiles.d/fedokawaii-login.conf <<EOF
# installed by setup.sh: kawa-greet's last picture for dwl (KAWA_LOGIN_PICTURE), deleted once read
d /run/kawa-login 2770 greetd $(id -gn "$TARGET_USER") -
EOF
  install -d -m 2770 -o greetd -g "$TARGET_GID" /run/kawa-login
  # the lock's and login's two messages in the desktop's words (kawa-lock: LANGUAGE=fk)
  install -D -m 0644 "$REPO_DIR/art/gtklock.mo" /usr/share/locale/fk/LC_MESSAGES/gtklock.mo
  lock_pam
  # the pixel font crisp for every account (the greeter's too): /etc/fonts
  install -m 0644 "$REPO_DIR/configs/setup/60-fedokawaii-pixel.conf" /etc/fonts/conf.d/
  # greetd's own config.toml stays the package's: ours is a file of its own, and greetd is
  # pointed at it (so updates never meet a changed file, and leave no .rpmnew behind)
  write_file /etc/greetd/fedokawaii.toml <<EOF
# /etc/greetd/fedokawaii.toml — installed by setup.sh (greetd reads it: greetd.service.d/
# fedokawaii.conf). The login screen: kawa-greet in cage (one full-screen window, -d: no
# window frame, -s: Ctrl+Alt+F2… still reach the text consoles), for $TARGET_USER — with the
# desktop's pointer of the theme you last had, on the card the desktop draws on (start-dwl
# --gpu: WLR_DRM_DEVICES, or nothing). Its own messages and the greeter's go to the journal
# (journalctl -t kawa-greet), never over the screen. greetd runs this line through /bin/sh.
[terminal]
vt = 1

[default_session]
command = "env \$(/usr/local/bin/start-dwl --gpu) \\"XCURSOR_THEME=Sumi-\$(/usr/local/bin/kawa-sun)\\" systemd-cat -t kawa-greet cage -d -s -- /usr/local/bin/kawa-greet $TARGET_USER"
user = "greetd"
EOF
  # greetd's own unit with this desktop's drop-in. A login screen that cannot start (its
  # greeter crashing) makes greetd stop: systemd starts it again — five times within a minute,
  # two seconds apart — and then gives up. Never for ever: each start takes tty1 back, so an
  # endless loop would pull you off the text console you are mending it from, every few
  # seconds. Given up, it says so on tty1 (fedokawaii-login-failed) — never a black screen
  # with nothing to go on, never another login in its place
  write_file /etc/systemd/system/greetd.service.d/fedokawaii.conf <<'EOF'
# installed by setup.sh: greetd reads fedokawaii.toml, and owns tty1 alone (kmscon runs there
# on a Fedora Server installed by hand, agetty on any other). It starts once the splash has left (plymouth-quit,
# which leaves its last frame on screen: see its drop-in), so the card is free and nothing
# clears the screen in between. (A Conflicts= on plymouth-quit stalled the boot on the splash:
# both are wanted by the same target, and systemd cancelled greetd's start.) A login screen
# that keeps stopping: five tries in a minute, then fedokawaii-login-failed says so
[Unit]
Conflicts=getty@tty1.service kmsconvt@tty1.service
After=getty@tty1.service kmsconvt@tty1.service plymouth-quit-wait.service systemd-user-sessions.service
StartLimitIntervalSec=60
StartLimitBurst=5
OnFailure=fedokawaii-login-failed.service

[Service]
ExecStart=
ExecStart=/usr/bin/greetd --config /etc/greetd/fedokawaii.toml
Restart=always
RestartSec=2
EOF
  # the splash leaves with its last frame still on screen (no black before the login screen)
  write_file /etc/systemd/system/plymouth-quit.service.d/fedokawaii.conf <<'EOF'
# installed by setup.sh: the splash's last frame stays until the login screen draws over it
[Service]
ExecStart=
ExecStart=-/usr/bin/plymouth quit --retain-splash
EOF
  write_file /etc/systemd/system/fedokawaii-login-failed.service <<'EOF'
# installed by setup.sh — greetd gave up (its login screen stopped five times in a minute):
# said on tty1, with the way back, instead of a black screen
[Unit]
Description=Fedokawaii: the login screen could not start (said on tty1)

[Service]
Type=oneshot
StandardOutput=tty
StandardError=journal
TTYPath=/dev/tty1
TTYReset=yes
ExecStartPre=-/usr/bin/plymouth quit
ExecStart=/usr/bin/printf '\033[?25h\n  The login screen could not start: it stopped five times in a row.\n\n  Ctrl+Alt+F2 opens a text console. Log in there, then:\n\n      fedokawaii repair               finds what broke and fixes it\n      sudo systemctl restart greetd   the login screen again\n\n  Why it stopped: journalctl -b -u greetd -t kawa-greet\n\n'
EOF
  systemctl daemon-reload
  restorecon -R /usr/local/bin /usr/local/share/fedokawaii /etc/greetd /etc/fonts/conf.d /var/lib/fedokawaii-greeter
}

s_desktop() {
  dnf_install "${PKG_DESKTOP[@]}"
  lock_pam                  # (gtklock's package, in just now, wrote its own)
  systemctl enable bluetooth.service
  i2c_dev
}
i2c_dev() {   # i2c-dev at every boot (monitor brightness over DDC/CI), and now: ddcutil ships
  # a modules-load file for it; ours stays should a later ddcutil drop it
  printf '%s\n' "# the monitors' I2C buses for ddcutil (kawa-brightness) — setup.sh" i2c-dev \
    | write_file /etc/modules-load.d/fedokawaii-i2c.conf 0644
  modprobe i2c-dev
}
s_look()    { dnf_install "${PKG_LOOK[@]}"; }
# (tree-sitter-cli recommends "nodejs", Node 22: never taken — exclude_from_weak, s_dnf)
s_apps()    { local p; mapfile -t p < <(not_waiting "${PKG_APPS[@]}"); dnf_install "${p[@]}"; }   # (a COPR's waits: grub-btrfs)
s_virt()    { dnf_install "${PKG_VIRT[@]}"; }       # (libvirt's daemons start on demand: nothing to enable)

s_upstream() {
  local e; for e in "${UPSTREAM[@]}"; do install_upstream_bin "$e"; done
  install_term_face
  install_faces
  s_localsend
  s_fixer
}
# The local AI fixer (configs/setup/kawa-fixer, lib/update/fixer.sh): its program, and, on a machine with the card
# for it, its runtime and model in the user's ~/.local, checksum-pinned. A big download: never a
# reason to stop — without it a broken config is only held and told; update and repair try again
install_fixer() {
  install -m 0755 "$REPO_DIR/configs/setup/kawa-fixer" "$FIXER" || return 1
  as_user "$FIXER" install --home "$TARGET_HOME"
}
s_fixer() {
  contained install_fixer
  ((CONTAINED_RC == 0)) || log "the local AI fixer is not installed yet (why: above, or $LOG_FILE) — update and repair try again"
}
# LocalSend (lib/upstream.sh): never a reason to stop — the gate, update and repair try again
s_localsend() {
  contained install_localsend
  ((CONTAINED_RC == 0)) || log "LocalSend is not installed yet (why: above, or $LOG_FILE) — update and repair try again"
}
# Syncplay (lib/upstream.sh): never a reason to stop — update and repair try again
s_syncplay() {
  contained install_syncplay
  ((CONTAINED_RC == 0)) || log "Syncplay is not installed yet (why: above, or $LOG_FILE) — update and repair try again"
}
# ble.sh (lib/upstream.sh): never a reason to stop — the shell is plain bash without it, and
# the gate, update and repair try again
s_blesh() {
  contained install_blesh
  ((CONTAINED_RC == 0)) || log "ble.sh is not installed yet (why: above, or $LOG_FILE) — the gate, update and repair try again"
}

# ── lpf's leftovers ──────────────────────────────────────────────────────────
# Spotify is its web player now (the launcher's Spotify: open.spotify.com in a Firefox
# window); its app was built here by lpf until then. lpf, lpf-spotify-client and the
# spotify-client it built are RETIRED_PKGS: handed back to dnf, whose clean-up (r_hygiene)
# takes them — /etc/sudoers.d/pkg-build goes with lpf's package. What a package's removal
# never takes goes here once lpf is gone: its build account (the user and group pkg-build,
# which lpf made) and /var/lib/lpf (that account's home: the recipe's state, its build
# folders, Spotify's download, the logs). Update and repair; nothing while lpf is installed.
# EasyEffects left the desktop (PipeWire's own modules do its job: an equaliser): presets you
# saved in it are yours, never touched — said once, in the update's log, with where they are
# and what takes them now
easyeffects_note() {
  local d n=0 where=()
  [[ -e $STATE_DIR/easyeffects-noted ]] && return 0
  pkg_installed easyeffects && return 0
  for d in "$TARGET_HOME/.config/easyeffects" "$TARGET_HOME/.local/share/easyeffects"; do
    [[ -d $d ]] || continue
    n=$((n + $(find "$d" -type f -name '*.json' -path '*/output/*' -o -type f -name '*.json' -path '*/input/*' 2>/dev/null | wc -l)))
    where+=("${d/#$TARGET_HOME/\~}")
  done
  if ((n)); then
    log "EasyEffects is no longer part of the desktop: your $n preset(s) stay in ${where[*]} — an equaliser is PipeWire's own now (the handbook, §15.6: its bands in Equalizer APO's format)"
  fi
  : >"$STATE_DIR/easyeffects-noted"
}

lpf_leftovers_out() {
  pkg_installed lpf && return 0
  local gone=()
  if [[ -e /var/lib/lpf ]]; then rm -rf --one-file-system -- /var/lib/lpf || return 1; gone+=(/var/lib/lpf); fi
  if getent passwd pkg-build >/dev/null; then userdel pkg-build || return 1; gone+=("the user pkg-build"); fi
  if getent group pkg-build >/dev/null; then groupdel pkg-build || return 1; gone+=("the group pkg-build"); fi
  if [[ -e /etc/sudoers.d/pkg-build.rpmsave ]]; then rm -f /etc/sudoers.d/pkg-build.rpmsave; gone+=(/etc/sudoers.d/pkg-build.rpmsave); fi
  ((${#gone[@]})) || return 0
  local e; printf -v e '%s · ' "${gone[@]}"
  log "lpf's leftovers (it built Spotify's app here once) removed: ${e% · }"
}

# ── the file dialog: yazi, through xdg-desktop-portal-termfilechooser ────────
# Not packaged for Fedora, so built like dwl: hunkyburrito's fork (the maintained one) at
# the pinned tag, which must resolve to the pinned commit; configured, compiled and staged
# as you in ~/.local/src, then its four files copied to /usr/local by root (root writes
# nothing in your home), the portal file last, once the binary has been seen to run. There
# xdg-desktop-portal (≥ 1.20.1 reads $XDG_DATA_DIRS), D-Bus and systemd --user find it.
# kawa-pick (bin/) is the wrapper it runs: the samples it ships are left out.
# It is the only file dialog (wlroots-portals.conf names no other, and GTK apps go through the
# portal: GTK_USE_PORTAL=1): if any of it fails, nothing is installed, verify says so as a
# failure, and update and repair build it again.
TFC_BIN=/usr/local/libexec/xdg-desktop-portal-termfilechooser
TFC_FILES=(/usr/local/lib/systemd/user/xdg-desktop-portal-termfilechooser.service
           /usr/local/share/dbus-1/services/org.freedesktop.impl.portal.desktop.termfilechooser.service
           /usr/local/share/xdg-desktop-portal/portals/termfilechooser.portal)   # (in this order)
tfc_current() {   # installed at TFC_TAG, runs, and the portals, D-Bus and systemd can find it
  local f
  [[ $(as_user "$TFC_BIN" -v 2>/dev/null) == "xdg-desktop-portal-termfilechooser ${TFC_TAG#v}" ]] || return 1
  for f in "${TFC_FILES[@]}"; do [[ -f $f ]] || return 1; done
}
build_filechooser() {
  local src=$TARGET_HOME/.local/src/xdg-desktop-portal-termfilechooser stage f from
  [[ ${TFC_TAG:-} =~ ^v[0-9]+\.[0-9]+(\.[0-9]+)?$ && ${TFC_COMMIT:-} =~ ^[0-9a-f]{40}$ ]] \
    || die "fedokawaii.conf: TFC_TAG must look like v1.4.3, TFC_COMMIT be its 40-character commit"
  { command -v meson >/dev/null && pkg-config --exists inih libsystemd; } \
    || die "meson, inih-devel or systemd-devel missing (lib/manifest.sh, PKG_BUILD) — update installs them"
  stage=$src/build/stage
  as_user mkdir -p "$TARGET_HOME/.local/src"
  checkout_sound "$src"
  pinned_git termfilechooser "$TFC_REPO"; from=$GIT_FROM   # (the stick's bundle, or GitHub)
  [[ -d $src/.git ]] || retry 3 10 as_user git "${GIT_NET[@]}" clone --quiet --no-checkout "$from" "$src" || die "could not clone $from"
  retry 3 10 as_user git -C "$src" "${GIT_NET[@]}" fetch --quiet --force "$from" "+refs/tags/$TFC_TAG:refs/tags/$TFC_TAG" || die "could not fetch $from"
  [[ $(as_user git -C "$src" rev-parse "$TFC_TAG^{commit}") == "$TFC_COMMIT" ]] \
    || die "termfilechooser tag $TFC_TAG does not point at the pinned commit $TFC_COMMIT — refusing to build"
  as_user git -C "$src" checkout --quiet --force "$TFC_COMMIT"
  as_user git -C "$src" clean -fdxq
  # -Dwerror=false: upstream builds with -Werror, and a newer compiler's new warning must not
  # fail a pinned release · no man page (no scdoc) · sd-bus from systemd · its user unit
  {
    as_user meson setup "$src/build" "$src" --prefix=/usr/local --buildtype=release -Dwerror=false \
      -Dman-pages=disabled -Dsd-bus-provider=libsystemd -Dsystemd=enabled
    as_user meson compile -C "$src/build"
    as_user meson install -C "$src/build" --no-rebuild --destdir "$stage"
  } >>"$LOG_FILE" 2>&1
  for f in "$TFC_BIN" "${TFC_FILES[@]}"; do
    [[ -f $stage$f && ! -L $stage$f ]] || die "the termfilechooser build did not make $f"
  done
  [[ $(as_user "$stage$TFC_BIN" -v 2>/dev/null) == "xdg-desktop-portal-termfilechooser ${TFC_TAG#v}" ]] \
    || die "the termfilechooser just built does not run"
  take_built "$stage$TFC_BIN" "$TFC_BIN" 0755 || die "could not install $TFC_BIN"
  for f in "${TFC_FILES[@]}"; do take_built "$stage$f" "$f" 0644 || die "could not install $f"; done
  restorecon "$TFC_BIN"; restorecon -R /usr/local/lib/systemd /usr/local/share/dbus-1 /usr/local/share/xdg-desktop-portal
  # a user manager already running (linger keeps one) learns of the new unit and D-Bus name now
  if [[ -S /run/user/$TARGET_UID/bus ]]; then
    as_user systemctl --user daemon-reload || true
    as_user busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus ReloadConfig >/dev/null 2>&1 || true
  fi
  tfc_current || die "termfilechooser $TFC_TAG is not in place after installing it"
  ok "file dialogs: yazi (termfilechooser $TFC_TAG) — the portals take it up at the next login"
}
s_filechooser() {
  contained build_filechooser
  ((CONTAINED_RC == 0)) || log "no file dialog yet: termfilechooser did not build (why: above, or $LOG_FILE), and the portals name only it — update or repair build it"
}

# ── the notices: mako, built here (the pinned tag, src/mako/mako.patch) ──────────────
# Fedora's mako draws a notice's frame as a stroked path: no corner pixels left out, no
# shadow; it puts "…" where text does not fit; and a title's icon cannot take an ink of its
# own. The patch adds three options of the desktop's (docs/design-system.md §4, §9): shadow-color
# (the frame of everything that floats: the corners left out, the shadow's two rows and its
# column, drawn into the margin), summary-icon-color (a title's leading pixel icon in its own
# ink, its words 8 px on) and hanging-indent (the lines after the title under its words; never
# "…": whole lines, the rest cut). ~/.config/mako/config uses them, so only this mako can read
# it: built as you in ~/.local/src (the tag must resolve to the pinned commit), its binary
# copied to /usr/local/bin by root, and Fedora's own unit (mako.service, which D-Bus starts
# for the first notice too) runs it — a drop-in in /usr/local/lib/systemd/user. Fedora's mako
# package stays: its unit, D-Bus name and makoctl. If any of it fails, nothing is installed,
# verify says so as a failure, and update and repair build it again.
MAKO_BIN=/usr/local/bin/mako
MAKO_DROPIN=/usr/local/lib/systemd/user/mako.service.d/fedokawaii.conf
mako_current() {   # built at MAKO_TAG with the patch, runs, and the unit starts this one
  [[ -x $MAKO_BIN && -f $MAKO_DROPIN ]] || return 1
  grep -q "^ExecStart=$MAKO_BIN\$" "$MAKO_DROPIN" || return 1
  [[ $(cat "$MAKO_BIN.built" 2>/dev/null) == "$(mako_sum)" ]] || return 1
  as_user "$MAKO_BIN" --help >/dev/null 2>&1
}
mako_sum() {   # what the build was made from: the pins and the patch
  { printf '%s\n' "${MAKO_TAG:-}" "${MAKO_COMMIT:-}"; cat "$REPO_DIR/src/mako/mako.patch"; } | sha256sum | cut -d' ' -f1
}
build_mako() {
  local src=$TARGET_HOME/.local/src/mako stage from
  [[ ${MAKO_TAG:-} =~ ^v[0-9]+\.[0-9]+(\.[0-9]+)?$ && ${MAKO_COMMIT:-} =~ ^[0-9a-f]{40}$ ]] \
    || die "fedokawaii.conf: MAKO_TAG must look like v1.11.0, MAKO_COMMIT be its 40-character commit"
  { command -v meson >/dev/null && pkg-config --exists cairo pangocairo wayland-client wayland-protocols libsystemd gdk-pixbuf-2.0; } \
    || die "meson or a library mako builds with is missing (lib/manifest.sh, PKG_BUILD) — update installs them"
  stage=$src/build/stage
  as_user mkdir -p "$TARGET_HOME/.local/src"
  checkout_sound "$src"
  pinned_git mako "$MAKO_REPO"; from=$GIT_FROM   # (the stick's bundle, or GitHub)
  [[ -d $src/.git ]] || retry 3 10 as_user git "${GIT_NET[@]}" clone --quiet --no-checkout "$from" "$src" || die "could not clone $from"
  retry 3 10 as_user git -C "$src" "${GIT_NET[@]}" fetch --quiet --force "$from" "+refs/tags/$MAKO_TAG:refs/tags/$MAKO_TAG" || die "could not fetch $from"
  [[ $(as_user git -C "$src" rev-parse "$MAKO_TAG^{commit}") == "$MAKO_COMMIT" ]] \
    || die "mako's tag $MAKO_TAG does not point at the pinned commit $MAKO_COMMIT — refusing to build"
  as_user git -C "$src" checkout --quiet --force "$MAKO_COMMIT"
  as_user git -C "$src" clean -fdxq
  as_user git -C "$src" apply - <"$REPO_DIR/src/mako/mako.patch" || die "src/mako/mako.patch does not apply to mako $MAKO_TAG"
  # -Dwerror=false: a newer compiler's new warning must not fail a pinned release · no man page
  # (no scdoc) · sd-bus from systemd
  as_user meson setup "$src/build" "$src" --prefix=/usr/local --buildtype=release -Dwerror=false \
    -Dman-pages=disabled -Dsd-bus-provider=libsystemd >>"$LOG_FILE" 2>&1
  as_user meson compile -C "$src/build" >>"$LOG_FILE" 2>&1
  [[ -f $src/build/mako && ! -L $src/build/mako ]] || die "the mako build did not make its binary"
  as_user "$src/build/mako" --help >/dev/null 2>&1 || die "the mako just built does not run"
  grep -q 'shadow-color' "$src/build/mako" || die "the mako just built lacks the desktop's options (src/mako/mako.patch)"
  take_built "$src/build/mako" "$MAKO_BIN" 0755 || die "could not install $MAKO_BIN"
  restorecon "$MAKO_BIN"
  mkdir -p "${MAKO_DROPIN%/*}"
  printf '%s\n' "# installed by fedokawaii (setup.sh: build_mako) — Fedora's mako.service runs the desktop's mako" \
    "[Service]" "ExecStart=" "ExecStart=$MAKO_BIN" >"$MAKO_DROPIN"
  restorecon -R /usr/local/lib/systemd
  mako_sum >"$MAKO_BIN.built"
  # a user manager already running (linger keeps one) runs the new mako at once: its unit
  # read again, the running one replaced (a notice on screen goes with it)
  if [[ -S /run/user/$TARGET_UID/bus ]]; then
    as_user systemctl --user daemon-reload || true
    as_user systemctl --user try-restart mako.service || true
  fi
  mako_current || die "mako $MAKO_TAG is not in place after installing it"
  ok "notices: mako $MAKO_TAG with the desktop's frame (src/mako/mako.patch)"
}
s_mako() {
  contained build_mako
  ((CONTAINED_RC == 0)) || log "notices still Fedora's mako: the desktop's did not build (why: above, or $LOG_FILE) — its config needs it; update or repair build it"
}

# ── the terminal: foot, built here (the pinned tag, src/foot/foot.patch) ─────────────
# Fedora's foot has no escape for its font's size, and neovim's bigger font needs one (the patch
# says it). Built as you from the tag that must resolve to the pinned commit, foot and footclient
# copied to /usr/local/bin by root, first on the session's PATH. Fedora's foot package stays: its
# terminfo. If it fails nothing is installed: Fedora's foot ignores the escape, neovim keeps
# foot.ini's size, verify says so as a failure, and update and repair build it again. A foot server
# already running stays what it is until the next session: its windows go with it.
FOOT_REPO=https://codeberg.org/dnkl/foot.git
FOOT_BIN=/usr/local/bin/foot
foot_sum() {   # what the build was made from: the pins and the patch
  { printf '%s\n' "${FOOT_TAG:-}" "${FOOT_COMMIT:-}"; cat "$REPO_DIR/src/foot/foot.patch"; } | sha256sum | cut -d' ' -f1
}
foot_current() {   # built at FOOT_TAG with the patch, and runs
  [[ -x $FOOT_BIN && -x ${FOOT_BIN}client && $(cat "$FOOT_BIN.built" 2>/dev/null) == "$(foot_sum)" ]] || return 1
  as_user "$FOOT_BIN" --version >/dev/null 2>&1
}
build_foot() {
  local src=$TARGET_HOME/.local/src/foot
  [[ ${FOOT_TAG:-} =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && ${FOOT_COMMIT:-} =~ ^[0-9a-f]{40}$ ]] \
    || die "fedokawaii.conf: FOOT_TAG must look like 1.28.0, FOOT_COMMIT be its 40-character commit"
  { command -v meson >/dev/null && pkg-config --exists fcft tllist libutf8proc fontconfig pixman-1 xkbcommon wayland-client wayland-cursor wayland-protocols; } \
    || die "meson or a library foot builds with is missing (lib/manifest.sh, PKG_BUILD) — update installs them"
  as_user mkdir -p "$TARGET_HOME/.local/src"
  checkout_sound "$src"
  [[ -d $src/.git ]] || retry 3 10 as_user git "${GIT_NET[@]}" clone --quiet "$FOOT_REPO" "$src" || die "could not clone $FOOT_REPO"
  retry 3 10 as_user git -C "$src" "${GIT_NET[@]}" fetch --quiet --tags --force || die "could not fetch $FOOT_REPO"
  [[ $(as_user git -C "$src" rev-parse "$FOOT_TAG^{commit}") == "$FOOT_COMMIT" ]] \
    || die "foot's tag $FOOT_TAG does not point at the pinned commit $FOOT_COMMIT — refusing to build"
  as_user git -C "$src" checkout --quiet --force "$FOOT_COMMIT"
  as_user git -C "$src" clean -fdxq
  as_user git -C "$src" apply - <"$REPO_DIR/src/foot/foot.patch" || die "src/foot/foot.patch does not apply to foot $FOOT_TAG"
  # -Dwerror=false: a newer compiler's new warning must not fail a pinned release · terminfo and
  # the themes from Fedora's package, no man pages (no scdoc), no tests
  as_user meson setup "$src/build" "$src" --prefix=/usr/local --buildtype=release -Db_lto=true -Dwerror=false \
    -Ddocs=disabled -Dthemes=false -Dtests=false -Dterminfo=disabled -Dgrapheme-clustering=enabled >>"$LOG_FILE" 2>&1
  as_user meson compile -C "$src/build" >>"$LOG_FILE" 2>&1
  [[ -f $src/build/foot && -f $src/build/footclient ]] || die "the foot build did not make its binaries"
  as_user "$src/build/foot" --version >/dev/null 2>&1 || die "the foot just built does not run"
  take_built "$src/build/foot" "$FOOT_BIN" 0755 || die "could not install $FOOT_BIN"
  take_built "$src/build/footclient" "${FOOT_BIN}client" 0755 || die "could not install ${FOOT_BIN}client"
  foot_sum >"$FOOT_BIN.built"
  foot_current || die "foot $FOOT_TAG is not in place after installing it"
  ok "terminal: foot $FOOT_TAG with its font escape (src/foot/foot.patch)"
}
s_foot() {
  contained build_foot
  ((CONTAINED_RC == 0)) || log "terminal still Fedora's foot: the desktop's did not build (why: above, or $LOG_FILE) — neovim keeps foot.ini's size; update or repair build it"
}

# ── the files: yazi, built here (the pinned tag, src/yazi/yazi.patch) ─────────────────
# yazi draws its pop-ups in Rust: rounded, their titles in the rule; its theme reaches their colours and no more. The patch makes
# each of them §4's panel with §7's heading (docs/design-system.md). Built as you with Fedora's cargo, from the tag that must
# resolve to the pinned commit, its crates as Cargo.lock has them; thin LTO and as many jobs as memory holds (a clean install in a
# small machine must come through); then ~/.local/bin/yazi, the record of what it was built from, and the checkout, its crates and
# its objects gone (some 2 GB: made again from the pins if the patch ever changes). If it fails nothing is installed, verify says
# so as a failure, and update and repair build it again.
yazi_bin() { printf '%s' "$TARGET_HOME/.local/bin/yazi"; }
yazi_record() { printf '%s' "$TARGET_HOME/.local/share/fedokawaii/upstream/yazi.built"; }
yazi_sum() {   # what the build was made from: the pins and the patch
  { printf '%s\n' "${YAZI_TAG:-}" "${YAZI_COMMIT:-}"; cat "$REPO_DIR/src/yazi/yazi.patch"; } | sha256sum | cut -d' ' -f1
}
yazi_current() {   # built at YAZI_TAG with the patch, and runs
  [[ -x $(yazi_bin) && $(cat "$(yazi_record)" 2>/dev/null) == "$(yazi_sum)" ]] || return 1
  [[ $(as_user "$(yazi_bin)" --version 2>/dev/null) == *"Patch  : fedokawaii"* ]]
}
yazi_fail() { as_user rm -rf -- "$1"; die "$2"; }   # yazi_fail CHECKOUT WORDS — said, and no checkout left behind (with its target, up to 2 GB)
build_yazi() {
  local src=$TARGET_HOME/.local/src/yazi built jobs mem from crates
  [[ ${YAZI_TAG:-} =~ ^v[0-9]+\.[0-9]+(\.[0-9]+)?$ && ${YAZI_COMMIT:-} =~ ^[0-9a-f]{40}$ ]] \
    || die "fedokawaii.conf: YAZI_TAG must look like v26.9.1, YAZI_COMMIT be its 40-character commit"
  command -v cargo >/dev/null || die "cargo is missing (lib/manifest.sh, PKG_BUILD) — update installs it"
  as_user mkdir -p "$TARGET_HOME/.local/src"
  as_user rm -rf -- "$src"                       # (what a stopped run left: this build keeps no checkout)
  pinned_git yazi "$YAZI_REPO"; from=$GIT_FROM   # (the stick's bundle, or GitHub)
  retry 3 10 as_user git "${GIT_NET[@]}" clone --quiet "${GIT_DEPTH[@]}" --branch "$YAZI_TAG" "$from" "$src" || yazi_fail "$src" "could not clone $from"
  [[ $(as_user git -C "$src" rev-parse "$YAZI_TAG^{commit}") == "$YAZI_COMMIT" ]] \
    || yazi_fail "$src" "yazi's tag $YAZI_TAG does not point at the pinned commit $YAZI_COMMIT — refusing to build"
  as_user git -C "$src" apply - <"$REPO_DIR/src/yazi/yazi.patch" || yazi_fail "$src" "src/yazi/yazi.patch does not apply to yazi $YAZI_TAG"
  crates=$(pinned_dir)/$YAZI_CRATES_SHA256
  if [[ -f $crates ]]; then   # (the stick's crates and cargo's source replacement: no crates.io, no GitHub)
    [[ $(sha256sum "$crates" | cut -d' ' -f1) == "$YAZI_CRATES_SHA256" ]] || yazi_fail "$src" "$crates is not yazi's pinned crates (sha256)"
    as_user tar -C "$src" --zstd -xf "$crates" .cargo/config.toml vendor || yazi_fail "$src" "could not unpack yazi's crates ($crates)"
  else
    # (crates.io, as the clone: a network that drops is tried again, not a failed build)
    # shellcheck disable=SC2016  # (the inner shell's words)
    retry 3 10 as_user env CARGO_HOME="$src/.cargo" bash -c 'cd "$1" && cargo fetch --locked' _ "$src" >>"$LOG_FILE" 2>&1 \
      || yazi_fail "$src" "could not fetch yazi's crates (the last lines of $LOG_FILE say why)"
  fi
  jobs=$(nproc 2>/dev/null) || jobs=1
  mem=$(awk '/^MemAvailable:/ { print int($2 / 1024 / 1536) }' /proc/meminfo 2>/dev/null)   # (1.5 GB a job, at worst)
  [[ $mem =~ ^[0-9]+$ ]] && ((mem < jobs)) && jobs=$mem
  ((jobs < 1)) && jobs=1
  # shellcheck disable=SC2016  # (the inner shell's words)
  as_user env CARGO_HOME="$src/.cargo" CARGO_PROFILE_RELEASE_LTO=thin CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 \
    bash -c 'cd "$1" && cargo build --release --locked -p yazi-fm -j "$2"' _ "$src" "$jobs" >>"$LOG_FILE" 2>&1 \
    || yazi_fail "$src" "the yazi build failed (the last lines of $LOG_FILE say why)"
  built=$src/target/release/yazi
  [[ -f $built && ! -L $built ]] || yazi_fail "$src" "the yazi build did not make its binary"
  [[ $(as_user "$built" --version 2>/dev/null) == *"Patch  : fedokawaii"* ]] || yazi_fail "$src" "the yazi just built does not run, or lacks the desktop's patch"
  as_user mkdir -p "$TARGET_HOME/.local/bin" "$(dirname "$(yazi_record)")"
  user_put 0755 "$(yazi_bin)" <"$built" || yazi_fail "$src" "could not write ~/.local/bin/yazi (is the disk full?)"
  yazi_sum | user_put 0644 "$(yazi_record)" || die "could not record the yazi build"
  as_user rm -rf -- "$src"
  yazi_current || die "yazi $YAZI_TAG is not in place after installing it"
  ok "files: yazi $YAZI_TAG with the desktop's pop-ups (src/yazi/yazi.patch)"
}
s_yazi() {
  contained build_yazi
  ((CONTAINED_RC == 0)) || log "yazi did not build (why: above, or $LOG_FILE): no file manager until update or repair builds it"
}

# ── bluetui: Bluetooth pairing in a terminal, built with the desktop's patch (src/bluetui/bluetui.patch: a device's name whole) ──
# As yazi: the pinned tag at the pinned commit, its crates from the stick (BLUETUI_CRATES_SHA256) or crates.io, thin LTO; then
# ~/.local/bin/bluetui and the record of what it was built from; the checkout gone. If it fails nothing is installed, verify
# says so, and update and repair build it again.
bluetui_bin() { printf '%s' "$TARGET_HOME/.local/bin/bluetui"; }
bluetui_record() { printf '%s' "$TARGET_HOME/.local/share/fedokawaii/upstream/bluetui.built"; }
bluetui_sum() {   # what the build was made from: the pins and the patch
  { printf '%s\n' "${BLUETUI_TAG:-}" "${BLUETUI_COMMIT:-}"; cat "$REPO_DIR/src/bluetui/bluetui.patch"; } | sha256sum | cut -d' ' -f1
}
bluetui_current() {   # built at BLUETUI_TAG with the patch, and runs
  [[ -x $(bluetui_bin) && $(cat "$(bluetui_record)" 2>/dev/null) == "$(bluetui_sum)" ]] || return 1
  [[ $(as_user "$(bluetui_bin)" --version 2>/dev/null) == "bluetui ${BLUETUI_TAG#v}" ]]
}
build_bluetui() {
  local src=$TARGET_HOME/.local/src/bluetui built jobs mem from crates
  [[ ${BLUETUI_TAG:-} =~ ^v[0-9]+\.[0-9]+(\.[0-9]+)?$ && ${BLUETUI_COMMIT:-} =~ ^[0-9a-f]{40}$ ]] \
    || die "fedokawaii.conf: BLUETUI_TAG must look like v0.8.3, BLUETUI_COMMIT be its 40-character commit"
  command -v cargo >/dev/null || die "cargo is missing (lib/manifest.sh, PKG_BUILD) — update installs it"
  as_user mkdir -p "$TARGET_HOME/.local/src"
  as_user rm -rf -- "$src"
  pinned_git bluetui "$BLUETUI_REPO"; from=$GIT_FROM
  retry 3 10 as_user git "${GIT_NET[@]}" clone --quiet "${GIT_DEPTH[@]}" --branch "$BLUETUI_TAG" "$from" "$src" || yazi_fail "$src" "could not clone $from"
  [[ $(as_user git -C "$src" rev-parse "$BLUETUI_TAG^{commit}") == "$BLUETUI_COMMIT" ]] \
    || yazi_fail "$src" "bluetui's tag $BLUETUI_TAG does not point at the pinned commit $BLUETUI_COMMIT — refusing to build"
  as_user git -C "$src" apply - <"$REPO_DIR/src/bluetui/bluetui.patch" || yazi_fail "$src" "src/bluetui/bluetui.patch does not apply to bluetui $BLUETUI_TAG"
  crates=$(pinned_dir)/$BLUETUI_CRATES_SHA256
  if [[ -f $crates ]]; then   # (the stick's crates and cargo's source replacement: no crates.io)
    [[ $(sha256sum "$crates" | cut -d' ' -f1) == "$BLUETUI_CRATES_SHA256" ]] || yazi_fail "$src" "$crates is not bluetui's pinned crates (sha256)"
    as_user tar -C "$src" --zstd -xf "$crates" .cargo/config.toml vendor || yazi_fail "$src" "could not unpack bluetui's crates ($crates)"
  else
    # shellcheck disable=SC2016  # (the inner shell's words)
    retry 3 10 as_user env CARGO_HOME="$src/.cargo" bash -c 'cd "$1" && cargo fetch --locked' _ "$src" >>"$LOG_FILE" 2>&1 \
      || yazi_fail "$src" "could not fetch bluetui's crates (the last lines of $LOG_FILE say why)"
  fi
  jobs=$(nproc 2>/dev/null) || jobs=1
  mem=$(awk '/^MemAvailable:/ { print int($2 / 1024 / 1536) }' /proc/meminfo 2>/dev/null)
  [[ $mem =~ ^[0-9]+$ ]] && ((mem < jobs)) && jobs=$mem
  ((jobs < 1)) && jobs=1
  # shellcheck disable=SC2016  # (the inner shell's words)
  as_user env CARGO_HOME="$src/.cargo" CARGO_PROFILE_RELEASE_LTO=thin CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 \
    bash -c 'cd "$1" && cargo build --release --locked -j "$2"' _ "$src" "$jobs" >>"$LOG_FILE" 2>&1 \
    || yazi_fail "$src" "the bluetui build failed (the last lines of $LOG_FILE say why)"
  built=$src/target/release/bluetui
  [[ -f $built && ! -L $built ]] || yazi_fail "$src" "the bluetui build did not make its binary"
  [[ $(as_user "$built" --version 2>/dev/null) == "bluetui ${BLUETUI_TAG#v}" ]] || yazi_fail "$src" "the bluetui just built does not run"
  as_user mkdir -p "$TARGET_HOME/.local/bin" "$(dirname "$(bluetui_record)")"
  user_put 0755 "$(bluetui_bin)" <"$built" || yazi_fail "$src" "could not write ~/.local/bin/bluetui (is the disk full?)"
  bluetui_sum | user_put 0644 "$(bluetui_record)" || die "could not record the bluetui build"
  as_user rm -rf -- "$src"
  bluetui_current || die "bluetui $BLUETUI_TAG is not in place after installing it"
  ok "pairing: bluetui $BLUETUI_TAG with a device's name whole (src/bluetui/bluetui.patch)"
}
s_bluetui() {
  contained build_bluetui
  ((CONTAINED_RC == 0)) || log "bluetui did not build (why: above, or $LOG_FILE): no pairing window until update or repair builds it"
}

# ── btop: the monitor, built with the desktop's patch (src/btop/btop.patch: a memory row's value whole over its divider) ──
# As bluetui: the pinned tag at the pinned commit, btop's own Makefile (no dependency but the C++ compiler, PKG_BUILD), the card
# through the ROCm SMI library opened by name as Fedora builds it (GPU_SUPPORT=true, not static); then ~/.local/bin/btop and
# the record; the checkout gone. Fedora's btop is forbidden: if this fails there is no btop, verify says so, update builds it.
btop_bin() { printf '%s' "$TARGET_HOME/.local/bin/btop"; }
btop_record() { printf '%s' "$TARGET_HOME/.local/share/fedokawaii/upstream/btop.built"; }
btop_sum() {   # what the build was made from: the pins and the patch
  { printf '%s\n' "${BTOP_TAG:-}" "${BTOP_COMMIT:-}"; cat "$REPO_DIR/src/btop/btop.patch"; } | sha256sum | cut -d' ' -f1
}
btop_current() {   # built at BTOP_TAG with the patch, and runs (ours: its version names the commit; Fedora's does not)
  [[ -x $(btop_bin) && $(cat "$(btop_record)" 2>/dev/null) == "$(btop_sum)" ]] || return 1
  [[ $(as_user "$(btop_bin)" --version 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g; q') == "btop version: ${BTOP_TAG#v}+${BTOP_COMMIT:0:7}" ]]
}
build_btop() {
  local src=$TARGET_HOME/.local/src/btop built jobs from
  [[ ${BTOP_TAG:-} =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ && ${BTOP_COMMIT:-} =~ ^[0-9a-f]{40}$ ]] \
    || die "fedokawaii.conf: BTOP_TAG must look like v1.4.7, BTOP_COMMIT be its 40-character commit"
  command -v g++ >/dev/null || die "g++ is missing (lib/manifest.sh, PKG_BUILD) — update installs it"
  as_user mkdir -p "$TARGET_HOME/.local/src"
  as_user rm -rf -- "$src"
  pinned_git btop "$BTOP_REPO"; from=$GIT_FROM
  retry 3 10 as_user git "${GIT_NET[@]}" clone --quiet "${GIT_DEPTH[@]}" --branch "$BTOP_TAG" "$from" "$src" || yazi_fail "$src" "could not clone $from"
  [[ $(as_user git -C "$src" rev-parse "$BTOP_TAG^{commit}") == "$BTOP_COMMIT" ]] \
    || yazi_fail "$src" "btop's tag $BTOP_TAG does not point at the pinned commit $BTOP_COMMIT — refusing to build"
  as_user git -C "$src" apply - <"$REPO_DIR/src/btop/btop.patch" || yazi_fail "$src" "src/btop/btop.patch does not apply to btop $BTOP_TAG"
  jobs=$(nproc 2>/dev/null) || jobs=1
  as_user make -C "$src" -j "$jobs" GPU_SUPPORT=true STATIC= RSMI_STATIC= >>"$LOG_FILE" 2>&1 \
    || yazi_fail "$src" "the btop build failed (the last lines of $LOG_FILE say why)"
  built=$src/bin/btop
  [[ -f $built && ! -L $built ]] || yazi_fail "$src" "the btop build did not make its binary"
  [[ $(as_user "$built" --version 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g; q') == "btop version: ${BTOP_TAG#v}+${BTOP_COMMIT:0:7}" ]] \
    || yazi_fail "$src" "the btop just built does not run"
  as_user mkdir -p "$TARGET_HOME/.local/bin" "$(dirname "$(btop_record)")"
  user_put 0755 "$(btop_bin)" <"$built" || yazi_fail "$src" "could not write ~/.local/bin/btop (is the disk full?)"
  btop_sum | user_put 0644 "$(btop_record)" || die "could not record the btop build"
  as_user rm -rf -- "$src"
  btop_current || die "btop $BTOP_TAG is not in place after installing it"
  ok "monitor: btop $BTOP_TAG with a memory row's value whole (src/btop/btop.patch)"
}
s_btop() {
  contained build_btop
  ((CONTAINED_RC == 0)) || log "btop did not build (why: above, or $LOG_FILE): no monitor until update or repair builds it"
}

# ── torrents: Prowlarr (a rootless container) finds them, kawa-torrents downloads them ──
# One API key between the two. Its master copy is ~/.config/fedokawaii/secrets.sh (yours,
# 600): Prowlarr gets it as a podman secret (podman keeps that copy in its own store, yours
# alone), kawa-torrents reads it there when it searches, in memory — never in a program's
# settings, never on a command line.

prowlarr_image() { sed -n 's/^Image=//p' "$REPO_DIR/configs/setup/prowlarr.container"; }   # (the one place it is named)
prowlarr_key() {   # → the key, made in secrets.sh the first time (or if it is not valid)
  local sec=$TARGET_HOME/.config/fedokawaii/secrets.sh key
  # (each step checked: this runs inside $( ), where errexit is off)
  as_user install -d -m 700 "$TARGET_HOME/.config/fedokawaii" || return 1
  # a plain file of yours, never followed through a link (this runs as root)
  [[ -L $sec ]] && die "$sec is a symbolic link — make it a plain file (mode 600) and run again"
  [[ -e $sec ]] || as_user install -m 600 /dev/null "$sec" || return 1
  [[ $(stat -c %u "$sec") == "$TARGET_UID" ]] || chown -h "$TARGET_UID:$TARGET_GID" "$sec" || return 1
  as_user chmod 600 "$sec" || return 1
  # shellcheck disable=SC2016  # expanded by the user's bash, after sourcing the file
  key=$(as_user bash -c '. "$1" >/dev/null 2>&1; printf %s "${PROWLARR_API_KEY:-}"' _ "$sec")
  if [[ ! $key =~ ^[0-9a-f]{32}$ ]]; then
    # 32 hex characters starting with a letter: nothing along the way can take it for a number
    key=""
    until [[ $key =~ ^[a-f][0-9a-f]{31}$ ]]; do key=$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n'); done
    as_user sed -i -e '/^# Prowlarr ↔ /d' -e '/^[[:space:]]*\(export[[:space:]]\+\)\?PROWLARR_API_KEY=/d' "$sec" || return 1
    if [[ -s $sec && -n $(tail -c1 "$sec") ]]; then printf '\n' | as_user tee -a "$sec" >/dev/null; fi
    printf '# Prowlarr ↔ kawa-torrents (made by setup.sh; Prowlarr is handed it again at every update)\nPROWLARR_API_KEY=%s\n' "$key" \
      | as_user tee -a "$sec" >/dev/null || return 1
  fi
  # (not exported: only kawa-torrents reads it, from this file, so no other program you start
  # carries it in its environment)
  printf %s "$key"
}

prowlarr_accepts() {   # the key ($PROWLARR_KEY) goes to curl on stdin, never as an argument
  printf 'header = "X-Api-Key: %s"\n' "$PROWLARR_KEY" \
    | as_user curl -fsS --max-time 5 -K - -o /dev/null http://127.0.0.1:9696/api/v1/health
}

# Prowlarr's container file installed or refreshed, files an older setup left owned by a
# container user handed back, the key handed over — and Prowlarr restarted only when one of
# these changed. Setup and every update.
prowlarr_up() {
  local dir=$TARGET_HOME/.config/containers/systemd data=$TARGET_HOME/.config/prowlarr
  local image key restart=0 was=0
  image=$(prowlarr_image)
  as_user mkdir -p "$dir" "$data"
  as_user systemctl --user is-active --quiet prowlarr.service && was=1
  key=$(prowlarr_key) && [[ $key =~ ^[0-9a-f]{32}$ ]] \
    || die "Prowlarr's key could not be read or made — secrets.sh must be a plain file of yours, mode 600"
  if ! cmp -s "$REPO_DIR/configs/setup/prowlarr.container" "$dir/prowlarr.container"; then
    # written by you, not by root: the folder is yours, and a link in it leads nowhere root's
    as_user tee "$dir/prowlarr.container" <"$REPO_DIR/configs/setup/prowlarr.container" >/dev/null \
      && as_user chmod 644 "$dir/prowlarr.container" || die "could not write $dir/prowlarr.container"
    restart=1
  fi
  if [[ -n $(find "$data" ! -user "$TARGET_USER" -print -quit) ]]; then
    as_user systemctl --user stop prowlarr.service 2>/dev/null || true
    run as_user podman unshare chown -R 0:0 "$data" || die "could not hand ~/.config/prowlarr back to you"
    restart=1
  fi
  if [[ $(as_user podman secret inspect --showsecret --format '{{.SecretData}}' prowlarr-api-key 2>/dev/null) != "$key" ]]; then
    printf %s "$key" | as_user podman secret create --replace prowlarr-api-key - >/dev/null \
      || die "podman did not take Prowlarr's key"
    restart=1
  fi
  if ! as_user podman image exists "$image"; then
    # (20 minutes at most a try: a registry that stalls mid-layer never holds the run for ever)
    retry 3 20 as_user timeout 1200 podman pull --quiet "$image" >/dev/null || die "could not fetch the Prowlarr image ($image)"
  fi
  as_user systemctl --user daemon-reload
  if ((restart)) || ! as_user systemctl --user is-active --quiet prowlarr.service; then
    # Notify=healthy: this returns once Prowlarr answers (first start: up to a few minutes).
    # One that does not start is stopped again: left, Restart=on-failure would try it every
    # 10 s until the next boot
    run as_user systemctl --user restart prowlarr.service \
      || { as_user systemctl --user stop --no-block prowlarr.service || true; die "Prowlarr did not start — journalctl --user -u prowlarr"; }
  fi
  # (a quiet wait — it may still be finishing its start — of 30 s at most; the key travels in
  # the environment, never in a command's words)
  PROWLARR_KEY=$key wait_until 30 prowlarr_accepts \
    || { ((was)) || as_user systemctl --user stop --no-block prowlarr.service || true
         die "Prowlarr does not take the key from secrets.sh — journalctl --user -u prowlarr"; }
  # the sites kawa-torrents searches through: the usual public ones, each added once (those you
  # have, or switched off, are left as they are) — never a reason to stop: one Prowlarr cannot
  # reach now is added all the same, and a run that could not add one says so
  local out
  if out=$(printf %s "$key" | as_user python3 -I "$REPO_DIR/configs/home/.local/lib/fedokawaii/kawa-torrents/prowlarr.py" add 2>&1); then log "$out"
  else log "Prowlarr's indexers: not all added — $(tr '\n' ' ' <<<"$out")(update and repair try again)"; fi
  # it runs on demand (a search in Torrents, `prowlarr`): checked, it goes back to sleep — unless
  # it was already running when this began
  ((was)) || as_user systemctl --user stop --no-block prowlarr.service || true
}

# torrents themselves: our own program (bin/kawa-torrents and ~/.local/lib/fedokawaii/kawa-torrents, which the theme
# step installs, as it does every helper) on Fedora's python3 and Fedora's libtorrent (rb_libtorrent-python3, in the
# manifest: Fedora builds it for each Python). Checked from the repository: this runs before the theme step.
# torrra_out — what an older setup left taken out: its list handed over to the engine first (each torrent, its
# chosen files, what it has already told of), then uv's tool, the Python 3.13 it alone used, its wrapper, its settings.
torrents_cmd() { as_user env KAWA_TORRENTS_LIB="$REPO_DIR/configs/home/.local/lib/fedokawaii/kawa-torrents" python3 "$REPO_DIR/bin/kawa-torrents" "$@"; }
torrra_out() {
  local h=$TARGET_HOME
  if [[ -e $h/.local/share/torrra/torrra.db ]]; then
    torrents_cmd inherit || die "torrra's list could not be read: it stays in ~/.local/share/torrra until this is put right"
  fi
  if [[ -d $h/.local/share/uv/tools/torrra ]]; then
    log "torrra: taken out — kawa-torrents has its place"
    as_user uv tool uninstall torrra >/dev/null 2>&1 || as_user rm -rf -- "$h/.local/share/uv/tools/torrra"
    as_user uv python uninstall 3.13 >/dev/null 2>&1 || true   # (uv's own, kept for torrra alone: libtorrent's wheels stopped there)
  fi
  rm -f /usr/local/bin/kawa-torrra /etc/profile.d/kawa-torrra.sh
  as_user rm -rf -- "$h/.config/torrra" "$h/.cache/torrra" "$h/.local/share/torrra" \
    "$h/.local/share/uv/tool-bin/torrra" "$h/.local/share/pipx/venvs/torrra" "$h/.local/share/pipx/bin/torrra"
  as_user rmdir -- "$h/.local/share/uv/tool-bin" "$h/.local/share/pipx/venvs" "$h/.local/share/pipx/bin" "$h/.local/share/pipx/shared" "$h/.local/share/pipx" 2>/dev/null || true
  local old=$h/.local/bin/torrra
  if [[ -L $old && $(readlink -- "$old") == */@(pipx/venvs|uv/tools)/torrra/* ]]; then as_user rm -f -- "$old"; fi
  return 0
}
torrents_up() {
  torrents_cmd --check >/dev/null || die "the torrents program does not load (Fedora's rb_libtorrent-python3?): $(torrents_cmd --check 2>&1 | tail -n1)"
  torrra_out
}

# ~/downloads as its own btrfs subvolume, so /home's snapshots leave it out: the space of
# a deleted download comes back at once, not when the last snapshot holding it expires.
# Made only while the folder is still empty (and before snapper's /home config exists).
downloads_subvolume() {
  local d=$TARGET_HOME/$DIR_DOWNLOADS mode=755
  [[ $(stat -f -c %T "$TARGET_HOME") == btrfs ]] && command -v btrfs >/dev/null || return 0
  btrfs subvolume show "$d" >/dev/null 2>&1 && return 0
  if [[ -e $d ]]; then
    mode=$(stat -c %a "$d")
    as_user rmdir -- "$d" 2>/dev/null || { log "your downloads folder already holds files — it stays inside /home's snapshots"; return 0; }
  fi
  # made by you (a subvolume is yours to make in your own folder): root touches nothing there
  run as_user btrfs subvolume create "$d"
  as_user chmod "$mode" "$d"; restorecon "$d"
}

s_torrents() {
  # rootless podman needs subordinate user and group IDs (Fedora's installer normally makes
  # them); a range past every one already given out, so it never overlaps another user's
  local f start
  for f in subuid subgid; do
    grep -q "^$TARGET_USER:" "/etc/$f" && continue
    start=$(awk -F: 'BEGIN { m = 100000 } { if ($2 + $3 > m) m = $2 + $3 } END { print m }' "/etc/$f")
    usermod "--add-${f}s" "$start-$((start + 65535))" "$TARGET_USER"
  done
  # linger: your user manager runs without a login too, so update, repair and verify (as
  # root, from a text console as well) can reach your services — Prowlarr, the portals
  loginctl enable-linger "$TARGET_USER"
  user_stop
  # (linger starts your own systemd a moment later: waited for, quietly — that is no failure)
  wait_until 30 test -S "/run/user/$TARGET_UID/bus" || die "your own systemd did not start within 30 s of linger (systemctl status user@$TARGET_UID.service says why)"
  as_user podman system migrate >/dev/null 2>&1 || true      # picks up new sub-IDs
  downloads_subvolume
  torrents_up
  prowlarr_up
}
user_stop() {   # with linger your own systemd runs until shutdown: then it never holds the machine long
  write_file /etc/systemd/system/user@.service.d/fedokawaii.conf <<'EOF'
# installed by setup.sh — with linger, Prowlarr and the portals stop at shutdown: your own
# systemd has 30 s for all of them, then what is left is ended. 30 s, not less: a container
# writing its database needs a moment
[Service]
TimeoutStopSec=30s
EOF
  systemctl daemon-reload
}
# ── the pace of a start and of a shut down ───────────────────────────────────
# From the power button to the login screen nothing waits that need not, and a shut down
# never stands waiting for a service that hangs (fedokawaii-report: BOOT-40…45, SHUT-01…04,
# each over the last ten starts):
# · no wait for the network: NetworkManager-wait-online holds network-online.target until a
#   connection is up (up to a minute) for whatever orders itself after it — here nothing
#   must (no network disk; Prowlarr does without, its quadlet). Disabled, not masked: a unit
#   that wants the target still has it at once (BOOT-43 names what wants it)
# · the makecache timer is masked already (s_dnf); abrt is never installed (Fedora Server
#   brings none, and the manifest adds none); udev settle runs only for what asks for it
#   (multipath, LVM: none here — BOOT-43 says if it ran); dracut's images stay Fedora's
#   host-only ones (this machine's drivers only: amdgpu stays in, the splash draws with it)
# · a service has 15 s to stop (systemd's default is 90 s: a hung one held every shut down a
#   minute and a half), one of yours 10 s — Prowlarr's container 20 s (podman's own 10 s,
#   then its removal); your whole user manager 30 s (user_stop)
# · Btrfs mounted noatime: a read writes nothing (relatime still writes a file's first read
#   of a day — on Btrfs a metadata copy, which also makes every snapshot grow apart)
s_pace() {
  local u=NetworkManager-wait-online.service
  if systemctl cat "$u" >/dev/null 2>&1 && [[ $(systemctl is-enabled "$u" 2>/dev/null) == enabled ]]; then
    run systemctl disable "$u"
  fi
  write_file /etc/systemd/system.conf.d/90-fedokawaii.conf <<'EOF'
# Fedokawaii — a system service has 15 s to stop at a shut down (systemd's default: 90 s), then
# it is ended; one that needs more says so itself (TimeoutStopSec=). From the next start
[Manager]
DefaultTimeoutStopSec=15s
EOF
  write_file /etc/systemd/user.conf.d/90-fedokawaii.conf <<'EOF'
# Fedokawaii — a service of yours has 10 s to stop (Prowlarr 20 s: its own); the
# whole user manager 30 s (user@.service.d/fedokawaii.conf). From the next start
[Manager]
DefaultTimeoutStopSec=10s
EOF
  fstab_noatime
  systemctl daemon-reload
}
# fstab_noatime — every Btrfs line of /etc/fstab with noatime (lib/pace.sh: pace_fstab), checked
# by findmnt before it goes in; each such mount switched now as well (a remount: nothing stops)
fstab_noatime() {
  local new mp t ok=0
  new=$(pace_fstab </etc/fstab) || return 1
  [[ $new == "$(cat /etc/fstab)" ]] && return 0
  # (a real file: findmnt cannot read a pipe — <(…) made every check fail, so the fstab never
  # got noatime)
  t=$(mktemp /etc/.fstab-fedokawaii.XXXXXX) || return 1
  printf '%s\n' "$new" >"$t" && findmnt --verify --tab-file "$t" >/dev/null 2>&1 && ok=1
  rm -f -- "$t"
  ((ok)) || { log "fstab with noatime does not verify (findmnt --verify) — /etc/fstab left as it is"; return 1; }
  printf '%s\n' "$new" | write_file /etc/fstab 0644
  log "fstab: the Btrfs mounts noatime (a read writes nothing)"
  while IFS= read -r mp; do
    [[ $(findmnt -n -o OPTIONS --target "$mp" 2>/dev/null) == *noatime* ]] && continue
    mount -o remount,noatime "$mp" 2>/dev/null || log "$mp takes noatime at the next start (it could not be switched now)"
  done < <(awk '!/^[[:space:]]*#/ && $3 == "btrfs" { print $2 }' /etc/fstab)
}

# ── a clean system and home ──────────────────────────────────────────────────
# What the desktop leaves around is kept small and in its place (fedokawaii-report: CLEAN-…):
# · where programs keep their files: /etc/profile.d/fedokawaii-home.sh (the XDG folders, and
#   CARGO_HOME, the history files… — install_start_dwl puts it in too, with the session that
#   reads it); what an older version left in the old places is moved now (kawa-tidy --move:
#   before rustup, npm or uv next install anything)
# · the journal at most 500 MB (some fifty starts: the report compares the last ten), the crash
#   dumps at most 1 GB, none larger than 1 GB kept (a game's would take minutes to compress as
#   it closes) — named 40-: a file of your own (the handbook's 50-size.conf) comes after, and wins
# · the standard folders: only those the desktop uses (user_dirs)
# Your home's caches and leftovers: kawa-tidy, weekly (its timer: theme.sh and the session)
s_clean() {
  install_home_env
  write_file /etc/systemd/journald.conf.d/40-fedokawaii.conf <<'EOF'
# Fedokawaii — the journal at most 500 MB on disk (about fifty starts). From the next start;
# a file of your own here with a later name (50-size.conf) wins
[Journal]
SystemMaxUse=500M
EOF
  write_file /etc/systemd/coredump.conf.d/40-fedokawaii.conf <<'EOF'
# Fedokawaii — crash dumps at most 1 GB in all; one over 1 GB is noted in the journal, not kept
# (compressing a game's many-GB dump would hold the CPU for minutes as it closes)
[Coredump]
MaxUse=1G
ExternalSizeMax=1G
ProcessSizeMax=1G
EOF
  run journalctl --vacuum-size=500M
  run as_user bash "$REPO_DIR/bin/kawa-tidy" --move
  user_dirs
}
install_home_env() { install -D -m 0644 "$REPO_DIR/configs/setup/fedokawaii-home.sh" /etc/profile.d/fedokawaii-home.sh; }
# user_dirs — your home's folders (lib/common.sh: HOME_DIRS), and xdg-user-dirs told: a program's
# downloads go to ~/downloads, its pictures and videos to ~/captures. The other standard folders
# are set to your home itself, the spec's "none", so no program makes them again; kawa-tidy takes
# one away while it is empty (one with something in it is yours: it stays, and keeps its name).
# The folders first: xdg-user-dirs-update resets an entry whose folder is not there to "none"
user_dirs() {
  local e d
  for d in "${HOME_DIRS[@]}"; do run as_user mkdir -p "$TARGET_HOME/$d"; done
  for e in "${HOME_XDG_NONE[@]}"; do
    d=$TARGET_HOME/${e#*:}
    [[ -d $d && -n $(ls -A -- "$d" 2>/dev/null) ]] && continue
    run as_user xdg-user-dirs-update --set "${e%%:*}" "$TARGET_HOME"
  done
  for e in "${HOME_XDG[@]}"; do run as_user xdg-user-dirs-update --set "${e%%:*}" "$TARGET_HOME/${e#*:}"; done
  run as_user xdg-user-dirs-update
}
# neovim's plugins at the commits of the desktop's own lazy-lock.json (configs/home/.config/nvim:
# tested together, moved only with this toolkit): the missing cloned, the moved checked out, what
# is no longer listed gone. Never anything that floats to a plugin's newest: only the lock moves them
nvim_restore() {
  nvim_seed
  if nvim_at_lock; then run as_user timeout 900 nvim --headless '+Lazy! clean' +qa   # (restore fetches each one: not when all are there)
  else run as_user env "${GIT_ENV[@]}" timeout 900 nvim --headless '+Lazy! restore' '+Lazy! clean' +qa; fi
}
# nvim_seed — each plugin the stick brought (nvim_pins: a bundle at its locked commit) put in neovim's
# lazy/ folder at that commit, on the lock's branch, its origin the plugin's GitHub (where a later
# toolkit's lock may move it); one already at its commit, or with no bundle here, is left as it is
nvim_seed() {
  local name url commit branch dir bundle
  while IFS=" " read -r name url commit branch; do
    dir=$TARGET_HOME/.local/share/nvim/lazy/$name bundle=$(pinned_dir)-git/nvim-$name.bundle
    [[ -f $bundle ]] || continue
    [[ $(as_user git -C "$dir" rev-parse HEAD 2>/dev/null) == "$commit" ]] && continue
    if [[ ! -d $dir/.git ]]; then
      as_user rm -rf "$dir"; as_user mkdir -p "${dir%/*}"
      as_user git -c advice.defaultBranchName=false clone -q --no-checkout "$bundle" "$dir" || { log "neovim's $name: its bundle would not clone"; continue; }
    else as_user git -C "$dir" fetch -q "$bundle" refs/heads/pinned || { log "neovim's $name: its bundle would not fetch"; continue; }; fi
    as_user git -C "$dir" checkout -q -B "$branch" "$commit" && as_user git -C "$dir" remote set-url origin "$url" \
      || log "neovim's $name: not put at its commit from the stick"
  done < <(nvim_pins)
}
s_nvim_plugins() {   # (the config comes first, as the theme will install it: it names the plugins and their commits)
  if [[ ! -f $TARGET_HOME/.config/nvim/init.lua ]]; then
    as_user mkdir -p "$TARGET_HOME/.config/nvim"
    as_user cp -r "$REPO_DIR/configs/home/.config/nvim/." "$TARGET_HOME/.config/nvim/"
  fi
  nvim_restore
}

# s_dev — Python and Rust to learn with (handbook §43), yours, in your home: uv's newest
# CPython (python3.15 in ~/.local/bin, beside Fedora's python3, which the desktop's own
# scripts keep; packages with uv pip, projects with uv init / uv run), and rustup's stable
# Rust with rust-analyzer, clippy and rustfmt (~/.local/share/cargo/bin — CARGO_HOME: on the
# session's PATH and the shell's). Then neovim's servers and debuggers for both (Mason: basedpyright, ruff, debugpy,
# codelldb — rust-analyzer is rustup's). Update moves each of them on; repair adds what is missing.
# (each download bounded: a quarter of an hour for uv's Python, half an hour for Rust's
# toolchain — a server that stalls never holds the run for ever)
s_claude() { AS=as_user claude_user; }   # (lib/claude.sh; vendor/one-md pinned in its PIN)
s_dev() {
  local rc=0
  run as_user timeout 900 uv python install --quiet || rc=1
  if [[ -x $TARGET_HOME/.local/share/cargo/bin/rustup ]]; then run as_user timeout 1800 "$TARGET_HOME/.local/share/cargo/bin/rustup" update || rc=1
  else run as_user timeout 1800 rustup-init -y --no-modify-path --default-toolchain stable --profile minimal \
         -c rust-analyzer,clippy,rustfmt || rc=1; fi   # (as you: CARGO_HOME and RUSTUP_HOME are as_user's, ~/.local/share)
  dev_mason || rc=1
  return "$rc"
}
# Mason's tools, every one of them here (nothing fetches one at a first file, from the
# network, in the background)
MASON_TOOLS="basedpyright ruff debugpy codelldb lua-language-server taplo"
dev_mason() {   # neovim's tools (Mason loaded first — it loads on demand — then :MasonInstall,
                # which waits when headless), and the parsers (config/prefetch.lua lists them):
                # the stick's first, then only the tools still missing installed
  [[ -f $TARGET_HOME/.config/nvim/init.lua ]] || return 0
  nvim_tools_unpack
  local t p missing=() IFS=' '   # (setup's IFS splits no list on spaces)
  for t in $MASON_TOOLS; do   # (one whose venv's Python is gone counts as missing: r_dev)
    p=$TARGET_HOME/.local/share/nvim/mason/packages/$t
    as_user test -d "$p" && { [[ ! -L $p/venv/bin/python ]] || as_user test -e "$p/venv/bin/python"; } || missing+=("$t")
  done
  run as_user env PATH="$TARGET_HOME/.local/share/cargo/bin:$TARGET_HOME/.local/bin:$PATH" "${GIT_ENV[@]}" timeout 900 \
    nvim --headless '+Lazy! load mason.nvim' ${missing[@]:+"+MasonInstall ${missing[*]}"} \
      '+Lazy! load nvim-treesitter' '+lua require("config.prefetch").sync()' +qa
}
# nvim_tools_unpack — the stick's Mason tools and parsers (lib/upstream.sh NVIM_GH_TOOLS), each
# file only where neovim has none yet (what an update moved on stays), the build's home in them
# made yours; a registry it brings counts as fetched now (Mason refreshes one a day old, from GitHub)
nvim_tools_unpack() {
  local a d f fresh=0
  a=$(pinned_dir)/nvim-tools.tar.zst d=$TARGET_HOME/.local/share/nvim
  [[ -f $a ]] || return 0
  as_user test -f "$d/mason/registries/github/mason-org/mason-registry/info.json" || fresh=1
  as_user mkdir -p "$d"
  as_user tar -I zstd -xf "$a" -C "$d" --skip-old-files || { log "neovim's tools from the stick: not unpacked"; return 0; }
  while IFS= read -r f; do as_user sed -i "s|@HOME@|$TARGET_HOME|g" "$f"; done < <(as_user grep -rlIF @HOME@ "$d/mason" "$d/site" 2>/dev/null)
  ((fresh)) && as_user sed -i "s/\"download_timestamp\":[0-9]*/\"download_timestamp\":$(date +%s)/" "$d/mason/registries/github/mason-org/mason-registry/info.json"
  return 0
}
dev_update() {   # update: the CPython uv installed to its newest release, Rust's stable, Mason's tools
  local rc=0
  run as_user timeout 900 uv python upgrade --quiet || rc=1
  if [[ -x $TARGET_HOME/.local/share/cargo/bin/rustup ]]; then run as_user timeout 1800 "$TARGET_HOME/.local/share/cargo/bin/rustup" update || rc=1
  else s_dev || rc=1; fi
  [[ -f $TARGET_HOME/.config/nvim/init.lua ]] && { run as_user env PATH="$TARGET_HOME/.local/share/cargo/bin:$TARGET_HOME/.local/bin:$PATH" "${GIT_ENV[@]}" \
    timeout 900 nvim --headless '+Lazy! load mason.nvim' '+MasonUpdate' "+MasonInstall $MASON_TOOLS" +qa || rc=1; }
  return "$rc"
}

s_groups() { usermod -aG video,render "$TARGET_USER"; input_group_out; }   # (subuids: s_torrents)
# Earlier builds put you in the input group too. Nothing here needs it — logind hands the
# session its keyboard and mouse, the world's seat session has the controller — and while
# you are in it, any program you run can read every key you press. Taken out once, and said;
# put back by hand (a controller no game sees: handbook §21.1), it stays — the record says so
input_group_out() {
  [[ -f $STATE_DIR/input-group-out ]] && return 0
  if [[ " $(id -nG "$TARGET_USER") " == *" input "* ]]; then
    gpasswd -d "$TARGET_USER" input >/dev/null
    log "$TARGET_USER is out of the input group (in it, any program could read every key pressed) — from the next login; a controller no game sees: handbook §21.1"
  fi
  record input-group-out "$(date +%s)"
}

SSHD_DROPIN=/etc/ssh/sshd_config.d/40-fedokawaii.conf
# s_ssh — inbound SSH only where it can be used (lib/net.sh, ssh_wanted): SSH_SERVER=yes and a key
# in authorized_keys. Then on at every boot, keys only (never a password, never root), reachable
# from the LAN alone (the firewall's list); no key, or SSH_SERVER=no: off. The rules stay either
# way: an sshd someone starts by hand asks for keys too
s_ssh() {
  command -v sshd >/dev/null || { log "no sshd on this machine: nothing to set"; return 0; }
  printf '%s\n' "# $SSHD_DROPIN — fedokawaii: keys only" \
    "PasswordAuthentication no" "KbdInteractiveAuthentication no" "PermitRootLogin no" "X11Forwarding no" \
    | write_file "$SSHD_DROPIN" 0600
  sshd -t || { rm -f "$SSHD_DROPIN"; die "sshd refuses its configuration (sshd -t, above) — $SSHD_DROPIN taken out"; }
  if ssh_wanted; then
    systemctl enable sshd.service && { systemctl reload-or-restart sshd.service; }
  else
    systemctl disable --now sshd.service 2>/dev/null || true
  fi
}
# s_network — every door as configs/setup/net-allow.list says, and the settings around them (lib/net.sh)
s_network() { net_firewall; net_sysctl; net_dns; }

s_theme() {
  [[ -f $STATE_DIR/with-theme ]] || { log "theme not requested (menu → Theme, any time)"; return 0; }
  run bash "$REPO_DIR/theme.sh" --user "$TARGET_USER"
}
s_gate() {
  # from here on repair may run too (do_repair): everything is installed, only the login waits
  : >"$STATE_DIR/gate-reached"
  # packages left twice by a transaction a power cut stopped (a restart mid-phase): the older go
  tidy_duplicates || log "dnf could not tidy packages installed twice — verify names them"
  # (a driver package phase 2 could not install, or a device plugged in since: tried again —
  # so is the part that comes from GitHub and may not have come: the file dialog)
  s_hardware_setup
  tfc_current || s_filechooser
  syncplay_current || s_syncplay
  localsend_current || s_localsend
  blesh_current || s_blesh
  [[ -x $FIXER ]] && as_user "$FIXER" status --home "$TARGET_HOME" >/dev/null 2>&1 || s_fixer
  # (and neovim's plugins: 3.09 is done once nvim has run, even when GitHub let some clones
  # fail — then only nvim itself fetches them again; repair cannot run before the build ends)
  if ! nvim_at_lock; then
    contained r_nvim
    ((CONTAINED_RC == 0)) || log "neovim's plugins could not be fetched yet (why: above, or $LOG_FILE)"
  fi
  # what the build's own steps left that nothing needs (a swap's, a build's dependencies) goes
  # before the check, not after it: the check would warn about them, and finalize takes them anyway
  local gate_want; mapfile -t gate_want < <(manifest_all "$(cat "$STATE_DIR/gpu" 2>/dev/null || echo amd)")
  manifest_mark "${gate_want[@]}"
  dnf_unneeded_out || log "dnf could not take out what nothing needs any more — verify names it"
  # (a service a package switched on by itself, iscsid.socket on Fedora 45: the check should find nothing)
  local fights why
  while IFS='|' read -r fights why; do
    [[ -n $fights ]] || continue
    log "$fights fights $why — switched off"; systemctl disable --now "$fights" >>"$LOG_FILE" 2>&1 || true
  done < <(hy_services)
  # the last check: what it finds is repaired here and now — the same fixes as fedokawaii
  # repair — and checked again; only what is still wrong after that stops setup
  if ! run bash "$REPO_DIR/verify.sh" --pre-finalize; then
    local net=1
    log "verify found problems (above) — setup repairs them now, as fedokawaii repair would, and checks again"
    online || { net=0; log "offline: only what needs no network is repaired"; }
    heal_all "$net"
    run bash "$REPO_DIR/verify.sh" --pre-finalize \
      || die "verify still finds problems after repairing (above): each line says what to do — then run setup again (it resumes here)"
    ok "repaired: verify passes now"
  fi
}

# snapshots kept within bounds for a machine left alone for months: ranges, so the clean-up
# removes more when space runs low (FREE_LIMIT: a fifth of the disk stays free), hourly ones
# for a few hours, daily ones for a week, at most two monthly ones, none for years — so a
# deleted file's space comes back within two months at most (sooner when space runs low)
# snapper_has NAME — snapper has a config NAME: its file, which is what snapper keeps (read
# directly: list-configs is a table whose layout changes between snapper versions)
snapper_has() { [[ -f /etc/snapper/configs/$1 ]]; }
# snapper_configs — the configs for / and, when it is Btrfs, /home (setup's end, and repair).
# Without D-Bus, here and in snapper_limits: both commands run `systemctl enable --now` on the
# timeline's timer, and from inside snapperd the policy refuses its daemon-reload (an SELinux denial
# each, and the timer not started); labels and later snapshots are the same (r28-f06c)
snapper_configs() {
  snapper_has root || run snapper --no-dbus -c root create-config / || return 1
  if [[ $(findmnt -no FSTYPE /home) == btrfs ]]; then
    snapper_has home || run snapper --no-dbus -c home create-config /home || return 1
  fi
  return 0
}
# snapper_limits — and the hourly timeline for your files only: once /home has snapshots of its
# own (the flat layout) the system's timeline is off — it changes only through packages and
# updates, each snapshotted around itself; before that, its hourly ones hold your files too
snapper_limits() {
  local c tl
  for c in root home; do
    snapper_has "$c" || continue
    tl=yes; [[ $c == root ]] && snapper_has home && tl=no
    run snapper --no-dbus -c "$c" set-config TIMELINE_CREATE=$tl NUMBER_LIMIT=4-20 NUMBER_LIMIT_IMPORTANT=4-10 TIMELINE_LIMIT_HOURLY=2-8 \
      TIMELINE_LIMIT_DAILY=2-7 TIMELINE_LIMIT_WEEKLY=0 TIMELINE_LIMIT_MONTHLY=0-2 TIMELINE_LIMIT_YEARLY=0 FREE_LIMIT=0.2
  done
  # a snapperd already up keeps the configs it read at its start: "Unknown config" for a new one
  run systemctl try-restart snapperd.service || log "snapperd could not be restarted — sudo systemctl status snapperd says why; repair tries again"
  # your files' snapshots readable by you (fedokawaii → snapshots → a file, back browses them as you, no
  # password): /home/.snapshots, 0750 root's as snapper makes it, given your group — read and
  # gone through, never written (the snapshots are read-only); never snapper's ALLOW_USERS,
  # which would let anything running as you delete them too
  # (not fatal: only "a file, back" needs it, and verify names it — repair's steps after this one
  # still run: snap_hooks, the layout, the guard)
  if snapper_has home && [[ -d /home/.snapshots ]]; then
    run chgrp "$(id -gn "$TARGET_USER")" /home/.snapshots && run chmod 0750 /home/.snapshots \
      || log "your files' snapshots could not be given your group (/home/.snapshots) — fedokawaii → snapshots → a file, back cannot read them; verify names it, repair tries again"
  fi
  return 0
}

# s_scrub — once a month, every block of the Btrfs file system read back and checked
# against its checksum (btrfs scrub): a disk that starts to fail shows up long before a file
# is lost, in a notice kept until clicked (scrub_said) and in verify. Idle I/O priority, so the
# desktop never waits on it.
s_scrub() {
  [[ $(findmnt -no FSTYPE / 2>/dev/null) == btrfs ]] || { log "/ is not Btrfs — no scrub"; return 0; }
  write_file /etc/systemd/system/fedokawaii-scrub.service <<'UNIT'
# installed by setup.sh — the monthly check of the Btrfs file system (handbook §38.2)
[Unit]
Description=Fedokawaii: read every block of the Btrfs file system and check it (btrfs scrub)
ConditionPathIsMountPoint=/

[Service]
Type=oneshot
# -B: wait for the end (so the journal has the result) · -c 3: idle I/O, the desktop first
ExecStart=/usr/bin/btrfs scrub start -B -c 3 /
ExecStopPost=/usr/bin/bash /usr/local/lib/fedokawaii/setup.sh --scrub-said
Nice=19
UNIT
  write_file /etc/systemd/system/fedokawaii-scrub.timer <<'UNIT'
# installed by setup.sh — once a month, at a random hour of its first day (Persistent: a
# machine that was off then catches up at its next start)
[Unit]
Description=Fedokawaii: the monthly Btrfs scrub

[Timer]
OnCalendar=monthly
RandomizedDelaySec=1d
Persistent=true

[Install]
WantedBy=timers.target
UNIT
  systemctl daemon-reload
  systemctl enable --now fedokawaii-scrub.timer
}
scrub_said() {   # what a scrub found, said once, only when it found something (the scrub's unit, at its end)
  local sc bad
  sc=$(btrfs scrub status / 2>/dev/null) || return 0
  [[ $sc == *"Error summary"* && $sc != *"no errors found"* ]] || return 0
  bad=$(sed -n 's/^ *Uncorrectable: *\([0-9]*\).*/\1/p' <<<"$sc" | sed -n 1p)
  if ((${bad:-0} > 0)); then
    as_user kawa-foryou add disk-damage "the disk's check found $bad damaged places" "copy what you keep to another drive now: quick settings → backup"
  else
    as_user kawa-foryou add disk-damage "the disk's check repaired damage" "the disk or the memory may be failing: make a backup soon: quick settings → backup"
  fi
}
# s_smart — smartd watches every drive's own health data (SMART): a drive that starts to fail
# (reallocated sectors, a failing self-assessment, an NVMe critical warning) is said once, in a
# notice kept until clicked (smart_said), long before a file is lost. Idle: it wakes every 30 min.
s_smart() {
  install -m 0755 "$REPO_DIR/configs/setup/kawa-smartsaid" /usr/local/sbin/kawa-smartsaid
  write_file /etc/smartmontools/smartd.conf <<'CONF'
# installed by setup.sh — every drive, every health attribute (-a), the SMART tests' automatic
# offline collection on (-o on), a sleeping drive left asleep (-n standby), no mail (-m <nomailer>):
# the warning goes to the desktop (kawa-smartsaid → setup.sh --smart-said)
DEVICESCAN -a -o on -n standby,q -m <nomailer> -M exec /usr/local/sbin/kawa-smartsaid
CONF
  systemctl enable --now smartd.service
}
smart_said() {   # what smartd found (its environment), as a notice kept until clicked
  [[ -n ${SMARTD_MESSAGE:-} ]] || return 0
  as_user kawa-foryou add "drive-${SMARTD_FAILTYPE:-health}" "a drive reports a problem (${SMARTD_DEVICE:-unknown})" "${SMARTD_MESSAGE:0:160} · make a backup now: quick settings → backup"
}
# s_jellyfin — the media server (lib/manifest.sh, port 8096 LAN only: configs/setup/net-allow.list).
# Films, series and anime live in ~/media; the service user reads them through an ACL (search
# only on the home itself, read on ~/media, default entries so new files follow), the rest of the
# home stays closed. Started, never configured: the first-run wizard is the owner's (S190)
s_jellyfin() {
  pkg_installed jellyfin || return 0
  local d
  for d in films series anime; do as_user mkdir -p "$TARGET_HOME/media/$d"; done
  as_user tee "$TARGET_HOME/media/README.txt" >/dev/null <<'TXT'
Jellyfin reads this folder. One folder per title, the year in brackets:
  films/Spirited Away (2001)/Spirited Away (2001).mkv
  series/Cowboy Bebop (1998)/Season 01/Cowboy Bebop S01E01.mkv   (specials: Season 00)
  anime/ the same as series
Subtitles sit next to the video, named like it plus a language code and, if needed, a flag:
  Spirited Away (2001).en.srt   Spirited Away (2001).ar.srt
  Spirited Away (2001).en.forced.srt   Spirited Away (2001).en.sdh.srt
  anime keeps its .ass files, named the same way.
Open http://localhost:8096 (the TV and phone: this PC's address, port 8096).
TXT
  setfacl -m u:jellyfin:x "$TARGET_HOME"
  setfacl -R -m u:jellyfin:rX "$TARGET_HOME/media"
  setfacl -R -d -m u:jellyfin:rX "$TARGET_HOME/media"
  # the server sees nothing of the home but ~/media: the ACL above lets it through the home, and every folder there
  # that others may enter (~/.config, ~/.local and the like) would be open to it (sec1); an empty /home, the media folder in it
  # read-only (systemd.exec: ProtectHome=tmpfs is for this, with BindReadOnlyPaths=; its "-": a ~/media deleted never
  # stops the server; man page of systemd 262, read 23 Nov 2026)
  local unit=/etc/systemd/system/jellyfin.service.d/60-fedokawaii.conf want
  want=$(printf '%s\n' "# installed by setup.sh — Jellyfin sees only the media folder of the home" "[Service]" "ProtectHome=tmpfs" "BindReadOnlyPaths=-$TARGET_HOME/media")
  if [[ $(cat "$unit" 2>/dev/null) != "$want" ]]; then
    write_file "$unit" <<<"$want"; systemctl daemon-reload; systemctl try-restart jellyfin.service || true
  fi
  systemctl enable --now jellyfin.service
  # the wizard over the API: user dia, no password (LAN only), three libraries, VAAPI
  install -m 0755 "$REPO_DIR/configs/setup/kawa-jellyfin-wizard" /usr/local/sbin/kawa-jellyfin-wizard
  /usr/local/sbin/kawa-jellyfin-wizard "$TARGET_HOME" || warn "jellyfin wizard did not finish; run kawa-jellyfin-wizard $TARGET_HOME"
}
# s_report — the machine's health in one file (fedokawaii-report: ~/fedokawaii-report.txt),
# made by itself once, at the first start of the finished desktop: it waits for your session,
# reads everything (the install, verify, the journal, the session's parts, the network)
# and leaves the verdict at the file's top. Again at any time: `fedokawaii report`.
# Once only: the marker it leaves when it ends (/var/lib/fedokawaii/report-first.done) keeps it
# from the starts after. Type=exec: however long it waits for you, the start itself is over.
s_report() {
  write_file /etc/systemd/system/fedokawaii-report.service <<'UNIT'
# installed by setup.sh — the health report, once, at the first start of the finished desktop
[Unit]
Description=Fedokawaii: the health report after the first start (~/fedokawaii-report.txt)
After=graphical.target network-online.target
Wants=network-online.target
ConditionPathExists=!/var/lib/fedokawaii/report-first.done

[Service]
Type=exec
ExecStart=/usr/local/bin/fedokawaii-report --boot
Nice=10
# (its theme round trip starts the session's new swaybg: it outlives the report)
KillMode=process

[Install]
WantedBy=graphical.target
UNIT
  systemctl daemon-reload
  systemctl enable --quiet fedokawaii-report.service
}
snap_hooks() {   # pre/post snapshots around every dnf transaction
  install -m 0755 "$REPO_DIR/configs/setup/kawa-snap" /usr/local/sbin/kawa-snap
  write_file /etc/dnf/libdnf5-plugins/actions.d/fedokawaii-snapper.actions <<'EOF'
# pre/post snapper snapshots around every dnf transaction (libdnf5-plugin-actions); dnf's
# own process id is passed, so each snapshot is named by the command that made it
pre_transaction::::/usr/local/sbin/kawa-snap pre ${pid}
post_transaction::::/usr/local/sbin/kawa-snap post ${pid}
EOF
  restorecon -R /usr/local/sbin /etc/dnf
  snap_boot
}
# s_layout — the disk's flat layout (configs/setup/fedokawaii-split; .claude/notes/update-design.md §3):
# /home, /var/log, the updater's memory and the snapshots subvolumes of their own beside root, so
# bringing the system back never takes them back in time. A disk still in the installer's one-
# subvolume layout gets the split armed (after a snapshot): the next start makes it, offline,
# before the login — never twice for a split put back, until the toolkit's split is a new one.
# Once flat, the old copies the new mounts hide are removed — always in a later start than the
# one that made them
s_layout() {
  local f=/var/lib/fedokawaii/split.failed st
  # (each write checked: repair calls this under ||, where errexit is off)
  install -m 0755 "$REPO_DIR/configs/setup/fedokawaii-split" /usr/local/sbin/fedokawaii-split || return 1
  write_file /etc/systemd/system/fedokawaii-split.service <<'UNIT' || return 1
# installed by setup.sh — the disk's flat layout, made once in systemd's offline mode
# (systemd.offline-updates(7)): /system-update points at /var/lib/fedokawaii/split
[Unit]
Description=fedokawaii: the disk's new layout (once, before the login)
Documentation=file:/usr/local/sbin/fedokawaii-split
DefaultDependencies=no
Requires=sysinit.target
After=sysinit.target system-update-pre.target
Before=system-update.target shutdown.target
Conflicts=shutdown.target
ConditionPathIsSymbolicLink=/system-update

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/fedokawaii-split run
FailureAction=reboot
UNIT
  # (the first start on the flat layout: /home's own snapper config, there before the first report)
  write_file /etc/systemd/system/fedokawaii-home-snapshots.service <<UNIT || return 1
# installed by setup.sh — /home's snapshots, once it is a subvolume of its own
[Unit]
Description=Fedokawaii: /home's snapper config, after the disk's new layout
ConditionPathIsMountPoint=/home
ConditionPathExists=!/etc/snapper/configs/home
ConditionKernelCommandLine=!systemd.volatile
After=local-fs.target
Before=fedokawaii-report.service

[Service]
Type=oneshot
ExecStart=/usr/bin/bash $TOOLKIT/setup.sh --home-snapshots

[Install]
WantedBy=multi-user.target
UNIT
  systemctl is-enabled --quiet fedokawaii-home-snapshots.service || systemctl enable --quiet fedokawaii-home-snapshots.service || return 1
  mkdir -p /etc/systemd/system/system-update.target.wants \
    && ln -sfn ../fedokawaii-split.service /etc/systemd/system/system-update.target.wants/fedokawaii-split.service || return 1
  restorecon -R /usr/local/sbin /etc/systemd/system 2>/dev/null || true
  systemctl daemon-reload || return 1
  st=$(/usr/local/sbin/fedokawaii-split state) || { log "the disk's layout could not be read (sudo fedokawaii-split state says why)"; return 1; }
  case $st in
    flat*)  { snapper_configs && snapper_limits; } || return 1   # (/home's own snapshots, now that it is a subvolume)
            [[ $st != *old* ]] || run /usr/local/sbin/fedokawaii-split clean ;;
    armed)  log "the disk's new layout is made at the next start (a minute or two before the login)" ;;
    nested)
      if [[ -s $f && $(sed -n 2p "$f") == "$(sha256sum </usr/local/sbin/fedokawaii-split)" ]]; then
        log "the disk's new layout was put back at its last try ($(sed -n 1p "$f" | cut -d' ' -f3-)) — nothing to do: the next toolkit tries again"; return 0
      fi
      ( snapshot_before "the disk's new layout" important ) || return 1
      run /usr/local/sbin/fedokawaii-split arm ;;
  esac
}
# snap_boot — the snapshots in the boot menu (grub-btrfs, handbook §37.5): the newest ten
# "before" points (dnf's pre, update's, repair's, the baseline — no post, no hourly), each
# started on a layer in memory over the read-only snapshot (systemd.volatile=overlay: the
# initrd's systemd-volatile-root): the system boots and works exactly as it was — the
# desktop, the login, every program — and nothing done there is kept (the session says so:
# autostart.sh); the list made again by kawa-snap after each dnf run and snapshot, and after
# snapper's daily clean-up — no grub-btrfsd daemon watching
snap_boot() {
  local t
  [[ -x /etc/grub.d/41_snapshots-btrfs ]] || { log "grub-btrfs is not installed — no snapshots in the boot menu until it is (update or repair)"; return 0; }
  t=$(findmnt --fstab -no OPTIONS / 2>/dev/null | tr ',' '\n' | sed -n 's/^subvol=\/\{0,1\}//p' | sed -n 1p)
  t=${t:-root}
  write_file /etc/default/grub-btrfs/config <<EOF
# installed by setup.sh — the boot menu's snapshots (grub-btrfs; handbook §37.5)
GRUB_BTRFS_SUBMENUNAME="snapshots: the system as it was"
GRUB_BTRFS_TITLE_FORMAT=("date" "description")
GRUB_BTRFS_LIMIT="10"
GRUB_BTRFS_SHOW_SNAPSHOTS_FOUND="false"
GRUB_BTRFS_SHOW_TOTAL_SNAPSHOTS_FOUND="false"
GRUB_BTRFS_IGNORE_SPECIFIC_PATH=("$t" "$t.old" "$t.new" "$t.copy")
GRUB_BTRFS_IGNORE_PREFIX_PATH=("var/lib/containers" "$t/var/lib/containers" "$t.old.d" "home/.snapshots")
GRUB_BTRFS_IGNORE_SNAPSHOT_TYPE=("post")
GRUB_BTRFS_IGNORE_SNAPSHOT_DESCRIPTION=("timeline")
GRUB_BTRFS_SNAPSHOT_KERNEL_PARAMETERS="systemd.volatile=overlay"
GRUB_BTRFS_GRUB_DIRNAME="/boot/grub2"
GRUB_BTRFS_MKCONFIG=/usr/sbin/grub2-mkconfig
GRUB_BTRFS_SCRIPT_CHECK=grub2-script-check
EOF
  # a snapshot started from the menu has a layer in memory for its root: nothing for
  # systemd-remount-fs to remount by fstab's line (it would fail, and the boot be "degraded")
  write_file /etc/systemd/system/systemd-remount-fs.service.d/fedokawaii.conf <<'EOF'
# installed by setup.sh — a snapshot started from the boot menu (systemd.volatile=overlay)
# has nothing to remount: its root is a layer in memory over the snapshot
[Unit]
ConditionKernelCommandLine=!systemd.volatile=overlay
EOF
  write_file /etc/systemd/system/snapper-cleanup.service.d/fedokawaii.conf <<'EOF'
# installed by setup.sh — the boot menu's snapshots listed again after the clean-up
[Service]
ExecStartPost=-/usr/local/sbin/kawa-snap boot
EOF
  systemctl daemon-reload
  systemctl disable --now grub-btrfsd.service >/dev/null 2>&1 || true   # (kawa-snap does its job)
  run /usr/local/sbin/kawa-snap boot || log "the boot menu's snapshots could not be listed (the line above says why)"
}

s_finalize() {
  install_toolkit                                  # (once more: a run that never rebooted)
  systemctl enable greetd.service
  systemctl set-default graphical.target
  restorecon -R "$TARGET_HOME" /usr/local
  # snapshots: config for / (and /home), timers, and pre/post around every dnf transaction
  snapper_configs
  snapper_limits
  systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
  systemctl enable --now fstrim.timer              # weekly TRIM (Fedora's preset, made explicit)
  s_scrub                                          # the monthly Btrfs scrub
  s_smart                                          # smartd: a failing drive said at once
  s_jellyfin                                       # the media server, ~/media, LAN only
  s_report                                         # the health report, after the first start
  # the tidying before the baseline (a snapshot would keep every cached download for good) and
  # before the snapshot hooks (its autoremove is no change worth a snapshot); none of it can
  # stop a finished build
  dnf_unneeded_out || true
  clean_caches || true
  snap_hooks
  guard_hooks                                      # (lib/guard.sh: every dnf transaction checked, and followed up)
  run snapper -c root create -d "fedokawaii baseline"     # no cleanup algorithm: kept until you delete it
  /usr/local/sbin/kawa-snap boot >/dev/null 2>&1 || true  # (the baseline in the boot menu's snapshots)
  s_layout || log "the disk's layout: not done (the line above says why) — repair tries again"
  record setup-done "$(date +%s)"                  # (the menu's title: "set up 17 Oct")
  record_snapshots                                 # (the menu's count: the baseline included)
  # the phase, then the resume unit, go last: should anything above fail, the next start
  # carries on here (holding greetd back meanwhile, its Conflicts=). "done" is written before
  # the unit goes: taking away the unit this very run may be part of can end the run with it
  # (seen on the real machine: TERM straight after) — the build is complete by then. (So the
  # baseline still holds both: a rollback to it ends the build once more at its next start.)
  set_phase 'done'
  remove_resume_unit
  # (the clone goes after the final check, at the very end of phase3: this run may still be
  # reading its scripts from it)
}
dnf_unneeded_out() {   # dependencies nothing needs any more (a build step's, a swap's): taken out
  local list
  list=$(hy_unneeded)
  [[ -n $list ]] || return 0
  log "no longer needed by anything: $(tr '\n' ' ' <<<"$list")"
  run dnf -y autoremove
}

# clone_done — the very last thing a build, an update or a repair does: the folder it was
# started from (your clone of the project, or where you unpacked a download) goes — the
# toolkit holds all of it now, and `fedokawaii copy` makes a working copy whenever you want to
# change something — with the download it came from (NAME.zip or NAME.tar.gz beside it or in
# ~/downloads, unless that one is newer) and the folder it stood in when that is left empty.
# Nothing of yours goes with it:
#   · anything that may be your own — files that differ from the toolkit, a fedokawaii.conf
#     changed after the run read it, in git a change, an untracked file, a stash, a commit on
#     any branch or a tag not on GitHub — and the whole folder is first packed into
#     ~/.local/state/fedokawaii/started-from-TIME.tar.gz (should that fail, nothing is removed)
#   · a folder that is not the project's alone (other things beside the project's files, as
#     when a download was unpacked straight into ~/downloads): only the project's own files go
#   · never: a working copy (`fedokawaii copy`'s, or git with other worktrees), a standard
#     folder, a mount point, the toolkit, anything outside your home
# Everything is removed as you, never as root: nothing can lead it outside your home.
clone_done() {
  local d=${STARTED_FROM:-} why="" a parent name pack own=() other=() e
  if [[ -z $d ]]; then
    d=$(head -n1 "$STATE_DIR/started-from" 2>/dev/null) || return 0
  fi
  rm -f "$STATE_DIR/started-from"; STARTED_FROM=""
  [[ -n $d && -d $d && ! -L $d && $d == "$TARGET_HOME"/?* && $d != "$TOOLKIT" ]] || return 0
  [[ -f $d/setup.sh && -f $d/fedokawaii.sh && -f $d/lib/manifest.sh ]] || return 0
  if home_folder "${d#"$TARGET_HOME"/}"; then
    log "${d/#$TARGET_HOME/\~} kept: it is one of your standard folders — the project's files in it are yours to tidy"; return 0
  fi
  if mountpoint -q -- "$d" || [[ -n $(find "$d" -mindepth 1 -xdev -type d -exec mountpoint -q {} \; -print -quit 2>/dev/null) ]]; then
    log "${d/#$TARGET_HOME/\~} kept: a drive is mounted in it"; return 0
  fi
  if [[ $d == "$TARGET_HOME/$DIR_DOJO/fedokawaii" || -f $d/.git/fedokawaii-conf-base ]]; then
    log "${d/#$TARGET_HOME/\~} kept: it is your working copy (fedokawaii copy)"; return 0
  fi
  # (moved, another worktree of it would lose its way: kept where it is)
  if [[ -e $d/.git ]] && (($(as_user git -C "$d" worktree list 2>/dev/null | wc -l) > 1)); then
    log "${d/#$TARGET_HOME/\~} kept: git has other worktrees of it"; return 0
  fi
  # a clone of GitHub's repository (git knows its origin) becomes ~/dojo/fedokawaii — the one
  # clone fedokawaii pull keeps current, never cloned again by hand (fedokawaii --adopt, as you:
  # an older working copy there packed first; its address set to the public repository's, no
  # token). ~/dojo/fedokawaii a clone already: this one goes, below
  if [[ -d $d/.git && ! -L $d/.git ]] && as_user git -C "$d" remote get-url origin >/dev/null 2>&1 \
     && as_user /usr/local/bin/fedokawaii --adopt "$d"; then
    [[ $REPO_DIR != "$d" ]] || REPO_DIR=$TOOLKIT
    return 0
  fi
  # what stands in it: the project's own entries (PROJECT_TOP, lib/common.sh), and anything else
  local -A top=()
  for e in "${PROJECT_TOP[@]}"; do top[$e]=1; done
  while IFS= read -r -d '' e; do
    e=${e##*/}
    if [[ -v top[$e] ]]; then own+=("$e"); else other+=("$e"); fi
  done < <(find "$d" -mindepth 1 -maxdepth 1 -print0)
  # (a clone: what install_toolkit leaves out by design is no difference, and git's checks below still hold those files)
  local round_only=()
  if [[ -e $d/.git ]]; then for e in "${ROUND_ONLY[@]}"; do round_only+=(--exclude="${e##*/}"); done; fi
  if [[ -n $(find "$d" -path "$d/.git" -prune -o ! -type f ! -type d -print -quit) ]]; then why="it holds links"
  elif ! cmp -s "$d/fedokawaii.conf" "$STATE_DIR/conf-from-copy.conf" && ! cmp -s "$d/fedokawaii.conf" "$TOOLKIT/fedokawaii.conf"; then
    why="its fedokawaii.conf changed after this run read it"
  elif [[ -n $(diff -rq --exclude=.git --exclude=__pycache__ --exclude=fedokawaii.conf "${round_only[@]}" "$d" "$TOOLKIT" 2>&1) ]]; then
    why="it differs from the toolkit"
  elif [[ -e $d/.git ]]; then
    if [[ -n $(as_user git -C "$d" status --porcelain --untracked-files=normal -- . ':!fedokawaii.conf' 2>&1) ]]; then why="git has changes in it"
    elif [[ -n $(as_user git -C "$d" stash list 2>&1) ]]; then why="git has a stash in it"
    elif [[ $(as_user git -C "$d" rev-list --count --branches --tags --not --remotes 2>/dev/null || echo x) != 0 ]]; then why="git has commits or tags not on GitHub"
    fi
  fi
  # the download it came from (taken before the folder goes): only one fetched before the folder was
  # unpacked. The folder's change time says when that was: unzip and tar set its modified time back
  # to the commit's, but nothing can set its change time back
  name=${d##*/} parent=${d%/*}
  local downloads=() unpacked
  unpacked=$(stat -c %Z -- "$d")
  for a in "$parent/$name".{zip,tar.gz,tgz} "$TARGET_HOME/$DIR_DOWNLOADS/$name".{zip,tar.gz,tgz}; do
    [[ -f $a && ! -L $a ]] && (($(stat -c %Y -- "$a") <= unpacked)) && downloads+=("$a")
  done
  if [[ -n $why ]]; then
    pack=$TARGET_HOME/.local/state/fedokawaii/started-from-$(date +%Y%m%d-%H%M%S).tar.gz
    if ! as_user mkdir -p "${pack%/*}" || ! as_user tar -czf "$pack" -C "$parent" -- "$name" 2>>"$LOG_FILE"; then
      as_user rm -f -- "$pack"
      log "${d/#$TARGET_HOME/\~} kept: $why, and it could not be packed first (is the disk full?) — delete it yourself when you are done with it"
      return 0
    fi
    log "${d/#$TARGET_HOME/\~}: $why — the whole folder is kept, packed, in ${pack/#$TARGET_HOME/\~}"
  fi
  # (this run started from it: whatever it still reads comes from the toolkit from here on —
  # bash keeps reading this script from the file it opened, gone or not)
  [[ $REPO_DIR != "$d" ]] || REPO_DIR=$TOOLKIT
  if ((${#other[@]})); then
    # not the project's alone: its own entries go, the rest stays where it is
    (cd "$d" && as_user rm -rf --one-file-system -- "${own[@]}") \
      || { log "${d/#$TARGET_HOME/\~}: the project's files could not all be removed — delete them yourself"; return 0; }
    printf -v e '%s, ' "${other[@]:0:5}"
    log "${d/#$TARGET_HOME/\~}: the project's files removed; the rest is yours and stays (${e%, }$( ((${#other[@]} > 5)) && echo ' …'))"
    return 0
  fi
  as_user rm -rf --one-file-system -- "$d" || { log "${d/#$TARGET_HOME/\~} could not be removed — delete it yourself"; return 0; }
  log "${d/#$TARGET_HOME/\~} removed: the toolkit has all of it (a terminal still inside it: cd ~)"
  for a in "${downloads[@]}"; do
    as_user rm -f -- "$a" && log "${a/#$TARGET_HOME/\~} removed: the download it came from"
  done
  # the folder it stood in, now empty: gone too — never your home, a hidden one, or one of
  # the desktop's standard folders (~/downloads, ~/dojo…, ~/Drives — never Desktop, Public or
  # Templates: none on this desktop, user_dirs)
  { [[ ${parent##*/} == .* ]] || home_folder "${parent##*/}"; } && return 0
  if [[ $parent != "$TARGET_HOME" && -d $parent && ! -L $parent && -z $(ls -A -- "$parent") ]]; then
    as_user rmdir -- "$parent" && log "${parent/#$TARGET_HOME/\~} removed: empty once it was gone"
  fi
  return 0
}

# clean_caches — what a build, an update or a repair leaves behind and nothing reads again:
# dnf's downloaded packages; pip's and npm's download caches (neovim's language
# servers: fetched again if ever needed); the toolkit's half-made copies and the temp folders
# of runs a power cut stopped; Prowlarr's images it no longer runs; and the theme's backups
# of your replaced files beyond the newest ten runs. Never what is used: dnf's metadata, the
# sources dwl and the file dialog are rebuilt from, the plugins
clean_caches() {
  local f n
  run dnf clean packages >/dev/null 2>&1 || true
  # (as you: in your home root never deletes through a path you could have made a link)
  as_user rm -rf --one-file-system -- "$TARGET_HOME/.cache/pip" "$TARGET_HOME/.npm/_cacache" "$TARGET_HOME/.npm/_npx" 2>/dev/null || true
  rm -rf -- /root/.cache/pip 2>/dev/null
  for f in "${TMPDIR:-/var/tmp}"/fedokawaii.*; do
    [[ -d $f && $f != "${KAWA_TMP:-}" ]] && rm -rf -- "$f"
  done
  toolkit_back; rm -rf -- "$TOOLKIT.new" "$TOOLKIT.old"
  as_user podman image prune -f >/dev/null 2>&1 || true
  n=$(prune_theme_backups as_user)                  # (as you: nothing can lead root elsewhere)
  f=$TARGET_HOME/.local/state/fedokawaii/backup
  ((n)) && log "the theme's $n oldest backup folder(s) removed (the newest $THEME_BACKUPS_KEPT kept: ${f/#$TARGET_HOME/\~})"
  return 0
}

phase3() {
  wait_for_network; tidy_after_cut
  step "3.01 build dependencies"                       s_build
  step "3.02 dwl $DWL_TAG (pinned commit)"             s_dwl
  step "3.03 login: greetd + kawa-greet + SELinux"        s_session
  step "3.04 desktop stack"                            s_desktop
  step "3.04b the pace of a start and a shut down"      s_pace
  step "3.04c a clean system and home"                 s_clean
  step "3.05 fonts, icons, toolkit themes"             s_look
  step "3.06 applications"                             s_apps
  step "3.06b virtual machines (libvirt, KVM, UEFI, TPM)" s_virt
  step "3.07 upstream binaries (checksummed)"          s_upstream
  step "3.07b file dialog: yazi (termfilechooser ${TFC_TAG:-})" s_filechooser
  step "3.07b2 notices: mako ${MAKO_TAG:-} (pinned, the desktop's frame)" s_mako
  step "3.07b2a terminal: foot ${FOOT_TAG:-} (pinned, its font escape)" s_foot
  step "3.07b3 files: yazi ${YAZI_TAG:-} (pinned, the desktop's pop-ups)" s_yazi
  step "3.07b4 pairing: bluetui ${BLUETUI_TAG:-} (pinned, a name whole)" s_bluetui
  step "3.07b5 monitor: btop ${BTOP_TAG:-} (pinned, a value whole)" s_btop
  step "3.07c Syncplay $SYNCPLAY_TAG (pinned commit, no window)" s_syncplay
  step "3.07e ble.sh ${BLESH_COMMIT:0:7} (pinned commit: the shell's typing)" s_blesh
  step "3.08 Prowlarr + torrents (wired together)"     s_torrents
  step "3.09 neovim's plugins (at the lock's commits)" s_nvim_plugins
  step "3.09b Python (uv) and Rust (rustup) to learn with" s_dev
  step "3.09c Claude Code: one-md, the addendum, his permission default" s_claude
  step "3.10 the play world: asobi (Steam, Bottles)"   s_asobi
  step "3.11 groups"                                   s_groups
  step "3.12 theme (only if chosen)"                   s_theme
  step "3.12b one kernel (the newest)"                 one_kernel
  step "3.13 verify gate"                              s_gate
  step "3.14 enable login, snapshots, baseline"        s_finalize
  VERIFY_HEALTH=warn bash "$REPO_DIR/verify.sh" || die "final verification failed — see above"   # (the disk's health: said, not the build's to mend)
  clone_done || true
  run_summary "phase 3 of 3 done — Fedokawaii is built"
  hdr "Fedokawaii is built — rebooting into the login screen in 15 s"
  (( NO_REBOOT )) && { unit_file_out; exit 0; }
  sleep 15
  # (setup's starts never reached a desktop to mark them good: Fedora 45's GRUB shows its menu for a start after
  # such a one, menu_auto_hide or not. This start into the login screen is no failure's)
  grub2-editenv - set boot_success=1 >/dev/null 2>&1 || true
  rm -f "/etc/systemd/system/$RESUME_UNIT"   # (switched off already; no reload: the reboot reads it)
  systemctl reboot
}

# ═════════════════════════════════════════════════════════════════════════════
#  the season's records: what the `fedokawaii` menu shows (world-readable, one line each)
# ═════════════════════════════════════════════════════════════════════════════
record() {   # record NAME LINE — /var/lib/fedokawaii/NAME, replaced in one step
  printf '%s\n' "$2" | write_file "$STATE_DIR/$1" 0644
}
record_snapshots() {   # how many snapshots there are (the menu cannot ask: snapper is root's)
  # (snapper's own 0 is the running system, not a snapshot; none left is a count too: 0 —
  # snapper not answering leaves the record as it was)
  local list
  list=$(snapper -c root --csvout list --columns number 2>/dev/null) || return 0
  record snapshots "$(awk 'NR > 1 && /^[1-9][0-9]*$/ { n++ } END { print n + 0 }' <<<"$list")" || true
  return 0
}
space_free() {   # space_free PATH → bytes free (Btrfs: its own estimate, which counts snapshots)
  local f=""
  if [[ $(findmnt -no FSTYPE --target "$1" 2>/dev/null) == btrfs ]]; then
    # "    Free (estimated):     123456789      (min: 61728394)"
    f=$(btrfs filesystem usage -b "$1" 2>/dev/null | awk '/Free \(estimated\)/ { print $3; exit }') || f=""
  fi
  [[ $f =~ ^[0-9]+$ ]] || f=$(df -B1 --output=avail "$1" 2>/dev/null | tail -n1 | tr -dc 0-9) || f=""
  echo "${f:-0}"
}
need_space() {   # need_space PATH MiB — stop, saying what to do, when there is not room enough
  local f; f=$(space_free "$1")
  ((f >= $2 * 1024 ** 2)) && return 0
  die "only $(numfmt --to=iec --suffix=B "$f") free on $1 — this needs $(numfmt --to=iec --suffix=B $(($2 * 1024 ** 2))): delete old snapshots (fedokawaii snapshots, then sudo snapper -c root delete --sync N: --sync waits until Btrfs has freed the space), empty the trash, clear caches (handbook §38.2)"
}

# the package transaction as a system service of its own: a closed window, a desktop that
# stops, or systemd restarting itself during the update can never cut it off halfway. Its
# output goes to the journal (no file for the service to be allowed to write: SELinux has
# no say), is followed here as it comes, and is copied into the log at the end. Never
# given a time limit. dnf5 flushes each line itself (measured 1 Nov, 5.4.6 into the journal:
# every package's line as its download ends), so no stdbuf — its LD_PRELOAD reached every
# scriptlet, and confined ones were denied it (setfiles_t AVCs each update). A transaction a
# run before left going (its window closed, Ctrl+C, the update's own unit stopped) is followed
# to its end first (dnf_settle): a new dnf would wait on its lock, saying nothing — and an
# update cut in its transaction must not be judged while it still writes. Its end is read by
# asking (dnf_end), never waited for through the bus: systemd's own scriptlets reload or
# re-execute it inside the transaction, and the signal `systemd-run --wait` waits for can be
# lost — the update then waited for ever after a finished transaction (the VM, 1 Nov: a
# daemon-reload 0.7 s before the end). Each unit stays, ended (RemainAfterExit), until its
# status is read, then goes; one a run cut off left ended is cleared by the next.
dnf_settle() {
  local prev f n ended=()
  # (ended ones a cut run left: their status no one will read — a line each, whatever IFS the
  # caller has: dnf_detached's is a space)
  mapfile -t ended < <(systemctl list-units --plain --no-legend --state=exited,failed 'fedokawaii-dnf-*.service' 2>/dev/null | awk '{ print $1 }' || true)
  for f in "${ended[@]}"; do
    systemctl stop "$f" >/dev/null 2>&1 || true; systemctl reset-failed "$f" >/dev/null 2>&1 || true
  done
  prev=$(systemctl list-units --plain --no-legend --state=running 'fedokawaii-dnf-*.service' 2>/dev/null | awk 'NR == 1 { print $1 }')
  [[ -n $prev ]] || return 0
  _out "${C_DIM}$(_ts) ▸ the package transaction a run before started ($prev) is still going — followed to its end${C_RESET}"
  journalctl -f -n 20 -o cat -u "$prev" 2>/dev/null &
  f=$!
  # (three hours at most — a whole release's download on a slow line fits in them: one that
  # has not ended by then is stuck, and is named, never waited on for ever)
  for ((n = 0; n < 5400; n++)); do systemctl is-active --quiet "$prev" || break; sleep 2; done
  kill "$f" 2>/dev/null || true; wait "$f" 2>/dev/null || true
  if systemctl is-active --quiet "$prev"; then
    die "the package transaction $prev has run for more than three hours — stuck? journalctl -u $prev shows where; sudo systemctl stop $prev ends it, then run this again"
  fi
}
dnf_detached() {   # dnf_detached ARG… — dnf ARG…, detached from this session; its exit status
  local unit rc IFS=' '
  dnf_settle
  unit=fedokawaii-dnf-$(date +%s)-$$
  if [[ ${RUN_SHOWN:-} == 1 ]]; then _out "${C_DIM}    (as $unit)${C_RESET}"   # (run said the command already)
  else _out "${C_DIM}$(_ts) \$ dnf $*  (as $unit)${C_RESET}"; fi
  journalctl -f -n 0 -o cat -u "$unit.service" 2>/dev/null &
  FOLLOWER=$!
  if systemd-run --quiet --unit="$unit" --service-type=exec -p RemainAfterExit=yes -p TimeoutStopSec=10min \
       -p StandardOutput=journal -p StandardError=journal -p SyslogIdentifier=fedokawaii-dnf \
       -E LC_ALL=C.UTF-8 /usr/bin/dnf "$@"; then rc=$(dnf_end "$unit.service")
  else rc=$?                                        # (it never started: systemd-run's own status —
    # or systemd itself crashed before it, in an earlier transaction: nothing answers it, and its
    # journal, read without it, says so)
    [[ -z $(journalctl -b -q --no-pager _PID=1 -g 'Freezing execution' 2>/dev/null) ]] || rc=125
  fi
  if ((rc == 125)); then
    kill "$FOLLOWER" 2>/dev/null || true; FOLLOWER=""
    halt "systemd, the system's own manager, crashed while dnf ran (journalctl -b _PID=1: \"Freezing execution\") — nothing more can be done in this start: restart the PC (hold its power button if it does not go down); then the next start or the next press of update finishes the update, or puts the system before it back"
  fi
  # dnf's last lines (its error, which decides whether a new try can mend it) written into the
  # journal before the follower is stopped: --sync returns once journald has every line its
  # writers sent; a second more lets the follower print them
  journalctl --sync >/dev/null 2>&1 || true
  sleep 1; kill "$FOLLOWER" 2>/dev/null || true; wait "$FOLLOWER" 2>/dev/null || true; FOLLOWER=""
  journalctl -o cat --no-pager "_SYSTEMD_UNIT=$unit.service" >>"$LOG_FILE" 2>/dev/null || true
  { systemctl stop "$unit.service"; systemctl reset-failed "$unit.service"; } >/dev/null 2>&1 || true
  return "$rc"
}
dnf_end() {   # dnf_end UNIT → its dnf's exit status once it has ended (128+N: killed by signal N),
              # asked once a second · 125: systemd itself (PID 1) crashed meanwhile — nothing can be asked
  local k v st="" sub="" code="" n="" out pid
  pid=$(systemctl show -p MainPID --value "$1" 2>/dev/null) || pid=""
  while :; do
    if out=$(systemctl show -p ActiveState -p SubState -p ExecMainCode -p ExecMainStatus "$1" 2>/dev/null); then
      while IFS='=' read -r k v; do
        case $k in ActiveState) st=$v ;; SubState) sub=$v ;; ExecMainCode) code=$v ;; ExecMainStatus) n=$v ;; esac
      done <<<"$out"
      [[ $st == @(failed|inactive) || ( $st == active && $sub == exited ) ]] && break
    # (no answer, dnf's own process gone: a PID 1 that crashed freezes itself and says so in the
    # journal, which is read without it — seen in the VM, 1 Nov: systemd 259.10 "Caught <ABRT> …
    # Freezing execution", its assert in method_reload — a Reload from another client while a
    # scriptlet's reload reply was pending; update-design §5 row 46)
    elif [[ ! -e /proc/${pid:-0} && -n $(journalctl -b -q --no-pager _PID=1 -g 'Freezing execution' 2>/dev/null) ]]; then
      echo 125; return 0
    fi
    sleep 1
  done
  # (ExecMainCode: 1 exited with N · 2 killed, 3 dumped by signal N · 0 it never ran)
  case $code in 1) echo "${n:-1}" ;; 2|3) echo $((128 + ${n:-0})) ;; *) echo 1 ;; esac
}

# detach_dnf — from here on, every dnf that changes packages runs as dnf_detached does. Update
# and repair run in a window you can close (Super+U): the big upgrade was already its own unit,
# and now the small changes after it (the manifest's installs, swaps, removals, autoremove,
# distro-sync) are too, so closing the window never cuts a transaction in half. Queries and the
# rest (repoquery, mark, copr, makecache …) still go straight to dnf.
detach_dnf() {
  dnf() {
    local a sub=""
    for a in "$@"; do [[ $a == -* ]] || { sub=$a; break; }; done
    case $sub in
      install|remove|swap|autoremove|distro-sync|upgrade|downgrade|reinstall) dnf_detached "$@" ;;
      *) command dnf "$@" ;;
    esac
  }
}

# before an update or a move: everything that could make it go wrong, checked first, while
# nothing has changed yet
preflight() {   # preflight ROOT_MiB — space, clock, dnf's own state, nothing pending
  need_space / "$1"
  need_space /boot 300
  [[ $(timedatectl show -p NTPSynchronized --value 2>/dev/null) == yes ]] \
    || log "the clock is not synchronised yet (a wrong clock breaks downloads) — if this fails, check it: timedatectl"
  # an offline transaction armed for the next restart (dnf's /system-update link): restart
  # first. One only stored — a download a stopped move left — is cleared: never installed
  # by surprise at some later restart
  if [[ -e /system-update || -L /system-update ]]; then
    die "an earlier update is waiting to be installed at the next restart — restart first, then press update again"
  fi
  dnf offline clean >/dev/null 2>&1 || true
  if [[ -n $(dnf -q repoquery --duplicates 2>/dev/null) ]]; then
    log "duplicate packages left by an interrupted transaction — tidied first"
    dnf_detached -y remove --duplicates || die "dnf could not tidy the duplicates — fedokawaii repair"
  fi
  dnf -q check >/dev/null 2>&1 || log "dnf check reports problems (dnf check shows them) — the update goes on; repair can help after"
}
snapshot_before() {   # snapshot_before WHAT [important] — a numbered snapshot, checked to exist.
                      # The ones before an update and before a move are marked important
                      # (kept among the last ten of those)
  local n imp=()
  [[ ${2:-} == important ]] && imp=(-u important=yes)
  # (the flat layout's /.snapshots not mounted from its subvolume: snapper would write into the
  # plain folder inside the system, out of every list)
  if [[ $(findmnt --fstab -no OPTIONS /.snapshots 2>/dev/null) == *subvol=snapshots* \
        && $(findmnt -no SOURCE --mountpoint /.snapshots 2>/dev/null) != *"[/snapshots]" ]]; then
    die "/.snapshots is not mounted from its subvolume — no snapshot before $1, nothing changed (sudo mount /.snapshots, then again)"
  fi
  n=$(snapper -c root create -t single -c number "${imp[@]}" -p -d "before $1" 2>/dev/null) || n=""
  if ! [[ $n =~ ^[0-9]+$ ]] || ! grep -qx "$n" < <(snapper -c root --csvout list --columns number 2>/dev/null); then
    die "the snapshot before $1 could not be taken — nothing changed (sudo snapper -c root list; fedokawaii repair)"
  fi
  SNAP_N=$n
  ok "snapshot $n: before $1"
  /usr/local/sbin/kawa-snap boot >/dev/null 2>&1 || true   # (in the boot menu at once)
}

# the manifest kept whole, one way for update and repair: what is missing installed (a
# package a newer Fedora no longer has is reported, not fatal), every manifest package
# marked as yours (so `dnf autoremove` never takes one that first came as a dependency),
# nothing forbidden, and the packages dropped from the manifest handed back to dnf
# manifest_mark PACKAGE… — every manifest package marked as yours, so dnf's clean-up never takes one (one a
# fresh install brought as a dependency, bluez on Fedora 45, would go with the first thing that pulled it
# in) — under the name it has now (a package Fedora renamed is marked by its new name)
manifest_mark() {
  local p q ui mine=()
  ui=$(dnf repoquery --userinstalled --qf '%{name}\n' 2>/dev/null) || ui=""
  for p in "$@"; do
    if rpm -q "$p" >/dev/null 2>&1; then q=$p   # (itself, when installed: never another provider)
    else q=$(rpm -q --qf '%{NAME}\n' --whatprovides "$p" 2>/dev/null | awk 'NR == 1') || continue; fi
    [[ -n $q && $q != *' '* ]] || continue
    grep -qxF -- "$q" <<<"$ui" || mine+=("$q")
  done
  if ((${#mine[@]})); then
    mapfile -t mine < <(printf '%s\n' "${mine[@]}" | sort -u)
    run dnf -y mark user "${mine[@]}" >/dev/null || true
  fi
}
manifest_sync() {
  local p avail gpu rc=0 r want=() miss=() gone=() failed=() bad=() others wait
  gpu=$(cat "$STATE_DIR/gpu" 2>/dev/null || echo amd)
  mapfile -t want < <(manifest_all "$gpu")
  # what waited for RPM Fusion or a COPR to catch up with this Fedora: tried again first
  waiting_retry || rc=1
  copr_all || rc=1
  # RPM Fusion's Vulkan driver (an earlier setup's) swapped for Fedora's own, both arches
  vulkan_fedora || { log "could not put Fedora's Vulkan driver in place of RPM Fusion's — repair tries again"; rc=1; }
  # (what waits is not missing: verify warns about it, and the next update tries again)
  wait=$(waiting_pkgs)
  for p in "${want[@]}"; do grep -qxF -- "$p" <<<"$wait" && continue; pkg_provided "$p" || miss+=("$p"); done
  if ((${#miss[@]})); then
    log "missing from the manifest: $(IFS=' '; echo "${miss[*]}")"
    for p in "${miss[@]}"; do
      # (asked of every repository, none skipped: a COPR whose server had a bad minute would
      # otherwise make its package look gone from this Fedora — grub-btrfs was recorded so once)
      if ! avail=$(dnf_q repoquery --available --whatprovides "$p" 2>/dev/null); then failed+=("$p")   # could not ask (offline?)
      elif [[ -z $avail ]]; then gone+=("$p")                                                            # not in this Fedora at all
      elif ! dnf_install "$p"; then failed+=("$p"); fi                                     # there, but would not install
    done
    if ((${#failed[@]})); then
      log "could not be installed now: $(IFS=' '; echo "${failed[*]}") — the next update or repair tries again"; rc=1
    fi
  fi
  # LACT's service, once LACT is in (its COPR may have had no build when setup ran)
  if [[ $gpu == amd ]] && pkg_installed lact && ! systemctl is-enabled --quiet lactd.service 2>/dev/null; then
    systemctl enable lactd.service || rc=1
  fi
  # the list of what Fedora no longer has — rewritten only when every package could be asked about
  if ((${#failed[@]} == 0)); then
    if ((${#gone[@]})); then
      log "not in this Fedora's repositories (renamed or retired): $(IFS=' '; echo "${gone[*]}") — the rest of the desktop goes on without them"
      printf '%s\n' "${gone[@]}" | write_file "$STATE_DIR/unavailable" 0644
    else rm -f "$STATE_DIR/unavailable"; fi
  fi
  manifest_mark "${want[@]}"
  # retired: handed back to dnf (dnf autoremove clears them when nothing needs them)
  local back=("${RETIRED_PKGS[@]}") ui
  ui=$(dnf repoquery --userinstalled --qf '%{name}\n' 2>/dev/null) || ui=""
  for p in "${back[@]}"; do
    if grep -qx "$p" <<<"$ui" && ! grep -qx "$p" "$STATE_DIR/baseline-userinstalled"; then run dnf -y mark dependency "$p" || true; fi
  done
  # (and the 32-bit drivers host Steam took — by arch: the 64-bit ones stay; the world's own are its runtime's)
  local gi=()
  mapfile -t gi < <(dnf repoquery --userinstalled --qf '%{name}.%{arch}\n' 2>/dev/null \
                    | grep -xE 'mesa-va-drivers-freeworld\.i686|mesa-vulkan-drivers\.i686' || true)
  if ((${#gi[@]})); then run dnf -y mark dependency "${gi[@]}" || true; fi
  for p in "${FORBIDDEN_PKGS[@]}"; do if pkg_installed "$p"; then bad+=("$p"); fi; done
  if ((${#bad[@]})); then
    # never at the cost of something the desktop needs: what would go with them is looked at first
    others=$(dnf -q repoquery --installed --whatrequires="$(IFS=,; echo "${bad[*]}")" --qf '%{name}\n' 2>/dev/null \
             | grep -vxF -f <(printf '%s\n' "${FORBIDDEN_PKGS[@]}") || true)
    if [[ -n $others ]]; then
      log "left in place: $(IFS=' '; echo "${bad[*]}") — removing them would take $(tr '\n' ' ' <<<"$others")with them"
    else
      run dnf -y remove "${bad[@]}" || log "dnf could not remove $(IFS=' '; echo "${bad[*]}") — repair tries again"
    fi
  fi
  return "$rc"
}

# third-party repositories never stop dnf: one that is down, or not yet (or never) built
# for a new Fedora, is skipped with a warning instead of failing every dnf command —
# Fedora's own and RPM Fusion stay strict (the system needs them whole)
third_party() { [[ $1 != @(fedora|fedora-*|updates|updates-*|rpmfusion-*) ]]; }   # (any other repository: never by name, a new one is covered as it comes)
repos_lenient() {
  local r
  while read -r r; do
    third_party "$r" || continue
    dnf config-manager setopt "$r.skip_if_unavailable=1" >/dev/null 2>&1 || true
  done < <(dnf repo list --all --json 2>/dev/null | jq -r '.[].id' 2>/dev/null)
}
third_party_off() {   # → --disablerepo=… for every repository that is not Fedora's or RPM Fusion's
  local r
  while read -r r; do
    if third_party "$r"; then printf -- '--disablerepo=%s\n' "$r"; fi
  done < <(dnf repo list --enabled --json 2>/dev/null | jq -r '.[].id' 2>/dev/null || true)
  return 0
}
# the packages: one transaction, detached, snapshotted around (the dnf actions hook). Should
# a third-party repository fail it — a signing key changed, a repository gone — it runs again
# without them, and says so: Fedora's own updates never wait on Claude Code's or a COPR's
dnf_upgrade() {
  local off=() i
  for i in 1 2; do
    dnf_detached -y upgrade --refresh && return 0
    # (a transaction cut off half-way leaves packages twice, which the next try would trip on)
    tidy_duplicates || true
    if ((i == 1)); then log "the update did not go through — trying once more in 30s"; sleep 30; fi
  done
  mapfile -t off < <(third_party_off)
  ((${#off[@]})) || return 1
  log "trying again without the third-party repositories ($(IFS=' '; echo "${off[*]#--disablerepo=}"))"
  dnf_detached -y upgrade --refresh "${off[@]}" || return 1
  UPDATE_STEPS_FAILED+=("third-party packages (a repository failed: dnf repo list; the next update tries again)")
}

# ═════════════════════════════════════════════════════════════════════════════
#  --update — the season's update: one command for everything (fedokawaii update)
# ═════════════════════════════════════════════════════════════════════════════
# Only the checks before it, the snapshot and the package transaction can stop it. Every
# step after the packages runs on its own (contained): one that fails — GitHub down, a
# registry unreachable — is reported, and the rest goes on. Its outcome is recorded for the
# menu (/var/lib/fedokawaii/last-update); a run cut short is recorded as "interrupted".
UPDATE_STEPS_FAILED=()
# after_dnf_done — what the guard's follow-up after a dnf transaction does (lib/guard.sh:
# do_after_dnf — dwl, the helpers, the libraries, GTK, the guard's records, the checks) this run
# has done itself, for every transaction before it: none is left waiting for its own run, and
# the record of the last follow-up is this run's — never a warning about a transaction an
# update or repair has since put right
after_dnf_done() {
  rm -f "$STATE_DIR/after-dnf"
  record last-after-dnf "$(date +%s) $( ((${#UPDATE_STEPS_FAILED[@]} + ${#STILL[@]})) && echo partial || echo ok)" || true
}
# neovim's plugins: at the commits of the lock this toolkit brings (nvim_restore: they move when
# the toolkit's lock moves, never on their own), what they fetch at first use (config/prefetch.lua),
# and each one checked
nvim_plugins() {
  nvim_restore || return 1
  run as_user env "${GIT_ENV[@]}" timeout 900 nvim --headless '+Lazy! load nvim-treesitter' '+lua require("config.prefetch").sync()' +qa || return 1
  as_user rm -rf "$TARGET_HOME/.local/state/fedokawaii/lazy-lock"   # (where an older update kept the versions it replaced)
  nvim_at_lock || { log "neovim's plugins not at their lock's commits: $(nvim_off_lock | tr '\n' ' ')"; return 1; }
}
step_on() {   # step_on WHAT FN… — one contained step; a failure is remembered, not fatal
  log "update: $1"; local what=$1; shift
  contained "$@"
  ((CONTAINED_RC == 0)) || UPDATE_STEPS_FAILED+=("$what")
}
# update_steps — the desktop's own steps after the packages, each contained (one that fails is
# reported, the rest goes on): the system values of fedokawaii.conf again, the manifest, the
# tools at their pins, the theme
# lessons_versions — each lesson names the program and version it teaches; one older than what
# this update installed gets the installed version in its line (tools/lesson-versions.py --bump)
lessons_versions() {
  python3 -B -I "$TOOLKIT/tools/lesson-versions.py" --bump "$TOOLKIT/docs/lessons"
}
update_steps() {
  # (fedokawaii.conf: edit it — fedokawaii settings — then update; keyboard layouts at the next login)
  step_on "the toolkit's command" install_toolkit
  # (a build finished before the menu read its date: the day its last phase ended)
  [[ -s $STATE_DIR/setup-done ]] || record setup-done "$(stat -c %Y "$STATE_DIR/phase" 2>/dev/null || date +%s)"
  step_on "the old name's leftovers" retire_old_name
  step_on "out of the input group (once)" input_group_out
  step_on "dnf's settings" s_dnf
  step_on "the time zone" timedatectl set-timezone "$TIMEZONE"
  step_on "the session launcher (keyboard)" install_start_dwl
  step_on "inbound SSH ($SSH_SERVER)" s_ssh
  step_on "the firewall, the kernel's network settings, names over TLS" s_network
  step_on "the performance profile" s_tuning
  step_on "a quiet boot (the boot's arguments, a blank console)" s_quiet_boot
  step_on "the lock's quick answer (its PAM file)" lock_pam
  step_on "your services' stop at shutdown" user_stop
  step_on "files of root's in your home, handed back" home_back
  step_on "the manifest" manifest_sync
  step_on "the machine's own drivers and firmware" s_hardware
  step_on "nothing doubled or fighting" r_hygiene
  step_on "dwl's own wlroots" wlr_step
  # the desktop's own tools: pinned, so normally nothing to do
  for e in "${UPSTREAM[@]}"; do step_on "${e%%|*}" install_upstream_bin "$e"; done
  step_on "the terminal's face (JetBrainsMono Nerd Font)" install_term_face
  step_on "the desktop's face (Sumi UI)" install_faces
  step_on "Syncplay" install_syncplay
  step_on "LocalSend" install_localsend
  step_on "the local AI fixer" install_fixer
  step_on "ble.sh" install_blesh
  step_on "the tools this desktop no longer has" retire_upstream
  step_on "the play world (its Flatpaks at their newest)" s_asobi
  if ! tfc_current; then step_on "the yazi file dialog" build_filechooser; fi
  # (before the theme: its notices' config is written for this mako — an older one would not start)
  if ! mako_current; then step_on "the notices' mako (${MAKO_TAG:-}, the desktop's frame)" build_mako; fi
  if ! foot_current; then step_on "the terminal's foot (${FOOT_TAG:-}, its font escape)" build_foot; fi
  if ! yazi_current; then step_on "yazi (${YAZI_TAG:-}, the desktop's pop-ups)" build_yazi; fi
  if ! bluetui_current; then step_on "bluetui (${BLUETUI_TAG:-}, a device's name whole)" build_bluetui; fi
  if ! btop_current; then step_on "btop (${BTOP_TAG:-}, a memory row's value whole)" build_btop; fi
  # (libtorrent comes with dnf, Fedora's own: only checked here)
  step_on "torrents" torrents_up
  # Prowlarr's newest image, fetched now (it runs on demand: its next start uses it); the
  # images it replaced go
  step_on "Prowlarr's image" run as_user timeout 1200 podman pull --quiet "$(prowlarr_image)"
  step_on "Prowlarr" prowlarr_up
  as_user podman image prune -f >/dev/null 2>&1 || true
  clean_caches || true                              # (what this update downloaded and no longer needs)
  step_on "neovim's plugins" nvim_plugins
  step_on "Python (uv), Rust (rustup) and neovim's tools for them" dev_update
  step_on "the lessons' version lines (what is installed now)" lessons_versions
  step_on "one kernel" old_kernels_out desktop                 # (last season's, once this start has proven the newest; this update's new one waits for a restart)
  step_on "the kernels' boot images (dracut)" kernel_images   # (a new kernel whose scriptlet failed)
  # the desktop's configs as this toolkit has them (yours kept in the theme's backup), then
  # sound checked under them: an update brings the whole desktop up to date, not only packages
  # dwl's source at the pinned commit (DWL_TAG/DWL_COMMIT may have moved with this toolkit
  # or the settings): fetched and checked out whole, so the theme builds the new one
  step_on "dwl at its pinned commit" r_dwl
  step_on "the theme (configs, dwl, helpers)" r_theme
  step_on "dnf's guard and what it knows (lib/guard.sh)" guard_hooks
  step_on "sound (PipeWire keeps running)" r_sound
  step_on "the login screen and panel load GTK" gi_sound
}
do_update() {   # the button's run (lib/update/update.sh: the phases, their state in UPD)
  [[ $(phase) == 'done' ]] || die "finish the build first"
  detach_dnf
  # (until it gets to the end; a disk too full to hold even this: preflight says so, below)
  record last-update "$(date +%s) stopped" 2>/dev/null || true
  install -d -m 0755 "$UPD"; rm -f -- "$UPD/why"
  trap up_exit EXIT
  wait_for_network
  local newest running result=ok e every was
  hdr "Fedokawaii update · Fedora $FEDORA_VER"
  toolkit_first
  up_toolkit
  # a run cut once the running system began to change: finished — or, its transaction not
  # whole, undone — before anything new is tried
  was=$(up_was)
  case $was in
    replay) dnf_settle    # (its transaction may still be writing: judged only once it has ended)
            if pgrep -x dnf5 >/dev/null 2>&1; then die "another package manager is running (dnf5) — update again once it has finished"; fi
            if up_never_began; then
              log "the last update stopped before its transaction began — nothing had changed: it runs anew"; was=end
            else
              log "the last update was cut off in its transaction — finishing it first"
              if ! up_complete; then
                echo "the last update was cut off in its transaction" >"$UPD/why"; u_undo; u_report; return 0
              fi
            fi ;;
    steps|check) log "the last update was cut off after its transaction — its steps and checks again" ;;
  esac
  if [[ $was != @(replay|steps|check) ]]; then
    u_start
    # (vi a script, not a link to nvim, before a new kernel's boot image is made: editor_policy)
    [[ -L /usr/local/bin/vi ]] && step_on "vi: a script for nvim (dracut follows a link into nvim)" editor_policy
    if u_fetch; then u_candidate; else : >"$UPD/set"; fi
    u_snapshot
    u_replay || { u_undo; u_report; return 0; }
  fi
  up_power_hold
  up_phase steps
  fixes_commit   # (what the local AI fixer has proven comes into force with its package: lib/update/fixer.sh)
  update_steps
  fixes_apply
  after_dnf_done
  if ! u_check; then
    u_undo; record last-update "$(date +%s) stopped"; u_report; return 0
  fi
  fixes_settled
  if [[ -s $UPD/set ]]; then UP_END=ok; elif ((UP_HELD)); then UP_END=held; else UP_END=current; fi
  up_probation
  # (no "checks" here: what verify finds red was red before — a new red would have undone it)
  ((${#UPDATE_STEPS_FAILED[@]} == 0 && UP_HELD == 0)) || result=partial
  record last-update "$(date +%s) $result"
  record last-update-done "$(date +%s)"            # (the season counts from here: a run that stopped does not count)
  record_snapshots
  if ((${#UPDATE_STEPS_FAILED[@]})); then
    printf -v e '%s · ' "${UPDATE_STEPS_FAILED[@]}"
    log "not updated this time (the lines above say why; the next update tries again): ${e% · }"
  fi
  newest=$(rpm -q --last kernel-core); newest=${newest%%$'\n'*}; newest=${newest%% *}; newest=${newest#kernel-core-}
  running=$(uname -r)
  [[ $newest == "$running" ]] || hdr "kernel $newest installed — restart to use it (the one before stays, to fall back to)"
  every=$(upkeep EVERY 90)
  clone_done || true                                # (the very last: the folder this update was run from)
  u_report
  hdr "update done ($result): $UP_LINE — the next one in $every days"
  up_move_step "${MOVE_ASKED:-}"                    # (lib/update/move.sh: the next Fedora, once it is proven)
}

# ═════════════════════════════════════════════════════════════════════════════
#  --upgrade — the next Fedora release (fedokawaii upgrade)
# ═════════════════════════════════════════════════════════════════════════════
# Through the update button: lib/update/move.sh (the gates, the test VM, the restart, the facts after it).
upkeep() {   # upkeep KEY DEFAULT → a number from your upkeep.conf (fedokawaii remind), or DEFAULT
  local v                # — within the same bounds the menu keeps (EVERY 7–365, WAIT 0–180);
  # read as you (it is your file), and none at all — never written until `fedokawaii remind`
  # changes something — simply means the defaults
  # (a number in quotes too: the menu reads EVERY="30" as 30)
  v=$(as_user sed -n "s/^$1=[\"']\{0,1\}\([0-9]\{1,3\}\).*/\1/p" "$TARGET_HOME/.config/fedokawaii/upkeep.conf" 2>/dev/null | tail -n1) || v=""
  [[ $v =~ ^[0-9]+$ ]] || { echo "$2"; return 0; }
  v=$((10#$v))                                    # (10#: "08" is eight, not octal)
  case $1 in
    EVERY) ((v >= 7 && v <= 365)) || v=$2 ;;
    WAIT)  ((v <= 180)) || v=$2 ;;
  esac
  echo "$v"
}
# released N → Fedora N's release day (epoch) when it is out: its release tree on Fedora's own
# server is readable only from then (staged, it answers 403). Never a mirror: mirrors get the
# staged tree days before, and some serve it (1 Nov 2026: Fedora 45 a 403 at dl.fedoraproject.org,
# a 200 through the download.fedoraproject.org redirector — two days before its release day).
# The tree itself is the final compose, made about a week before the release day: so a week
# after it, or today if that is sooner. Recorded in /var/lib/fedokawaii/release-N, for the
# menu. Returns 1 when it is not out (or Fedora's server cannot be reached).
released() {
  local h d
  if [[ -s $STATE_DIR/release-$1 ]]; then cat "$STATE_DIR/release-$1"; return 0; fi
  h=$("${CURL[@]}" --max-time 20 -o /dev/null -D - --head \
      "https://dl.fedoraproject.org/pub/fedora/linux/releases/$1/Everything/x86_64/os/repodata/repomd.xml" 2>/dev/null) || return 1
  d=$(sed -n 's/^[Ll]ast-[Mm]odified: *//p' <<<"$h" | tr -d '\r' | tail -n1)
  d=$(date -d "$d" +%s 2>/dev/null) && d=$((d + 7 * 86400)) || d=$(date +%s)
  ((d <= $(date +%s))) || d=$(date +%s)
  record "release-$1" "$d"; echo "$d"
}
support_end() {   # → this release's end of support (os-release SUPPORT_END), as an epoch
  local d; d=$(. /etc/os-release 2>/dev/null; printf '%s' "${SUPPORT_END:-}")
  [[ -n $d ]] && date -d "$d" +%s 2>/dev/null
}
libs_ready() {   # libs_ready N [--disablerepo=…] — the libraries our own builds need, all in Fedora N
                 # (asked without the repositories named: the COPRs left out of the move)?
                 # 0 yes (or only a tool's is missing: reported) · 1 one dwl needs is missing ·
                 # 2 Fedora N's repositories could not be asked (nothing is concluded)
  local f so kept provided missing=() hard=0 caps list
  local -A users=() core=()
  kept=$(wlr_home)/lib
  for f in /usr/local/bin/dwl "$kept"/*.so* /usr/local/libexec/xdg-desktop-portal-termfilechooser /usr/local/bin/{mako,foot,footclient} \
           "$TARGET_HOME"/.local/bin/{kawa-clipkeep,kawa-saver,satty,yazi,ya,lazygit} \
           "$TARGET_HOME"/.local/lib/fedokawaii/kawa-lockmod.so; do
    [[ -f $f ]] || continue
    while read -r so; do
      [[ -e $kept/$so ]] && continue                              # (dwl's own copies)
      [[ $so =~ ^(ld-linux|libc|libm|libdl|libpthread|librt)[.-] ]] && continue
      users[$so]+="${f##*/} "
      [[ $f == /usr/local/bin/dwl || $f == "$kept"/* ]] && core[$so]=1
    done < <(as_user readelf -d "$f" 2>/dev/null | awk '/NEEDED/ { gsub(/[][]/, "", $5); print $5 }' | sort -u)
  done
  ((${#users[@]})) || return 0
  # one question for all of them: which of these does Fedora N provide?
  caps=$(for so in "${!users[@]}"; do printf '%s()(64bit),' "$so"; done)
  provided=$(dnf -q --releasever="$1" "${@:2}" repoquery --whatprovides="${caps%,}" --qf '%{provides}\n' 2>/dev/null) \
    || { log "Fedora $1's repositories could not be asked which libraries they have"; return 2; }
  for so in "${!users[@]}"; do
    grep -qxF "${so}()(64bit)" <<<"$provided" && continue
    missing+=("$so (${users[$so]% })")
    [[ -n ${core[$so]:-} ]] && hard=1
  done
  ((${#missing[@]} == 0)) && return 0
  printf -v list '%s · ' "${missing[@]}"; log "not in Fedora $1: ${list% · }"
  ((hard == 0))
}
tidy_duplicates() {   # packages left twice by an interrupted transaction: the older go
  if [[ -n $(dnf -q repoquery --duplicates 2>/dev/null) ]]; then dnf_detached -y remove --duplicates; fi
}
# a power cut or a restart in the middle of a dnf run leaves packages installed twice, on
# which the next one trips: tidied before each phase's first package step (setup)
tidy_after_cut() { tidy_duplicates || log "dnf could not tidy packages installed twice — verify names them"; }
# r_hygiene — nothing doubled, nothing fighting (lib/hygiene.sh has the scan, verify shows
# it): packages installed twice, what dnf check finds, services that fight the desktop's own,
# a login other than greetd, dependencies nothing needs, what a stopped run left. Each part
# on its own; what cannot be put right is said, and the rest goes on.
r_hygiene() {
  local u why list rc=0 dm pk=()
  # the login first: switching off a login manager that fights greetd (below) also takes
  # the display-manager link, so greetd is put back here whatever holds that link — another
  # login manager, or nothing at all
  # (only once setup has finished: before that the login stays off — setup's own last step
  # switches it on, and until then its resume unit has the screen)
  dm=$(hy_display_manager)
  if [[ $(phase) == 'done' && $dm != greetd.service ]]; then
    log "the login was ${dm:-no login manager at all} — greetd again"
    [[ -z $dm ]] || systemctl disable "$dm" >>"$LOG_FILE" 2>&1 || true
    systemctl enable greetd.service >>"$LOG_FILE" 2>&1 || rc=1
  fi
  tidy_duplicates || rc=1
  list=$(hy_dnf_problems)
  if [[ -n $list ]]; then
    log "dnf check reports:"; head -n 20 <<<"$list" | sed 's/^/    /' | tee -a "$LOG_FILE"
    # the packages it names, brought back in line with the repositories (name-version-release.arch)
    mapfile -t pk < <(grep -oE '[A-Za-z0-9._+-]+-[0-9][^ ]*-[^ ]+\.(x86_64|i686|noarch|aarch64)' <<<"$list" \
                     | sed -E 's/-[^-]+-[^-]+$//' | sort -u)
    if ((${#pk[@]})); then run dnf -y distro-sync "${pk[@]}" || rc=1; fi
    [[ -z $(hy_dnf_problems) ]] || { log "dnf check still reports problems — they are in $LOG_FILE"; rc=1; }
  fi
  while IFS='|' read -r u why; do
    [[ -n $u ]] || continue
    log "$u fights $why — switched off"; systemctl disable --now "$u" >>"$LOG_FILE" 2>&1 || rc=1
  done < <(hy_services)
  while IFS='|' read -r u why; do
    [[ -n $u ]] || continue
    log "your $u fights $why — switched off"; as_user systemctl --user disable --now "$u" >>"$LOG_FILE" 2>&1 || rc=1
    # a static one (no [Install]: D-Bus or another unit starts it) cannot be disabled: masked
    if [[ $(as_user systemctl --user is-enabled "$u" 2>/dev/null) == static ]]; then
      as_user systemctl --user mask "$u" >>"$LOG_FILE" 2>&1 || rc=1
    fi
  done < <(hy_user_services)
  # dependencies nothing needs any more (a package you removed left them): taken out, in a
  # dnf run that is snapshotted like every other. Yours and the manifest's are marked as
  # yours, so never among them
  list=$(hy_unneeded)
  if [[ -n $list ]]; then
    log "no longer needed by anything: $(tr '\n' ' ' <<<"$list")"
    run dnf -y autoremove || rc=1
  fi
  lpf_leftovers_out || rc=1                        # (what lpf's removal leaves: its account and folder)
  easyeffects_note                                 # (EasyEffects retired: your presets said where they stay)
  while IFS= read -r u; do
    [[ -n $u ]] || continue
    rm -rf -- "$u" && log "removed what a stopped run left: $u"
  done < <(hy_leftovers)
  # configuration files a package update could not merge: listed, never touched (yours)
  list=$(hy_rpmnew)
  if [[ -n $list ]]; then
    printf '%s\n' "$list" | write_file "$STATE_DIR/rpmnew" 0644
    log "$(wc -l <<<"$list") configuration file(s) to compare by hand — the list: $STATE_DIR/rpmnew"
  else
    rm -f "$STATE_DIR/rpmnew"                      # (compared and gone: nothing left to show)
  fi
  return "$rc"
}
new_baseline() {   # new_baseline N — after a move: the old baselines age out with the others, a new one
  local n
  for n in $(snapper -c root --csvout list --columns number,description 2>/dev/null | awk -F, '$2 ~ /^fedokawaii baseline/ { print $1 }'); do
    snapper -c root modify -c number "$n" || true
  done
  snapper -c root create -d "fedokawaii baseline (Fedora $1)"
}

# ═════════════════════════════════════════════════════════════════════════════
#  --repair — find what has gone wrong and put it right (alias: repair)
# ═════════════════════════════════════════════════════════════════════════════
# Every fix is idempotent and runs on its own (errexit really on inside, so a failing
# step stops only that fix); the summary says what was put right and what still needs
# you. Nothing here deletes your files: changed configs go to Theme's backup first.
HEALED=() STILL=()
heal() {   # heal WHAT FUNCTION… — run one fix, remember how it went
  local what=$1; shift
  log "repair: $what"
  contained "$@"
  if ((CONTAINED_RC == 0)); then HEALED+=("$what"); else STILL+=("$what"); fi
}

r_packages() {   # dnf's own state sound, the manifest complete, nothing forbidden
  dnf -q repoquery --installed bash >/dev/null 2>&1 || run dnf clean metadata
  if [[ -n $(dnf -q repoquery --duplicates 2>/dev/null) ]]; then run dnf -y remove --duplicates; fi
  repos_lenient
  manifest_sync
}
r_system() {     # failed units cleared, the session's own system pieces in place
  systemctl reset-failed || true
  install_toolkit
  install_start_dwl
  [[ -x /usr/local/bin/kawa-greet ]] || install -m 0755 "$REPO_DIR/configs/setup/kawa-greet" /usr/local/bin/
  restorecon -R /usr/local/bin /usr/local/sbin /etc/greetd 2>/dev/null || true
  [[ $(phase) != 'done' ]] || systemctl is-enabled --quiet greetd.service || systemctl enable greetd.service
  systemctl enable --now snapper-timeline.timer snapper-cleanup.timer 2>/dev/null || true
  snapper_configs
  snapper_limits
  snap_hooks
  s_layout || log "the disk's layout: not done (the line above says why) — the next repair tries again"
  guard_hooks
  s_scrub
  s_smart
  s_jellyfin
  s_report                         # (the first-start report's unit: an install that lost it runs it next start)
  s_tuning
}
r_ports() { s_ssh; s_network; }   # SSH as SSH_SERVER says; the firewall as the list says
r_boot() {       # the boot: its menu and success timer (s_boot), no rescue image, AMD's kernel
                 # argument, a quiet boot (its arguments, the consoles' cursor at login), every
                 # kernel's image; neovim the editor
  s_boot
  editor_policy
  # (an entry without it — verify fails it — gets it again: every entry, as setup did)
  if [[ $(cat "$STATE_DIR/gpu" 2>/dev/null) == amd ]] && ! amd_arg_everywhere; then
    run grubby --update-kernel=ALL --args="$AMDGPU_ARG"
  fi
  s_quiet_boot
  old_kernels_out desktop   # (first: no boot image is made for a kernel that is about to go)
  kernel_images
}
r_services() {   # the services setup enabled (a package reinstalled after a move starts off)
  systemctl enable bluetooth.service fstrim.timer
  # (LACT only while it is there: retired, or gone with its COPR, it is no longer a fault)
  if [[ $(cat "$STATE_DIR/gpu" 2>/dev/null) == amd ]] && systemctl cat lactd.service >/dev/null 2>&1; then
    systemctl enable lactd.service
  fi
  i2c_dev
}
r_user() {       # the user's session plumbing: linger and its stop, the bus, groups, fonts, secrets.sh's mode
  local sec=$TARGET_HOME/.config/fedokawaii/secrets.sh
  loginctl enable-linger "$TARGET_USER"
  user_stop
  s_groups
  wait_until 30 test -S "/run/user/$TARGET_UID/bus"   # (linger's systemd, a moment after it is on)
  if [[ -e $sec && ! -L $sec ]]; then
    [[ $(stat -c %u "$sec") == "$TARGET_UID" ]] || chown -h "$TARGET_UID:$TARGET_GID" "$sec"
    as_user chmod 600 "$sec"
  fi
  home_back
  as_user fc-cache -f >/dev/null
  as_user systemctl --user reset-failed || true
}
# home_back — files of root's in your home handed back to you (a program once run as root with
# your HOME: an older health report wrote ~/downloads/fedokawaii-report.txt so). podman's
# storage keeps its containers' own ids; nothing outside your home, no link followed: find
# walks it itself, and -execdir changes each file from its own folder
# (~/downloads and ~/.cache may be Btrfs subvolumes of their own, where -xdev stops: each is
# walked too — verify's own starts; the report it once missed was ~/downloads')
home_back() {
  local n d starts=("$TARGET_HOME")
  for d in .cache "$DIR_DOWNLOADS"; do [[ -d $TARGET_HOME/$d && ! -L $TARGET_HOME/$d ]] && starts+=("$TARGET_HOME/$d"); done
  n=$(find "${starts[@]}" -xdev -path "$TARGET_HOME/.local/share/containers/storage" -prune -o -user 0 -print 2>/dev/null | sort -u | grep -c .) || true
  ((n)) || return 0
  find "${starts[@]}" -xdev -path "$TARGET_HOME/.local/share/containers/storage" -prune -o -user 0 \
    -execdir chown -h "$TARGET_UID:$TARGET_GID" -- {} + 2>/dev/null || true
  log "your home: $n file(s) of root's handed back to you"
}
r_upstream() {   # release binaries and fonts present (each is a no-op when current) — each
  local e rc=0   # tried even when one before it failed
  for e in "${UPSTREAM[@]}"; do install_upstream_bin "$e" || rc=1; done
  retire_upstream || rc=1
  install_term_face || rc=1
  install_faces || rc=1
  install_fixer || rc=1
  install_syncplay || rc=1
  install_blesh || rc=1
  install_localsend || rc=1
  install_umu || rc=1
  install_ge_proton || rc=1
  install_umu_runtime || rc=1
  return "$rc"
}
# dwl itself: its own wlroots, the libraries under both, and the binary — built again from the
# pinned commit when it is gone or no longer starts (the rescue screen sends you here)
r_dwl() {
  local f
  # (lib/guard.sh: kept once; taken again from Fedora's rebuild when a library under it changed)
  wlr_sound || log "no sound copy of wlroots $DWL_WLROOTS, and this Fedora no longer ships it — dwl cannot be rebuilt here"
  for f in "$(wlr_home)"/lib/*.so*; do      # (dwl's own: a rebuild below links what is there now)
    if [[ -f $f && ! -L $f ]]; then libs_for "$f" || true; fi
  done
  # (it links, and it starts: an ABI change behind an unchanged library name shows only there)
  if [[ ! -x /usr/local/bin/dwl || ! -d $TARGET_HOME/.local/src/dwl/.git ]] \
     || [[ $(as_user git -C "$TARGET_HOME/.local/src/dwl" rev-parse HEAD 2>/dev/null) != "$DWL_COMMIT" ]] \
     || [[ $(as_user ldd /usr/local/bin/dwl 2>/dev/null) == *'not found'* ]] || ! dwl_starts; then
    rm -f "$STATE_DIR/dwl.sha256"; s_dwl          # (theme.sh then builds it with src/dwl/config.h)
  fi
  return 0
}
wlr_has() {   # the wlroots this Fedora has (rpm's "not installed" goes to stdout: not shown)
  local v; v=$(rpm -q --qf '%{version}' wlroots-devel 2>/dev/null) || v="no wlroots-devel"; printf '%s' "$v"
}
wlr_step() {   # wlr_keep, saying why when it cannot
  wlr_keep && return 0
  log "dwl's own wlroots $DWL_WLROOTS: no copy kept, and this Fedora does not ship it (it has $(wlr_has))"
  return 1
}
# r_sound — sound that keeps running. Steady already: left alone (a restart would cut the
# sound of everything playing). Else PipeWire restarted clean first; if it still will not
# stay up, fedokawaii's own PipeWire and WirePlumber files are taken out one at a time
# (~/.local/state/fedokawaii/set-aside/) until it does — the one it crashed on stays out
# (and theme.sh leaves that version out: set_aside), the others go back. Without a session
# manager running (no login since boot, linger off) there is nothing to try.
r_sound() {
  [[ -S /run/user/$TARGET_UID/bus ]] || return 0
  pw_steady && return 0
  as_user systemctl --user reset-failed pipewire.service pipewire.socket wireplumber.service 2>/dev/null || true
  as_user systemctl --user restart pipewire.socket pipewire.service wireplumber.service 2>/dev/null || true
  pw_steady && return 0
  local rel src dst park=$TARGET_HOME/.local/state/fedokawaii/set-aside list
  list=$(set_aside_list)
  while IFS= read -r -d '' src; do
    rel=${src#"$REPO_DIR/configs/home/"} dst=$TARGET_HOME/$rel
    [[ -f $dst && ! -L $dst ]] || continue
    as_user mkdir -p "$park/${rel%/*}"
    as_user mv -f -- "$dst" "$park/$rel"
    as_user systemctl --user reset-failed pipewire.service pipewire.socket wireplumber.service 2>/dev/null || true
    as_user systemctl --user restart pipewire.socket pipewire.service wireplumber.service 2>/dev/null || true
    if pw_steady; then
      as_user mkdir -p "${list%/*}"
      printf '%s %s\n' "$(sha256sum <"$src" | cut -c1-64)" "$rel" | as_user tee -a "$list" >/dev/null
      log "PipeWire crashed at every start with ~/$rel — set aside in ${park/#$TARGET_HOME/\~} (sound works without it; a fixed version comes back with an update)"
      return 0
    fi
    as_user mv -f -- "$park/$rel" "$dst"     # not this one: back where it was
  done < <(find "$REPO_DIR/configs/home/.config/pipewire" "$REPO_DIR/configs/home/.config/wireplumber" -type f -print0 2>/dev/null | sort -z)
  as_user systemctl --user restart pipewire.socket pipewire.service wireplumber.service 2>/dev/null || true
  log "PipeWire does not keep running, and none of fedokawaii's sound files is the cause — journalctl --user -u pipewire -b says why"
  return 1
}
r_nvim() {   # neovim's plugins: at the lock's commits, whatever was missing or moved
  [[ -f $TARGET_HOME/.config/nvim/init.lua ]] || return 0
  nvim_restore
}
r_dev() {   # what s_dev puts in place, added when missing (nothing moved on: update's job)
  local py; py=$(as_user uv python find --managed-python 2>/dev/null) || py=""
  if [[ -z $py || ! -x $TARGET_HOME/.local/share/cargo/bin/rust-analyzer ]] || ! as_user test -x "$TARGET_HOME/.local/share/nvim/mason/bin/basedpyright"; then s_dev; return; fi
  # Mason's Python tools run in a venv of the python3 they were installed with, by its versioned
  # name: a new Fedora's Python leaves that name dangling, and basedpyright and debugpy dead
  local v
  for v in "$TARGET_HOME"/.local/share/nvim/mason/packages/*/venv/bin/python; do
    [[ -L $v && ! -e $v ]] && { log "neovim's Python tools ran on an earlier Fedora's Python — installed anew"; dev_mason; return; }
  done
  return 0
}
r_filechooser() { tfc_current || build_filechooser; }   # the yazi file dialog, built if missing or not TFC_TAG
r_mako() { mako_current || build_mako; }                # the notices' mako, built if missing, not MAKO_TAG or its patch changed
r_foot() { foot_current || build_foot; }                # the terminal's foot, the same
r_yazi() { yazi_current || build_yazi; }                # yazi, built if missing, not YAZI_TAG or its patch changed
r_bluetui() { bluetui_current || build_bluetui; }       # bluetui, the same
r_btop() { btop_current || build_btop; }                # btop, the same
r_theme() {      # every config back as the repo has it, dwl and the C helpers rebuilt if needed —
  # only where the theme was chosen: a "Setup only" machine keeps its own configs
  if [[ ! -f $TARGET_HOME/.local/state/fedokawaii/theme-applied ]]; then
    log "the theme was never applied here (Setup only) — left so"; return 0
  fi
  bash "$REPO_DIR/theme.sh" --user "$TARGET_USER"
}

problems() {   # problems → how many checks verify failed (it records its outcome)
  bash "$REPO_DIR/verify.sh" >/dev/null 2>&1 || true
  local t="" p="" f=""; { IFS=' ' read -r t p f _ <"$STATE_DIR/last-verify"; } 2>/dev/null || true
  [[ ${f:-} =~ ^[0-9]+$ ]] && echo "$f" || echo "?"
}
# heal_all NET — every fix repair makes, in order (NET 0: only what needs no network); each one
# contained, so one that fails never stops the rest. Repair runs it, and so does setup's last
# check when it finds something wrong (s_gate)
heal_all() {
  local net=$1
  heal "the old name's leftovers" retire_old_name
  ((net)) && heal "packages (dnf's state, the manifest complete, nothing forbidden)" r_packages
  ((net)) && heal "this machine's drivers and firmware" s_hardware
  heal "nothing doubled or fighting (twice-installed, services, the login, unneeded, leftovers)" r_hygiene
  heal "system services, login, snapshots" r_system
  heal "the pace of a start and a shut down (no network wait, stop limits, noatime)" s_pace
  heal "a clean system and home (where programs keep their files, journal and dump caps, the standard folders)" s_clean
  heal "the login (greetd and its greeter)" greetd_config
  heal "the boot (success timer, no rescue image, the GPU's kernel argument, a quiet boot) and the editor" r_boot
  heal "services (Bluetooth, TRIM, the GPU tool, i2c-dev)" r_services
  heal "dnf's settings" s_dnf
  heal "the time zone ($TIMEZONE)" timedatectl set-timezone "$TIMEZONE"
  heal "inbound SSH ($SSH_SERVER), the firewall, the network's settings" r_ports
  heal "your session (linger, groups, fonts, secrets.sh mode)" r_user
  heal "the play world (its user, its walls, its units)" asobi_base
  ((net)) && heal "the play world's programs (Steam, Bottles)" asobi_programs
  heal "gaming out of your account, into the play world" asobi_host_out
  ((net)) && heal "dwl (its wlroots, libraries, binary)" r_dwl
  ((net)) && heal "release binaries, fonts, Syncplay, ble.sh" r_upstream
  ((net)) && heal "the yazi file dialog (termfilechooser ${TFC_TAG:-})" r_filechooser
  ((net)) && heal "the notices' mako (${MAKO_TAG:-}, the desktop's frame)" r_mako
  ((net)) && heal "the terminal's foot (${FOOT_TAG:-}, its font escape)" r_foot
  ((net)) && heal "yazi (${YAZI_TAG:-}, the desktop's pop-ups)" r_yazi
  ((net)) && heal "bluetui (${BLUETUI_TAG:-}, a device's name whole)" r_bluetui
  ((net)) && heal "btop (${BTOP_TAG:-}, a memory row's value whole)" r_btop
  heal "torrents (its program, Fedora's libtorrent)" torrents_up
  ((net)) && heal "neovim's plugins (at their lock's commits)" r_nvim
  ((net)) && heal "Python and Rust (uv's CPython, rustup's stable, Mason's tools)" r_dev
  heal "Prowlarr (it starts, and takes the key from secrets.sh)" prowlarr_up
  heal "the theme (configs, dwl, helpers, wallpapers)" r_theme
  heal "sound (PipeWire keeps running)" r_sound
  heal "the login screen and panel load GTK" gi_sound
}
do_repair() {
  # (once setup reached its last check everything is installed: repair may put right what that
  # check found, before the login is switched on)
  [[ $(phase) == 'done' || ( $(phase) == 3 && -f $STATE_DIR/gate-reached ) ]] \
    || die "the build is not finished — run setup again; it resumes where it stopped"
  detach_dnf
  local before after net=1
  hdr "Fedokawaii repair · $TARGET_USER"
  # offline, it still puts right what needs no network: services, the session, the configs
  WAIT_STEP=5 wait_until 30 online || { net=0; log "offline: only what needs no network is repaired now — run repair again once online"; }
  toolkit_first          # (run from a copy: everything below is then the toolkit's)
  # (a snapshot first, as an update takes one — but one that cannot be taken never stops a repair)
  if snapper_has root; then ( snapshot_before "repair $(date +%F)" ) || log "no snapshot before this repair (the line above says why)"; fi
  before=$(problems)
  log "verify found $before problem(s) — fixing what can be fixed"
  heal_all "$net"
  clean_caches || true
  record_snapshots
  after_dnf_done
  after=$(problems)
  clone_done || true                                # (the very last: the folder this repair was run from)
  hdr "repair done — verify: $before problem(s) before, $after now"
  local s
  if ((${#HEALED[@]})); then printf -v s '%s · ' "${HEALED[@]}"; ok "in order: ${s% · }"; fi
  if ((${#STILL[@]})); then
    printf -v s '%s · ' "${STILL[@]}"; log "still needs you: ${s% · } — the lines above say why"
  fi
  ((net)) || log "offline: packages, release tools and the file dialog were left for the next repair"
  [[ $after == 0 ]] || log "what verify still reports: fedokawaii verify"
  # (the outcome for whoever ran it: 0 when nothing is left to fix, 3 when something is —
  # 1 is reserved for repair itself stopping)
  if ((${#STILL[@]})) || [[ $after != 0 ]]; then exit 3; fi
}

# ─────────────────────────────────────────────────────────────────────────────
# trial — the container trial (tools/container-trial.sh, `fedokawaii trial`): every step that
# installs packages or release files, for real, against Fedora's own repositories, in a
# throw-away container; what needs a booted machine (the boot menu, kernel arguments, the GPU's
# kernel argument, the login, services, a restart, the theme, the gate) is named and skipped.
# A command that would change a booted machine's running system (systemctl enable, timedatectl,
# hostnamectl, grubby, dracut, modprobe, usermod) is said and passed over. Refused anywhere but
# in a container: on a real machine it would be half a setup.
TRIAL_SKIPPED=("1.3 boot menu" "1.5b performance: tuned profile, Wi-Fi" "1.6b a quiet boot" "1.7 inbound SSH"
  "2.2 GPU kernel argument (its packages are installed below)" "2.2b this machine's firmware" "3.02 dwl build"
  "3.03 login: greetd (its packages are installed below)" "3.07b-3.09b source builds, Prowlarr, neovim's plugins, uv/rustup"
  "3.11 groups" "3.12 theme" "3.12b one kernel" "3.13 verify gate" "3.14 login, snapshots, baseline")
trial_pass() {   # trial_pass CMD ARG… — a booted machine's command: run, and a failure said, never fatal
  command "$@" >/dev/null 2>&1 || log "trial: '$*' needs a booted machine — passed over"
  return 0
}
trial_run() {
  [[ -f /run/.containerenv || -f /.dockerenv || -n ${container:-} ]] \
    || die "--trial runs only inside the container trial's container (tools/container-trial.sh) — on this machine: sudo bash fedokawaii.sh"
  systemctl() { case ${1:-} in enable|disable|mask|unmask|start|stop|restart|reload|daemon-reload|reboot|set-default|try-restart|reload-or-restart) trial_pass systemctl "$@" ;; *) command systemctl "$@" ;; esac; }
  timedatectl() { trial_pass timedatectl "$@"; }
  hostnamectl() { case ${1:-} in set-*) trial_pass hostnamectl "$@" ;; *) command hostnamectl "$@" 2>/dev/null || true ;; esac; }
  grubby() { trial_pass grubby "$@"; }
  dracut() { trial_pass dracut "$@"; }
  modprobe() { trial_pass modprobe "$@"; }
  usermod() { trial_pass usermod "$@"; }
  echo amd | write_file "$STATE_DIR/gpu" 0644
  wait_for_network; tidy_after_cut                 # (as each phase starts: a run cut off before is tidied)
  hdr "Fedokawaii container trial · Fedora $FEDORA_VER · $TARGET_USER"
  step "T1 dnf5 tuning"                   s_dnf
  step "T2 full system update"            s_update
  step "T3 base packages"                 s_base
  step "T4 remove nano, vim, rescue kernel" s_trim
  step "T5 repositories (RPM Fusion, Claude Code, COPR)" s_repos
  step "T6 GPU packages (AMD and common)" trial_gpu
  step "T7 ffmpeg (RPM Fusion) + media"   s_media
  step "T8 build dependencies"            s_build
  step "T9 login packages"                trial_session
  step "T10 desktop stack"                trial_desktop
  step "T11 fonts, toolkit themes"        s_look
  step "T12 applications"                 s_apps
  step "T12b virtual machines"            s_virt
  step "T13 the play world"               s_asobi
  step "T14 release downloads (checksummed)" s_upstream
  local s; for s in "${TRIAL_SKIPPED[@]}"; do log "skipped (a booted machine's): $s"; done
  run_summary "container trial: every package step done"
}
trial_gpu() { local p; mapfile -t p < <(not_waiting "${PKG_GPU_amd[@]}"); dnf_install "${PKG_GPU_COMMON[@]}" "${p[@]}"; }
trial_session() { dnf_install "${PKG_SESSION[@]}"; }
trial_desktop() { dnf_install "${PKG_DESKTOP[@]}"; }

case $MODE in
  trial)  trial_run; exit 0 ;;
  reset)  rm -f "$STATE_DIR"/done.* "$STATE_DIR"/phase "$STATE_DIR"/with-theme "$STATE_DIR"/gate-reached; remove_resume_unit
          echo "progress forgotten (the user and baseline records are kept)"; exit 0 ;;
  update) do_update; exit 0 ;;
  upgrade) MOVE_ASKED=${UPGRADE_FLAG:---asked}; do_update; exit 0 ;;   # (as a press; the move without "press again")
  after-upgrade) do_after_upgrade; exit 0 ;;
  after-dnf) do_after_dnf && exit 0; exit 3 ;;
  repair) do_repair; exit 0 ;;
  update-resume) [[ $(phase) == 'done' ]] && on_the_system || exit 0; up_boot; exit 0 ;;
  boot-good) [[ $(phase) == 'done' ]] && on_the_system || exit 0; up_probation_close; exit 0 ;;
  scrub-said) [[ $(phase) == 'done' ]] && on_the_system || exit 0; scrub_said || log "the scrub's notice could not be left"; exit 0 ;;
  smart-said) [[ $(phase) == 'done' ]] && on_the_system || exit 0; smart_said || log "the drive's notice could not be left"; exit 0 ;;
  kernels) [[ $(phase) == 'done' ]] && on_the_system || exit 0
           # (a restore cut short after its exchange: finished first — its snapshots back, its default)
           /usr/local/sbin/kawa-snap finish >/dev/null 2>&1 || log "kawa-snap could not finish a restore that was cut short (sudo kawa-snap finish says why)"
           kernel_match; up_probation_close; orphan_kernels_out desktop; old_kernels_out desktop
           # (the old copies the flat layout's mounts hide: removed once a start has been good)
           if [[ -x /usr/local/sbin/fedokawaii-split ]] && grep -qx boot_success=1 < <(grub2-editenv - list 2>/dev/null); then
             /usr/local/sbin/fedokawaii-split clean || log "the old copies under the new mounts could not be removed (sudo fedokawaii-split clean says why)"
           fi
           exit 0 ;;
  home-snapshots) [[ $(phase) == 'done' ]] && on_the_system || exit 0
                  [[ $(/usr/local/sbin/fedokawaii-split state) == flat* ]] || exit 0
                  { snapper_configs && snapper_limits; } || exit 1
                  exit 0 ;;
  layout) [[ $(phase) == 'done' ]] || die "the build is not finished — setup arms the layout at its end"
          on_the_system || die "this start is not the system itself (a snapshot from the boot menu?) — nothing changed"
          s_layout; exit $? ;;
  toolkit) [[ $(phase) == 'done' ]] || die "the build is not finished — setup makes the toolkit itself"
           [[ $REPO_DIR != "$TOOLKIT" ]] || { ok "this is the toolkit already"; exit 0; }
           toolkit_first; install_toolkit           # (the second: the fedokawaii command, from it)
           ok "the toolkit is now this copy ($TOOLKIT)"; exit 0 ;;
esac
hdr "Fedokawaii setup · Fedora $FEDORA_VER · phase $(phase) · $TARGET_USER$([[ -f $STATE_DIR/with-theme ]] && echo ' · with theme')"
case $(phase) in
  1) phase1 ;;  2) phase2 ;;  3) phase3 ;;
  done) ok "already built — menu: Theme, Verify, Update" ;;
  *) die "$STATE_DIR/phase says '$(phase)' — it should be 1, 2, 3 or done: write the phase setup was in (--status lists the finished steps), or start over: sudo bash setup.sh --reset" ;;
esac
