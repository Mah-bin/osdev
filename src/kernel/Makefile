BUILD_DIR?=build
ASM?=nasm
CC?=gcc
LD?=ld

ASMFLAGS=-f elf32
CFLAGS=-m32 -ffreestanding -fno-pie -fno-stack-protector -fno-asynchronous-unwind-tables -Wall -Wextra -O2
LDFLAGS=-m elf_i386 -T linker.ld --oformat binary

SOURCES_C=$(wildcard *.c)
SOURCES_ASM=$(wildcard *.asm)
OBJECTS_C=$(patsubst %.c, $(BUILD_DIR)/kernel/c/%.o, $(SOURCES_C))
OBJECTS_ASM=$(patsubst %.asm, $(BUILD_DIR)/kernel/asm/%.o, $(SOURCES_ASM))

.PHONY: all kernel clean always

all: kernel

kernel: $(BUILD_DIR)/kernel.bin

$(BUILD_DIR)/kernel.bin: $(OBJECTS_ASM) $(OBJECTS_C)
	$(LD) $(LDFLAGS) -o $@ $(OBJECTS_ASM) $(OBJECTS_C)

$(BUILD_DIR)/kernel/c/%.o: %.c always
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/kernel/asm/%.o: %.asm always
	$(ASM) $(ASMFLAGS) $< -o $@

always:
	mkdir -p $(BUILD_DIR)/kernel/c
	mkdir -p $(BUILD_DIR)/kernel/asm

clean:
	rm -rf $(BUILD_DIR)/kernel $(BUILD_DIR)/kernel.bin
