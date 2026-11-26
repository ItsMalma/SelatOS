AS := as
LD := ld

OUTPUT := out

.PHONY: build clean

build:
	mkdir -p $(OUTPUT)/bin
	mkdir -p $(OUTPUT)/obj

	$(AS) --32 -o $(OUTPUT)/obj/boot.o boot/boot.s
	$(AS) --32 -o $(OUTPUT)/obj/kernel.o kernel/kernel.s

	$(LD) -m elf_i386 -T boot/boot.ld -o $(OUTPUT)/bin/boot.bin \
		$(OUTPUT)/obj/boot.o
	$(LD) -m elf_i386 -T kernel/kernel.ld -o $(OUTPUT)/bin/kernel.bin \
		$(OUTPUT)/obj/kernel.o
	
	dd if=/dev/zero of=$(OUTPUT)/term-os.img bs=512 count=2880
	dd if=$(OUTPUT)/bin/boot.bin of=$(OUTPUT)/term-os.img bs=512 seek=0 conv=notrunc
	dd if=$(OUTPUT)/bin/kernel.bin of=$(OUTPUT)/term-os.img bs=512 seek=1 conv=notrunc

clean:
	rm -rf $(OUTPUT)

run: build
	qemu-system-i386 -drive format=raw,file=$(OUTPUT)/term-os.img,if=floppy