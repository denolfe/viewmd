# bviewmd feature parity with viewmd

What bviewmd still lacks, from viewmd's README, `src/app/lib/keys.ts`, `src/app/components/blocks/`,
`src/app/parsers.ts`, `src/app/lib/config.ts` and `src/app/lib/args.ts`. Size: S (hours), M (a day),
L (several days), XL (a project). Blood support: what Blood ships today for the item.

## Done

- One-shot render (`-r`, auto when stdout is not a TTY), `FZF_PREVIEW_COLUMNS` width.
- Layout: headings, paragraphs with wrap, lists (bullet, ordered, task), quotes, rules, bordered code boxes
  with a language label, bordered tables with alignment, inline bold, italic, strike, code and links.
- Highlighting for javascript, typescript, bash, python, rust, json, diff (`pkg/syntax`), and for
  go, yaml, toml, html, css and zig with bviewmd's own line lexers (`lex.blood`), which follow
  each grammar's tree-sitter captures (11). Fence tags resolve as OpenTUI's `infoStringToFiletype`
  does (`yml`, `htm`, `zon`, `src/main.rs`, `.zshrc`). An empty fence draws one blank row, and a
  box fits its `lang` title.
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
- Mouse (27-30): the wheel scrolls the viewer and the TOC a row per tick; clicks on TOC rows,
  TOC markers and overlay rows; drag select with OpenTUI's rules (texts the drag's rectangle
  meets, a focus outside a text clamped to its start or end, list markers, table rules and pipes
  as texts of their own) in `#d670d6`, copied on release through `pbcopy`/`clip.exe`/`wl-copy`/
  `xclip`/`xsel`, else OSC 52, with viewmd's `Copied N chars` status for 2.5 s; sidebar seam drag
  with the hover bar, double press resets; `m` and its help row, a flag that nothing reads, as
  in viewmd.
- Links (31-35): link clicks in paragraphs, list items and table cells (not quotes) on press;
  `#anchor` jumps by viewmd's slug ids, a relative `.md` link opens in place (with an optional
  anchor), a missing file shows `Cannot open …`; `Backspace` and trail crumb clicks return with
  the scroll restored; the trail row atop the overlay folds to `first › … › back › current` when
  too wide. `e` opens the document on screen at the current heading's source line, with viewmd's
  per-editor syntax, quoted command tokens and its `command not found` check.

## Deliberate differences

- viewmd bugs not copied: extra blank `▌` rows between quote children, quotes dropped from JSON
  strings in highlighted code, the last character of a block lost when its last word overflows
  the row by one column, headings lifted from HTML listed at the end of the TOC (bviewmd keeps
  document order), broken TOC rows at narrow widths, and stray `#1e1e1e` spans on help panel rows.
- Plain text after a styled span keeps the terminal's default color; OpenTUI switches it to
  `#ffffff`, so one viewmd paragraph shows two text colors (unreadable on a light theme).
- `G` on a document with no headings leaves the last row at the top; viewmd scrolls it away.
- The search cursor is a painted cell; viewmd uses the terminal cursor.
- A drag selection stays in the content column; viewmd's takes in the TOC and the status line
  once the pointer reaches them. At narrow widths viewmd may add a blank row after a wrapped
  list item (OpenTUI's wrap); bviewmd does not.
- bviewmd lays out in one pass, so it cannot look ahead for a `</details>`. A `<details>` that
  never closes insets the rest of the document (viewmd renders it as plain HTML), and one that
  closes inside its own block renders as plain HTML (viewmd searches later blocks for a closer).
- The TOC keeps the cursor (focused) or the current heading in view; viewmd's never scrolls by
  itself. viewmd's TOC thumb is one half cell at any length; bviewmd sizes it.
- Table column alignment (`:--:`, `--:`) is honored; viewmd left-aligns every cell.
- Token colors come from `pkg/syntax`, not tree-sitter: some tokens differ (TypeScript `string`
  is a keyword color, `${}` in template strings is not split out, shell commands are not
  function-colored).
- Tags viewmd has no grammar for keep `pkg/syntax`'s colors: `c`, `cpp`, `h`, `sql`, `blood`,
  `py3`, `python3`, `console`, `fish`, `jsonc`, `json5`. viewmd shows them plain.
- A `markdown` fence shows its source plain. viewmd hides some of its markers (`# `, `**`, link
  brackets, `~~~` fence lines) and colors fenced code inside it, so the box is not the source.
- A tab-indented code line is as wide as it is drawn (a tab is two columns). viewmd sizes the box
  with a tab as one column, so its widest tab-indented lines wrap their last characters.
- In an `html` fence, a bare `<` in text is text. tree-sitter-html reads `a < b` as a tag.

## Outstanding

### Rendering

| #   | Item                | viewmd behavior                                                                                                              | Size | Blood support                                                                                                                  |
| --- | ------------------- | ---------------------------------------------------------------------------------------------------------------------------- | ---- | ------------------------------------------------------------------------------------------------------------------------------ |
| 17a | Mermaid flowcharts  | `graph` / `flowchart` fences drawn as ASCII, colored by node, fit to width                                                   | L    | `pkg/mermaid` parses and lays out flowcharts (Sugiyama) into a `Scene`, but exports SVG only; needs a Scene-to-cell rasterizer |
| 17b | Other mermaid types | `sequenceDiagram`, `stateDiagram-v2`, `classDiagram`, `erDiagram`, `gantt`, `pie`, `xychart-beta` (all in `test/mermaid.md`) | XL   | None; `pkg/mermaid` covers flowcharts only                                                                                     |
| 18  | Graphviz            | `dot` / `digraph` fences converted to mermaid (`dot-to-mermaid.ts`)                                                          | M    | Depends on 17a                                                                                                                 |

### Mouse

| #   | Item               | viewmd behavior                                                                     | Size | Blood support                                          |
| --- | ------------------ | ----------------------------------------------------------------------------------- | ---- | ------------------------------------------------------ |
| 37  | Select auto-scroll | A drag held within 3 rows of the viewport edge scrolls at 6, 36 or 72 rows a second | S    | `tick_ms` redraws; scroll from `draw` while `dragging` |

### Links

| #   | Item                  | viewmd behavior                                                | Size | Blood support                                                    |
| --- | --------------------- | -------------------------------------------------------------- | ---- | ---------------------------------------------------------------- |
| 38  | External link targets | External links carry an OSC 8 hyperlink (cmd-click opens them) | S-M  | `pkg/tui` cells have no hyperlink; needs a span attribute in tui |

## Not planned

- viewmd's 2,000-row cap in render mode (`RENDER_MAX_HEIGHT`): bviewmd prints the whole file, which is better.
- Progressive mount and the swap Cover: workarounds for React mount cost that bviewmd does not have.

## Order

1. Quick wins: done.
2. Daily use: done.
3. Search: done.
4. Mouse: done (37 left).
5. Links: done (38 left).
6. Highlighting: done.
7. Diagrams: 17a and 18 (rasterize `pkg/mermaid`'s Scene), then 17b. 17b is the highest risk; do a
   throwaway spike on one type (sequence) first to size it.
