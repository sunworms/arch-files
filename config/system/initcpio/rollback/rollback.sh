#!/bin/sh
set -eu

mkdir -p /run/rollback
mount -t btrfs -o subvolid=5 LABEL=root /run/rollback
cd /run/rollback

# Replace $1 with a fresh snapshot of $1-base. Does nothing until that exists.
reset() {
    [ -d "$1-base" ] || return 0
    if [ -d "$1" ]; then
        if [ -d "$1-old" ]; then btrfs subvolume delete --recursive "$1-old"; fi
        mv "$1" "$1-old"
    fi
    btrfs subvolume snapshot "$1-base" "$1"
}

reset @
reset @home

cd /
umount /run/rollback
