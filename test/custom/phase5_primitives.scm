;; Phase 5 primitives tests - for Guile oracle validation

;; Arithmetic
(+ 1 2 3)
(- 10 3 2)
(* 2 3 4)
(/ 20 2)

;; Comparisons
(= 5 5)
(= 5 6)
(< 3 5)
(< 5 3)
(> 5 3)
(<= 3 3)
(>= 5 5)

;; List operations
(cons 1 2)
(car (cons 1 2))
(cdr (cons 1 2))
(list 1 2 3)

;; Predicates
(null? '())
(null? (cons 1 2))
(pair? (cons 1 2))
(pair? 5)
(not #f)
(not #t)
(number? 42)
(boolean? #t)
(string? "hello")
(symbol? 'foo)

;; Begin
(begin 1 2 3)
(begin (define x 10) x)

;; Recursive factorial
(define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1))))))
(fact 5)
