/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_printf_utils.c                                 :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/11/02 09:20:00 by tobillet         #+#    #+#              */
/*   Updated: 2026/11/02 11:00:00 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "ft_printf.h"

/**
* @brief Returns the number of characters needed to print an integer.
*
* @param n The integer to measure.
* @return size_t The number of characters.
*/

size_t	ft_nbrlen(int n)
{
	size_t	len;

	len = 1;
	if (n < 0)
		len++;
	while (n <= -10 || n >= 10)
	{
		n /= 10;
		len++;
	}
	return (len);
}

/**
* @brief Prints an unsigned integer to the standard output.
*
* @param n The unsigned integer to print.
* @return size_t The number of characters printed.
*/

size_t	ft_putunbr(unsigned int n)
{
	size_t	len;

	len = 0;
	if (n >= 10)
		len += ft_putunbr(n / 10);
	ft_putchar_fd('0' + (n % 10), 1);
	return (len + 1);
}

/**
* @brief Prints a character to the standard output.
*
* @param c The character to print.
* @return size_t The number of characters printed.
*/

size_t	ft_print_char(char c)
{
	ft_putchar_fd(c, 1);
	return (1);
}

/**
* @brief Prints a string to the standard output.
*
* @param s The string to print.
* @return size_t The number of characters printed.
*/

size_t	ft_print_str(char *s)
{
	if (!s)
		s = "(null)";
	ft_putstr_fd(s, 1);
	return (ft_strlen(s));
}

/**
* @brief Prints a signed integer to the standard output.
*
* @param n The integer to print.
* @return size_t The number of characters printed.
*/

size_t	ft_print_nbr(int n)
{
	ft_putnbr_fd(n, 1);
	return (ft_nbrlen(n));
}
