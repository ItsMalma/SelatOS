.code16
.att_syntax prefix

.equ OLD_BOOT, 0x07C0
.equ NEW_BOOT, 0x9000
.equ STACK_OFFS, 0x0400
.equ KERNEL_BEG, 0x1000

.section .text

.global setupBoot

setupBoot:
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

    movw $bootMessage, %si
    call printMessage

    movw $loadKernelMessage, %si
    call printMessage

    call loadKernel

    jmp halt

loadKernel:
    movw $KERNEL_BEG, %ax

    movw %ax, %es
    xorw %bx, %bx

    movw $0x0002, %cx
    movb $0x00, %dh

    movw $0x0201, %ax
    int $0x13

    jc loadKernel_fail

    ret

loadKernel_fail:
    xorb %ah, %ah
    int $0x13

    jmp loadKernel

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

drive:
    .byte 0

bootMessage:
    .ascii "Booting..."
    .byte 13, 10, 0

loadKernelMessage:
    .ascii "Loading kernel..."
    .byte 13, 10, 0

.org 510
.word 0xAA55