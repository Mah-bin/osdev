#include "stdint.h"
#include "stdio.h"
#include "x86.h"
#include "fat.h"

void _cdecl cstart_(uint16_t bootDrive){
	if (!fat_load_kernel((uint8_t)bootDrive, 0x1000)) {
		puts("Failed to load kernel.bin!\r\n");
		for (;;);
	}

	puts("Entering 32-bit Protected Mode...\r\n");
	x86_EnterProtectedMode(0x10000UL);
}
