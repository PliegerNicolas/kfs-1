#ifndef LIB_H
# define LIB_H

# include <stddef.h>

void    *memcpy(void *restrict dest, const void *restrict src, size_t n);
void    *memmove(void *dest, const void *src, size_t n);
void    *memset(void *s, int c, size_t n);
int     memcmp(const void *s1, const void *s2, size_t n);
size_t  strlen(const char *s);
size_t  strnlen(const char *s, size_t maxlen);

#endif /* LIB_H */
