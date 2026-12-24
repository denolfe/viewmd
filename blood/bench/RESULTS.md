# bviewmd vs viewmd: phase 1 benchmark

Machine: Apple Silicon, macOS 26.2. blood 0.0.21. viewmd 0.12.1 compiled binary (`bun run build:bin`).
Fixtures: `README.md` (116 lines) and `large.md` (10,200 lines from `gen-fixture.sh`).
Raw run: `blood/bench/run.sh` (medians of 5 runs for interactive rows; hyperfine means of 20 runs for render rows).

## Results

| Metric                              | File   |             viewmd | bviewmd | Ratio |
| ----------------------------------- | ------ | -----------------: | ------: | ----: |
| Binary size                         | -      |           76.6 MiB | 1.4 MiB |   54x |
| Process start (`--version` / usage) | -      |            18.4 ms |  1.8 ms |   10x |
| `--render` time                     | README |             160 ms |  1.9 ms |   83x |
| `--render` time                     | large  | 2,637 ms (σ 1,268) |  2.7 ms | ~970x |
| `--render` peak RSS                 | README |            146 MiB | 2.3 MiB |   63x |
| `--render` peak RSS                 | large  |            770 MiB | 2.8 MiB |  275x |
| Interactive first paint             | README |              67 ms |   24 ms |  2.8x |
| Interactive first paint             | large  |             103 ms |   26 ms |    4x |
| 500 `j` keys (burst minus quit)     | README |             ~22 ms |   ~1 ms |  ~20x |
| 500 `j` keys (burst minus quit)     | large  |             ~88 ms |   ~6 ms |  ~15x |
| Interactive peak RSS                | README |            149 MiB | 2.9 MiB |   51x |
| Interactive peak RSS                | large  |            254 MiB | 4.5 MiB |   56x |

## Caveats

1. bviewmd does much less work. It prints `pkg/md`'s default ANSI style: no tree-sitter highlighting, no bordered code boxes,
   no TOC, no sticky overlay, no box layout per block. viewmd runs a full OpenTUI/Yoga layout even in `--render`.
   The ratios show the gap between the two programs, not between the two languages.
2. viewmd `--render` stops at 2,000 rows (`RENDER_MAX_HEIGHT`). bviewmd prints all 9,599 rows of `large.md` and is still faster.
3. bviewmd draws only the rows in the viewport. viewmd mounts the whole document progressively.
4. Interactive first paint for bviewmd is about 22 ms on both files, so it is mostly the terminal capability probe, not rendering.
5. The burst test sends all keys at once. Both apps coalesce frames, so it measures input throughput, not per-key latency.
6. The bench uses an empty `VIEWMD_CONFIG` so user settings (for example `max-lines`) do not cap viewmd.

## viewmd findings that do not depend on blood

- Bare process start is only 18 ms, so about 140 ms of the 160 ms README render is viewmd's own render path.
- `--render` on a 10k-line file takes 1.4 to 4 s and 770 MiB, while it prints only 2,000 rows.
