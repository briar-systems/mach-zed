; later patterns take precedence over earlier ones on the same node

(comment) @comment

; keywords
[
  "mirl"
  "target"
  "language"
  "debug"
  "pub"
  "ext"
  "rec"
  "uni"
  "val"
  "var"
  "fun"
  "bind"
] @keyword

; the words that qualify a type, an operation or an operand
[
  "packed"
  "align"
  "stride"
  "signed"
  "at"
  "in"
  "holds"
  "under"
  "reads"
  "writes"
  "points"
  "public"
  "secret"
  "out"
  "inout"
  "none"
  "op"
  "spec"
] @keyword

(extension) @keyword

; the debug table's words
[
  "directory"
  "file"
  "loc"
  "site"
  "type"
  "own"
  "outside"
  "structure"
  "union"
  "tagged"
  "enumeration"
  "array"
  "pointer"
  "function"
  "base"
  "discriminant"
  "field"
  "payload"
  "parameter"
  "open"
] @keyword

(debug_base
  encoding: _ @constant)

; literals
(integer) @number
(string) @string
(escape_sequence) @string.escape
(zero_literal) @constant
(unavailable) @constant

(asm_block
  text: (string) @string.special)

; types: the integer, float, pointer, vector and handle heads are not
; keywords, so they are told apart by spelling
((type_identifier) @type
  (#not-match? @type "^([if][0-9]+|bf16|ptr|vec|handle)$"))

((type_identifier) @type.builtin
  (#match? @type.builtin "^([if][0-9]+|bf16|ptr|vec|handle)$"))

(record_declaration
  name: (identifier) @type)

(union_declaration
  name: (identifier) @type)

; a handle's kind, as the target names it: handle[spirv.image, ...]
(generic_type
  (path) @type)

(field_declaration
  name: (identifier) @property)

(secret_type
  marker: "^" @type.qualifier)

(variadic_parameter) @punctuation.special

; module statement fields
(field
  key: (identifier) @property)

; symbols
(function_declaration
  name: (_) @function)

(global_declaration
  name: (_) @variable)

(parameter
  name: (identifier) @variable.parameter)

(address_literal
  symbol: (_) @variable)

; bodies: opcodes by position, labels, values
(result
  name: (identifier) @variable)

(operands
  (identifier) @variable)

(step
  (identifier) @variable)

(binding
  value: (identifier) @variable)

(operation
  opcode: (path) @function.builtin)

(call_operation
  opcode: (path) @function.builtin)

(call_operation
  callee: (path) @function)

(step
  opcode: (path) @function.builtin)

(label
  name: (identifier) @label)

(target
  block: (identifier) @label)

(keyed_immediate
  key: (identifier) @property)

; a keyed value is a row's word, or a type: pointer: ptr
((keyed_immediate
  value: (identifier) @constant)
  (#not-match? @constant "^([if][0-9]+|bf16|ptr|vec|handle)$"))

((keyed_immediate
  value: (identifier) @type.builtin)
  (#match? @type.builtin "^([if][0-9]+|bf16|ptr|vec|handle)$"))

(asm_operand
  name: (identifier) @variable.parameter)

(constraint
  (identifier) @keyword)

; debug entries print by kind and position (f0, l3, s0, t2, v1)
(debug_file
  name: (identifier) @constant)

(debug_location
  name: (identifier) @constant
  file: (identifier) @constant)

(debug_site
  name: (identifier) @constant
  location: (identifier) @constant)

(debug_site
  site: (identifier) @constant)

(debug_type
  name: (identifier) @constant)

(debug_variable
  name: (identifier) @constant
  type: (identifier) @constant
  location: (identifier) @constant)

(debug_member
  type: (identifier) @constant)

(debug_enumeration
  base: (identifier) @constant)

(debug_array
  element: (identifier) @constant)

(debug_function
  (identifier) @constant)

(binding
  variable: (identifier) @constant)

(location
  (identifier) @constant)

(site
  (identifier) @constant)

(holds
  (identifier) @constant)

; operators
"::" @operator
"=" @operator
"+" @operator
"-" @operator
"?" @operator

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

; decorators: the arguments name rows, the punctuation after the broad
; bracket captures so both ends match
(decorator_arguments
  (path) @constant)

(keyed_argument
  key: (identifier) @property)

(call_argument
  name: (path) @function.builtin)

(decorator
  "#[" @punctuation.special
  name: (path) @attribute
  "]" @punctuation.special)
