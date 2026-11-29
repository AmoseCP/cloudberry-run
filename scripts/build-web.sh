#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
project_dir=$PWD
engine=${GODOT_BIN:-godot}
case "$("$engine" --version)" in 4.7.2.*) ;; *) echo 'Godot 4.7.2 required'; exit 1;; esac
mkdir -p builds/web
"$engine" --headless --path . --editor --import --quit
"$engine" --headless --path . --export-release Web
archive_dir=$(mktemp -d "$project_dir/builds/.web-package.XXXXXX")
trap 'rm -f "$archive_dir/CloudberryRun-Web.zip"; rmdir "$archive_dir"' EXIT
(cd builds/web && zip -q -9 "$archive_dir/CloudberryRun-Web.zip" ./index.* -x '*.import')
mv "$archive_dir/CloudberryRun-Web.zip" builds/CloudberryRun-Web.zip
