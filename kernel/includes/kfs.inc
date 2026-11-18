.macro FUNCTION name
    .global \name
    .type \name, @function
    .size \name, \name\().end - \name
.endm
