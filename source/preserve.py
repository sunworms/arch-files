"""Declarative persistence, in the spirit of nix preservation."""
import os
import pwd
import subprocess
import sys
from pathlib import Path

import decman
from decman import File

PERSIST = "/persist"
USER = "sunny"
HOME = f"/home/{USER}"

SYSTEM_DIRS = [
    "/etc/NetworkManager/system-connections",
    "/var/lib/NetworkManager",
    "/var/lib/bluetooth",
    "/var/lib/cloudflare-warp",
    "/var/lib/systemd",
    "/var/lib/upower",
    "/var/lib/flatpak",
    "/var/cache/tuigreet",
]

# Anything in $HOME not listed here (or written by decman) is gone after a reboot.
# Don't list a directory and also one of its children.
HOME_DIRS = [
    "Desktop", "Documents", "Downloads", "Pictures", "Videos", "Music", "Projects", "Games", "arch-files",
    ".ssh", ".android", ".var/app",
    ".local/share/applications", ".local/share/zathura", ".local/share/nvim",
    ".local/share/Steam", ".local/share/keyrings", ".local/share/fish", ".local/share/warp",
    ".local/share/icons", ".local/share/azahar-emu", ".local/share/dolphin-emu",
    ".local/share/duckstation", ".local/share/eden", ".local/share/SameBoy",
    ".local/state/wireplumber", ".local/state/lazygit",
    ".config/fish", ".config/dconf", ".config/rclone", ".config/copyq", ".local/share/copyq", ".cache/awww", ".config/nvim",
    ".config/mozilla", ".config/yazi/plugins", ".config/yazi/flavors", ".config/PCSX2", ".config/dolphin-emu",
    ".config/ppsspp", ".config/melonDS", ".config/mgba", ".config/eden", ".config/azahar-emu", ".config/qBittorrent",
]

repo = str(Path("..").resolve())  # decman runs from source/
paths = SYSTEM_DIRS + [f"{HOME}/{d}" for d in HOME_DIRS]
if not any(repo == p or repo.startswith(p + "/") for p in paths):
    paths.append(repo)

# rebase.sh sets this to where the running system is visible inside the new base.
LIVE = os.environ.get("LIVE_ROOT", "")


def make_dirs(path, owned_from):
    """mkdir -p; anything created inside the home directory belongs to USER."""
    if os.path.isdir(path):
        return
    make_dirs(os.path.dirname(path), owned_from)
    os.mkdir(path)
    if path == owned_from or path.startswith(owned_from + "/"):
        user = pwd.getpwnam(USER)
        os.chown(path, user.pw_uid, user.pw_gid)


def prepare(path):
    store = PERSIST + path
    if not os.path.isdir(store):
        make_dirs(os.path.dirname(store), PERSIST + HOME)
        if os.path.isdir(LIVE + path):
            tmp = store + ".partial"
            subprocess.run(["rm", "-rf", tmp], check=True)
            # -x: never follow into other filesystems (e.g. the rclone mount)
            subprocess.run(["cp", "-ax", "--reflink=auto", LIVE + path, tmp], check=True)
            os.rename(tmp, store)
        else:
            make_dirs(store, PERSIST + HOME)
    make_dirs(path, HOME)
    # In the new base, let decman write straight into persistent storage.
    if LIVE and subprocess.run(["mountpoint", "-q", path]).returncode != 0:
        subprocess.run(["mount", "--bind", store, path], check=True)


for path in paths:
    if not {"--dry-run", "--print"} & set(sys.argv):
        prepare(path)
    unit = subprocess.run(
        ["systemd-escape", "--path", "--suffix=mount", path],
        check=True, capture_output=True, text=True,
    ).stdout.strip()
    decman.files[f"/etc/systemd/system/{unit}"] = File(content=f"""[Unit]
Description=Persist {path}

[Mount]
What={PERSIST}{path}
Where={path}
Type=none
Options=bind

[Install]
WantedBy=local-fs.target
""")
    decman.systemd.enabled_units.add(unit)
