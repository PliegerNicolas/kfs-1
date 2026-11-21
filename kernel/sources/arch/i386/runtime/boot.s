# Role:
#   Our Kernel's entry-point:
#   - The bridge between GRUB and our kernel binary.
#   - The kernel's bootstrap code.
#
# Objective/Requirements:
#   - Must specify the CPU's final state instead of returning (interrupts disabled, halted...).
#   - Must specify the boot protocol: a specific file header (a magic number in the first bytes of the binary. Refer to selected bootloader specs).
#   - Must provide whatever the ABI of the compiler used for the kernel's non-ASM code expects.
#   - Must export the entry symbol expected by the linker script (file: ../linker/kernel.ld).
#
# Documentation:
#   - https://wiki.osdev.org/Bare_Bones

    .intel_syntax noprefix                                          # Use Intel syntax.
    .code32                                                         # Encode instructions for 32-bit protected mode.

# Macros
    .macro FUNCTION name                                            # Declare \name as a global function symbol with a size.
        .global \name
        .type \name, @function
        .size \name, \name\().end - \name
    .endm

# External symbols to reference
    .extern kernel_main                                             # C entry point (sources/kernel/kernel.c).
    .extern kernel_halt                                             # Final CPU state, never returns (sources/arch/i386/runtime/halt.s).

# Constants
    .set STACK_SIZE,         16 * 1024                              # 16 KiB. As specified by the documentation (cf. osdev).
    .set STACK_ALIGN,        16                                     # 16 bytes. Required by the i386 System V ABI (cf. osdev).

# Multiboot header constants
    .set MULTIBOOT_ALIGN,    1 << 0                                 # 0 bytes. Align loaded modules on page boundaries.
    .set MULTIBOOT_MEMINFO,  1 << 1                                 # 1 bytes. Provide memory map.
    .set MULTIBOOT_FLAGS,    MULTIBOOT_ALIGN | MULTIBOOT_MEMINFO    # This is the Multiboot 'flag' field.
    .set MULTIBOOT_MAGIC,    0x1BADB002                             # 'Magic number' lets bootloader find the header.
    .set MULTIBOOT_CHECKSUM, -(MULTIBOOT_MAGIC + MULTIBOOT_FLAGS)   # Checksum of above, to prove we are multiboot.

# Multiboot header: searched for in the first 8 KiB of the kernel file, aligned at a 32-bit boundary.
    .section .multiboot, "a"

    .balign 4, 0                                                    # Pad with zero bytes up to a 4-byte boundary.
    .long MULTIBOOT_MAGIC                                           # Emit MULTIBOOT_MAGIC as a 4-byte double word in the resulting object file.
    .long MULTIBOOT_FLAGS                                           # Emit MULTIBOOT_FLAGS as a 4-byte double word in the resulting object file.
    .long MULTIBOOT_CHECKSUM                                        # Emit MULTIBOOT_CHECKSUM as a 4-byte double word in the resulting object file.

# The program's actual executable code.
    .section .text

    .balign 16                                                      # Align function entry on 16 bytes.
FUNCTION kernel_init
kernel_init:                                                        # void kernel_init(void) __attribute__((noreturn))
    mov esp, offset stack_top                                       # Point esp to the top of our stack (it grows downward).
    call kernel_main                                                # Hand control over to the C kernel.
    call kernel_halt                                                # If kernel_main ever returns, halt the CPU for good.
kernel_init.end:

# Read-only data (constants, string literals).
    .section .rodata

# Initialized read-write data.
    .section .data

# Uninitialized read-write data (zeroed at startup).
    .section .bss

    .balign STACK_ALIGN                                             # Align the stack on STACK_ALIGN bytes.
stack_bottom:                                                       # Lowest address of the stack: esp must never go below it (overflow).
    .skip STACK_SIZE                                                # Reserve STACK_SIZE uninitialized bytes for the kernel's stack.
stack_top:                                                          # Highest address of the stack. esp starts here.
