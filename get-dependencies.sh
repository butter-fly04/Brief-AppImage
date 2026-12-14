#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	blueprint-compiler \
	desktop-file-utils \
	gettext              \
	git                  \
	gtk4                 \
	hicolor-icon-theme   \
	libadwaita           \
	meson                \
	ninja                \
	python               \
	python-gobject       \
	python-langcodes     \
	python-language-data \
	python-marisa-trie   \
	python-rapidfuzz     \
	python-requests      \
	unzip

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building Brief from source..."
echo "---------------------------------------------------------------"
git clone https://github.com/shonebinu/Brief ./Brief && (
	cd ./Brief

	git fetch --tags origin
	TAG=$(git tag --sort=-v:refname | grep -vi 'rc\|alpha\|beta' | head -1)
	git checkout "$TAG"
	echo "${TAG#v}" > ~/version

	meson setup build --prefix=/usr --buildtype=release
	meson compile -C build
	meson install -C build
)

echo "Adding English tldr pages..."
echo "---------------------------------------------------------------"
tldr_dir=/tmp/tldr-data
rm -rf "$tldr_dir"
mkdir -p "$tldr_dir/pages.en"
curl -fL --retry 30 --retry-connrefused --retry-delay 1 \
	"https://github.com/tldr-pages/tldr/releases/download/v2.3/tldr-pages.en.zip" \
	-o "$tldr_dir/tldr-pages.en.zip"
unzip -q "$tldr_dir/tldr-pages.en.zip" -d "$tldr_dir/pages.en"
cp ./Brief/generate_commands_index.py "$tldr_dir/"
(cd "$tldr_dir" && python generate_commands_index.py)

install -d /usr/share/brief/tldr-data
cp -r "$tldr_dir"/pages.en /usr/share/brief/tldr-data/
cp "$tldr_dir"/commands.json /usr/share/brief/tldr-data/
