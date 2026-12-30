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
- NVMe PCIe PHY is recalibrated on temperature drift (4 patch series + local fixes for the speed switch and for the stale reference after resume + breadcrumbs for debugging)
- Fn Lock support in hid-asus
- cpufreq correct boost limit
- show full fan pwm
- pmic optional pdr
- RTC driver via GIO
- fix audio randomly not working
- add gpu current limits
- add pmic throttle associations
- enable video decoder and patch so that [qcom-va-driver](https://github.com/radxa-pkg/qcom-va-driver) works
- stateless (DX mode, as on Windows) video decoder and encoder in iris, `iris-dx-dec` and `iris-dx-enc`, for libva-v4l2 (claude opus 5.6). The stateful nodes stay, but only one kind works at a time. https://github.com/r58playz/libva-v4l2 
- fix iris leaking secure memory at every firmware load
- VRR (adaptive sync) on the eDP panel (30-120 Hz) using the DPU INTF AVR hardware; eDP sink ignores MSA timing, `vrr_capable` exposed, panic screen still works with VRR on (5 patches, claude opus 5.5)
- workaround lid-open suspends resuming immediately with pull up fix
- reset EC fan trip points on probe (constantly sends events otherwise)
- don't use the EC interrupt as a wakeup source
- log remoteproc watchdog/fatal errors at critical priority so journald syncs them before a TrustZone reset (crash debugging)
- keep the console size when switching from efifb to msm, so the LUKS prompt isn't cut off at 80 columns (claude opus 5.6)
- firmware TPM (asus only has it over qseecom)
- fix hard lockups on CPU 17 when using the NPU (fastrpc deadlock, backport from linux-arm-msm)
- panic QR code puts the log after a `#`, so opening the link doesn't fail with HTTP 414
- CPU clusters use CL4 while awake and CL5/SS3 only in suspend, to avoid random ~6 s hangs followed by a reset (claude opus 5.6)

## ISO (claude)
Arch install/rescue ISO with this kernel, on the [releases page](https://github.com/r58Playz/linux-a16/releases). Based on archiso's standard `releng` profile (console only) and the unofficial [aarch64 port](https://ports.archlinux.page/aarch64/).

- build in CI: Actions > ISO > Run workflow. Every successful run publishes a release. The kernel is only rebuilt when the PKGBUILD, patches or configs change
- build locally: `sudo iso/build.sh linux-a16-<version>-aarch64.pkg.tar.zst iso/out` (needs `archiso` and `systemd-ukify`)
- write to USB: `dd if=archlinux-a16-<date>-aarch64.iso of=/dev/sdX bs=4M conv=fsync oflag=direct`. Secure Boot must be off
- Wi-Fi uses the A16 board data from linux-firmware commit [1719b915](https://gitlab.com/kernel-firmware/linux-firmware/-/commit/1719b915d60b122a97aaf0ceb3f3386eafc96c53), which isn't in a release yet
- not included: ASUS firmware (`qcadsp8480.mbn`, `adsp_dtbs.elf`, `qccdsp8480.mbn`, `cdsp_dtbs.elf`, `qcvss8480.mbn`), so no audio or hardware video until you add it to `/usr/lib/firmware/qcom/glymur/ASUSTeK/UX3607OA/`. `glymur-fetch-firmware.sh --from-asus` in [zenbook-a16-linux](https://github.com/FixItFoundry/zenbook-a16-linux) downloads it from ASUS

To install, follow the [installation guide](https://wiki.archlinux.org/title/Installation_guide), but replace its `pacstrap` command with:

```sh
pacstrap -K -P /mnt base linux-firmware-qcom linux-firmware-atheros archports-keyring
install -Dm644 /root/board-2.bin /mnt/usr/lib/firmware/updates/ath12k/QCC2072/hw1.0/board-2.bin
pacstrap -U /mnt /root/linux-a16-*.pkg.tar.zst
```

The boot loader has to load the devicetree. With a UKI, put `DeviceTree=/boot/dtbs/qcom/glymur-asus-zenbook-a16-ux3607oa.dtb` under `[UKI]` in `/etc/kernel/uki.conf`.

## extra scripts
- pmic-alarm-log.sh - used to debug my system shutting down due to overheating due to a pmic sensor
- crash-state-log.py - used to log state right before random crash
