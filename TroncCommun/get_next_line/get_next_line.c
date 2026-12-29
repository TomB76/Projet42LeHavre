/* ************************************************************************** */
/*                                                                            */
/*                                                       :::      ::::::::    */
/*   get_next_line.c                                   :+:      :+:    :+:    */
/*                                                   +:+ +:+         +:+      */
/*   By: tobillet <tobillet@student.42lehavre.fr>  #+#  +:+       +#+         */
/*                                               +#+#+#+#+#+   +#+            */
/*   Created: 2026/11/02 14:20:57 by tobillet         #+#    #+#              */
/*   Updated: 2026/11/09 13:33:36 by tobillet        ###   ########.fr        */
/*                                                                            */
/* ************************************************************************** */

#include "get_next_line.h"

static char	*ft_clear(char **stash, char *line, char *rest)
{
	free(*stash);
	free(line);
	free(rest);
	*stash = NULL;
	return (NULL);
}

static char	*ft_strchr_delim(const char *s)
{
	while (*s)
	{
		if (*s == '\n')
			return ((char *) s);
		s++;
	}
	return (NULL);
}

static char	*ft_read_stash(int fd, char *stash, char *buf)
{
	char	*tmp;
	int		ret;

	ret = 1;
	while (ret > 0 && (!stash || !ft_strchr_delim(stash)))
	{
		ret = read(fd, buf, BUFFER_SIZE);
		if (ret <= 0)
			break ;
		buf[ret] = '\0';
		tmp = ft_strjoin(stash, buf);
		free(stash);
		if (!tmp)
			return (NULL);
		stash = tmp;
	}
	if (ret < 0)
	{
		free(stash);
		return (NULL);
	}
	return (stash);
}

/**
* @brief Extracts a line from the stash.
* @param stash The stash to extract the line from.
* @return The extracted line, or NULL if an error occurs.
*/

static char	*ft_extract(char **stash)
{
	char	*line;
	char	*rest;

	if (!**stash)
		return (ft_clear(stash, NULL, NULL));
	rest = ft_strchr_delim(*stash);
	if (!rest)
	{
		line = *stash;
		*stash = NULL;
		return (line);
	}
	line = ft_substr(*stash, 0, rest - *stash + 1);
	rest = ft_substr(*stash, rest - *stash + 1, ft_strlen(*stash));
	if (!line || !rest)
		return (ft_clear(stash, line, rest));
	free(*stash);
	*stash = rest;
	return (line);
}

/**
* @brief Reads a line from a file descriptor and returns it as a string.
*
* @param fd The file descriptor to read from.
* @return A string containing the line read from the file descriptor,
* or NULL if an error occurs or if the end of the file is reached.
*/

char	*get_next_line(int fd)
{
	static char	*stash;
	char		*buf;

	if (fd < 0 || BUFFER_SIZE <= 0)
		return (NULL);
	if (!stash)
		stash = ft_substr("", 0, 0);
	if (!stash)
		return (NULL);
	buf = malloc(BUFFER_SIZE + 1);
	if (!buf)
	{
		free(stash);
		stash = NULL;
		return (NULL);
	}
	stash = ft_read_stash(fd, stash, buf);
	free(buf);
	if (!stash)
		return (NULL);
	return (ft_extract(&stash));
}
/**
int	main(int argc, char **argv)
{
int		fd;
char	*line;
char	**lines;
char	**tmp;
size_t	count;
size_t	i;
size_t	j;

if (argc > 2)
{
printf("usage: %s [file]\n", argv[0]);
return (1);
}
fd = 0;
if (argc == 2)
{
fd = open(argv[1], O_RDONLY);
if (fd < 0)
{
perror(argv[1]);
return (1);
}
}
lines = NULL;
count = 0;
line = get_next_line(fd);
while (line)
{
printf("%s", line);
tmp = realloc(lines, sizeof(char *) * (count + 1));
if (!tmp)
{
free(line);
while (count > 0)
free(lines[--count]);
free(lines);
if (fd != 0)
close(fd);
return (1);
}
lines = tmp;
lines[count++] = line;
line = get_next_line(fd);
}
if (count > 0
&& lines[count - 1][ft_strlen(lines[count - 1]) - 1] != '\n')
printf("\n");
printf("\n");
i = 0;
while (i < count)
{
j = 0;
printf("[");
while (lines[i][j])
{
if (lines[i][j] == '\n')
printf("\\n");
else
printf("%c", lines[i][j]);
j++;
}
printf("]\n");
free(lines[i]);
i++;
}
free(lines);
if (fd != 0)
close(fd);
return (0);
}
*/
