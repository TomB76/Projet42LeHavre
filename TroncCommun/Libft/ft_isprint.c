/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_isprint.c                                      :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/19 15:12:52 by tobillet         #+#    #+#              */
/*   Updated: 2026/10/20 09:02:12 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "libft.h"

int	ft_isprint(int print)
{
	return (print >= 32 && print <= 126);
}

/*
int	main(void)
{
	if (!ft_isprint(' ') || ft_isprint('\n'))
		return (1);
	return (0);
}
*/
