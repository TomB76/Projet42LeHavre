/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_printf.h                                       :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/28 10:45:52 by tobillet         #+#    #+#              */
/*   Updated: 2026/11/02 09:28:01 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#ifndef FT_PRINTF_H
# define FT_PRINTF_H

# include <unistd.h>
# include <stdarg.h>
# include "libft/libft.h"

int		ft_printf(const char *format, ...);
size_t	ft_puthex(unsigned int n, char format);
size_t	ft_putptr(void *ptr);
size_t	ft_nbrlen(int n);
size_t	ft_putunbr(unsigned int n);
size_t	ft_print_char(char c);
size_t	ft_print_str(char *s);
size_t	ft_print_nbr(int n);

#endif
