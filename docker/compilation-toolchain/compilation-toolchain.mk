# Usage: include docker/compilation-toolchain/compilation-toolchain.mk

#* *************************************************************************** *#
#* *                               REQUIREMENTS                              * *#
#* *************************************************************************** *#

compilation_toolchain.required_variables := COMPILATION_TOOLCHAIN_CONTAINER_NAME \
                                            COMPILATION_TOOLCHAIN_USER \
                                            TARGET_TRIPLET

$(foreach variable,$(compilation_toolchain.required_variables),$(if $(strip $($(variable))),,$(error $(variable) is undefined or empty)))

#* *************************************************************************** *#
#* *                                    ID                                   * *#
#* *************************************************************************** *#

compilation_toolchain.directory      := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
compilation_toolchain.image_name     := kfs-compilation-toolchain:$(TARGET_TRIPLET)
compilation_toolchain.container_name := $(COMPILATION_TOOLCHAIN_CONTAINER_NAME)
compilation_toolchain.user           := $(COMPILATION_TOOLCHAIN_USER)

#* *************************************************************************** *#
#* *                                 HELPERS                                 * *#
#* *************************************************************************** *#

# $(1): workdir, relative to the project root.
define compilation_toolchain.run
    docker exec --workdir /kfs/$(1) $(compilation_toolchain.container_name)
endef

#* *************************************************************************** *#
#* *                                  RULES                                  * *#
#* *************************************************************************** *#

.PHONY: compilation-toolchain.build
compilation-toolchain.build:
	docker build \
		--build-arg TARGET_TRIPLET=$(TARGET_TRIPLET) \
		--tag $(compilation_toolchain.image_name) \
		$(compilation_toolchain.directory)

.PHONY: compilation-toolchain.up
compilation-toolchain.up: compilation-toolchain.build
	docker container rm --force $(compilation_toolchain.container_name)
	docker run --detach --rm --init \
		--name $(compilation_toolchain.container_name) \
		--user $(compilation_toolchain.user) \
		--security-opt label=disable \
		--volume $(CURDIR):/kfs \
		$(compilation_toolchain.image_name) sleep infinity

.PHONY: compilation-toolchain.down
compilation-toolchain.down:
	docker container rm --force $(compilation_toolchain.container_name)

.PHONY: compilation-toolchain.purge
compilation-toolchain.purge: compilation-toolchain.down
	docker image rm --force $(compilation_toolchain.image_name)
