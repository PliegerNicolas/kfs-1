#* *************************************************************************** *#
#* *                                    ID                                   * *#
#* *************************************************************************** *#

# Project
NAME                := kfs-1

# Docker: Compilation-toolchain
COMPILATION_TOOLCHAIN_CONTAINER_NAME := $(NAME)-compilation-toolchain
TARGET_TRIPLET      := i386-elf

# Docker: Iso-toolchain
ISO_TOOLCHAIN_CONTAINER_NAME := $(NAME)-iso-toolchain
GRUB_PLATFORM       := i386-pc

#* *************************************************************************** *#
#* *                                  DOCKER                                 * *#
#* *************************************************************************** *#

include docker/compilation-toolchain/compilation-toolchain.mk
include docker/iso-toolchain/iso-toolchain.mk

KERNEL_TOOLCHAIN_RUNNER := $(call compilation_toolchain.run,kernel)
ISO_TOOLCHAIN_RUNNER    := $(call iso_toolchain.run,iso)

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

# Must be explicited as 'all' is not the first rule to appear.
# include docker/**/*.mk includes other rules.
.DEFAULT_GOAL := all

.PHONY: all
all: compilation-toolchain.up iso-toolchain.up
	@$(MAKE) -C kernel COMPILATION_TOOLCHAIN_RUNNER="$(KERNEL_TOOLCHAIN_RUNNER)"
	@$(MAKE) -C iso ISO_TOOLCHAIN_RUNNER="$(ISO_TOOLCHAIN_RUNNER)"

.PHONY: iso
iso: all
	$(call create-iso,all)

.PHONY: clean
clean: compilation-toolchain.down iso-toolchain.down
	@$(MAKE) -C kernel $@
	@$(MAKE) -C iso $@

.PHONY: fclean
fclean: compilation-toolchain.down iso-toolchain.down
	@$(MAKE) -C kernel $@
	@$(MAKE) -C iso $@

.PHONY: re
re: fclean
	@$(MAKE) all

.PHONY: purge
purge: compilation-toolchain.purge iso-toolchain.purge
	@$(MAKE) fclean
