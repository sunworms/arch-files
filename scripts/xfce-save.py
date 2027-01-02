#!/usr/bin/env python3
"""Copy the live Xfce settings you care about into the repo.

Run as your user, only after a change you want to keep. Runtime noise is
dropped and properties are sorted, so `git diff` shows only real changes.
"""
import shutil
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
DEST = REPO / "config/dot-config/xfce4"
LIVE = Path.home() / ".config/xfce4"
XML = "xfconf/xfce-perchannel-xml"

# Things Xfce records on its own; they are not settings you chose.
IGNORE = {
    "known-items", "known-legacy-items", "known-players", "known_applications",
    "last-window-width", "last-window-height", "last-window-maximized",
}


def clean(node):
    values = [c for c in node if c.tag != "property"]  # order matters
    props = sorted(
        (c for c in node if c.tag == "property" and c.get("name") not in IGNORE),
        key=lambda c: c.get("name"),
    )
    node[:] = values + props
    for child in node:
        clean(child)


def save(src, dst):
    tree = ET.parse(src)
    clean(tree.getroot())
    ET.indent(tree)
    dst.parent.mkdir(parents=True, exist_ok=True)
    tree.write(dst, encoding="UTF-8", xml_declaration=True)


# "--repo" only tidies the files already in the repo
base = DEST if "--repo" in sys.argv else LIVE
for tracked in sorted((DEST / XML).glob("*.xml")):
    source = base / XML / tracked.name
    if source.exists():
        save(source, tracked)

# launcher and plugin files, if you use any
if base == LIVE and (LIVE / "panel").is_dir():
    shutil.rmtree(DEST / "panel", ignore_errors=True)
    shutil.copytree(LIVE / "panel", DEST / "panel")
