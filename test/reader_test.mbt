// Phase 2 tests for reader.mbt

test "read boolean" {
  let val_true = @moonscheme.read_expr("#t")
  let val_false = @moonscheme.read_expr("#f")
  assert_eq(val_true.to_string(), "#t")
  assert_eq(val_false.to_string(), "#f")
}

test "read number - integer" {
  let num = @moonscheme.read_expr("42")
  assert_eq(num.to_string(), "42")

  let neg = @moonscheme.read_expr("-17")
  assert_eq(neg.to_string(), "-17")
}

test "read number - real" {
  let num = @moonscheme.read_expr("3.14")
  assert_eq(num.to_string(), "3.14")
}

test "read string" {
  let str = @moonscheme.read_expr("\"hello\"")
  assert_eq(str.to_string(), "\"hello\"")

  let empty = @moonscheme.read_expr("\"\"")
  assert_eq(empty.to_string(), "\"\"")
}

test "read character" {
  let ch_a = @moonscheme.read_expr("#\\a")
  assert_eq(ch_a.to_string(), "#\\a")

  let ch_space = @moonscheme.read_expr("#\\space")
  assert_eq(ch_space.to_string(), "#\\space")

  let ch_newline = @moonscheme.read_expr("#\\newline")
  assert_eq(ch_newline.to_string(), "#\\newline")
}

test "read symbol" {
  let sym = @moonscheme.read_expr("foo")
  assert_eq(sym.to_string(), "foo")

  let sym2 = @moonscheme.read_expr("symbol-with-dashes")
  assert_eq(sym2.to_string(), "symbol-with-dashes")
}

test "read quote" {
  let quoted = @moonscheme.read_expr("'foo")
  assert_eq(quoted.to_string(), "(quote foo)")

  let quoted_list = @moonscheme.read_expr("'(1 2 3)")
  assert_eq(quoted_list.to_string(), "(quote (1 2 3))")
}

test "read list" {
  let lst = @moonscheme.read_expr("(1 2 3)")
  assert_eq(lst.to_string(), "(1 2 3)")

  let empty = @moonscheme.read_expr("()")
  assert_eq(empty.to_string(), "()")
}

test "read nested list" {
  let nested = @moonscheme.read_expr("(1 (2 3) 4)")
  assert_eq(nested.to_string(), "(1 (2 3) 4)")
}

test "read improper list" {
  let improper = @moonscheme.read_expr("(1 . 2)")
  assert_eq(improper.to_string(), "(1 . 2)")

  let improper2 = @moonscheme.read_expr("(1 2 . 3)")
  assert_eq(improper2.to_string(), "(1 2 . 3)")
}

test "read multiple expressions" {
  let exprs = @moonscheme.read_all("1 2 3")
  assert_eq(exprs.length(), 3)
  assert_eq(exprs[0].to_string(), "1")
  assert_eq(exprs[1].to_string(), "2")
  assert_eq(exprs[2].to_string(), "3")
}

test "read with comments" {
  let val = @moonscheme.read_expr("; comment\n42")
  assert_eq(val.to_string(), "42")
}
