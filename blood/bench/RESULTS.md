# bviewmd vs viewmd benchmark

Machine: Apple Silicon, macOS 26.2. blood 0.0.21. viewmd 0.12.1 compiled binary (`bun run build:bin`).
Fixtures: `README.md` (116 lines) and `large.md` (10,200 lines from `gen-fixture.sh`).
Raw run: `blood/bench/run.sh` (medians of 5 runs for interactive rows; hyperfine means of 20 runs for render rows).

- **Phase 1** bviewmd: `pkg/md`'s default ANSI output, parsed back into styled runs for the viewer.
- **Phase 2** bviewmd: its own layout from `pkg/md` block/inline events. 2-column margin, bordered code boxes
  with a language label and `pkg/syntax` highlighting, fully bordered tables with alignment, list markers,
  quote bars. Render mode and the viewer share one layout.
- **Phase 3** bviewmd: TOC sidebar on the right (collapsible, current heading, cursor), sticky ancestor rows
  painted over the top of the content with viewmd's fold rules, status line, modal help panel, and every
  viewmd key that has a feature behind it (`d/u`, `n/N`, `Tab`, `t`, `Space`, `Enter`, `?`, `e`, Ctrl-C).
  The `n` burst row is new in phase 3.

viewmd values are from the phase 3 run, with its TOC open (the default) in every interactive row.

## Results

| Metric                              | File   |             viewmd | bviewmd p2 | bviewmd p3 | p3 ratio |
| ----------------------------------- | ------ | -----------------: | ---------: | ---------: | -------: |
| Binary size                         | -      |           76.6 MiB |    1.6 MiB |    1.7 MiB |      45x |
| Process start (`--version` / usage) | -      |            18.4 ms |     1.8 ms |     1.8 ms |      10x |
| `--render` time                     | README |             161 ms |     2.2 ms |     2.1 ms |      76x |
| `--render` time                     | large  | 2,739 ms (σ 1,466) |     6.4 ms |     6.4 ms |    ~430x |
| `--render` peak RSS                 | README |            148 MiB |    2.6 MiB |    2.7 MiB |      55x |
| `--render` peak RSS                 | large  |            902 MiB |    6.3 MiB |    6.3 MiB |     143x |
| Interactive first paint             | README |              68 ms |      29 ms |      25 ms |     2.7x |
| Interactive first paint             | large  |             107 ms |      27 ms |      27 ms |     4.0x |
| 500 `j` keys (burst minus quit)     | README |             ~26 ms |      ~1 ms |      ~3 ms |      ~9x |
| 500 `j` keys (burst minus quit)     | large  |             ~95 ms |      ~9 ms |     ~24 ms |      ~4x |
| 500 `n` keys (burst minus quit)     | README |             ~65 ms |          - |      ~6 ms |     ~11x |
| 500 `n` keys (burst minus quit)     | large  |            ~320 ms |          - |     ~13 ms |     ~25x |
| Interactive peak RSS (`j` run)      | README |            148 MiB |    3.2 MiB |    3.3 MiB |      45x |
| Interactive peak RSS (`j` run)      | large  |            248 MiB |    6.3 MiB |    6.5 MiB |      38x |
| Interactive peak RSS (`n` run)      | README |            207 MiB |          - |    3.3 MiB |      63x |

## Caveats

1. bviewmd still does less work. It has no search Projection, no links or back stack, no mouse, no mermaid,
   and no per-block box layout engine. Its highlighter is a line lexer (`pkg/syntax`, 10 languages), not a
   tree-sitter parse. The ratios show the gap between the two programs, not between the two languages.
2. viewmd `--render` stops at 2,000 rows (`RENDER_MAX_HEIGHT`). bviewmd prints all 11,399 rows of `large.md`.
3. bviewmd draws only the rows in the viewport. viewmd mounts the whole document progressively.
4. Interactive first paint for bviewmd is about 25 ms on both files, so it is mostly the terminal capability probe.
5. The burst test sends all keys at once. Both apps coalesce frames, so it measures input throughput, not per-key latency.
6. The bench uses an empty `VIEWMD_CONFIG` so user settings (for example `max-lines`) do not cap viewmd.
7. viewmd's `large` render time is noisy: 2.6 s in phase 1, 5.2 s in phase 2, 2.7 s in phase 3, with σ near 50%.
8. bviewmd's sticky rows replace the top viewport rows, as viewmd's overlay covers them. Fold math, the
   pin offset and the scroll tail follow viewmd's `fold.ts` and `Viewer.tsx`.

## What phase 2 shows

Adding the layout viewmd's output needs (boxes, tables, highlighting) cost bviewmd 2.4x on the large render
(2.7 to 6.4 ms) and 2.2x on memory. The gap to viewmd stays at two to three orders of magnitude for render
and one to two for interactive use.

## What phase 3 shows

`pkg/tui` carried viewmd's hardest UI (TOC, sticky overlay, help drawer, editor suspend and resume) with
plain rows and boxes; no custom widget was needed. The per-key cost on `large` went from ~9 to ~24 ms per
500 keys. Each frame now rescans the 900-entry TOC (width, visible rows, `has_h1`). bviewmd is still faster
on every row, but the `j` ratio on `large` fell from ~10x to ~4x.

## Future improvements

- **Cache per-document and per-collapse TOC work.** bviewmd draws in immediate mode, so every key recomputes
  `has_h1`, the visible TOC rows and the sidebar width. viewmd caches `hasH1` once per document
  (`createFold`) and the visible rows on `[toc, expanded]`, and it re-renders App only when the current or
  visible headings change, so its uncached width runs about once per section. To match:
  1. Done: `has_h1` is stored per document, and each entry stores its depth.
  2. Done: the visible rows, the sidebar width and the wrapped rows are recomputed only when `expanded` or the terminal width changes.
  3. Rerun `run.sh` and update the `j` rows above.
- **Editor line position.** `e` opens the file without a line, because rows carry no source line. viewmd
  opens at the current heading.

## viewmd findings that do not depend on blood

- Bare process start is only 18 ms, so about 140 ms of the 159 ms README render is viewmd's own render path.
- `--render` on a 10k-line file takes 2.6 to 5.2 s and up to 928 MiB, while it prints only 2,000 rows.
- After a fast burst of `n` on `large.md`, viewmd's state reaches the right heading but the screen does not
  repaint until the next key. Seen in tmux after 500 presses; the cause is not investigated.
- A 500-key `n` burst raises viewmd's README peak RSS from 148 to 207 MiB.
