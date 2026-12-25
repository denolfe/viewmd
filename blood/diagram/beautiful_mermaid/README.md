# beautiful-mermaid, ported to Blood

The files in this folder are a Blood port of the ASCII renderer in
[beautiful-mermaid](https://github.com/lukilabs/beautiful-mermaid) 0.1.3, by Luki Labs. Its flowchart
engine is in turn a TypeScript port of [mermaid-ascii](https://github.com/AlexanderGrooff/mermaid-ascii),
by Alexander Grooff. Both are under the MIT license:

- `LICENSE`: beautiful-mermaid
- `LICENSE-mermaid-ascii`: mermaid-ascii

Both notices must stay with this code and with copies of it.

| File               | Ported from                                                                              | Also from mermaid-ascii |
| ------------------ | ---------------------------------------------------------------------------------------- | ----------------------- |
| `canvas.blood`     | `src/ascii/canvas.ts`                                                                    | yes                     |
| `flow_parse.blood` | `src/parser.ts`, `src/ascii/converter.ts`                                                | yes                     |
| `flow.blood`       | `src/ascii/grid.ts`, `src/ascii/pathfinder.ts`, `src/ascii/edge-routing.ts`, `src/ascii/draw.ts` | yes                     |
| `sequence.blood`   | `src/sequence/parser.ts`, `src/ascii/sequence.ts`                                        | no                      |
| `class.blood`      | `src/class/parser.ts`, `src/ascii/class-diagram.ts`                                      | no                      |
| `er.blood`         | `src/er/parser.ts`, `src/ascii/er-diagram.ts`                                            | no                      |

## Changes from the original

- Line joins use a bitmask of directions, not a table of glyph pairs.
- Wide characters take two cells.
- The parsers accept more syntax and fix several bugs. `blood/PARITY.md` lists them under
  "Deliberate differences".

Code that is not from beautiful-mermaid stays in the parent folder: the DOT parser, the fit to width
and the colors.
