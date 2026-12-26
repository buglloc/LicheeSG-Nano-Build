#!/bin/bash
set -e

cd "$(dirname "$0")"
wifi_patch="$PWD/patches/buildroot/0087-nanokvm-w-wifi.patch"
target="buildroot/package/nanokvm-sg200x/${wifi_patch##*/}"

ln -sT "$wifi_patch" "$target"
trap 'rm -f "$target"' EXIT

./build-nanokvm.sh --maix-cdk
