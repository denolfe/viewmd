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
- **Parity** bviewmd: PARITY.md steps 1-5. viewmd's theme, wrap rules and CLI flags; pipe input, config
  file, HTML blocks, `<details>` and frontmatter; search with highlights and scrollbar marks; mouse wheel,
  clicks, drag select to the clipboard and sidebar resize; links, back stack, trail row and editor line.
- **Perf** bviewmd: PARITY.md step 6 (lexers for go, yaml, toml, html, css, zig), then a profile-driven
  pass: heading ids and TOC parents linear in the heading count, and fewer copies and width scans in
  layout and `to_ansi`.

viewmd values are from the perf run, with its TOC open (the default) in every interactive row. Process
start was not rerun.

## Results

| Metric                                | File       |          viewmd | bviewmd p2 | bviewmd p3 | bviewmd parity | bviewmd perf | perf ratio |
| ------------------------------------- | ---------- | --------------: | ---------: | ---------: | -------------: | -----------: | ---------: |
| Binary size                           | -          |        76.6 MiB |    1.6 MiB |    1.7 MiB |        2.4 MiB |      2.4 MiB |        31x |
| Process start (`--version` / usage)   | -          |         18.4 ms |     1.8 ms |     1.8 ms |              - |            - |          - |
| `--render` time                       | README     |          159 ms |     2.2 ms |     2.1 ms |         2.1 ms |       2.1 ms |        76x |
| `--render` time                       | large      | 1,098 ms (σ 16) |     6.4 ms |     6.4 ms |        11.0 ms |       9.9 ms |      ~111x |
| `--render` peak RSS                   | README     |         141 MiB |    2.6 MiB |    2.7 MiB |        3.4 MiB |      3.4 MiB |        41x |
| `--render` peak RSS                   | large      |         759 MiB |    6.3 MiB |    6.3 MiB |       12.3 MiB |     12.4 MiB |        61x |
| Interactive first paint               | README     |           64 ms |      29 ms |      25 ms |          22 ms |        22 ms |       2.9x |
| Interactive first paint               | large      |          100 ms |      27 ms |      27 ms |          32 ms |        31 ms |       3.2x |
| 500 `j` keys (burst minus quit)       | README     |          ~28 ms |      ~1 ms |      ~3 ms |          ~8 ms |        ~6 ms |      ~4.7x |
| 500 `j` keys (burst minus quit)       | large      |          ~91 ms |      ~9 ms |     ~24 ms |         ~24 ms |       ~27 ms |      ~3.4x |
| 500 `n` keys (burst minus quit)       | README     |          ~63 ms |          - |      ~6 ms |         ~11 ms |       ~11 ms |      ~5.7x |
| 500 `n` keys (burst minus quit)       | large      |         ~318 ms |          - |     ~13 ms |         ~12 ms |       ~24 ms |       ~13x |
| Interactive peak RSS (`j` run)        | README     |         151 MiB |    3.2 MiB |    3.3 MiB |        4.0 MiB |      4.1 MiB |        37x |
| Interactive peak RSS (`j` run)        | large      |         262 MiB |    6.3 MiB |    6.5 MiB |       14.4 MiB |     14.5 MiB |        18x |
| Interactive peak RSS (`n` run)        | README     |         218 MiB |          - |    3.3 MiB |        4.0 MiB |      4.1 MiB |        53x |
| First paint, 612k lines, 54k headings | 60 x large |               - |          - |          - |         35.2 s |       0.73 s |          - |

## Caveats

1. bviewmd still does less work. It has no per-block box layout engine. Its highlighter is a line
   lexer (`pkg/syntax`, plus `lex.blood` for go, yaml, toml, html, css and zig), not a tree-sitter
   parse. The ratios show the gap between the two programs, not between the two languages.
2. viewmd `--render` stops at 2,000 rows (`RENDER_MAX_HEIGHT`). bviewmd prints all 11,699 rows of `large.md`.
3. bviewmd draws only the rows in the viewport. viewmd mounts the whole document progressively.
4. Interactive first paint includes about 15 ms of harness spawn (expect, `sh`, exec): `/bin/echo` under
   the same pty takes that long, and `/usr/bin/time` in `run.sh` adds about 2 ms. The capability probe
   does not delay the paint. Only the time above that floor is bviewmd's.
5. The burst test sends all keys at once. Both apps coalesce frames, so it measures input throughput, not per-key latency.
   Single bviewmd bursts vary by about ±50% between runs (for example 14 to 32 ms for `j` on `large`), so
   small changes between columns are noise.
6. The bench uses an empty `VIEWMD_CONFIG` so user settings (for example `max-lines`) do not cap viewmd.
7. viewmd's `large` render time is noisy: 2.6 s in phase 1, 5.2 s in phase 2, 2.7 s in phase 3 (σ near
   50%), 1.2 s in the parity run (σ 8%), 1.1 s in the perf run (σ 1.5%).
8. The bench fixtures have only `ts` code blocks and 900 headings, so they do not exercise `lex.blood` or
   the heading-count costs. The 54k-heading row uses `large.md` repeated 60 times, timed in tmux from
   launch to the first status line; its "parity" value is the build just before the perf pass.
9. bviewmd's sticky rows replace the top viewport rows, as viewmd's overlay covers them. Fold math, the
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

## What the parity phase shows

Feature parity cost bviewmd 1.7x on the `large` render (6.4 to 11.0 ms) and 2x on its memory. Rebuilding
each step's commit puts most of it in two places: viewmd's wrap rules and block styles in step 1 (about
+2 ms) and search's prose wrap and scroll range in step 3 (about +2 ms, +3 MiB). Links add 0.1 ms. The
README `j` and `n` bursts roughly doubled (3 to 8 ms, 6 to 11 ms per 500 keys) and stay under 25 µs a key.
bviewmd is still faster on every row; the closest is `j` on README at ~2.4x.

## What the perf pass shows

Profiling found two loops that grew with the square of the heading count: heading ids searched every
earlier id, and each TOC entry searched back for its parent. Neither shows on `large.md` (900 headings),
but a 54k-heading document took 35.2 s to first paint; it now takes 0.73 s. Repeated headings had a
second case, since the `k`th copy retried every suffix from `-2`; ids now resume from the last suffix.

On the render path, appending runs without copies, hand-off of the output buffer, a per-row width cache,
placing rows without joining them, and an ASCII fast path in code wrapping cut the `large` render from
11.0 to 9.9 ms (-11%) and allocations by 9%. Output is byte-identical on 156 fixture renders. Per-key cost
did not change; it is the next target.

## First paint from a head layout

The perf build still laid out the whole document before its first paint: 87% of startup on a large
file. bviewmd now feeds the parser in growing chunks (4 KiB, then doubling) and paints once the closed
blocks fill two screens. A message on the run loop's inbox then lays out the rest; input that arrives
first finishes the layout before it acts. The parser holds back any block a later line could change, so
the head rows equal the full layout's first rows (checked on every fixture at two widths). The first
frame's scrollbar uses a row estimate from the share of source read.

Timed with a plain pty harness (no `/usr/bin/time`), medians of 7 to 9 runs:

| First paint                        | Spawn floor | Perf build | Head layout |
| ---------------------------------- | ----------: | ---------: | ----------: |
| README                             |      ~15 ms |    16.0 ms |     16.2 ms |
| `large.md`                         |      ~15 ms |    23.8 ms |     17.0 ms |
| 612k lines, 54k headings (in tmux) |           - |     0.53 s |      0.15 s |

A noisy `run.sh` pass gave 24-25 ms for `large` (perf build: 31 ms). Limits:

- A document whose first block is a long list gets no head, since the parser holds a list until it ends.
  The same holds for content that waits on a reference defined later. Both lay out in full, as before.
- On very large files, keys pressed in the ~0.4 s after the paint wait for the full layout.
- The rest of the 612k-line startup is the file read, the TOC outline and the heading ids.

## Diagrams

`--render` with hyperfine, 20 runs, each program as a compiled binary:

| File                    |  viewmd | bviewmd |
| ----------------------- | ------: | ------: |
| `test/mermaid.md`       |  191 ms |  4.1 ms |
| `test/graph-digraph.md` |  194 ms |  5.9 ms |

README, which has no diagram, takes the same time as before (best of 40 runs including spawn: 7.9 ms
against 8.3 ms). The binary grows from 2.44 to 2.58 MiB. A flowchart of 1,500 separate pairs renders in
20 ms, and one with 300 nested subgraphs in 90 ms.

## Future improvements

- **Per-key draw cost.** On `large`, 55% of each frame is `pkg/tui` laying out about 156 text nodes (one
  per row in the content, the TOC and two scrollbars), and 23% is `draw_sidebar` rebuilding TOC rows.
  Planned: one multi-line node per column, fixed node widths so tui skips measuring, TOC rows built once
  per wrap, and drawing from slices instead of copies.

- **Cache per-document and per-collapse TOC work.** bviewmd draws in immediate mode, so every key recomputes
  `has_h1`, the visible TOC rows and the sidebar width. viewmd caches `hasH1` once per document
  (`createFold`) and the visible rows on `[toc, expanded]`, and it re-renders App only when the current or
  visible headings change, so its uncached width runs about once per section. To match:
  1. Done: `has_h1` is stored per document, and each entry stores its depth.
  2. Done: the visible rows, the sidebar width and the wrapped rows are recomputed only when `expanded` or the terminal width changes.

## viewmd findings that do not depend on blood

- Bare process start is only 18 ms, so about 140 ms of the 159 ms README render is viewmd's own render path.
- `--render` on a 10k-line file takes 2.6 to 5.2 s and up to 928 MiB, while it prints only 2,000 rows.
- After a fast burst of `n` on `large.md`, viewmd's state reaches the right heading but the screen does not
  repaint until the next key. Seen in tmux after 500 presses; the cause is not investigated.
- A 500-key `n` burst raises viewmd's README peak RSS from 148 to 207 MiB.
