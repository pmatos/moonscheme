;; Phase 3 evaluation tests - for Guile oracle validation

;; Self-evaluating forms
#t
#f
42
-17
3.14
"hello"
#\a

;; Quote
(quote foo)
(quote (1 2 3))
'bar
'(4 5 6)

;; If with both branches
(if #t 1 2)
(if #f 1 2)
(if 0 1 2)
(if "hello" 1 2)

;; If without else
(if #t 42)
(if #f 42)

;; Nested if
(if #t (if #f 1 2) 3)
(if #f 1 (if #t 2 3))
