# STEELBALLOS

A tiny x86 operating system I'm building from scratch to learn how computers
actually start up and what an OS really does underneath everything.

Right now it boots from a 1.44 MB floppy image, loads itself in two stages,
switches the CPU into 32-bit protected mode, and drops into a small C kernel
that clears the screen and lets you type. That's it so far — but every
byte of it, from the boot sector to the keyboard handler, runs without any
existing OS or C library underneath.

## How it boots

1. **Stage 1** (`src/bootloader/stage1`) — a 512-byte boot sector written in
   assembly. The BIOS loads it to `0x7C00`; it reads the FAT12 filesystem,
   finds `STAGE2.BIN` and loads it.
2. **Stage 2** (`src/bootloader/stage2`) — 16-bit C (Open Watcom) and
   assembly. It finds and loads `KERNEL.BIN`, enables A20, sets up a GDT and
   switches to 32-bit protected mode.
3. **Kernel** (`src/kernel`) — a small 32-bit monolithic kernel written in C.
   Everything, including the drivers, runs together in ring 0: its own VGA
   text driver, an interrupt table, and an interrupt-driven keyboard driver.

## Building

You'll need `nasm`, Open Watcom v2, `gcc` (with 32-bit support), `make`,
`dosfstools` and `mtools`. Then:

    make
    qemu-system-i386 -fda build/main_floppy.img

## Progress log

See [CHANGELOG.md](CHANGELOG.md) for notes.