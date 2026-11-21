#ifndef DRIVERS_TTY_TTY_H
# define DRIVERS_TTY_TTY_H

# include <stddef.h>
# include "drivers/video/vga_color.h"

# define TTY_SCREEN_COUNT   4

void            tty_init(void);
void            tty_clear(void);

void            tty_set_color(enum vga_color fg, enum vga_color bg);
void            tty_set_fg(enum vga_color fg);
void            tty_set_bg(enum vga_color bg);
enum vga_color  tty_get_fg(void);
enum vga_color  tty_get_bg(void);

void            tty_switch_screen(size_t index);
size_t          tty_get_screen(void);

void            tty_putchar(char c);
void            tty_write(const char *data, size_t size);
void            tty_writestring(const char *data);

#endif /* DRIVERS_TTY_TTY_H */