;***********************************************************
;
;	N'gine para MSX Asm Z80
;	Version 1.0.0-beta
;
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;	Descompresion de datos ZX0 (Einar Saukas - Standard 68B)
;
;***********************************************************



; ----------------------------------------------------------
; NGN_ZX0_DECOMPRESS
; Decompresses ZX0 stream from ROM/RAM into RAM buffer
; HL = Compressed data address (source)
; DE = Uncompressed data destination address (RAM)
; Exit:
;   HL = Address right after compressed stream
;   DE = Address right after uncompressed data
; Modifies AF, BC, DE, HL
; ----------------------------------------------------------

NGN_ZX0_DECOMPRESS:

	ld bc, $FFFF			; Preserve default offset 1
	push bc
	inc bc
	ld a, $80

@@LITERALS:
	call @@ELIAS			; Obtain literal length
	ldir					; Copy literals
	add a, a				; Copy from last offset or new offset?
	jr c, @@NEW_OFFSET
	call @@ELIAS			; Obtain copy length

@@COPY:
	ex [sp], hl				; Preserve source, restore offset
	push hl					; Preserve offset
	add hl, de				; Calculate destination - offset
	ldir					; Copy from offset
	pop hl					; Restore offset
	ex [sp], hl				; Preserve offset, restore source
	add a, a				; Copy from literals or new offset?
	jr nc, @@LITERALS

@@NEW_OFFSET:
	pop bc					; Discard last offset
	ld c, $FE				; Prepare negative offset
	call @@ELIAS_LOOP
	inc c
	ret z					; Check end marker (HL and DE point after streams)
	ld b, c
	ld c, [hl]				; Obtain offset LSB
	inc hl
	rr b					; Last offset bit becomes first length bit
	rr c
	push bc					; Preserve new offset
	ld bc, 1				; Obtain length
	call nc, @@ELIAS_BACKTRACK
	inc bc
	jr @@COPY

@@ELIAS:
	inc c					; Interlaced Elias gamma coding

@@ELIAS_LOOP:
	add a, a
	jr nz, @@ELIAS_SKIP
	ld a, [hl]				; Load another group of 8 bits
	inc hl
	rla

@@ELIAS_SKIP:
	ret c

@@ELIAS_BACKTRACK:
	add a, a
	rl c
	rl b
	jr @@ELIAS_LOOP



;***********************************************************
; Fin del archivo
;***********************************************************
NGN_ZX0_EOF: