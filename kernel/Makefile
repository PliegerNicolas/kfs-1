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
                   -Wall -Wextra -Werror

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

# Directories
SOURCES_DIR_PATH    := sources
INCLUDES_DIR_PATH   := includes
OBJECTS_DIR_PATH    := objects

include mk/sources.mk
include mk/objects.mk
include mk/includes.mk

#* *************************************************************************** *#
#* *                                  UTILS                                  * *#
#* *************************************************************************** *#

include mk/static/ansi-codes.mk
include mk/static/messages.mk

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

.PHONY: compiling
compiling:
	@$(call messages.compiling)

$(OBJECTS): | compiling

-include $(DEPENDENCIES)
$(OBJECTS_DIR_PATH)/%.c.o: $(SOURCES_DIR_PATH)/%.c
	@mkdir -p $(@D)
	@$(call messages.build_object,$<)
	@$(CC) $(CFLAGS) -MMD -MP -MF $(@:%.o=%.d) $(INCLUDE_FLAGS) -c $< -o $@

$(OBJECTS_DIR_PATH)/%.asm.o: $(SOURCES_DIR_PATH)/%.asm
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
