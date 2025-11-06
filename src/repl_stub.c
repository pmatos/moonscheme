// repl_stub.c - C FFI stub for reading from stdin
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "moonbit.h"

// Read a line from stdin, returns NULL on EOF
// Returns a MoonBit string (UTF-16)
void* moonbit_read_line() {
    char buffer[4096];

    if (fgets(buffer, sizeof(buffer), stdin) == NULL) {
        // EOF or error
        return NULL;
    }

    // Remove trailing newline if present
    size_t len = strlen(buffer);
    if (len > 0 && buffer[len-1] == '\n') {
        buffer[len-1] = '\0';
        len--;
    }

    // Create MoonBit string and convert UTF-8 to UTF-16
    // For ASCII chars, just extend to 16-bit
    moonbit_string_t result = moonbit_make_string_raw(len);
    for (size_t i = 0; i < len; i++) {
        result[i] = (uint16_t)(unsigned char)buffer[i];
    }

    return result;
}

// Print a single character without newline
void moonbit_print_char(uint32_t ch) {
    if (ch < 128) {
        putchar((int)ch);
    } else {
        // For non-ASCII, print as UTF-8
        if (ch < 0x800) {
            putchar(0xC0 | (ch >> 6));
            putchar(0x80 | (ch & 0x3F));
        } else if (ch < 0x10000) {
            putchar(0xE0 | (ch >> 12));
            putchar(0x80 | ((ch >> 6) & 0x3F));
            putchar(0x80 | (ch & 0x3F));
        } else {
            putchar(0xF0 | (ch >> 18));
            putchar(0x80 | ((ch >> 12) & 0x3F));
            putchar(0x80 | ((ch >> 6) & 0x3F));
            putchar(0x80 | (ch & 0x3F));
        }
    }
    fflush(stdout);
}
