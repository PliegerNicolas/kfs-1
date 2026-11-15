# Usage: include mk/objects.mk

#* *************************************************************************** *#
#* *                               REQUIREMENTS                              * *#
#* *************************************************************************** *#

objects.required_variables := SOURCES_DIR_PATH OBJECTS_DIR_PATH SOURCES_FILE_NAMES

$(foreach variable,$(objects.required_variables),$(if $(strip $($(variable))),,$(error $(variable) is undefined or empty)))

#* *************************************************************************** *#
#* *                                  UTILS                                  * *#
#* *************************************************************************** *#

define objects.files_in_directory
    $(foreach file,$(2),$(if $(filter $(1),$(dir $(file))),$(file)))
endef

define objects.sort_by_directory
    $(foreach directory,$(sort $(dir $(1))),$(sort $(call objects.files_in_directory,$(directory),$(1))))
endef

#* *************************************************************************** *#
#* *                                  EXPORT                                 * *#
#* *************************************************************************** *#

SOURCES             := $(addprefix $(SOURCES_DIR_PATH)/,$(call objects.sort_by_directory,$(SOURCES_FILE_NAMES)))
OBJECTS             := $(patsubst $(SOURCES_DIR_PATH)/%,$(OBJECTS_DIR_PATH)/%.o,$(SOURCES))
DEPENDENCIES        := $(OBJECTS:%.o=%.d)
