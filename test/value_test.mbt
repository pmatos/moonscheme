// Phase 1 tests for value.mbt

test "nil" {
  let nil_val = @moonscheme.Nil
  assert_true(@moonscheme.is_nil(nil_val))
  assert_false(@moonscheme.is_pair(nil_val))
  assert_true(@moonscheme.is_list(nil_val))
  assert_eq(nil_val.to_string(), "()")
}

test "boolean" {
  let true_val = @moonscheme.Boolean(true)
  let false_val = @moonscheme.Boolean(false)
  assert_true(@moonscheme.is_boolean(true_val))
  assert_true(@moonscheme.is_boolean(false_val))
  assert_eq(true_val.to_string(), "#t")
  assert_eq(false_val.to_string(), "#f")
}

test "number - integer" {
  let num = @moonscheme.Number(@moonscheme.Integer(42))
  assert_true(@moonscheme.is_number(num))
  assert_false(@moonscheme.is_boolean(num))
  assert_eq(num.to_string(), "42")
}

test "number - real" {
  let num = @moonscheme.Number(@moonscheme.Real(3.14))
  assert_true(@moonscheme.is_number(num))
  assert_eq(num.to_string(), "3.14")
}

test "char" {
  let ch_a = @moonscheme.Char('a')
  let ch_space = @moonscheme.Char(' ')
  let ch_newline = @moonscheme.Char('\n')
  assert_true(@moonscheme.is_char(ch_a))
  assert_eq(ch_a.to_string(), "#\\a")
  assert_eq(ch_space.to_string(), "#\\space")
  assert_eq(ch_newline.to_string(), "#\\newline")
}

test "string" {
  let str = @moonscheme.String("hello")
  assert_true(@moonscheme.is_string(str))
  assert_eq(str.to_string(), "\"hello\"")
}

test "symbol" {
  let sym = @moonscheme.Symbol("foo")
  assert_true(@moonscheme.is_symbol(sym))
  assert_eq(sym.to_string(), "foo")
}

test "cons" {
  let pair = @moonscheme.cons(
    @moonscheme.Number(@moonscheme.Integer(1)),
    @moonscheme.Number(@moonscheme.Integer(2))
  )
  assert_true(@moonscheme.is_pair(pair))
  assert_false(@moonscheme.is_list(pair))
  assert_eq(pair.to_string(), "(1 . 2)")
}

test "car and cdr" {
  let pair = @moonscheme.cons(
    @moonscheme.Number(@moonscheme.Integer(1)),
    @moonscheme.Number(@moonscheme.Integer(2))
  )
  let car_val = @moonscheme.car(pair)
  let cdr_val = @moonscheme.cdr(pair)
  assert_eq(car_val.to_string(), "1")
  assert_eq(cdr_val.to_string(), "2")
}

test "list construction" {
  let lst = @moonscheme.list([
    @moonscheme.Number(@moonscheme.Integer(1)),
    @moonscheme.Number(@moonscheme.Integer(2)),
    @moonscheme.Number(@moonscheme.Integer(3))
  ])
  assert_true(@moonscheme.is_list(lst))
  assert_true(@moonscheme.is_pair(lst))
  assert_eq(lst.to_string(), "(1 2 3)")
}

test "list length" {
  let lst = @moonscheme.list([
    @moonscheme.Number(@moonscheme.Integer(1)),
    @moonscheme.Number(@moonscheme.Integer(2)),
    @moonscheme.Number(@moonscheme.Integer(3))
  ])
  assert_eq(@moonscheme.length(lst), 3)
  assert_eq(@moonscheme.length(@moonscheme.Nil), 0)
}

test "nested list" {
  let inner = @moonscheme.list([
    @moonscheme.Number(@moonscheme.Integer(2)),
    @moonscheme.Number(@moonscheme.Integer(3))
  ])
  let outer = @moonscheme.list([
    @moonscheme.Number(@moonscheme.Integer(1)),
    inner
  ])
  assert_eq(outer.to_string(), "(1 (2 3))")
}

test "improper list" {
  let lst = @moonscheme.cons(
    @moonscheme.Number(@moonscheme.Integer(1)),
    @moonscheme.cons(
      @moonscheme.Number(@moonscheme.Integer(2)),
      @moonscheme.Number(@moonscheme.Integer(3))
    )
  )
  assert_false(@moonscheme.is_list(lst))
  assert_eq(lst.to_string(), "(1 2 . 3)")
}
