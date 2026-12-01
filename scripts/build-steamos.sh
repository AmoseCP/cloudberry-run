#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
GODOT_BIN=${GODOT_BIN:-godot}
case "$("$GODOT_BIN" --version)" in 4.7.2.*) ;; *) echo 'Godot 4.7.2 required'; exit 1;; esac

package_dir=builds/steamos/CloudberryRun
mkdir -p "$package_dir"
"$GODOT_BIN" --headless --path . --editor --import --quit
"$GODOT_BIN" --headless --path . --export-release SteamOS
chmod 755 "$package_dir/CloudberryRun.x86_64"
cp README.md assets/CREDITS.txt assets/*LICENSE.txt assets/GODOT-THIRD-PARTY.txt "$package_dir/"
COPYFILE_DISABLE=1 tar --format ustar -czf builds/CloudberryRun-SteamOS.tar.gz -C builds/steamos CloudberryRun
