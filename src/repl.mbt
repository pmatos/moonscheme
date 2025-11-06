// repl.mbt - Interactive REPL for MoonScheme

// FFI functions for stdin/stdout (native backend only)
// Returns None on EOF (Ctrl-D)
extern "C" fn moonbit_read_line() -> String? = "moonbit_read_line"
extern "C" fn print_char(ch : Char) = "moonbit_print_char"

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

fn repl_loop(env : Env, buffer : String, continuation : Bool) -> Unit {
  // Print prompt (using print_string for no newline)
  if continuation {
    print_string("... ")
  } else {
    print_string("scheme> ")
  }

  // Read line from stdin
  match moonbit_read_line() {
    Some(line) => {
      // Accumulate input
      let new_buffer = if buffer.length() > 0 {
        buffer + "\n" + line
      } else {
        line
      }

      // Check for special commands (only when not continuing)
      if not(continuation) && new_buffer.length() > 0 && new_buffer[0].to_char() == Some(',') {
        match new_buffer {
          ",help" => {
            print_help()
            repl_loop(env, "", false)
          }
          ",quit" => {
            println("Goodbye!")
            return
          }
          _ => {
            println("Unknown command: " + new_buffer)
            repl_loop(env, "", false)
          }
        }
      } else {
        // Check if expression is complete
        if is_balanced(new_buffer) {
          // Evaluate the complete expression
          if new_buffer.length() > 0 {
            match eval_string(new_buffer, env) {
              Ok(result) => {
                if not(is_nil(result)) {
                  println(result.to_string())
                }
              }
              Err(error) => println("Error: " + error.to_string())
            }
          }
          repl_loop(env, "", false)
        } else {
          // Need more input
          repl_loop(env, new_buffer, true)
        }
      }
    }
    None => {
      // EOF (Ctrl-D)
      if buffer.length() > 0 {
        println("\nIncomplete expression")
      } else {
        println("\nGoodbye!")
      }
    }
  }
}

fn print_string(s : String) -> Unit {
  let mut i = 0
  while i < s.length() {
    match s[i].to_char() {
      Some(c) => print_char(c)
      None => ()
    }
    i = i + 1
  }
}

pub fn interactive_repl() -> Unit {
  print_banner()
  let env = create_global_env()
  repl_loop(env, "", false)
}
