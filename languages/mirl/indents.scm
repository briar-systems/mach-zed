; each container indents its body, and its closing delimiter (@end) returns the
; line to the opener's level, so a bracket that was never indented never dedents
(body "}" @end) @indent
(debug_table "}" @end) @indent
(record_declaration "}" @end) @indent
(union_declaration "}" @end) @indent
(parameter_list ")" @end) @indent
(label_parameters ")" @end) @indent
(operands ")" @end) @indent
(immediates "]" @end) @indent
(decorator_arguments ")" @end) @indent
