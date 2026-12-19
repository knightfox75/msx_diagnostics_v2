;***********************************************************
;
;	N'gine para MSX Asm Z80
;	Version 1.0.0-beta
;
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;	Rutinas de creacion de fondos (SCREEN 2)
;
;***********************************************************



; ----------------------------------------------------------
; NGN_BACKGROUND_CREATE_ZX0
; Loads a ZX0-compressed SCREEN 2 image and uploads it to VRAM
; HL = Image data address (source)
; Modifies A, BC, DE, HL
; ----------------------------------------------------------

NGN_BACKGROUND_CREATE_ZX0:

	; Save image data pointer
	push hl

	; Disable display
	call $0041		; [DISSCR]

	; Clear name table using FILVRM
	ld hl, NGN_NAMTBL
	ld bc, $0300
	xor a
	call $0056		; [FILVRM]

	; Restore image data pointer
	pop hl

	; Upload pattern banks 0, 1, 2
	ld de, NGN_CHRTBL
	call @@DATA_TO_VRAM
	ld de, NGN_CHRTBL + 2048
	call @@DATA_TO_VRAM
	ld de, NGN_CHRTBL + 4096
	call @@DATA_TO_VRAM

	; Upload color banks 0, 1, 2
	ld de, NGN_CLRTBL
	call @@DATA_TO_VRAM
	ld de, NGN_CLRTBL + 2048
	call @@DATA_TO_VRAM
	ld de, NGN_CLRTBL + 4096
	call @@DATA_TO_VRAM

	; Upload name table banks 0, 1, 2
	ld de, NGN_NAMTBL
	call @@DATA_TO_VRAM
	ld de, NGN_NAMTBL + 256
	call @@DATA_TO_VRAM
	ld de, NGN_NAMTBL + 512
	call @@DATA_TO_VRAM

	; Enable display (BIOS RET returns from NGN_BACKGROUND_CREATE_ZX0)
	jp $0044		; [ENASCR]


	; Decompresses one ZX0 bank into NGN_RAM_BUFFER and uploads it to VRAM
	@@DATA_TO_VRAM:

		push de						; Save VRAM destination address
		ld de, NGN_RAM_BUFFER		; Decompress into RAM buffer
		call NGN_ZX0_DECOMPRESS		; HL = next ZX0 bank, DE = RAM end

		ex de, hl					; HL = RAM end, DE = next ZX0 bank
		pop bc						; BC = VRAM destination address
		push de						; Preserve next ZX0 bank pointer
		push bc						; Preserve VRAM destination address

		ld de, NGN_RAM_BUFFER
		or a
		sbc hl, de					; HL = uncompressed byte count
		ld b, h
		ld c, l						; BC = byte count for LDIRVM

		pop de						; DE = VRAM destination address
		ld hl, NGN_RAM_BUFFER		; HL = RAM source address
		call $005C					; [LDIRVM]

		pop hl						; HL = next ZX0 bank pointer
		ret



;***********************************************************
; Fin del archivo
;***********************************************************
NGN_BACKGROUND_EOF: