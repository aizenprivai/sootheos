# QuickOS AI 6.0 — AI-First Arch Linux Daily Driver

```text
   ▄▄██████▄▄
 ▄██▀      ▀██▄   QuickOS AI 6.0 (Neural Obsidian · Arch Linux)
███   ✦      ███  linux + linux-lts · Hyprland 0.57+ (Lua) · Zsh
███      ▄   ███  Btrfs + Snapper + grub-btrfs · Neural Plymouth Splash
 ▀██▄   ▀██▄██▀   Antigravity · VS Code · Claude Code · Ollama · Docker
   ▀▀██████▀▀▀██▄
     ──────────▀
```

An **AI-first, crash-proof Arch Linux daily driver** built around the **Neural Obsidian** aesthetic — combining a custom **60 FPS Plymouth orbital boot animation**, native **Hyprland 0.57+ Lua**, **Btrfs + Snapper + `grub-btrfs`** automatic rollback snapshots, a custom extensible **`quick` CLI**, universal GPU support (**Intel + AMD + NVIDIA-open**), LUKS encrypted USB persistence, and a 5-step offline PC installer.

Website: **https://aizenprivai.github.io/sootheos/**

![QuickOS AI Desktop](docs/assets/desktop.png)

## Highlights

- **Custom Neural Boot Animation (`quickos-neural`):** 60 FPS Plymouth boot splash with dual counter-rotating Glacier Ice & Neural Violet orbital rings, breathing geometric `Q` core, smooth progress sweep, and a frosted LUKS unlock dialog (preview anytime with `quick boot-preview`).
- **AI-First Out of the Box:** Preinstalled **Firefox**, **VS Code (`code`)**, **Neovim**, **Kitty**, **Zsh** (`starship`, `zsh-autosuggestions`, `zsh-syntax-highlighting`), **Ollama**, **Docker + Compose**, `uv`, Python, Node.js, `gh`, `tmux`, `lazygit` — plus **QuickOS AI Hub** (`Super+A`) and frosted drop-down **AI Scratchpad** (`Super+Shift+A`) for **Google Antigravity**, **Claude Code**, **Gemini CLI**, **Codex CLI**, and **Open WebUI**.
- **Unified Extensible `quick` CLI** *(also aliased as `soothe`)* with Zsh & Bash tab completion:
  - `quick ai` / `quick ask "<prompt>"` / `quick llm [status|start|stop|pull|webui|gpu]` / `quick agent <agy|claude|code|gemini|codex>`
  - `quick update` — pre-update Snapper snapshot + Arch news check + `pacman -Syu` + `paru -Sua` + `flatpak update` + `.pacnew` / reboot detection
  - `quick snapshot [list|create|diff|rollback]` & `quick rollback` — instant Btrfs rollbacks
  - `quick doctor` — system, GPU, Ollama, DNS, firewall, Wayland portal, and battery diagnostics
  - `quick clean` — safe `paccache`, orphan preview, journal vacuum, and Flatpak cleanup
  - `quick new-cmd <name>` — scaffolds your own personal `quick <name>` command inside `~/.config/quick/commands/`
- **Crash-Proof Arch Daily Driver:** Full-disk install creates Btrfs subvolumes (`@`, `@home`, `@log`, `@pkg`, `@snapshots`) with **Snapper + `snap-pac` + `grub-btrfs`** bootable GRUB snapshots, dual kernels (`linux` + `linux-lts`), optional **LUKS2 full-disk encryption**, and Dual-Boot support (`os-prober` + GParted).
- **Hyprland 0.57+ Pure Lua IPC & Safe-Graphics Fallback:** Zero legacy `hyprctl keyword`/`dispatch` calls; automatic `labwc` fallback under `nomodeset` with matching shortcuts and dedicated Labwc Waybar.

## Project Structure

- `build.sh` — Builds the hybrid UEFI + Legacy BIOS ISO natively on Arch (`sudo ./build.sh`), via Docker/Podman (`./build.sh --docker`) from any Linux/WSL2 host, and with optional prebuilt AUR packages (`--with-aur`).
- `archiso/` — Complete `archiso` profile (`profiledef.sh`, `packages.x86_64`, `pacman.conf`, `grub/`, `syslinux/`, `airootfs/`).
- `archiso/airootfs/usr/share/plymouth/themes/quickos-neural/` — Custom 60 FPS QuickOS Neural Plymouth boot animation.
- `archiso/airootfs/usr/local/bin/quick*` — Master `quick` CLI, AI tools, desktop scripts, and offline Btrfs/Snapper/LUKS installer.
- `.github/workflows/ci.yml` — Automated ShellCheck, Python compile, Lua 5.4 syntax, `.desktop`, JSON/JSONC/XML, Plymouth, and Hyprland 0.57 IPC verification.

## Build the ISO

### Option A — Native Arch Linux Host
```bash
sudo pacman -S --needed archiso grub libisoburn dosfstools squashfs-tools git
git clone https://github.com/aizenprivai/sootheos.git
cd sootheos
sudo ./build.sh            # Standard ISO
# sudo ./build.sh --with-aur  # Also prebuilds paru-bin + Bibata cursor into the ISO
```

### Option B — Any Linux / WSL2 Host via Docker or Podman
```bash
git clone https://github.com/aizenprivai/sootheos.git
cd sootheos
./build.sh --docker
```

Output:
- `out/quickos-ai-6.0-x86_64.iso`
- `out/quickos-ai-6.0-x86_64.iso.sha256`

## Dual-Boot avec Windows (UEFI)

QuickOS AI 6.0 s'installe en **Dual-Boot à côté de Windows** sans effacer Windows :

1. **Dans Windows (avant de redémarrer) :**
   - Désactivez le **Démarrage rapide** (*Panneau de configuration → Options d'alimentation*).
   - Si BitLocker est actif, mettez-le en pause ou sauvegardez votre clé de récupération.
   - Ouvrez **Gestion des disques** (`diskmgmt.msc`), faites un clic droit sur `C:` → **Réduire le volume** pour libérer au moins **30 Go** (50+ Go recommandé pour l'IA/Docker).
2. **Démarrez sur la clé USB QuickOS AI 6.0**, appuyez sur `Super` et lancez **Installer QuickOS AI 6.0 sur ce PC** (`quick install`).
3. Choisissez **Dual-Boot avec Windows**, ouvrez **GParted** si nécessaire pour créer une partition Linux dans l'espace non alloué, puis sélectionnez :
   - **Partition racine :** la nouvelle partition libre (Btrfs + Snapper ou ext4)
   - **Partition EFI existante :** la partition FAT32 EFI Windows (non formatée)
4. L'installateur configure automatiquement **GRUB** avec **Windows Boot Manager** (via `os-prober` + entrée UEFI chainloader de secours si besoin). Au redémarrage, vous choisissez **QuickOS AI** ou **Windows** dans GRUB.

## Flash to USB with LUKS Encrypted Persistence (Recommended)

```bash
# 1. Verify your USB device with lsblk, then replace /dev/sdX
sudo dd if=out/quickos-ai-6.0-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
sudo sgdisk -e /dev/sdX
sudo sgdisk -n 0:0:0 -t 0:8300 -c 0:QUICKOS_PERSIST /dev/sdX
sudo partprobe /dev/sdX

# 2. Encrypt the new persistence partition (check its number with lsblk, e.g. /dev/sdX3)
sudo cryptsetup luksFormat --type luks2 --label QUICKOS_PERSIST /dev/sdX3
sudo cryptsetup open /dev/sdX3 quickos_persist
sudo mkfs.ext4 -F -L QUICKOS_PERSIST /dev/mapper/quickos_persist
sudo cryptsetup close quickos_persist
```

Boot from USB and select **Mode Persistant Chiffre (LUKS)** — Plymouth will prompt for your passphrase inside the Neural Obsidian lock screen.

## Testing in QEMU (UEFI & Legacy BIOS)

```bash
# UEFI mode
qemu-system-x86_64 -enable-kvm -cpu host -m 6G -smp 4 \
  -bios /usr/share/edk2/x64/OVMF.4m.fd \
  -device virtio-vga-gl -display gtk,gl=on \
  -cdrom out/quickos-ai-6.0-x86_64.iso

# Legacy BIOS mode
qemu-system-x86_64 -enable-kvm -cpu host -m 6G -smp 4 \
  -device virtio-vga-gl -display gtk,gl=on \
  -cdrom out/quickos-ai-6.0-x86_64.iso
```

## License

MIT — see [LICENSE](LICENSE).
