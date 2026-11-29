(function_declaration
  (modifiers)? @context
  "fun" @context
  name: (identifier) @name) @item

(record_declaration
  (modifiers)? @context
  "rec" @context
  name: (identifier) @name) @item

(union_declaration
  (modifiers)? @context
  "uni" @context
  name: (identifier) @name) @item

(tag_declaration
  (modifiers)? @context
  "tag" @context
  name: (identifier) @name) @item

(tag_case
  name: (identifier) @name) @item

(type_alias_declaration
  (modifiers)? @context
  "def" @context
  name: (identifier) @name) @item

; module-level bindings only, a $if arm's included, never a function's locals
(source_file
  (value_declaration
    (modifiers)? @context
    "val" @context
    name: (identifier) @name) @item)

(declaration_block
  (value_declaration
    (modifiers)? @context
    "val" @context
    name: (identifier) @name) @item)

(source_file
  (variable_declaration
    (modifiers)? @context
    "var" @context
    name: (identifier) @name) @item)

(declaration_block
  (variable_declaration
    (modifiers)? @context
    "var" @context
    name: (identifier) @name) @item)

(test_declaration
  (modifiers)? @context
  "test" @context
  name: (identifier) @name) @item

(forward_declaration
  "fwd" @context
  path: (module_path) @name) @item
