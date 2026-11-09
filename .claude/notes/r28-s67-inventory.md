# S67 inventory, part 1: this PC, read only (r28-s67a, Tue 10 Nov 02:05)

Sources: `sudo -n dmesg --level=emerg,alert,crit,err,warn` (boot of Sun 8 Nov 02:06, F44, the
installed desktop, older than the repo) and `sudo -n journalctl -b 0 -p warning -o json`
grouped by identifier + first line (raw in /dev/shm/r28-s67a/). The journal (500 MB cap) has
already rotated this boot's early userspace (oldest entry Sun 8 Nov 20:18): firmware, GRUB,
Plymouth, early systemd and login are collected in the VM from a fresh ISO install (s67b).
No "ELF header" line anywhere in the retained journal or dmesg: it is traced in the VM (s67c).

## Kernel (dmesg)
| line | first look | row |
|---|---|---|
| `virt/tdx: TDX not supported by the host platform` | AMD CPU, Intel TDX probe; upstream kernel at warn level | s67e |
| `amdgpu: Overdrive is enabled, please disable it before reporting any bugs …` | **ours**: `AMDGPU_ARG=amdgpu.ppfeaturemask=0xfff7ffff` (lib/common.sh:499) | s67d |
| `amdgpu … REG_WAIT timeout 1us * 150000 tries - optc401_disable_crtc` (2×) | amdgpu DC at handoff from the firmware framebuffer | s67d (check), else s67e |
| `workqueue: name exceeds WQ_NAME_LEN. Truncating to: hdmi_frl_status_polling_workque` | amdgpu driver string, upstream | s67e |
| `block nvme0n1: No UUID available providing old NGUID` | drive firmware reports no UUID | s67e |
| `BTRFS … scrub: checksum error …` (3 files, corrupt 59 to 61) | real data errors found by our scrubs (r28 scrub rows); not boot | known, s67e notes it |
| `systemd-coredump: Failed to get EXE/auxv, ignoring: No such process` | crashed process already gone (test pty children) | s67d (find the crasher) |

## Session (journal, priority ≤ 4) — what is his session, what is our test harness
- Harness noise (headless dwl test runs in /tmp/hl-dwl.*, podman learning-TUI checks): passt
  flow lines, psql/sql/make lines from container names, portal-wlr `couldn't connect to
  context`, Documents portal `fuse init failed: … /tmp/hl-dwl.*/doc`, termfilechooser
  `default cmd … not executable` (a test home with no config). Not session messages; the VM
  run (s67b) decides with a clean session.
- `mako: Failed to parse option 'shadow-color=…'` + `include=` (48×): the PC runs stock
  mako; the repo's patched mako (src/mako/mako.patch) is not installed here. Check in VM.
- `xdg-desktop-portal-gtk: AT-SPI: … Failed to execute program org.a11y.Bus: Permission denied`
  and `Unable to register the application … org.a11y.atspi.Registry: Permission denied`:
  cause found (s67d2): SELinux denies a dbus-run-session bus starting it (unconfined_r may not
  hold gnome_atspi_t); only the self-tests' own bus (tools/hl-dwl.sh) ran into it: opted out there.
- `ddcutil … Open failed for /dev/i2c-N, errno=EACCES`: user not allowed on i2c (s67d).
- `pam_systemd(polkit-N:session): Failed to stat() runtime directory '/run/user/N'` (36×,
  boot -1) and `sudo: pam_systemd … /run/user/N/bus … Permission denied` (33×): sudo/polkit
  sessions for users without a runtime dir (s67d).
- `Dependency failed for xdg-desktop-portal.service` (57×, boot -1), `xdg-desktop-portal-gtk
  … cannot open display` / `Failed with result 'exit-code'`: portal started outside a session
  (s67d).
- `Service file … fr.emersion.mako.service is not named after the D-Bus name
  org.freedesktop.Notifications` (dbus-broker, boot -1): mako's packaging (s67e or a local
  correctly named file, s67d).
- `steam-runtime-launch-client`, `kawa-asobi-world.service … status=9/KILL` (boot -1): s67d.
