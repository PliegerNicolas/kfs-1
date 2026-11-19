# syntax=docker/dockerfile:1

# Provides a GRUB bootable ISO environment (grub-mkrescue, xorriso, ...).
# The container's lifetime's responsability is yours.
# Based on: https://wiki.osdev.org/Bare_Bones#Booting_the_Operating_System
#
# Usage:
#   One-shot, a container per command:
#     ROOTLESS: docker run --rm --init --user "0:0" --volume "${PWD}":/kfs <docker_image> <tool> [args...]
#     ROOTFUL:  docker run --rm --init --user "$(id -u):$(id -g)" --volume "${PWD}":/kfs <docker_image> <tool> [args...]
#
#   Long-lived, a container for many commands:
#     ROOTLESS: docker run --detach --rm --init --name <container> --user "0:0" --volume "${PWD}":/kfs <docker_image> sleep infinity
#     ROOTFUL:  docker run --detach --rm --init --name <container> --user "$(id -u):$(id -g)" --volume "${PWD}":/kfs <docker_image> sleep infinity
#     Then:     docker exec --workdir /kfs/<subdir> <container> <tool> [args...]
#     Finally:  docker container rm --force <container>
#
# Documentation:
#   <tool> [args...]
#       Any GRUB or xorriso binary. Typically: grub-mkrescue -o <name>.iso <iso_dir>
#   --volume <project>:/kfs
#       Must map to the folder the paths in [args...] are relative to. Artefacts are written accordingly.
#       <iso_dir> must contain at least boot/grub/grub.cfg.
#   --user <uid>:<gid>
#       Must map to the host user, so artefacts are owned by it.
#       Usually 1000:1000 or 0:0. Differs between rootless and rootful Docker. (cf. https://docs.docker.com/engine/security/rootless/uid-gid-mapping/)

# ########################################################################### #
# #                               CUSTOMIZABLE                              # #
# ########################################################################### #

# Image
ARG DEBIAN_VERSION=12.15-slim

# GRUB
#   https://man.archlinux.org/man/grub-install or grub-install --help (flag: --target).
ARG GRUB_PLATFORM=i386-pc

# ########################################################################### #
# #                                   RUN                                   # #
# ########################################################################### #

FROM debian:${DEBIAN_VERSION} AS run

# 1. Define stage dependent arguments and environment variables

ARG GRUB_PLATFORM

# 2. Install runtime dependencies.

RUN --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    case "${GRUB_PLATFORM}" in \
        i386-pc) \
            grub_platform_deps="grub-pc-bin";; \
        i386-efi) \
            grub_platform_deps="grub-efi-ia32-bin mtools";; \
        x86_64-efi) \
            grub_platform_deps="grub-efi-amd64-bin mtools";; \
        *) \
            printf 'Unrecognized or unsupported GRUB_PLATFORM: %s.\n' "${GRUB_PLATFORM}" >&2; \
            exit 1;; \
    esac \
    && apt-get update \
    && apt-get install --yes --no-install-recommends \
        grub-common \
        xorriso \
        ${grub_platform_deps}

# 3. Configure the runtime environment.

WORKDIR /kfs

# 4. Default command (user providable ENTRYPOINT and CMD).

CMD [ "grub-mkrescue", "--version" ]
