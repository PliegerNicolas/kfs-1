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
#* *                                  DOCKER                                 * *#
#* *************************************************************************** *#

define compilation-toolchain
	docker build \
		--build-arg TARGET_TRIPLET=${TARGET_TRIPLET} \
		--tag kfs-compilation-toolchain:${TARGET_TRIPLET} \
		./docker/compilation-toolchain
	docker run \
		--rm \
		--init \
		--user ${HOST_MAPPED_UID}:${HOST_MAPPED_GID} \
		--volume ./kernel:/kfs \
		kfs-compilation-toolchain:${TARGET_TRIPLET} \
		$(1)
endef

#* *************************************************************************** *#
#* *                                  RULES                                  * *#
#* *************************************************************************** *#

.PHONY: all
all:
	$(call compilation-toolchain,all)

.PHONY: iso
iso:
	$(call compilation-toolchain,iso)

.PHONY: clean
clean:
	$(call compilation-toolchain,clean)

.PHONY: fclean
fclean:
	$(call compilation-toolchain,fclean)

.PHONY: re
re: fclean
