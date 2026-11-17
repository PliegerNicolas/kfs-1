#* *************************************************************************** *#
#* *                                    ID                                   * *#
#* *************************************************************************** *#

# Project
NAME            := kfs-1

# Compilation flags and utils
CC              := gcc
CFLAGS          := -m32 -std=gnu23 \
                   -ffreestanding -fno-builtin -nostdlib -nodefaultlibs \
                   -fno-stack-protector \
                   -no-pie \
                   -Wall -Wextra -Werror -O3

# TODO: use the assembler that comes with gcc.
AS              := nasm
ASFLAGS         := -f elf32 \
                   -w+error

# Linkage
LD_FLAGS        := -T ./linker/i386-kernel.ld

# Artefact
ARTEFACT_NAME   := $(NAME).bin

# ISO
ISO_NAME        := $(NAME).iso
ISODIR_PATH     := iso

#* *************************************************************************** *#
#* *                                  FILES                                  * *#
#* *************************************************************************** *#

#* SOURCES (.c, .asm, ...) *#
SOURCES_DIR_PATH    := sources
SOURCES_FILE_NAMES  := kernel_boot.asm \
                       kernel_halt.asm \
                       kernel_main.c

define sources.files_in_directory
    $(foreach file,$(2),$(if $(filter $(1),$(dir $(file))),$(file)))
endef
define sources.sort_by_directory
    $(foreach directory,$(sort $(dir $(1))),$(sort $(call sources.files_in_directory,$(directory),$(1))))
endef

SOURCES             := $(addprefix $(SOURCES_DIR_PATH)/,$(call sources.sort_by_directory,$(SOURCES_FILE_NAMES)))

#* INCLUDES (.h) *#
INCLUDES_DIR_PATH   := includes
INCLUDE_FLAGS       := $(addprefix -I ,$(INCLUDES_DIR_PATH))

#* OBJECT (.o) *#
OBJECTS_DIR_PATH    := objects
OBJECTS             := $(patsubst $(SOURCES_DIR_PATH)/%,$(OBJECTS_DIR_PATH)/%.o,$(SOURCES))

#* DEPENDENCIES (.d) *#
DEPENDENCIES        := $(OBJECTS:%.o=%.d)

#* *************************************************************************** *#
#* *                                  UTILS                                  * *#
#* *************************************************************************** *#

include mk/ansi-codes.mk
include mk/messages.mk

#* *************************************************************************** *#
#* *                                  RULES                                  * *#
#* *************************************************************************** *#

.PHONY: all
all: $(ARTEFACT_NAME)

$(ARTEFACT_NAME): $(OBJECTS)
	@$(call messages.link,$@)
	@$(CC) $(CFLAGS) $(INCLUDE_FLAGS) -o $@ $(OBJECTS) $(LD_FLAGS)
	@$(call messages.success)

.PHONY: iso
iso: $(ARTEFACT_NAME)
	@$(call messages.iso,$(ISO_NAME))
	@cp $(ARTEFACT_NAME) $(ISODIR_PATH)/boot/
	@grub-mkrescue -o $(ISO_NAME) $(ISODIR_PATH)
	@rm -f $(ISODIR_PATH)/boot/$(ARTEFACT_NAME)
	@$(call messages.success)

-include $(DEPENDENCIES)
$(OBJECTS_DIR_PATH)/%.c.o: $(SOURCES_DIR_PATH)/%.c
	@$(call messages.compiling_once)
	@mkdir -p $(@D)
	@$(call messages.build_object,$<)
	@$(CC) $(CFLAGS) -MMD -MP -MF $(@:%.o=%.d) $(INCLUDE_FLAGS) -c $< -o $@

$(OBJECTS_DIR_PATH)/%.asm.o: $(SOURCES_DIR_PATH)/%.asm
	@$(call messages.compiling_once)
	@mkdir -p $(@D)
	@$(call messages.build_object,$<)
	@$(AS) $(ASFLAGS) -MD $(@:%.o=%.d) -MP $(INCLUDE_FLAGS) $< -o $@

.PHONY: clean
clean:
	@$(call messages.clean)
	@rm -rf $(OBJECTS_DIR_PATH)

.PHONY: fclean
fclean:
	@$(call messages.fclean)
	@rm -rf $(OBJECTS_DIR_PATH)
	@rm -f $(ARTEFACT_NAME)
	@rm -f $(ISODIR_PATH)/boot/$(ARTEFACT_NAME)
	@rm -f $(ISO_NAME)

.PHONY: re
re: fclean
	@$(MAKE) all
