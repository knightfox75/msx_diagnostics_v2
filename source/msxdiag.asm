;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.0
;	ASM Z80 MSX
;
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;
;	Compilar con asMSX 1.2 o superior
;	https://github.com/Fubukimaru/asMSX
;
;***********************************************************



;***********************************************************
; Directivas para el compilador
;***********************************************************

; ----------------------------------------------------------
; Directivas de principales
; ----------------------------------------------------------

.BIOS					; Nombres de las llamadas a BIOS



; ----------------------------------------------------------
; Compilation target directive (32KB ROM only)
; ----------------------------------------------------------

.INCLUDE "formats/f_rom.asm"			; 32KB ROM cartridge



;***********************************************************
; Program
;***********************************************************

PROGRAM_START_ADDRESS:

	; Guard against double INIT call on mirrored cartridges
	ld a, [$FEDA]
	cp $F7
	jr nz, @@INSTALL_HSTKE
	ld hl, [$FEDC]
	ld de, PROGRAM_POST_BOOT
	or a
	sbc hl, de
	ret z

	; Detect cartridge Page 1 Slot ID (ExxxSSPP) via RSLREG, EXPTBL and SLTTBL
	@@INSTALL_HSTKE:
	call $0138					; [RSLREG]
	rrca
	rrca
	and $03
	ld c, a
	ld b, 0
	ld hl, $FCC1				; [EXPTBL]
	add hl, bc
	ld a, [hl]
	and $80
	jr z, @@SLOT_ID_READY
	or c
	ld c, a
	inc hl
	inc hl
	inc hl
	inc hl						; [SLTTBL] ($FCC5 + primary slot)
	ld a, [hl]
	and $0C
	or c
	ld c, a

	@@SLOT_ID_READY:
	ld a, c
	ld [ROM_SLOT_ID], a

	; Install H.STKE ($FEDA) 5-byte inter-slot trampoline and return to BIOS
	di
	ld hl, $FEDA
	ld [hl], $F7				; RST $30
	inc hl
	ld [hl], a					; Cartridge Slot ID
	inc hl
	ld de, PROGRAM_POST_BOOT
	ld [hl], e
	inc hl
	ld [hl], d
	inc hl
	ld [hl], $C9				; RET
	ei
	ret


PROGRAM_POST_BOOT:

	; Restore H.STKE, move SP from $C200 (inside NGN_RAM_BUFFER) to HIMEM, map Page 2
	di
	ld a, $C9
	ld [$FEDA], a
	ld hl, [$FC4A]				; [HIMEM]
	ld sp, hl
	ld a, [ROM_SLOT_ID]
	ld h, $80					; Map Page 2 ($8000-$BFFF)
	call $0024					; [ENASLT]
	ei

	jp FUNCTION_MAIN


	; ----------------------------------------------------------
	; Definicion de constantes
	; ----------------------------------------------------------

	.INCLUDE "ngn/ngn_consts.asm"	; Constantes de N'gine
	.INCLUDE "prog/consts.asm"		; Constantes del programa



	; ----------------------------------------------------------
	; Codigo principal
	; ----------------------------------------------------------

	; Archivo principal
	.INCLUDE "prog/main.asm"

	; Procesos de sistema
	.INCLUDE "prog/system.asm"
	.INCLUDE "prog/memory_routines.asm"
	.INCLUDE "prog/vdp_routines.asm"
	; Non-destructive RAM test
	.INCLUDE "prog/ram_test.asm"
	; Non-destructive VRAM test
	.INCLUDE "prog/vram_test.asm"

	; Pantalla de bienvenida
	.INCLUDE "prog/welcome.asm"
	; Menu principal
	.INCLUDE "prog/main_menu_p1.asm"
	.INCLUDE "prog/main_menu_p2.asm"
	.INCLUDE "prog/main_menu_p3.asm"
	.INCLUDE "prog/main_menu_common.asm"
	; Test SCREEN 0
	.INCLUDE "prog/screen0_test.asm"
	; Test SCREEN 1
	.INCLUDE "prog/screen1_test.asm"
	; Test SCREEN 2
	.INCLUDE "prog/screen2_test.asm"
	; Test SCREEN 3
	.INCLUDE "prog/screen3_test.asm"
	; Test SPRITES
	.INCLUDE "prog/sprites_test.asm"
	; Test KEYBOARD
	.INCLUDE "prog/keyboard_test.asm"
	; Test JOYSTICK
	.INCLUDE "prog/joystick_test.asm"
	; Test PSG
	.INCLUDE "prog/psg_test.asm"
	; Cassette tests (Azimuth Monitor & Tape I/O)
	.INCLUDE "prog/cassette_test.asm"
	; Floppy drive test & shared Disk-ROM helpers
	.INCLUDE "prog/floppy_test.asm"
	; Disk surface test (SCANDISK)
	.INCLUDE "prog/disk_test.asm"
	; Informacion del sistema
	.INCLUDE "prog/system_info.asm"
	; Informes de la memoria
	.INCLUDE "prog/memory_reports.asm"
	; Test de color del monitor
	.INCLUDE "prog/monitor_color_test.asm"
	; Test del modo mixto
	.INCLUDE "prog/mixed_mode_test.asm"

	; Procesos comunes
	.INCLUDE "prog/sfx.asm"



	; ----------------------------------------------------------
	; Libreria N'gine
	; ----------------------------------------------------------

	.INCLUDE "ngn/ngn.asm"



	; ----------------------------------------------------------
	; Datos del programa
	; ----------------------------------------------------------

	; Imagenes de fondo
	.INCLUDE "data/bg/bg_title.asm"				; Total de datos: 2245 bytes
	.INCLUDE "data/bg/bg_line_pattern_b.asm"	; Total de datos: 922 bytes
	.INCLUDE "data/bg/bg_line_pattern_w.asm"	; Total de datos: 904 bytes
	.INCLUDE "data/bg/bg_color_bars.asm"		; Total de datos: 1158 bytes
	.INCLUDE "data/bg/bg_hello.asm"				; Total de datos: 1003 bytes
	.INCLUDE "data/bg/bg_joytest.asm"			; Total de datos: 560 bytes

	; Sprites
	.INCLUDE "data/sprite/ball_16x16.asm"		; Total de datos: 34 bytes
	.INCLUDE "data/sprite/spr_joytest.asm"		; Total de datos: 162 bytes

	; Datos miscelaneos
	.INCLUDE "data/bin/misc.asm"

	; Textos del programa
	.INCLUDE "data/txt/text.asm"
	.INCLUDE "data/txt/key_names.asm"



;***********************************************************
; Fin del archivo
;***********************************************************
MSXDIAG_EOF: