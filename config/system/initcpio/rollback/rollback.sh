#!/bin/sh
set -eu

mkdir -p /run/rollback
mount -t btrfs -o subvolid=5 LABEL=root /run/rollback
cd /run/rollback

reset() {
    target="$1"
    base="$2"

    [ -d "$base" ] || {
        echo "Missing base subvolume: $base" >&2
        exit 1
    }

    if [ -d "$target" ]; then
        if [ -d "$target-old" ]; then
            btrfs subvolume delete --recursive "$target-old"
        fi
        mv "$target" "$target-old"
    fi

    btrfs subvolume snapshot "$base" "$target"
}

reset @ @base
reset @home @home-base

cd /
umount /run/rollback
