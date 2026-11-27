.code16
.att_syntax prefix

.equ OLD_BOOT, 0x07C0
.equ NEW_BOOT, 0x9000
.equ STACK_OFFS, 0x0400
.equ KERNEL_BEG, 0x1000
.equ KERNEL_SECTORS, 37

.section .text

.global setupBoot

.macro IO_WAIT
    pushw %ax

    xorb %al, %al
    outb %al, $0x80

    popw %ax
.endm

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

    xorb %al, %al
    movw $0x03F2, %dx
    outb %al, %dx

    call moveKernel

    movw %cs, %ax
    movw %ax, %ds

    lidt idtDescriptor
    lgdt gdtDescriptor

    call enableA20
    
    call remapPIC

    movw $0x0001, %ax
    lmsw %ax

    ljmp $0x08, $0

loadKernel:
    movw $KERNEL_BEG, %ax
    movw %ax, %es
    xorw %bx, %bx

loadKernel_loop:
    call readSector

    decw remainingSectors
    jz loadKernel_end

    addw $512, %bx
    jnc loadKernel_update

    movw %es, %ax
    addw $0x1000, %ax
    movw %ax, %es

loadKernel_update:
    call updateCHS
    jmp loadKernel_loop

loadKernel_end:
    ret

updateCHS:
    incb sector
    cmpb $18, sector
    jbe updateCHS_end
    movb $1, sector

    incb head
    cmpb $2, head
    jb updateCHS_end
    movb $0, head

    incb cylinder

updateCHS_end:
    ret

readSector:
    pushw %ax
    pushw %cx
    pushw %dx

readSector_loop:
    movb cylinder, %ch
    movb sector, %cl
    movb head, %dh

    movw $0x0201, %ax
    int $0x13
    jnc readSector_end

    xorb %ah, %ah
    int $0x13

    jmp readSector_loop
    
readSector_end:
    popw %dx
    popw %cx
    popw %ax
    ret

moveKernel:
    xorw %ax, %ax
    xorw %si, %si
    xorw %di, %di

    cli
    cld

moveKernel_loop:
    movw %ax, %es

    addw $0x1000, %ax
    cmpw $NEW_BOOT, %ax
    jae moveKernel_end

    movw %ax, %ds

    movw $0x8000, %cx
    rep movsw

    jmp moveKernel_loop

moveKernel_end:
    ret

enableA20:
    call enableA20_wait
    movb $0xD1, %al
    outb %al, $0x64

    call enableA20_wait
    movb $0xDF, %al
    outb %al, $0x60

    call enableA20_wait

    ret

enableA20_wait:
    inb $0x64, %al

    testb $0x2, %al
    jnz enableA20_wait

    ret

remapPIC:
    movb $0x11, %al
    outb %al, $0x20
    IO_WAIT
    outb %al, $0xA0
    IO_WAIT

    movb $0x20, %al
    outb %al, $0x21
    IO_WAIT
    movb $0x28, %al
    outb %al, $0xA1
    IO_WAIT

    movb $0x04, %al
    outb %al, $0x21
    IO_WAIT

    movb $0x02, %al
    outb %al, $0xA1
    IO_WAIT

    movb $0x01, %al
    outb %al, $0x21
    IO_WAIT
    outb %al, $0xA1
    IO_WAIT

    movb $0xFF, %al
    outb %al, $0x21
    IO_WAIT
    outb %al, $0xA1
    IO_WAIT

    ret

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

cylinder:
    .byte 0

head:
    .byte 0

sector:
    .byte 2

remainingSectors:
    .word KERNEL_SECTORS

bootMessage:
    .ascii "Booting..."
    .byte 13, 10, 0

loadKernelMessage:
    .ascii "Loading kernel..."
    .byte 13, 10, 0

.balign 8

gdt:
    .quad 0x0000000000000000
    .quad 0x00C09A00000007FF # code segment
    .quad 0x00C09200000007FF # data segment

gdtEnd:

.balign 4

gdtDescriptor:
    .word gdtEnd - gdt - 1
    .long (NEW_BOOT * 16) + gdt

.balign 4

idtDescriptor:
    .word 0
    .long 0

.org 510
.word 0xAA55