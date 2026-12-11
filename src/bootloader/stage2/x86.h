#pragma once
#include "stdint.h"

void _cdecl x86_Video_WriteCharTeletype(char c, uint8_t page);
uint16_t _cdecl x86_GetDS(void);
int _cdecl x86_Disk_Read(uint8_t drive, uint16_t cylinder, uint16_t sector, uint16_t head, uint8_t count, uint16_t seg, uint16_t off);
void _cdecl x86_EnterProtectedMode(uint32_t kernelAddr);
