.code16
.att_syntax prefix

.section .text

.global boot

boot:
    cli

    movw $0x07C0, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss
    movw $0x7C00, %sp

    sti
    cld

    movw $message, %si
    call printMessage

    jmp halt

printMessage:
    pushw %ax
    pushw %bx

    xorb %bh, %bh
    movb $0x0E, %ah

printMessage_loop:
    lodsb
    testb %al, %al
    jz printMessage_end

    int $0x10
    jmp printMessage_loop

printMessage_end:
    popw %bx
    popw %ax
    ret

halt:
    cli
    hlt
    jmp halt

message:
    .ascii "Welcome to TermOS!"
    .byte 13, 10, 0

.org 510
.word 0xAA55