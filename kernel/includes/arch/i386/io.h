#ifndef ARCH_I386_IO_H
# define ARCH_I386_IO_H

# include <stdint.h>

/* Send one byte to an I/O port. */
static inline void  outb(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %0, %1" : : "a"(value), "Nd"(port));
}

/* Read one byte from an I/O port. */
static inline uint8_t   inb(uint16_t port)
{
    uint8_t value;

    __asm__ volatile ("inb %1, %0" : "=a"(value) : "Nd"(port));
    return value;
}

#endif /* ARCH_I386_IO_H */