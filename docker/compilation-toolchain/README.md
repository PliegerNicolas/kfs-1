# Compilation toolchain (Docker)

Part of [kfs-1](../../README.md). Built and run automatically by the root `Makefile`.

`Dockerfile` builds an `i386-elf` cross-compiler (GCC + binutils), per the [OSDev GCC Cross-Compiler tutorial](https://wiki.osdev.org/GCC_Cross-Compiler). Multi-stage: `build` compiles the toolchain, `run` only ships the result.

## Build args

- `DEBIAN_VERSION`: base image.
- `TARGET_TRIPLET`: cross target, `i386-elf` by default.
- `BINUTILS_VERSION` / `GCC_VERSION` (+ `*_SHA_256`): pinned, checksummed source versions.

## Stage `build`

- Installs GCC's own build dependencies (`bison`, `flex`, GMP/MPFR/MPC, `texinfo`, ...).
- Downloads and unpacks binutils and GCC from the GNU mirrors.
- Builds binutils first (`as`, `ld`), then GCC (needs `i386-elf-as` on `PATH`), with `--without-headers` (no target libc) and only `all-gcc` / `all-target-libgcc` / `all-target-libstdc++-v3`.
- Creates prefix-less aliases (`gcc` -> `i386-elf-gcc`, etc.), so `kernel/Makefile` can call plain `gcc`/`ld`.

## Stage `run`

- Fresh base image, only runtime deps: shared libs for the compiler, `make`, `nasm`, plus `grub-common` / `grub-pc-bin` / `xorriso` / `mtools` for building the ISO (see [`kernel/iso/README.md`](../../kernel/iso/README.md)).
- `COPY --from=build /opt/cross /opt/cross`: keeps only the compiled toolchain, not the sources or build-only tools.
- `WORKDIR /kfs`: matches the `--volume ./kernel:/kfs` mount from the root `Makefile`.
- `ENTRYPOINT ["make"]`: the container just runs `make <target>` on whatever is mounted there.

## Manual usage

```bash
docker build --build-arg TARGET_TRIPLET=i386-elf --tag kfs-compilation-toolchain:i386-elf .
docker run --rm --user "$(id -u):$(id -g)" --volume "/path/to/kernel":/kfs kfs-compilation-toolchain:i386-elf all
```
