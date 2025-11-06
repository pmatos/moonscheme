// Phase 5 tests for built-in primitives

test "primitive add" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(+ 1 2 3)", env) {
    Ok(val) => assert_eq(val.to_string(), "6")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive subtract" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(- 10 3 2)", env) {
    Ok(val) => assert_eq(val.to_string(), "5")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive multiply" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(* 2 3 4)", env) {
    Ok(val) => assert_eq(val.to_string(), "24")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive divide" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(/ 20 2)", env) {
    Ok(val) => assert_eq(val.to_string(), "10")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive num eq" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(= 5 5)", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(= 5 6)", env) {
    Ok(val) => assert_eq(val.to_string(), "#f")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive num lt" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(< 3 5)", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive cons" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(cons 1 2)", env) {
    Ok(val) => assert_eq(val.to_string(), "(1 . 2)")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive car" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(car (cons 1 2))", env) {
    Ok(val) => assert_eq(val.to_string(), "1")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive cdr" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(cdr (cons 1 2))", env) {
    Ok(val) => assert_eq(val.to_string(), "2")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive list" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(list 1 2 3)", env) {
    Ok(val) => assert_eq(val.to_string(), "(1 2 3)")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive null?" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(null? '())", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(null? (cons 1 2))", env) {
    Ok(val) => assert_eq(val.to_string(), "#f")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive pair?" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(pair? (cons 1 2))", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(pair? 5)", env) {
    Ok(val) => assert_eq(val.to_string(), "#f")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "primitive not" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(not #f)", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(not #t)", env) {
    Ok(val) => assert_eq(val.to_string(), "#f")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "type predicates" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(number? 42)", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(boolean? #t)", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(string? \"hello\")", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "begin special form" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(begin (define x 10) (define y 20) (+ x y))", env) {
    Ok(val) => assert_eq(val.to_string(), "30")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "recursive factorial" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(define fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1))))))", env) {
    Ok(_) => ()
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(fact 5)", env) {
    Ok(val) => assert_eq(val.to_string(), "120")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}
