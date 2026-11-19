# Usage: include docker/iso-toolchain/iso-toolchain.mk

#* *************************************************************************** *#
#* *                               REQUIREMENTS                              * *#
#* *************************************************************************** *#

iso_toolchain.required_variables := ISO_TOOLCHAIN_CONTAINER_NAME \
                                    ISO_TOOLCHAIN_USER \
                                    GRUB_PLATFORM

$(foreach variable,$(iso_toolchain.required_variables),$(if $(strip $($(variable))),,$(error $(variable) is undefined or empty)))

#* *************************************************************************** *#
#* *                                    ID                                   * *#
#* *************************************************************************** *#

iso_toolchain.directory      := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
iso_toolchain.image_name     := kfs-iso-toolchain:$(GRUB_PLATFORM)
iso_toolchain.container_name := $(ISO_TOOLCHAIN_CONTAINER_NAME)
iso_toolchain.user           := $(ISO_TOOLCHAIN_USER)

#* *************************************************************************** *#
#* *                                 HELPERS                                 * *#
#* *************************************************************************** *#

# $(1): workdir, relative to the project root.
define iso_toolchain.run
    docker exec --workdir /kfs/$(1) $(iso_toolchain.container_name)
endef

#* *************************************************************************** *#
#* *                                  RULES                                  * *#
#* *************************************************************************** *#

.PHONY: iso-toolchain.build
iso-toolchain.build:
	docker build \
		--build-arg GRUB_PLATFORM=$(GRUB_PLATFORM) \
		--tag $(iso_toolchain.image_name) \
		$(iso_toolchain.directory)

.PHONY: iso-toolchain.up
iso-toolchain.up: iso-toolchain.build
	docker container rm --force $(iso_toolchain.container_name)
	docker run --detach --rm --init \
		--name $(iso_toolchain.container_name) \
		--user $(iso_toolchain.user) \
		--security-opt label=disable \
		--volume $(CURDIR):/kfs \
		$(iso_toolchain.image_name) sleep infinity

.PHONY: iso-toolchain.down
iso-toolchain.down:
	docker container rm --force $(iso_toolchain.container_name)

.PHONY: iso-toolchain.purge
iso-toolchain.purge: iso-toolchain.down
	docker image rm --force $(iso_toolchain.image_name)
