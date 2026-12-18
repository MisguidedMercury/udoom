# Local builds and tests (needs podman and just; both ship on Universal Blue images)
image := "udoom"

# Build the image locally (as root, so bootc can switch to it)
build:
    sudo podman build --pull=newer -t localhost/{{ image }}:latest .

# Switch this machine to the locally built image (reboot afterwards)
switch-local: build
    sudo bootc switch --transport containers-storage localhost/{{ image }}:latest

# Build a qcow2 VM disk from the local image with bootc-image-builder, into ./output
qcow2: build
    mkdir -p output
    sudo podman run --rm -it --privileged --pull=newer \
      --security-opt label=type:unconfined_t \
      -v ./output:/output -v /var/lib/containers/storage:/var/lib/containers/storage \
      quay.io/centos-bootc/bootc-image-builder:latest \
      --type qcow2 --rootfs btrfs --local localhost/{{ image }}:latest

# Shellcheck the build scripts
lint:
    shellcheck build_files/*.sh system_files/usr/bin/udoom-* system_files/usr/libexec/*
