#!/usr/bin/env bash
# Apply changes to a copy of @base; it becomes the system on the next boot.
#   sudo scripts/rebase.sh                 run decman (upgrade + your config)
#   sudo scripts/rebase.sh --only files    same, passing flags to decman
#   sudo scripts/rebase.sh passwd sunny    run any other command in the new base
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }

# Bare flags (--only files, --skip aur, ...) are decman flags.
if (( $# == 0 )) || [[ $1 == -* ]]; then
    set -- decman "$@"
fi
# A dry run changes nothing, so don't build (and rotate) a new base for it.
if [[ $1 == decman && " $* " =~ \ --(dry-run|print)\  ]]; then
    exec "$@"
fi

repo=$(cd "$(dirname "$0")/.." && pwd)
top=/run/btrfs-top
next=/run/next-root
home=@home
bootbak=/var/tmp/boot.bak
ok=0

# arch-chroot -S hardcodes this property and has no option to override it,
# so run a patched temporary copy. /usr/bin/arch-chroot stays untouched.
chroot_cmd=$(mktemp)
sed 's/ProtectControlGroupsEx=[a-z-]*/ProtectControlGroupsEx=no/' /usr/bin/arch-chroot > "$chroot_cmd"
grep -q 'ProtectControlGroupsEx=no' "$chroot_cmd" ||
    { echo "arch-chroot changed upstream, update the patch" >&2; rm -f "$chroot_cmd"; exit 1; }

mkdir -p "$top" "$next"
mount -o subvolid=5 LABEL=root "$top"

cleanup() {
    mountpoint -q "$next" && umount -R "$next"
    if [[ $ok == 0 && -d $bootbak ]]; then
        echo "failed: restoring /boot, @base is unchanged" >&2
        cp -r "$bootbak/." /boot/
    fi
    rm -rf "$bootbak" "$chroot_cmd"
    umount "$top"
}
trap cleanup EXIT

[[ -d $top/@base && -d $top/$home-base ]] || { echo "no bases yet" >&2; exit 1; }
[[ ! -d $top/@next ]] || btrfs subvolume delete --recursive "$top/@next"
btrfs subvolume snapshot "$top/@base" "$top/@next"
[[ ! -d $top/$home-next ]] || btrfs subvolume delete --recursive "$top/$home-next"
btrfs subvolume snapshot "$top/$home-base" "$top/$home-next"

rm -rf "$bootbak"
cp -r /boot "$bootbak"

mount -o subvol=@next LABEL=root "$next"
mount -o subvol=$home-next LABEL=root "$next/home"
for d in /boot /var/log /var/cache/pacman/pkg /var/cache/decman /persist; do
    mount --bind "$d" "$next$d"
done
mkdir -p "$next$repo" "$next/mnt/live"
mount --bind "$repo" "$next$repo"
mount -o bind,ro / "$next/mnt/live"
mount -o bind,ro /home "$next/mnt/live/home"

# -S runs the command as a systemd service, which doesn't inherit our environment,
# so set the variables inside it.
bash "$chroot_cmd" -S "$next" \
    /usr/bin/env SYSTEMD_OFFLINE=1 LIVE_ROOT=/mnt/live /bin/bash -c '
        mount -o remount,size=6G /tmp || exit
        df -h /tmp
        exec "$@"
    ' rebase-command "$@"

umount -R "$next"
[[ ! -d $top/@base.prev ]] || btrfs subvolume delete --recursive "$top/@base.prev"
mv "$top/@base" "$top/@base.prev"
mv "$top/@next" "$top/@base"
[[ ! -d $top/$home-base.prev ]] || btrfs subvolume delete --recursive "$top/$home-base.prev"
mv "$top/$home-base" "$top/$home-base.prev"
mv "$top/$home-next" "$top/$home-base"
ok=1
echo "New base ready. Reboot to use it."
