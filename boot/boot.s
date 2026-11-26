.code16
.att_syntax prefix

.section .text

.equ OLD_BOOT, 0x07C0
.equ NEW_BOOT, 0x9000
.equ STACK_OFFS, 0x0400

.global preBoot

preBoot:
    cli

    movw $OLD_BOOT, %ax
    movw %ax, %ds
    xorw %si, %si

    movw $NEW_BOOT, %ax
    movw %ax, %es
    xorw %di, %di

    movw $256, %cx
    cld
    rep movsw

    ljmp $NEW_BOOT, $boot

boot:
    movw %cs, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss

    movw $STACK_OFFS, %sp

    sti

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
    .ascii "Booting..."
    .byte 13, 10, 0

.org 510
.word 0xAA55