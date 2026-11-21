#include "kfs.h"
#include "kernel/printk.h"
#include "drivers/tty/tty.h"
#include "drivers/input/keyboard.h"

/* A cross-compiler targeting no OS does not define __linux__. */
#if defined(__linux__)
#error "Wrong toolchain: use the i386-elf cross-compiler."
#endif

/* The kernel only supports 32-bit x86. */
#if !defined(__i386__)
#error "Wrong target: the kernel must be compiled for i386."
#endif

/* *************************************************************************** */
/* *                             GLOBAL VARIABLES                            * */
/* *************************************************************************** */

/* * =============================== STATIC ================================ * */

/* One text color per screen, to tell them apart. */
static const enum vga_color g_screen_colors[TTY_SCREEN_COUNT] = {
    VGA_COLOR_LIGHT_GREY,
    VGA_COLOR_LIGHT_GREEN,
    VGA_COLOR_LIGHT_CYAN,
    VGA_COLOR_LIGHT_MAGENTA,
};

/* *************************************************************************** */
/* *                                FUNCTIONS                                * */
/* *************************************************************************** */

/* * =============================== STATIC ================================ * */

/* Block until a key is pressed. */
static void wait_key(void)
{
    struct key_event    event;

    for (;;) {
        if (keyboard_poll(&event) && event.pressed)
            return;
    }
}

/* Clear the screen and print a page title. */
static void new_page(const char *title)
{
    tty_clear();
    tty_set_fg(VGA_COLOR_YELLOW);
    printk("%s\n\n", title);
    tty_set_fg(VGA_COLOR_LIGHT_GREY);
}

/* * ============================== EXTERNAL =============================== * */

void    kernel_main(void)
{
    struct key_event    event;

    /* Page 1: the mandatory part. */
    tty_init();
    printk("42");
    wait_key();

    /* Page 2: colors. */
    new_page("Colors");
    for (int i = 1; i < 16; i++) {
        tty_set_fg((enum vga_color)i);
        printk("42 ");
    }
    tty_set_fg(VGA_COLOR_LIGHT_GREY);
    wait_key();

    /* Page 3: printk. */
    new_page("printk");
    printk("char    : %c\n", 'A');
    printk("string  : %s\n", "hello");
    printk("int     : %d\n", -42);
    printk("hex     : %x\n", 0xdeadbeefu);
    printk("pointer : %p\n", (void *)0xB8000);
    wait_key();

    /* Page 4: keyboard, cursor, scroll and multiple screens. */
    for (size_t i = 1; i < TTY_SCREEN_COUNT; i++) {
        tty_switch_screen(i);
        tty_set_fg(g_screen_colors[i]);
        printk("Screen %u\n\n> ", (unsigned int)(i + 1));
    }
    tty_switch_screen(0);
    new_page("Keyboard - F1 to F4: switch screen, Enter: scroll");
    printk("> ");

    for (;;) {
        if (!keyboard_poll(&event) || !event.pressed)
            continue;
        if (!event.extended
            && event.scancode >= KEY_SC_F1 && event.scancode <= KEY_SC_F4)
            tty_switch_screen(event.scancode - KEY_SC_F1);
        else if (event.ascii != '\0')
            tty_putchar(event.ascii);
    }
}
