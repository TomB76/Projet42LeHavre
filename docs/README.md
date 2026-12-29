*This project has been created as part of the 42 curriculum by tobillet.*

# Libft — 42 Le Havre

## Description

**Libft** est le premier projet du tronc commun de l'école 42. Son objectif est de
réimplémenter une partie de la bibliothèque standard C (`libc`) dans une
bibliothèque statique personnelle, `libft.a`, puis d'y ajouter des fonctions
utilitaires et une gestion de listes chaînées.

Ce projet permet de comprendre en profondeur le fonctionnement des chaînes de
caractères, de la mémoire, des allocations dynamiques et des pointeurs de
fonctions. La bibliothèque produite est réutilisée dans les projets suivants du
cursus (get_next_line, push_swap, minishell, etc.).

Le code se trouve dans le dossier [`TroncCommun/Libft`](TroncCommun/Libft). Il
respecte la Norme 42 : pas de variable globale, pas de `main` dans la
bibliothèque, uniquement les fonctions autorisées (`malloc`, `free`, `write`)
et des prototypes centralisés dans `libft.h`.

### Partie 1 — Réimplémentation de la libc

Fonctions dont le comportement reproduit celui de la bibliothèque standard.

| Fonction | Description |
| --- | --- |
| `ft_isalpha` | Vérifie si un caractère est alphabétique. |
| `ft_isdigit` | Vérifie si un caractère est un chiffre. |
| `ft_isalnum` | Vérifie si un caractère est alphanumérique. |
| `ft_isascii` | Vérifie si un caractère appartient à la table ASCII. |
| `ft_isprint` | Vérifie si un caractère est imprimable. |
| `ft_strlen` | Renvoie la longueur d'une chaîne. |
| `ft_memset` | Remplit `n` octets d'une zone mémoire avec un octet donné. |
| `ft_bzero` | Met à zéro `n` octets d'une zone mémoire. |
| `ft_memcpy` | Copie `n` octets entre deux zones mémoire non chevauchantes. |
| `ft_memmove` | Copie `n` octets en gérant le chevauchement des zones. |
| `ft_strlcpy` | Copie une chaîne avec une taille maximale et renvoie la longueur source. |
| `ft_strlcat` | Concatène deux chaînes avec une taille maximale et renvoie la longueur voulue. |
| `ft_toupper` | Convertit un caractère minuscule en majuscule. |
| `ft_tolower` | Convertit un caractère majuscule en minuscule. |
| `ft_strchr` | Localise la première occurrence d'un caractère dans une chaîne. |
| `ft_strrchr` | Localise la dernière occurrence d'un caractère dans une chaîne. |
| `ft_strncmp` | Compare au plus `n` caractères de deux chaînes. |
| `ft_memchr` | Recherche un octet dans une zone mémoire. |
| `ft_memcmp` | Compare deux zones mémoire sur `n` octets. |
| `ft_strnstr` | Recherche une sous-chaîne dans les `len` premiers caractères d'une chaîne. |
| `ft_atoi` | Convertit une chaîne en entier. |
| `ft_strdup` | Duplique une chaîne dans une nouvelle allocation. |
| `ft_calloc` | Alloue et initialise à zéro un tableau d'éléments. |

### Partie 2 — Fonctions supplémentaires

| Fonction | Description |
| --- | --- |
| `ft_substr` | Extrait et alloue une sous-chaîne. |
| `ft_strjoin` | Concatène deux chaînes dans une nouvelle allocation. |
| `ft_strtrim` | Supprime les caractères d'un ensemble au début et à la fin d'une chaîne. |
| `ft_split` | Découpe une chaîne en tableau de chaînes selon un délimiteur. |
| `ft_itoa` | Convertit un entier en chaîne allouée. |
| `ft_strmapi` | Applique une fonction à chaque caractère et renvoie une nouvelle chaîne. |
| `ft_striteri` | Applique une fonction à chaque caractère d'une chaîne sur place. |
| `ft_putchar_fd` | Écrit un caractère sur un descripteur de fichier. |
| `ft_putstr_fd` | Écrit une chaîne sur un descripteur de fichier. |
| `ft_putendl_fd` | Écrit une chaîne suivie d'un saut de ligne sur un descripteur de fichier. |
| `ft_putnbr_fd` | Écrit un entier sur un descripteur de fichier. |

### Partie 3 — Listes chaînées

La structure `t_list` est déclarée dans `libft.h` :

```c
typedef struct s_list
{
	void			*content;
	struct s_list	*next;
}	t_list;
```

| Fonction | Description |
| --- | --- |
| `ft_lstnew` | Alloue et initialise un nouveau nœud avec un contenu. |
| `ft_lstadd_front` | Ajoute un nœud en tête de liste. |
| `ft_lstsize` | Renvoie le nombre de nœuds d'une liste. |
| `ft_lstlast` | Renvoie le dernier nœud d'une liste. |
| `ft_lstadd_back` | Ajoute un nœud en fin de liste. |
| `ft_lstdelone` | Libère le contenu et le nœud d'un élément via une fonction `del`. |
| `ft_lstclear` | Supprime et libère tous les nœuds d'une liste. |
| `ft_lstiter` | Applique une fonction au contenu de chaque nœud. |
| `ft_lstmap` | Crée une nouvelle liste à partir des résultats d'une fonction appliquée à chaque nœud. |

Toutes les fonctions qui allouent renvoient `NULL` en cas d'échec et les
fonctions de parcours gèrent proprement les listes vides ou les pointeurs
`NULL`. `ft_lstmap` libère la liste partiellement construite si une allocation
échoue.

## Instructions

### Compilation

La bibliothèque se compile depuis le dossier du projet :

```sh
cd TroncCommun/Libft
make
```

La commande produit `libft.a` à la racine du dossier. Le `Makefile` expose les
règles suivantes :

- `all` : compile la bibliothèque statique ;
- `clean` : supprime les fichiers objets (`.o`) ;
- `fclean` : supprime les objets et `libft.a` ;
- `re` : relance `fclean` puis `all`.

La compilation utilise `cc` avec les options `-Wall -Wextra -Werror`.

### Utilisation

La bibliothèque ne contient pas de `main` : elle s'inclut et se lie à un
programme. Depuis `TroncCommun/Libft` :

```sh
cc -Wall -Wextra -Werror -I. main.c -L. -lft -o programme
./programme
```

Exemple d'utilisation des listes chaînées :

```c
#include "libft.h"

static void	print_content(void *content)
{
	ft_putendl_fd((char *)content, 1);
}

int	main(void)
{
	t_list	*list;

	list = ft_lstnew(ft_strdup("premier"));
	ft_lstadd_back(&list, ft_lstnew(ft_strdup("deuxieme")));
	ft_lstiter(list, print_content);
	ft_lstclear(&list, free);
	return (0);
}
```

### Vérifications

```sh
cd TroncCommun/Libft
norminette *.c *.h
```

Les fonctions qui allouent peuvent être contrôlées avec Valgrind :

```sh
valgrind --leak-check=full --show-leak-kinds=all ./programme
```

## Ressources

Documentation et références classiques utilisées pour le projet :

- Le sujet officiel **Libft** de l'école 42 (règles, fonctions et Norme).
- Les pages de manuel Linux : `man 3 isalpha`, `man 3 memmove`,
  `man 3 strlcpy`, `man 3 malloc`, etc.
- [cppreference — C standard library](https://en.cppreference.com/w/c)
- [POSIX / OpenBSD `strlcpy`, `strlcat`](https://man.openbsd.org/strlcpy.3)
- [Norminette 42](https://github.com/42School/norminette)
- [Valgrind — manuel d'utilisation](https://valgrind.org/docs/manual/manual.html)
- [Wikipédia — Liste chaînée](https://fr.wikipedia.org/wiki/Liste_cha%C3%AEn%C3%A9e)

### Utilisation de l'IA

L'IA a été utilisée comme assistant de programmation pour :

- des relectures et corrections ponctuelles du code : débogage, conformité à la
  Norme 42 et recherche de fuites mémoire.

Les fonctions livrées ont été compilées, exécutées et validées par l'auteur,
qui reste responsable de l'ensemble du rendu.

## Site de documentation

Le dossier [`cours`](cours) contient un site statique sans dépendance qui
regroupe les fiches du tronc commun : notions de C, les 43 fonctions de la
Libft, ft_printf, get_next_line, push_swap, les notions de Python (avec un
lexique des termes techniques) et les modules Python 00, 01, 02, 03, 04 et
05 bis.

Ouvrir [`cours/index.html`](cours/index.html) directement dans un navigateur :
le site fonctionne en `file://`, sans serveur ni build.
