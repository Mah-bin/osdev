org 0x7C00
bits 16

start:
	jmp main

%define ENDL 0x0D, 0x0A

puts:
	; prints a string to screen
	; ds:si points to string
	push si
	push ax
	
.loop:
	lodsb		; loads next char in al
	or al, al	; verify if next char is null
	jz .done

	mov ah, 0x0e
	mov bh, 0
	int 0x10
	jmp .loop
	
.done:
	pop ax
	pop si
	ret
	
main:

	; data segments setup
	mov ax, 0 			; can't write to ds/es directly
	mov ds, ax
	mov es, ax

	mov ss, ax
	mov sp, 0x7C00		; stack
	; print message
	mov si, message
	call puts

	
	hlt

.halt:
	jmp .halt

message: db 'Hello linux!', ENDL,  0

times 510-($-$$) db 0
dw 0AA55h
