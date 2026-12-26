#!/bin/sh
# Compares bviewmd with the compiled viewmd binary. Run from the repo root after:
#   bun run build:bin                      # -> dist/bin/viewmd
#   (cd blood && blood build -o bviewmd)   # -> blood/bviewmd
set -eu
VIEWMD=${VIEWMD:-dist/bin/viewmd}
BVIEWMD=${BVIEWMD:-blood/bviewmd}
RUNS=${RUNS:-5}
KEYS=${KEYS:-500}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
bench=$(dirname "$0")
export VIEWMD_CONFIG="$bench/viewmd.toml" FZF_PREVIEW_COLUMNS=100

"$bench/gen-fixture.sh" "$work/large.md"

echo "## Binary size (bytes)"
for t in "$VIEWMD" "$BVIEWMD"; do echo "$t $(wc -c < "$t" | tr -d ' ')"; done

echo "## Render time"
for f in README.md "$work/large.md"; do
  hyperfine -N --warmup 3 --runs 20 --style basic \
    -n viewmd "$VIEWMD --render $f" -n bviewmd "$BVIEWMD --render $f" 2>&1 | grep -E "Benchmark|Time|±|faster" || true
done

echo "## Render peak RSS (bytes) and output lines"
for f in README.md "$work/large.md"; do
  for t in "$VIEWMD" "$BVIEWMD"; do
    /usr/bin/time -l "$t" --render "$f" 2> "$work/time" > "$work/out"
    echo "$t $(basename "$f") rss=$(awk '/maximum resident/ {print $1}' "$work/time") lines=$(wc -l < "$work/out" | tr -d ' ')"
  done
done

# `j` scrolls a line; `n` jumps to the next heading, so every press moves the current heading,
# the sticky rows and the TOC highlight.
for key in j n; do
  echo "## Interactive ($key): first paint, $KEYS-key $key burst + q, q only (ms); peak RSS (bytes)"
  for f in README.md "$work/large.md"; do
    case $f in README.md) marker="An interactive terminal" ;; *) marker="Paragraph 1 with" ;; esac
    for t in "$VIEWMD" "$BVIEWMD"; do
      i=1
      while [ "$i" -le "$RUNS" ]; do
        r=$(expect "$bench/interactive.exp" "$work/rss" "$KEYS" "$marker" "$t $f" "$key")
        echo "$t $(basename "$f") $r rss=$(awk '/maximum resident/ {print $1}' "$work/rss.burst")"
        i=$((i + 1))
      done
    done
  done
done
