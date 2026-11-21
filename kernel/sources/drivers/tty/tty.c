/* *************************************************************************** */
/* *                                 INCLUDES                                * */
/* *************************************************************************** */

/* Project headers */
#include "drivers/tty.h"
#include "drivers/video.h"
#include "lib.h"

/* Freestanding headers */

/* *************************************************************************** */
/* *                              PROJECT MACROS                             * */
/* *************************************************************************** */

#define TTY_DEFAULT_FG      VGA_COLOR_LIGHT_GREY
#define TTY_DEFAULT_BG      VGA_COLOR_BLACK
#define TTY_CURSOR_START    14
#define TTY_CURSOR_END      15
#define TTY_TAB_WIDTH       4

/* *************************************************************************** */
/* *                                  MODELS                                 * */
/* *************************************************************************** */

/* * ========================== STRUCTS & UNIONS =========================== * */

/* Everything that belongs to one screen. */
struct tty_screen {
    uint16_t    buffer[VGA_HEIGHT][VGA_WIDTH];  /* Copy of the screen in RAM. */
    size_t      row;
    size_t      column;
    uint8_t     color;
};

/* *************************************************************************** */
/* *                             GLOBAL VARIABLES                            * */
/* *************************************************************************** */

/* * =============================== STATIC ================================ * */

static struct tty_screen    g_screens[TTY_SCREEN_COUNT];
static size_t               g_active;
static struct tty_screen    *g_tty = &g_screens[0];  /* The active screen. */

/* *************************************************************************** */
/* *                                FUNCTIONS                                * */
/* *************************************************************************** */

/* * =============================== STATIC ================================ * */

static void tty_put_cell(size_t x, size_t y, uint16_t cell)
{
    g_tty->buffer[y][x] = cell;
    vga_put_cell_at(x, y, cell);
}

static void tty_redraw(void)
{
    for (size_t y = 0; y < VGA_HEIGHT; y++) {
        for (size_t x = 0; x < VGA_WIDTH; x++)
            vga_put_cell_at(x, y, g_tty->buffer[y][x]);
    }
}

static void tty_update_cursor(void)
{
    vga_cursor_move(g_tty->column, g_tty->row);
}

static void tty_clear_line(size_t y)
{
    const uint16_t  blank = vga_entry(' ', g_tty->color);

    for (size_t x = 0; x < VGA_WIDTH; x++)
        g_tty->buffer[y][x] = blank;
}

static void tty_scroll(void)
{
    memmove(g_tty->buffer[0], g_tty->buffer[1],
        (VGA_HEIGHT - 1) * sizeof(g_tty->buffer[0]));
    tty_clear_line(VGA_HEIGHT - 1);
    tty_redraw();
}

static void tty_newline(void)
{
    g_tty->column = 0;
    if (g_tty->row + 1 < VGA_HEIGHT)
        g_tty->row++;
    else
        tty_scroll();
}

static void tty_backspace(void)
{
    if (g_tty->column > 0)
        g_tty->column--;
    else if (g_tty->row > 0) {
        g_tty->row--;
        g_tty->column = VGA_WIDTH - 1;
    } else
        return;
    tty_put_cell(g_tty->column, g_tty->row, vga_entry(' ', g_tty->color));
}

static void tty_put_printable(char c)
{
    tty_put_cell(g_tty->column, g_tty->row, vga_entry(c, g_tty->color));
    if (++g_tty->column == VGA_WIDTH)
        tty_newline();
}

/* * =============================== EXTERN ================================ * */

void    tty_init(void)
{
    vga_cursor_enable(TTY_CURSOR_START, TTY_CURSOR_END);
    for (size_t i = 0; i < TTY_SCREEN_COUNT; i++) {
        g_tty = &g_screens[i];
        tty_set_color(TTY_DEFAULT_FG, TTY_DEFAULT_BG);
        for (size_t y = 0; y < VGA_HEIGHT; y++)
            tty_clear_line(y);
        g_tty->row = 0;
        g_tty->column = 0;
    }
    g_active = 0;
    g_tty = &g_screens[0];
    tty_redraw();
    tty_update_cursor();
}

void    tty_clear(void)
{
    for (size_t y = 0; y < VGA_HEIGHT; y++)
        tty_clear_line(y);
    tty_redraw();
    g_tty->row = 0;
    g_tty->column = 0;
    tty_update_cursor();
}

void    tty_switch_screen(size_t index)
{
    if (index >= TTY_SCREEN_COUNT || index == g_active)
        return;
    g_active = index;
    g_tty = &g_screens[index];
    tty_redraw();
    tty_update_cursor();
}

size_t  tty_get_screen(void)
{
    return g_active;
}

void    tty_set_color(enum vga_color fg, enum vga_color bg)
{
    g_tty->color = vga_entry_color(fg, bg);
}

void    tty_set_fg(enum vga_color fg)
{
    tty_set_color(fg, tty_get_bg());
}

void    tty_set_bg(enum vga_color bg)
{
    tty_set_color(tty_get_fg(), bg);
}

enum vga_color  tty_get_fg(void)
{
    return (enum vga_color)(g_tty->color & 0x0F);
}

enum vga_color  tty_get_bg(void)
{
    return (enum vga_color)((g_tty->color >> 4) & 0x0F);
}

void    tty_putchar(char c)
{
    if (c == '\n')
        tty_newline();
    else if (c == '\b')
        tty_backspace();
    else if (c == '\t') {
        do
            tty_put_printable(' ');
        while (g_tty->column % TTY_TAB_WIDTH != 0);
    } else
        tty_put_printable(c);
    tty_update_cursor();
}

void    tty_write(const char *data, size_t size)
{
    for (size_t i = 0; i < size; i++)
        tty_putchar(data[i]);
}

void    tty_writestring(const char *data)
{
    tty_write(data, strlen(data));
}
