#!/usr/bin/bash
# Apps that belong in the image: Firefox and Steam. Discord, Zed and ProtonPlus are Flatpaks
# (flatpaks.list), installed on first boot.
set -euxo pipefail

dnf5 -y install firefox

# Steam from RPM Fusion nonfree (the native client sees the NVIDIA/Arc drivers and their 32-bit
# libs directly, and ProtonPlus manages its Proton versions in ~/.steam)
dnf5 -y install --enablerepo=rpmfusion-nonfree-steam --enablerepo=rpmfusion-nonfree --enablerepo=rpmfusion-free steam

# Universal Blue tooling: ujust (incl. `ujust enroll-secure-boot-key` for the NVIDIA kmod),
# automatic image and Flatpak updates
dnf5 -y install ublue-os-just ublue-os-update-services
