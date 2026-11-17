# GRUB ISO staging directory

Part of [kfs-1](../../README.md), see [kernel build](../README.md). Used by the `iso` target, via `grub-mkrescue` (installed in the [Docker toolchain](../../docker/compilation-toolchain/README.md)).

```
iso/
└── boot/
    ├── kfs-1.bin          # generated: staged copy of the kernel binary, git-ignored
    └── grub/
        └── grub.cfg       # the only hand-written file in this tree
```

`grub-mkrescue` packages a whole directory as-is, it can't fetch files from elsewhere. So `make iso` copies `kfs-1.bin` into `iso/boot/` first, then deletes it again once the ISO is built.

## boot/grub/grub.cfg

```grub
set timeout=0
set default=0

menuentry "kfs-1" {
    multiboot /boot/kfs-1.bin
    boot
}
```

Boots straight into the only entry (no timeout), loading `kfs-1.bin` as a Multiboot kernel from the path it has inside the ISO.
