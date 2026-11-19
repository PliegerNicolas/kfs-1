#* *************************************************************************** *#
#* *                                    ID                                   * *#
#* *************************************************************************** *#

# Project
NAME                := kfs-1

# Artefacts
ARTEFACT_NAME       := $(NAME).bin
ISO_NAME            := $(NAME).iso

# The kernel binary, built by kernel/Makefile, mounted read-only alongside this directory.
KERNEL_BIN          := /kernel/$(ARTEFACT_NAME)

# GRUB configuration (versioned)
GRUB_CFG            := grub/grub.cfg

# Staging directory: its content becomes the root of the ISO.
STAGING_DIR         := staging
STAGING_BOOT_DIR    := $(STAGING_DIR)/boot
STAGING_GRUB_DIR    := $(STAGING_BOOT_DIR)/grub

# Extra options for grub-mkrescue (e.g. to reduce the ISO size).
GRUB_MKRESCUE_FLAGS :=

#* *************************************************************************** *#
#* *                                  RULES                                  * *#
#* *************************************************************************** *#

.PHONY: all
all: $(ISO_NAME)

$(ISO_NAME): $(STAGING_BOOT_DIR)/$(ARTEFACT_NAME) $(STAGING_GRUB_DIR)/grub.cfg
	grub-mkrescue $(GRUB_MKRESCUE_FLAGS) -o $@ $(STAGING_DIR)

$(STAGING_BOOT_DIR)/$(ARTEFACT_NAME): $(KERNEL_BIN)
	mkdir -p $(@D)
	cp $< $@

$(STAGING_GRUB_DIR)/grub.cfg: $(GRUB_CFG)
	mkdir -p $(@D)
	cp $< $@

.PHONY: clean
clean:
	rm -rf $(STAGING_DIR)

.PHONY: fclean
fclean: clean
	rm -f $(ISO_NAME)

.PHONY: re
re: fclean
	@$(MAKE) all