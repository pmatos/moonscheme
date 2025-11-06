; Phase 1: Basic data structures and operations
; Test literals and basic types

; Booleans
#t
#f

; Numbers
42
-17
3.14
-2.718

; Strings
"hello"
"world"
""
"string with spaces"

; Characters
#\a
#\b
#\space
#\newline

; Symbols (quoted)
'symbol
'another-symbol
'symbol-with-123

; Empty list
'()

; Pairs
(cons 1 2)
(car (cons 1 2))
(cdr (cons 1 2))

; Lists
(list 1 2 3)
(cons 1 (cons 2 (cons 3 '())))
'(1 2 3)

; List operations
(car (list 1 2 3))
(cdr (list 1 2 3))
(car (cdr (list 1 2 3)))

; Type predicates
(boolean? #t)
(boolean? 42)
(number? 42)
(number? #t)
(pair? (cons 1 2))
(pair? '())
(null? '())
(null? (cons 1 2))
(list? '())
(list? (list 1 2 3))
(list? (cons 1 2))
