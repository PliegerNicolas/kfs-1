# Kernel build

Part of [kfs-1](../README.md). Runs inside the Docker toolchain container (see [`docker/compilation-toolchain/README.md`](../docker/compilation-toolchain/README.md)), `kernel/` mounted at `/kfs`.

## Layout

```
kernel/
├── includes/   # Shared headers, see includes/README.md
├── iso/        # Hand-written GRUB config for the ISO, see iso/README.md
├── linker/     # Linker script, see linker/README.md
├── mk/         # Modular Makefile includes, see mk/README.md
├── sources/    # .asm / .c kernel sources, see sources/README.md
├── .gitignore
└── Makefile    # this file
```

## Configuration

- `CC := gcc`, `AS := nasm`: `gcc` is aliased to `i386-elf-gcc` (see the Dockerfile).
- `CFLAGS`: `-m32` (32-bit), `-ffreestanding -fno-builtin -nostdlib -nodefaultlibs` (no libc, no hosted environment), `-fno-stack-protector` (needs runtime support we don't have), `-no-pie` (fixed load address), `-Wall -Wextra -Werror`.
- `ASFLAGS := -f elf32 -w+error`.
- `LD_FLAGS := -T ./linker/i386-kernel.ld`.
- `ARTEFACT_NAME` / `ISO_NAME` / `ISODIR_PATH`: names for the binary, the ISO, and its staging directory.

## Rules

- `all`: links every object into `$(ARTEFACT_NAME)`.
- `iso`: copies the binary into `iso/boot/`, runs `grub-mkrescue`, then removes that copy (see [`iso/README.md`](iso/README.md)).
- Pattern rules compile/assemble each source into `objects/`, generating `.d` files for incremental rebuilds.
- `clean`: removes `objects/`.
- `fclean`: also removes the binary, the ISO, and the staged copy.
- `re`: `fclean` then `make all` (the root `Makefile`'s `re` only cleans).

File lists, object paths, include flags and build messages live in [`mk/`](mk/README.md).
