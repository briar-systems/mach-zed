; the symbols a listing defines, as `std.memory.raw_fill:`, but not the
; assembler's temporaries (`.Ltmp0`, `Ltmp0`) or numbered labels
((label
  name: (identifier) @name) @item
  (#not-match? @name "^(\\.L|Ltmp)"))

((label
  name: (string) @name) @item)

; a webassembly module's functions, by their `$` name where they have one
((list
  head: (identifier) @context
  .
  (identifier) @name) @item
  (#eq? @context "func")
  (#match? @name "^\\$"))
