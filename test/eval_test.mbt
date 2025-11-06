// Phase 3 tests for eval.mbt

test "eval self-evaluating - boolean" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("#t", env) {
    Ok(val) => assert_eq(val.to_string(), "#t")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("#f", env) {
    Ok(val) => assert_eq(val.to_string(), "#f")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval self-evaluating - number" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("42", env) {
    Ok(val) => assert_eq(val.to_string(), "42")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("3.14", env) {
    Ok(val) => assert_eq(val.to_string(), "3.14")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval self-evaluating - string" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("\"hello\"", env) {
    Ok(val) => assert_eq(val.to_string(), "\"hello\"")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval self-evaluating - character" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("#\\a", env) {
    Ok(val) => assert_eq(val.to_string(), "#\\a")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval quote" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(quote foo)", env) {
    Ok(val) => assert_eq(val.to_string(), "foo")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("(quote (1 2 3))", env) {
    Ok(val) => assert_eq(val.to_string(), "(1 2 3)")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval quote sugar" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("'foo", env) {
    Ok(val) => assert_eq(val.to_string(), "foo")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
  match @moonscheme.eval_string("'(1 2 3)", env) {
    Ok(val) => assert_eq(val.to_string(), "(1 2 3)")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval if - true branch" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(if #t 1 2)", env) {
    Ok(val) => assert_eq(val.to_string(), "1")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval if - false branch" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(if #f 1 2)", env) {
    Ok(val) => assert_eq(val.to_string(), "2")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval if - without else, true" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(if #t 42)", env) {
    Ok(val) => assert_eq(val.to_string(), "42")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval if - without else, false" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(if #f 42)", env) {
    Ok(val) => assert_eq(val.to_string(), "()")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval if - nested" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("(if #t (if #f 1 2) 3)", env) {
    Ok(val) => assert_eq(val.to_string(), "2")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval variable lookup - bound" {
  let env = @moonscheme.Env::new()
  env.bind("x", @moonscheme.Number(@moonscheme.Integer(42)))
  match @moonscheme.eval_string("x", env) {
    Ok(val) => assert_eq(val.to_string(), "42")
    Err(e) => fail("Unexpected error: " + e.to_string())
  }
}

test "eval variable lookup - unbound" {
  let env = @moonscheme.Env::new()
  match @moonscheme.eval_string("x", env) {
    Ok(_) => fail("Expected unbound variable error")
    Err(e) => assert_eq(e.to_string(), "Unbound variable: x")
  }
}
