#* *************************************************************************** *#
#* *                                    ID                                   * *#
#* *************************************************************************** *#

# Project
NAME            := kfs-1

# Artefacts
ARTEFACT_NAME   := $(NAME).bin
ISO_NAME        := $(NAME).iso

# The kernel binary, built by kernel/Makefile, mounted read-only alongside this directory.
KERNEL_BIN      := /kernel/$(ARTEFACT_NAME)

#* *************************************************************************** *#
#* *                                  RULES                                  * *#
#* *************************************************************************** *#

.PHONY: all
all: $(ISO_NAME)

$(ISO_NAME): boot/$(ARTEFACT_NAME)
	grub-mkrescue -o $@ .
	rm -f boot/$(ARTEFACT_NAME)

boot/$(ARTEFACT_NAME): $(KERNEL_BIN)
	mkdir -p boot
	cp $(KERNEL_BIN) boot/

.PHONY: clean
clean:
	rm -f boot/$(ARTEFACT_NAME)

.PHONY: fclean
fclean: clean
	rm -f $(ISO_NAME)

.PHONY: re
re: fclean
	@$(MAKE) all
