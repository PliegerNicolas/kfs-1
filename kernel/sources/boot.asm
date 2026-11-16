; Role:
;   Our Kernel's entry-point:
;   - The bridge between GRUB and our kernel binary.
;   - The kernel's bootstrap code.
;
; Objective/Requirements:
;   - Must specify the CPU's final state instead of returning (interrupts disabled, halted...).
;   - Must specify the boot protocol: a specific file header (a magic number in the first bytes of the binary. Refer to selected bootloader specs).
;   - Must provide whatever the ABI of the compiler used for the kernel's non-ASM code expects.
;   - Must export the entry symbol expected by the linker script (file: ../linker/kernel.ld).

; kernel_init()
kernel_init:

; kernel_halt()
kernel_halt:

global kernel_init
global kernel_halt
extern kmain
