.code16
.att_syntax prefix

.equ KERNEL_BEG, 0x1000
.equ STACK_OFFS, 0xFFFE

.section .text

.global kernel

kernel:
    cli

    movw %cs, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss

    movw $STACK_OFFS, %sp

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

.org 1024

message:
    .ascii "Kernel loaded!"
    .byte 13, 10, 0
