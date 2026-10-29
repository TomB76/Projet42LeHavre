# Libft — Prototypes et descriptions

Documentation de toutes les fonctions déclarées dans `libft.h`, avec leur commentaire traduit en français.

## Sommaire

- [Partie 1 — Fonctions de la libc](#partie-1--fonctions-de-la-libc)
- [Partie 2 — Fonctions supplémentaires](#partie-2--fonctions-supplémentaires)
- [Partie 3 — Listes chaînées](#partie-3--listes-chaînées)

---

## Partie 1 — Fonctions de la libc

### ft_isalpha

```c
/**
 * @brief Vérifie si un caractère est alphabétique.
 * @param c Le caractère à vérifier.
 * @return Une valeur non nulle si le caractère est une lettre, 0 sinon.
 */
int	ft_isalpha(int c);
```

### ft_isdigit

```c
/**
 * @brief Vérifie si un caractère est un chiffre.
 * @param c Le caractère à vérifier.
 * @return Une valeur non nulle si le caractère est un chiffre, 0 sinon.
 */
int	ft_isdigit(int c);
```

### ft_isalnum

```c
/**
 * @brief Vérifie si un caractère est alphanumérique (lettre ou chiffre).
 * @param c Le caractère à vérifier.
 * @return Une valeur non nulle si le caractère est alphanumérique, 0 sinon.
 */
int	ft_isalnum(int c);
```

### ft_isascii

```c
/**
 * @brief Vérifie si un caractère appartient à la table ASCII.
 * @param c Le caractère à vérifier.
 * @return Une valeur non nulle si le caractère appartient à l'ASCII, 0 sinon.
 */
int	ft_isascii(int c);
```

### ft_isprint

```c
/**
 * @brief Vérifie si un caractère est imprimable.
 * @param c Le caractère à vérifier.
 * @return Une valeur non nulle si le caractère est imprimable, 0 sinon.
 */
int	ft_isprint(int c);
```

### ft_strlen

```c
/**
 * @brief Calcule la longueur d'une chaîne de caractères.
 * @param s La chaîne de caractères à mesurer.
 * @return Le nombre de caractères qui précèdent le caractère nul terminateur.
 */
size_t	ft_strlen(const char *s);
```

### ft_memset

```c
/**
 * @brief Remplit les n premiers octets de la zone mémoire pointée par s
 * avec l'octet constant c.
 *
 * @param s Un pointeur vers la zone mémoire à remplir.
 * @param c L'octet constant à utiliser pour le remplissage.
 * @param n Le nombre d'octets à remplir.
 * @return Un pointeur vers la zone mémoire s.
 */
void	*ft_memset(void *s, int c, size_t n);
```

### ft_bzero

```c
/**
 * @brief Met à zéro les n premiers octets de la zone mémoire pointée par s.
 *
 * Cette fonction met à zéro les n premiers octets de la zone mémoire pointée
 * par s. Elle est équivalente à un appel à memset(s, 0, n).
 *
 * @param s Un pointeur vers la zone mémoire à mettre à zéro.
 * @param n Le nombre d'octets à mettre à zéro.
 */
void	ft_bzero(void *s, size_t n);
```

### ft_memcpy

```c
/**
 * @brief Copie n octets de la zone mémoire src vers la zone mémoire dest.
 *
 * @param dest Un pointeur vers la zone mémoire de destination.
 * @param src Un pointeur vers la zone mémoire source.
 * @param n Le nombre d'octets à copier.
 * @return Un pointeur vers la zone mémoire de destination dest.
 */
void	*ft_memcpy(void *dest, const void *src, size_t n);
```

### ft_memmove

```c
/**
 * @brief Copie n octets de la zone mémoire src vers la zone mémoire dest.
 * Les zones mémoire peuvent se chevaucher.
 *
 * @param dest Un pointeur vers la zone mémoire de destination.
 * @param src Un pointeur vers la zone mémoire source.
 * @param n Le nombre d'octets à copier.
 * @return Un pointeur vers la zone mémoire de destination dest.
 */
void	*ft_memmove(void *dest, const void *src, size_t n);
```

### ft_strlcpy

```c
/**
 * @brief Copie jusqu'à size - 1 caractères de la chaîne src vers dst,
 * en terminant le résultat par un caractère nul si size n'est pas nul.
 *
 * @param dst Le tampon de destination dans lequel la chaîne sera copiée.
 * @param src La chaîne source à copier.
 * @param size La taille du tampon de destination.
 * @return La longueur totale de la chaîne que la fonction a cherché à créer
 * (la longueur de src).
 */
size_t	ft_strlcpy(char *dst, const char *src, size_t size);
```

### ft_strlcat

```c
/**
 * @brief Concatène deux chaînes de caractères, avec une longueur maximale.
 * @param dst La chaîne de destination.
 * @param src La chaîne source.
 * @param size La longueur maximale de la chaîne de destination.
 * @return La longueur totale de la chaîne qui aurait été créée s'il y avait
 * eu assez de place.
 */
size_t	ft_strlcat(char *dst, const char *src, size_t size);
```

### ft_toupper

```c
/**
 * @brief Convertit un caractère en majuscule.
 * @param c Le caractère à convertir.
 * @return La version majuscule du caractère, ou le caractère d'origine
 * s'il ne s'agit pas d'une lettre minuscule.
 */
int	ft_toupper(int c);
```

### ft_tolower

```c
/**
 * @brief Convertit un caractère en minuscule.
 * @param c Le caractère à convertir.
 * @return La version minuscule du caractère, ou le caractère d'origine
 * s'il ne s'agit pas d'une lettre majuscule.
 */
int	ft_tolower(int c);
```

### ft_strchr

```c
/**
 * @brief Localise la première occurrence d'un caractère dans une chaîne.
 * @param s La chaîne dans laquelle effectuer la recherche.
 * @param c Le caractère à rechercher.
 * @return Un pointeur vers la première occurrence du caractère dans la chaîne,
 * ou NULL si le caractère n'est pas trouvé.
 */
char	*ft_strchr(const char *s, int c);
```

### ft_strrchr

```c
/**
 * @brief Localise la dernière occurrence d'un caractère dans une chaîne.
 * @param s La chaîne dans laquelle effectuer la recherche.
 * @param c Le caractère à rechercher.
 * @return Un pointeur vers la dernière occurrence du caractère dans la chaîne,
 * ou NULL si le caractère n'est pas trouvé.
 */
char	*ft_strrchr(const char *s, int c);
```

### ft_strncmp

```c
/**
 * @brief Compare deux chaînes jusqu'à un nombre donné de caractères.
 * @param s1 La première chaîne à comparer.
 * @param s2 La seconde chaîne à comparer.
 * @param n Le nombre maximal de caractères à comparer.
 * @return Un entier inférieur, égal ou supérieur à zéro si s1 est
 * respectivement inférieure, égale ou supérieure à s2.
 */
int	ft_strncmp(const char *s1, const char *s2, size_t n);
```

### ft_memchr

```c
/**
 * @brief Recherche la première occurrence d'un caractère dans un bloc mémoire.
 * @param s Le bloc mémoire dans lequel effectuer la recherche.
 * @param c Le caractère à rechercher.
 * @param n Le nombre d'octets dans lesquels effectuer la recherche.
 * @return Un pointeur vers la première occurrence du caractère,
 * ou NULL si le caractère n'est pas trouvé.
 */
void	*ft_memchr(const void *s, int c, size_t n);
```

### ft_memcmp

```c
/**
 * @brief Compare deux zones mémoire.
 * @param s1 La première zone mémoire.
 * @param s2 La seconde zone mémoire.
 * @param n Le nombre d'octets à comparer.
 * @return Un entier inférieur, égal ou supérieur à zéro si les n premiers
 * octets de s1 sont respectivement inférieurs, identiques ou supérieurs
 * aux n premiers octets de s2.
 */
int	ft_memcmp(const void *s1, const void *s2, size_t n);
```

### ft_strnstr

```c
/**
 * @brief Localise la première occurrence d'une sous-chaîne dans une chaîne.
 * @param big La chaîne dans laquelle effectuer la recherche.
 * @param little La sous-chaîne à rechercher.
 * @param len Le nombre maximal de caractères à examiner.
 * @return Un pointeur vers la première occurrence de little dans big,
 * ou NULL si la sous-chaîne n'est pas trouvée.
 */
char	*ft_strnstr(const char *big, const char *little, size_t len);
```

### ft_atoi

```c
/**
 * @brief Convertit une chaîne de caractères en entier.
 * @param nptr La chaîne de caractères à convertir.
 * @return La valeur entière de la chaîne.
 */
int	ft_atoi(const char *nptr);
```

---

## Partie 2 — Fonctions supplémentaires

### ft_strdup

```c
/**
 * @brief Crée une copie d'une chaîne de caractères.
 * @param s La chaîne de caractères à dupliquer.
 * @return Un pointeur vers la chaîne nouvellement allouée,
 * ou NULL si l'allocation échoue.
 */
char	*ft_strdup(const char *s);
```

### ft_calloc

```c
/**
 * @brief Alloue de la mémoire pour un tableau d'éléments et l'initialise à zéro.
 *
 * Cette fonction alloue de la mémoire pour un tableau de `nmemb` éléments,
 * chacun de taille `size`, et initialise la mémoire allouée à zéro. Elle
 * renvoie un pointeur vers la mémoire allouée, ou NULL si l'allocation échoue.
 *
 * @param nmemb Le nombre d'éléments à allouer.
 * @param size La taille de chaque élément en octets.
 * @return Un pointeur vers la mémoire allouée, ou NULL si l'allocation échoue.
 */
void	*ft_calloc(size_t nmemb, size_t size);
```

### ft_substr

```c
/**
 * @brief Alloue et renvoie une sous-chaîne de la chaîne 's'.
 *
 * Cette fonction alloue de la mémoire pour une nouvelle chaîne qui est une
 * sous-chaîne de 's', en commençant à l'index 'start' et avec une longueur
 * maximale de 'len'. La chaîne résultante est terminée par un caractère nul.
 *
 * @param s La chaîne à partir de laquelle créer la sous-chaîne.
 * @param start L'index du premier caractère à inclure dans la sous-chaîne.
 * @param len Le nombre maximal de caractères à inclure dans la sous-chaîne.
 * @return Un pointeur vers la sous-chaîne nouvellement allouée,
 * ou NULL si l'allocation échoue.
 */
char	*ft_substr(char const *s, unsigned int start, size_t len);
```

### ft_strjoin

```c
/**
 * @brief Concatène deux chaînes de caractères dans une nouvelle chaîne.
 * @param s1 La première chaîne à concaténer.
 * @param s2 La seconde chaîne à concaténer.
 * @return Un pointeur vers la chaîne nouvellement allouée contenant la
 * concaténation de s1 et s2, ou NULL si l'allocation échoue.
 */
char	*ft_strjoin(char const *s1, char const *s2);
```

### ft_strtrim

```c
/**
 * @brief Supprime des caractères au début et à la fin d'une chaîne.
 * @param s1 La chaîne à nettoyer.
 * @param set L'ensemble des caractères à supprimer.
 * @return Un pointeur vers la chaîne nettoyée nouvellement allouée,
 * ou NULL si l'allocation échoue.
 */
char	*ft_strtrim(char const *s1, char const *set);
```

### ft_split

```c
/**
 * @brief Découpe une chaîne en un tableau de chaînes selon un délimiteur.
 * @param s La chaîne à découper.
 * @param c Le caractère délimiteur utilisé pour découper la chaîne.
 * @return Un pointeur vers le tableau de chaînes, ou NULL si l'allocation
 * échoue.
 */
char	**ft_split(char const *s, char c);
```

### ft_itoa

```c
/**
 * @brief Convertit un entier en chaîne de caractères.
 * @param n L'entier à convertir.
 * @return Un pointeur vers la chaîne résultante, ou NULL si l'allocation
 * échoue.
 */
char	*ft_itoa(int n);
```

### ft_strmapi

```c
/**
 * @brief Applique une fonction à chaque caractère d'une chaîne,
 * en créant une nouvelle chaîne.
 * @param s La chaîne d'entrée.
 * @param f La fonction à appliquer à chaque caractère, prenant l'index et
 * le caractère en arguments.
 * @return Un pointeur vers la chaîne nouvellement allouée résultant de
 * l'application de f, ou NULL si l'allocation échoue.
 */
char	*ft_strmapi(char const *s, char (*f)(unsigned int, char));
```

### ft_striteri

```c
/**
 * @brief Applique une fonction à chaque caractère d'une chaîne,
 * en modifiant la chaîne sur place.
 * @param s La chaîne à modifier.
 * @param f La fonction à appliquer à chaque caractère, prenant l'index et
 * le caractère en arguments.
 */
void	ft_striteri(char *s, void (*f)(unsigned int, char *));
```

### ft_putchar_fd

```c
/**
 * @brief Écrit un caractère sur un descripteur de fichier.
 * @param c Le caractère à écrire.
 * @param fd Le descripteur de fichier sur lequel écrire.
 */
void	ft_putchar_fd(char c, int fd);
```

### ft_putstr_fd

```c
/**
 * @brief Écrit une chaîne de caractères sur un descripteur de fichier.
 * @param s La chaîne à écrire.
 * @param fd Le descripteur de fichier sur lequel écrire.
 */
void	ft_putstr_fd(char *s, int fd);
```

### ft_putendl_fd

```c
/**
 * @brief Écrit une chaîne de caractères suivie d'un saut de ligne sur un
 * descripteur de fichier.
 * @param s La chaîne à écrire.
 * @param fd Le descripteur de fichier sur lequel écrire.
 */
void	ft_putendl_fd(char *s, int fd);
```

### ft_putnbr_fd

```c
/**
 * @brief Écrit un entier sur un descripteur de fichier.
 * @param n L'entier à écrire.
 * @param fd Le descripteur de fichier sur lequel écrire.
 */
void	ft_putnbr_fd(int n, int fd);
```

---

## Partie 3 — Listes chaînées

### Structure

```c
typedef struct s_list
{
	void			*content;
	struct s_list	*next;
}	t_list;
```

### ft_lstnew

```c
/**
 * @brief Alloue et initialise un nouveau nœud de liste avec le contenu donné.
 * @param content Le contenu à stocker dans le nouveau nœud.
 * @return Un pointeur vers le nœud de liste nouvellement créé,
 * ou NULL si l'allocation échoue.
 */
t_list	*ft_lstnew(void *content);
```

### ft_lstadd_front

```c
/**
 * @brief Ajoute un nouveau nœud au début d'une liste chaînée.
 * @param lst Un pointeur vers le pointeur du premier nœud de la liste.
 * @param new Le nouveau nœud à ajouter au début de la liste.
 */
void	ft_lstadd_front(t_list **lst, t_list *new);
```

### ft_lstsize

```c
/**
 * @brief Compte le nombre de nœuds d'une liste chaînée.
 * @param lst Un pointeur vers le premier nœud de la liste.
 * @return Le nombre de nœuds de la liste.
 */
int	ft_lstsize(t_list *lst);
```

### ft_lstlast

```c
/**
 * @brief Renvoie le dernier nœud d'une liste chaînée.
 *
 * Cette fonction parcourt la liste chaînée à partir du nœud donné et renvoie
 * un pointeur vers le dernier nœud de la liste. Si la liste est vide, elle
 * renvoie NULL.
 *
 * @param lst Un pointeur vers le premier nœud de la liste chaînée.
 * @return Un pointeur vers le dernier nœud de la liste chaînée,
 * ou NULL si la liste est vide.
 */
t_list	*ft_lstlast(t_list *lst);
```

### ft_lstadd_back

```c
/**
 * @brief Ajoute un nouveau nœud à la fin d'une liste chaînée.
 *
 * Cette fonction prend un pointeur vers le premier nœud d'une liste chaînée
 * et un nouveau nœud à ajouter. Elle parcourt la liste pour trouver le
 * dernier nœud et y ajoute le nouveau nœud. Si la liste est vide, le nouveau
 * nœud devient le premier nœud de la liste.
 *
 * @param lst Un pointeur vers un pointeur du premier nœud de la liste.
 * @param new Un pointeur vers le nouveau nœud à ajouter à la fin de la liste.
 */
void	ft_lstadd_back(t_list **lst, t_list *new);
```

### ft_lstdelone

```c
/**
 * @brief Supprime un seul nœud d'une liste chaînée et libère sa mémoire.
 *
 * @param lst Un pointeur vers le nœud à supprimer.
 * @param del Un pointeur de fonction prenant un pointeur void et libérant
 * la mémoire associée au contenu du nœud.
 * @return Aucune valeur.
 */
void	ft_lstdelone(t_list *lst, void (*del)(void *));
```

### ft_lstclear

```c
/**
 * @brief Supprime tous les nœuds d'une liste chaînée et libère leur mémoire.
 *
 * @param lst Un pointeur vers le premier nœud de la liste.
 * @param del Un pointeur de fonction prenant un pointeur void et libérant
 * la mémoire associée au contenu de chaque nœud.
 * @return Aucune valeur.
 */
void	ft_lstclear(t_list **lst, void (*del)(void *));
```

### ft_lstiter

```c
/**
 * @brief Parcourt une liste chaînée et applique une fonction au contenu
 * de chaque nœud.
 * @param lst Un pointeur vers le premier nœud de la liste chaînée.
 * @param f Un pointeur de fonction prenant un pointeur void en argument
 * et ne renvoyant rien. La fonction est appliquée au contenu de chaque nœud
 * de la liste.
 * @return Aucune valeur.
 */
void	ft_lstiter(t_list *lst, void (*f)(void *));
```

### ft_lstmap

```c
/**
 * @brief Applique une fonction à chaque élément d'une liste chaînée,
 * en créant une nouvelle liste avec les résultats.
 * @param lst Un pointeur vers le premier nœud de la liste chaînée.
 * @param f Un pointeur de fonction prenant un pointeur void en argument et
 * renvoyant un pointeur void. La fonction est appliquée au contenu de chaque
 * nœud de la liste.
 * @param del Un pointeur de fonction prenant un pointeur void en argument et
 * libérant la mémoire associée. Cette fonction est utilisée pour libérer le
 * contenu d'un nœud si l'allocation mémoire échoue pendant la création de la
 * nouvelle liste.
 * @return Un pointeur vers le premier nœud de la nouvelle liste chaînée,
 * ou NULL si l'allocation mémoire échoue.
 */
t_list	*ft_lstmap(t_list *lst, void *(*f)(void *), void (*del)(void *));
```
