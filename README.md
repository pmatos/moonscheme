# MoonScheme

A R5RS Scheme interpreter implemented in [MoonBit](https://www.moonbitlang.com/), targeting both WebAssembly with GC and native C for maximum portability and performance.

## Features

MoonScheme currently implements a substantial subset of R5RS Scheme:

### Data Types
- Numbers (integers and floating-point)
- Booleans (`#t`, `#f`)
- Characters (`#\a`, `#\space`, `#\newline`)
- Strings (`"hello"`)
- Symbols (`'foo`, `bar`)
- Pairs and lists
- Closures (first-class functions)

### Special Forms
- `quote` - Prevent evaluation
- `if` - Conditional expression
- `lambda` - Anonymous functions with lexical closures
- `define` - Variable definitions
- `set!` - Variable mutation
- `begin` - Sequential evaluation
- `let`, `let*`, `letrec` - Local bindings
- `cond` - Multi-way conditionals
- `case` - Value-based dispatch

### Built-in Primitives

**Arithmetic:** `+`, `-`, `*`, `/`, `=`, `<`, `>`, `<=`, `>=`

**List Operations:** `cons`, `car`, `cdr`, `list`, `null?`, `pair?`

**Type Predicates:** `number?`, `boolean?`, `symbol?`, `string?`, `char?`, `procedure?`

**Logic:** `not`

### Advanced Features
- ✅ Lexical scoping with closures
- ✅ Recursive functions (including tail recursion)
- ✅ Proper list and improper list support
- ✅ Quote syntax sugar (`'expr`)
- ✅ Mixed integer/real arithmetic

## Installation

### Prerequisites

Install the MoonBit toolchain:

```bash
# Linux & macOS
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash

# Windows PowerShell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser; irm https://cli.moonbitlang.com/install/powershell.ps1 | iex
```

The toolchain will be installed to `~/.moon/bin`.

### Clone and Build

```bash
git clone git@github.com:pmatos/moonscheme.git
cd moonscheme

# Add moon to PATH
export PATH=$PATH:~/.moon/bin

# Build for WebAssembly with GC (recommended)
moon build --target wasm-gc

# Build for native C (for better performance)
moon build --target native
```

## Usage

### Interactive REPL

MoonScheme provides an interactive Read-Eval-Print Loop (REPL) for the native backend:

```bash
# Build and run the REPL
moon build --target native
./target/native/release/build/src/src.exe
```

This starts an interactive session:

```scheme
MoonScheme v0.1.0 - R5RS Scheme Interpreter
Type ',help' for help or ',quit' to exit

scheme> (+ 1 2 3)
6
scheme> (define factorial (lambda (n) (if (= n 0) 1 (* n (factorial (- n 1))))))
scheme> (factorial 5)
120
scheme> (let ((x 10) (y 20)) (+ x y))
30
scheme> (cond ((< 5 3) 'less) ((> 5 3) 'greater) (else 'equal))
greater
scheme> (define double
...      (lambda (x)
...        (* x 2)))
scheme> (double 21)
42
scheme> ,quit
Goodbye!
```

**REPL Features:**
- Multi-line input support (continues with `...` prompt for unbalanced expressions)
- Command history within each session
- Special commands: `,help`, `,quit`
- Ctrl-D to exit
- Proper error messages

**Note:** The interactive REPL uses C FFI for stdin/stdout and is currently only available for the native backend.

### Using as a Library

MoonScheme can be used programmatically from MoonBit code:

```moonbit
fn main {
  // Evaluate a single expression
  let result = eval_scheme("(+ 1 2 3)")
  println(result) // Outputs: 6

  // Use with persistent environment
  let env = create_global_env()
  match eval_string("(define x 10)", env) {
    Ok(_) => ()
    Err(e) => println("Error: " + e.to_string())
  }
  match eval_string("(* x 5)", env) {
    Ok(result) => println(result.to_string()) // Outputs: 50
    Err(e) => println("Error: " + e.to_string())
  }
}
```

### WebAssembly Usage

MoonScheme supports both WebAssembly targets (Wasm and Wasm-GC) and can run in multiple environments.

#### Quick Start with moon run

The easiest way to test the Wasm-GC target is using MoonBit's built-in runner:

```bash
# Run directly with moon (uses internal Wasm runtime)
moon run --target wasm-gc src
```

This will output:
```
Note: Interactive REPL is only available on the native backend.
Running example demonstrations instead:

MoonScheme v0.1.0 - R5RS Scheme Interpreter
...
scheme> (+ 1 2 3)
6
scheme> (factorial 5)
120
```

#### Using External Wasm Runtimes

MoonScheme's Wasm-GC output can run on various WebAssembly runtimes:

**1. Wasmtime** (Recommended for standalone testing)

```bash
# Install wasmtime
curl https://wasmtime.dev/install.sh -sSf | bash

# Build for Wasm-GC
moon build --target wasm-gc

# Run with wasmtime
wasmtime run target/wasm-gc/release/build/src/src.wasm
```

**2. Node.js** (v20+ with Wasm-GC support)

```bash
# Build for Wasm-GC
moon build --target wasm-gc

# Run with Node.js
node --experimental-wasm-gc -e "
  const fs = require('fs');
  const bytes = fs.readFileSync('target/wasm-gc/release/build/src/src.wasm');
  WebAssembly.instantiate(bytes, {
    spectest: {
      print_char: (c) => process.stdout.write(String.fromCharCode(c))
    }
  }).then(result => result.instance.exports._start());
"
```

**3. Browser** (Chrome 119+, Firefox 120+)

MoonScheme includes a ready-to-use web demo:

```bash
# Build Wasm-GC target
moon build --target wasm-gc

# Start local server
python3 -m http.server 8000

# Open browser to:
# http://localhost:8000/web-repl.html
```

The web demo automatically runs built-in examples. For complete instructions, see [WEB_DEMO.md](WEB_DEMO.md).

**Quick Browser Example** - Create an HTML file:

```html
<!DOCTYPE html>
<html>
<head>
    <title>MoonScheme Web REPL</title>
    <style>
        body {
            font-family: monospace;
            padding: 20px;
            background: #1e1e1e;
            color: #d4d4d4;
        }
        #output {
            white-space: pre-wrap;
            margin: 20px 0;
            padding: 10px;
            background: #252526;
            border: 1px solid #3e3e42;
            min-height: 300px;
        }
        input {
            width: 100%;
            padding: 10px;
            font-family: monospace;
            font-size: 14px;
            background: #3c3c3c;
            color: #d4d4d4;
            border: 1px solid #3e3e42;
        }
    </style>
</head>
<body>
    <h1>MoonScheme Web REPL</h1>
    <div id="output"></div>
    <input type="text" id="input" placeholder="Enter Scheme expression...">

    <script type="module">
        // Load the Wasm module
        const response = await fetch('target/wasm-gc/release/build/src/src.wasm');
        const bytes = await response.arrayBuffer();
        const { instance } = await WebAssembly.instantiate(bytes);

        const output = document.getElementById('output');
        const input = document.getElementById('input');

        output.textContent = 'MoonScheme v0.1.0 - R5RS Scheme Interpreter\n' +
                            'Type Scheme expressions below\n\n';

        input.addEventListener('keypress', (e) => {
            if (e.key === 'Enter') {
                const expr = input.value;
                output.textContent += 'scheme> ' + expr + '\n';

                try {
                    // Call the eval_scheme function from Wasm
                    // Note: This requires proper Wasm exports and string handling
                    const result = instance.exports.eval_scheme(expr);
                    output.textContent += result + '\n\n';
                } catch (error) {
                    output.textContent += 'Error: ' + error + '\n\n';
                }

                input.value = '';
                output.scrollTop = output.scrollHeight;
            }
        });
    </script>
</body>
</html>
```

**Note:** The Web interface requires proper string marshalling between JavaScript and Wasm. MoonBit's Wasm-GC target uses the GC proposal's string types, which may require additional glue code for full browser integration.

## Testing

MoonScheme has an extensive test suite with 75 tests covering all implemented features:

```bash
# Run all tests (Wasm-GC target)
moon test --target wasm-gc

# Run all tests (native C target)
moon test --target native
```

Tests are validated against [GNU Guile](https://www.gnu.org/software/guile/) as an oracle to ensure R5RS compliance.

## Architecture

MoonScheme is structured into several modules:

- **value.mbt** - Core data structures (SchemeValue, Env, primitives)
- **reader.mbt** - Lexer and parser for S-expressions
- **eval.mbt** - Evaluator with special forms and built-ins
- **error.mbt** - Error types and result handling
- **repl.mbt** - REPL interface and utilities
- **lib.mbt** - Public API and main entry point

See [CLAUDE.md](CLAUDE.md) for detailed architecture documentation.

## Performance

MoonScheme targets two backends:

- **Wasm-GC**: Full garbage collection with cycle detection, ideal for web deployment
- **Native C**: Reference counting without cycle detection, optimized for performance

The native C backend typically provides better raw performance, while Wasm-GC offers better memory safety for long-running programs with complex data structures.

## Roadmap

See [TODO.md](TODO.md) for the complete roadmap. Major upcoming features include:

- **Phase 7**: String/character operations, I/O primitives
- **Phase 8**: Chibi R5RS test suite integration
- **Phase 9**: Guile test suite integration
- **Phase 10**: Full interactive REPL with stdin support
- **Phase 11**: Advanced features (macros, vectors, call/cc, tail call optimization)

## Contributing

Contributions are welcome! Please ensure:

1. All tests pass on both targets (`moon test --target wasm-gc && moon test --target native`)
2. New features include tests
3. Code follows existing style conventions
4. Commits are descriptive and focused

## License

Apache-2.0

## Acknowledgments

- Built with [MoonBit](https://www.moonbitlang.com/)
- R5RS specification: [Revised⁵ Report on the Algorithmic Language Scheme](http://www.schemers.org/Documents/Standards/R5RS/)
- Validated against [GNU Guile](https://www.gnu.org/software/guile/)
- Test suites from [Chibi-Scheme](https://github.com/ashinn/chibi-scheme) and Guile

## Status

**Current Version:** 0.1.0

**Test Status:** 75/75 passing on both Wasm-GC and native C

**R5RS Compliance:** Core subset implemented (numbers, lists, closures, essential special forms)

MoonScheme is under active development and suitable for educational purposes and experimentation. It is not yet production-ready.
