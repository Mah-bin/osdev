org 0x7C00
bits 16

%define ENDL 0x0D, 0x0A

; FAT12 header
jmp short start
nop

; BPB
bdb_oem:				    db 'MSWIN4.1'		; 8 bytes
bdb_bytes_per_sector:		dw 512
bdb_sectors_per_cluster: 	db 1
bdb_reserved_sectors:		dw 1
bdb_fat_count:				db 2
bdb_dir_entries_count:		dw 0E0h
bdb_total_sectors:			dw 2880				; 2880 * 512 = 1.44MB
bdb_media_descriptor_type:	db 0F0h				; F0 = 3.5" floppy disk
bdb_sectors_per_fat:		dw 9				
bdb_sectors_per_track:		dw 18
bdb_heads:					dw 2
bdb_hidden_sectors:			dd 0
bdb_large_sector_count:		dd 0

; extended boot record
ebr_drive_number:			db 0 				; 0x00 floppy, 0x80 hdd
							db 0 				; reserved
ebr_signature:				db 29h
ebr_volume_id:				db 12h, 34h, 56h, 78h
ebr_volume_label:			db 'NANOBYTE OS'
ebr_system_id:				db 'FAT12   '


							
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
	
start:
	jmp main

main:
	; data segments setup
	mov ax, 0 			; can't write to ds/es directly
	mov ds, ax
	mov es, ax

	mov ss, ax
	mov sp, 0x7C00		; stack

	; read smthn from floppy disk
	; bios should set dl to drive number
	mov [ebr_drive_number], dl

	mov ax, 1 										; LBA = 1
	mov cl, 1
	mov bx, 0x7E00									; data should be after bootloader 
	call disk_read
	
	; print message
	mov si, msg_read
	call puts
	cli												; disable interrupts, CPU can't get out of halt state
	hlt												
;
; Error handlers
;

floppy_error:
	mov si, msg_read_failed
	call puts
	jmp wait_key_and_reboot

wait_key_and_reboot:
	mov ah, 0
	int 16h											; wait for keypress
	jmp 0FFFFh:0 									; jump to beginning of BIOS, reboot
	
.halt:
	cli												; disable interrupts
	hlt

lba_to_chs:

	push ax
	push dx
	
	xor dx, dx										; dx = 0
	div word [bdb_sectors_per_track]				; ax = LBA / SectorsPerTrack
													; dx = LBA % SPT
	inc dx											; dx = (LBA % SPT) + 1
	mov cx, dx										; cx = sector

	xor dx, dx										; dx = 0
	div word [bdb_heads]							; ax = (LBA / SPT) / Heads = Cylinder

	mov dh, dl										; dh = head
	mov ch, al										; ch = cylinder
	shl ah, 6
	or cl, ah										;put upper 2 bits of cylinder in CL

	pop ax
	mov dl, al										; restore DL
	pop ax
	ret

disk_read:
	push ax											; save registers we modify
	push bx
	push cx
	push dx
	push di
	
	push cx											; temp save CL
	call lba_to_chs
	pop ax											; AL = no. of sectors to read

	mov ah, 02h
	mov di, 3 										; retry count

.retry:
	pusha											; save all registers
	stc												; set carry flag
	int 13h											; carry flag cleared i.e success

	jnc .done										; if succesful, jump to done
	
	; read failed
	popa
	call disk_reset

	dec di
	test di, di
	jnz .retry

	jmp floppy_error
	

.fail:
	; all attempts are exhausted
	jmp floppy_error
	
.done:
	popa

	pop di											
	pop dx
	pop cx
	pop  bx
	pop ax											; restore registers modified
	ret

disk_reset:
	pusha
	mov ah, 0
	stc
	int 13h
	jc floppy_error
	popa 
	ret
	
		
msg_read:			 db 'Hello linux!', ENDL,  0
msg_read_failed:	 db 'Read from disk failed!', ENDL, 0	
times 510-($-$$) db 0
dw 0AA55h
