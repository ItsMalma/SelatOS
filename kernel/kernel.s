.code32
.att_syntax prefix

.section .text

.global kernel

kernel:
    cli

    movw $0x0010, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl $0x00080000, %esp
    
    cld

    movl $message, %esi
    call printMessage

    jmp halt

printMessage:
    pushl %eax

    movl $0x000B8000, %edi
    
    movb $0x0F, %ah

printMessage_loop:
    lodsb
    testb %al, %al
    jz printMessage_end

    stosw

    jmp printMessage_loop

printMessage_end:
    popl %eax
    ret

halt:
    cli
    hlt
    jmp halt

message:
    .ascii "Welcome to TermOS!"
    .byte 0
