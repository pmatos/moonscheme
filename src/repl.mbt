// repl.mbt - Interactive REPL for MoonScheme

pub fn print_banner() -> Unit {
  println("MoonScheme v0.1.0 - R5RS Scheme Interpreter")
  println("Type ',help' for help or ',quit' to exit")
  println("")
}

pub fn print_help() -> Unit {
  println("Available commands:")
  println("  ,help  - Show this help message")
  println("  ,quit  - Exit the REPL")
  println("")
  println("Enter Scheme expressions to evaluate them.")
}

fn is_balanced(input : String) -> Bool {
  let mut depth = 0
  let mut in_string = false
  let mut i = 0

  while i < input.length() {
    match input[i].to_char() {
      Some('\"') => in_string = not(in_string)
      Some('(') => {
        if not(in_string) {
          depth = depth + 1
        }
      }
      Some(')') => {
        if not(in_string) {
          depth = depth - 1
        }
      }
      _ => ()
    }
    i = i + 1
  }

  depth == 0
}

pub fn repl_eval(input : String, env : Env) -> Unit {
  if input.length() == 0 {
    return
  }

  if input == ",help" {
    print_help()
    return
  }

  if input == ",quit" {
    return
  }

  if not(is_balanced(input)) {
    println("Error: Unbalanced parentheses")
    return
  }

  match eval_string(input, env) {
    Ok(result) => {
      if not(is_nil(result)) {
        println(result.to_string())
      }
    }
    Err(error) => println("Error: " + error.to_string())
  }
}

// Note: Interactive REPL implementation is in repl_native.mbt (native backend only)
