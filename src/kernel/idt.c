#include "idt.h"
#include "io.h"

extern void load_idt(struct IDT_ptr* idt_ptr);
extern void keyboard_handler(void);

static struct IDT_entry IDT[IDT_SIZE];
static struct IDT_ptr idt_descriptor;

void idt_init(void)
{
    uint32_t keyboard_address = (uint32_t)keyboard_handler;

    for (int i = 0; i < IDT_SIZE; i++) {
        IDT[i].offset_lowerbits  = 0;
        IDT[i].selector          = 0;
        IDT[i].zero              = 0;
        IDT[i].type_attr         = 0;
        IDT[i].offset_higherbits = 0;
    }

    /* Populate IRQ1 (keyboard) at interrupt 0x21 */
    IDT[0x21].offset_lowerbits  = (uint16_t)(keyboard_address & 0xFFFF);
    IDT[0x21].selector          = 0x08;
    IDT[0x21].zero              = 0;
    IDT[0x21].type_attr         = 0x8E;
    IDT[0x21].offset_higherbits = (uint16_t)((keyboard_address >> 16) & 0xFFFF);

    /* ICW1 - begin PIC initialization */
    write_port(0x20, 0x11);
    write_port(0xA0, 0x11);

    /* ICW2 - remap PIC offsets to 0x20 and 0x28 */
    write_port(0x21, 0x20);
    write_port(0xA1, 0x28);

    /* ICW3 - cascading (Master: slave on IRQ2, Slave: cascade ID 2) */
    write_port(0x21, 0x04);
    write_port(0xA1, 0x02);

    /* ICW4 - 8086 mode */
    write_port(0x21, 0x01);
    write_port(0xA1, 0x01);

    /* Mask all IRQs until drivers unmask what they need */
    write_port(0x21, 0xFF);
    write_port(0xA1, 0xFF);

    /* Load IDTR */
    idt_descriptor.limit = (uint16_t)(sizeof(struct IDT_entry) * IDT_SIZE - 1);
    idt_descriptor.base  = (uint32_t)&IDT;
    load_idt(&idt_descriptor);
}
