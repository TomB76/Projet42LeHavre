/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_memcpy.c                                       :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/20 09:04:55 by tobillet         #+#    #+#              */
/*   Updated: 2026/10/20 10:32:18 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "libft.h"

/**
* @brief Copies n bytes from memory area src to memory area dst.
*
* @param dst Pointer to the destination memory area.
* @param src Pointer to the source memory area.
* @param num The number of bytes to copy.
* @return A pointer to the destination memory area dst.
*/

void	*ft_memcpy(void *dst, const void *src, size_t num)
{
	unsigned char	*d;
	unsigned char	*s;
	size_t			i;

	d = (unsigned char *) dst;
	s = (unsigned char *) src;
	i = 0;
	while (i < num)
	{
		d[i] = s[i];
		i++;
	}
	return (dst);
}

/*
int	main(void)
{
	char	dst[6];

	ft_memcpy(dst, "hello", 6);
	ft_putendl_fd(dst, 1);
	return (0);
}
*/
