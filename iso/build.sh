#!/usr/bin/env bash
# Build an Arch Linux live ISO around a linux-a16 package.
# Run as root on aarch64 Arch. Needs archiso, mkinitcpio and systemd-ukify.
set -euo pipefail
shopt -s inherit_errexit

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

(( $# == 2 )) || die "usage: $0 KERNEL_PACKAGE OUTPUT_DIR"
kernel_pkg=$(realpath -e -- "$1")
mkdir -p -- "$2"
out=$(realpath -e -- "$2")
here=$(dirname -- "$(realpath -e -- "$0")")

dtb=qcom/glymur-asus-zenbook-a16-ux3607oa.dtb
[[ $(pacman -Qqp -- "$kernel_pkg") == linux-a16 ]] || die "$kernel_pkg is not a linux-a16 package"

# linux-firmware's A16 Wi-Fi board data, newer than the 20261124 release. Once a
# release has it, drop this and the steps in motd and README.md.
board_commit=1719b915d60b122a97aaf0ceb3f3386eafc96c53
board_path=ath12k/QCC2072/hw1.0/board-2.bin
board_sha256=c46bb99c12a12c996a0dbf5dd2fc1aed129f9e1aaa9eb85192bd78ab6d414682

# A new directory each time: mkarchiso resumes in an old one, and a crashed run
# can leave mounts in it, so never delete one recursively without looking.
work=$(mktemp -d -- "$here/work.XXXXXX")
chmod 755 -- "$work"
profile=$work/profile
echo "Working in $work"

cp -R -- /usr/share/archiso/configs/releng "$profile"
rm -- "$profile"/efiboot/loader/entries/*.conf
cp -R -- "$here/airootfs" "$here/efiboot" "$profile/"

grep -vxFf "$here/packages.remove" -- "$profile/packages.aarch64" > "$work/packages"
sort -u -- "$work/packages" "$here/packages.add" > "$profile/packages.aarch64"

# memdisk is for BIOS network boot. It needs x86-only syslinux, and mtdblock,
# which a16.config disables because probing it stalls the SoC.
sed -i 's/ memdisk / /' "$profile/airootfs/etc/mkinitcpio.conf.d/archiso.conf"

cat >> "$profile/profiledef.sh" <<'EOF'

# linux-a16
iso_name="archlinux-a16"
iso_label="A16_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="linux-a16 <https://github.com/r58Playz/linux-a16>"
iso_application="Arch Linux Live/Rescue medium for the ASUS Zenbook A16"
bootmodes=('uefi.systemd-boot')
kernel_params_aarch64=""
EOF

curl -fL --retry 3 -o "$work/board-2.bin" \
  "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/$board_commit/$board_path"
sha256sum -c - <<< "$board_sha256  $work/board-2.bin"
install -Dm644 -- "$work/board-2.bin" "$profile/airootfs/usr/lib/firmware/updates/$board_path"
install -Dm644 -t "$profile/airootfs/root" -- "$work/board-2.bin" "$kernel_pkg"

# mkarchiso installs from repositories only, so give the kernel a temporary one.
# This pacman.conf is for the build; the live system gets airootfs/etc/pacman.conf.
mkdir -- "$work/repo" "$work/cache"
cp -- "$kernel_pkg" "$work/repo/"
repo-add -q "$work/repo/a16.db.tar.gz" "$work/repo/${kernel_pkg##*/}"
sed -e '/^CheckSpace/d' \
  -e "/^\[options\]/a CacheDir = $work/cache/ /var/cache/pacman/pkg/" \
  -e "0,/^\[forge\]/s||[a16]\nSigLevel = Optional TrustAll\nServer = file://$work/repo\n\n&|" \
  "$here/airootfs/etc/pacman.conf" > "$profile/pacman.conf"

mkarchiso -v -w "$work/build" -o "$work/out" "$profile" 2>&1 | tee "$work/mkarchiso.log"
# mkinitcpio runs from a pacman hook, and pacman ignores failing hooks.
! grep -F '==> ERROR:' "$work/mkarchiso.log" || die "mkinitcpio failed"

# mkarchiso only warns when it can't add the devicetree, and the A16 won't boot
# without it. Check that and the other parts this script is responsible for.
echo "Checking the ISO"
boot=$work/build/iso/arch/boot/aarch64
rootfs=$work/build/iso/arch/aarch64/airootfs.sfs

bsdtar -xOf "$kernel_pkg" "boot/dtbs/$dtb" > "$work/a16.dtb"
ukify --json=short inspect "$boot/vmlinuz-linux-a16" > "$work/sections.json"
grep -qF "$(sha256sum < "$work/a16.dtb" | cut -d' ' -f1)" "$work/sections.json" ||
  die "the kernel image doesn't contain $dtb"
grep -qF '".hwids"' "$work/sections.json" || die "the kernel image has no hardware IDs"

mdir -b -i "$work/build/efiboot.img" ::/arch/boot/aarch64 > "$work/esp.txt"
for file in vmlinuz-linux-a16 initramfs-linux-a16.img; do
  grep -qF "/$file" "$work/esp.txt" || die "$file is missing from the EFI partition"
done

lsinitcpio "$boot/initramfs-linux-a16.img" > "$work/initramfs.txt"
for file in /nvme.ko /uas.ko /msm.ko hooks/archiso; do
  grep -qF "$file" "$work/initramfs.txt" || die "$file is missing from the initramfs"
done

unsquashfs -l -d '' "$rootfs" > "$work/rootfs.txt"
for file in "/usr/lib/firmware/updates/$board_path" /root/board-2.bin "/root/${kernel_pkg##*/}"; do
  grep -qxF "$file" "$work/rootfs.txt" || die "$file is missing from the root image"
done

mv -- "$work"/out/*.iso "$out/"
rm -rf --one-file-system -- "$work"
ls -lh -- "$out"/*.iso
