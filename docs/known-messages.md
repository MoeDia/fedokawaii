# Known messages: upstream lines we leave alone

Lines that appear on this PC's boot and are not ours to fix. Each one has the exact text, the
cause, the first-party source and why it is harmless. Collected from dmesg of the boot of
Sun 8 Nov 2026 (the PC's kernel 7.2.13-200), see `.claude/notes/r28-s67-inventory.md`.
Source links are the Linux tree on GitHub (`torvalds/linux`, master, read Tue 10 Nov 2026).
Lines that are ours (mako options, the portal and i2c errors) are not here: they are fixed
under s67d. One of ours stays on purpose and is listed here: amdgpu's Overdrive notice.

This table is a gate: `tools/boot-messages.py` reads every VM install's warnings and errors
(`tools/vm-iso-test.sh`, `tools/vm-smoke.sh`, so the release ISO too) and fails the run on any line
without a row here. A row needs all four cells; `…` in the line stands for any text.

| Exact line | Cause | Source | Why harmless |
|---|---|---|---|
| `virt/tdx: TDX not supported by the host platform` | The kernel probes Intel Trust Domain Extensions on every x86 boot; this PC is an AMD Ryzen. | `arch/x86/virt/vmx/tdx/tdx.c` (`pr_err("TDX not supported by the host platform\n")`) | A feature probe answering "no". Nothing uses TDX here. Upstream prints it at error level whatever the CPU. |
| `amdgpu 0000:03:00.0: [drm] REG_WAIT timeout 1us * 150000 tries - optc401_disable_crtc line:235` (twice) | Display Core waits for the timing generator to stop while taking over from the firmware framebuffer. | `drivers/gpu/drm/amd/display/dc/dc_helper.c` (`DC_LOG_WARNING("REG_WAIT timeout …")`), caller `optc401_disable_crtc` in `…/dc/optc/dcn401/dcn401_optc.c` | A warning at handoff only; the display comes up and stays up. If it ever appears after login, it is a bug to report to amdgpu (drm/amd issue tracker). |
| `workqueue: name exceeds WQ_NAME_LEN. Truncating to: hdmi_frl_status_polling_workque` | The amdgpu HDMI FRL polling workqueue has a name longer than the workqueue limit. | `kernel/workqueue.c` (`pr_warn_once("workqueue: name exceeds WQ_NAME_LEN. Truncating to: %s\n")`); the name comes from amdgpu's DC code (`hdmi_frl` in `drivers/gpu/drm/amd/display/`) | The name is cut; the queue works. Printed once; fixed upstream only by a shorter name. |
| `block nvme0n1: No UUID available providing old NGUID` | The drive reports a namespace identifier (NGUID) but no UUID, so the kernel uses the old identifier. | NVMe host driver, `drivers/nvme/host/`. The text is not in `core.c` at master any more (checked by search), so this kernel's exact file is not confirmed. | An informational note about the drive's identifiers. Disk names and mounts use filesystem UUIDs, not this one. |
| `BTRFS … scrub: checksum error …` (3 files) | Real data errors found by our scrubs, not boot noise. | btrfs scrub output, `journalctl -k` | Not harmless: tracked in the r28 scrub rows and never filtered. |
| `amdgpu: Overdrive is enabled, please disable it before reporting any bugs unrelated to overdrive.` (taints the kernel, bit 2 `S`) | **Ours, kept on purpose**: `AMDGPU_ARG=amdgpu.ppfeaturemask=0xfff7ffff` (`lib/common.sh`), amdgpu's default mask plus OverDrive (bit 14). | LACT `docs/Overclocking-(AMD).md` (github.com/ilya-zlobintsev/LACT, read Tue 10 Nov 2026): OverDrive is required for clocks and voltages, a power cap above default, and fan control on RDNA3+. The RX 9060 XT is RDNA4. | Without it LACT cannot set this card's fan curve. The taint is expected: `fedokawaii-report` BOOT-24 and GPU-05 allow exactly this line and bit, nothing else. When reporting an amdgpu bug, boot once without the argument. |
