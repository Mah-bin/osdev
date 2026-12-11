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
ebr_volume_label:			db 'STEELBALLOS'
ebr_system_id:				db 'FAT12   '

	
start:
	; data segments setup
	mov ax, 0 			; can't write to ds/es directly
	mov ds, ax
	mov es, ax

	mov ss, ax
	mov sp, 0x7C00		; stack

	; some BIOSesmight start use at 07C0:0000 instead of 0000:7C00, make sure we are in the expected location
	push es
	push word .after
	retf
	
.after:
	; read smthn from floppy disk
	; bios should set dl to drive number
	mov [ebr_drive_number], dl
	
	
	; show loading message
	mov si, msg_load
	call puts

	; read drive parameters
	push es
	mov ah, 08h
	int 13h
	jc floppy_error
	pop es

	and cl, 0x3F									; remove top 2 bits
	xor ch, ch
	mov [bdb_sectors_per_track], cx					; sector count

	inc dh
	mov [bdb_heads], dh								; head count

	mov ax, [bdb_sectors_per_fat]					; LBA of root directory = reserved + fats * sectors_per_fat
	mov bl, [bdb_fat_count]
	xor bh, bh
	mul bx											; ax = (fats * sectors_per_fat)
	add ax, [bdb_reserved_sectors]					; ax = LBA of root directory
	push ax

	; compute size of root directory = (32 * number_of_entries) / bytes_per_sector
	mov ax, [bdb_dir_entries_count]					; 224
	shl ax, 5 										; * 32 bytes = 7168
	xor dx, dx										; dx = 0
	div word [bdb_bytes_per_sector]					; number of sectors we need to read

	test dx, dx										; if dx != 0, add 1
	jz .root_dir_after
	inc ax											; division remainder != 0, add 1
													; this means we have a sector only partially filled with entries



.root_dir_after:
	; read root directory
	mov cl, al                      ; cl = sectors to read
	xor ah, ah                      ; ax = root dir size in sectors
	pop bx                          ; bx = root dir LBA
	add ax, bx                      ; ax = root LBA + size = data region start
	mov [data_region_lba], ax
	mov ax, bx                      ; ax = root dir LBA for disk_read
	mov dl, [ebr_drive_number]
	mov bx, buffer
	call disk_read

	xor bx, bx
	mov di, buffer
	
.search_stage2:
	mov si, file_stage2_bin
	mov cx, 11
	push di
	repe cmpsb										; compare two string bytes in memory at ds:si and es:di
													; si and di are incr or decr on dir flag = 0 or 1
													; repe = repeat string instr while operands are equal or until cx=0
	pop di
	je .found_stage2

	add di, 32
	inc bx
	cmp bx, [bdb_dir_entries_count]
	jl .search_stage2

	; stage2 not found
	jmp stage2_not_found_error

	
.found_stage2:

	; di should have the address to the entry
	mov ax, [di+26]	
	mov [stage2_cluster], ax

	; load FAT from disk into memory
	mov ax, [bdb_reserved_sectors]
	mov bx, buffer
	mov cl, [bdb_sectors_per_fat]	
	mov dl, [ebr_drive_number]
	call disk_read

	; read stage2 and process FAT chain
	mov bx, STAGE2_LOAD_SEGMENT
	mov es, bx
	mov bx, STAGE2_LOAD_OFFSET

.load_stage2_loop:
	; LBA = (cluster - 2) * sectors_per_cluster + data_region_lba
	mov ax, [stage2_cluster]
	sub ax, 2
	xor ch, ch
	mov cl, [bdb_sectors_per_cluster]
	mul cx
	add ax, [data_region_lba]

	mov cl, [bdb_sectors_per_cluster]
	mov dl, [ebr_drive_number]
	call disk_read                  ; preserves bx

	; advance destination by sectors_per_cluster * bytes_per_sector
	mov al, [bdb_sectors_per_cluster]
	xor ah, ah
	mul word [bdb_bytes_per_sector]
	add bx, ax

	; next cluster: FAT12 entry at byte offset cluster * 3 / 2
	mov ax, [stage2_cluster]
	mov cx, 3
	mul cx
	mov cx, 2
	div cx                          ; ax = offset, dx = cluster % 2

	mov si, buffer
	add si, ax
	mov ax, [si]                    ; read 16 bits, keep the right 12

	or dx, dx
	jz .even
	shr ax, 4                       ; odd cluster: upper 12 bits
	jmp .next_cluster
	
.even:
	and ax, 0x0FFF                  ; even cluster: lower 12 bits

.next_cluster:
	cmp ax, 0x0FF8                  ; 0xFF8 and above = end of chain
	jae .read_finish
	mov [stage2_cluster], ax
	jmp .load_stage2_loop

.read_finish:
	mov dl, [ebr_drive_number]
	mov ax, STAGE2_LOAD_SEGMENT
	mov ds, ax
	mov es, ax
	jmp STAGE2_LOAD_SEGMENT:STAGE2_LOAD_OFFSET

;
; Error handlers
;

floppy_error:
	mov si, msg_read_failed
	call puts
	jmp wait_key_and_reboot

stage2_not_found_error:
	mov si, msg_stage2_not_found
	call puts
	jmp wait_key_and_reboot

	
wait_key_and_reboot:
	mov ah, 0
	int 16h											; wait for keypress
	jmp 0FFFFh:0 									; jump to beginning of BIOS, reboot
	
puts:
	push si
	push ax
	push bx
.loop:
	lodsb							; al = [ds:si], si++
	or al, al
	jz .done
	mov ah, 0x0E					; BIOS teletype
	mov bh, 0
	int 10h
	jmp .loop
.done:
	pop bx
	pop ax
	pop si
	ret
	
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
	
		
msg_load:			 	db 'Loading...', ENDL,  0
msg_read_failed:	 	db 'Disk error', ENDL, 0	
msg_stage2_not_found:	db 'No STAGE2.BIN', ENDL, 0
file_stage2_bin:		db 'STAGE2  BIN'
stage2_cluster:			dw 0
data_region_lba:		dw 0

STAGE2_LOAD_SEGMENT		equ 0x2000
STAGE2_LOAD_OFFSET		equ 0


times 510-($-$$) db 0
dw 0AA55h

buffer:
