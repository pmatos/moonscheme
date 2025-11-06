// value.mbt - Core Scheme value types

pub(all) enum SchemeNumber {
  Integer(Int)
  Real(Double)
}

pub struct Env {
  bindings : @hashmap.HashMap[String, SchemeValue]
  parent : Env?
}

pub(all) enum PrimitiveOp {
  Add
  Sub
  Mul
  Div
  NumEq
  NumLt
  NumGt
  NumLe
  NumGe
  Cons
  Car
  Cdr
  List
  IsNull
  IsPair
  Not
  IsNumber
  IsBoolean
  IsSymbol
  IsString
  IsChar
  IsProcedure
}

pub(all) enum SchemeValue {
  Nil
  Boolean(Bool)
  Number(SchemeNumber)
  Char(Char)
  String(String)
  Symbol(String)
  Pair(SchemeValue, SchemeValue)
  Closure(SchemeValue, SchemeValue, Env)
  Primitive(String, PrimitiveOp)
}

pub fn SchemeValue::to_string(self : SchemeValue) -> String {
  match self {
    Nil => "()"
    Boolean(true) => "#t"
    Boolean(false) => "#f"
    Number(Integer(n)) => n.to_string()
    Number(Real(r)) => r.to_string()
    Char(c) => {
      match c {
        '\n' => "#\\newline"
        ' ' => "#\\space"
        '\t' => "#\\tab"
        '\r' => "#\\return"
        _ => "#\\" + c.to_string()
      }
    }
    String(s) => "\"" + s + "\""
    Symbol(s) => s
    Pair(car, cdr) => {
      let mut result = "("
      result = result + car.to_string()
      let mut current = cdr
      let mut done = false
      while not(done) {
        match current {
          Nil => {
            result = result + ")"
            done = true
          }
          Pair(a, rest) => {
            result = result + " " + a.to_string()
            current = rest
          }
          _ => {
            result = result + " . " + current.to_string() + ")"
            done = true
          }
        }
      }
      result
    }
    Closure(_, _, _) => "#<procedure>"
    Primitive(name, _) => "#<primitive:" + name + ">"
  }
}

pub fn is_nil(v : SchemeValue) -> Bool {
  match v {
    Nil => true
    _ => false
  }
}

pub fn is_boolean(v : SchemeValue) -> Bool {
  match v {
    Boolean(_) => true
    _ => false
  }
}

pub fn is_number(v : SchemeValue) -> Bool {
  match v {
    Number(_) => true
    _ => false
  }
}

pub fn is_char(v : SchemeValue) -> Bool {
  match v {
    Char(_) => true
    _ => false
  }
}

pub fn is_string(v : SchemeValue) -> Bool {
  match v {
    String(_) => true
    _ => false
  }
}

pub fn is_symbol(v : SchemeValue) -> Bool {
  match v {
    Symbol(_) => true
    _ => false
  }
}

pub fn is_pair(v : SchemeValue) -> Bool {
  match v {
    Pair(_, _) => true
    _ => false
  }
}

pub fn is_list(v : SchemeValue) -> Bool {
  match v {
    Nil => true
    Pair(_, cdr) => is_list(cdr)
    _ => false
  }
}

pub fn cons(car : SchemeValue, cdr : SchemeValue) -> SchemeValue {
  Pair(car, cdr)
}

pub fn car(pair : SchemeValue) -> SchemeValue {
  match pair {
    Pair(a, _) => a
    _ => panic()
  }
}

pub fn cdr(pair : SchemeValue) -> SchemeValue {
  match pair {
    Pair(_, d) => d
    _ => panic()
  }
}

pub fn list(values : Array[SchemeValue]) -> SchemeValue {
  let mut result = Nil
  let len = values.length()
  for i = len - 1; i >= 0; i = i - 1 {
    result = cons(values[i], result)
  }
  result
}

pub fn length(lst : SchemeValue) -> Int {
  let mut count = 0
  let mut current = lst
  let mut done = false
  while not(done) {
    match current {
      Nil => done = true
      Pair(_, rest) => {
        count = count + 1
        current = rest
      }
      _ => panic()
    }
  }
  count
}

pub fn Env::new() -> Env {
  { bindings: @hashmap.new(), parent: None }
}

pub fn Env::with_parent(parent : Env) -> Env {
  { bindings: @hashmap.new(), parent: Some(parent) }
}

pub fn Env::bind(self : Env, name : String, value : SchemeValue) -> Unit {
  self.bindings.set(name, value)
}

pub fn Env::lookup(self : Env, name : String) -> SchemeValue? {
  match self.bindings.get(name) {
    Some(val) => Some(val)
    None => match self.parent {
      Some(p) => p.lookup(name)
      None => None
    }
  }
}

pub fn Env::set(self : Env, name : String, value : SchemeValue) -> Bool {
  match self.bindings.get(name) {
    Some(_) => {
      self.bindings.set(name, value)
      true
    }
    None => match self.parent {
      Some(p) => p.set(name, value)
      None => false
    }
  }
}

pub fn create_global_env() -> Env {
  let env = Env::new()

  env.bind("+", Primitive("+", Add))
  env.bind("-", Primitive("-", Sub))
  env.bind("*", Primitive("*", Mul))
  env.bind("/", Primitive("/", Div))
  env.bind("=", Primitive("=", NumEq))
  env.bind("<", Primitive("<", NumLt))
  env.bind(">", Primitive(">", NumGt))
  env.bind("<=", Primitive("<=", NumLe))
  env.bind(">=", Primitive(">=", NumGe))
  env.bind("cons", Primitive("cons", Cons))
  env.bind("car", Primitive("car", Car))
  env.bind("cdr", Primitive("cdr", Cdr))
  env.bind("list", Primitive("list", List))
  env.bind("null?", Primitive("null?", IsNull))
  env.bind("pair?", Primitive("pair?", IsPair))
  env.bind("not", Primitive("not", Not))
  env.bind("number?", Primitive("number?", IsNumber))
  env.bind("boolean?", Primitive("boolean?", IsBoolean))
  env.bind("symbol?", Primitive("symbol?", IsSymbol))
  env.bind("string?", Primitive("string?", IsString))
  env.bind("char?", Primitive("char?", IsChar))
  env.bind("procedure?", Primitive("procedure?", IsProcedure))

  env
}
