bits 32
section .text

global load_idt
load_idt:
	mov edx, [esp + 4]
	lidt [edx]
	ret

extern keyboard_handler_main
global keyboard_handler
keyboard_handler:
	pushad
	call keyboard_handler_main
	popad
	iretd
