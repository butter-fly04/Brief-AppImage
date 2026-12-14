#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(cat ~/version)
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/io.github.shonebinu.Brief.svg
export DESKTOP=/usr/share/applications/io.github.shonebinu.Brief.desktop
export DEPLOY_PYTHON=1
export DEPLOY_GTK=1
export GTK_DIR=gtk-4.0
export DEPLOY_LOCALE=1
export STARTUPWMCLASS=io.github.shonebinu.Brief # Default to Wayland's wmclass. For X11, GTK_CLASS_FIX will force the wmclass to be the Wayland one.
export GTK_CLASS_FIX=1

# Deploy dependencies
quick-sharun /usr/bin/brief \
             /usr/lib/libgirepository* \
             /usr/share/brief

# Patch Brief to use the AppImage directories
sed -i '/^pkgdatadir/c\pkgdatadir = os.getenv("SHARUN_DIR", "/usr") + "/share/brief"' ./AppDir/bin/brief
sed -i '/^localedir/c\localedir = os.getenv("SHARUN_DIR", "/usr") + "/share/locale"' ./AppDir/bin/brief

# The tldr data path is hardcoded to Flatpak's /app prefix, patch it to our own data dir
sed -i 's|Path("/app/share/io.github.shonebinu.Brief/tldr-data")|Path(os.getenv("SHARUN_DIR", "/usr") + "/share/brief/tldr-data")|' ./AppDir/share/brief/brief/tldr.py

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the final app
quick-sharun --test ./dist/*.AppImage
