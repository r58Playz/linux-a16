pkgname=linux-a16
pkgver=7.4rc4
pkgrel=47
pkgdesc='Qualcomm laptops kernel for the ASUS Zenbook A16 UX3607OA'
arch=(aarch64)
url=https://github.com/linux-msm/laptops-kernel
license=(GPL-2.0-only)
depends=(kmod mkinitcpio)
makedepends=(bc bison clang flex libelf openssl pahole python rust rust-bindgen rust-src zstd)
provides=(KSMBD-MODULE NTSYNC-MODULE VIRTUALBOX-GUEST-MODULES WIREGUARD-MODULE)
options=(!strip !debug)

_commit=65d7ef8be6529b14253ced140462110e07797333
_dtb=qcom/glymur-asus-zenbook-a16-ux3607oa.dtb
_patches=(
  dts-a16-pcie-aspm.patch
  dts-a16-iris.patch
  ath12k-pcie-aspm.patch
  arch-topology-boost-capacity.patch
  cpufreq-boost-limit.patch
  hdr-01-drm-atomic-handle-max-bpc-before-state-allocation.patch
  hdr-02-drm-connector-drop-early-state-allocation-for-max-bpc.patch
  hdr-03-drm-bridge-connector-attach-max-bpc-for-non-hdmi-bridges.patch
  hdr-04-drm-msm-dp-accept-const-sdp-header.patch
  hdr-05-drm-msm-dp-support-multiple-generic-sdp-slots.patch
  hdr-06-drm-msm-dp-keep-runtime-pm-outside-connection-lock.patch
  hdr-07-drm-msm-dp-serialize-stream-operations-with-hpd.patch
  hdr-08-drm-msm-dp-track-phy-power-ownership.patch
  hdr-09-drm-msm-dp-unwind-failed-stream-enable.patch
  hdr-10-drm-msm-dp-report-stream-failures-through-link-status.patch
  hdr-11-drm-msm-dp-cache-edp-link-caps.patch
  hdr-12-drm-msm-dp-rebuild-edp-stream-on-modesets-leaving-self-refresh.patch
  hdr-13-drm-msm-dp-track-output-bit-depth-in-bridge-state.patch
  hdr-14-drm-msm-dp-clear-stale-msa-colorimetry-bits.patch
  hdr-15-drm-msm-dp-flush-vsc-updates-when-leaving-yuv420.patch
  hdr-16-drm-msm-dp-disable-psr-for-yuv420.patch
  hdr-17-drm-msm-dp-track-vsc-packets-in-bridge-state.patch
  hdr-18-drm-msm-dp-signal-bt2020-rgb.patch
  hdr-19-drm-msm-dp-serialize-video-test-state-changes.patch
  hdr-20-drm-msm-dp-add-static-hdr-metadata.patch
  dsc-01-drm-msm-dp-pass-data-size-to-sdp-parity-helper.patch
  dsc-02-drm-msm-dp-read-sink-dsc-and-fec-capabilities.patch
  dsc-03-drm-msm-dp-add-forward-error-correction.patch
  dsc-04-drm-msm-dp-program-display-stream-compression.patch
  dsc-05-drm-msm-dpu-support-dsc-on-displayport.patch
  dsc-06-drm-msm-dp-enable-dsc-for-sst-streams.patch
  dsc-07-drm-msm-dpu-clear-released-dsc-blocks.patch
  drm-msm-dpu-a16-panic.patch
  qcom-pmic-glink-optional-pdr.patch
  rtc-qcom-pmic-gio.patch
  asus-glymur-ec-a16-fan-pwm.patch
  asus-glymur-ec-exit-standby-on-probe.patch
  asus-glymur-ec-reset-fan-trips-on-probe.patch
  dts-a16-ec-no-wakeup.patch
  hid-asus-zenbook-a16-keyboard-fn-lock.patch
  soundwire-qcom-disable-interrupt-before-gating-clock.patch
  soundwire-qcom-wait-for-link-stop-before-gating-clock.patch
  dts-a16-pmic-thermal.patch
  drm-msm-a8xx-x285-clx.patch
  pcie-recalib-01-thermal-of-add-thermal-zone-get-zone-by-node-api.patch
  pcie-recalib-02-dt-bindings-pci-qcom-pcie-x1e80100-add-qcom-pcie-rec.patch
  pcie-recalib-03-pci-qcom-recalibrate-the-phy-on-temperature-drift.patch
  pcie-recalib-04-arm64-dts-qcom-glymur-describe-the-pcie-thermal-inpu.patch
  pcie-recalib-05-local-pci-qcom-wait-for-the-recalibration-speed-switch.patch
  pcie-recalib-06-local-pci-qcom-crit-breadcrumbs.patch
  pcie-recalib-07-local-pci-qcom-reset-stale-reference.patch
  0001-media-iris-support-decode-order-output-on-HFI-gen2.patch
  0002-media-iris-allow-larger-capture-buffer-pools-on-HFI-.patch
  0004-media-iris-Preserve-timestamps-on-error-buffers.patch
  0005-media-iris-Recycle-decoder-buffers-for-non-display-p.patch
  0006-media-iris-release-firmware-metadata.patch
  0007-media-iris-add-stateless-DX-mode.patch
  vrr-01-drm-msm-dpu-add-intf-adaptive-variable-refresh-ops.patch
  vrr-02-drm-msm-dp-let-edp-sinks-ignore-msa-timing.patch
  vrr-03-drm-msm-dp-expose-vrr-capable-on-edp.patch
  vrr-04-drm-msm-dpu-drive-adaptive-refresh-from-vrr-enabled.patch
  vrr-05-drm-msm-dpu-keep-panic-screen-working-with-avr.patch
  gpio-keys-skip-redundant-switch-wakeup.patch
  remoteproc-qcom-q6v5-crit-fatal.patch
  dummycon-keep-size-on-takeover.patch
  tpm-qcom-qsee-01-firmware-qcom-scm-add-tpm-type-query.patch
  tpm-qcom-qsee-02-firmware-qcom-qseecom-register-tpm-app.patch
  tpm-qcom-qsee-03-tpm-add-qsee-transport-driver.patch
  tpm-qcom-qsee-04-local-adapt-to-glymur.patch
  dts-a16-ftpm-clocks.patch
  pmdomain-suspend-only-idle-states.patch
  dts-a16-cl4-runtime-cl5-suspend.patch
  fastrpc-lock-free-put-work-scheduling.patch
)
source=(
  "linux-a16-source.tar.gz::https://codeload.github.com/linux-msm/laptops-kernel/tar.gz/${_commit}"
  a16.config
  arch-arm64.config
  a16-initramfs.conf
  "${_patches[@]}"
)
sha256sums=(
  bc97179ed31318156376bfcc9813553fd9c66c2414ca0a4b4b9df0737b78e448
  668f63b7cc07c3f136c54458a5898466f1f62402dfa87db9dea0d88683f6bfe2
  79e1154aac8c2b3da19e61c0ee67a4f6255884cdf8eed136889948a2f18cc098
  613ac637b3f89f845898aff82b2f034fbe748771a098d1aefa240eebe2519fce
  0debb3209244c253d937af7dec3fd46bd1649adf4f6a2acc2ec36ba61944ff1d
  1a133b3cd136b91501ec4164e1a332f5e027df4e7b0541714a73e42ecdb7efdd
  23787ed6778707c11aef3e08e8b45b3c6b694dbfd7ef4de325c0eb4a29842762
  790183926d1c0c9772c3ada95a3f3470743e5a40c9888e4464386bf4b7def6fe
  17a297b0cb0a8c6e703ed5bda26d6bc42393ae316b5de7eae150d33969e7e9b0
  e6fda27c14ac07964ed77db29f688f6f9267dae0bb6025c332e136a3fd02f896
  a08f80d171130d32d1433eb2e939d95be1cec8f62c89ac4913ce8f2959535204
  1203c8dfb1f0277a6d66020012c3bcf29ffb3d6751aca5a94b95f2e6b0bc9e92
  07198780a1edbfbaf12cea805cb33907204cac26fb68cbfaeec8e9cc00a5c999
  1cfbd9490826d4d2251a9bcac2e512040c8b242580b0d9fc39bfcb17becb1a73
  c522f63240a593afb5226b4e93fb37b85d3ea2efd3f830731f8afea4fdfbb3ec
  5d15f47632ec2aad1b27280c2ceeacc4e5ab3103f8a5c724773f6cb3a35c2555
  8624af658704ef141aac70f640662ff561a928c41ffc3718b96dd3c481ae34c2
  046c684aa77a2ad0483efdbe57e063a0c81e69c25bf834c5d442a352ec1c0000
  75677b89c4e39534c8f989221ba260c073f057407c713dd4dfe34c617d233f85
  7e46b0f165b0ef4e1ed1fb64173896202b1433412a8bad5ea1ae7d3beb488903
  2fc875d15f843d98ec9173d5628dd51fc7bb1af72896f5f1d1b2d06e7c831637
  08244b0da0f8f3fed5eeeead5ec37070027eeb2fe2ea2e0eeb624b841e7adca6
  6b96b98cceeb530f33c44d6485144dfaa8a7a49338d44946380cea6a57566834
  c32ff2dfb1379fa3f1e4a6daaa736db3c3d5b258213cdd22def38e5839abcc75
  d6a4a90fe6105a4c9bd04545e96f1cdec8a2ae1a81acfbec2e009817bfca5ed9
  8ddeddd48ec2baef6aa38fcea239cc61008637826203c71b2b8cc1b635435a33
  2787175d162468d7a9ef21862d712c1285595b77df217db8dc0d748fbd3d811b
  fb6e88873f99eda66fda11eb13beb232178ab5a53f01f0c639c5d303e2c83e85
  013dd7c34988204ac41e146d9ecf1b36448674fabfd9813a03e633522cb4cdd3
  397b114fb5ed16eef297a890a9589b4e7e2257f81e98609e8e37272f913371cf
  c6390c4d6f4e9f5a1e5ab12301372ccd4e58d5dd0c9fa11bcee2bd8ecc3ca99d
  a059375ee04d9846138e5f9d7b725d33c0ced3dde47788ed43a4d5ffc94f4af9
  cf5cd7794800a326113281590332900d35b4afef3d8716573145a8e553829fe8
  d08ab606c0fcf79ea5dd88101a363a14207de0cd605256ae99cc1490f7f29554
  684a12c454b6ae2cfddce20ae955a4a819e72f4e19c1ef328302a826ffc53e95
  36d662567012d1c9541f8d4e62740f8cbc59b603ddfa22385f77941171c7e510
  6ed9bcaa291935337bdd4766e47a483d82e6a92a5a2caddfd82772d83ab22b30
  8775011b7d54b85aac9d91168d95c209856957d42315a6e7e9d829e27eb3ce40
  2a200ad4f491d4d578967a7821aeb19602a2dcff2f78d53f27780ca43f28ca86
  c90f8b8fd4db7031f3bdb73b1229af2815c7f3ee3f48f888c3ee3fd7ea551a4f
  f5843ccb62ff570ef530ce97c369cbde7135c979ed8872f0e4f9e8c81b8c70c5
  664044cac47f244f2eb0de3ee1edf4154c0c7bb38031c7196a2261462596ac25
  31935ba24f865e844bbb4330d12d12491890a3c498a52be356326315ad725273
  7091fc369349aa97bba8d758577c1891f46ce1618c559ed81cfeb6509da19826
  f315d0e2985dc306821f7f2e63d13846bdce40d9a6f8831f93baf28f96af4973
  90b1b8948aaf662361a154d629440adb5fae3b133524f39b26e4c4c68d1c4ad8
  9490513363149d3b723200b4dfadad67f97f09dc70189f7453732f3c375c6ce9
  bac35946e814a0a055dc9a50065c5318592e8a2ac1362ebcb21c464575ac8208
  db57eb3e6b62f1f6a6ef4631d3f6cf29d04d28c89ab57b278d4ba49d98f868fc
  47b26c2e825fed8a39f7e311ed03b79e434ac6475efacf4a2587c803630e581b
  46821748dcd2e2bd6b8ef62bf0da928213db10edf8806301b21b925cdbf998f4
  d4be6e837ef9082d8f60d90f2fa162e8f2f626fe0eb813c71cfdfa9ec4a8462c
  ef7bd04b30b16b626a250f6b4da033fd6d2ced0135b162d4324eb17e559b7821
  91782cd27467f3f8f21bb0fac4b4299542ca9787bf34bfb1c0cf0ccd968a1e23
  4b2c8d476c90bc7208f0fa4962853ea0e3db8a8bc5404c72005ff17989606a3f
  21295e18c7fb35deddde90a03742d73a7e8edc7808123ed3ce7831d35d5116bd
  5dac7cfa8a0fbf6f33428cfa7c43da02b6ebb75a05b93fbffdc7dcfff87ab0dc
  75321dfa1731fcebcc171129e6f290ff6dd97b244ff087b25357673f9696ca52
  f8cf222758c711a3589e76d49bf9d6bdb83c16365890b6e3aa9890aae3dc17f2
  1a9b69600e0346b469e6a91f1527ea34011b793555838e60303638de6616db4a
  6dfd6d6b11df7a0cee0ba9f43e610d5f79ba73bde1eceb7c2af92e09c8eab33d
  cb3e9a68239fcaca3c5b44a5379c60a35896e808a89951aff3fbe697665ae10a
  819acc5d792e3156c828630ba85324988a5248d06573f7cdbd0f856c59e1c161
  7eb316cbfbcb67e6cce35f28a50f32399e2a4603bfcadf52271c4cfcc8fe2e21
  f590ebedd5998e2f749306849c14d06e9f768273fb416b4fc6fcf6087b2a77d7
  827e86c2d4d68a918b553b618d068616428c2ff32eb0e721a98c93935180476e
  a1f8583698566c854cd5cfb221c91a27a59b4806054a46fc6d3af899fe538213
  9cd6a670a4671dc001debad1942125739ed620d90fc49f974d14a7a77003d298
  71ec5dd10b5899ec8f24a78c8db26971fd4843d6949c364dfeadbe2896e82efd
  5576bad80aede882526a4f4305a680c628eb842547b37a35055f308f3feb6ad8
  79779affe39b2c84d3032c4f9bb543e460e0dc3bcc55fab8b6d02508bd6e3d0a
  7a9481904d5652c59dc9aea8637ab7251c5dcc9602d35606e7027a6ecdcaecf0
  55174ac035be512d66d587824ca25ce344c5ed9841704f82104ae5521eb03aac
  29f5cfa31df3817c6f15c91b5e321d8ab571d4703817565e86cfb66cc9a4353b
  c0605140a30d8eab35154c755ed7efbe246923350101bbe0102e2f6d714d0317
  595f0a9af62ff4922ca46ba7c8179e2d3ee210a3939480fdaa0a25c5dce47c04
  506e9c67a1420c34cdc50e469f1be150f6a3b344106f28de72a98c80fca2e571
)

prepare() {
  cd "laptops-kernel-${_commit}"
  local change
  for change in "${_patches[@]}"; do
    patch -Np1 --fuzz=0 -i "$srcdir/$change" || return
  done

  make ARCH=arm64 defconfig laptops.config
  # Retain settings the Qualcomm baseline already enables, including built-in
  # boot drivers. Add the stock Arch drivers and features that are missing.
  awk -F= '
    NR == FNR { if (/^CONFIG_.*=[ym]$/) enabled[$1] = 1; next }
    /^CONFIG_.*=[ym]$/ && $1 !~ /^CONFIG_ARCH_/ && !($1 in enabled)
  ' .config "$srcdir/arch-arm64.config" > arch-additions.config
  ARCH=arm64 scripts/kconfig/merge_config.sh -m .config arch-additions.config "$srcdir/a16.config"
  make ARCH=arm64 olddefconfig

  # These symbols back package dependencies and the advertised Arch features.
  local option
  for option in RUST DEBUG_INFO_BTF SMB_SERVER NTSYNC VBOXGUEST WIREGUARD; do
    if ! grep -Eq "^CONFIG_${option}=[ym]$" .config; then
      printf 'Arch kernel feature CONFIG_%s was disabled by Kconfig.\n' "$option" >&2
      return 1
    fi
  done
}

build() {
  cd "laptops-kernel-${_commit}"
  make ARCH=arm64 LOCALVERSION= Image modules "$_dtb"
}

package() {
  cd "laptops-kernel-${_commit}"
  local release modules
  release=$(make -s ARCH=arm64 LOCALVERSION= kernelrelease)
  modules="$pkgdir/usr/lib/modules/$release"
  install -Dm644 arch/arm64/boot/Image "$modules/vmlinuz"
  install -Dm644 "arch/arm64/boot/dts/$_dtb" "$pkgdir/boot/dtbs/$_dtb"
  # Where the linux-dtbs package puts them, and where mkarchiso looks.
  install -Dm644 "arch/arm64/boot/dts/$_dtb" "$modules/dtb/$_dtb"
  install -Dm644 "$srcdir/a16-initramfs.conf" "$pkgdir/etc/mkinitcpio.conf.d/10-a16-hardware.conf"
  printf '%s\n' "$pkgname" > "$modules/pkgbase"
  make ARCH=arm64 LOCALVERSION= INSTALL_MOD_PATH="$pkgdir/usr" INSTALL_MOD_STRIP=1 modules_install
  rm -f "$modules/build" "$modules/source"
}
