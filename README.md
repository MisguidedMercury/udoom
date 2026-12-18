# uDoom

One bootc image for both machines: **Fedora Sway Atomic** with Universal Blue's signed kernel and
NVIDIA (open) drivers, the Intel Arc media/compute stack, **SwayFX + Quickshell** from the
dot-files, and **Steam, Firefox, Discord, Zed, ProtonPlus**.

| Layer | What | Where |
|---|---|---|
| Base | `quay.io/fedora/fedora-sway-atomic:45` | `Containerfile` |
| Kernel + NVIDIA | `ghcr.io/ublue-os/akmods-nvidia-open:main-45` (kernel swapped to match the kmod) | `10-kernel.sh`, `20-gpu.sh` |
| Intel Arc | negativo17 mesa, `intel-media-driver`, `intel-vpl-gpu-rt`, `intel-compute-runtime`; `i915` + `xe` in the initramfs | `20-gpu.sh` |
| Desktop | SwayFX (replaces sway), Quickshell, every Fedora package of the dot-files' base, cli and wayland layers | `30-desktop.sh` |
| Apps (RPM) | Firefox, Steam (RPM Fusion nonfree), `ujust` | `40-apps.sh` |
| Apps (Flatpak, first boot) | Discord, Zed, ProtonPlus, Flatseal | `flatpaks.list` |
| System | TLP (laptop only), charge limit, lid locks, zram + oomd, SDDM theme, staged auto-updates | `system_files/`, `50-system.sh` |

The same image boots on both machines: on one without NVIDIA the nvidia modules just don't load,
and TLP only starts where there is a battery. The `uDoom (SwayFX)` login session adds Sway's
`--unsupported-gpu` flag only when the NVIDIA module is loaded.

## Set up (once)

1. Create a **public** GitHub repo named `udoom` and push this folder to `main`.
   (Public, so `bootc` can pull the image from GHCR without a login.)
2. Signing key, from inside the repo:
   ```sh
   COSIGN_PASSWORD="" cosign generate-key-pair
   gh secret set SIGNING_SECRET < cosign.key
   git add cosign.pub && git commit -m "Add cosign public key" && git push
   ```
   Never commit `cosign.key` (it's in `.gitignore`).
3. Actions tab → enable workflows → run **Build uDoom**. It also rebuilds daily so kernel, driver
   and Fedora updates flow in.
4. After the first push, set the package `ghcr.io/<you>/udoom` to public
   (GitHub → your profile → Packages → udoom → Package settings).

## Switch a machine (VM first)

From the Sway Atomic install:

```sh
sudo bootc switch ghcr.io/misguidedmercury/udoom:latest
systemctl reboot
```

Then, once per user:

```sh
ujust udoom-dotfiles https://github.com/<you>/dot-files   # clone, stow, ~/.local tools, plugins, zsh
```

Log out and pick **uDoom (SwayFX)** on the login screen. Flatpaks install in the background on
first boot (`systemctl status udoom-flatpaks`).

### Secure Boot (NVIDIA machines)

The NVIDIA module is signed with Universal Blue's key. With Secure Boot on, enroll it once:
`ujust enroll-secure-boot-key`, reboot, and complete the blue MOK screen (password: `universalblue`).

### Laptop: games on the NVIDIA GPU

The desktop draws on Intel; Steam games use NVIDIA with launch options `prime-run %command%`.

## Handy commands

| | |
|---|---|
| `ujust udoom-gpu` | which GPUs and drivers are active |
| `ujust udoom-flatpaks` | re-run the Flatpak install |
| `just build` / `just switch-local` | build and boot a local image without CI |
| `just qcow2` | a VM disk of the local image (bootc-image-builder) |
| `sudo bootc rollback` | boot the previous image |

## Credits

Desktop configs from the dot-files repo (MIT, see `/usr/share/udoom/LICENSE.dot-files`).
Kernel/NVIDIA approach from [ublue-os/main](https://github.com/ublue-os/main) and
[ublue-os/image-template](https://github.com/ublue-os/image-template).
