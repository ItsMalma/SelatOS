.code32
.att_syntax prefix

.section .text

.extern kernelMain, handleException, handleTimer

.global kernel, readPageFaultAddress

.macro SET_IDT_GATE vector, handler
    pushl %eax
    pushl %edx
    pushl %edi

    movl \vector, %eax
    movl \handler, %edx

    leal idt(, %eax, 8), %edi

    movw %dx, 0(%edi)
    movw $0x0008, 2(%edi)
    movw $0x8E00, 4(%edi)
    
    shrl $16, %edx
    movw %dx, 6(%edi)

    popl %edi
    popl %edx
    popl %eax
.endm

pageDirectory:
kernel:
    movw $0x0010, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl $0x00080000, %esp
    
    cld

    call clearBSS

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

    jmp start

clearBSS:
    pushl %eax
    pushl %ecx
    pushl %edi

    movl $bssStart, %edi

    movl $bssEnd, %ecx
    subl %edi, %ecx

    xorl %eax, %eax

    cld
    rep stosb

    popl %edi
    popl %ecx
    popl %eax
    ret

setupIDT:
    xorl %ecx, %ecx

setupIDT_loop:
    SET_IDT_GATE %ecx, $unhandledInterrupt

    incl %ecx
    cmpl $256, %ecx
    jb setupIDT_loop

    SET_IDT_GATE $0x00000000, $divisionErrorInterrupt
    SET_IDT_GATE $0x00000003, $breakpointInterrupt
    SET_IDT_GATE $0x0000000D, $generalProtectionFaultInterrupt
    SET_IDT_GATE $0x0000000E, $pageFaultInterrupt
    SET_IDT_GATE $0x00000020, $timerInterrupt

    lidt idtDescriptor

    ret

setupGDT:
    lgdt gdtDescriptor
    ret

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

.org 0x1000

page0:

.org 0x2000

page1:

.org 0x3000

page2:

.org 0x4000

unhandledInterrupt:
    jmp exceptionInterrupt

divisionErrorInterrupt:
    pushl $0x00000000
    pushl $0x00000000

    jmp exceptionInterrupt

breakpointInterrupt:
    pushl $0x00000000
    pushl $0x00000003

    jmp exceptionInterrupt

generalProtectionFaultInterrupt:
    pushl $0x0000000D

    jmp exceptionInterrupt

pageFaultInterrupt:
    pushl $0x0000000E

    jmp exceptionInterrupt

exceptionInterrupt:
    pushal

    cld

    movl %esp, %ebx

    andl $0xFFFFFFF0, %esp
    subl $0x0000000C, %esp

    pushl %ebx

    call handleException

    testl %eax, %eax
    jz halt

    movl %ebx, %esp

    popal

    addl $8, %esp

    iret

timerInterrupt:
    pushal

    cld

    movl %esp, %ebx

    andl $0xFFFFFFF0, %esp

    call handleTimer

    movb $0x20, %al
    outb %al, $0x20

    movl %ebx, %esp

    popal

    iret

readPageFaultAddress:
    movl %cr2, %eax

    ret

start:
    call setupPaging

    call setupTimer

    call kernelMain

    sti

    jmp idle

setupPaging:
    movl $(1024 * 3), %ecx

    xorl %eax, %eax
    xorl %edi, %edi

    cld
    rep stosl

    movl $(page0 + 0x7), pageDirectory
    movl $(page1 + 0x7), pageDirectory + 4

    movl $0x007FF007, %eax
    movl $(page1 + 4092), %edi

    std

setupPaging_loop:
    stosl

    subl $0x1000, %eax
    jge setupPaging_loop

    cld

    xorl %eax, %eax
    movl %eax, %cr3

    movl %cr0, %eax
    orl $0x80000000, %eax
    movl %eax, %cr0

    ret

setupTimer:
    movb $0x36, %al
    outb %al, $0x43

    movb $0x9B, %al
    outb %al, $0x40
    movb $0x2E, %al
    outb %al, $0x40

    movb $0xFE, %al
    outb %al, $0x21

    ret

idle:
    hlt

    jmp idle

halt:
    cli

    hlt

    jmp halt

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
    .quad 0x00C09A00000007FF # code segment
    .quad 0x00C09200000007FF # data segment
    .quad 0x0000000000000000
    .fill 252, 8, 0

gdtEnd:
