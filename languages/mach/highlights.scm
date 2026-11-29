; later patterns take precedence over earlier ones on the same node

(comment) @comment

; keywords
[
  "use"
  "fwd"
  "pub"
  "ext"
  "def"
  "rec"
  "uni"
  "tag"
  "val"
  "var"
  "fun"
  "test"
  "if"
  "or"
  "for"
  "ret"
  "brk"
  "cnt"
  "fin"
  "sel"
  "asm"
] @keyword

; literals
(integer_literal) @number
(float_literal) @number
(char_literal) @string
(string_literal) @string
(nil_literal) @constant

; types: the primitive names are not keywords, so they are told apart by
; spelling: u1, the integer and float widths, ptr, and the vector form <u|i|f><width>x<lanes>
((type_identifier) @type
  (#not-match? @type "^(u1|[ui](8|16|32|64|128|256|512)|f(16|32|64)|ptr|[uif](8|16|32|64)x[0-9]+)$"))

((type_identifier) @type.builtin
  (#match? @type.builtin "^(u1|[ui](8|16|32|64|128|256|512)|f(16|32|64)|ptr|[uif](8|16|32|64)x[0-9]+)$"))

(record_declaration
  name: (identifier) @type)

(union_declaration
  name: (identifier) @type)

(tag_declaration
  name: (identifier) @type)

(type_alias_declaration
  name: (identifier) @type)

(type_parameters
  (identifier) @type)

(generic_type
  name: (identifier) @type)

; tag cases: declaration and construction ( Type.case{...} )
(tag_case
  name: (identifier) @variant)

(tag_literal
  case: (identifier) @variant)

; secret qualifier ( ^T )
(secret_type
  marker: "^" @type.qualifier)

; comptime type constructors ( $pointee_of(T), $discriminant_of(T) )
(comptime_type
  "$" @function.builtin
  name: (identifier) @function.builtin)

; functions
(function_declaration
  name: (identifier) @function)

(test_declaration
  name: (identifier) @function)

(parameter
  name: (identifier) @variable.parameter)

; comptime value parameter marker ( fun f($x: T) )
(parameter
  comptime: "$" @keyword)

; comptime variadic pack ( fun f(va: ...) ) and its spread ( g(va...) )
(pack_parameter
  name: (identifier) @variable.parameter)

(pack_parameter
  "..." @punctuation.special)

(variadic_parameter) @punctuation.special

(pack_spread_expression
  "..." @punctuation.special)

; fields and variables
(field_declaration
  name: (identifier) @property)

(field_expression
  field: (identifier) @property)

; case test ( sel place.case )
(sel_expression
  operand: (field_expression
    field: (identifier) @variant))

(initializer_field
  name: (identifier) @property)

(value_declaration
  name: (identifier) @variable)

(variable_declaration
  name: (identifier) @variable)

; modules
(use_declaration
  alias: (identifier) @variable)

(forward_declaration
  alias: (identifier) @variable)

(module_path
  (identifier) @variable)

; a comptime read ( $mach.build.sys, $project.version ), then a comptime call
; ( $size_of(T), $error("..."), $fields(T) ), told apart by position so no
; list of intrinsics is kept here
(comptime_identifier) @variable.special

(call_expression
  function: (comptime_identifier) @function.builtin)

; calls, after the field rule so a method target wins over @property
(call_expression
  function: (identifier) @function)

(call_expression
  function: (field_expression
    field: (identifier) @function.method))

; compile-time control: $if / $or at declaration and statement scope, $each
(comptime_if_declaration
  "$" @keyword
  "if" @keyword)

(comptime_or_declaration_clause
  "$" @keyword
  "or" @keyword)

(comptime_if_statement
  "$" @keyword
  "if" @keyword)

(comptime_or_clause
  "$" @keyword
  "or" @keyword)

(comptime_each_statement
  "$" @keyword
  "each" @keyword
  "in" @keyword)

(comptime_each_statement
  iterator: (identifier) @variable)

; inline assembly: the head is masc's selection, the body raw instructions in its dialect
(asm_head) @label

(asm_body) @embedded

; operators
(binary_expression
  operator: _ @operator)

(unary_expression
  operator: _ @operator)

; value cast ( :: ), bit-reinterpret ( :~ ) and declassification ( :> )
(cast_expression
  operator: _ @operator)

(secret_strip_expression
  operator: _ @operator)

"=" @operator

; pointer sigil ( *T ) and bitwise and
"*" @operator
"&" @operator

; punctuation
"(" @punctuation.bracket
")" @punctuation.bracket
"{" @punctuation.bracket
"}" @punctuation.bracket
"[" @punctuation.bracket
"]" @punctuation.bracket

";" @punctuation.delimiter
":" @punctuation.delimiter
"," @punctuation.delimiter
"." @punctuation.delimiter

; comptime field projection ( v.[f] )
(projection_expression
  "." @punctuation.special
  "[" @punctuation.special
  "]" @punctuation.special)

; decorators #[name(...)], after the bracket captures so both delimiters stay special
(decorator
  "#[" @punctuation.special
  name: (identifier) @attribute
  "]" @punctuation.special)
