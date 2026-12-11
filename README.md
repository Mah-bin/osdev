# Creating an OS on my own

## Wed, 2 Dec 2026
- Assmebled bootloader and kernel.
- Created floppy image.
- Formatted image as FAT12 and wrote bootloader.
- Prints a string to the screen.

## Sat, 5 Dec 2026
- Reading from disk.
- Implemented LBA to CHS conversion as int 13h expects disk locations in CHS.
- Error Handlers.

## Sun, 6 Dec 2026
- Bootloader now finds and loads the kernel from the FAT12 disk and jumps to it.
- Reads the drive geometry from the BIOS and computes the root directory location from the BPB.
- Read the root directory into memory and searched its 32-byte entries for KERNEL.BIN.
- Loads the FAT and follows the kernel's cluster chain (12-bit FAT12 entries) to read it into memory.
- Jumps to the kernel at 0x2000:0000, which prints its own message.

## Tue, 8 Dec 2026 
- Split bootloader into two stages due to increasing complexity.
- Integrating a C compiler: open watcom v2.
- Wrote the linker script.
- Created the entry point.
- Implementing screen output: stdio.h (putc() and puts()) and stdint.h. 

## Fri, 11 Dec 2026
- Implemented printf().
- Added low-level port I/O wrappers in assembly.
- Implemented a FAT12 loader in C
- Transitioned from 16-bit Real Mode to 32-bit Protected Mode.
- Implemented a direct VGA text-mode screen driver.
- Ported stdio.h (putc(), puts(), printf()) to the 32-bit kernel on top of the VGA driver.
- Set up the 256-entry IDT.
- Implemented an interrupt-driven PS/2 keyboard driver.
