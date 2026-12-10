; a webassembly list indents its body, and its closing parenthesis (@end)
; returns the line to the opener's level
(list ")" @end) @indent
