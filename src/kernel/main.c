#include "vga.h"
#include "idt.h"
#include "keyboard.h"
#include "io.h"

void kernel_main(void)
{
    vga_clear();
    vga_puts("32-bit Protected Mode Kernel Loaded!\n");
    vga_puts("Type on your keyboard: ");

    idt_init();
    kb_init();
    enable_interrupts();

    for (;;) {
        __asm__ volatile ("hlt");
    }
}
