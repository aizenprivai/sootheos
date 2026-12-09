#!/usr/bin/env bash
# SootheOS 5.1 (Ultimate Hyprland Edition — Nordic Obsidian)
# Base: Debian Forky (Testing) | Hyprland 0.57.2 + Rofi 2.0 + Kitty + Waybar + SwayNC + Hyprlock
set -euo pipefail
umask 022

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

WORKDIR="$(mktemp -d /tmp/sootheos-build.XXXXXX)"
ROOTFS="$WORKDIR/rootfs"
ISODIR="$WORKDIR/iso"

cleanup() {
    echo "==> Cleaning up mounts and RAM workspace..."
    for m in dev/pts dev proc sys run; do
        if mountpoint -q "$ROOTFS/$m" 2>/dev/null; then
            umount "$ROOTFS/$m" 2>/dev/null || umount -lf "$ROOTFS/$m" || true
        fi
    done
    if mountpoint -q "$WORKDIR" 2>/dev/null; then
        umount "$WORKDIR" 2>/dev/null || umount -lf "$WORKDIR" || true
    fi
    rmdir "$WORKDIR" 2>/dev/null || true
}
trap cleanup EXIT

mkdir -p "$OUT_DIR"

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

    # Offline UEFI + Legacy BIOS Installer & LUKS Encrypted Persistence Tools
    cryptsetup
    cryptsetup-initramfs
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

echo "==> [2/4] Applying SootheOS 5.1 Nordic Obsidian overlay (root:root, safe perms)..."
rsync -rl --no-perms --no-owner --no-group \
    --exclude='__pycache__' --exclude='*.pyc' \
    "$OVERLAY_DIR/" "$ROOTFS/"

chmod 0755 "$ROOTFS"/usr/local/bin/soothe-*
if [ -f "$ROOTFS/etc/skel/.config/labwc/autostart" ]; then
    chmod 0755 "$ROOTFS/etc/skel/.config/labwc/autostart"
fi

cat > "$ROOTFS/usr/lib/os-release" <<'EOF'
PRETTY_NAME="SootheOS 5.1 (Ultimate Hyprland Edition)"
NAME="SootheOS"
VERSION_ID="5.1"
VERSION="5.1 (Ultimate Hyprland)"
VERSION_CODENAME=forky
ID=sootheos
ID_LIKE=debian
HOME_URL="https://aizenprivai.github.io/sootheos/"
ANSI_COLOR="1;34"
EOF
ln -sf ../usr/lib/os-release "$ROOTFS/etc/os-release"

cat > "$ROOTFS/etc/apt/sources.list" <<'EOF'
deb http://deb.debian.org/debian forky main contrib non-free non-free-firmware
deb http://deb.debian.org/debian forky-updates main contrib non-free non-free-firmware
deb http://security.debian.org/debian-security forky-security main contrib non-free non-free-firmware
EOF

for fs in dev dev/pts proc sys run; do
    mount --bind "/$fs" "$ROOTFS/$fs"
    mount --make-rslave "$ROOTFS/$fs"
done

echo "==> [3/4] Configuring FR AZERTY, Hyprland, Flathub, greetd, live user, and initramfs..."
chroot "$ROOTFS" /bin/bash -euo pipefail <<'CHROOT_EOF'
export DEBIAN_FRONTEND=noninteractive
BUILD_LOG="/var/log/soothe-build.log"
: > "$BUILD_LOG"

run_logged() {
    local desc="$1"
    shift
    if ! "$@" >>"$BUILD_LOG" 2>&1; then
        echo "WARN: ${desc} failed (see ${BUILD_LOG})" >&2
    fi
}

safe_sed() {
    local expr="$1"
    shift
    local f
    for f in "$@"; do
        if [ -f "$f" ]; then
            sed -i "$expr" "$f"
        else
            echo "WARN: skipping sed on missing file: $f" >>"$BUILD_LOG"
        fi
    done
}

sed -i 's/^# *fr_FR.UTF-8 UTF-8/fr_FR.UTF-8 UTF-8/' /etc/locale.gen
sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen >>"$BUILD_LOG" 2>&1
update-locale LANG=fr_FR.UTF-8
ln -sf /usr/share/zoneinfo/Europe/Paris /etc/localtime

run_logged "keyboard-configuration" dpkg-reconfigure -f noninteractive keyboard-configuration
run_logged "setupcon" setupcon --save-only

GREETD_USER="$(awk -F: '$1 ~ /^_?greetd$/ {print $1; exit}' /etc/passwd || true)"
if [ -n "$GREETD_USER" ]; then
    safe_sed "s/^user = \"_greetd\"/user = \"$GREETD_USER\"/" \
        /etc/greetd/config.toml /etc/greetd/config.installed.toml
fi

ORCHIS_THEME=""
if [ -d /usr/share/themes/Orchis-Dark ]; then
    ORCHIS_THEME="Orchis-Dark"
elif [ -d /usr/share/themes ]; then
    ORCHIS_THEME="$(find /usr/share/themes -maxdepth 1 -mindepth 1 -iname 'Orchis*Dark' -printf '%f\n' | sort | head -n1 || true)"
fi
if [ -n "$ORCHIS_THEME" ] && [ "$ORCHIS_THEME" != "Orchis-Dark" ]; then
    safe_sed "s/Orchis-Dark/$ORCHIS_THEME/g" \
        /etc/skel/.config/gtk-3.0/settings.ini /usr/local/bin/soothe-session
fi

BIBATA_CURSOR=""
if [ -d /usr/share/icons/Bibata-Modern-Ice ]; then
    BIBATA_CURSOR="Bibata-Modern-Ice"
elif [ -d /usr/share/icons ]; then
    BIBATA_CURSOR="$(find /usr/share/icons -maxdepth 1 -mindepth 1 -iname 'Bibata*' -printf '%f\n' | sort | head -n1 || true)"
fi
if [ -n "$BIBATA_CURSOR" ] && [ "$BIBATA_CURSOR" != "Bibata-Modern-Ice" ]; then
    safe_sed "s/Bibata-Modern-Ice/$BIBATA_CURSOR/g" \
        /etc/skel/.config/gtk-3.0/settings.ini \
        /etc/skel/.config/gtk-4.0/settings.ini \
        /etc/skel/.config/hypr/hyprland.lua \
        /usr/local/bin/soothe-session
fi

for grp in sudo audio video render netdev bluetooth plugdev lpadmin; do
    groupadd -f "$grp"
done

if ! id live >/dev/null 2>&1; then
    useradd -m -s /bin/bash -G sudo,audio,video,render,netdev,bluetooth,plugdev,lpadmin live
fi
passwd -d live >>"$BUILD_LOG" 2>&1
cp -a /etc/skel/. /home/live/
chown -R live:live /home/live

cat > /etc/sudoers.d/soothe-live <<'SUDO_EOF'
live ALL=(ALL) NOPASSWD: ALL
SUDO_EOF
chmod 0440 /etc/sudoers.d/soothe-live

mkdir -p /usr/lib/firefox-esr/defaults/pref
if [ -f /etc/firefox-esr/sootheos.js ]; then
    ln -sf /etc/firefox-esr/sootheos.js /usr/lib/firefox-esr/defaults/pref/sootheos.js
fi

run_logged "flathub remote" flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# Enable UFW firewall offline (never mutate build host's live netfilter rules!)
safe_sed 's/^ENABLED=.*/ENABLED=yes/' /etc/ufw/ufw.conf
safe_sed 's/^DEFAULT_INPUT_POLICY=.*/DEFAULT_INPUT_POLICY="DROP"/' /etc/default/ufw
safe_sed 's/^DEFAULT_OUTPUT_POLICY=.*/DEFAULT_OUTPUT_POLICY="ACCEPT"/' /etc/default/ufw
systemctl enable ufw.service >>"$BUILD_LOG" 2>&1

systemctl mask getty@tty1.service >>"$BUILD_LOG" 2>&1
for svc in \
    greetd.service \
    NetworkManager.service \
    bluetooth.service \
    cups.service \
    thermald.service \
    irqbalance.service \
    earlyoom.service \
    power-profiles-daemon.service \
    systemd-timesyncd.service; do
    systemctl enable "$svc" >>"$BUILD_LOG" 2>&1
done
run_logged "disable NetworkManager-wait-online" systemctl disable NetworkManager-wait-online.service
run_logged "disable systemd-networkd-wait-online" systemctl disable systemd-networkd-wait-online.service
systemctl set-default graphical.target >>"$BUILD_LOG" 2>&1

safe_sed 's/^COMPRESS=.*/COMPRESS=zstd/' /etc/initramfs-tools/initramfs.conf
update-initramfs -u -k all >>"$BUILD_LOG" 2>&1

apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
truncate -s 0 /etc/machine-id
rm -f /var/lib/dbus/machine-id
CHROOT_EOF

for fs in dev/pts dev proc sys run; do
    umount "$ROOTFS/$fs" 2>/dev/null || umount -lf "$ROOTFS/$fs"
done

echo "==> [4/4] Extracting kernel/initrd, building zstd SquashFS, and assembling hybrid ISO..."
VMLINUZ="$(find "$ROOTFS/boot" -maxdepth 1 -name 'vmlinuz-*' | sort -V | tail -n1)"
INITRD="$(find "$ROOTFS/boot" -maxdepth 1 -name 'initrd.img-*' | sort -V | tail -n1)"
if [ -z "$VMLINUZ" ] || [ -z "$INITRD" ]; then
    echo "ERROR: Kernel or initrd not found under $ROOTFS/boot" >&2
    exit 1
fi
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

menuentry "SootheOS 5.1 Ultimate Hyprland — Mode Persistant Chiffré (LUKS — Recommandé Clé USB)" {
    linux /live/vmlinuz boot=live components persistence persistence-encryption=luks locales=fr_FR.UTF-8 keyboard-layouts=fr quiet preempt=full
    initrd /live/initrd.img
}

menuentry "SootheOS 5.1 Ultimate Hyprland — Mode Persistant (Non chiffré, Clé USB)" {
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
