#include "kfs.h"
#include "kernel/printk.h"
#include "tty/tty.h"
#include "drivers/keyboard.h"

/* A cross-compiler targeting no OS does not define __linux__. */
#if defined(__linux__)
#error "Wrong toolchain: use the i386-elf cross-compiler."
#endif

/* The kernel only supports 32-bit x86. */
#if !defined(__i386__)
#error "Wrong target: the kernel must be compiled for i386."
#endif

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

    /* Page 4: keyboard, cursor and scroll. */
    new_page("Keyboard (press Enter many times to scroll)");
    printk("> ");
    for (;;) {
        if (keyboard_poll(&event) && event.pressed && event.ascii != '\0')
            tty_putchar(event.ascii);
    }
}