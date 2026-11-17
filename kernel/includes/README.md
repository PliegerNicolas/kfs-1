# Shared header

Part of [kfs-1](../../README.md), see [kernel build](../README.md). Included by every C file (`#include "kfs.h"`), found via `INCLUDE_FLAGS := -I includes`.

- Standard include guard (`KFS_H`).
- Freestanding headers only: `<stddef.h>`, `<stdint.h>`, `<stdbool.h>` (no libc available).
- Prototypes shared across files:

```c
void    kernel_init(void) __attribute__((noreturn)); /* kernel_boot.asm */
void    kernel_halt(void) __attribute__((noreturn)); /* kernel_halt.asm */
void    kernel_main(void);
```

  `noreturn` matches their assembly implementations (see [`sources/README.md`](../sources/README.md)): they genuinely never return.
- Rest of the file: empty sections (enums, typedefs, structs, globals) kept as a skeleton for later.
