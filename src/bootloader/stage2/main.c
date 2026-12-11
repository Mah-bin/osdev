#include "stdint.h"
#include "stdio.h"

void _cdecl cstart_(uint16_t bootDrive){
	puts("Hello world from C!\r\n");
	printf("Test %% %s %c %d %lx %llu %hd %hhd\n", "abc", 'z', 1, 2ul, 3ull, (short)4, (char)5);
	for (;;);
}
