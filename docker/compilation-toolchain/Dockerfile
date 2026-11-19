# syntax=docker/dockerfile:1

# Provides a cross-compiler environment (gcc, as, ld, objcopy, ...).
# The container's lifetime's responsability is yours.
# Based on: https://wiki.osdev.org/GCC_Cross-Compiler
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
#       Any toolchain binary, prefixed (i386-elf-gcc) or not (gcc).
#   --volume <project>:/kfs
#       Must map to the folder the paths in [args...] are relative to. Artefacts are written accordingly.
#   --user <uid>:<gid>
#       Must map to the host user, so artefacts are owned by it.
#       Usually 1000:1000 or 0:0. Differs between rootless and rootful Docker. (cf. https://docs.docker.com/engine/security/rootless/uid-gid-mapping/)

# ########################################################################### #
# #                               CUSTOMIZABLE                              # #
# ########################################################################### #

# Image
ARG DEBIAN_VERSION=12.15-slim

# Compilation
ARG TARGET_TRIPLET=i386-elf

# Binutils
#   Version(s): https://ftpmirror.gnu.org/gnu/binutils/
#   Checksum(s): https://sourceware.org/pub/binutils/releases/
# ADD --checksum doesn't support SHA512 so we generate our own SHA256. (cf. https://docs.docker.com/reference/dockerfile/#add---checksum)
ARG BINUTILS_VERSION=2.47
ARG BINUTILS_SHA_256=154ab23b60070e8f27013c22977f1129425d67d1e8acd6e13010e617811e4cff

# GCC
#   Version(s): https://ftpmirror.gnu.org/gnu/gcc/
#   Checksum(s): https://gcc.gnu.org/pub/gcc/releases/
# ADD --checksum doesn't support SHA512 so we generate our own SHA256. (cf. https://docs.docker.com/reference/dockerfile/#add---checksum)
ARG GCC_VERSION=16.2.0
ARG GCC_SHA_256=e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e

# ########################################################################### #
# #                                  BUILD                                  # #
# ########################################################################### #

FROM debian:${DEBIAN_VERSION} AS build

# 1. Install dependencies

RUN --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
    && apt-get install --yes --no-install-recommends \
        bison \
        build-essential \
        flex \
        libgmp3-dev \
        libisl-dev \
        libmpc-dev \
        libmpfr-dev \
        texinfo \
        xz-utils

# 2. Define stage dependent arguments and environment variables

# Build
ARG BUILD_DIR=/src
ARG BINUTILS_VERSION BINUTILS_SHA_256
ARG GCC_VERSION GCC_SHA_256

# Binaries
ARG TARGET_TRIPLET
ARG PREFIX="/opt/cross"

# 3. Fetch sources.

ADD --checksum=sha256:${BINUTILS_SHA_256} \
    https://ftpmirror.gnu.org/gnu/binutils/binutils-${BINUTILS_VERSION}.tar.xz \
    ${BUILD_DIR}/
RUN tar --extract --xz --file=${BUILD_DIR}/binutils-${BINUTILS_VERSION}.tar.xz --directory=${BUILD_DIR} \
    && rm ${BUILD_DIR}/binutils-${BINUTILS_VERSION}.tar.xz

ADD --checksum=sha256:${GCC_SHA_256} \
    https://ftpmirror.gnu.org/gnu/gcc/gcc-${GCC_VERSION}/gcc-${GCC_VERSION}.tar.xz \
    ${BUILD_DIR}/
RUN tar --extract --xz --file=${BUILD_DIR}/gcc-${GCC_VERSION}.tar.xz --directory=${BUILD_DIR} \
    && rm ${BUILD_DIR}/gcc-${GCC_VERSION}.tar.xz

# 4. Compile the target programs.

WORKDIR ${BUILD_DIR}/build_binutils
RUN ${BUILD_DIR}/binutils-${BINUTILS_VERSION}/configure \
        --target=${TARGET_TRIPLET} \
        --prefix=${PREFIX} \
        --with-sysroot \
        --disable-nls \
        --disable-werror \
        --enable-default-execstack=no \
    && make -j"$(nproc)" \
    && make install-strip

WORKDIR ${BUILD_DIR}/build_gcc
ENV PATH="${PREFIX}/bin:${PATH}"
RUN command -v ${TARGET_TRIPLET}-as \
    && ${BUILD_DIR}/gcc-${GCC_VERSION}/configure \
        --target=${TARGET_TRIPLET} \
        --prefix=${PREFIX} \
        --disable-nls \
        --enable-languages=c,c++ \
        --without-headers \
        --enable-initfini-array \
        --disable-hosted-libstdcxx \
    && make -j"$(nproc)" all-gcc \
    && make -j"$(nproc)" all-target-libgcc \
    && make -j"$(nproc)" all-target-libstdc++-v3 \
    && make install-strip-gcc \
    && make install-strip-target-libgcc \
    && make install-strip-target-libstdc++-v3 \
    \
    && mkdir -p ${PREFIX}/aliases \
    && for bin in ${PREFIX}/bin/${TARGET_TRIPLET}-*; do \
        bin_name="${bin##*/}"; \
        bin_name_stripped="${bin_name#${TARGET_TRIPLET}-}"; \
        ln -s "${bin}" "${PREFIX}/aliases/${bin_name_stripped}"; \
    done

# ########################################################################### #
# #                                   RUN                                   # #
# ########################################################################### #

FROM debian:${DEBIAN_VERSION} AS run

# 1. Install runtime dependencies.

RUN --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
    && apt-get install --yes --no-install-recommends \
        grub-common \
        grub-pc-bin \
        libgmp10 \
        libisl23 \
        libmpc3 \
        libmpfr6

# 2. Define stage dependent arguments and environment variables

# Binaries
ARG PREFIX="/opt/cross"
ENV PATH=${PREFIX}/aliases:${PREFIX}/bin:${PATH}

# 3. Copy build stage artefacts.

COPY --from=build ${PREFIX} ${PREFIX}

# 4. Configure the runtime environment.

WORKDIR /kfs

# 5. Default command (user providable ENTRYPOINT and CMD).

CMD [ "gcc", "--version" ]
