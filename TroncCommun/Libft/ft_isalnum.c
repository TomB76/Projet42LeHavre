/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_isalnum.c                                      :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/19 14:58:45 by tobillet         #+#    #+#              */
/*   Updated: 2026/10/20 09:02:30 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "libft.h"

int	ft_isalnum(int alnum)
{
	return ((alnum >= 'A' && alnum <= 'Z')
		|| (alnum >= 'a' && alnum <= 'z')
		|| (alnum >= '0' && alnum <= '9'));
}

/*
int	main(void)
{
	if (!ft_isalnum('a') || !ft_isalnum('7') || ft_isalnum(' '))
		return (1);
	return (0);
}
*/
