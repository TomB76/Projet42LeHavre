/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_lstsize.c                                      :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/21 10:20:31 by tobillet         #+#    #+#              */
/*   Updated: 2026/10/21 10:24:00 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "libft.h"
/**
* @brief Counts the number of nodes in a linked list.
* @param lst A pointer to the first node of the list.
* @return The number of nodes in the list.
*
*/

int	ft_lstsize(t_list *lst)
{
	int	count;

	count = 0;
	while (lst)
	{
		count++;
		lst = lst->next;
	}
	return (count);
}

/*
int	main(void)
{
	t_list	*lst;

	lst = ft_lstnew("a");
	ft_lstadd_back(&lst, ft_lstnew("b"));
	ft_putnbr_fd(ft_lstsize(lst), 1);
	free(lst->next);
	free(lst);
	return (0);
}
*/
