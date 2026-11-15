#* *************************************************************************** *#
#* *                                    ID                                   * *#
#* *************************************************************************** *#

# Project
NAME            := kfs-1

# ARTEFACTS & PATH(S)
KERNEL_BIN      := ./kernel/${NAME}.bin

# DOCKER CONFIG
TARGET_TRIPLET  ?= i386-elf
HOST_MAPPED_UID ?= 0
HOST_MAPPED_GID ?= 0

#* *************************************************************************** *#
#* *                                  RULES                                  * *#
#* *************************************************************************** *#

.PHONY: all
all:


.PHONY: compile
compile:
	docker build \
		--build-arg TARGET_TRIPLET=${TARGET_TRIPLET} \
		--tag kfs-compilation-toolchain:${TARGET_TRIPLET} \
		./docker/compilation-toolchain
	docker run \
		--rm \
		--init \
		--user ${HOST_MAPPED_UID}:${HOST_MAPPED_GID} \
		--volume ./kernel:/kfs \
		kfs-compilation-toolchain:${TARGET_TRIPLET}

.PHONY: clean
clean:

.PHONY: fclean
fclean:

.PHONY: re
re: fclean
