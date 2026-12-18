#!/usr/bin/bash
# Initramfs for the swapped kernel (with NVIDIA and Intel drivers in it), then cleanup.
set -euxo pipefail

KVER="$(rpm -q --queryformat='%{EVR}.%{ARCH}' kernel-core)"
export DRACUT_NO_XATTR=1
dracut --no-hostonly --kver "$KVER" --reproducible -v --add ostree -f "/usr/lib/modules/${KVER}/initramfs.img"
chmod 0600 "/usr/lib/modules/${KVER}/initramfs.img"

dnf5 versionlock clear

# No COPR or third-party repo stays switched on in the shipped image
dnf5 -y copr disable ublue-os/packages
dnf5 -y copr disable swayfx/swayfx
dnf5 -y copr disable errornointernet/quickshell
dnf5 config-manager setopt 'rpmfusion*'.enabled=0

# Sanity: the things this image exists for
rpm -q kmod-nvidia nvidia-driver swayfx quickshell steam firefox sddm tlp
[[ -n $(find "/usr/lib/modules/${KVER}" -name 'nvidia*.ko*' -print -quit) ]] || { echo "no NVIDIA module for ${KVER}" >&2; exit 1; }

# /tmp holds the read-only akmods mounts; only clear what the build wrote
find /tmp -mindepth 1 -maxdepth 1 ! -name akmods-rpms ! -name kernel-rpms ! -name work -exec rm -rf {} + || true
find /boot -mindepth 1 -delete 2>/dev/null || true # bootc images ship an empty /boot
find /var/* -maxdepth 0 -type d \! -name cache -exec rm -rf {} + || true
mkdir -p /var/tmp && chmod 1777 /var/tmp
