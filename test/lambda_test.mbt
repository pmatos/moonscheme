// Phase 4 tests for lambda, define, and function application

test "lambda - simple" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(lambda (x) x)", env) {
    Ok(val) => assert_eq(val.to_string(), "#<procedure>")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "lambda - multiple params" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(lambda (x y z) x)", env) {
    Ok(val) => assert_eq(val.to_string(), "#<procedure>")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "function application - identity" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("((lambda (x) x) 42)", env) {
    Ok(val) => assert_eq(val.to_string(), "42")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "function application - multiple args" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("((lambda (x y) x) 1 2)", env) {
    Ok(val) => assert_eq(val.to_string(), "1")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("((lambda (x y) y) 1 2)", env) {
    Ok(val) => assert_eq(val.to_string(), "2")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "define - simple" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(define x 42)", env) {
    Ok(_) => ()
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("x", env) {
    Ok(val) => assert_eq(val.to_string(), "42")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "define - lambda" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(define identity (lambda (x) x))", env) {
    Ok(_) => ()
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(identity 42)", env) {
    Ok(val) => assert_eq(val.to_string(), "42")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "closure - captures environment" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(define x 10)", env) {
    Ok(_) => ()
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(define f (lambda (y) x))", env) {
    Ok(_) => ()
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(f 5)", env) {
    Ok(val) => assert_eq(val.to_string(), "10")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "nested lambda" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("((lambda (x) ((lambda (y) x) 2)) 1)", env) {
    Ok(val) => assert_eq(val.to_string(), "1")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "arity error - too many args" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("((lambda (x) x) 1 2)", env) {
    Ok(_) => fail("Expected arity error")
    Err(e) => assert_eq(e.to_string(), "Arity error: Too many arguments")
  }
}

test "arity error - too few args" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("((lambda (x y) x) 1)", env) {
    Ok(_) => fail("Expected arity error")
    Err(e) => assert_eq(e.to_string(), "Arity error: Too few arguments")
  }
}
