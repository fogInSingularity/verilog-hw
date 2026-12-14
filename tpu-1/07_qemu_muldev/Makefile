ARM_PREFIX ?= arm-none-eabi-

AS=$(ARM_PREFIX)as
LD=$(ARM_PREFIX)ld
CC=$(ARM_PREFIX)gcc
OBJCOPY=$(ARM_PREFIX)objcopy
OBJDUMP=$(ARM_PREFIX)objdump
READELF=$(ARM_PREFIX)readelf

BIN=muldev

.PHONY: all qemu clean

all:
	$(AS) start.s -o start.o
	$(CC) -mcpu=cortex-a15 $(BIN).c -g -c -o $(BIN).o
	$(LD) -T virt.ld $(BIN).o start.o -o $(BIN).elf
	$(OBJCOPY) -O binary $(BIN).elf $(BIN).bin
	$(OBJDUMP) -d --visualize-jumps $(BIN).elf

qemu: qemu/build/build.ninja
	$(MAKE) -C qemu/build qemu-system-arm

qemu/build/build.ninja:
	mkdir -p qemu/build
	cd qemu/build && ../configure --target-list=arm-softmmu

clean:
	rm -f *.o *.elf *.bin
