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

define create-iso
	docker build \
		--tag kfs-create-iso \
		./docker/create-iso
	docker run \
		--rm \
		--init \
		--user ${HOST_MAPPED_UID}:${HOST_MAPPED_GID} \
		--volume ./iso:/kfs \
		--volume ./kernel:/kernel:ro \
		kfs-create-iso \
		$(1)
endef

#* *************************************************************************** *#
#* *                                  RULES                                  * *#
#* *************************************************************************** *#

.PHONY: all
all:
	$(call compilation-toolchain,all)

.PHONY: iso
iso: all
	$(call create-iso,all)

.PHONY: clean
clean:
	$(call compilation-toolchain,clean)
	$(call create-iso,clean)

.PHONY: fclean
fclean:
	$(call compilation-toolchain,fclean)
	$(call create-iso,fclean)

.PHONY: re
re: fclean all
