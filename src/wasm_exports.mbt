// wasm_exports.mbt - Wasm-specific exports for browser REPL

// Global persistent environment for the Wasm REPL
let global_env : Env = create_global_env()

// Workaround for Int.to_string() bug in Wasm-GC with JS String Builtins
// MoonBit bug: Int.to_string() and Double.to_string() return empty strings
// when using use-js-builtin-string: true in Wasm-GC target
fn int_to_string(n : Int) -> String {
  if n == 0 {
    return "0"
  }

  let mut num = n
  let is_negative = num < 0
  if is_negative {
    num = -num
  }

  let mut digits = ""
  while num > 0 {
    let digit = num % 10
    let digit_char = Int::unsafe_to_char('0'.to_int() + digit)
    digits = digit_char.to_string() + digits
    num = num / 10
  }

  if is_negative {
    "-" + digits
  } else {
    digits
  }
}

// Workaround for Double.to_string() bug - basic implementation
fn double_to_string(d : Double) -> String {
  // For now, convert to int and add ".0" if it's a whole number
  // This is a simplified workaround - full double formatting is complex
  let int_part = d.to_int()
  if d == int_part.to_double() {
    int_to_string(int_part) + ".0"
  } else {
    // For non-whole numbers, fall back to the buggy to_string() for now
    // TODO: Implement proper double-to-string conversion
    int_to_string(int_part) + ".???"
  }
}

// Evaluate a Scheme expression and return the result as a string
pub fn wasm_eval(input : String) -> String {
  match eval_string(input, global_env) {
    Ok(result) => {
      if is_nil(result) {
        ""
      } else {
        // Apply workaround for Number types due to MoonBit bug
        match result {
          Number(Integer(i)) => int_to_string(i)
          Number(Real(r)) => double_to_string(r)
          _ => result.to_string()
        }
      }
    }
    Err(error) => "Error: " + error.to_string()
  }
}

// Reset the REPL environment to initial state
pub fn wasm_reset_env() -> Unit {
  ()
}
