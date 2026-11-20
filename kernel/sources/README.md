# Kernel sources

Part of [kfs-1](../../README.md), see [kernel build](../README.md). Listed in [`mk/sources.mk`](../mk/README.md), compiled against [`kfs.h`](../includes/README.md), linked with [`i386-kernel.ld`](../linker/README.md).

## Boot flow

1. GRUB loads `kfs-1.bin`, finds its Multiboot header, jumps to `kernel_init`.
2. `kernel_init` sets up the stack and calls `kernel_main`.
3. `kernel_main` prints `Hello, kernel World!` to the screen.
4. If it ever returned, `kernel_halt` would halt the CPU for good.

## kernel_boot.asm

- `bits 32`: protected-mode code.
- Multiboot header (`.multiboot`): magic number, flags, checksum, so GRUB recognizes and trusts the binary.
- `kernel_init`: sets `esp` to the top of a reserved stack, calls `kernel_main`, then `kernel_halt` as a safety net.
- Stack: 16 KiB reserved in `.bss`, 16-byte aligned (i386 ABI requirement).

## kernel_halt.asm

```asm
kernel_halt:
    cli         ; disable interrupts
.loop:
    hlt         ; stop the CPU
    jmp .loop   ; never resume
```

## kernel_main.c

- Compile-time guards: fails if the toolchain isn't a proper i386 cross-compiler.
- VGA text buffer at fixed address `0xB8000`, 80x25 characters, 2 bytes per character (glyph + color).
- `strlen` reimplemented by hand (no libc).
- `terminal_*` functions: init/clear, set color, write a character, write a string, advancing the cursor.
- `kernel_main`: initializes the terminal, prints `"Hello, kernel World!\n"`.
