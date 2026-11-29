; each container indents its body, and its closing delimiter (@end) returns the
; line to the opener's level, so a bracket that was never indented never dedents
(block "}" @end) @indent
(declaration_block "}" @end) @indent
(field_declaration_list "}" @end) @indent
(tag_case_list "}" @end) @indent
(initializer_list "}" @end) @indent
(asm_statement "}" @end) @indent
(parameter_list ")" @end) @indent
(argument_list ")" @end) @indent
(parenthesized_expression ")" @end) @indent
(decorator ")" @end) @indent
(type_parameters "]" @end) @indent
(type_arguments "]" @end) @indent
(index_expression "]" @end) @indent
