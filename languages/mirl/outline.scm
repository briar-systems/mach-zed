(function_declaration
  ["pub" "ext"]? @context
  "fun" @context
  name: (_) @name) @item

(record_declaration
  "rec" @context
  name: (identifier) @name) @item

(union_declaration
  "uni" @context
  name: (identifier) @name) @item

(global_declaration
  ["pub" "ext"]? @context
  ["val" "var"] @context
  name: (_) @name) @item

(debug_table
  "debug" @name) @item

; a function's blocks, under it
(label
  name: (identifier) @name) @item
