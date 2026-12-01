# linux-a16

Custom Linux kernel Arch package for the ASUS Zenbook A16 UX3607OA.

## config
Based on the Arch Linux x86 kernel config + glymur additions.

## patches
- DRM panic (codex) - supports showing DRM panic while eDP is active including with HDR and DSC on (allocates panic fb early). to disable: `msm.dpu_panic=0`
- 20-patch HDR series
- 6-patch DSC on eDP series + fix for stale pointers
- WLAN ASPM going through the PCIe subsytem
- WLAN ASPM disable (otherwise wifi crashes the system after a couple minutes)
- Fn Lock support in hid-asus
- cpufreq correct boost limit
- show full fan pwm
- pmic optional pdr
- RTC driver via GIO
- fix audio randomly not working

## extra scripts
- pmic-alarm-log.sh - used to debug my system shutting down due to overheating due to a pmic sensor
