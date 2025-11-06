// wasm_exports.mbt - Wasm-specific exports for browser REPL

// Global persistent environment for the Wasm REPL
let global_env : Env = create_global_env()

// Evaluate a Scheme expression in the persistent global environment
// This allows define, set!, etc. to persist across calls
pub fn wasm_eval(input : String) -> String {
  match eval_string(input, global_env) {
    Ok(result) => {
      if is_nil(result) {
        "" // Don't display anything for definitions
      } else {
        result.to_string()
      }
    }
    Err(error) => "Error: " + error.to_string()
  }
}

// Reset the REPL environment to initial state
pub fn wasm_reset_env() -> Unit {
  // Note: We can't reassign global_env, but we can clear and repopulate it
  // For now, this is a no-op. A full reset would require module reload.
  ()
}
