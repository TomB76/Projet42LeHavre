*This project has been created as part of the 42 curriculum by tobillet.*

# ft_printf — 42 Le Havre

## Description

**ft_printf** is a reimplementation of the C standard library `printf`
function, built as a static library named `libftprintf.a`.

The goal is to understand how variadic functions work in C, how a format
string is parsed, and how values are converted and written to a file
descriptor. The library reproduces the behavior of the mandatory conversions
of `printf`, including its return value: the number of characters written to
standard output.

The implementation is built on top of the personal **Libft** library, which is
compiled into the same archive. It uses `write(2)`-based output helpers
(`ft_putchar_fd`, `ft_putstr_fd`, `ft_putnbr_fd`, `ft_strlen`) and performs no
dynamic allocation.

### Supported conversions

| Specifier | Argument type | Output |
| --- | --- | --- |
| `%c` | `int` (printed as `char`) | A single character. |
| `%s` | `char *` | A string; `NULL` is printed as `(null)`. |
| `%p` | `void *` | A pointer in lowercase hexadecimal with a `0x` prefix; `NULL` is printed as `(nil)`. |
| `%d` | `int` | A signed decimal integer. |
| `%i` | `int` | A signed decimal integer. |
| `%u` | `unsigned int` | An unsigned decimal integer. |
| `%x` | `unsigned int` | Lowercase hexadecimal. |
| `%X` | `unsigned int` | Uppercase hexadecimal. |
| `%%` | — | A literal percent sign. |

A `NULL` format string makes `ft_printf` return `-1`. An unsupported
conversion also stops the conversion and makes the call return `-1`.

### Project files

| File | Role |
| --- | --- |
| `ft_printf.c` | Entry point, format-string traversal and conversion dispatch. |
| `ft_print_hex.c` | Recursive hexadecimal conversion (`%x`, `%X`). |
| `ft_print_ptr.c` | Pointer formatting (`%p`), including the `(nil)` case. |
| `ft_printf_utils.c` | Character, string, signed, unsigned and length helpers. |
| `ft_printf.h` | Public prototypes and required includes. |
| `libft/` | Personal Libft, compiled into `libftprintf.a`. |
| `Makefile` | Builds the static library and provides the standard rules. |

## Instructions

### Compilation

The library is built from the `ft_printf` directory:

```sh
make
```

This produces `libftprintf.a` at the root of the project. The available rules
are:

- `all`: builds `libftprintf.a`;
- `clean`: removes object files;
- `fclean`: removes object files and `libftprintf.a`;
- `re`: runs `fclean` then `all`.

Compilation uses `cc` with `-Wall -Wextra -Werror`. Since the Libft sources
are archived together with the ft_printf sources, no separate `-lft` flag is
needed when linking.

### Usage

Include the header and link the archive. Example `main.c`:

```c
#include "ft_printf.h"

int	main(void)
{
	int	len;

	len = ft_printf("Hello %s: %d %i %u %x %X %c %% null=%p\n",
			"42", -42, 42, 42u, 255u, 255u, '!', (void *)0);
	ft_printf("returned=%d\n", len);
	return (0);
}
```

Compile and run from the project directory:

```sh
cc -Wall -Wextra -Werror -I. main.c -L. -lftprintf -o demo
./demo
```

Output:

```text
Hello 42: -42 42 42 ff FF ! % null=(nil)
returned=41
```

`ft_printf` writes to the standard output (`fd 1`), like `printf`.

### Checks

The code follows the 42 Norm and can be checked with:

```sh
norminette *.c *.h libft/*.c libft/*.h
```

Because the implementation performs no allocation, memory checks are mostly
relevant to the linked `libft` code:

```sh
valgrind --leak-check=full --show-leak-kinds=all ./demo
```

The output and return value of every supported conversion were also compared
with the libc `printf` using a local test harness, including edge cases such
as `NULL` strings, `NULL` pointers, `INT_MIN`, `UINT_MAX`, and zero.

## Algorithm and data structure

### Format-string parsing and dispatch

`ft_printf` receives the format string and the variable arguments. It checks
that the string is not `NULL`, initializes the argument list with `va_start`,
delegates the work to `ft_print_format`, and always calls `va_end` before
returning.

`ft_print_format` walks the format string once with an index. For each
position, `ft_put_next` does one of two things:

- if the character is not `%`, it writes it directly and reports one character
  printed;
- if it is `%`, it calls `conversion`, which advances the index and reads the
  conversion specifier that follows.

`conversion` fetches the next argument with `va_arg`, using the type required
by the specifier, and calls the corresponding helper. The helpers return the
number of bytes they wrote as a `size_t`; the result is accumulated in an
`int`, which is the value returned by `ft_printf`. If the format string is
`NULL` or a specifier is unknown, the function returns `-1`.

The dispatch is a short chain of `if` comparisons on the specifier character.
With only nine supported conversions, a function-pointer table would add
indirection and maintenance without making the code clearer or faster, so the
simpler structure was chosen. The parser is single-pass: each character of the
format string is examined exactly once, and each argument is consumed exactly
once.

### Number rendering

All numeric conversions use the same recursive idea: to print a number in base
`b`, first print the quotient `n / b`, then print the digit `n % b`. The
recursive call therefore handles the more significant digits, while the
current call emits the least significant one after it returns. This produces
the digits in the correct order, most significant first.

- `ft_puthex` selects the digit alphabet from a string literal
  (`"0123456789abcdef"` or `"0123456789ABCDEF"`), recurses on `n / 16`, then
  prints `base[n % 16]`.
- `ft_putunbr` applies the same scheme in base 10 to `unsigned int`.
- `ft_puthex_ptr` casts the pointer to `uintptr_t`, prints the `0x` prefix, and
  uses an equivalent base-16 recursion. A `NULL` pointer is handled separately
  and printed as `(nil)`.
- Signed integers are printed by Libft's `ft_putnbr_fd`. Because that function
  returns `void`, the number of characters is obtained separately with
  `ft_nbrlen`, which counts the digits and the optional minus sign.

`ft_nbrlen` does not negate its argument. It starts at one character and adds
one for a negative value, then divides while the value has at least two digits,
using the comparisons `n <= -10 || n >= 10`. This avoids the undefined behavior
that negating `INT_MIN` would cause.

### Data structures

The implementation deliberately uses almost no data structures:

- a `va_list` to traverse the variadic arguments;
- two constant string literals used as digit lookup tables;
- the call stack, used implicitly as a LIFO stack for the digits of a number.

There is no heap allocation, no output buffer, and no mutable global state.
Each helper writes directly to file descriptor 1 through the Libft functions.
The absence of dynamic allocation removes failure paths and memory-leak risks,
and keeps the library usable in constrained contexts.

### Complexity

Let `L` be the length of the format string and `d` the number of digits of a
converted number.

- Parsing the format string: `O(L)` time.
- Converting one number: `O(d)` time, with `d = O(log_b n)` for base `b`.
- Overall: `O(L + sum(d))` time.
- Auxiliary memory: `O(1)`, plus `O(d)` stack frames for the recursive number
  conversion.

The recursion depth is small and bounded by the type: at most 10 decimal
digits (plus the sign) for a 32-bit `int`, and at most 16 hexadecimal digits for
a 64-bit `uintptr_t`. This makes recursion safe here.

### Why this approach

Two alternatives were considered for number rendering:

1. **Allocate a buffer, fill it from the least significant digit, then print it
   in reverse.** This also runs in `O(d)` time but requires either a temporary
   buffer or a second pass, which the subject's constraints do not justify.
2. **Compute the highest power of the base, then extract digits from left to
   right.** This is iterative and allocation-free but needs an extra loop to
   find that power and additional care to avoid overflow.

The recursive method was kept because it expresses the base conversion
directly, needs no buffer, and automatically produces the digits in the right
order. The call stack provides exactly the storage that the algorithm requires.
Similarly, direct writes through Libft avoid buffering the whole output; a
buffered implementation would reduce the number of `write` calls but would add
state and complexity that are outside the scope of this project.

## Technical choices and limitations

- Output is written to standard output (`fd 1`), matching `printf`.
- The mandatory conversions are implemented; the bonus flags, field width and
  precision are not part of this implementation.
- The return value is an `int`, like `printf`, and no overflow check is
  performed on very large outputs.
- An unsupported conversion makes `ft_printf` return `-1`; libc `printf` would
  print the unknown specifier instead.
- The code is written in C following the 42 Norm, with one responsibility per
  file and short static helpers.

## Resources

Documentation and classic references used for this project:

- The official 42 **ft_printf** subject (conversions, return value, Norm).
- Linux manual pages: `man 3 printf`, `man 3 stdarg`, `man 3 va_start`,
  `man 3 write`.
- [cppreference — `printf`](https://en.cppreference.com/w/c/io/fprintf)
- [cppreference — variadic functions](https://en.cppreference.com/w/c/variadic)
- [C11 standard (N1570)](https://www.open-std.org/jtc1/sc22/wg14/www/docs/n1570.pdf),
  sections 7.16 (variadic arguments) and 7.21.6.1 (`printf`).
- [Wikipedia — printf format string](https://en.wikipedia.org/wiki/Printf_format_string)
- [Wikipedia — radix / positional numeral system](https://en.wikipedia.org/wiki/Radix)
- [42 Norminette](https://github.com/42School/norminette)
- [Valgrind user manual](https://valgrind.org/docs/manual/manual.html)

### Use of AI

AI was used as a programming assistant for:

- drafting and correcting this README.

Every function was compiled with `-Wall -Wextra -Werror`, run and validated by
the author, who remains responsible for the whole submission.