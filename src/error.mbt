// error.mbt - Scheme runtime error types

pub(all) enum SchemeError {
  UnboundVariable(String)
  TypeError(String)
  ArityError(String)
  SyntaxError(String)
  DivisionByZero
  RuntimeError(String)
}

pub fn SchemeError::to_string(self : SchemeError) -> String {
  match self {
    UnboundVariable(varname) => "Unbound variable: " + varname
    TypeError(msg) => "Type error: " + msg
    ArityError(msg) => "Arity error: " + msg
    SyntaxError(msg) => "Syntax error: " + msg
    DivisionByZero => "Division by zero"
    RuntimeError(msg) => "Runtime error: " + msg
  }
}

pub(all) enum EvalResult {
  Ok(SchemeValue)
  Err(SchemeError)
}
