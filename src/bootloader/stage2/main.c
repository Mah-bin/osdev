#include "stdint.h"
#include "stdio.h"
#include "x86.h"
#include "fat.h"

void _cdecl cstart_(uint16_t bootDrive){
	puts("Hello world from C!\r\n");
	printf("Test %% %s %c %d %lx %llu %hd %hhd\n", "abc", 'z', 1, 2ul, 3ull, (short)4, (char)5);

	if (!fat_load_kernel((uint8_t)bootDrive, 0x1000)) {
		puts("Failed to load kernel.bin!\r\n");
		for (;;);
	}

	puts("Entering 32-bit Protected Mode...\r\n");
	x86_EnterProtectedMode(0x10000UL);
}
