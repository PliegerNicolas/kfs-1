#ifndef LIB_STRING_H
# define LIB_STRING_H

# include <stddef.h>

size_t  kstrlen(const char *str);
void    *kmemmove(void *dst, const void *src, size_t n);

#endif /* LIB_STRING_H */
