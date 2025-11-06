// eval.mbt - Basic Scheme evaluator

pub fn eval(expr : SchemeValue, env : Env) -> EvalResult {
  match expr {
    // Self-evaluating forms
    Number(_) | Boolean(_) | String(_) | Char(_) | Nil | Closure(_, _, _) | Primitive(_, _) => Ok(expr)

    // Variable lookup
    Symbol(name) => match env.lookup(name) {
      Some(val) => Ok(val)
      None => Err(UnboundVariable(name))
    }

    // Special forms and function application
    Pair(_, _) => eval_application(expr, env)
  }
}

fn eval_application(expr : SchemeValue, env : Env) -> EvalResult {
  let operator = car(expr)
  let operands = cdr(expr)

  match operator {
    Symbol("quote") => eval_quote(operands)
    Symbol("if") => eval_if(operands, env)
    Symbol("lambda") => eval_lambda(operands, env)
    Symbol("define") => eval_define(operands, env)
    Symbol("set!") => eval_set(operands, env)
    Symbol("begin") => eval_begin(operands, env)
    Symbol("let") => eval_let(operands, env)
    Symbol("let*") => eval_let_star(operands, env)
    Symbol("letrec") => eval_letrec(operands, env)
    Symbol("cond") => eval_cond(operands, env)
    Symbol("case") => eval_case(operands, env)
    _ => apply_function(operator, operands, env)
  }
}

fn eval_quote(operands : SchemeValue) -> EvalResult {
  match operands {
    Pair(quoted, Nil) => Ok(quoted)
    Nil => Err(SyntaxError("quote requires exactly one argument"))
    _ => Err(SyntaxError("quote requires exactly one argument"))
  }
}

fn eval_if(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("if requires 2 or 3 arguments"))
  }

  let test_expr = car(operands)
  let rest_args = cdr(operands)

  if is_nil(rest_args) {
    return Err(SyntaxError("if requires 2 or 3 arguments"))
  }

  let conseq_expr = car(rest_args)
  let rest2 = cdr(rest_args)

  match eval(test_expr, env) {
    Ok(Boolean(false)) => {
      if is_nil(rest2) {
        Ok(Nil)
      } else {
        let alt_expr = car(rest2)
        eval(alt_expr, env)
      }
    }
    Ok(_) => eval(conseq_expr, env)
    Err(e) => Err(e)
  }
}

fn eval_lambda(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("lambda requires at least 2 arguments"))
  }

  let params = car(operands)
  let body_list = cdr(operands)

  if is_nil(body_list) {
    return Err(SyntaxError("lambda requires a body"))
  }

  let body = car(body_list)
  Ok(Closure(params, body, env))
}

fn eval_define(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("define requires at least 2 arguments"))
  }

  let name_expr = car(operands)
  let value_list = cdr(operands)

  if is_nil(value_list) {
    return Err(SyntaxError("define requires a value"))
  }

  match name_expr {
    Symbol(name) => {
      let value_expr = car(value_list)
      match eval(value_expr, env) {
        Ok(value) => {
          env.bind(name, value)
          Ok(Nil)
        }
        Err(e) => Err(e)
      }
    }
    _ => Err(SyntaxError("define requires a symbol as first argument"))
  }
}

fn eval_begin(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("begin requires at least one expression"))
  }

  let mut result = Nil
  let mut current = operands

  while not(is_nil(current)) {
    let expr = car(current)
    match eval(expr, env) {
      Ok(val) => {
        result = val
        current = cdr(current)
      }
      Err(e) => return Err(e)
    }
  }

  Ok(result)
}

fn eval_set(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("set! requires 2 arguments"))
  }

  let name_expr = car(operands)
  let value_list = cdr(operands)

  if is_nil(value_list) {
    return Err(SyntaxError("set! requires a value"))
  }

  match name_expr {
    Symbol(name) => {
      let value_expr = car(value_list)
      match eval(value_expr, env) {
        Ok(value) => {
          if env.set(name, value) {
            Ok(Nil)
          } else {
            Err(UnboundVariable(name))
          }
        }
        Err(e) => Err(e)
      }
    }
    _ => Err(SyntaxError("set! requires a symbol as first argument"))
  }
}

fn eval_let(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("let requires bindings and body"))
  }

  let bindings = car(operands)
  let body_list = cdr(operands)

  if is_nil(body_list) {
    return Err(SyntaxError("let requires a body"))
  }

  let new_env = Env::with_parent(env)
  let mut current = bindings

  while not(is_nil(current)) {
    match current {
      Pair(Pair(Symbol(name), Pair(value_expr, Nil)), rest) => {
        match eval(value_expr, env) {
          Ok(value) => {
            new_env.bind(name, value)
            current = rest
          }
          Err(e) => return Err(e)
        }
      }
      Pair(_, _) => return Err(SyntaxError("Invalid let binding"))
      Nil => current = Nil
      _ => return Err(SyntaxError("Invalid let bindings list"))
    }
  }

  eval_begin(body_list, new_env)
}

fn eval_let_star(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("let* requires bindings and body"))
  }

  let bindings = car(operands)
  let body_list = cdr(operands)

  if is_nil(body_list) {
    return Err(SyntaxError("let* requires a body"))
  }

  let new_env = Env::with_parent(env)
  let mut current = bindings

  while not(is_nil(current)) {
    match current {
      Pair(Pair(Symbol(name), Pair(value_expr, Nil)), rest) => {
        match eval(value_expr, new_env) {
          Ok(value) => {
            new_env.bind(name, value)
            current = rest
          }
          Err(e) => return Err(e)
        }
      }
      Pair(_, _) => return Err(SyntaxError("Invalid let* binding"))
      Nil => current = Nil
      _ => return Err(SyntaxError("Invalid let* bindings list"))
    }
  }

  eval_begin(body_list, new_env)
}

fn eval_letrec(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("letrec requires bindings and body"))
  }

  let bindings = car(operands)
  let body_list = cdr(operands)

  if is_nil(body_list) {
    return Err(SyntaxError("letrec requires a body"))
  }

  let new_env = Env::with_parent(env)
  let mut current = bindings

  while not(is_nil(current)) {
    match current {
      Pair(Pair(Symbol(name), Pair(value_expr, Nil)), rest) => {
        match eval(value_expr, new_env) {
          Ok(value) => {
            new_env.bind(name, value)
            current = rest
          }
          Err(e) => return Err(e)
        }
      }
      Pair(_, _) => return Err(SyntaxError("Invalid letrec binding"))
      Nil => current = Nil
      _ => return Err(SyntaxError("Invalid letrec bindings list"))
    }
  }

  eval_begin(body_list, new_env)
}

fn eval_cond(operands : SchemeValue, env : Env) -> EvalResult {
  let mut current = operands

  while not(is_nil(current)) {
    match current {
      Pair(Pair(Symbol("else"), body), _) => {
        return eval_begin(body, env)
      }
      Pair(Pair(condition, body), rest) => {
        match eval(condition, env) {
          Ok(Boolean(false)) => current = rest
          Ok(_) => return eval_begin(body, env)
          Err(e) => return Err(e)
        }
      }
      Pair(_, _) => return Err(SyntaxError("Invalid cond clause"))
      _ => return Ok(Nil)
    }
  }

  Ok(Nil)
}

fn eval_case(operands : SchemeValue, env : Env) -> EvalResult {
  if is_nil(operands) {
    return Err(SyntaxError("case requires a key expression"))
  }

  let key_expr = car(operands)
  let clauses = cdr(operands)

  match eval(key_expr, env) {
    Ok(key_val) => {
      let mut current = clauses

      while not(is_nil(current)) {
        match current {
          Pair(Pair(Symbol("else"), body), _) => {
            return eval_begin(body, env)
          }
          Pair(Pair(datums, body), rest) => {
            if case_member(key_val, datums) {
              return eval_begin(body, env)
            }
            current = rest
          }
          Pair(_, _) => return Err(SyntaxError("Invalid case clause"))
          _ => return Ok(Nil)
        }
      }

      Ok(Nil)
    }
    Err(e) => Err(e)
  }
}

fn case_member(val : SchemeValue, datums : SchemeValue) -> Bool {
  let mut current = datums

  while not(is_nil(current)) {
    match current {
      Pair(datum, rest) => {
        if case_equal(val, datum) {
          return true
        }
        current = rest
      }
      _ => return false
    }
  }

  false
}

fn case_equal(a : SchemeValue, b : SchemeValue) -> Bool {
  match (a, b) {
    (Number(Integer(x)), Number(Integer(y))) => x == y
    (Number(Real(x)), Number(Real(y))) => x == y
    (Boolean(x), Boolean(y)) => x == y
    (Char(x), Char(y)) => x == y
    (String(x), String(y)) => x == y
    (Symbol(x), Symbol(y)) => x == y
    (Nil, Nil) => true
    _ => false
  }
}

fn apply_function(operator : SchemeValue, operands : SchemeValue, env : Env) -> EvalResult {
  match eval(operator, env) {
    Ok(Closure(params, body, closure_env)) => {
      let evaled_args = eval_list(operands, env)
      match evaled_args {
        Ok(args) => {
          let new_env = Env::with_parent(closure_env)
          match bind_params(params, args, new_env) {
            Ok(_) => eval(body, new_env)
            Err(e) => Err(e)
          }
        }
        Err(e) => Err(e)
      }
    }
    Ok(Primitive(_, op)) => {
      let evaled_args = eval_list(operands, env)
      match evaled_args {
        Ok(args) => apply_primitive(op, args)
        Err(e) => Err(e)
      }
    }
    Ok(_) => Err(TypeError("Application of non-procedure"))
    Err(e) => Err(e)
  }
}

fn apply_primitive(op : PrimitiveOp, args : SchemeValue) -> EvalResult {
  match op {
    Add => prim_add(args)
    Sub => prim_sub(args)
    Mul => prim_mul(args)
    Div => prim_div(args)
    NumEq => prim_num_eq(args)
    NumLt => prim_num_lt(args)
    NumGt => prim_num_gt(args)
    NumLe => prim_num_le(args)
    NumGe => prim_num_ge(args)
    Cons => prim_cons(args)
    Car => prim_car(args)
    Cdr => prim_cdr(args)
    List => Ok(args)
    IsNull => prim_is_null(args)
    IsPair => prim_is_pair(args)
    Not => prim_not(args)
    IsNumber => prim_is_number(args)
    IsBoolean => prim_is_boolean(args)
    IsSymbol => prim_is_symbol(args)
    IsString => prim_is_string(args)
    IsChar => prim_is_char(args)
    IsProcedure => prim_is_procedure(args)
  }
}

fn prim_add(args : SchemeValue) -> EvalResult {
  let mut sum_int = 0
  let mut sum_real = 0.0
  let mut has_real = false
  let mut current = args

  while not(is_nil(current)) {
    match current {
      Pair(Number(Integer(n)), rest) => {
        sum_int = sum_int + n
        sum_real = sum_real + n.to_double()
        current = rest
      }
      Pair(Number(Real(r)), rest) => {
        has_real = true
        sum_real = sum_real + r
        current = rest
      }
      Pair(_, _) => return Err(TypeError("+ requires numbers"))
      _ => return Err(TypeError("Invalid argument list"))
    }
  }

  if has_real {
    Ok(Number(Real(sum_real)))
  } else {
    Ok(Number(Integer(sum_int)))
  }
}

fn prim_sub(args : SchemeValue) -> EvalResult {
  if is_nil(args) {
    return Err(ArityError("- requires at least one argument"))
  }

  match args {
    Pair(Number(Integer(first)), rest) => {
      if is_nil(rest) {
        Ok(Number(Integer(-first)))
      } else {
        let mut diff = first
        let mut current = rest
        while not(is_nil(current)) {
          match current {
            Pair(Number(Integer(n)), rest_args) => {
              diff = diff - n
              current = rest_args
            }
            Pair(_, _) => return Err(TypeError("- requires numbers"))
            _ => return Err(TypeError("Invalid argument list"))
          }
        }
        Ok(Number(Integer(diff)))
      }
    }
    Pair(Number(Real(first)), rest) => {
      if is_nil(rest) {
        Ok(Number(Real(-first)))
      } else {
        let mut diff = first
        let mut current = rest
        while not(is_nil(current)) {
          match current {
            Pair(Number(Integer(n)), rest_args) => {
              diff = diff - n.to_double()
              current = rest_args
            }
            Pair(Number(Real(r)), rest_args) => {
              diff = diff - r
              current = rest_args
            }
            Pair(_, _) => return Err(TypeError("- requires numbers"))
            _ => return Err(TypeError("Invalid argument list"))
          }
        }
        Ok(Number(Real(diff)))
      }
    }
    _ => Err(TypeError("- requires numbers"))
  }
}

fn prim_mul(args : SchemeValue) -> EvalResult {
  let mut prod_int = 1
  let mut prod_real = 1.0
  let mut has_real = false
  let mut current = args

  while not(is_nil(current)) {
    match current {
      Pair(Number(Integer(n)), rest) => {
        prod_int = prod_int * n
        prod_real = prod_real * n.to_double()
        current = rest
      }
      Pair(Number(Real(r)), rest) => {
        has_real = true
        prod_real = prod_real * r
        current = rest
      }
      Pair(_, _) => return Err(TypeError("* requires numbers"))
      _ => return Err(TypeError("Invalid argument list"))
    }
  }

  if has_real {
    Ok(Number(Real(prod_real)))
  } else {
    Ok(Number(Integer(prod_int)))
  }
}

fn prim_div(args : SchemeValue) -> EvalResult {
  if is_nil(args) {
    return Err(ArityError("/ requires at least one argument"))
  }

  match args {
    Pair(Number(Integer(first)), rest) => {
      if is_nil(rest) {
        if first == 0 {
          Err(DivisionByZero)
        } else {
          Ok(Number(Real(1.0 / first.to_double())))
        }
      } else {
        let mut quot = first.to_double()
        let mut current = rest
        while not(is_nil(current)) {
          match current {
            Pair(Number(Integer(n)), rest_args) => {
              if n == 0 {
                return Err(DivisionByZero)
              }
              quot = quot / n.to_double()
              current = rest_args
            }
            Pair(Number(Real(r)), rest_args) => {
              if r == 0.0 {
                return Err(DivisionByZero)
              }
              quot = quot / r
              current = rest_args
            }
            Pair(_, _) => return Err(TypeError("/ requires numbers"))
            _ => return Err(TypeError("Invalid argument list"))
          }
        }
        Ok(Number(Real(quot)))
      }
    }
    Pair(Number(Real(first)), rest) => {
      if is_nil(rest) {
        if first == 0.0 {
          Err(DivisionByZero)
        } else {
          Ok(Number(Real(1.0 / first)))
        }
      } else {
        let mut quot = first
        let mut current = rest
        while not(is_nil(current)) {
          match current {
            Pair(Number(Integer(n)), rest_args) => {
              if n == 0 {
                return Err(DivisionByZero)
              }
              quot = quot / n.to_double()
              current = rest_args
            }
            Pair(Number(Real(r)), rest_args) => {
              if r == 0.0 {
                return Err(DivisionByZero)
              }
              quot = quot / r
              current = rest_args
            }
            Pair(_, _) => return Err(TypeError("/ requires numbers"))
            _ => return Err(TypeError("Invalid argument list"))
          }
        }
        Ok(Number(Real(quot)))
      }
    }
    _ => Err(TypeError("/ requires numbers"))
  }
}

fn prim_num_eq(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Number(Integer(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a == b))
    Pair(Number(Real(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a == b))
    Pair(Number(Integer(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a.to_double() == b))
    Pair(Number(Real(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a == b.to_double()))
    Pair(_, Pair(_, Nil)) => Err(TypeError("= requires numbers"))
    _ => Err(ArityError("= requires exactly 2 arguments"))
  }
}

fn prim_num_lt(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Number(Integer(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a < b))
    Pair(Number(Real(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a < b))
    Pair(Number(Integer(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a.to_double() < b))
    Pair(Number(Real(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a < b.to_double()))
    Pair(_, Pair(_, Nil)) => Err(TypeError("< requires numbers"))
    _ => Err(ArityError("< requires exactly 2 arguments"))
  }
}

fn prim_num_gt(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Number(Integer(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a > b))
    Pair(Number(Real(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a > b))
    Pair(Number(Integer(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a.to_double() > b))
    Pair(Number(Real(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a > b.to_double()))
    Pair(_, Pair(_, Nil)) => Err(TypeError("> requires numbers"))
    _ => Err(ArityError("> requires exactly 2 arguments"))
  }
}

fn prim_num_le(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Number(Integer(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a <= b))
    Pair(Number(Real(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a <= b))
    Pair(Number(Integer(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a.to_double() <= b))
    Pair(Number(Real(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a <= b.to_double()))
    Pair(_, Pair(_, Nil)) => Err(TypeError("<= requires numbers"))
    _ => Err(ArityError("<= requires exactly 2 arguments"))
  }
}

fn prim_num_ge(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Number(Integer(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a >= b))
    Pair(Number(Real(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a >= b))
    Pair(Number(Integer(a)), Pair(Number(Real(b)), Nil)) => Ok(Boolean(a.to_double() >= b))
    Pair(Number(Real(a)), Pair(Number(Integer(b)), Nil)) => Ok(Boolean(a >= b.to_double()))
    Pair(_, Pair(_, Nil)) => Err(TypeError(">= requires numbers"))
    _ => Err(ArityError(">= requires exactly 2 arguments"))
  }
}

fn prim_cons(args : SchemeValue) -> EvalResult {
  match args {
    Pair(car_val, Pair(cdr_val, Nil)) => Ok(cons(car_val, cdr_val))
    _ => Err(ArityError("cons requires exactly 2 arguments"))
  }
}

fn prim_car(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Pair(car_val, _), Nil) => Ok(car_val)
    Pair(_, Nil) => Err(TypeError("car requires a pair"))
    _ => Err(ArityError("car requires exactly 1 argument"))
  }
}

fn prim_cdr(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Pair(_, cdr_val), Nil) => Ok(cdr_val)
    Pair(_, Nil) => Err(TypeError("cdr requires a pair"))
    _ => Err(ArityError("cdr requires exactly 1 argument"))
  }
}

fn prim_is_null(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Nil, Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("null? requires exactly 1 argument"))
  }
}

fn prim_is_pair(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Pair(_, _), Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("pair? requires exactly 1 argument"))
  }
}

fn prim_not(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Boolean(false), Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("not requires exactly 1 argument"))
  }
}

fn prim_is_number(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Number(_), Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("number? requires exactly 1 argument"))
  }
}

fn prim_is_boolean(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Boolean(_), Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("boolean? requires exactly 1 argument"))
  }
}

fn prim_is_symbol(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Symbol(_), Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("symbol? requires exactly 1 argument"))
  }
}

fn prim_is_string(args : SchemeValue) -> EvalResult {
  match args {
    Pair(String(_), Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("string? requires exactly 1 argument"))
  }
}

fn prim_is_char(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Char(_), Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("char? requires exactly 1 argument"))
  }
}

fn prim_is_procedure(args : SchemeValue) -> EvalResult {
  match args {
    Pair(Closure(_, _, _), Nil) => Ok(Boolean(true))
    Pair(Primitive(_, _), Nil) => Ok(Boolean(true))
    Pair(_, Nil) => Ok(Boolean(false))
    _ => Err(ArityError("procedure? requires exactly 1 argument"))
  }
}

fn eval_list(exprs : SchemeValue, env : Env) -> EvalResult {
  if is_nil(exprs) {
    return Ok(Nil)
  }

  match exprs {
    Pair(first_expr, rest) => {
      match eval(first_expr, env) {
        Ok(first_val) => {
          match eval_list(rest, env) {
            Ok(rest_val) => Ok(cons(first_val, rest_val))
            Err(e) => Err(e)
          }
        }
        Err(e) => Err(e)
      }
    }
    _ => Err(SyntaxError("Invalid expression list"))
  }
}

fn bind_params(params : SchemeValue, args : SchemeValue, env : Env) -> EvalResult {
  match (params, args) {
    (Nil, Nil) => Ok(Nil)
    (Pair(Symbol(param_name), rest_params), Pair(arg_val, rest_args)) => {
      env.bind(param_name, arg_val)
      bind_params(rest_params, rest_args, env)
    }
    (Nil, _) => Err(ArityError("Too many arguments"))
    (_, Nil) => Err(ArityError("Too few arguments"))
    _ => Err(SyntaxError("Invalid parameter list"))
  }
}

pub fn eval_string(input : String, env : Env) -> EvalResult {
  let expr = read_expr(input)
  eval(expr, env)
}
