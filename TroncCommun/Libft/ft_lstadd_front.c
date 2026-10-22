/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_lstadd_front.c                                 :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/21 10:07:28 by tobillet         #+#    #+#              */
/*   Updated: 2026/10/21 10:07:41 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "libft.h"

/**
* @brief Adds a new node at the beginning of a linked list.
* @param lst A pointer to the pointer of the first node of the list.
* @param new The new node to be added at the beginning of the list.
*/

void	ft_lstadd_front(t_list **lst, t_list *new)
{
	if (lst && new)
	{
		new->next = *lst;
		*lst = new;
	}
}

/*
int	main(void)
{
	t_list	*lst;

	lst = ft_lstnew(ft_strdup("b"));
	ft_lstadd_front(&lst, ft_lstnew(ft_strdup("a")));
	ft_putendl_fd((char *)lst->content, 1);
	ft_lstclear(&lst, free);
	return (0);
}
*/
