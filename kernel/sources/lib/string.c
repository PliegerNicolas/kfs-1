#include "lib/string.h"

/* Calculate the length of a string. */
size_t  kstrlen(const char *str)
{
    size_t  len = 0;

    while (str[len])
        len++;
    return len;
}

/* Move memory from one location to another. */
void    *kmemmove(void *dst, const void *src, size_t n)
{
    unsigned char       *d = dst;
    const unsigned char *s = src;

    if (d == s || n == 0)
        return dst;
    if (d < s) {
        /* Destination before source: copy forward. */
        for (size_t i = 0; i < n; i++)
            d[i] = s[i];
    } else {
        /* Destination after source: copy backward. */
        while (n-- > 0)
            d[n] = s[n];
    }
    return dst;
}