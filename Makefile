AS := as
LD := ld

OUTPUT := out

.PHONY: build clean

build:
	mkdir -p $(OUTPUT)/bin
	mkdir -p $(OUTPUT)/obj

	$(AS) --32 -o $(OUTPUT)/obj/boot.o boot/boot.s

	$(LD) -m elf_i386 -T boot/boot.ld --oformat binary -o $(OUTPUT)/bin/boot.bin \
		$(OUTPUT)/obj/boot.o
	
	truncate -s 1474560 $(OUTPUT)/term-os.img
	dd if=$(OUTPUT)/bin/boot.bin of=$(OUTPUT)/term-os.img conv=notrunc status=none

clean:
	rm -rf $(OUTPUT)

run: build
	qemu-system-i386 -drive format=raw,file=$(OUTPUT)/term-os.img,if=floppy