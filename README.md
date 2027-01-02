# arch-files

My Arch Linux setup, declared with [decman](https://github.com/kiviktnm/decman), with impermanence on btrfs.

Every boot, `/` and `/home` are recreated from the `@base` and `@home-base` subvolumes. Anything not in this repo, in a base, or listed in `source/preserve.py` is gone after a reboot.

## Day to day

| Command | What it does |
| --- | --- |
| `sudo scripts/switch.sh` | Apply the config to a new base **and** the running system |
| `sudo scripts/rebase.sh` | Apply to a new base only; takes effect on reboot |
| `sudo scripts/switch.sh <flags>` | Same, passing flags to decman (also works with `rebase.sh`) |
| `sudo scripts/switch.sh <command>` | Run any command in both |
| `sudo scripts/rebase.sh <command>` | Run any command in the new base only |

- Partial runs: `--only files` (dotfiles and `/etc`, no upgrade), `--only pacman` or `--only aur` (packages, no file changes). Add `systemd` when the change involves a service or a new persisted directory, e.g. `--only files systemd`.
- `--only pacman` and `--only aur` still upgrade the packages of that kind.
- `--dry-run` only runs on the live system.
- Commands given to `switch.sh` run twice, so interactive ones prompt twice.
- Use `rebase.sh` for big upgrades, so the running session isn't changed under you. Kernel updates need a reboot either way.
- For pipes, use `bash -c 'set -euo pipefail; ...'`, or a failure can still be committed to the base.
- `sudo pacman -S foo` installs until the next reboot. To keep a package, add it to `packages/`.

### Changing things

| To change | Edit |
| --- | --- |
| Repo packages | `packages/pacman.txt` |
| AUR packages | `packages/aur.txt` |
| System services | `enabled_services.txt` |
| User services | `enabled_user_services.txt` |
| Dotfiles | `config/dot-config/`, `config/dot-share/` |
| Files under `/etc` | `config/system/` |
| Boot entry | `config/linux.conf` |
| What survives reboots | `SYSTEM_DIRS` and `HOME_DIRS` in `source/preserve.py` |

Then run `sudo scripts/switch.sh`.

`~/.config/xfce4` is not persisted, so Xfce's own changes vanish on reboot. To keep one of yours, run `scripts/xfce-save.py` before rebooting or switching, then check `git diff`.

When persisting a new directory, don't list both a parent and its child. Close apps using it before switching, then run `sudo systemctl start <unit>.mount` or reboot. Anything written there before that is lost.

## New install

The user must be **`sunny`** and the repo must be at **`~/arch-files`**. Both are assumed in several places.

### 1. Install Arch

- One btrfs filesystem labelled `root`
- Subvolume `@` on `/` and `@home` on `/home`
- Separate mounts for `/var/log`, `/var/cache/pacman/pkg` and `/var/cache/decman` (their own subvolumes)
- ESP mounted on `/boot`, with systemd-boot installed
- A systemd-based initramfs (`systemd` in `HOOKS`)
- User `sunny` with sudo, plus `git`, `base-devel` and a working network

**Remove every `subvolid=` from `/etc/fstab`.** The rollback recreates `@` and `@home` with new IDs, so only `subvol=` keeps working.

```bash
sudo sed -i 's/,subvolid=[0-9]*//g; s/subvolid=[0-9]*,//g' /etc/fstab
```

### 2. Prepare

```bash
git clone <this repo> ~/arch-files
cd ~/arch-files
sudo scripts/setup-repos.sh

git clone https://aur.archlinux.org/decman.git /tmp/decman
(cd /tmp/decman && makepkg -si)

sudo scripts/impermanence-setup.sh
```

### 3. First decman run

> decman removes explicitly installed packages that aren't in `packages/`. Check the removal list before confirming.

Run `bootstrap.sh` just before it:

```bash
scripts/bootstrap.sh
sudo decman --source "$PWD/source/source.py"
```

Answer `y` to "Proceed?" and "Remember this choice?". Once it **fully succeeds**, run:

```bash
scripts/post-install.sh
```

If decman fails, fix the problem and rerun it before moving on.

### 4. Turn impermanence on

```bash
sudo scripts/make-bases.sh
sudo mkinitcpio -P          # puts the rollback hook into the initramfs

# persisted copies were made during the first decman run, so refresh them
sudo cp -a ~/.config/dconf/. /persist$HOME/.config/dconf/
sudo cp -a ~/arch-files/. /persist$HOME/arch-files/

reboot
```

Don't create anything else you want to keep (SSH keys, logins) until after this reboot.

### 5. After the reboot

- `rclone config`, creating a remote named `gdrive`, then `systemctl --user restart rclone-gdrive`
- Restore SSH keys and sign in to apps

## Recovery

**Get back a file lost at reboot.** The previous boot's subvolumes are kept as `@-old` and `@home-old` until the next boot:

```bash
sudo mount --mkdir -o subvolid=5 LABEL=root /run/btrfs-top
ls /run/btrfs-top/@home-old/sunny
```

**Skip the rollback once.** Press `e` in the systemd-boot menu and add `norollback` to the options.

**Go back to the previous base.** With the top level mounted as above (from a live ISO if the system won't boot):

```bash
cd /run/btrfs-top
sudo mv @base @base.bad && sudo mv @base.prev @base
sudo mv @home-base @home-base.bad && sudo mv @home-base.prev @home-base
```

Reboot afterwards. `/boot` is shared and isn't rolled back, so if the kernel changed, run `sudo scripts/rebase.sh pacman -S linux` and reboot again to bring the two back in step.

Delete `@base.bad` and `@home-base.bad` with `btrfs subvolume delete --recursive` once you no longer need them.

## Hardware-specific bits

Written for a Motorola Motobook 60 Pro. On other hardware, check:

- `scripts/bootstrap.sh`: disables the internal MT7925 Bluetooth
- `packages/pacman.txt`: Intel microcode and graphics drivers
- `config/linux.conf`: kernel options

## More

Game launch options and other odds and ends are in [NOTES.md](NOTES.md).
