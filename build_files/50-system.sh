#!/usr/bin/bash
# Services, Flathub, branding.
set -euxo pipefail

# Flathub instead of Fedora's Flatpak remote
dnf5 -y remove fedora-flathub-remote || true
mkdir -p /etc/flatpak/remotes.d
curl --retry 3 -fsSLo /etc/flatpak/remotes.d/flathub.flatpakrepo https://dl.flathub.org/repo/flathub.flatpakrepo
install -Dm644 /ctx/flatpaks.list /usr/share/udoom/flatpaks.list

chmod 0440 /etc/sudoers.d/udoom-power
systemctl enable sddm.service
systemctl enable bluetooth.service
systemctl enable NetworkManager.service
systemctl enable tlp.service
systemctl mask systemd-rfkill.service systemd-rfkill.socket # TLP handles radios (tlp-rdw)
systemctl enable systemd-oomd.service
systemctl enable udoom-flatpaks.service
systemctl enable rpm-ostreed-automatic.timer
# bootc's own timer applies updates and reboots by itself; uDoom stages them for your next reboot instead
systemctl disable bootc-fetch-apply-updates.timer 2>/dev/null || true
systemctl enable flatpak-system-update.timer || true
systemctl --global enable flatpak-user-update.timer || true

# Staged automatic image updates (download in the background, apply on next reboot)
if [[ -f /usr/share/ublue-os/update-services/etc/rpm-ostreed.conf ]]; then
	cp /usr/share/ublue-os/update-services/etc/rpm-ostreed.conf /etc/rpm-ostreed.conf
fi

# Name the OS
sed -i \
	-e 's/^NAME=.*/NAME="uDoom"/' \
	-e 's/^PRETTY_NAME=.*/PRETTY_NAME="uDoom (Fedora '"${FEDORA_VERSION}"' Sway Atomic)"/' \
	-e 's/^VARIANT_ID=.*/VARIANT_ID=udoom/' \
	/usr/lib/os-release
echo 'IMAGE_REF="ghcr.io/'"${IMAGE_VENDOR}"'/'"${IMAGE_NAME}"'"' >>/usr/lib/os-release
