# Usage: include mk/sources.mk

#* *************************************************************************** *#
#* *                                 SOURCES                                 * *#
#* *************************************************************************** *#

SOURCES_FILE_NAMES :=

# One file per line, relative to SOURCES_DIR_PATH.
SOURCES_FILE_NAMES += boot.asm
SOURCES_FILE_NAMES += halt.asm
SOURCES_FILE_NAMES += kmain.c