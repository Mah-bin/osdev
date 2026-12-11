#include "keyboard.h"
#include "io.h"
#include "vga.h"
#include <stdint.h>

static const char scancode_map[128] = {
    0,  27, '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '=', '\b',
    '\t', 'q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', '[', ']', '\n',
    0,  'a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', ';', '\'', '`',
    0,  '\\', 'z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/', 0,
    '*', 0, ' '
};

void kb_init(void)
{
    /* Unmask only IRQ1 (keyboard): 11111101b = 0xFD */
    write_port(0x21, 0xFD);
}

void keyboard_handler_main(void)
{
    uint8_t status = read_port(0x64);
    if (status & 0x01) {
        uint8_t scancode = read_port(0x60);
        if (!(scancode & 0x80) && scancode < 128) {
            char c = scancode_map[scancode];
            if (c)
                vga_putc(c);
        }
    }

    /* Send End of Interrupt (EOI) to Master PIC */
    write_port(0x20, 0x20);
}
