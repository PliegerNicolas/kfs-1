# Usage: include mk/includes.mk

#* *************************************************************************** *#
#* *                               REQUIREMENTS                              * *#
#* *************************************************************************** *#

includes.required_variables := INCLUDES_DIR_PATH

$(foreach variable,$(includes.required_variables),$(if $(strip $($(variable))),,$(error $(variable) is undefined or empty)))

#* *************************************************************************** *#
#* *                                  EXPORT                                 * *#
#* *************************************************************************** *#

INCLUDE_FLAGS       := $(addprefix -I ,$(INCLUDES_DIR_PATH))
