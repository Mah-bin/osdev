bits 16

section _TEXT class=CODE


;
; int 10h ah=0Eh
; args: character, page
;

global _x86_Video_WriteCharTeletype
_x86_Video_WriteCharTeletype:

	; make new call frame
	push bp										; save old call frame
	mov bp, sp									; initialize new call frame

	; save bx
	push bx
	; [bp+0] - old call frame	
	; [bp+2] - return address 
	; [bp+4] - first argument (character)
	; [bp+6] - second argument (page)
	mov ah, 0Eh
	mov al, [bp+4]
	mov bh, [bp+6]

	int 10h

	; restore bx
	pop bx

	; restore old call frame
	mov sp, bp
	pop bp
	ret

;
; void _cdecl x86_div64_32(uint64_t dividend, uint32_t divisor,
;                          uint64_t* quotientOut, uint32_t* remainderOut);
;
; [bp+4]  - dividend, lower 32 bits
; [bp+8]  - dividend, upper 32 bits
; [bp+12] - divisor
; [bp+16] - quotientOut (near pointer)
; [bp+18] - remainderOut (near pointer)
;
 
global _x86_div64_32
_x86_div64_32:
 
	; make new call frame
	push bp
	mov bp, sp
 
	push bx
 
	; divide upper 32 bits
	mov eax, [bp + 8]		; eax <- upper 32 bits of dividend
	mov ecx, [bp + 12]		; ecx <- divisor
	xor edx, edx
	div ecx				; eax <- quotient, edx <- remainder
 
	; store upper 32 bits of quotient
	mov bx, [bp + 16]
	mov [bx + 4], eax
 
	; divide lower 32 bits (edx still holds the remainder)
	mov eax, [bp + 4]		; eax <- lower 32 bits of dividend
	div ecx
 
	; store lower 32 bits of quotient and the remainder
	mov [bx], eax
	mov bx, [bp + 18]
	mov [bx], edx
 
	pop bx
 
	; restore old call frame
	mov sp, bp
	pop bp
	ret

;
; uint8_t _cdecl x86_inb(uint16_t port);
;
global _x86_inb
_x86_inb:
	push bp
	mov bp, sp

	mov dx, [bp + 4]		; port number
	xor ax, ax
	in al, dx			; result returned in al

	mov sp, bp
	pop bp
	ret

;
; void _cdecl x86_outb(uint16_t port, uint8_t value);
;
global _x86_outb
_x86_outb:
	push bp
	mov bp, sp

	mov dx, [bp + 4]		; port number
	mov al, [bp + 6]		; value to write
	out dx, al

	mov sp, bp
	pop bp
	ret

;
; uint16_t _cdecl x86_GetDS(void);
;
global _x86_GetDS
_x86_GetDS:
	mov ax, ds
	ret

;
; int _cdecl x86_Disk_Read(uint8_t drive, uint16_t cylinder, uint16_t sector,
;                          uint16_t head, uint8_t count, uint16_t seg, uint16_t off);
;
global _x86_Disk_Read
_x86_Disk_Read:
	push bp
	mov bp, sp
	push bx
	push es

	mov dl, [bp + 4]		; drive
	mov ch, [bp + 6]		; cylinder (low 8 bits)
	mov cl, [bp + 7]		; cylinder (high 2 bits)
	shl cl, 6
	mov al, [bp + 8]		; sector (1-based)
	and al, 0x3F
	or  cl, al
	mov dh, [bp + 10]		; head
	mov al, [bp + 12]		; sector count
	mov es, [bp + 14]		; destination segment
	mov bx, [bp + 16]		; destination offset

	mov ah, 0x02
	stc
	int 0x13

	mov ax, 1
	jnc .done
	xor ax, ax
.done:
	pop es
	pop bx
	mov sp, bp
	pop bp
	ret
