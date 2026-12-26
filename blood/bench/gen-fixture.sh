#!/bin/sh
# Writes a deterministic markdown file of about 10k lines to $1 (no mermaid: bviewmd has no diagrams).
set -eu
out=$1
: > "$out"
i=1
while [ "$i" -le 300 ]; do
  cat >> "$out" <<EOF
# Section $i

Paragraph $i with **bold**, *italic*, \`inline code\` and a [link](https://example.com/$i).
It wraps across more than one line when the terminal is narrow, so the renderer has to
measure and break it the same way each time the file is opened.

## Subsection $i.1

- First item for section $i
- Second item with \`code\`
  - Nested item
- Third item

1. Ordered one
2. Ordered two

\`\`\`ts
export function section$i(input: number): number {
  const doubled = input * 2
  return doubled + $i
}
\`\`\`

### Table $i

| Name | Value | Note |
| ---- | ----: | ---- |
| alpha | $i | first row |
| beta | $((i * 2)) | second row |

> A quote in section $i.

---

EOF
  i=$((i + 1))
done
