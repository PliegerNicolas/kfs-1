/* https://wiki.osdev.org/Bare_Bones & https://wiki.osdev.org/Linker_Scripts */

/* The bootloader will look at this image and start execution at the symbol designated as the entry point. */
ENTRY(_start)

/* Tell where the various sections of the object files will be put in the final image. */
SECTIONS
{
    . = 1M;
}
