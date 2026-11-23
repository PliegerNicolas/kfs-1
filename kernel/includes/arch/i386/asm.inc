.ifndef ARCH_I386_ASM_INC
.set ARCH_I386_ASM_INC, 1

    # Export the code block as a FUNCTION.
    # Must be placed right after the function's last instruction.
    .macro DECLARE_AS_FUNCTION name
        .global \name
        .type \name, @function
        .size \name, . - \name
    .endm

.endif # ARCH_I386_ASM_INC
