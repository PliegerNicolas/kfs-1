# Usage: include mk/sources.mk

#* *************************************************************************** *#
#* *                                 SOURCES                                 * *#
#* *************************************************************************** *#

SOURCES_FILE_NAMES :=

# One file per line, relative to SOURCES_DIR_PATH.
SOURCES_FILE_NAMES += kernel_boot.asm
SOURCES_FILE_NAMES += kernel_halt.asm
SOURCES_FILE_NAMES += kernel_main.c