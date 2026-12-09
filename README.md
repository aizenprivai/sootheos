# SootheOS 5.1 — Ultimate Hyprland Edition

```text
   ▄██████▄
 ▄██▀    ▀█▄   SootheOS 5.1 (Nordic Obsidian)
 ███▄          Debian Forky · Linux 7.3+ · Hyprland 0.57 (Lua)
  ▀██████▄     Waybar · Rofi · SwayNC · Kitty · Starship
       ▀███▄   Live + LUKS USB Persistence + Offline Installer
 ▀█▄    ▄██▀
   ▀██████▀
   ────────
```

A custom, reproducible **Debian Forky + Hyprland 0.57** Linux distribution crafted around the **Nordic Obsidian** design language — built for daily speed, portable encrypted USB persistence, AI workflows, and gaming smoothness.

Website: **https://aizenprivai.github.io/sootheos/**

![SootheOS 5.1 Desktop](docs/assets/desktop.png)

## Highlights

- **Nordic Obsidian Desktop:** Native Hyprland 0.57 Lua config (`1px` Glacier hairlines, damped spring animations, Kawase blur), floating Waybar with `mpris` Now Playing, Raycast-style Rofi launcher (`Super`), 2×2 Wallpaper Gallery (`Super+W`), 1-click Wi-Fi picker (`Super+Shift+W`), draggable floating windows (`Gtk.HeaderBar` + `Super`/`Alt` + Left-Click), and flush matte-obsidian SwayNC Control Center (`Super+Space`).
- **AI Power-User Tools:** Drop-down frosted AI Scratchpad (`Super+Shift+A`) + `soothe-ai` launcher for **Antigravity**, **Claude Code**, and optional local **Ollama** models.
- **Smart Battery, Security & Terminal:** Manual (`Super+G`) + auto `<20%` battery Eco/Game Mode, `ufw` firewall enabled by default, `forky-security` + `forky-updates` APT sources, custom SootheOS Fastfetch ASCII logo, `starship`, `fzf`, `bat`, `zoxide`, `eza`, `neovim`, and full mouse Copy & Paste in Kitty.
- **Gaming & Controllers:** `mangohud`, `gamescope`, `gamemode`, and `steam-devices` rules (Xbox, PlayStation, Switch).
- **Live + Encrypted USB Persistence:** Hybrid UEFI + Legacy BIOS ISO with GRUB entries for Standard Live, **LUKS Encrypted Persistence** (`persistence-encryption=luks`), Unencrypted Persistence, `toram`, and `nomodeset`.

## Project Structure

- `build.sh` — Reproducible Debian Forky + Hyprland 0.57 ISO builder (`mmdebstrap` + `zstd` SquashFS + `grub-mkrescue`, verified against `debian-archive-keyring`)
- `overlay-hypr/` — Complete SootheOS 5.1 rootfs overlay (configs, scripts, wallpapers, custom Fastfetch logo, Polkit rules, GTK3/4 styling)
- `docs/` — Full-bleed photographic GitHub Pages site
- `.github/workflows/ci.yml` — ShellCheck, Python syntax, and JSON config validation CI

## Build from Source

```bash
git clone https://github.com/aizenprivai/sootheos.git
cd sootheos
sudo ./build.sh
```

The bootable ISO and its checksum are written to:
- `out/sootheos-5.1-hyprland-ultimate-amd64.iso`
- `out/sootheos-5.1-hyprland-ultimate-amd64.iso.sha256`

Verify checksum before flashing:

```bash
cd out && sha256sum -c sootheos-5.1-hyprland-ultimate-amd64.iso.sha256
```

## Install Permanently on a PC (SSD / NVMe / Dual-Boot)

SootheOS 5.1 includes a custom 5-step graphical installer (**Installer SootheOS 5.1 sur ce PC** — `soothe-install-gui`, or `soothe-install --cli` from a TTY):

1. Boot from the SootheOS Live USB (UEFI or Legacy BIOS).
2. Press `Super` and launch **Installer SootheOS 5.1 sur ce PC** (or open it from Settings).
3. Choose **Dual-Boot (existing partition)** — with built-in GParted + automatic Windows/Linux detection via `os-prober` — or **Full Disk (automatic GPT/EFI or BIOS)**. Your Live USB drive is automatically excluded to prevent accidental wipes.
4. Set your username, password, hostname, keyboard layout (AZERTY/QWERTY/etc.), and timezone.
5. Reboot and remove the USB stick — the installer automatically deletes the passwordless `live` user, removes live-only `sudoers`/PAM relaxations, and installs GRUB.

## Flash to USB with Encrypted Persistence (LUKS — Recommended)

If you store AI tokens (Claude Code, Antigravity, SSH keys) or Wi-Fi credentials on your USB drive, encrypt the persistence partition with LUKS so a lost stick stays protected:

```bash
# 1. Verify your USB device name with lsblk, then replace /dev/sdX
sudo dd if=out/sootheos-5.1-hyprland-ultimate-amd64.iso of=/dev/sdX bs=4M status=progress conv=fsync
sudo sgdisk -e /dev/sdX
sudo sgdisk -n 5:0:0 -t 5:8300 -c 5:persistence /dev/sdX
sudo partprobe /dev/sdX

# 2. Encrypt partition 5 with LUKS and configure live-boot persistence
sudo cryptsetup luksFormat --label persistence /dev/sdX5
sudo cryptsetup open /dev/sdX5 soothe-persist
sudo mkfs.ext4 -F -L persistence /dev/mapper/soothe-persist
sudo mount /dev/mapper/soothe-persist /mnt
echo '/ union' | sudo tee /mnt/persistence.conf
sudo umount /mnt
sudo cryptsetup close soothe-persist
```

Then boot from USB and choose **Mode Persistant Chiffré (LUKS)** in GRUB.

*(For unencrypted persistence, skip `cryptsetup` and run `mkfs.ext4 -F -L persistence /dev/sdX5` directly, then choose **Mode Persistant (Non chiffré)** in GRUB.)*

## Testing in QEMU (UEFI & Legacy BIOS)

```bash
# UEFI mode
qemu-system-x86_64 -enable-kvm -cpu host -m 4G -smp 4 \
  -bios /usr/share/ovmf/OVMF.fd \
  -device virtio-vga-gl -display gtk,gl=on \
  -cdrom out/sootheos-5.1-hyprland-ultimate-amd64.iso

# Legacy BIOS mode
qemu-system-x86_64 -enable-kvm -cpu host -m 4G -smp 4 \
  -device virtio-vga-gl -display gtk,gl=on \
  -cdrom out/sootheos-5.1-hyprland-ultimate-amd64.iso
```

## Security Notes

- The Live session boots passwordless (`live` user + `NOPASSWD` sudo) for quick testing and recovery.
- Running the guided installer (`soothe-install`) deletes the `live` user, removes `/etc/sudoers.d/soothe-live` and `/etc/pam.d/hyprlock` `nullok`, tightens Polkit to `netdev` Wi-Fi management only, and configures a standard password-protected user account.
- For portable USB daily use with AI logins, always use the **LUKS encrypted persistence** mode above.

## License

MIT — see [LICENSE](LICENSE).
