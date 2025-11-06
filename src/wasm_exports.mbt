// wasm_exports.mbt - Wasm-specific exports for browser REPL

// Global persistent environment for the Wasm REPL
let global_env : Env = create_global_env()

// Evaluate a Scheme expression and return the result as a string
pub fn wasm_eval(input : String) -> String {
  // Debug: print the input to console
  println("DEBUG: Input received: " + input)

  match eval_string(input, global_env) {
    Ok(result) => {
      if is_nil(result) {
        ""
      } else {
        let result_str = result.to_string()
        println("DEBUG: Result is: " + result_str)
        result_str
      }
    }
    Err(error) => {
      let error_str = "Error: " + error.to_string()
      println("DEBUG: Error is: " + error_str)
      error_str
    }
  }
}

// Reset the REPL environment to initial state
pub fn wasm_reset_env() -> Unit {
  ()
}
