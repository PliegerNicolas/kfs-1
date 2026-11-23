/*
 * Intent:
 * This GNU linker (ld) script is intended for i386 systems.
 *
 * Documentation:
 * - https://sourceware.org/binutils/docs/ld/Scripts.html
 * - https://wiki.osdev.org/Bare_Bones
 * - https://wiki.osdev.org/Linker_Scripts
 *
 * Good To Know:
 * - Our kernel does not provide paging -yet-: it must run at the physical address it is linked at.
 * - The first MiB of memory is the CPU's real-mode address space (cf. https://wiki.osdev.org/Real_Mode).
 *   Firmware and hardware use parts of it, and firmware may reserve additional space.
 *   Our kernel must never overwrite them.
*/

/* TODO: make more flexible. Possibily arch independent or generate the file dynamically. */

OUTPUT_ARCH(i386)
ENTRY(kernel_init)

/* Matches object file sections (.text, .data, ...) by name, groups them and maps each group to an address in memory. */
SECTIONS
{
    /* Start address: the sections below are placed one after another from here. */
    HIDDEN(KERNEL_PHYSICAL_START_ADDR = 1M);
    . = KERNEL_PHYSICAL_START_ADDR;

    PROVIDE(_image_start = .);

    /* The program's code. The multiboot header comes first so the bootloader finds it early in the file. */
    .text ALIGN(CONSTANT(MAXPAGESIZE)) : {
        PROVIDE(_text_start = .);
        KEEP(*(.multiboot))
        *(.text .text.*)
        PROVIDE(_text_end = .);
    }

    /* Read-only data (constants, string literals). */
    .rodata ALIGN(CONSTANT(MAXPAGESIZE)) : {
        PROVIDE(_rodata_start = .);
        *(.rodata .rodata.*)
        PROVIDE(_rodata_end = .);
    }

    /* Initialized read-write data. */
    .data ALIGN(CONSTANT(MAXPAGESIZE)) : {
        PROVIDE(_data_start = .);
        *(.data .data.*)
        PROVIDE(_data_end = .);
    }

    /* Uninitialized read-write data (zeroed at startup). */
    .bss ALIGN(CONSTANT(MAXPAGESIZE)) : {
        PROVIDE(_bss_start = .);
        *(COMMON)
        *(.bss .bss.*)
        PROVIDE(_bss_end = .);
    }

    PROVIDE(_image_end = .);
}
