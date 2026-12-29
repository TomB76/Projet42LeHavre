/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_printf.c                                       :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/28 10:45:20 by tobillet         #+#    #+#              */
/*   Updated: 2026/11/02 10:10:49 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "ft_printf.h"

/**
* @brief Handles the conversion of format specifiers in the printf function.
*
* @param str The format string containing the conversion specifier.
* @param i Pointer to the current index in the format string.
* @param ap Pointer to the variable argument list.
* @return int The number of characters printed for the conversion.
*/

static int	conversion(const char *str, size_t *i, va_list *ap)
{
	(*i)++;
	if (str[*i] == 'c')
		return ((int) ft_print_char((char) va_arg(*ap, int)));
	if (str[*i] == 's')
		return ((int) ft_print_str(va_arg(*ap, char *)));
	if (str[*i] == 'd' || str[*i] == 'i')
		return ((int) ft_print_nbr(va_arg(*ap, int)));
	if (str[*i] == 'u')
		return ((int) ft_putunbr(va_arg(*ap, unsigned int)));
	if (str[*i] == 'x' || str[*i] == 'X')
		return ((int) ft_puthex(va_arg(*ap, unsigned int), str[*i]));
	if (str[*i] == 'p')
		return ((int) ft_putptr(va_arg(*ap, void *)));
	if (str[*i] == '%')
		return ((int) ft_print_char('%'));
	return (-1);
}

/**
* @brief Prints the current character or conversion.
*
* @param str The format string.
* @param i Pointer to the current index in the format string.
* @param ap Pointer to the variable argument list.
* @return int The number of characters printed, or -1 on error.
*/

static int	ft_put_next(const char *str, size_t *i, va_list *ap)
{
	if (str[*i] == '%')
		return (conversion(str, i, ap));
	ft_putchar_fd(str[*i], 1);
	return (1);
}

/**
* @brief Prints every character of the format string.
*
* @param str The format string.
* @param ap Pointer to the variable argument list.
* @return int The number of characters printed, or -1 on error.
*/

static int	ft_print_format(const char *str, va_list *ap)
{
	size_t	i;
	int		len;
	int		tmp;

	i = 0;
	len = 0;
	while (str[i])
	{
		tmp = ft_put_next(str, &i, ap);
		if (tmp < 0)
			return (-1);
		len += tmp;
		i++;
	}
	return (len);
}

/**
* @brief A custom implementation of the printf function
* that handles various format specifiers.
*
* @param str The format string containing the format specifiers.
* @param ... The variable arguments to be formatted and printed.
* @return int The number of characters printed.
*/

int	ft_printf(const char *str, ...)
{
	va_list	ap;
	int		len;

	if (!str)
		return (-1);
	va_start(ap, str);
	len = ft_print_format(str, &ap);
	va_end(ap);
	return (len);
}
