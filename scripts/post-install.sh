#!/bin/sh
gsettings set org.gnome.desktop.interface font-name 'Sans 11'
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface cursor-theme "'Dracula-cursors'"
gsettings set org.gnome.desktop.interface icon-theme "'Dracula'"
gsettings set org.gnome.desktop.interface gtk-theme "'Dracula'"

sudo systemctl disable NetworkManager-wait-online.service

chsh -s /usr/bin/fish
