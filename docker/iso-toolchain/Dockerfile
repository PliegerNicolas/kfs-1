# syntax=docker/dockerfile:1

# TODO: tutorial

########################################################################### #
#                               CUSTOMIZABLE                              # #
########################################################################### #

# Image
ARG DEBIAN_VERSION=12.15-slim

# Compilation
ARG TARGET_ARCH=i386

########################################################################### #
#                                   RUN                                   # #
########################################################################### #

FROM debian:${DEBIAN_VERSION} AS run

# 1. Define stage dependent arguments and environment variables

ARG TARGET_ARCH

# 2. Install runtime dependencies.

# TODO: fix this when internet is back and we have documentation.

RUN --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    \
    case "${TARGET_ARCH}" in \
        i386*) grub_additional_deps="grub-pc-bin mtools";; \
        i386*) grub_additional_deps="grub-efi-amd64-bin mtools";; \
        i386*) grub_additional_deps="grub-efi-ia32-bin mtools";; \
        i386*) grub_additional_deps="grub-ieee1275-bin mtools";; \
        i386*) grub_additional_deps="grub-xen-bin mtools";; \
        *) \
            printf 'Unrecognized TARGET_ARCH: %s' "${TARGET_ARCH}." >&2; \
            exit 1; \
            ;; \
    esac \
    \
    apt-get update \
    && apt-get install --yes --no-install-recommends \
        grub-common \
        xorriso \
        ${grub_additional_deps}

# 3. Configure the runtime environment.

WORKDIR /iso

# 4. Setup environment

# TODO: 2 volumes or more ? Setup structure here or enforce structure and let user provide it ?

RUN mkdir -p ./boot/grub \
    && touch ./boot/grub/grub.cfg \
    && touch ./boot/kernel.bin

# 5. Run make, targets default to "all".
