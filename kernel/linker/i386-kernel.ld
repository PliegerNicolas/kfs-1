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
 * - The first MiB of memory is the CPU's real-mode address space.
 *   Firmware and hardware use parts of it, and firmware may reserve additional space.
 *   Our kernel must never overwrite them.
 */

/* Hidden symbols (used as variables). */

HIDDEN(KERNEL_PHYSICAL_START_ADDR = 1M);
HIDDEN(KERNEL_ENTRY_SYMBOL = kernel_init);





ENTRY(KERNEL_ENTRY_SYMBOL)

/* Matches object file sections (.text, .data, ...) by name, groups them and maps each group to an address in memory. */
SECTIONS
{
    /* Start address: the sections below are placed one after another from here. */
    . = KERNEL_PHYSICAL_START_ADDR;

    /* The program's code. */
    .text : { *(.text .text.*) }

    /* Read-only data (constants, string literals). */
    .rodata : { *(.rodata .rodata.*) }

    /* Initialized read-write data. */
    .data : { *(.data .data.*) }

    /* Uninitialized read-write data (zeroed at startup). */
    .bss : { *(COMMON) *(.bss .bss.*) }
}
