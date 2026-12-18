#!/usr/bin/bash
# Repositories and the system files from this repo.
set -euxo pipefail

# This repo's files onto / (configs, session wrapper, first-boot services)
cp -avf /ctx/system_files/. /

mkdir -p /var/roothome

dnf5 -y install dnf5-plugins

# negativo17 multimedia: full codecs, Intel media driver, mesa with the patent-encumbered codecs on.
# Universal Blue uses the same repo, and its NVIDIA packages come from negativo17 too.
dnf5 config-manager addrepo --overwrite --from-repofile=https://negativo17.org/repos/fedora-multimedia.repo
dnf5 config-manager setopt fedora-multimedia.priority=90

# RPM Fusion: only for Steam (enabled for one install in 40-apps.sh, then switched off again)
dnf5 -y install \
	"https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm" \
	"https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm"
dnf5 config-manager setopt 'rpmfusion*'.enabled=0

# Universal Blue's packages (ujust, update timers, Secure Boot key enrollment)
dnf5 -y copr enable ublue-os/packages
# Desktop: SwayFX and Quickshell, the same COPRs the dotfiles use on Fedora
dnf5 -y copr enable swayfx/swayfx
dnf5 -y copr enable errornointernet/quickshell
