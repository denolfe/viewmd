# bviewmd vs viewmd benchmark

Machine: Apple Silicon, macOS 26.2. blood 0.0.21. viewmd 0.12.1 compiled binary (`bun run build:bin`).
Fixtures: `README.md` (116 lines) and `large.md` (10,200 lines from `gen-fixture.sh`).
Raw run: `blood/bench/run.sh` (medians of 5 runs for interactive rows; hyperfine means of 20 runs for render rows).

- **Phase 1** bviewmd: `pkg/md`'s default ANSI output, parsed back into styled runs for the viewer.
- **Phase 2** bviewmd: its own layout from `pkg/md` block/inline events. 2-column margin, bordered code boxes
  with a language label and `pkg/syntax` highlighting, fully bordered tables with alignment, list markers,
  quote bars. Render mode and the viewer share one layout.

viewmd values are from the phase 2 run (phase 1 values were within run-to-run noise, except `large` render time).

## Results

| Metric                              | File   |             viewmd | bviewmd p1 | bviewmd p2 | p2 ratio |
| ----------------------------------- | ------ | -----------------: | ---------: | ---------: | -------: |
| Binary size                         | -      |           76.6 MiB |    1.4 MiB |    1.6 MiB |      47x |
| Process start (`--version` / usage) | -      |            18.4 ms |     1.8 ms |     1.8 ms |      10x |
| `--render` time                     | README |             159 ms |     1.9 ms |     2.2 ms |      72x |
| `--render` time                     | large  | 5,179 ms (σ 1,889) |     2.7 ms |     6.4 ms |    ~800x |
| `--render` peak RSS                 | README |            146 MiB |    2.3 MiB |    2.6 MiB |      56x |
| `--render` peak RSS                 | large  |            928 MiB |    2.8 MiB |    6.3 MiB |     147x |
| Interactive first paint             | README |              69 ms |      24 ms |      29 ms |     2.4x |
| Interactive first paint             | large  |             106 ms |      26 ms |      27 ms |     3.9x |
| 500 `j` keys (burst minus quit)     | README |             ~24 ms |      ~1 ms |      ~1 ms |     ~20x |
| 500 `j` keys (burst minus quit)     | large  |             ~90 ms |      ~6 ms |      ~9 ms |     ~10x |
| Interactive peak RSS                | README |            148 MiB |    2.9 MiB |    3.2 MiB |      46x |
| Interactive peak RSS                | large  |            249 MiB |    4.5 MiB |    6.3 MiB |      40x |

## Caveats

1. bviewmd still does less work. It has no TOC, no sticky overlay, no search Projection, and no per-block
   box layout engine. Its highlighter is a line lexer (`pkg/syntax`, 10 languages), not a tree-sitter parse.
   The ratios show the gap between the two programs, not between the two languages.
2. viewmd `--render` stops at 2,000 rows (`RENDER_MAX_HEIGHT`). bviewmd prints all 11,399 rows of `large.md`.
3. bviewmd draws only the rows in the viewport. viewmd mounts the whole document progressively.
4. Interactive first paint for bviewmd is about 25 ms on both files, so it is mostly the terminal capability probe.
5. The burst test sends all keys at once. Both apps coalesce frames, so it measures input throughput, not per-key latency.
6. The bench uses an empty `VIEWMD_CONFIG` so user settings (for example `max-lines`) do not cap viewmd.
7. viewmd's `large` render time is noisy: 2.6 s in phase 1, 5.2 s in phase 2, with σ near 40%.

## What phase 2 shows

Adding the layout viewmd's output needs (boxes, tables, highlighting) cost bviewmd 2.4x on the large render
(2.7 to 6.4 ms) and 2.2x on memory. The gap to viewmd stays at two to three orders of magnitude for render
and one to two for interactive use.

## viewmd findings that do not depend on blood

- Bare process start is only 18 ms, so about 140 ms of the 159 ms README render is viewmd's own render path.
- `--render` on a 10k-line file takes 2.6 to 5.2 s and up to 928 MiB, while it prints only 2,000 rows.
