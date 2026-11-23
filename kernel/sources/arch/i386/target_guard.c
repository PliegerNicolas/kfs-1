/* Compile-time guard. */

/* 1. Target System */
#if defined(__unix__)
 #error "Unexpected __unix__: the kernel must be compiled for bare metal (no system)."
#endif

/* 2. Target Instruction Set Architecture (ISA) */
#if !defined(__i386__)
 #error "Expected __i386__: the kernel must be compiled for i386."
#endif

/* 3. Target Binary Format */
#if !defined(__ELF__)
 #error "Expected __ELF__: the kernel must be compiled to ELF."
#endif

/* 4. Target Word Size */
#if __SIZEOF_POINTER__ != 4
 #error "Expected __SIZEOF_POINTER__ == 4: the kernel must be compiled for 32-bit."
#endif

/* 5. Target Endianness */
#if !defined(__BYTE_ORDER__) || __BYTE_ORDER__ != __ORDER_LITTLE_ENDIAN__
 #error "Expected __BYTE_ORDER__ == __ORDER_LITTLE_ENDIAN__: the kernel must be compiled for little-endian."
#endif

/* 6. Execution Environment */
#if !defined(__STDC_HOSTED__) || __STDC_HOSTED__ != 0
 #error "Expected __STDC_HOSTED__ == 0: the kernel must be compiled as freestanding."
#endif
