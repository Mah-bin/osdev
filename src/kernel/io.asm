bits 32
section .text

global read_port
read_port:
	mov edx, [esp + 4]
	xor eax, eax
	in al, dx
	ret

global write_port
write_port:
	mov edx, [esp + 4]
	mov al, [esp + 8]
	out dx, al
	ret

global enable_interrupts
enable_interrupts:
	sti
	ret
