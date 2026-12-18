# uDoom: one Universal Blue style image for the laptop and the desktop.
# Fedora Sway Atomic + Universal Blue's signed kernel and NVIDIA (open) kmods + Intel Arc media
# stack + SwayFX/Quickshell desktop + Steam. Flatpak apps are installed on first boot.

ARG FEDORA_VERSION=45
# Fedora's official Sway Atomic bootc image (the one you installed in the VM)
ARG BASE_IMAGE=quay.io/fedora/fedora-sway-atomic
# Universal Blue's NVIDIA open kmods. This image also carries the exact kernel the kmods were built
# for, which build_files/10-kernel.sh swaps in, so the driver always matches the kernel.
ARG AKMODS_IMAGE=ghcr.io/ublue-os/akmods-nvidia-open

# Build scripts and files, mounted at build time (not copied into the final image)
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files
COPY flatpaks.list /flatpaks.list

FROM ${AKMODS_IMAGE}:main-${FEDORA_VERSION} AS akmods

FROM ${BASE_IMAGE}:${FEDORA_VERSION}

ARG FEDORA_VERSION=45
ARG IMAGE_NAME=udoom
ARG IMAGE_VENDOR=misguidedmercury

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=bind,from=akmods,source=/rpms,target=/tmp/akmods-rpms \
    --mount=type=bind,from=akmods,source=/kernel-rpms,target=/tmp/kernel-rpms \
    --mount=type=cache,dst=/var/cache/libdnf5 \
    --mount=type=tmpfs,dst=/tmp/work \
    IMAGE_NAME="${IMAGE_NAME}" IMAGE_VENDOR="${IMAGE_VENDOR}" FEDORA_VERSION="${FEDORA_VERSION}" \
    /ctx/build.sh

RUN bootc container lint
