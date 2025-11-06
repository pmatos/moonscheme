# TODO - MoonScheme Development Roadmap

## Phase 7: Additional Built-ins and String/Char Operations

### String Operations
- [ ] `string-length` - Get string length
- [ ] `string-ref` - Access character at index
- [ ] `string-append` - Concatenate strings
- [ ] `substring` - Extract substring
- [ ] `string=?`, `string<?`, `string>?` - String comparison
- [ ] `string->list`, `list->string` - String/list conversion
- [ ] `string-upcase`, `string-downcase` - Case conversion

### Character Operations
- [ ] `char=?`, `char<?`, `char>?` - Character comparison
- [ ] `char-alphabetic?`, `char-numeric?`, `char-whitespace?` - Character predicates
- [ ] `char-upcase`, `char-downcase` - Character case conversion
- [ ] `char->integer`, `integer->char` - Character/integer conversion

### I/O Operations
- [ ] `display` - Display value without quotes
- [ ] `write` - Write value with quotes
- [ ] `newline` - Output newline

### Additional List Operations
- [ ] `append` - Append lists
- [ ] `reverse` - Reverse list
- [ ] `length` (as primitive) - Get list length
- [ ] `list-ref` - Access list element by index
- [ ] `list-tail` - Get tail of list from index

### Numeric Operations
- [ ] `abs` - Absolute value
- [ ] `quotient`, `remainder`, `modulo` - Integer division operations
- [ ] `max`, `min` - Maximum/minimum
- [ ] `even?`, `odd?` - Numeric predicates
- [ ] `zero?`, `positive?`, `negative?` - Sign predicates

### Boolean Operations
- [ ] `and` (special form) - Logical AND with short-circuit
- [ ] `or` (special form) - Logical OR with short-circuit

## Phase 8: Chibi R5RS Test Suite Integration

- [ ] Parse Chibi test format
- [ ] Create test runner for Chibi tests
- [ ] Run chibi-r5rs-tests.scm
- [ ] Fix any failing tests
- [ ] Document test results

## Phase 9: Guile Test Suite Integration

- [ ] Adapt Guile test files in test/guile/
- [ ] Run r5rs_pitfall.test
- [ ] Run lists.test
- [ ] Run numbers.test (may be extensive)
- [ ] Document test results and any incompatibilities

## Phase 10: REPL Implementation

- [ ] Create interactive REPL mode
- [ ] Read-eval-print loop with proper error handling
- [ ] Support multi-line input for incomplete expressions
- [ ] Add command history
- [ ] Add REPL-specific commands (e.g., `,help`, `,quit`, `,load`)
- [ ] Display welcome banner with version info
- [ ] Handle Ctrl+C gracefully
- [ ] Add readline support if available

## Phase 11: Advanced Features (Future)

### Macro System
- [ ] `syntax-rules` - Hygienic macro system
- [ ] Pattern matching for macros
- [ ] Macro expansion

### Error Handling
- [ ] Better error messages with source locations
- [ ] Stack traces for debugging
- [ ] Error recovery in REPL

### Performance
- [ ] Tail call optimization
- [ ] Benchmark suite
- [ ] Performance profiling

### Additional R5RS Features
- [ ] `call-with-current-continuation` (call/cc)
- [ ] `dynamic-wind`
- [ ] Vectors
- [ ] Ports and file I/O
- [ ] `eval` and `apply` as primitives
- [ ] Multiple return values

## Phase 12: Documentation and Examples

- [ ] User guide for MoonScheme
- [ ] Tutorial covering basic Scheme programming
- [ ] Example programs (factorial, fibonacci, quicksort, etc.)
- [ ] API reference for all built-ins
- [ ] Development guide for contributors
- [ ] Performance benchmarks and comparison

## Known Issues / Technical Debt

- [ ] MoonBit warnings about unused package aliases in test configuration
- [ ] No substring operation available - currently building strings char-by-char
- [ ] Division always returns Real type (may want integer division)
- [ ] No cycle detection for circular data structures (Wasm/C backend)
- [ ] Error messages could be more descriptive

## Nice to Have

- [ ] Web-based REPL interface (leveraging Wasm-GC target)
- [ ] Syntax highlighting for REPL
- [ ] Integration with MoonBit package manager
- [ ] CI/CD pipeline with automated testing
- [ ] Code coverage reports
- [ ] Fuzzing for parser and evaluator
