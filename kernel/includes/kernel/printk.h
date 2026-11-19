#ifndef KERNEL_PRINTK_H
# define KERNEL_PRINTK_H

# include <stdarg.h>

int printk(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
int vprintk(const char *fmt, va_list ap) __attribute__((format(printf, 1, 0)));

#endif /* KERNEL_PRINTK_H */