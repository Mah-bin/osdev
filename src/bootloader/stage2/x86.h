#pragma once
#include "stdint.h"

void _cdecl x86_Video_WriteCharTeletype(char c, uint8_t page);
void _cdecl x86_div64_32(uint64_t dividend, uint32_t divisor, uint64_t* quotientOut, uint32_t* remainderOut);

uint8_t _cdecl x86_inb(uint16_t port);
void _cdecl x86_outb(uint16_t port, uint8_t value);

uint16_t _cdecl x86_GetDS(void);
int _cdecl x86_Disk_Read(uint8_t drive, uint16_t cylinder, uint16_t sector, uint16_t head, uint8_t count, uint16_t seg, uint16_t off);
void _cdecl x86_EnterProtectedMode(uint32_t kernelAddr);
