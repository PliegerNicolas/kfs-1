# syntax=docker/dockerfile:1

# Based on: https://wiki.osdev.org/GCC_Cross-Compiler

########################################################################### #
#                               CUSTOMIZABLE                              # #
########################################################################### #

ARG DEBIAN_VERSION=12.15-slim
ARG TARGET=i386-elf

# https://ftp.eq.uc.pt/software/unix/gnu/binutils/
ARG BINUTILS_VERSION=2.47
# https://sourceware.org/pub/binutils/releases/. ADD doesn't support SHA512. We self-generate SHA256. (cf. https://docs.docker.com/reference/dockerfile/#add---checksum).
ARG BINUTILS_SHA_256=154ab23b60070e8f27013c22977f1129425d67d1e8acd6e13010e617811e4cff

# https://ftpmirror.gnu.org/gnu/gcc/ & https://gcc.gnu.org/pub/gcc/releases/
ARG GCC_VERSION=16.2.0
# https://gcc.gnu.org/pub/gcc/releases/. ADD doesn't support SHA512. We self-generate SHA256. (cf. https://docs.docker.com/reference/dockerfile/#add---checksum).
ARG GCC_SHA_256=e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e

########################################################################### #
#                                  BUILD                                  # #
########################################################################### #

FROM debian:${DEBIAN_VERSION} AS build

# 1. Define stage dependent arguments and environment variables

# Build
ARG BUILD_DIR=/src
ARG BINUTILS_VERSION BINUTILS_SHA_256
ARG GCC_VERSION GCC_SHA_256

# Binaries
ARG TARGET
ARG PREFIX="/opt/cross"

# 2. Install dependencies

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
        texinfo

# 3. Install target programs to compile.

ADD --checksum=sha256:${BINUTILS_SHA_256} --unpack=true \
    https://ftpmirror.gnu.org/gnu/binutils/binutils-${BINUTILS_VERSION}.tar.xz \
    ${BUILD_DIR}/
ADD --checksum=sha256:${GCC_SHA_256} --unpack=true \
    https://ftpmirror.gnu.org/gnu/gcc/gcc-${GCC_VERSION}/gcc-${GCC_VERSION}.tar.xz \
    ${BUILD_DIR}/

# 4. Compile the target programs.

WORKDIR ${BUILD_DIR}/build_binutils
RUN ${BUILD_DIR}/binutils-${BINUTILS_VERSION}/configure \
        --target=${TARGET} \
        --prefix=${PREFIX} \
        --with-sysroot \
        --disable-nls \
        --disable-werror \
        --enable-default-execstack=no \
    && make -j"$(nproc)" \
    && make install

WORKDIR ${BUILD_DIR}/build_gcc
ENV PATH="${PREFIX}/bin:${PATH}"
RUN command -v ${TARGET}-as \
    && ${BUILD_DIR}/gcc-${GCC_VERSION}/configure \
        --target=${TARGET} \
        --prefix=${PREFIX} \
        --disable-nls \
        --enable-languages=c,c++ \
        --without-headers \
        --enable-initfini-array \
        --disable-hosted-libstdcxx \
    && make -j"$(nproc)" all-gcc \
    && make -j"$(nproc)" all-target-libgcc \
    && make -j"$(nproc)" all-target-libstdc++-v3 \
    && make install-gcc \
    && make install-target-libgcc \
    && make install-target-libstdc++-v3

# # ########################################################################### #
# # #                                  BUILD                                  # #
# # ########################################################################### #

FROM debian:${DEBIAN_VERSION} AS run

# 1. Define stage dependent arguments and environment variables

# Binaries
ARG PREFIX="/opt/cross"
ENV PATH=${PREFIX}/bin:${PATH}

# 2. Install runtime dependencies.

RUN --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
    && apt-get install --yes --no-install-recommends \
        libgmp10 \
        libisl23 \
        libmpc3 \
        libmpfr6

# 3. Copy build stage artefacts.

COPY --from=build ${PREFIX} ${PREFIX}

WORKDIR /kfs
