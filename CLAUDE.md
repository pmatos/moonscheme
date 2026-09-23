# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

MoonScheme is an R5RS Scheme interpreter implemented in MoonBit, targeting both Wasm-GC (with full garbage collection) and native C backends. The interpreter is built in phases, with each phase adding more functionality and being validated with checkpoint commits.

## Build and Test Commands

### Building
```bash
# Add moon toolchain to PATH
export PATH=$PATH:~/.moon/bin

# Build for Wasm-GC target
moon build --target wasm-gc

# Build for native C target
moon build --target native
```

### Testing
```bash
# Run all tests on Wasm-GC
moon test --target wasm-gc

# Run all tests on native C
moon test --target native

# Note: moon does not support running individual tests
# To test specific functionality, temporarily comment out other test blocks
```

### Running Interactive REPL
```bash
# Build and run the interactive REPL
moon build --target native
./target/native/release/build/src/src.exe

# Interactive REPL features:
# - Read-eval-print loop with proper prompts
# - Multi-line input with continuation (... prompt)
# - Ctrl-D (EOF) to exit
# - ,help for help
# - ,quit to exit
# - Balanced parenthesis checking before evaluation
```

### Guile Oracle Validation
Custom test files in `test/custom/` are validated against GNU Guile as an oracle:
```bash
# Generate expected output from Guile
guile < test/custom/phase5_primitives.scm > test/custom/phase5_primitives_expected.txt 2>&1
```

## Architecture

### Core Module Structure

The interpreter is organized into four main modules in `src/`:

1. **value.mbt** - Core data structures and environment
   - `SchemeValue` enum: The primary AST/value representation with variants for all Scheme types
   - `SchemeNumber` enum: Integer vs Real number representation
   - `PrimitiveOp` enum: Built-in primitive operations
   - `Env` struct: Environment for variable bindings using `@hashmap.HashMap`
   - Key functions: `cons`, `car`, `cdr`, `list`, type predicates
   - `create_global_env()`: Populates environment with all primitive operations

2. **reader.mbt** - Lexer and parser for S-expressions
   - `Lexer` struct: Tokenizes Scheme source with position tracking
   - `Parser` struct: Recursive descent parser building SchemeValue trees
   - `Token` enum: All token types including Quote, LParen, RParen, etc.
   - `read_expr()`: Parse single S-expression
   - `read_all()`: Parse multiple S-expressions

3. **eval.mbt** - Evaluator with special forms and primitives
   - `eval()`: Main evaluation function with pattern matching on SchemeValue
   - Special form handlers: `eval_quote`, `eval_if`, `eval_lambda`, `eval_define`, `eval_set`, `eval_begin`, `eval_let`, `eval_let_star`, `eval_letrec`, `eval_cond`, `eval_case`
   - `apply_function()`: Function application for both closures and primitives
   - `apply_primitive()`: Dispatcher for built-in operations
   - Individual primitive implementations: `prim_add`, `prim_sub`, etc.

4. **error.mbt** - Error types and result handling
   - `SchemeError` enum: All error types (UnboundVariable, TypeError, ArityError, etc.)
   - `EvalResult` enum: Result type wrapping Ok(SchemeValue) or Err(SchemeError)

5. **repl.mbt** - Interactive REPL implementation
   - `interactive_repl()`: Main interactive REPL loop
   - `repl_loop()`: Recursive REPL loop with multi-line support
   - `print_banner()`: Display welcome message
   - `print_help()`: Show available commands
   - `is_balanced()`: Check for balanced parentheses
   - `repl_eval()`: Evaluate a single expression with error handling
   - C FFI functions: `moonbit_read_line()`, `moonbit_print_char()` for native backend
   - **repl_stub.c**: C stub for stdin reading and character printing

6. **lib.mbt** - Public API and main entry point
   - `eval_scheme()`: Evaluate a Scheme expression and return string result
   - `repl_example()`: Run demonstration REPL session with hardcoded examples
   - `main()`: Entry point running interactive REPL

### Key Design Decisions

**Closures and Environments:**
- Closures are represented as `Closure(params, body, env)` capturing lexical environment
- Environments form a parent-linked chain for scope lookup
- Function application creates new environment with closure's environment as parent

**Special Form Evaluation:**
- `let`: Evaluates all bindings in **outer** environment (parallel binding)
- `let*`: Evaluates bindings in **new** environment sequentially
- `letrec`: Evaluates all bindings in **new** environment (enables recursion)

**Number Representation:**
- Mixed integer/real arithmetic automatically promotes to Real when needed
- Division always returns Real type

**Primitive Operations:**
- Implemented as `Primitive(name, op)` values, making them first-class
- All registered in `create_global_env()` at initialization

**MoonBit-Specific Quirks:**
- String indexing returns `Int`, must use `.to_char()` to get `Char?`
- Use `@hashmap.HashMap` for dictionaries (not `@map.Map`)
- Avoid reserved keywords: `test`, `var`, `define` (renamed to `bind`)
- No substring operations - build strings character by character
- Number parsing uses `@strconv.parse_int()` and `@strconv.parse_double()` with try/catch

## Test Organization

Tests are organized by phase in `test/`:

- `value_test.mbt` - Phase 1: Core data structures (cons, car, cdr, list operations)
- `reader_test.mbt` - Phase 2: Reader/parser (tokenization, S-expression parsing)
- `eval_test.mbt` - Phase 3: Basic evaluator (self-evaluating, quote, if, variables)
- `lambda_test.mbt` - Phase 4: Functions and closures (lambda, define, application)
- `primitives_test.mbt` - Phase 5: Built-in primitives (arithmetic, lists, predicates)
- `specialforms_test.mbt` - Phase 6: Special forms (set!, let/let*/letrec, cond, case)

Custom Scheme test files in `test/custom/` with corresponding `*_expected.txt` oracle outputs.

## Development Workflow

### Checkpoint Commits
All development follows a phase-based approach with checkpoint commits:
- Prefix: `[checkpoint]`
- Include: Feature summary, technical notes, test count, target status
- Each phase should be a working, tested increment
- Before pushing upstream, squash all `[checkpoint]` commits
- Update `TASKS.md` (see Progress Tracking below) in the same checkpoint commit

### Bug Tracking
MoonBit compiler bugs are documented in `moonbit-bugs/` with:
- Date-prefixed filenames
- Reproduction steps
- Workarounds if found

### Testing Best Practices
- Always test both Wasm-GC and native C targets
- Validate against Guile oracle for correctness
- Use `create_global_env()` in tests that need primitives
- Check all tests pass before creating checkpoint commits

## Progress Tracking

Implementation progress (completed phases, remaining work, test counts) is **not** tracked in this file. It lives in a Claude-owned `TASKS.md` at the repo root, maintained as a checklist that Claude keeps current as it works:

- If `TASKS.md` doesn't exist yet, create it. Seed it from the repo history of this section (`git log -p -- CLAUDE.md` shows the old "Current Implementation Status" phase list), then verify each item against the actual code and test suite before marking anything done — a hand-edited status section like that one tends to go stale.
- Use `- [ ]` / `- [x]` checkbox items, one per task or phase.
- Read `TASKS.md` at the start of a session, and again after any context-window summarization, to reorient on what's done and what's next.
- Tick an item off as soon as it's done and tests pass on both the Wasm-GC and native targets — don't batch updates.
- When new work is discovered mid-task (bugs, follow-ups, needed MoonBit workarounds), append it to `TASKS.md` immediately rather than only handling it inline.
- Do not hand-edit phase status, "Completed"/"Remaining" lists, or test counts back into this file. CLAUDE.md should stay static guidance; `TASKS.md` is where progress state lives, and unlike prose baked into this file, it survives context-window summarization across sessions.

Moonbit documentation is at /home/pmatos/dev/moonbit-docs . This contains information about the moonbit language and should be checked often when there are doubts about language features and capabilities.