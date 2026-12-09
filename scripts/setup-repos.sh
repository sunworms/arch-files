#!/usr/bin/env bash
# Add Chaotic-AUR and archlinuxcn repos to an Arch-based system.

set -euo pipefail

info() { echo "[*] $*"; }
die()  { echo "[!] $*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "Run as root (sudo $0)"

setup_chaotic_aur() {
    if grep -q '^\[chaotic-aur\]' /etc/pacman.conf; then
        info "chaotic-aur already in pacman.conf, skipping"
        return 0
    fi

    info "Setting up chaotic-aur"
    pacman-key --recv-keys 3056513887B78AEB --keyserver keyserver.ubuntu.com
    pacman-key --lsign-key 3056513887B78AEB

    pacman -U --noconfirm \
        'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
        'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'

    cat >> /etc/pacman.conf <<'EOF'

[chaotic-aur]
Include = /etc/pacman.d/chaotic-mirrorlist
EOF
}

setup_archlinuxcn() {
    if grep -q '^\[archlinuxcn\]' /etc/pacman.conf; then
        info "archlinuxcn already in pacman.conf, skipping"
        return 0
    fi

    info "Setting up archlinuxcn"

    cat >> /etc/pacman.conf <<'EOF'

[archlinuxcn]
SigLevel = Optional TrustAll
Server = https://repo.archlinuxcn.org/$arch
EOF

    pacman -Sy --noconfirm archlinuxcn-keyring

    # Restore default signature checking now that the keys are installed.
    sed -i '/^\[archlinuxcn\]/,/^Server/{/^SigLevel = Optional TrustAll$/d}' /etc/pacman.conf
    pacman-key --populate archlinuxcn
}

setup_chaotic_aur
setup_archlinuxcn

info "Syncing and upgrading"
pacman -Syyu --noconfirm

info "Done. Check with: pacman -Sl chaotic-aur | head; pacman -Sl archlinuxcn | head"
