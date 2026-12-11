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
