/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   ft_lstclear.c                                     :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/10/21 14:00:41 by tobillet         #+#    #+#              */
/*   Updated: 2026/10/21 14:01:15 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "libft.h"

/**
* @brief Deletes all nodes in a linked list and frees their memory.
*
* @param lst A pointer to the first node in the list.
* @param del A function pointer to a function that takes a void pointer
* and frees the memory associated with the content of each node.
* @return None
*/

void	ft_lstclear(t_list **lst, void (*del)(void *))
{
	t_list	*current;
	t_list	*next_node;

	if (!lst || !del)
		return ;
	current = *lst;
	while (current)
	{
		next_node = current->next;
		ft_lstdelone(current, del);
		current = next_node;
	}
	*lst = NULL;
}

/*
int	main(void)
{
	t_list	*lst;

	lst = ft_lstnew(ft_strdup("a"));
	ft_lstadd_back(&lst, ft_lstnew(ft_strdup("b")));
	ft_lstclear(&lst, free);
	ft_putnbr_fd(lst == NULL, 1);
	return (0);
}
*/
