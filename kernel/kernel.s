.code32
.att_syntax prefix

.section .text

.global kernel

kernel:
    movw $0x0010, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl $0x00080000, %esp
    
    cld

    call setupIDT

    call setupGDT

    movw $0x0010, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl $0x00080000, %esp

    call checkA20
    
    call setupFPU

    movl $message, %esi
    call printMessage

    jmp halt

setupIDT:
    movl $0x00080000, %eax

    movl $ignoreInterrupt, %edx
    movw %dx, %ax

    movw $0x8E00, %dx

    movl $idt, %edi

    movl $256, %ecx

setupIDT_loop:
    movl %eax, 0(%edi)
    movl %edx, 4(%edi)

    addl $8, %edi

    decl %ecx
    jnz setupIDT_loop

    lidt idtDescriptor

    ret

setupGDT:
    lgdt gdtDescriptor
    ret

ignoreInterrupt:
    iret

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
    hlt
    jmp halt

message:
    .ascii "Welcome to TermOS!"
    .byte 0

.balign 4

idtDescriptor:
    .word (256 * 8) - 1
    .long idt

.balign 4

gdtDescriptor:
    .word (256 * 8) - 1
    .long gdt

.section .bss

.balign 8

idt:
    .skip 256 * 8

.section .data

.balign 8

gdt:
    .quad 0x0000000000000000
    .quad 0x00C09A00000007FF
    .quad 0x00C09200000007FF
    .quad 0x0000000000000000
    .fill 252, 8, 0

gdtEnd:
