// MoonScheme - R5RS Scheme interpreter in MoonBit

pub fn hello() -> String {
  "MoonScheme v0.1.0 - R5RS Scheme Interpreter"
}

pub fn eval_scheme(input : String) -> String {
  let env = create_global_env()
  match eval_string(input, env) {
    Ok(result) => result.to_string()
    Err(error) => "Error: " + error.to_string()
  }
}

pub fn repl_example() -> Unit {
  print_banner()

  let env = create_global_env()

  let examples = [
    "(+ 1 2 3)",
    "(define factorial (lambda (n) (if (= n 0) 1 (* n (factorial (- n 1))))))",
    "(factorial 5)",
    "(let ((x 10) (y 20)) (+ x y))",
    "(cond ((< 5 3) 'less) ((> 5 3) 'greater) (else 'equal))",
  ]

  println("Running example evaluations:\n")

  for i = 0; i < examples.length(); i = i + 1 {
    let input = examples[i]
    println("scheme> " + input)
    repl_eval(input, env)
    println("")
  }
}

// Note: main() is in main_native.mbt (native) or main_wasm.mbt (wasm/js)
