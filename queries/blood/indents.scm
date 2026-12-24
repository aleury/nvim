; Blood indent query in nvim-treesitter's format.
; The upstream tree-sitter-blood indents.scm uses Zed/Helix captures (@indent/@outdent),
; which nvim-treesitter ignores. This file overrides it (no `; extends`).

; Any node that holds a bracket pair indents its contents.
(_ "{" "}" @indent.end) @indent.begin
(_ "[" "]" @indent.end) @indent.begin
(_ "(" ")" @indent.end) @indent.begin

; A line that starts with a closing bracket goes back to the opener's level.
[
  "}"
  "]"
  ")"
] @indent.branch

; Half-typed code: still indent after an unclosed opener.
(ERROR
  [
    "{"
    "["
    "("
  ] @indent.begin
  (#set! indent.immediate))

[
  (line_comment)
  (doc_comment)
  (string)
  (block_string)
  (raw_string)
] @indent.ignore
