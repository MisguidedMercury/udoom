# uDoom recipes (run with: ujust <name>)

# Put your dot-files in place (clone, stow, per-user tools, shell plugins)
udoom-dotfiles url="":
    /usr/bin/udoom-dotfiles {{ url }}

# Re-run the first-boot Flatpak install (Discord, Zed, ProtonPlus, Flatseal)
udoom-flatpaks:
    sudo rm -f /var/lib/udoom/flatpaks.sha256
    sudo systemctl start udoom-flatpaks.service

# Show which GPUs and drivers are active
udoom-gpu:
    #!/usr/bin/bash
    lspci -k | grep -EA3 'VGA|3D|Display'
    echo; echo "NVIDIA module: $([[ -d /sys/module/nvidia ]] && cat /sys/module/nvidia/version || echo not loaded)"
    echo; vainfo 2>/dev/null | grep -E 'Driver version|VAProfile' | head -5 || true
    echo; command -v nvidia-smi >/dev/null && nvidia-smi -L || true

# Run a game on the NVIDIA GPU (laptop): in Steam set launch options to `prime-run %command%`
udoom-prime-help:
    @echo 'Steam > game > Properties > Launch options:  prime-run %command%'
