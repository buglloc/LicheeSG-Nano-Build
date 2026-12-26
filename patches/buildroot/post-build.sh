#!/bin/sh
# The image already contains the init scripts. App migration can remove S30wifi
# if the SDIO driver hasn't registered wlan0 yet.
rm -f "${1:?missing target directory}/kvmapp/kvm_new_app"
