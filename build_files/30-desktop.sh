#!/usr/bin/bash
# The desktop from the dotfiles: SwayFX, Quickshell, and every package of the base, cli and wayland
# layers (Fedora column of packages/*.txt). Tools the dotfiles install into ~/.local (starship,
# lazygit, yazi, fonts, icons...) stay there: udoom-dotfiles installs them per user.
set -euxo pipefail

# SwayFX replaces Fedora's sway (same config, plus blur, shadows and rounded corners)
dnf5 -y install --allowerasing swayfx
dnf5 -y install quickshell

PACKAGES=(
	# base.txt
	kitty copyq libnotify gammastep wireplumber pipewire-pulseaudio brightnessctl playerctl
	mpd mpc ImageMagick tesseract tesseract-langpack-eng rofi rsms-inter-fonts
	google-noto-sans-devanagari-fonts google-noto-color-emoji-fonts adw-gtk3-theme qt5ct qt6ct
	zram-generator NetworkManager bluez upower polkit pavucontrol tlp tlp-rdw sddm
	# cli.txt
	zsh tmux neovim vim-enhanced git git-delta git-lfs make gcc stow jq unzip python3 nodejs npm
	fd-find eza fzf ripgrep bat zoxide cava fastfetch btop pgcli pspg uv
	# wayland.txt
	foot swayidle swaylock swaybg grim slurp wl-clipboard wtype qt5-qtwayland
	xdg-desktop-portal-wlr xdg-desktop-portal-gtk
	# autotiling is a pipx install in the dotfiles
	pipx
	# what the dotfiles' scripts lean on
	curl wget xdg-utils xdg-user-dirs flatpak
)
# TLP manages power (the dotfiles' choice). Fedora ships tuned + tuned-ppd, which conflict with
# TLP at the package level, so they go first.
dnf5 -y remove tuned tuned-ppd power-profiles-daemon || true
dnf5 -y install --skip-unavailable "${PACKAGES[@]}"
