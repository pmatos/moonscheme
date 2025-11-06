;; Phase 4 lambda and define tests - for Guile oracle validation

;; Lambda creation
(lambda (x) x)
(lambda (x y) x)

;; Function application
((lambda (x) x) 42)
((lambda (x y) x) 1 2)
((lambda (x y) y) 1 2)

;; Define
(define x 10)
x
(define y 20)
y

;; Define lambda
(define identity (lambda (x) x))
(identity 5)

;; Closures
(define a 100)
(define f (lambda (b) a))
(f 50)

;; Nested lambda
((lambda (x) ((lambda (y) x) 2)) 1)
