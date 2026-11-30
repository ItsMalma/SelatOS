AS := as
LD := ld
CC := cc

OUTPUT := out

.PHONY: build clean

build:
	mkdir -p $(OUTPUT)/bin
	mkdir -p $(OUTPUT)/obj

	$(AS) --32 -o $(OUTPUT)/obj/kernel.o kernel/kernel.s
	$(CC) -m32 -march=i386 -ffreestanding -fno-pie -fno-pic -fno-stack-protector -fno-builtin -fno-asynchronous-unwind-tables -fno-unwind-tables -O2 -Wall -Wextra -o $(OUTPUT)/obj/main.o \
		-c kernel/main.c
	$(LD) -m elf_i386 -T kernel/kernel.ld -o $(OUTPUT)/bin/kernel.bin \
		$(OUTPUT)/obj/kernel.o \
		$(OUTPUT)/obj/main.o

	$(AS) --32 -o $(OUTPUT)/obj/boot.o boot/boot.s
	$(LD) -m elf_i386 -T boot/boot.ld -o $(OUTPUT)/bin/boot.bin \
		$(OUTPUT)/obj/boot.o
	
	dd if=/dev/zero of=$(OUTPUT)/selat-os.img bs=512 count=2880
	dd if=$(OUTPUT)/bin/boot.bin of=$(OUTPUT)/selat-os.img bs=512 seek=0 conv=notrunc
	dd if=$(OUTPUT)/bin/kernel.bin of=$(OUTPUT)/selat-os.img bs=512 seek=1 conv=notrunc

clean:
	rm -rf $(OUTPUT)

run: build
	qemu-system-i386 -drive format=raw,file=$(OUTPUT)/selat-os.img,if=floppy