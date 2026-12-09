#!/usr/bin/env bash
# SootheOS 5.0 (Hyprland 0.57 Catppuccin Glass Rice Edition)
# Base: Debian Forky (Testing) | Hyprland 0.57.2 + Rofi 2.0 + Kitty + Waybar + SwayNC + Hyprlock
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
    echo "Please run as root: sudo $0"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OVERLAY_DIR="$SCRIPT_DIR/overlay-hypr"
OUT_DIR="$SCRIPT_DIR/out"
ISO_NAME="sootheos-5.1-hyprland-ultimate-amd64.iso"
OUT_ISO="$OUT_DIR/$ISO_NAME"
VOLID="SOOTHEOS_5_1"

WORKDIR="/tmp/sootheos-build"
ROOTFS="$WORKDIR/rootfs"
ISODIR="$WORKDIR/iso"

cleanup() {
    echo "==> Cleaning up mounts and RAM workspace..."
    for m in dev/pts dev proc sys run; do
        mountpoint -q "$ROOTFS/$m" 2>/dev/null && umount -lf "$ROOTFS/$m" || true
    done
    if mountpoint -q "$WORKDIR" 2>/dev/null; then
        umount -lf "$WORKDIR" || true
    fi
    rmdir "$WORKDIR" 2>/dev/null || true
}
trap cleanup EXIT

mkdir -p "$OUT_DIR" "$WORKDIR"

echo "==> Mounting RAM-backed tmpfs workspace at $WORKDIR (keeps NVMe free space safe)..."
mount -t tmpfs -o size=10G,mode=0755 tmpfs "$WORKDIR"
mkdir -p "$ROOTFS" "$ISODIR/live" "$ISODIR/boot/grub"

PACKAGES=(
    # Core OS, French AZERTY Console & Live Boot
    linux-image-amd64
    live-boot
    systemd-sysv
    systemd-timesyncd
    dbus
    dbus-user-session
    sudo
    ca-certificates
    locales
    tzdata
    keyboard-configuration
    console-setup
    bash-completion
    less
    nano
    curl
    wget
    pciutils
    usbutils
    procps
    psmisc
    iproute2
    iputils-ping
    whiptail
    kmod
    udev
    initramfs-tools
    zstd
    squashfs-tools
    polkitd

    # Universal Hardware Firmware, Microcode (Intel + AMD + NVIDIA + All Wi-Fi) & Smoothness
    firmware-linux-free
    firmware-misc-nonfree
    firmware-iwlwifi
    firmware-realtek
    firmware-atheros
    firmware-brcm80211
    firmware-mediatek
    firmware-sof-signed
    firmware-intel-graphics
    firmware-amd-graphics
    firmware-nvidia-graphics
    intel-microcode
    amd64-microcode
    intel-media-va-driver
    mesa-va-drivers
    mesa-vdpau-drivers
    mesa-vulkan-drivers
    libgl1-mesa-dri
    libglx-mesa0
    libegl-mesa0
    libva-wayland2
    vainfo
    mesa-utils
    # Smoothness, Security & Gaming / Controller Support
    thermald
    irqbalance
    earlyoom
    systemd-zram-generator
    power-profiles-daemon
    gamemode
    mangohud
    gamescope
    steam-devices
    ufw

    # PipeWire Low-Latency Audio + Bluetooth Audio
    pipewire
    pipewire-pulse
    pipewire-alsa
    wireplumber
    libspa-0.2-bluetooth
    rtkit
    alsa-ucm-conf
    alsa-utils
    pavucontrol

    # Networking, Bluetooth & Printing
    network-manager
    network-manager-applet
    nm-connection-editor
    wpasupplicant
    bluez
    blueman
    cups
    system-config-printer

    # Hyprland 0.57 Ecosystem + Rofi 2.0 + Kitty + Waybar + SwayNC + Wlogout (+ Labwc safe fallback)
    greetd
    tuigreet
    hyprland
    hyprland-guiutils
    hyprpaper
    hyprlock
    hypridle
    hyprpicker
    xdg-desktop-portal
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    labwc
    waybar
    rofi
    kitty
    swaybg
    sway-notification-center
    wlogout
    libnotify-bin
    grim
    slurp
    wl-clipboard
    cliphist
    wlsunset
    wdisplays
    nwg-look
    brightnessctl
    playerctl
    cava
    lxpolkit
    xdg-utils
    xwayland

    # Icons, Themes, Cursors & Crisp Fonts
    orchis-gtk-theme
    papirus-icon-theme
    bibata-cursor-theme
    fonts-inter
    fonts-jetbrains-mono
    fonts-font-awesome
    fonts-noto-color-emoji
    fonts-noto-core
    fonts-dejavu-core

    # Everyday Apps, Codecs, Filesystems & SootheOS GTK Tools
    python3-gi
    gir1.2-gtk-3.0
    firefox-esr
    firefox-esr-l10n-fr
    thunar
    thunar-archive-plugin
    file-roller
    gvfs
    gvfs-backends
    gvfs-fuse
    tumbler
    ffmpegthumbnailer
    udisks2
    ntfs-3g
    exfatprogs
    celluloid
    ristretto
    galculator
    qpdfview
    mousepad
    gnome-disk-utility
    baobab
    btop
    fastfetch
    gparted
    flatpak
    gstreamer1.0-plugins-good
    gstreamer1.0-plugins-bad
    gstreamer1.0-plugins-ugly
    gstreamer1.0-libav

    # CLI, Modern Terminal Rice, Dev & AI Agent / MCP Essentials
    starship
    fzf
    bat
    zoxide
    eza
    neovim
    git
    python3
    nodejs
    npm
    tmux
    libatomic1
    ncdu
    ripgrep
    fd-find
    jq
    zip
    unzip
    7zip
    rsync
    openssh-client

    # Offline UEFI + Legacy BIOS Installer Tools
    grub2-common
    grub-efi-amd64-bin
    grub-pc-bin
    efibootmgr
    os-prober
    parted
    dosfstools
    e2fsprogs
    btrfs-progs
    gdisk
)

PKG_CSV="$(IFS=,; echo "${PACKAGES[*]}")"

echo "==> [1/4] Bootstrapping Debian Forky + Hyprland 0.57 rootfs with mmdebstrap..."
mmdebstrap \
    --arch=amd64 \
    --variant=minbase \
    --components="main,contrib,non-free-firmware" \
    --keyring=/usr/share/keyrings/debian-archive-keyring.gpg \
    --include="$PKG_CSV" \
    --aptopt='APT::Install-Recommends "false"' \
    --aptopt='Acquire::Retries "3"' \
    forky \
    "$ROOTFS" \
    "deb [signed-by=/usr/share/keyrings/debian-archive-keyring.gpg] http://deb.debian.org/debian forky main contrib non-free-firmware"

echo "==> [2/4] Applying SootheOS 5.0 Hyprland Catppuccin Glass overlay..."
cp -a "$OVERLAY_DIR/." "$ROOTFS/"

chmod 0755 "$ROOTFS"/usr/local/bin/soothe-*
chmod 0755 "$ROOTFS"/etc/skel/.config/labwc/autostart

cat > "$ROOTFS/usr/lib/os-release" <<'EOF'
PRETTY_NAME="SootheOS 5.1 (Ultimate Hyprland Edition)"
NAME="SootheOS"
VERSION_ID="5.1"
VERSION="5.1 (Ultimate Hyprland)"
VERSION_CODENAME=forky
ID=sootheos
ID_LIKE=debian
HOME_URL="https://hypr.land/"
ANSI_COLOR="1;35"
EOF
ln -sf ../usr/lib/os-release "$ROOTFS/etc/os-release"

cat > "$ROOTFS/etc/apt/sources.list" <<'EOF'
deb http://deb.debian.org/debian forky main contrib non-free non-free-firmware
EOF

for fs in dev dev/pts proc sys run; do
    mount --bind "/$fs" "$ROOTFS/$fs"
done

echo "==> [3/4] Configuring FR AZERTY, Hyprland, Flathub, greetd, live user, and initramfs..."
chroot "$ROOTFS" /bin/bash -eu <<'CHROOT_EOF'
export DEBIAN_FRONTEND=noninteractive

# Log shipped Hyprland example path for diagnostics
ls -la /usr/share/hypr/ /usr/bin/*hypr* /usr/bin/Hyprland 2>/dev/null || true

sed -i 's/^# *fr_FR.UTF-8 UTF-8/fr_FR.UTF-8 UTF-8/' /etc/locale.gen
sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
update-locale LANG=fr_FR.UTF-8 LC_ALL=fr_FR.UTF-8
ln -sf /usr/share/zoneinfo/Europe/Paris /etc/localtime

dpkg-reconfigure -f noninteractive keyboard-configuration 2>/dev/null || true
setupcon --save-only 2>/dev/null || true

GREETD_USER="$(awk -F: '$1 ~ /^_?greetd$/ {print $1; exit}' /etc/passwd || true)"
if [ -n "$GREETD_USER" ]; then
    sed -i "s/^user = \"_greetd\"/user = \"$GREETD_USER\"/" /etc/greetd/config.toml /etc/greetd/config.installed.toml
fi

ORCHIS_THEME="$(ls -1 /usr/share/themes 2>/dev/null | grep -E '^Orchis-Dark$' | head -n1 || ls -1 /usr/share/themes 2>/dev/null | grep -iE '^Orchis.*Dark$' | head -n1 || true)"
BIBATA_CURSOR="$(ls -1 /usr/share/icons 2>/dev/null | grep -E '^Bibata-Modern-Ice$' | head -n1 || ls -1 /usr/share/icons 2>/dev/null | grep -iE '^Bibata' | head -n1 || true)"
if [ -n "$ORCHIS_THEME" ]; then
    sed -i "s/Orchis-Dark/$ORCHIS_THEME/g" /etc/skel/.config/gtk-3.0/settings.ini /usr/local/bin/soothe-session
fi
if [ -n "$BIBATA_CURSOR" ]; then
    sed -i "s/Bibata-Modern-Ice/$BIBATA_CURSOR/g" /etc/skel/.config/gtk-3.0/settings.ini /etc/skel/.config/gtk-4.0/settings.ini /etc/skel/.config/hypr/hyprland.lua /usr/local/bin/soothe-session
fi

if ! id live >/dev/null 2>&1; then
    useradd -m -s /bin/bash -G sudo,audio,video,render,netdev,bluetooth,plugdev,lpadmin live
fi
passwd -d live >/dev/null 2>&1 || true
cp -a /etc/skel/. /home/live/
chown -R live:live /home/live

cat > /etc/sudoers.d/soothe-live <<'SUDO_EOF'
live ALL=(ALL) NOPASSWD: ALL
SUDO_EOF
chmod 0440 /etc/sudoers.d/soothe-live

mkdir -p /usr/lib/firefox-esr/defaults/pref
ln -sf /etc/firefox-esr/sootheos.js /usr/lib/firefox-esr/defaults/pref/sootheos.js

flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true

# Enable UFW firewall safely by default (deny incoming, allow outgoing)
ufw default deny incoming >/dev/null 2>&1 || true
ufw default allow outgoing >/dev/null 2>&1 || true
ufw --force enable >/dev/null 2>&1 || true
systemctl enable ufw.service 2>/dev/null || true

systemctl mask getty@tty1.service
systemctl enable greetd.service
systemctl enable NetworkManager.service
systemctl enable bluetooth.service
systemctl enable cups.service
systemctl enable thermald.service
systemctl enable irqbalance.service
systemctl enable earlyoom.service
systemctl enable power-profiles-daemon.service
systemctl enable systemd-timesyncd.service
systemctl disable NetworkManager-wait-online.service 2>/dev/null || true
systemctl disable systemd-networkd-wait-online.service 2>/dev/null || true
systemctl set-default graphical.target

sed -i 's/^COMPRESS=.*/COMPRESS=zstd/' /etc/initramfs-tools/initramfs.conf || true
update-initramfs -u -k all

apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
truncate -s 0 /etc/machine-id
rm -f /var/lib/dbus/machine-id
CHROOT_EOF

for fs in dev/pts dev proc sys run; do
    umount -lf "$ROOTFS/$fs"
done

echo "==> [4/4] Extracting kernel/initrd, building zstd SquashFS, and assembling hybrid ISO..."
VMLINUZ="$(ls -1 "$ROOTFS"/boot/vmlinuz-* | sort -V | tail -n1)"
INITRD="$(ls -1 "$ROOTFS"/boot/initrd.img-* | sort -V | tail -n1)"
cp "$VMLINUZ" "$ISODIR/live/vmlinuz"
cp "$INITRD" "$ISODIR/live/initrd.img"

mksquashfs "$ROOTFS" "$ISODIR/live/filesystem.squashfs" \
    -comp zstd \
    -Xcompression-level 12 \
    -b 1M \
    -noappend

rm -rf "$ROOTFS"

cat > "$ISODIR/boot/grub/grub.cfg" <<EOF
set timeout=5
set default=0

insmod all_video
insmod gfxterm
insmod iso9660
insmod search_label
set gfxmode=auto
set gfxpayload=keep
terminal_output gfxterm

set menu_color_normal=light-gray/black
set menu_color_highlight=white/blue

search --no-floppy --set=root --label $VOLID

menuentry "SootheOS 5.1 Ultimate Hyprland (Démarrage Standard — Tous PC)" {
    linux /live/vmlinuz boot=live components locales=fr_FR.UTF-8 keyboard-layouts=fr quiet preempt=full
    initrd /live/initrd.img
}

menuentry "SootheOS 5.1 Ultimate Hyprland — Mode Persistant (Sauvegarde sur Clé USB)" {
    linux /live/vmlinuz boot=live components persistence locales=fr_FR.UTF-8 keyboard-layouts=fr quiet preempt=full
    initrd /live/initrd.img
}

menuentry "SootheOS 5.1 Ultimate Hyprland — Chargé en RAM (Mode Ultra-Fluide, 6+ Go RAM)" {
    linux /live/vmlinuz boot=live components toram locales=fr_FR.UTF-8 keyboard-layouts=fr quiet preempt=full
    initrd /live/initrd.img
}

menuentry "SootheOS 5.1 Ultimate Hyprland (Mode Graphique Sécurisé / Compatibilité)" {
    linux /live/vmlinuz boot=live components locales=fr_FR.UTF-8 keyboard-layouts=fr nomodeset
    initrd /live/initrd.img
}
EOF

grub-mkrescue \
    -o "$OUT_ISO" \
    "$ISODIR" \
    -- \
    -volid "$VOLID"

OWNER_UID="${SUDO_UID:-1000}"
OWNER_GID="${SUDO_GID:-1000}"
chown "$OWNER_UID:$OWNER_GID" "$OUT_ISO"
(cd "$OUT_DIR" && sha256sum "$ISO_NAME" > "${ISO_NAME}.sha256" && chown "$OWNER_UID:$OWNER_GID" "${ISO_NAME}.sha256")

echo ""
echo "================================================================="
echo "  SootheOS 5.1 (Ultimate Hyprland Edition) ISO built successfully!"
echo "  ISO    : $OUT_ISO ($(du -h "$OUT_ISO" | cut -f1))"
echo "  SHA256 : $OUT_DIR/${ISO_NAME}.sha256"
echo "================================================================="
