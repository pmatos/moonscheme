# MoonBit Bug Report: Int.to_string() and Double.to_string() Return Empty Strings in Wasm-GC

**Date:** 2025-11-06
**MoonBit Version:** moon 0.1.20251030 (cf54fca 2025-10-30)
**Target:** wasm-gc
**Severity:** High - Breaks number-to-string conversion with JS String Builtins

## Summary

When `use-js-builtin-string: true` is enabled in the Wasm-GC target, the built-in `to_string()` methods for `Int` and `Double` types return empty strings instead of the string representation of the number.

## Environment

- **OS:** Linux 6.16.8-arch3-1
- **MoonBit Version:** moon 0.1.20251030 (cf54fca 2025-10-30)
- **Build Target:** wasm-gc
- **Configuration:** `use-js-builtin-string: true`

## Minimal Reproducible Example

### Directory Structure
```
test-project/
├── moon.pkg.json
├── src/
│   └── test.mbt
└── web.html
```

### moon.pkg.json
```json
{
  "is-main": true,
  "link": {
    "wasm-gc": {
      "exports": ["test_int_to_string"],
      "use-js-builtin-string": true
    }
  }
}
```

### src/test.mbt
```moonbit
pub fn test_int_to_string(n : Int) -> String {
  n.to_string()
}

fn main {
  let result = 42.to_string()
  println("Result: " + result)  // Prints: "Result: " (empty)
  println("Length: " + result.length().to_string())  // Prints: "Length: " (empty)
}
```

### Build and Run
```bash
moon build --target wasm-gc
# Serve web.html via HTTP server and open in browser
python3 -m http.server 8000
# Navigate to http://localhost:8000/web.html
```

### web.html
```html
<!DOCTYPE html>
<html>
<body>
<h1>MoonBit to_string() Bug Test</h1>
<div id="output"></div>
<script>
async function test() {
  const response = await fetch('target/wasm-gc/release/build/src/src.wasm');
  const bytes = await response.arrayBuffer();

  const imports = {
    spectest: {
      print_char: (c) => process.stdout.write(String.fromCharCode(c))
    },
    "_": {},
    "wasm:js-string": {
      "cast": (s) => s || "",
      "test": (s) => typeof s === 'string',
      "fromCharCode": (c) => String.fromCharCode(c || 0),
      "fromCodePoint": (c) => String.fromCodePoint(c || 0),
      "charCodeAt": (s, i) => (s || "").charCodeAt(i || 0) || 0,
      "codePointAt": (s, i) => (s || "").codePointAt(i || 0) || 0,
      "length": (s) => (s || "").length,
      "concat": (a, b) => (a || "") + (b || ""),
      "substring": (s, start, end) => (s || "").substring(start, end),
      "equals": (a, b) => (a || "") === (b || ""),
      "compare": (a, b) => {
        const sa = a || "";
        const sb = b || "";
        if (sa < sb) return -1;
        if (sa > sb) return 1;
        return 0;
      }
    }
  };

  const { instance } = await WebAssembly.instantiate(bytes, imports, {
    importedStringConstants: "_"
  });

  const result = instance.exports.test_int_to_string(42);
  const output = document.getElementById('output');
  output.innerHTML = `
    <p>Result: "${result}"</p>
    <p>Expected: "42"</p>
    <p>Actual: "${result}" (length: ${result.length})</p>
    <p><strong>Bug confirmed:</strong> ${result === "" ? "YES - Empty string returned" : "NO"}</p>
  `;

  console.log("Result:", result);
  console.log("Expected: '42'");
  console.log("Actual:", result === "" ? "(empty string)" : result);
}
test().catch(err => {
  document.getElementById('output').innerHTML = `<p style="color: red;">Error: ${err}</p>`;
});
</script>
</body>
</html>
```

## Expected Behavior

```moonbit
42.to_string()  // Should return "42"
3.14.to_string()  // Should return "3.14" or similar
```

## Actual Behavior

```moonbit
42.to_string()  // Returns "" (empty string)
3.14.to_string()  // Returns "" (empty string)
```

## Observations

1. **String literals work correctly:** `"test"` passes between JavaScript and WebAssembly without issues
2. **String concatenation works:** `"a" + "b"` produces `"ab"` correctly
3. **Char.to_string() works:** Character-to-string conversion functions properly
4. **Only numeric types affected:** The bug only affects `Int` and `Double` types
5. **Configuration-dependent:** Bug only occurs with `use-js-builtin-string: true`
6. **Without JS String Builtins:** `to_string()` works correctly when the flag is disabled

## Impact

This is a critical bug that affects:
- Any Wasm-GC application displaying numeric values to users
- Interactive applications (REPLs, calculators, data visualization)
- Logging and debugging output
- Data serialization/export functionality

The bug makes it impossible to use both JS String Builtins AND convert numbers to strings, forcing developers to choose between JavaScript interoperability and basic number formatting.

## Temporary Workaround

Manually implement numeric-to-string conversion:

```moonbit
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
```

This workaround is inefficient and doesn't handle all numeric types (especially floating-point formatting).

## Additional Context

This bug was discovered while implementing an R5RS Scheme interpreter in MoonBit that requires number-to-string conversion for REPL output. The issue blocks the use of JS String Builtins for any non-trivial Wasm-GC application.

## Suggested Fix

The issue appears to be in the code generation for `to_string()` methods when JS String Builtins are enabled. The compiler should ensure that numeric types' `to_string()` methods correctly invoke the appropriate conversion logic rather than producing empty strings.
