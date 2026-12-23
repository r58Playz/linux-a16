# linux-a16

Custom Linux kernel Arch package for the ASUS Zenbook A16 UX3607OA.

## config
Based on the Arch Linux x86 kernel config + glymur additions.

## patches
- DRM panic (codex) - supports showing DRM panic while eDP is active including with HDR and DSC on (allocates panic fb early). to disable: `msm.dpu_panic=0`
- 20-patch HDR series
- 6-patch DSC on eDP series + fix for stale pointers
- WLAN ASPM uses the PCIe subsystem, with L1 enabled and L1.1/L1.2 disabled
- NVMe root port has L1.1/L1.2 disabled (L1 still enabled), matching Windows
- NVMe PCIe PHY is recalibrated on temperature drift (4 patch series + local fix + breadcrumbs for debugging)
- Fn Lock support in hid-asus
- cpufreq correct boost limit
- show full fan pwm
- pmic optional pdr
- RTC driver via GIO
- fix audio randomly not working
- add gpu current limits
- add pmic throttle associations
- enable video decoder and patch so that [qcom-va-driver](https://github.com/radxa-pkg/qcom-va-driver) works
- stateless (DX mode, as on Windows) video decoder and encoder in iris, `iris-dx-dec` and `iris-dx-enc`, for libva-v4l2 (claude opus 5.6). The stateful nodes stay, but only one kind works at a time. to disable: `qcom_iris.dx=0`. Generated: `make kernel-patches` in libva-v4l2's tools/iris-dx-probe
- fix iris leaking secure memory at every firmware load
- VRR (adaptive sync) on the eDP panel (30-120 Hz) using the DPU INTF AVR hardware; eDP sink ignores MSA timing, `vrr_capable` exposed, panic screen still works with VRR on (5 patches, claude opus 5.5)
- workaround lid-open suspends resuming immediately with pull up fix
- reset EC fan trip points on probe (constantly sends events otherwise)
- don't use the EC interrupt as a wakeup source
- log remoteproc watchdog/fatal errors at critical priority so journald syncs them before a TrustZone reset (crash debugging)
- keep the console size when switching from efifb to msm, so the LUKS prompt isn't cut off at 80 columns (claude opus 5.6)

## extra scripts
- pmic-alarm-log.sh - used to debug my system shutting down due to overheating due to a pmic sensor
- crash-state-log.py - used to log state right before random crash
