#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

image=${1:?missing SD image}
boot=$(partx -g -r -o START -n 1 "$image")
root=$(partx -g -r -o START -n 2 "$image")
files=$(mdir -b -i "$image@@$((boot * 512))" ::/)
for file in fip.bin boot.sd usb.keyboard usb.mouse usb.disk0; do
  grep -Fxi "::/$file" <<<"$files"
done
if grep -Ei '^::/usb\.(rndis0?|ncm)$' <<<"$files"; then
  echo 'Unexpected USB networking on NanoKVM-W' >&2
  exit 1
fi

rootfs=$(mktemp)
trap 'rm -f "$rootfs"' EXIT
dd if="$image" of="$rootfs" bs=4M iflag=skip_bytes skip=$((root * 512)) conv=sparse status=none
apps=$(debugfs -R 'ls -p /kvmapp' "$rootfs")
grep -F '/server/' <<<"$apps"
if grep -F '/kvm_new_app/' <<<"$apps"; then
  echo 'Unexpected first-boot app migration' >&2
  exit 1
fi
debugfs -R 'stat /kvmapp/server/NanoKVM-Server' "$rootfs" | grep 'Type: regular'
wifi=$(debugfs -R 'cat /etc/init.d/S30wifi' "$rootfs")
grep -F '/boot/wpa_supplicant.conf' <<<"$wifi"
test "$wifi" = "$(debugfs -R 'cat /kvmapp/system/init.d/S30wifi' "$rootfs")"
