;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.1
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

OUTPUT_FORMAT_ROM = 2					; ROM target ID required by N'gine v1.0.0
.INCLUDE "formats/f_rom.asm"			; 32KB ROM cartridge



; ----------------------------------------------------------
; Constants & ROM Bootstrap (must reside in Page 1 $4000-$7FFF)
; ----------------------------------------------------------

.INCLUDE "ngn/ngn_consts.asm"			; N'gine constants
.INCLUDE "prog/consts.asm"				; Program constants
.INCLUDE "ngn/ngn_boot.asm"				; Entry point & H.STKE slot/stack bootstrap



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