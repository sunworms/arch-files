import decman
from decman import File, Directory
from pathlib import Path

USER = "sunny"
HOME = f"/home/{USER}"
CONFIG = f"{HOME}/.config"
SHARE = f"{HOME}/.local/share"

decman.directories[f"{CONFIG}"] = Directory(source_directory="../config/dot-config", owner=USER)
decman.directories[f"{SHARE}"] = Directory(source_directory="../config/dot-share", owner=USER)
decman.files[f"{HOME}/.gtkrc-2.0"] = File(source_file="../config/gtkrc-2.0", owner=USER)
decman.files[f"{HOME}/.Xresources"] = File(source_file="../config/Xresources", owner=USER)

SYSTEM_SRC = Path("../config/system")

for path in SYSTEM_SRC.rglob("*"):
    if path.is_file():
        relative = path.relative_to(SYSTEM_SRC)
        dest = Path("/etc") / relative
        decman.files[str(dest)] = File(source_file=str(path))

decman.files["/boot/loader/entries/linux-xanmod-edge-x64v3.conf"] = File(source_file="../config/linux-xanmod-edge-x64v3.conf")
decman.files["/usr/local/share/wayland-sessions/scroll-uwsm.desktop"] = File(source_file="../config/scroll-uwsm.desktop")

decman.directories[f"{HOME}/.local/bin"] = Directory(
    source_directory="../scripts/bin",
    bin_files=False,
    owner=USER,
    permissions=0o775,
)

decman.symlinks["/usr/bin/xdg-terminal-exec"] = "/usr/bin/foot"
decman.symlinks[f"{HOME}/.face"] = str(Path("../face").resolve())
decman.symlinks[f"{HOME}/.arch.svg"] = str(Path("../pfps/arch.svg").resolve())
decman.symlinks[f"{CONFIG}/yazi/package.toml"] = str(Path("../config/symlinks/yazi-package.toml").resolve())
decman.symlinks[f"{CONFIG}/xfce4"] = str(Path("../config/symlinks/xfce4").resolve())
