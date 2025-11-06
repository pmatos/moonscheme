// Phase 6 tests for additional special forms

test "set! modifies existing binding" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(define x 10)", env) {
    Ok(_) => ()
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(set! x 20)", env) {
    Ok(_) => ()
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("x", env) {
    Ok(val) => assert_eq(val.to_string(), "20")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "set! on unbound variable fails" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(set! x 10)", env) {
    Ok(_) => fail("Expected unbound variable error")
    Err(e) => assert_eq(e.to_string(), "Unbound variable: x")
  }
}

test "let basic bindings" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(let ((x 10) (y 20)) (+ x y))", env) {
    Ok(val) => assert_eq(val.to_string(), "30")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "let bindings are parallel" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(define x 5)", env) {
    Ok(_) => ()
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(let ((x 10) (y x)) y)", env) {
    Ok(val) => assert_eq(val.to_string(), "5")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "let* bindings are sequential" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(let* ((x 10) (y x)) y)", env) {
    Ok(val) => assert_eq(val.to_string(), "10")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "letrec for recursive definitions" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(letrec ((fact (lambda (n) (if (= n 0) 1 (* n (fact (- n 1))))))) (fact 5))", env) {
    Ok(val) => assert_eq(val.to_string(), "120")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "cond simple" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(cond ((< 5 3) 1) ((> 5 3) 2))", env) {
    Ok(val) => assert_eq(val.to_string(), "2")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "cond with else" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(cond (#f 1) (#f 2) (else 3))", env) {
    Ok(val) => assert_eq(val.to_string(), "3")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "case simple" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(case 2 ((1) 'one) ((2) 'two) ((3) 'three))", env) {
    Ok(val) => assert_eq(val.to_string(), "two")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "case with multiple values" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(case 3 ((1 2) 'small) ((3 4 5) 'medium) (else 'large))", env) {
    Ok(val) => assert_eq(val.to_string(), "medium")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "case with else" {
  let env = @moonscheme.create_global_env()
  match @moonscheme.eval_string("(case 10 ((1) 'one) ((2) 'two) (else 'other))", env) {
    Ok(val) => assert_eq(val.to_string(), "other")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}
