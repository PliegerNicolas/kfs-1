#include "tty/tty.h"
#include "drivers/vga.h"
#include "lib/string.h"

#define TTY_DEFAULT_FG  VGA_COLOR_LIGHT_GREY
#define TTY_DEFAULT_BG  VGA_COLOR_BLACK

#define TTY_TAB_WIDTH   4

#define TTY_CURSOR_START    14
#define TTY_CURSOR_END      15

static size_t   tty_row;
static size_t   tty_column;
static uint8_t  tty_color;

/* Copy of the screen in RAM: tty_buffer[line][column]. */
static uint16_t tty_buffer[VGA_HEIGHT][VGA_WIDTH];

/* ************************************************************************** */
/*                              Internal helpers                              */
/* ************************************************************************** */

/* Write one cell both in the RAM copy and on screen. */
static void tty_put_cell(size_t x, size_t y, uint16_t cell)
{
    tty_buffer[y][x] = cell;
    vga_put_cell_at(x, y, cell);
}

/* Redraw the whole screen from the RAM copy. */
static void tty_redraw(void)
{
    for (size_t y = 0; y < VGA_HEIGHT; y++) {
        for (size_t x = 0; x < VGA_WIDTH; x++)
            vga_put_cell_at(x, y, tty_buffer[y][x]);
    }
}

/* Fill one line of the RAM copy with spaces in the current color. */
static void tty_clear_line(size_t y)
{
    const uint16_t  blank = vga_entry(' ', tty_color);

    for (size_t x = 0; x < VGA_WIDTH; x++)
        tty_buffer[y][x] = blank;
}

/* Move every line up by one, clear the last one, then redraw. */
static void tty_scroll(void)
{
    kmemmove(tty_buffer[0], tty_buffer[1],
        (VGA_HEIGHT - 1) * sizeof(tty_buffer[0]));
    tty_clear_line(VGA_HEIGHT - 1);
    tty_redraw();
}

/* Move to the beginning of the next line. */
static void tty_newline(void)
{
    tty_column = 0;
    if (tty_row + 1 < VGA_HEIGHT)
        tty_row++;
    else
        tty_scroll();
}

/* ************************************************************************** */
/*                               Initialisation                               */
/* ************************************************************************** */

/* Initialise the TTY. */
void    tty_init(void)
{
    tty_set_color(TTY_DEFAULT_FG, TTY_DEFAULT_BG);
    vga_cursor_enable(TTY_CURSOR_START, TTY_CURSOR_END);
    tty_clear();
}

/* Clear the TTY. */
void    tty_clear(void)
{
    for (size_t y = 0; y < VGA_HEIGHT; y++)
        tty_clear_line(y);
    tty_redraw();
    tty_row = 0;
    tty_column = 0;
}

/* ************************************************************************** */
/*                                   Colors                                   */
/* ************************************************************************** */

/* Set the color of the TTY. */
void    tty_set_color(enum vga_color fg, enum vga_color bg)
{
    tty_color = vga_entry_color(fg, bg);
}

/* Set the foreground color of the TTY. */
void    tty_set_fg(enum vga_color fg)
{
    tty_set_color(fg, tty_get_bg());
}

/* Set the background color of the TTY. */
void    tty_set_bg(enum vga_color bg)
{
    tty_set_color(tty_get_fg(), bg);
}

/* Get the foreground color of the TTY. */
enum vga_color  tty_get_fg(void)
{
    return (enum vga_color)(tty_color & 0x0F);
}

/* Get the background color of the TTY. */
enum vga_color  tty_get_bg(void)
{
    return (enum vga_color)((tty_color >> 4) & 0x0F);
}

/* ************************************************************************** */
/*                                   Output                                   */
/* ************************************************************************** */


/* Erase the previous character, possibly on the previous line. */
static void tty_backspace(void)
{
    if (tty_column > 0)
        tty_column--;
    else if (tty_row > 0) {
        tty_row--;
        tty_column = VGA_WIDTH - 1;
    } else
        return;
    tty_put_cell(tty_column, tty_row, vga_entry(' ', tty_color));
}

/* Put a printable character on the TTY. */
static void tty_put_printable(char c)
{
    tty_put_cell(tty_column, tty_row, vga_entry(c, tty_color));
    if (++tty_column == VGA_WIDTH)
        tty_newline();
}

/* Write a single character to the TTY. */
void    tty_putchar(char c)
{
    if (c == '\n')
        tty_newline();
    else if (c == '\b')
        tty_backspace();
    else if (c == '\t') {
        do
            tty_put_printable(' ');
        while (tty_column % TTY_TAB_WIDTH != 0);
    } else
        tty_put_printable(c);
    vga_cursor_move(tty_column, tty_row);
}



/* Write a string to the TTY. */
void    tty_write(const char *data, size_t size)
{
    for (size_t i = 0; i < size; i++)
        tty_putchar(data[i]);
}

/* Write a string to the TTY. */
void    tty_writestring(const char *data)
{
    tty_write(data, kstrlen(data));
}