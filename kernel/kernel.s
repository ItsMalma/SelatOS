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

    call checkA20
    
    call setupFPU

    movl $message, %esi
    call printMessage

    jmp halt

checkA20:
    xorl %eax, %eax

checkA20_loop:
    incl %eax

    movl %eax, 0x00000000
    cmpl %eax, 0x00100000
    je checkA20_loop

    ret

setupFPU:
    movl %cr0, %eax
    andl $0x80000011, %eax

    testl $0x00000010, %eax
    jnz setupFPU_end

    orl $0x00000004, %eax

setupFPU_end:
    movl %eax, %cr0

    ret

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
