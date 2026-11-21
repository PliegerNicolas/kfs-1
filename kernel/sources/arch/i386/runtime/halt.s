# Role:
#   Our Kernel's exit-point:
#     - Puts the CPU in its final state once the kernel has nothing left to do.
#     - Must be callable from the boot code and from C.
#     - Must never return. Only dictate a predictable final state for the CPU.
#
# Documentation:
#   - https://wiki.osdev.org/Bare_Bones

    .intel_syntax noprefix                                  # Use Intel syntax.
    .code32                                                 # Encode instructions for 32-bit protected mode.

# Macros
    .macro FUNCTION name                                    # Declare \name as a global function symbol with a size.
        .global \name
        .type \name, @function
        .size \name, \name\().end - \name
    .endm

# The program's actual executable code.
    .section .text

    .balign 16                                              # Align function entry on 16 bytes.
FUNCTION kernel_halt
kernel_halt:                                                # void kernel_halt(void) __attribute__ ((noreturn))
    cli                                                     # Disable maskable interrupts so nothing wakes the CPU.
.Lloop:
    hlt                                                     # Halt the CPU until the next interrupt.
    jmp .Lloop                                              # Jumps to .Lloop if woken, so we never return.
kernel_halt.end:

# Read-only data (constants, string literals).
    .section .rodata

# Initialized read-write data.
    .section .data

# Uninitialized read-write data (zeroed at startup).
    .section .bss
