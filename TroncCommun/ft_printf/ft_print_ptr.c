/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_print_ptr.c                                    :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/11/02 09:20:00 by tobillet         #+#    #+#              */
/*   Updated: 2026/11/02 09:20:00 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "ft_printf.h"

static size_t	ft_puthex_ptr(uintptr_t n)
{
	char	*base;
	size_t	len;

	base = "0123456789abcdef";
	len = 0;
	if (n >= 16)
		len += ft_puthex_ptr(n / 16);
	ft_putchar_fd(base[n % 16], 1);
	return (len + 1);
}

/**
* @brief Prints a pointer address in hexadecimal to the standard output.
*
* @param ptr The pointer to print.
* @return size_t The number of characters printed.
*/

size_t	ft_putptr(void *ptr)
{
	size_t	len;

	if (!ptr)
	{
		ft_putstr_fd("(nil)", 1);
		return (5);
	}
	ft_putstr_fd("0x", 1);
	len = ft_puthex_ptr((uintptr_t)ptr);
	return (len + 2);
}
