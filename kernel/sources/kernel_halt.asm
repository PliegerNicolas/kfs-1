; Role:
;   Our Kernel's exit-point:
;     - Puts the CPU in its final state once the kernel has nothing left to do.
;     - Must be callable from the boot code and from C.
;     - Must never return. Only dictate a predictable final state for the CPU.
;
; Documentation:
;   - https://wiki.osdev.org/Bare_Bones

bits 32

; Exported symbols (global)
global kernel_halt: function (kernel_halt.end - kernel_halt.start)

; The program's actual executable code.
section .text

kernel_halt:            ; void kernel_halt(void) __attribute__ ((noreturn))
.start:
    cli                 ; Disable maskable interrupts so nothing wakes the CPU.
.loop:
    hlt                 ; Halt the CPU until the next interrupt.
    jmp .loop           ; Jumps to .loop if woken, so we never return.
.end:

; Read-only data (constants, string literals).
section .rodata

; Initialized read-write data.
section .data

; Uninitialized read-write data (zeroed at startup).
section .bss
