AS := as --32

LD := ld -m elf_i386

CC := cc -m32 -march=i386 -ffreestanding -fno-pie -fno-pic -fno-stack-protector -fno-builtin -fno-asynchronous-unwind-tables -fno-unwind-tables -O2 -Wall -Wextra

OUTPUT := out

.PHONY: build clean

build:
	mkdir -p $(OUTPUT)/bin
	mkdir -p $(OUTPUT)/obj

	$(AS) -o $(OUTPUT)/obj/kernel.o kernel/kernel.s
	$(CC) -o $(OUTPUT)/obj/vga.o -c kernel/vga.c
	$(CC) -o $(OUTPUT)/obj/exception.o -c kernel/exception.c
	$(CC) -o $(OUTPUT)/obj/time.o -c kernel/time.c
	$(CC) -o $(OUTPUT)/obj/main.o -c kernel/main.c
	$(LD) -T kernel/kernel.ld -o $(OUTPUT)/bin/kernel.bin \
		$(OUTPUT)/obj/kernel.o \
		$(OUTPUT)/obj/vga.o \
		$(OUTPUT)/obj/exception.o \
		$(OUTPUT)/obj/time.o \
		$(OUTPUT)/obj/main.o

	$(AS) -o $(OUTPUT)/obj/boot.o boot/boot.s
	$(LD) -T boot/boot.ld -o $(OUTPUT)/bin/boot.bin \
		$(OUTPUT)/obj/boot.o
	
	dd if=/dev/zero of=$(OUTPUT)/selat-os.img bs=512 count=2880
	dd if=$(OUTPUT)/bin/boot.bin of=$(OUTPUT)/selat-os.img bs=512 seek=0 conv=notrunc
	dd if=$(OUTPUT)/bin/kernel.bin of=$(OUTPUT)/selat-os.img bs=512 seek=1 conv=notrunc

clean:
	rm -rf $(OUTPUT)

run: build
	qemu-system-i386 -drive format=raw,file=$(OUTPUT)/selat-os.img,if=floppy