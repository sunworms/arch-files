#!/usr/bin/env bash
# Run once, as root, before the first decman run with preserve.py.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

[[ $(findmnt -no FSROOT /) == /@ ]] || { echo "/ is not subvolume @" >&2; exit 1; }
[[ $(findmnt -no FSROOT /home) == /@home ]] || { echo "/home is not subvolume @home" >&2; exit 1; }
for d in /boot /var/log /var/cache/pacman/pkg /var/cache/decman; do
    mountpoint -q "$d" || { echo "$d is not mounted separately" >&2; exit 1; }
done

top=/run/btrfs-top
mkdir -p "$top" /persist
mount -o subvolid=5 LABEL=root "$top"
trap 'umount "$top"' EXIT
[[ -d $top/@persist ]] || btrfs subvolume create "$top/@persist"

cp /etc/fstab /etc/fstab.before-impermanence
grep -q 'subvol=@persist' /etc/fstab ||
    echo 'LABEL=root /persist btrfs rw,noatime,compress=zstd,subvol=@persist 0 0' >> /etc/fstab
mountpoint -q /persist || mount -o noatime,compress=zstd,subvol=@persist LABEL=root /persist
