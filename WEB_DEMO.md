# Running MoonScheme in the Browser

This guide shows you how to run the **fully interactive** MoonScheme WebAssembly REPL in your browser.

## Quick Start

### Step 1: Build the Wasm-GC Target

```bash
moon build --target wasm-gc
```

This creates `target/wasm-gc/release/build/src/src.wasm`.

### Step 2: Start a Local HTTP Server

You **must** serve the files via HTTP (not `file://`) due to browser security restrictions.

**Option A: Python 3** (Recommended)
```bash
# From the moonscheme directory
python3 -m http.server 8000
```

**Option B: Python 2**
```bash
python -m SimpleHTTPServer 8000
```

**Option C: Node.js (http-server)**
```bash
# Install globally
npm install -g http-server

# Run in moonscheme directory
http-server -p 8000
```

**Option D: PHP**
```bash
php -S localhost:8000
```

### Step 3: Open in Browser

Open your browser to:
```
http://localhost:8000/web-repl.html
```

## Browser Requirements

MoonScheme uses **WebAssembly GC** (Garbage Collection proposal), which requires:

- **Chrome/Edge**: Version 119 or later
- **Firefox**: Version 120 or later
- **Safari**: Not yet supported (as of 2025)

To check if your browser supports Wasm-GC, visit: https://webassembly.org/features/

## What You'll See

The demo automatically runs built-in examples showing:

1. **Arithmetic**: `(+ 1 2 3)` → `6`
2. **Function Definition**: Factorial function using recursion
3. **Function Calls**: `(factorial 5)` → `120`
4. **Let Bindings**: Local variable bindings
5. **Conditionals**: `cond` expressions

## Limitations

- **No Interactive REPL**: The browser demo runs pre-defined examples only
- **Why?**: Interactive input requires C FFI (stdin), which is only available on the native backend
- **For Interactive**: Use the native backend: `./target/native/release/build/src/src.exe`

## Troubleshooting

### "Failed to fetch Wasm module: 404"

Make sure you:
1. Built the Wasm-GC target: `moon build --target wasm-gc`
2. Are running the HTTP server from the `moonscheme` directory
3. The file exists at `target/wasm-gc/release/build/src/src.wasm`

### "Wasm-GC not supported"

Your browser doesn't support WebAssembly GC yet. Try:
- Updating to the latest Chrome (119+) or Firefox (120+)
- Checking chrome://flags for experimental WebAssembly features

### "CORS Error"

This shouldn't happen if you're using `localhost`. If it does:
- Make sure you're accessing via `http://localhost:8000`, not `http://127.0.0.1:8000`
- Try a different HTTP server option

### File:// Protocol Error

Browsers block Wasm loading from `file://` URLs. You **must** use an HTTP server.

## Advanced: Custom Hosting

To host the demo on a real web server:

1. Copy these files to your web root:
   - `web-repl.html`
   - `target/wasm-gc/release/build/src/src.wasm`

2. Ensure your server serves `.wasm` files with the correct MIME type:
   ```
   application/wasm
   ```

3. For Nginx, add:
   ```nginx
   types {
       application/wasm wasm;
   }
   ```

4. For Apache, add to `.htaccess`:
   ```apache
   AddType application/wasm .wasm
   ```

## Development Workflow

During development, keep the server running and:

```bash
# Terminal 1: Keep server running
python3 -m http.server 8000

# Terminal 2: Rebuild when you make changes
moon build --target wasm-gc

# Browser: Refresh the page (Ctrl+R or Cmd+R)
```

The browser will reload the Wasm module automatically on refresh.
