#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
GODOT_BIN=${GODOT_BIN:-godot}
case "$($GODOT_BIN --version)" in 4.7.2.*) ;; *) echo 'Godot 4.7.2 required'; exit 1;; esac
mkdir -p builds/windows
"$GODOT_BIN" --headless --path . --script scripts/generate_branding.gd
"$GODOT_BIN" --headless --path . --editor --import --quit
"$GODOT_BIN" --headless --path . --script tests/smoke.gd -- --test
"$GODOT_BIN" --headless --path . --script tests/language.gd -- --test
"$GODOT_BIN" --headless --path . --script tests/life_exchange.gd -- --test
"$GODOT_BIN" --headless --path . --script tests/handheld.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/high_paths.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/traverse.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/bonus_routes.gd -- --test
"$GODOT_BIN" --headless --path . --script tests/mechanisms.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/powerups.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/flight.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/dive.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/city.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/journey.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/expedition.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/audit_regressions.gd -- --test
"$GODOT_BIN" --headless --path . --fixed-fps 60 --script tests/campaign.gd -- --test
"$GODOT_BIN" --headless --path . --export-release macOS
"$GODOT_BIN" --headless --path . --export-release Windows
python3 tests/verify_branding.py
"$GODOT_BIN" --headless --main-pack "$PWD/builds/windows/CloudberryRun.exe" --script "$PWD/tests/verify_export.gd"
cp README.md builds/windows/README.md
cp assets/CREDITS.txt assets/*LICENSE.txt assets/GODOT-THIRD-PARTY.txt builds/windows/
(cd builds/windows && zip -q ../CloudberryRun-Windows.zip ./*)

shasum -a 256 builds/CloudberryRun-macOS.zip builds/CloudberryRun-Windows.zip > builds/SHA256SUMS.txt
