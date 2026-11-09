*This project has been created as part of the 42 curriculum by tobillet.*

# get_next_line — 42 Le Havre

## Description

**get_next_line** returns one line at a time from a file descriptor. Each call returns an allocated string containing the next line, `\n` included when present, or `NULL` at the end of the file or on error. The caller must free it.

The goal is to master **buffered input**: reading by blocks of `BUFFER_SIZE` bytes, keeping the bytes already read but not yet returned between two calls, and handling every allocation and error path without leaks. The function works with any positive `BUFFER_SIZE` (1 included), on files, `stdin` and pipes, and follows the 42 Norm using only `read`, `malloc` and `free`.

| Situation | Return value |
| --- | --- |
| Line ending with `\n` | Allocated string, `\n` included |
| Last line without `\n` | Allocated string, without `\n` |
| End of file | `NULL` |
| Bad fd, `BUFFER_SIZE <= 0`, read or allocation error | `NULL` |

A line is returned as soon as a `\n` is present in the data already read: the function never reads further than necessary, so it also works on a pipe that is still open.

| File | Role |
| --- | --- |
| `get_next_line.c` | `get_next_line`, read loop (`ft_read_stash`), extraction (`ft_extract`) |
| `get_next_line_utils.c` | `ft_strlen`, `ft_strchr`, `ft_strjoin`, `ft_substr` |
| `get_next_line.h` | Prototype, includes, default `BUFFER_SIZE` (42) |

## Instructions

There is no `Makefile`: compile the sources with your program.

```sh
cc -Wall -Wextra -Werror -D BUFFER_SIZE=42 \
	get_next_line.c get_next_line_utils.c main.c -o gnl
```

Without `-D BUFFER_SIZE`, the header defaults to 42. Both forms are required to compile.

Example `main.c`:

```c
#include "get_next_line.h"
#include <fcntl.h>
#include <stdio.h>

int	main(int argc, char **argv)
{
	int		fd;
	char	*line;

	if (argc != 2)
		return (1);
	fd = open(argv[1], O_RDONLY);
	if (fd < 0)
		return (1);
	line = get_next_line(fd);
	while (line)
	{
		printf("%s", line);
		free(line);
		line = get_next_line(fd);
	}
	close(fd);
	return (0);
}
```

Checks:

```sh
norminette get_next_line.c get_next_line_utils.c get_next_line.h
valgrind --leak-check=full --show-leak-kinds=all ./gnl sample.txt
bash test_gnl.sh          # all buffer sizes
bash test_gnl.sh 1 42     # selected buffer sizes
```

The local tester (`test_gnl.sh`, not part of the submission) compiles several `BUFFER_SIZE` values under AddressSanitizer and covers files, `stdin`, pipes, invalid fds, `read` errors and `malloc` failures.

## Algorithm and data structure

**The stash.** Bytes read but not yet returned are kept in a heap string called the stash, stored in a `static char *` local to `get_next_line`. A static local variable lives for the whole program but is not a global variable, as the subject requires. The stash is `NULL` (start, error, end of file), `""` (every byte read has been returned) or the beginning of the next line.

**One call:**

1. Return `NULL` if `fd < 0` or `BUFFER_SIZE <= 0`.
2. On the first call, allocate an empty stash with `ft_substr("", 0, 0)`.
3. Allocate a buffer of `BUFFER_SIZE + 1` bytes for the terminating `\0`.
4. `ft_read_stash`: while `read` returns more than 0 and the stash contains no `\n`, read a block, terminate it, append it to the stash with `ft_strjoin`, and free the old stash. A return of 0 stops the loop; a negative return frees the stash and returns `NULL`.
5. `ft_extract`: find the first `\n` with `ft_strchr`. Without one, the whole stash becomes the line and the static pointer is set to `NULL`. With one, `ft_substr` builds the line up to and including `\n`, a second `ft_substr` keeps the rest as the new stash, and the old stash is freed.
6. On any allocation failure, free everything alive and return `NULL`.

With `BUFFER_SIZE = 4` and a file `abc\ndef\n`: empty stash, read `"abc\n"`, line `"abc\n"`, stash `""`; read `"def\n"`, line `"def\n"`, stash `""`; then a read returning 0 on the empty stash frees it and returns `NULL`. A line longer than the buffer simply requires several reads before extraction.

**Why this approach.** Reading byte by byte would cost one system call per byte. Concatenating into a stash amortizes the reads over `BUFFER_SIZE` bytes, keeps the code short enough for the Norm (25 lines per function) and leaves exactly one allocation to own at any time. A linked list of chunks would avoid recopying the line (linear time per line) but needs nodes, a second structure and more error paths; that complexity is not justified here.

**Complexity.** With `B = BUFFER_SIZE` and `L` the line length: `ceil(L / B)` reads, each copying the growing stash, so `O(L² / B + L)` time per line, plus `O(L + B)` for extraction. For many short lines (`L ≤ B`), the total cost over `N` bytes is `O(N)`. Auxiliary memory is `O(L + B)`, plus the returned line.

## Limitations

- One static stash means one file descriptor at a time; the bonus (one stash per fd) is not implemented.
- The line is a C string: a `\0` byte inside the file would truncate it.
- After a read or allocation error, the stash is freed and `NULL` is returned: no leak, but the data of the current line is lost.
- The caller must free every returned line.

## Resources

- The official 42 **get_next_line** subject.
- `man 2 read`, `man 2 open`, `man 3 malloc`, `man 3 free`, `man 3 strchr`.
- [cppreference — memory management](https://en.cppreference.com/w/c/memory)
- [Linux man-pages](https://man7.org/linux/man-pages/)
- *The Linux Programming Interface*, M. Kerrisk — chapter 4 (file I/O).
- [Wikipedia — Newline](https://en.wikipedia.org/wiki/Newline), [Static variable](https://en.wikipedia.org/wiki/Static_variable)
- [42 Norminette](https://github.com/42School/norminette)
- [Valgrind manual](https://valgrind.org/docs/manual/manual.html), [AddressSanitizer](https://clang.llvm.org/docs/AddressSanitizer.html)

### Use of AI

AI helped review the code for edge cases and memory errors (invalid fds, `read` and `malloc` failures) and draft this README.

The algorithm and the code were written and validated by the author, who remains responsible for the submission.
