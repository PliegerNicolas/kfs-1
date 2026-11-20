# Linker script

Part of [kfs-1](../../README.md), see [kernel build](../README.md). Used via `LD_FLAGS := -T ./linker/i386-kernel.ld`.

`i386-kernel.ld` controls how the kernel is laid out in memory (see [OSDev: Linker Scripts](https://wiki.osdev.org/Linker_Scripts)).

- `OUTPUT_ARCH(i386)`: 32-bit x86 ELF.
- `ENTRY(kernel_init)`: entry point, exported by [`sources/kernel_boot.asm`](../sources/README.md).
- Load address: physical `1M`. Below that is the x86 real-mode space, partly reserved by firmware/hardware. No paging yet, so the kernel must run at exactly the address it's linked at.

## Sections

| Section | Content |
|---|---|
| `.text` | Code. `.multiboot` is kept first, so GRUB finds it in the first 8 KiB. |
| `.rodata` | Constants, string literals. |
| `.data` | Initialized globals. |
| `.bss` | Zero-initialized globals, including the kernel stack. |


