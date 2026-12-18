#!/usr/bin/bash
# Swap Fedora's kernel for the exact one Universal Blue built the NVIDIA kmods against (same
# approach as ublue-os/main). Without this the kmod and the kernel drift apart and NVIDIA breaks.
set -euxo pipefail

KERNEL_PKGS=(kernel kernel-core kernel-modules kernel-modules-core kernel-modules-extra kernel-tools kernel-tools-libs)
for pkg in "${KERNEL_PKGS[@]}"; do
	rpm -q "$pkg" >/dev/null 2>&1 && rpm --erase --nodeps "$pkg"
done
rm -rf /usr/lib/modules

KVER="$(find /tmp/kernel-rpms/kernel-core-*.rpm -prune -printf '%f\n' | sed 's/^kernel-core-//; s/\.rpm$//')"

# kernel-install would run dracut and rpm-ostree here; the initramfs is built once at the end instead
cd /usr/lib/kernel/install.d
mv 05-rpmostree.install 05-rpmostree.install.bak
mv 50-dracut.install 50-dracut.install.bak
printf '#!/bin/sh\nexit 0\n' | tee 05-rpmostree.install 50-dracut.install >/dev/null
chmod +x 05-rpmostree.install 50-dracut.install

dnf5 -y install \
	"/tmp/kernel-rpms/kernel-${KVER}.rpm" \
	"/tmp/kernel-rpms/kernel-core-${KVER}.rpm" \
	"/tmp/kernel-rpms/kernel-modules-${KVER}.rpm" \
	"/tmp/kernel-rpms/kernel-modules-core-${KVER}.rpm" \
	"/tmp/kernel-rpms/kernel-modules-extra-${KVER}.rpm"

mv -f 05-rpmostree.install.bak 05-rpmostree.install
mv -f 50-dracut.install.bak 50-dracut.install
cd -

dnf5 versionlock add kernel kernel-core kernel-modules kernel-modules-core kernel-modules-extra
rpm -qa 'kernel*'
