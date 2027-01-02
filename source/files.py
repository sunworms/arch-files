import decman
from decman import File, Directory
from pathlib import Path

USER = "sunny"
HOME = f"/home/{USER}"
CONFIG = f"{HOME}/.config"
SHARE = f"{HOME}/.local/share"

decman.directories[f"{CONFIG}"] = Directory(source_directory="../config/dot-config", owner=USER)
decman.directories[f"{SHARE}"] = Directory(source_directory="../config/dot-share", owner=USER)

SYSTEM_SRC = Path("../config/system")

for path in SYSTEM_SRC.rglob("*"):
    if path.is_file():
        relative = path.relative_to(SYSTEM_SRC)
        dest = Path("/etc") / relative
        decman.files[str(dest)] = File(source_file=str(path))

decman.files["/boot/loader/entries/linux-xanmod-edge-x64v3.conf"] = File(source_file="../config/linux-xanmod-edge-x64v3.conf")

decman.directories["/usr/local/bin"] = Directory(
    source_directory="../scripts/system/bin",
    bin_files=False,
    permissions=0o755,
)

decman.directories[f"{HOME}/.local/bin"] = Directory(
    source_directory="../scripts/local/bin",
    bin_files=False,
    owner=USER,
    permissions=0o775,
)

decman.symlinks["/usr/bin/xdg-terminal-exec"] = "/usr/bin/foot"
decman.symlinks[f"{HOME}/.face"] = str(Path("../face").resolve())
decman.symlinks[f"{HOME}/.arch.svg"] = str(Path("../pfps/arch.svg").resolve())
decman.symlinks[f"{CONFIG}/yazi/package.toml"] = str(Path("../config/symlinks/yazi-package.toml").resolve())

decman.symlinks[f"{CONFIG}/gtk-4.0/assets"] = "/usr/share/themes/Dracula/gtk-4.0/assets"
decman.symlinks[f"{CONFIG}/gtk-4.0/gtk.css"] = "/usr/share/themes/Dracula/gtk-4.0/gtk.css"
decman.symlinks[f"{CONFIG}/gtk-4.0/gtk-dark.css"] = "/usr/share/themes/Dracula/gtk-4.0/gtk-dark.css"
