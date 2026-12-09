# SootheOS 5.1 — Ultimate Hyprland Edition

```text
   ▄██████▄
 ▄██▀    ▀█▄   SootheOS 5.1 (Nordic Obsidian)
 ███▄          Debian Forky · Linux 7.3+ · Hyprland 0.57 (Lua)
  ▀██████▄     Waybar · Rofi · SwayNC · Kitty · Starship
       ▀███▄   Live + USB Persistence + Offline Installer
 ▀█▄    ▄██▀
   ▀██████▀
   ────────
```

A custom, reproducible **Debian Forky + Hyprland 0.57** Linux distribution crafted around the restrained **Nordic Obsidian** design language — built for daily speed, portable USB persistence, AI workflows, and gaming smoothness.

![SootheOS 5.1 Desktop](docs/assets/desktop.png)

## Highlights

- **Nordic Obsidian Desktop:** Native Hyprland 0.57 Lua config (`1px` Nordic Glacier borders, damped spring animations, Kawase blur), minimalist floating Waybar with `mpris` Now Playing, Raycast-style Rofi launcher (`Super`), 2×2 Wallpaper Gallery (`Super+W`), and flush matte-obsidian SwayNC Control Center (`Super+Space`).
- **AI Power-User Tools:** Drop-down frosted AI Scratchpad (`Super+Shift+A`) + `soothe-ai` launcher for **Antigravity**, **Claude Code**, and optional local **Ollama** models.
- **Smart Battery, Security & Terminal:** Manual (`Super+G`) + auto `<20%` battery Eco/Game Mode, `ufw` firewall enabled by default, custom SootheOS Fastfetch ASCII logo, `starship`, `fzf`, `bat`, `zoxide`, `eza`, `neovim`, and full mouse Copy & Paste in Kitty.
- **Gaming & Controllers:** `mangohud`, `gamescope`, `gamemode`, and `steam-devices` rules (Xbox, PlayStation, Switch).
- **USB Persistence Ready:** Hybrid UEFI + BIOS ISO with a dedicated GRUB **Mode Persistant** entry that saves files, Wi-Fi passwords, packages, and AI logins across reboots.

## Project Structure

- `build.sh` — Reproducible Debian Forky + Hyprland 0.57 ISO builder (`mmdebstrap` + `zstd` SquashFS + `grub-mkrescue`)
- `overlay-hypr/` — Complete SootheOS 5.1 rootfs overlay (configs, scripts, wallpapers, custom Fastfetch logo, GTK3/4 styling)
- `docs/` — Static **GitHub Pages** showcase website

## Build from Source

```bash
sudo ./build.sh
```

The bootable ISO is generated in `out/sootheos-5.1-hyprland-ultimate-amd64.iso`.

## Flash to USB with Persistence

```bash
sudo dd if=out/sootheos-5.1-hyprland-ultimate-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync
sudo sgdisk -e /dev/sdX
sudo sgdisk -n 5:0:0 -t 5:8300 -c 5:persistence /dev/sdX
sudo partprobe /dev/sdX
sudo mkfs.ext4 -F -L persistence /dev/sdX5
sudo mount /dev/sdX5 /mnt && echo '/ union' | sudo tee /mnt/persistence.conf && sudo umount /mnt
```
