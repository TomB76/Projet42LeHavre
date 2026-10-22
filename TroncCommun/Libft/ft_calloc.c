/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_calloc.c                                       :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/20 11:02:31 by tobillet         #+#    #+#              */
/*   Updated: 2026/10/20 11:02:57 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "libft.h"

/**
* @brief Allocates memory for an array of elements and initializes it to zero.
*
* This function allocates memory for an array of `count` elements, each of
* size `size`, and initializes the allocated memory to zero. It returns a
* pointer to the allocated memory, or NULL if the allocation fails.
*
* @param count The number of elements to allocate.
* @param size The size of each element in bytes.
* @return A pointer to the allocated memory, or NULL if the allocation fails.
*/

void	*ft_calloc(size_t count, size_t size)
{
	void	*ptr;
	size_t	total;

	if (size != 0 && count > ((size_t)-1) / size)
		return (NULL);
	total = count * size;
	ptr = malloc(total);
	if (!ptr)
		return (NULL);
	ft_bzero(ptr, total);
	return (ptr);
}

/*
int	main(void)
{
	char	*str;

	str = ft_calloc(4, 1);
	ft_putnbr_fd(str[0], 1);
	free(str);
	return (0);
}
*/
