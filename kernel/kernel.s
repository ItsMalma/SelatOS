.code16
.att_syntax prefix

.equ KERNEL_BEG, 0x1000
.equ STACK_OFFS, 0xFFFE
.equ VGA, 0xB800

.section .text

.global kernel

kernel:
    cli

    movw %cs, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss

    movw $STACK_OFFS, %sp
    
    cld

    movw $message, %si
    movw $0x0, %di
    call printMessage

    jmp halt

printMessage:
    pushw %ax

    movw $VGA, %ax
    movw %ax, %es
    
    movb $0x0F, %ah

printMessage_loop:
    lodsb
    testb %al, %al
    jz printMessage_end

    stosw

    jmp printMessage_loop

printMessage_end:
    popw %ax
    ret

halt:
    hlt
    jmp halt

.org 1024

message:
    .ascii "Welcome to TermOS!"
    .byte 0
