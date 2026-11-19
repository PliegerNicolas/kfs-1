# syntax=docker/dockerfile:1

# Packages a Multiboot kernel binary into a bootable GRUB ISO, by running
# the Makefile of the mounted project with grub-mkrescue available.
#
# Usage:
#   ROOTLESS: docker run --rm --user "0:0" --volume "${PWD}":/kfs <image> [target...]
#   ROOTFUL:  docker run --rm --user "$(id -u):$(id -g)" --volume "${PWD}":/kfs <image> [target...]
#
# Documentation:
#   --volume <project>:/kfs
#       Must map to the folder holding the Makefile to run. Artefacts are written accordingly.
#   --user <uid>:<gid>
#       Must map to the host user, so artefacts are owned by it.
#       Usually 1000:1000 or 0:0. Differs between rootless and rootful Docker. (cf. https://docs.docker.com/engine/security/rootless/uid-gid-mapping/)

########################################################################### #
#                               CUSTOMIZABLE                              # #
########################################################################### #

ARG DEBIAN_VERSION=12.15-slim

########################################################################### #
#                                   RUN                                   # #
########################################################################### #

FROM debian:${DEBIAN_VERSION} AS run

# 1. Install dependencies.

RUN --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
    && apt-get install --yes --no-install-recommends \
        grub-common \
        grub-pc-bin \
        make \
        mtools \
        xorriso

# 2. Configure the runtime environment.

WORKDIR /kfs

# 3. Run make, targets default to "all".

ENTRYPOINT [ "make" ]
CMD [ "all" ]
