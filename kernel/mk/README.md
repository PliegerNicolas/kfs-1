# Makefile includes (mk/)

Part of [kfs-1](../../README.md), see [kernel build](../README.md). Included by `kernel/Makefile`.

```
mk/
├── static/
│   ├── ansi-codes.mk   # ANSI color codes
│   └── messages.mk     # Styled build messages
├── includes.mk         # -I flags
├── objects.mk          # Sources to objects/dependencies mapping
└── sources.mk          # List of source files to compile
```

- **sources.mk**: explicit list of source files to build, no globbing.
- **objects.mk**: checks required variables are set, then derives `SOURCES`, `OBJECTS` (e.g. `objects/kernel_boot.asm.o`, extension kept in the name) and `DEPENDENCIES`.
- **includes.mk**: `INCLUDE_FLAGS := -I includes`.
- **static/ansi-codes.mk**: color/formatting escape codes, used by `messages.mk`.
- **static/messages.mk**: one message per build step (compiling, building an object, linking, iso, success, clean, fclean).
