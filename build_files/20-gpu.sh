#!/usr/bin/bash
# GPUs: Intel Arc (mesa + media/compute from negativo17) and NVIDIA (Universal Blue's open kmods).
# Both live in the one image; on a machine without NVIDIA the nvidia modules simply don't load.
set -euxo pipefail

# Mesa and the Intel media stack from negativo17 (hardware video decode/encode on Arc: VA-API, QSV)
OVERRIDES=(
	intel-gmmlib
	intel-mediasdk
	intel-vpl-gpu-rt
	libheif
	libva
	libva-intel-media-driver
	mesa-dri-drivers
	mesa-filesystem
	mesa-libEGL
	mesa-libGL
	mesa-libgbm
	mesa-va-drivers
	mesa-vulkan-drivers
)
dnf5 -y distro-sync --skip-unavailable --repo=fedora-multimedia "${OVERRIDES[@]}"
dnf5 versionlock add "${OVERRIDES[@]}"

# Arc extras: OpenCL/Level Zero compute, VA-API and Vulkan tools for checking it works
dnf5 -y install --skip-unavailable \
	intel-compute-runtime \
	intel-level-zero \
	libva-utils \
	vulkan-tools \
	nvtop

# NVIDIA: Universal Blue's installer (driver, 32-bit libs for Steam, egl-wayland, VA-API bridge,
# container toolkit). IMAGE_NAME=sway: no GNOME/KDE extras.
IMAGE_NAME=sway /tmp/akmods-rpms/ublue-os/nvidia-install.sh

# Load the Intel driver early too. ublue's dracut config preloads i915; newer Arc GPUs (Lunar Lake,
# Battlemage) use the xe driver, so it goes in as well.
sed -i 's@ i915 @ i915 xe @' /usr/lib/dracut/dracut.conf.d/99-nvidia.conf
cat /usr/lib/dracut/dracut.conf.d/99-nvidia.conf
