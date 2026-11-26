OUTPUT_FORMAT(elf32-i386)
OUTPUT_ARCH(i386)
ENTRY(preBoot)

SECTIONS
{
    . = 0;

    .text : {
        *(.text)
    }

    /DISCARD/ : {
        *(.note*)
        *(.comment)
    }
}