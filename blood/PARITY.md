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
  error texts and exit codes (2, 3, 4).
- viewmd's 24-bit theme and block styles: H1 pill, `## ` headings, `-` and `[✓]` markers, `▌`
  quotes, border colors, VS Code Dark+ code colors, inline code and `<kbd>` pills, image labels,
  navigable links in green, soft breaks kept (7, 8, 14, 15).
- viewmd's wrap rules: 2-column block insets, code lines wrap by character (9), table cells wrap
  with rules between body rows, OpenTUI's prose wrap (break after `-` and `/`, a trailing space
  counts inside padded boxes).
- Untagged code detection, same rules and order as `detect-lang.ts` (10).
- Wrapped TOC rows (19), viewer and TOC scrollbars with OpenTUI's half-cell thumb (25, 26),
  TOC visible rows and width cached (36), `parent/file` status label.
- Pipe input with keys from `/dev/tty` (1); `e` on piped input shows viewmd's notice.
- Config file at viewmd's three paths via `pkg/toml`, with its warnings; full precedence for
  `max-lines` (flag, env, config) and the config `width` (5, 6).
- HTML blocks as `html.ts` handles them (12): muted text with links and image labels, block tags
  as line breaks, `<script>`/`<style>`/comments removed, heading and list HTML re-read as
  markdown (TOC included), image-only blocks as image rows. Inline `<br>` is dropped, as in viewmd.
- `<details>` open with a `▾ summary` row and an inset body (13).
- Frontmatter key/value table with viewmd's line parser, not a YAML parser (16).
- Search (20-24): `/` with live matches, Enter commits and jumps with viewmd's context rows, `n`/`N`
  wrap, Esc clears; yellow and orange highlights in prose, code, table cells, headings and list
  markers; `k of N` counter and red miss bar; scrollbar ticks (`─`, `═` for several).
- OpenTUI's prose wrap: a row may end after `- / \ . , ; : ! ? ( ) [ ] { }`, inside a word too; a
  word that fills the row may carry its space onto the next one; inline code breaks like prose,
  table cells keep it whole and split it row by row with caps; a wrapped H1 pads its text once.
- viewmd's scroll height (last block's bottom margin, tail as long as the viewport less the
  overlay), page and half page by the terminal height, and no current heading above the first
  one when a frontmatter table leads (`N` from the first heading returns to it).

## Deliberate differences

- viewmd bugs not copied: extra blank `▌` rows between quote children, quotes dropped from JSON
  strings in highlighted code, the last character of a block lost when its last word overflows
  the row by one column, headings lifted from HTML listed at the end of the TOC (bviewmd keeps
  document order), and broken TOC rows at narrow widths.
- Plain text after a styled span keeps the terminal's default color; OpenTUI switches it to
  `#ffffff`, so one viewmd paragraph shows two text colors (unreadable on a light theme).
- `G` on a document with no headings leaves the last row at the top; viewmd scrolls it away.
- The search cursor is a painted cell; viewmd uses the terminal cursor.
- bviewmd lays out in one pass, so it cannot look ahead for a `</details>`. A `<details>` that
  never closes insets the rest of the document (viewmd renders it as plain HTML), and one that
  closes inside its own block renders as plain HTML (viewmd searches later blocks for a closer).
- The TOC keeps the cursor (focused) or the current heading in view; viewmd's never scrolls by
  itself. viewmd's TOC thumb is one half cell at any length; bviewmd sizes it.
- Table column alignment (`:--:`, `--:`) is honored; viewmd left-aligns every cell.
- Token colors come from `pkg/syntax`, not tree-sitter: some tokens differ (TypeScript `string`
  is a keyword color, `${}` in template strings is not split out, shell commands are not
  function-colored).

## Outstanding

### Rendering

| #   | Item                | viewmd behavior                                                                                                              | Size | Blood support                                                                                                                  |
| --- | ------------------- | ---------------------------------------------------------------------------------------------------------------------------- | ---- | ------------------------------------------------------------------------------------------------------------------------------ |
| 11  | Missing lexers      | go, yaml, toml, html, css, zig, markdown show plain (`test/lang-parsers.md`)                                                 | M-L  | `pkg/syntax` has none; write line lexers, or `pkg/tree_sitter` (needs `.bstb` tables Blood has no tool to build)               |
| 17a | Mermaid flowcharts  | `graph` / `flowchart` fences drawn as ASCII, colored by node, fit to width                                                   | L    | `pkg/mermaid` parses and lays out flowcharts (Sugiyama) into a `Scene`, but exports SVG only; needs a Scene-to-cell rasterizer |
| 17b | Other mermaid types | `sequenceDiagram`, `stateDiagram-v2`, `classDiagram`, `erDiagram`, `gantt`, `pie`, `xychart-beta` (all in `test/mermaid.md`) | XL   | None; `pkg/mermaid` covers flowcharts only                                                                                     |
| 18  | Graphviz            | `dot` / `digraph` fences converted to mermaid (`dot-to-mermaid.ts`)                                                          | M    | Depends on 17a                                                                                                                 |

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
2. Daily use: done.
3. Search: done.
4. Mouse: 28-30, then 27.
5. Links: 31-34, then 35.
6. Highlighting: 11.
7. Diagrams: 17a and 18 (rasterize `pkg/mermaid`'s Scene), then 17b. 17b is the highest risk; do a
   throwaway spike on one type (sequence) first to size it.
