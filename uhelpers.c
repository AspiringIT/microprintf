//---------------------------------------------------
// Helper functions for uprintf.  Logic to print
// various kinds of output using nothing from the
// standard library except `putchar()`.
//---------------------------------------------------
#include <stdint.h>

// All we will use from this is `putchar()`
#include <stdio.h>

// Print all the characters from the string pointed to by <string>
void uprintf_puts(const char *string) { //%s
    while (*string != '\0') {
        putchar(*string++);
    }
}

// Print <number> in hexadecimal
// E.g., uprintf_putx(42) --> 2a
void uprintf_putx(uint64_t number) {
    const char hex_digits[16] = "0123456789abcdef";
    char output[17] = { 0 };
	int i;
    for (i = 15; i >= 0 && number > 0; --i) {
        output[i] = hex_digits[number % 16];
        number /= 16;
    }
    for (++i; i < 16; ++i) {
        putchar(output[i]);
    }
}

// Prints <number> in decimal (assuming unsigned semantics)
// E.g., uprintf_putu(42) --> 42
void uprintf_putu(uint64_t number) {
    // Base case: if the number is less than 10 (should never be above 10 as it is base-10 [0-9])
    if (number < 10) {
        putchar('0' + number);
        return;
    }

    // Recursive case: print the higher digits first
    uprintf_putu(number / 10);

    // Print the last digit
    putchar('0' + (number % 10));
}

// Print <number> in decimal (assuming signed semantics)
// E.g., uprintf_putd(-42) --> -42
void uprintf_putd(int64_t number) {
    if (number < 0) {
        putchar('-');
        number *= -1;
    }
    uprintf_putu(number);
}

// Print <number> as binary digits ('0' or '1')
// E.g., uprintf_putb(42) --> 101010
void uprintf_putb(uint64_t number) {
    // Initialize the loop variable to 63 for 64-bit numbers
    int i = 63;
    // Flag to track leading zeros, initially set to 1 (true)
    int leading_zero = 1;

    // Loop through each bit from the most significant bit (MSB) to the least significant bit (LSB)
    while (i >= 0) {
        // Check if the current bit is '1' by right-shifting the number by 'i' positions
        // and performing a bitwise AND with 1
        if ((number >> i) & 1) {
            // If the current bit is '1', set the leading_zero flag to 0 (false)
            leading_zero = 0;
        }
        // If the leading_zero flag is 0 (false), print the current bit
        if (!leading_zero) {
            // Print '1' if the current bit is '1', otherwise print '0'
            putchar((number >> i) & 1 ? '1' : '0');
        }
        // Decrement the loop variable to move to the next bit
        i--;
    }

    // If the number is zero (leading_zero flag is still 1), print a single '0'
    if (leading_zero) {
        putchar('0');
    }

    }
