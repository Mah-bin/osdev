bits 16

section _TEXT class=CODE

;
; void _cdecl x86_EnterProtectedMode(uint32_t kernelAddr);
;
global _x86_EnterProtectedMode
_x86_EnterProtectedMode:
	; 1. Enable A20 via BIOS (while interrupts are still enabled)
	mov ax, 0x2401
	int 0x15

	; 2. Disable interrupts and grab kernelAddr argument ([bp+2])
	cli
	mov bp, sp
	mov edi, [bp + 2]

	; Fallback: Fast A20 gate via port 0x92
	in al, 0x92
	or al, 2
	and al, 0xFE			; keep bit 0 clear so CPU does not reset
	out 0x92, al

	; 3. Compute linear physical base of CS (CS << 4)
	xor eax, eax
	mov ax, cs
	shl eax, 4

	; Patch GDT physical base address
	xor ebx, ebx
	mov bx, gdt_start
	add ebx, eax
	mov [cs:gdt_descriptor + 2], ebx

	; Patch 32-bit far jump target address
	xor ebx, ebx
	mov bx, pmode_entry
	add ebx, eax
	mov [cs:pmode_jump_ptr], ebx

	; 4. Load GDT and enable Protected Mode (CR0.PE = 1)
	lgdt [cs:gdt_descriptor]

	mov eax, cr0
	or eax, 1
	mov cr0, eax

	; 5. Far jump to flush pipeline and load CS = 0x08
	o32 jmp far [cs:pmode_jump_ptr]

bits 32
pmode_entry:
	; 6. Set up 32-bit data segments & stack, then jump to kernel
	mov ax, 0x10
	mov ds, ax
	mov es, ax
	mov fs, ax
	mov gs, ax
	mov ss, ax
	mov esp, 0x90000
	mov ebp, esp

	jmp edi

; --- GDT & Far Jump Pointer (kept in _TEXT so CS-relative offsets work) ---
gdt_start:
	dq 0x0000000000000000		; 0x00: Null descriptor
	dq 0x00CF9A000000FFFF		; 0x08: 32-bit Code (base=0, limit=4GB)
	dq 0x00CF92000000FFFF		; 0x10: 32-bit Data (base=0, limit=4GB)
gdt_end:

gdt_descriptor:
	dw gdt_end - gdt_start - 1
	dd 0				; patched at runtime

pmode_jump_ptr:
	dd 0				; patched at runtime
	dw 0x08				; 32-bit Code selector
