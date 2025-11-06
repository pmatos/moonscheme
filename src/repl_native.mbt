// repl_native.mbt - Interactive REPL implementation for native backend only
// Uses C FFI for stdin/stdout

// FFI functions for stdin/stdout (native backend only)
extern "C" fn moonbit_read_line() -> String? = "moonbit_read_line"
extern "C" fn print_char(ch : Char) = "moonbit_print_char"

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
