; Role:
;   Our Kernel's exit-point:
;   - Puts the CPU in its final state once the kernel has nothing left to do.
;   - Must be callable from the boot code and from C.
;   - Must never return. Only dictate a predictable final state for the CPU.

; kernel_halt()
kernel_halt:

global kernel_halt