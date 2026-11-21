/* *************************************************************************** */
/* *                                 INCLUDES                                * */
/* *************************************************************************** */

/* Project headers */
#include "lib.h"

/* Freestanding headers */

/* *************************************************************************** */
/* *                                FUNCTIONS                                * */
/* *************************************************************************** */

/* * =============================== EXTERN ================================ * */

void    *memmove(void *dest, const void *src, size_t n)
{
    unsigned char       *d = dest;
    const unsigned char *s = src;

    if (d == s || n == 0)
        return dest;
    if (d < s) {
        /* Destination before source: copy forward. */
        for (size_t i = 0; i < n; i++)
            d[i] = s[i];
    } else {
        /* Destination after source: copy backward. */
        while (n-- > 0)
            d[n] = s[n];
    }
    return dest;
}
