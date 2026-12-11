#pragma once
#include <stdint.h>

#define IDT_SIZE 256

struct IDT_entry {
    uint16_t offset_lowerbits;
    uint16_t selector;
    uint8_t  zero;
    uint8_t  type_attr;
    uint16_t offset_higherbits;
} __attribute__((packed));

struct IDT_ptr {
    uint16_t limit;
    uint32_t base;
} __attribute__((packed));

void idt_init(void);
