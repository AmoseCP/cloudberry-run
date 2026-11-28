#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
engine=${GODOT_BIN:-godot}
mkdir -p builds/web
"$engine" --headless --path . --editor --import --quit
"$engine" --headless --path . --export-release Web
(cd builds/web && zip -q -9 ../CloudberryRun-Web.zip ./*)
