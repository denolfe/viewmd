#!/bin/sh
# Renders every Markdown fixture to a file: render_fixtures.sh BIN OUT_DIR
set -eu
bin=$1
out=$2
# A config on the machine or a preview pane's size would change the output.
export VIEWMD_CONFIG=/nonexistent
unset FZF_PREVIEW_COLUMNS FZF_PREVIEW_LINES
mkdir -p "$out"
for f in ../test/*.md; do
  "$bin" --render "$f" > "$out/$(basename "$f").ansi"
  if [ ! -s "$out/$(basename "$f").ansi" ]; then echo "$f rendered nothing" >&2; exit 1; fi
done
echo "rendered $(ls "$out" | wc -l) files"
