;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.3
;	ASM Z80 MSX
;	Rutinas del VDP
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Identifica el VDP instalado		[VDP_TYPE_ID]
;	
;	0 - TMS9918A/28A/29A
;	1 - V9938
;	2 - V9958
;	255 - Otros
;
; Y la frecuencia de refresco		[VDP_HZ]
;
;	1 - 50hz
;	0 - 60hz
;
; ----------------------------------------------------------

FUNCTION_VDP_IDENTIFY_VDP_TYPE:

	; Verifica si la VDP es un TMS9918A/28A/29A

	xor a
	ld [$F3F6], a			; [SCNCNT] Fuerza saltarse la lectura del teclado
	ld [$FCA2], a			; [INTCNT] Fuerza saltarse la lectura de ON INTERVAL

	ld a, [$0006]			; Puerto de lectura
	inc a
	ld c, a	
	in a, [c]				; Lee el valor del Registro S0 del VDP
	
	di								; Deshabilita las interrupciones
	@@WAIT_INTERRUPT:
		in a, [c]					; Lee el valor del Registro S0 del VDP
		and a 						; Bitmask para el flag F (Vsync)
		jp p, @@WAIT_INTERRUPT		; Si no hay flag de Vsync, repite

	ld a, [$0007]		; Puerto de escritura
	inc a
	ld c, a
	ld a, 2				; Selecciona el registro S2 del VDP V9938 (si es posible)
	out [c], a
	ld a, $8F      		; Selecciona el registro R7/R15 en la VDP (1000 1111)
	out [c], a			; Si se ha podido seleccionar S2, sera R15, si no R7

	ld a, [$0006]		; Puerto de lectura
	inc a
	ld c, a	
	in a, [c]			; Primera lectura de S0/S2 (en TMS limpia el flag 5S)
	in a, [c]			; Segunda lectura: en TMS bit 6 sera 0; en V99xx VR sigue a 1
	
	ei					; Vuelve a habilitar las interrupciones

	and $40				; Mascara con el bit 6
						; Si es cero, flag del 5º sprite del registro S0 (TMS9918A)
						; Si es uno, flag del sync vertical del registro S2 (V99xx)

	jr nz, @@V99XX
	; Restaura el registro R7 del TMS9918A desde RG7SAV ($F3E6)
	ld a, [$0007]
	inc a
	ld c, a
	di
	ld a, [$F3E6]
	out [c], a
	ld a, $87
	out [c], a
	ei
	xor a				; TMS9918A/29A
	ld [VDP_TYPE_ID], a
	jp @@GET_VDP_HZ


	; Verifica si la VDP es un V99XX

	@@V99XX:

	ld a, [$0007]		; Puerto de escritura
	inc a
	ld c, a
	ld a, 1				; Selecciona el registro S1
	di					; Deshabilita la interrupciones
	out [c], a			; Aplica la seleccion de registro 

	ld a, $8F      		; Selecciona el registro R15 en la VDP (1000 1111)
	out [c], a			; Aplica la seleccion de S1 como registro de estado

	ld a, [$0006]		; Puerto de lectura
	inc a
	ld c, a	
	in a, [c]			; El el contenido de S1
	ei					; Habilita las interrupciones

	and $3E				; Bitmask para obtener el ID del VDP (0011 1110)
						; 0 = V9938
						; 2 = TMS99XX
						; 4 = V9958

	; 0 = V9938
	or a
	jr nz, @@V9958
	ld a, 1
	ld [VDP_TYPE_ID], a
	jp @@GET_VDP_HZ

	; 4 = V9958
	@@V9958:
	cp 4
	jr nz, @@UNKNOW
	ld a, 2
	ld [VDP_TYPE_ID], a
	jp @@GET_VDP_HZ

	; Desconocida
	@@UNKNOW:
	ld a, $FF
	ld [VDP_TYPE_ID], a


	; Frecuencia del VDP
	@@GET_VDP_HZ:

	; Temporarily force Z80 3.58 MHz for accurate VDP timing and VRAM detection
	call FUNCTION_VDP_FORCE_Z80_NORMAL
	push af

	@@SELECT_S0:
	; Asegurate que el registro de estado S0 esta seleccionado en modelos V99xx
	ld a, [VDP_TYPE_ID]
	or a
	jr z, @@WAIT_FIRST_VBL
	ld a, [$0007]		; Puerto de escritura
	inc a
	ld c, a
	xor a				; Selecciona el registro S0
	di					; Deshabilita las interrupciones
	out [c], a			; Aplica la seleccion de registro 

	ld a, $8F      		; Selecciona el registro R15 en la VDP (1000 1111)
	out [c], a			; Aplica la seleccion de S0 como registro de estado

	@@WAIT_FIRST_VBL:
	; Wait for a genuine VDP VBLANK before counting frame cycles
	call NGN_SYSTEM_WAIT_VSYNC

	; Rutina de conteo de ciclos para el calculo de los HZ
	ld hl, $0000			; Contador a 0

	xor a
	ld [$F3F6], a			; [SCNCNT] Fuerza saltarse la lectura del teclado
	ld [$FCA2], a			; [INTCNT] Fuerza saltarse la lectura de ON INTERVAL

	ld a, [$0006]			; Puerto de lectura
	inc a
	ld c, a	
	in a, [c]				; Lee el valor del Registro S0 del VDP (resetea la interrupcion)
	di						; Deshabilita las interrupciones
	@@WAIT_VBL:
		inc hl				; Conteo de ciclos
		in a, [c]			; Lee el valor del Registro S0 del VDP
		and a 				; Bitmask para el flag F (Vsync)
		jp p, @@WAIT_VBL	; Si no hay flag de Vsync, repite
	ei						; Habilita las interrupciones

	; Guarda el resultado del contador
	ld d, h
	ld e, l

	; Son 60hz?
	ld hl, $06EE		; Numero de ciclos superior a 60hz, pero inferior a 50hz
	or a				; Clear CF explicitly before 16-bit subtract
	sbc hl, de			; (en medio de los dos, 1774 ciclos del bucle)
	jr c, @@HZ50
	xor a
	ld [VDP_HZ], a		; 60hz
	jr @@EXIT

	@@HZ50:
	ld a, 1
	ld [VDP_HZ], a		; 50hz

	@@EXIT:
	; Detect physical VRAM while CPU is still locked at 3.58 MHz
	call FUNCTION_VDP_DETECT_VRAM

	; Restore previous CPU Turbo state
	pop af
	jp FUNCTION_VDP_RESTORE_TURBO



; ----------------------------------------------------------
; FUNCTION_VDP_FORCE_Z80_NORMAL
; Forces Z80 3.58 MHz on turbo R and Panasonic MSX2+
; Output: A = previous Turbo state token
; Modifies: AF, BC, DE, HL
; ----------------------------------------------------------
FUNCTION_VDP_FORCE_Z80_NORMAL:

	ld a, [$002D]
	cp 3
	jr nz, @@CHECK_PANA_2P
	call $0183					; [GETCPU]
	push af
	xor a
	call $0180					; [CHGCPU] Z80 3.57 MHz
	pop af
	ret

	@@CHECK_PANA_2P:
	cp 2
	jr nz, @@NO_TURBO
	ld a, $08					; Panasonic MSX2+ Switched I/O ID
	out [$40], a
	in a, [$40]
	cp $F7
	jr nz, @@NO_PANA_HW
	in a, [$41]					; Read current Turbo mode
	ld b, a
	ld a, $01					; Force normal 3.57 MHz
	out [$41], a
	xor a
	out [$40], a				; Deselect Switched I/O
	ld a, b
	ret

	@@NO_PANA_HW:
	xor a
	out [$40], a
	ld a, $FF					; Marker: no Panasonic Turbo hardware
	ret

	@@NO_TURBO:
	xor a
	ret



; ----------------------------------------------------------
; FUNCTION_VDP_RESTORE_TURBO
; Restores previous CPU Turbo state saved by FORCE_Z80_NORMAL
; Input: A = previous Turbo state token
; Modifies: AF, BC, DE, HL
; ----------------------------------------------------------
FUNCTION_VDP_RESTORE_TURBO:

	ld b, a
	ld a, [$002D]
	cp 3
	jr nz, @@RESTORE_PANA_2P
	ld a, b
	or a
	ret z						; Was already Z80
	or $80						; Keep Turbo LED active for R800
	jp $0180					; [CHGCPU]

	@@RESTORE_PANA_2P:
	cp 2
	ret nz
	ld a, b
	cp $FF
	ret z						; No Panasonic Turbo hardware
	ld a, $08
	out [$40], a
	ld a, b
	out [$41], a
	xor a
	out [$40], a
	ret



; ----------------------------------------------------------
; FUNCTION_VDP_DETECT_VRAM
; Non-destructive physical VRAM size detection
; Assumes Z80 3.58 MHz; executes under DI and stores KB in VRAM_DETECTED
; Modifies: AF, BC, DE, HL, IX
; ----------------------------------------------------------
FUNCTION_VDP_DETECT_VRAM:

	ld hl, 0
	ld [VRAM_DETECTED], hl

	di

	ld a, [VDP_TYPE_ID]
	or a
	jr z, @@DETECT_TMS9918
	cp 1
	jr z, @@DETECT_V99XX
	cp 2
	jr z, @@DETECT_V99XX

	; Unknown VDP fallback: probe basic 16KB without touching R#14/R#45
	@@DETECT_TMS9918:
	; Check $0000 vs $2000 (16KB vs <=8KB)
	ld hl, $2000
	call @@PROBE_PAIR_NO_MIRROR
	jr nz, @@TMS_CHECK_8K

	; Verify top of 16KB at $3FFF
	ld hl, $3FFF
	call @@PROBE_PAIR_NO_MIRROR
	jr nz, @@TMS_SET_8K

	ld hl, 16
	jr @@TMS_STORE

	@@TMS_CHECK_8K:
	ld hl, $1000
	call @@PROBE_PAIR_NO_MIRROR
	jr nz, @@TMS_CHECK_4K

	@@TMS_SET_8K:
	ld hl, 8
	jr @@TMS_STORE

	@@TMS_CHECK_4K:
	ld hl, $0000
	call @@VDP_READ_BYTE
	ld [NGN_RAM_BUFFER], a
	ld e, $55
	call @@VDP_WRITE_BYTE
	call @@VDP_READ_BYTE
	cp $55
	jr nz, @@TMS_FAIL_4K
	ld e, $AA
	call @@VDP_WRITE_BYTE
	call @@VDP_READ_BYTE
	cp $AA
	jr nz, @@TMS_FAIL_4K
	ld a, [NGN_RAM_BUFFER]
	ld e, a
	call @@VDP_WRITE_BYTE
	ld hl, 4
	jr @@TMS_STORE

	@@TMS_FAIL_4K:
	ld a, [NGN_RAM_BUFFER]
	ld e, a
	call @@VDP_WRITE_BYTE
	ld hl, 0

	@@TMS_STORE:
	ld [VRAM_DETECTED], hl
	ei
	ret


	; --- V9938 / V9958 Physical Detection (64KB / 128KB / 192KB) ---
	@@DETECT_V99XX:
	xor a
	call @@VDP_SET_MXC			; R#45 = $00 (Main VRAM)
	xor a
	call @@VDP_SET_BANK			; R#14 = 0 (Bank 0: $00000)

	ld hl, $0000
	call @@VDP_READ_BYTE
	ld [NGN_RAM_BUFFER], a		; Save original Bank 0 byte

	; 1. Verify Bank 3 ($0C000) vs Bank 0 (64KB check)
	ld a, 3
	call @@VDP_SET_BANK
	ld hl, $0000
	call @@VDP_READ_BYTE
	ld [NGN_RAM_BUFFER + 1], a	; Save original Bank 3 byte

	; Pattern $55 in Bank 3, discharge AD0-AD7 with $AA in Bank 0
	ld a, 3
	call @@VDP_SET_BANK
	ld e, $55
	call @@VDP_WRITE_BYTE
	xor a
	call @@VDP_SET_BANK
	ld e, $AA
	call @@VDP_WRITE_BYTE
	call @@VDP_READ_BYTE		; Latch discharge on CAS0
	ld a, 3
	call @@VDP_SET_BANK
	call @@VDP_READ_BYTE
	cp $55
	jp nz, @@V99_FAIL_64K

	; Pattern $AA in Bank 3, discharge AD0-AD7 with $55 in Bank 0
	ld e, $AA
	call @@VDP_WRITE_BYTE
	xor a
	call @@VDP_SET_BANK
	ld e, $55
	call @@VDP_WRITE_BYTE
	call @@VDP_READ_BYTE		; Latch discharge on CAS0
	ld a, 3
	call @@VDP_SET_BANK
	call @@VDP_READ_BYTE
	cp $AA
	jp nz, @@V99_FAIL_64K

	; 64KB verified: restore Bank 3 and keep probing 128KB
	ld a, [NGN_RAM_BUFFER + 1]
	ld e, a
	call @@VDP_WRITE_BYTE
	ld hl, 64
	ld [VRAM_DETECTED], hl

	; 2. Verify Bank 4 ($10000, CAS1) vs Bank 0 (128KB check)
	ld a, 4
	call @@VDP_SET_BANK
	ld hl, $0000
	call @@VDP_READ_BYTE
	ld [NGN_RAM_BUFFER + 1], a	; Save original Bank 4 byte

	ld e, $55
	call @@VDP_WRITE_BYTE
	xor a
	call @@VDP_SET_BANK
	ld e, $AA
	call @@VDP_WRITE_BYTE
	call @@VDP_READ_BYTE		; Latch discharge on CAS0
	ld a, 4
	call @@VDP_SET_BANK
	call @@VDP_READ_BYTE
	cp $55
	jp nz, @@V99_RESTORE_PROBE

	ld e, $AA
	call @@VDP_WRITE_BYTE
	xor a
	call @@VDP_SET_BANK
	ld e, $55
	call @@VDP_WRITE_BYTE
	call @@VDP_READ_BYTE		; Latch discharge on CAS0
	ld a, 4
	call @@VDP_SET_BANK
	call @@VDP_READ_BYTE
	cp $AA
	jp nz, @@V99_RESTORE_PROBE

	; 128KB verified: restore Bank 4 and keep probing 192KB
	ld a, [NGN_RAM_BUFFER + 1]
	ld e, a
	call @@VDP_WRITE_BYTE
	ld hl, 128
	ld [VRAM_DETECTED], hl

	; 3. Verify Extended VRAM (R#45 = $40, CASX) vs Main VRAM (192KB check)
	xor a
	call @@VDP_SET_BANK			; R#14 = 0
	ld a, $40
	call @@VDP_SET_MXC			; R#45 = $40 (Extended VRAM)
	ld hl, $0000
	call @@VDP_READ_BYTE
	ld [NGN_RAM_BUFFER + 1], a	; Save original Extended Bank 0 byte

	ld e, $55
	call @@VDP_WRITE_BYTE
	xor a
	call @@VDP_SET_MXC			; Main VRAM
	ld e, $AA
	call @@VDP_WRITE_BYTE
	call @@VDP_READ_BYTE		; Latch discharge on Main VRAM
	ld a, $40
	call @@VDP_SET_MXC
	call @@VDP_READ_BYTE
	cp $55
	jr nz, @@V99_RESTORE_PROBE

	ld e, $AA
	call @@VDP_WRITE_BYTE
	xor a
	call @@VDP_SET_MXC
	ld e, $55
	call @@VDP_WRITE_BYTE
	call @@VDP_READ_BYTE		; Latch discharge on Main VRAM
	ld a, $40
	call @@VDP_SET_MXC
	call @@VDP_READ_BYTE
	cp $AA
	jr nz, @@V99_RESTORE_PROBE

	; 192KB verified: restore Extended Bank 0
	ld a, [NGN_RAM_BUFFER + 1]
	ld e, a
	call @@VDP_WRITE_BYTE
	ld hl, 192
	ld [VRAM_DETECTED], hl
	jr @@V99_RESTORE_B0

	@@V99_FAIL_64K:
	; Restore Bank 3 before falling back to 16KB TMS probe
	ld a, [NGN_RAM_BUFFER + 1]
	ld e, a
	ld hl, $0000
	call @@VDP_WRITE_BYTE
	xor a
	call @@VDP_SET_BANK
	ld a, [NGN_RAM_BUFFER]
	ld e, a
	ld hl, $0000
	call @@VDP_WRITE_BYTE
	jp @@DETECT_TMS9918

	@@V99_RESTORE_PROBE:
	; Restore active probed bank (Bank 4 or Extended Bank 0) at HL=$0000
	ld a, [NGN_RAM_BUFFER + 1]
	ld e, a
	call @@VDP_WRITE_BYTE

	@@V99_RESTORE_B0:
	xor a
	call @@VDP_SET_MXC			; Always restore R#45 = 0
	xor a
	call @@VDP_SET_BANK			; Always restore R#14 = 0
	ld hl, $0000
	ld a, [NGN_RAM_BUFFER]
	ld e, a
	call @@VDP_WRITE_BYTE
	ei
	ret


	; ----------------------------------------------------------
	; Non-destructive anti-mirror probe: $0000 vs HL
	; Output: Z=1 if independent RAM, Z=0 if failed or mirrored
	; ----------------------------------------------------------
	@@PROBE_PAIR_NO_MIRROR:
	push hl
	pop ix						; IX = target address B
	ld hl, $0000
	call @@VDP_READ_BYTE
	ld [NGN_RAM_BUFFER], a		; Orig A ($0000)
	push ix
	pop hl
	call @@VDP_READ_BYTE
	ld [NGN_RAM_BUFFER + 1], a	; Orig B (IX)

	; Pass 1: $55 in A ($0000), $AA in B (IX)
	ld hl, $0000
	ld e, $55
	call @@VDP_WRITE_BYTE
	push ix
	pop hl
	ld e, $AA
	call @@VDP_WRITE_BYTE

	ld hl, $0000
	call @@VDP_READ_BYTE
	cp $55
	jr nz, @@PAIR_FAIL
	push ix
	pop hl
	call @@VDP_READ_BYTE
	cp $AA
	jr nz, @@PAIR_FAIL

	; Pass 2: $AA in A ($0000), $55 in B (IX)
	ld hl, $0000
	ld e, $AA
	call @@VDP_WRITE_BYTE
	push ix
	pop hl
	ld e, $55
	call @@VDP_WRITE_BYTE

	ld hl, $0000
	call @@VDP_READ_BYTE
	cp $AA
	jr nz, @@PAIR_FAIL
	push ix
	pop hl
	call @@VDP_READ_BYTE
	cp $55
	jr nz, @@PAIR_FAIL

	; Passed: restore B then A
	push ix
	pop hl
	ld a, [NGN_RAM_BUFFER + 1]
	ld e, a
	call @@VDP_WRITE_BYTE
	ld hl, $0000
	ld a, [NGN_RAM_BUFFER]
	ld e, a
	call @@VDP_WRITE_BYTE
	xor a						; Z = 1
	ret

	@@PAIR_FAIL:
	; Restore B (IX) then A ($0000) so mirrored cases still keep A intact
	push ix
	pop hl
	ld a, [NGN_RAM_BUFFER + 1]
	ld e, a
	call @@VDP_WRITE_BYTE
	ld hl, $0000
	ld a, [NGN_RAM_BUFFER]
	ld e, a
	call @@VDP_WRITE_BYTE
	ld a, 1
	or a						; Z = 0
	ret


	; ----------------------------------------------------------
	; Low-level VDP access helpers (DI, 3.58 MHz, >50 T-states safe)
	; ----------------------------------------------------------
	@@VDP_SET_BANK:
	ld b, a
	ld c, 14
	jr @@VDP_WRITE_REG

	@@VDP_SET_MXC:
	ld b, a
	ld c, 45

	@@VDP_WRITE_REG:
	ld a, [$0007]
	inc a
	ld d, c
	ld c, a
	out [c], b
	nop
	nop
	ld a, d
	or $80
	out [c], a
	ret

	@@VDP_READ_BYTE:
	ld a, [$0007]
	inc a
	ld c, a
	out [c], l
	nop
	nop
	ld a, h
	and $3F
	out [c], a
	ld b, 3
	@@RD_WAIT:
		djnz @@RD_WAIT
	ld a, [$0006]
	ld c, a
	in a, [c]
	ret

	@@VDP_WRITE_BYTE:
	ld a, [$0007]
	inc a
	ld c, a
	out [c], l
	nop
	nop
	ld a, h
	and $3F
	or $40
	out [c], a
	ld b, 3
	@@WR_WAIT:
		djnz @@WR_WAIT
	ld a, [$0007]
	ld c, a
	out [c], e
	ld b, 3
	@@WR_POST:
		djnz @@WR_POST
	ret



; ----------------------------------------------------------
; FUNCTION_VDP_GET_NAME
; Returns text pointer of current VDP model in HL
; Modifies: AF, HL
; ----------------------------------------------------------
FUNCTION_VDP_GET_NAME:

	ld a, [VDP_TYPE_ID]
	or a
	jr nz, @@CHK_9938
	ld a, [VDP_HZ]
	or a
	jr z, @@IS_9918
	ld hl, TEXT_SYSTEM_INFO_TMS9929A
	ret
	@@IS_9918:
	ld hl, TEXT_SYSTEM_INFO_TMS9918A
	ret

	@@CHK_9938:
	cp 1
	jr nz, @@CHK_9958
	ld hl, TEXT_SYSTEM_INFO_V9938
	ret

	@@CHK_9958:
	cp 2
	jr nz, @@IS_UNKNOWN
	ld hl, TEXT_SYSTEM_INFO_V9958
	ret

	@@IS_UNKNOWN:
	ld hl, TEXT_SYSTEM_INFO_UNKNOW
	ret





;***********************************************************
; Fin del archivo
;***********************************************************
VDP_ROUTINES_EOF: