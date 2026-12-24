#!/usr/bin/env bash
# Set up an Arch Linux aarch64 chroot on a CI runner, with this repository at
# /repo inside it. Enter it with: ROOT/usr/bin/arch-chroot ROOT
set -euo pipefail

(( $# >= 1 && EUID == 0 )) || { echo "usage (as root): $0 ROOT [PACKAGE...]" >&2; exit 1; }
root=$1
shift
repo=$(dirname -- "$(dirname -- "$(realpath -e -- "$0")")")

mirror=https://arch-linux-repo.drzee.net/arch
key=9B2C213B21883BB65CE2FB900CF25682E6BA0751
tarball=archlinux-bootstrap-latest-aarch64.tar.zst

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
fetch() { curl -fL --retry 5 --retry-all-errors -o "$tmp/$2" "$mirror/$1"; }
fetch extra/os/aarch64/public.key public.key
fetch "tarballs/os/aarch64/$tarball" "$tarball"
fetch "tarballs/os/aarch64/$tarball.sig" "$tarball.sig"

# The key comes from the same server, so what counts is the pinned fingerprint.
export GNUPGHOME=$tmp/gnupg
mkdir -m 700 -- "$GNUPGHOME"
gpg --batch --quiet --import "$tmp/public.key"
gpg --batch --status-fd 3 --verify "$tmp/$tarball.sig" "$tmp/$tarball" 3> "$tmp/status"
grep -q "^\[GNUPG:\] VALIDSIG .*$key\$" "$tmp/status" ||
  { echo "the bootstrap tarball isn't signed by $key" >&2; exit 1; }
gpg --batch --export "$key" > "$tmp/pacman.key"
unset GNUPGHOME

mkdir -p -- "$root"
tar --zstd -xpf "$tmp/$tarball" -C "$root" --strip-components=1 --numeric-owner root.aarch64
# pacman's free space check needs / to be a mount point.
mount --bind -- "$root" "$root"
mkdir -p -- "$root/repo"
mount --bind -- "$repo" "$root/repo"
install -m 644 -- "$tmp/pacman.key" "$root/root/pacman.key"

"$root/usr/bin/arch-chroot" "$root" /bin/bash -euo pipefail -s -- "$key" "$@" <<'EOF'
key=$1
shift
pacman-key --init
pacman-key --populate
pacman-key --add /root/pacman.key
pacman-key --lsign-key "$key"
pacman -Syu --noconfirm --needed "$@" < /dev/null
EOF
