#ifndef DRIVERS_VIDEO_VGA_H
# define DRIVERS_VIDEO_VGA_H

# include <stddef.h>
# include <stdint.h>
# include "drivers/video/vga_color.h"

# define VGA_WIDTH  80
# define VGA_HEIGHT 25

/* Cells */
uint8_t     vga_entry_color(enum vga_color fg, enum vga_color bg);
uint16_t    vga_entry(unsigned char uc, uint8_t color);
void        vga_put_cell_at(size_t x, size_t y, uint16_t cell);
void        vga_put_entry_at(size_t x, size_t y, char c, uint8_t color);

/* Hardware cursor */
void        vga_cursor_enable(uint8_t start, uint8_t end);
void        vga_cursor_disable(void);
void        vga_cursor_move(size_t x, size_t y);

#endif /* DRIVERS_VIDEO_VGA_H */