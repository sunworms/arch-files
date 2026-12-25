#!/usr/bin/env bash
# Turns impermanence on: creates @base and @home-base.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }
mountpoint -q /persist || { echo "/persist is not mounted" >&2; exit 1; }

user=sunny
here=$(cd "$(dirname "$0")" && pwd)
top=/run/btrfs-top
mkdir -p "$top"
mount -o subvolid=5 LABEL=root "$top"
[[ ! -d $top/@base && ! -d $top/@home-base ]] || { echo "bases already exist" >&2; umount "$top"; exit 1; }

btrfs subvolume snapshot "$top/@" "$top/@base"
btrfs subvolume create "$top/@home-base"
for d in "" /.config /.config/systemd /.config/systemd/user; do
    mkdir "$top/@home-base/$user$d"
    chown --reference="/home/$user$d" "$top/@home-base/$user$d"
    chmod --reference="/home/$user$d" "$top/@home-base/$user$d"
done
# decman only enables units once, so carry the existing enable links over.
cp -a "/home/$user/.config/systemd/user/." "$top/@home-base/$user/.config/systemd/user/"
umount "$top"

# Fill the new home with your dotfiles. Undo everything if that fails.
if ! "$here/rebase.sh"; then
    mount -o subvolid=5 LABEL=root "$top"
    btrfs subvolume delete --recursive "$top/@base" "$top/@home-base"
    umount "$top"
    exit 1
fi
