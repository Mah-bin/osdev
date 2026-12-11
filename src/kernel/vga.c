#include "vga.h"
#include "io.h"
#include <stdint.h>

#define VGA_WIDTH  80
#define VGA_HEIGHT 25
#define VGA_COLOR  0x07  /* light grey on black */

static volatile uint16_t* const VGA_MEM = (volatile uint16_t*)0xB8000;
static int cursor_x = 0;
static int cursor_y = 0;

static void update_cursor(void)
{
    uint16_t pos = (uint16_t)(cursor_y * VGA_WIDTH + cursor_x);
    write_port(0x3D4, 0x0F);
    write_port(0x3D5, (uint8_t)(pos & 0xFF));
    write_port(0x3D4, 0x0E);
    write_port(0x3D5, (uint8_t)((pos >> 8) & 0xFF));
}

static void scroll(void)
{
    for (int y = 1; y < VGA_HEIGHT; y++) {
        for (int x = 0; x < VGA_WIDTH; x++) {
            VGA_MEM[(y - 1) * VGA_WIDTH + x] = VGA_MEM[y * VGA_WIDTH + x];
        }
    }
    for (int x = 0; x < VGA_WIDTH; x++) {
        VGA_MEM[(VGA_HEIGHT - 1) * VGA_WIDTH + x] = ((uint16_t)VGA_COLOR << 8) | ' ';
    }
    cursor_y = VGA_HEIGHT - 1;
}

void vga_clear(void)
{
    for (int i = 0; i < VGA_WIDTH * VGA_HEIGHT; i++) {
        VGA_MEM[i] = ((uint16_t)VGA_COLOR << 8) | ' ';
    }
    cursor_x = 0;
    cursor_y = 0;
    update_cursor();
}

void vga_putc(char c)
{
    if (c == '\n') {
        cursor_x = 0;
        cursor_y++;
    } else if (c == '\b') {
        if (cursor_x > 0) {
            cursor_x--;
            VGA_MEM[cursor_y * VGA_WIDTH + cursor_x] = ((uint16_t)VGA_COLOR << 8) | ' ';
        }
    } else {
        VGA_MEM[cursor_y * VGA_WIDTH + cursor_x] = ((uint16_t)VGA_COLOR << 8) | (uint8_t)c;
        cursor_x++;
        if (cursor_x >= VGA_WIDTH) {
            cursor_x = 0;
            cursor_y++;
        }
    }

    if (cursor_y >= VGA_HEIGHT)
        scroll();

    update_cursor();
}

void vga_puts(const char* str)
{
    while (*str) {
        vga_putc(*str++);
    }
}
