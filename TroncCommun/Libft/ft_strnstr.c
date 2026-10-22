/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_strnstr.c                                      :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/20 10:53:11 by tobillet         #+#    #+#              */
/*   Updated: 2026/10/20 10:53:34 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "libft.h"

/**
* @brief Locates the first occurrence of a substring in a string.
* @param haystack The string to search in.
* @param needle The substring to search for.
* @param len The maximum number of characters to search.
* @return A pointer to the first occurrence of needle in haystack,
* or NULL if not found.
*/

char	*ft_strnstr(const char *haystack, const char *needle, size_t len)
{
	size_t	i;
	size_t	j;

	if (needle[0] == '\0')
		return ((char *) haystack);
	i = 0;
	while (i < len && haystack[i] != '\0')
	{
		j = 0;
		while (j < len - i && needle[j] != '\0' && haystack[i + j] == needle[j])
			j++;
		if (needle[j] == '\0')
			return ((char *) haystack + i);
		i++;
	}
	return (0);
}

/*
int	main(void)
{
	ft_putendl_fd(ft_strnstr("hello world", "world", 11), 1);
	return (0);
}
*/
