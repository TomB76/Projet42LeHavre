*This project has been created as part of the 42 curriculum by tobillet.*

# Libft — 42 Le Havre

## Description

**Libft** is the first project of the 42 common core. Its goal is to reimplement
part of the C standard library (`libc`) as a personal static library,
`libft.a`, and then add utility functions and linked-list handling.

The project builds a deeper understanding of strings, memory, dynamic
allocation and function pointers. The resulting library is reused in later
projects of the curriculum (get_next_line, push_swap, minishell, etc.).

The code lives in this directory. It follows the 42 Norm: no global variables,
no `main` in the library, only the allowed functions (`malloc`, `free`,
`write`), and all prototypes centralized in `libft.h`.

### Part 1 — libc reimplementation

Functions whose behavior mirrors the standard library.

| Function | Description |
| --- | --- |
| `ft_isalpha` | Checks whether a character is alphabetic. |
| `ft_isdigit` | Checks whether a character is a digit. |
| `ft_isalnum` | Checks whether a character is alphanumeric. |
| `ft_isascii` | Checks whether a character belongs to the ASCII table. |
| `ft_isprint` | Checks whether a character is printable. |
| `ft_strlen` | Returns the length of a string. |
| `ft_memset` | Fills `n` bytes of a memory area with a given byte. |
| `ft_bzero` | Sets `n` bytes of a memory area to zero. |
| `ft_memcpy` | Copies `n` bytes between two non-overlapping memory areas. |
| `ft_memmove` | Copies `n` bytes while handling overlapping areas. |
| `ft_strlcpy` | Copies a string with a maximum size and returns the source length. |
| `ft_strlcat` | Concatenates two strings with a maximum size and returns the intended length. |
| `ft_toupper` | Converts a lowercase character to uppercase. |
| `ft_tolower` | Converts an uppercase character to lowercase. |
| `ft_strchr` | Finds the first occurrence of a character in a string. |
| `ft_strrchr` | Finds the last occurrence of a character in a string. |
| `ft_strncmp` | Compares at most `n` characters of two strings. |
| `ft_memchr` | Searches for a byte in a memory area. |
| `ft_memcmp` | Compares two memory areas over `n` bytes. |
| `ft_strnstr` | Searches for a substring within the first `len` characters of a string. |
| `ft_atoi` | Converts a string to an integer. |
| `ft_strdup` | Duplicates a string in a new allocation. |
| `ft_calloc` | Allocates and zero-initializes an array of elements. |

### Part 2 — Additional functions

| Function | Description |
| --- | --- |
| `ft_substr` | Extracts and allocates a substring. |
| `ft_strjoin` | Concatenates two strings in a new allocation. |
| `ft_strtrim` | Removes characters from a set at both ends of a string. |
| `ft_split` | Splits a string into an array of strings using a delimiter. |
| `ft_itoa` | Converts an integer into an allocated string. |
| `ft_strmapi` | Applies a function to each character and returns a new string. |
| `ft_striteri` | Applies a function to each character of a string in place. |
| `ft_putchar_fd` | Writes a character to a file descriptor. |
| `ft_putstr_fd` | Writes a string to a file descriptor. |
| `ft_putendl_fd` | Writes a string followed by a newline to a file descriptor. |
| `ft_putnbr_fd` | Writes an integer to a file descriptor. |

### Part 3 — Linked lists

The `t_list` structure is declared in `libft.h`:

```c
typedef struct s_list
{
	void			*content;
	struct s_list	*next;
}	t_list;
```

| Function | Description |
| --- | --- |
| `ft_lstnew` | Allocates and initializes a new node with content. |
| `ft_lstadd_front` | Adds a node at the front of a list. |
| `ft_lstsize` | Returns the number of nodes in a list. |
| `ft_lstlast` | Returns the last node of a list. |
| `ft_lstadd_back` | Adds a node at the end of a list. |
| `ft_lstdelone` | Frees a node's content and the node itself using a `del` function. |
| `ft_lstclear` | Deletes and frees every node of a list. |
| `ft_lstiter` | Applies a function to the content of each node. |
| `ft_lstmap` | Builds a new list from the results of a function applied to each node. |

Every allocating function returns `NULL` on failure, and traversal functions
handle empty lists and `NULL` pointers safely. `ft_lstmap` frees the partially
built list if an allocation fails.

## Instructions

### Compilation

The library is built from this directory:

```sh
make
```

This produces `libft.a` at the root of the project directory. The `Makefile`
provides the following rules:

- `all`: builds the static library;
- `clean`: removes object files (`.o`);
- `fclean`: removes object files and `libft.a`;
- `re`: runs `fclean` then `all`.

Compilation uses `cc` with `-Wall -Wextra -Werror`.

### Usage

The library has no `main`: it is included and linked into a program. From this
directory:

```sh
cc -Wall -Wextra -Werror -I. main.c -L. -lft -o program
./program
```

Example using linked lists:

```c
#include "libft.h"

static void	print_content(void *content)
{
	ft_putendl_fd((char *)content, 1);
}

int	main(void)
{
	t_list	*list;

	list = ft_lstnew(ft_strdup("first"));
	ft_lstadd_back(&list, ft_lstnew(ft_strdup("second")));
	ft_lstiter(list, print_content);
	ft_lstclear(&list, free);
	return (0);
}
```

### Checks

```sh
norminette *.c *.h
```

Functions that allocate memory can be checked with Valgrind:

```sh
valgrind --leak-check=full --show-leak-kinds=all ./program
```

## Resources

Documentation and classic references used for this project:

- The official 42 **Libft** subject (rules, functions and Norm).
- Linux manual pages: `man 3 isalpha`, `man 3 memmove`, `man 3 strlcpy`,
  `man 3 malloc`, etc.
- [cppreference — C standard library](https://en.cppreference.com/w/c)
- [POSIX / OpenBSD `strlcpy`, `strlcat`](https://man.openbsd.org/strlcpy.3)
- [42 Norminette](https://github.com/42School/norminette)
- [Valgrind user manual](https://valgrind.org/docs/manual/manual.html)
- [Wikipedia — Linked list](https://en.wikipedia.org/wiki/Linked_list)

### Use of AI

AI was used as a programming assistant for:

- occasional code reviews and fixes: debugging, compliance with the 42 Norm
  and memory-leak investigation.

Every delivered function was compiled, run and validated by the author, who
remains responsible for the whole submission.
