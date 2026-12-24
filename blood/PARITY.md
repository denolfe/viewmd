# bviewmd feature parity with viewmd

What bviewmd still lacks, from viewmd's README, `src/app/lib/keys.ts`, `src/app/components/blocks/`,
`src/app/parsers.ts`, `src/app/lib/config.ts` and `src/app/lib/args.ts`. Size: S (hours), M (a day),
L (several days), XL (a project). Blood support: what Blood ships today for the item.

## Done

- One-shot render (`-r`, auto when stdout is not a TTY), `FZF_PREVIEW_COLUMNS` width.
- Layout: headings, paragraphs with wrap, lists (bullet, ordered, task), quotes, rules, bordered code boxes
  with a language label, bordered tables with alignment, inline bold, italic, strike, code and links.
- Highlighting for javascript, typescript, bash, python, rust, json, diff (`pkg/syntax`).
- Interactive viewer: TOC sidebar on the right (collapse, cursor, current heading), sticky ancestor rows,
  status line, help panel, editor round trip, terminal resize.
- Keys: `j/k`, arrows, `Space/b`, `PgDn/PgUp`, `d/u`, `g/G`, `n/N` (headings), `Tab`, `Esc`, `t`,
  `Space`, `Enter`, `?`, `e`, `q`, Ctrl-C.
- CLI: `-h`, `-v`, `--max-lines N` (and `=N`), `FZF_PREVIEW_LINES`, flag before env, viewmd's
  error texts and exit codes (2, 3, 4; the env half of 6).
- viewmd's 24-bit theme and block styles: H1 pill, `## ` headings, `-` and `[✓]` markers, `▌`
  quotes, border colors, VS Code Dark+ code colors, inline code and `<kbd>` pills, image labels,
  navigable links in green, soft breaks kept (7, 8, 14, 15).
- viewmd's wrap rules: 2-column block insets, code lines wrap by character (9), table cells wrap
  with rules between body rows, OpenTUI's prose wrap (break after `-` and `/`, a trailing space
  counts inside padded boxes).
- Untagged code detection, same rules and order as `detect-lang.ts` (10).
- Wrapped TOC rows (19), viewer and TOC scrollbars with OpenTUI's half-cell thumb (25, 26),
  TOC visible rows and width cached (36), `parent/file` status label.

## Deliberate differences

- viewmd bugs not copied: extra blank `▌` rows between quote children, quotes dropped from JSON
  strings in highlighted code, a `.` lost when it wraps alone, and the last line missing after `G`
  on a short file.
- The TOC keeps the cursor (focused) or the current heading in view; viewmd's never scrolls by
  itself. viewmd's TOC thumb is one half cell at any length; bviewmd sizes it.
- Table column alignment (`:--:`, `--:`) is honored; viewmd left-aligns every cell.
- Token colors come from `pkg/syntax`, not tree-sitter: some tokens differ (TypeScript `string`
  is a keyword color, `${}` in template strings is not split out, shell commands are not
  function-colored).

## Outstanding

### Input, CLI and config

| #   | Item        | viewmd behavior                                                                                                                                                 | Size | Blood support                                                                                                                                                                                                                                                                         |
| --- | ----------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Pipe input  | `cat f.md \| viewmd` reads stdin; keys come from `/dev/tty`. Label `<stdin>`.                                                                                   | S    | Verified by spike. `tui.run` reads keys from fd 0 only, so: read stdin to EOF, `std.os.FdAtSys.open("/dev/tty")`, `dup2` it onto fd 0 (own extern service; manifest needs `ffi: Ffi { symbols: ["dup2", "close"] }`). Keys, help and quit work; the terminal mode is restored on exit |
| 5   | Config file | TOML at `$VIEWMD_CONFIG`, `$XDG_CONFIG_HOME/viewmd/config.toml`, `~/.config/viewmd/config.toml`; keys `width` (min 20) and `max-lines`; bad keys warn on stderr | S    | `pkg/toml` (TOML 1.1 parser)                                                                                                                                                                                                                                                          |
| 6   | Precedence  | CLI flag > env var > config > default (flag > env done; config half waits on 5)                                                                                 | S    | Yes                                                                                                                                                                                                                                                                                   |

### Rendering

| #   | Item                | viewmd behavior                                                                                                              | Size | Blood support                                                                                                                  |
| --- | ------------------- | ---------------------------------------------------------------------------------------------------------------------------- | ---- | ------------------------------------------------------------------------------------------------------------------------------ |
| 11  | Missing lexers      | go, yaml, toml, html, css, zig, markdown show plain (`test/lang-parsers.md`)                                                 | M-L  | `pkg/syntax` has none; write line lexers, or `pkg/tree_sitter` (needs `.bstb` tables Blood has no tool to build)               |
| 12  | HTML blocks         | `html.ts` converts HTML to markdown; `<br>`, `<kbd>`, `<img>`, inline tags; strips the rest                                  | M    | Hand-rolled                                                                                                                    |
| 13  | `<details>`         | Rendered open, `▾ summary` row, body as markdown                                                                             | M    | Hand-rolled                                                                                                                    |
| 16  | Frontmatter         | YAML frontmatter shown as a key/value table                                                                                  | S-M  | `pkg/yaml` (YAML 1.2.2 parser)                                                                                                 |
| 17a | Mermaid flowcharts  | `graph` / `flowchart` fences drawn as ASCII, colored by node, fit to width                                                   | L    | `pkg/mermaid` parses and lays out flowcharts (Sugiyama) into a `Scene`, but exports SVG only; needs a Scene-to-cell rasterizer |
| 17b | Other mermaid types | `sequenceDiagram`, `stateDiagram-v2`, `classDiagram`, `erDiagram`, `gantt`, `pie`, `xychart-beta` (all in `test/mermaid.md`) | XL   | None; `pkg/mermaid` covers flowcharts only                                                                                     |
| 18  | Graphviz            | `dot` / `digraph` fences converted to mermaid (`dot-to-mermaid.ts`)                                                          | M    | Depends on 17a                                                                                                                 |

### Search

| #   | Item                 | viewmd behavior                                                      | Size | Blood support                            |
| --- | -------------------- | -------------------------------------------------------------------- | ---- | ---------------------------------------- |
| 20  | Search bar           | `/` opens it; incremental while typing; Enter commits; Esc clears    | M    | `pkg/tui` input widget exists            |
| 21  | Match highlight      | All matches yellow, current orange, inside code, tables and headings | M    | Needs a text projection of laid-out rows |
| 22  | `n/N` on matches     | Next/prev match when a search is active, scroll to it                | S    | Yes                                      |
| 23  | Counter and miss bar | `k/N` counter; red bar on no match                                   | S    | Yes                                      |
| 24  | Scrollbar marks      | Match rows painted on the scrollbar track                            | S    | Yes                                      |

### Scroll and layout chrome

| #   | Item           | viewmd behavior                                         | Size | Blood support    |
| --- | -------------- | ------------------------------------------------------- | ---- | ---------------- |
| 27  | Sidebar resize | Drag the seam to set content width; double-click resets | M    | Needs mouse (28) |

### Mouse

| #   | Item           | viewmd behavior                                                                                                       | Size | Blood support                                  |
| --- | -------------- | --------------------------------------------------------------------------------------------------------------------- | ---- | ---------------------------------------------- |
| 28  | Mouse mode     | `m` toggles mouse scroll vs text select; wheel scrolls viewer and TOC                                                 | M    | `pkg/tui` has mouse events and `on_click`      |
| 29  | Clicks         | TOC row jumps, TOC marker toggles, sticky row jumps, image and link open                                              | M    | Yes                                            |
| 30  | Copy on select | Drag selects; release copies via `pbcopy`/`wl-copy`/`xclip`/`xsel`/`clip.exe`, else OSC 52; selection color `#d670d6` | L    | Process spawn yes; selection model hand-rolled |

### Links and navigation

| #   | Item             | viewmd behavior                                                                  | Size | Blood support                         |
| --- | ---------------- | -------------------------------------------------------------------------------- | ---- | ------------------------------------- |
| 31  | Anchor links     | `#heading` link jumps in the document                                            | S    | Needs heading ids (GitHub slug rules) |
| 32  | Local doc links  | Relative `.md` link opens in place (link click needs 29)                         | M    | Yes                                   |
| 33  | Back stack       | `Backspace` returns with scroll and current heading restored                     | M    | Yes                                   |
| 34  | Breadcrumb trail | Row atop the overlay: origin first, current doc last, clickable crumbs, ellipsis | M    | Yes                                   |

### Editor

| #   | Item          | viewmd behavior                                                                                                                             | Size | Blood support                |
| --- | ------------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ---- | ---------------------------- |
| 35  | Line position | `{line}` and per-editor syntax (VS Code `-g f:N`, JetBrains `--line`, Sublime/Helix `f:N`, TextMate `-l`, else `+N`) at the current heading | S-M  | Needs row-to-source-line map |

## Not planned

- viewmd's 2,000-row cap in render mode (`RENDER_MAX_HEIGHT`): bviewmd prints the whole file, which is better.
- Progressive mount and the swap Cover: workarounds for React mount cost that bviewmd does not have.

## Order

1. Quick wins: done.
2. Daily use: 1, 5, 12, 13, 16.
3. Search: 20-24.
4. Mouse: 28-30, then 27.
5. Links: 31-34, then 35.
6. Highlighting: 11.
7. Diagrams: 17a and 18 (rasterize `pkg/mermaid`'s Scene), then 17b. 17b is the highest risk; do a
   throwaway spike on one type (sequence) first to size it.
