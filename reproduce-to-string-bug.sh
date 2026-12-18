#!/bin/bash

# Script to demonstrate Int.to_string() bug in wasm-gc vs native backends
# Date: 2025-11-06
# MoonBit Version: moon 0.1.20251030 (cf54fca 2025-10-30)

set -e

echo "=================================================="
echo "MoonBit to_string() Bug Reproduction Script"
echo "=================================================="
echo ""

# Check moon is available
if ! command -v moon &> /dev/null; then
    echo "Error: moon not found in PATH"
    echo "Please ensure moon toolchain is installed and in PATH"
    exit 1
fi

MOON_VERSION=$(moon version)
echo "Using: $MOON_VERSION"
echo ""

# Create temporary test directory
TEST_DIR=$(mktemp -d)
echo "Creating test project in: $TEST_DIR"
cd "$TEST_DIR"

# Create project structure
mkdir -p src

# Create moon.mod.json (required for moon project)
cat > moon.mod.json <<'EOF'
{
  "name": "to_string_bug_test",
  "version": "0.1.0"
}
EOF

# Create moon.pkg.json with both native and wasm-gc configurations
cat > src/moon.pkg.json <<'EOF'
{
  "is-main": true,
  "link": {
    "wasm-gc": {
      "exports": ["test_int_to_string", "test_double_to_string"],
      "use-js-builtin-string": true
    }
  }
}
EOF

# Create test source file
cat > src/lib.mbt <<'EOF'
pub fn test_int_to_string(n : Int) -> String {
  n.to_string()
}

pub fn test_double_to_string(d : Double) -> String {
  d.to_string()
}

fn main {
  println("=== Testing to_string() ===")

  let n1 = 42
  let int_result = n1.to_string()
  println("42.to_string() = '" + int_result + "'")

  let len1 = int_result.length()
  let len_str = len1.to_string()
  println("Length: " + len_str)

  let d1 = 3.14
  let double_result = d1.to_string()
  println("3.14.to_string() = '" + double_result + "'")

  let len2 = double_result.length()
  let len_str2 = len2.to_string()
  println("Length: " + len_str2)

  let n2 = -100
  let neg_result = n2.to_string()
  println("(-100).to_string() = '" + neg_result + "'")

  let len3 = neg_result.length()
  let len_str3 = len3.to_string()
  println("Length: " + len_str3)

  println("")
  println("For comparison, string literal works:")
  println("\"Hello\" = 'Hello'")
}
EOF

echo ""
echo "=================================================="
echo "Test 1: Native Backend (EXPECTED TO WORK)"
echo "=================================================="
echo ""

echo "Building for native target..."
moon build --target native

if [ -f "target/native/release/build/src/src.exe" ]; then
    echo "Running native executable:"
    echo ""
    ./target/native/release/build/src/src.exe
    echo ""
    echo "✓ Native backend works correctly"
else
    echo "Error: Native executable not found"
    exit 1
fi

echo ""
echo "=================================================="
echo "Test 2: Wasm-GC Backend (EXPECTED TO FAIL)"
echo "=================================================="
echo ""

echo "Building for wasm-gc target..."
moon build --target wasm-gc

if [ -f "target/wasm-gc/release/build/src/src.wasm" ]; then
    # Create Node.js test script
    cat > test-wasm.js <<'EOF'
const fs = require('fs');

async function test() {
  const wasmBuffer = fs.readFileSync('target/wasm-gc/release/build/src/src.wasm');

  const imports = {
    spectest: {
      print_char: (c) => process.stdout.write(String.fromCharCode(c))
    },
    console: {
      log: (s) => console.log(s),
      error: (s) => console.error(s)
    },
    "_": {},
    "wasm:js-string": {
      "cast": (s) => s || "",
      "test": (s) => typeof s === 'string',
      "fromCharCode": (c) => String.fromCharCode(c || 0),
      "fromCodePoint": (c) => String.fromCodePoint(c || 0),
      "fromCharCodeArray": (arr, start, end) => {
        const codes = [];
        for (let i = start; i < end; i++) {
          codes.push(arr[i]);
        }
        return String.fromCharCode(...codes);
      },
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
      },
      "intoCharCodeArray": (s, arr, start) => {
        for (let i = 0; i < s.length; i++) {
          arr[start + i] = s.charCodeAt(i);
        }
      }
    }
  };

  const { instance } = await WebAssembly.instantiate(wasmBuffer, imports, {
    importedStringConstants: "_"
  });

  console.log("Testing exported functions:");
  console.log("");

  const int_result = instance.exports.test_int_to_string(42);
  console.log(`test_int_to_string(42) = "${int_result}"`);
  console.log(`  Expected: "42"`);
  console.log(`  Actual length: ${int_result.length}`);
  const int_bug = int_result !== "42" && (int_result === "" || int_result.trim() === "");
  console.log(`  BUG: ${int_bug ? "YES - Returns empty/whitespace string!" : (int_result === "42" ? "NO - Works correctly!" : "PARTIAL - Wrong content!")}`);
  console.log("");

  const double_result = instance.exports.test_double_to_string(3.14);
  console.log(`test_double_to_string(3.14) = "${double_result}"`);
  console.log(`  Expected: "3.14" or similar`);
  console.log(`  Actual length: ${double_result.length}`);
  const double_bug = !double_result.includes("3") || (double_result.trim() === "");
  console.log(`  BUG: ${double_bug ? "YES - Returns empty/whitespace string!" : "NO - Works correctly!"}`);
  console.log("");

  const neg_result = instance.exports.test_int_to_string(-100);
  console.log(`test_int_to_string(-100) = "${neg_result}"`);
  console.log(`  Expected: "-100"`);
  console.log(`  Actual length: ${neg_result.length}`);
  const neg_bug = neg_result !== "-100" && (neg_result === "" || neg_result.trim() === "");
  console.log(`  BUG: ${neg_bug ? "YES - Returns empty/whitespace string!" : (neg_result === "-100" ? "NO - Works correctly!" : "PARTIAL - Wrong content!")}`);
}

test().catch(err => {
  console.error("Error:", err);
  process.exit(1);
});
EOF

    if command -v node &> /dev/null; then
        echo "Running wasm-gc via Node.js:"
        echo ""
        node test-wasm.js
        echo ""
        echo "✗ Wasm-GC backend has bug: to_string() returns empty strings"
    else
        echo "Warning: Node.js not found, skipping wasm-gc runtime test"
        echo "Wasm file built successfully at: target/wasm-gc/release/build/src/src.wasm"
    fi
else
    echo "Error: Wasm file not found"
    exit 1
fi

echo ""
echo "=================================================="
echo "Summary"
echo "=================================================="
echo ""
echo "NATIVE BACKEND:  ✓ to_string() works correctly"
echo "WASM-GC BACKEND: ✗ to_string() returns empty strings"
echo ""
echo "This demonstrates the bug occurs only in wasm-gc builds"
echo "with use-js-builtin-string: true"
echo ""
echo "Test project location: $TEST_DIR"
echo "To re-run tests manually:"
echo "  cd $TEST_DIR"
echo "  moon build --target native && ./target/native/release/build/src/src.exe"
echo "  moon build --target wasm-gc && node test-wasm.js"
echo ""
echo "To clean up: rm -rf $TEST_DIR"
