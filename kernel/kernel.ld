OUTPUT_FORMAT(binary)
OUTPUT_ARCH(i386)
ENTRY(kernel)

SECTIONS
{
    . = 0;

    .text : {
        *(.text)
        *(.text.*)
    }

    .data : {
        *(.data)
        *(.data.*)
    }

    .rodata : {
        *(.rodata)
        *(.rodata.*)
    }

    .bss (NOLOAD) : {
        . = ALIGN(8);

        bssStart = .;

        *(.bss)
        *(.bss.*)
        *(COMMON)

        . = ALIGN(8);

        bssEnd = .;
    }

    /DISCARD/ : {
        *(.note*)
        *(.comment)
        *(.eh_frame*)
    }
}