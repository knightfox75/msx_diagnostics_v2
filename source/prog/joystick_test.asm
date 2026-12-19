;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.0
;	ASM Z80 MSX
;	Test de los Joysticks
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Menu del Test JOYSTICK
; ----------------------------------------------------------

FUNCTION_JOYSTICK_TEST_MENU:

	ld hl, TEXT_JOYSTICK_MENU_TITLE
	ld de, TEXT_JOYSTICK_MENU_INSTRUCTIONS
	xor a
	call UI_RUN_SIMPLE_MENU
	ret nz
	jp FUNCTION_JOYSTICK_TEST_RUN



; ----------------------------------------------------------
; Ejecuta el test
; ----------------------------------------------------------

FUNCTION_JOYSTICK_TEST_RUN:

	; Fuerza recargar el modo 0 al volver al menu
	ld a, 1
	ld [FORCE_SET_SCREEN_0], a

	; Pon la VDP en MODO SCR2
	ld bc, $0F01			; Color de frente/fondo
	ld de, $0100			; Color de borde/sin uso
	call NGN_SCREEN_SET_MODE_2

	; Carga la imagen de fondo
	ld hl, BG_JOYTEST_IMAGE		; Direccion de la imagen
	call NGN_BACKGROUND_CREATE_ZX0	; Crea el fondo y mandalo a la VRAM

	; Ejecuta la rutina [DISSCR]
	call $0041

	; Reinicia el sistema de sprites
	call NGN_SPRITE_RESET
	; Modo de sprites 16x16 sin double
	call NGN_SPRITE_MODE_16x16

	; Carga el grafico del sprite en el slot 0
	ld b, 0
	ld hl, SPR_JOYTEST_SPRITE
	call NGN_SPRITE_LOAD_DATA_ZX0

	; Joy 1
	; Crea el sprite P1 UP [0]
	xor a						; Slot del sprite [A]
	ld de, $403F				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0001				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P1 RIGHT [1]
	ld a, 1						; Slot del sprite [A]
	ld de, $5857				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0101				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P1 DOWN [2]
	ld a, 2						; Slot del sprite [A]
	ld de, $406F				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0201				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P1 LEFT [3]
	ld a, 3						; Slot del sprite [A]
	ld de, $2857				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0301				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P1 TG1 [4]
	ld a, 4						; Slot del sprite [A]
	ld de, $308F				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0401				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P1 TG2 [5]
	ld a, 5						; Slot del sprite [A]
	ld de, $508F				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0401				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite

	; Joy 2
	; Crea el sprite P2 UP [6]
	ld a, 6						; Slot del sprite [A]
	ld de, $B03F				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0001				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P2 RIGHT [7]
	ld a, 7						; Slot del sprite [A]
	ld de, $C857				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0101				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P2 DOWN [8]
	ld a, 8						; Slot del sprite [A]
	ld de, $B06F				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0201				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P2 LEFT [9]
	ld a, 9						; Slot del sprite [A]
	ld de, $9857				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0301				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P2 TG1 [10]
	ld a, 10					; Slot del sprite [A]
	ld de, $A08F				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0401				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite
	; Crea el sprite P2 TG2 [11]
	ld a, 11					; Slot del sprite [A]
	ld de, $C08F				; Posicion del sprite [D = Pos X] [E = Pos Y]
	ld bc, $0401				; Slot grafico [B] / Color de la paleta [C]
	call NGN_SPRITE_CREATE		; Genera el sprite

	; Actualiza los atributos de los sprites
	call NGN_SPRITE_UPDATE

	; Ejecuta la rutina [ENASCR]
	call $0044



	; ----------------------------------------------------------
	; Bucle principal
	; ----------------------------------------------------------

	@@LOOP:

		; Lee la entrada
		call FUNCTION_SYSTEM_HID_READ

		; Si se pulsa la tecla  "ESC"
		ld a, [NGN_KEY_ESC]
		and $02			; Detecta "KEY DOWN"
		ret nz			; Vuelve al menu principal si se pulsa

		; Si se pulsa el Joy1 UP
		ld a, [NGN_JOY1_UP]
		and $01			; Detecta "KEY HELD"
		jr z, @@NO_EXIT		; Si no se esta pulsando, salta
		; Si se pulsa el Joy1 TG1
		ld a, [NGN_JOY1_TG1]
		and $02			; Detecta "KEY DOWN"
		ret nz			; Vuelve al menu principal si se pulsa
		@@NO_EXIT:

		; Update Joy 1 & Joy 2 indicator colors
		ld hl, NGN_SPRITE_00
		ld de, NGN_JOY1_UP
		ld b, JOYTEST1_COLOR_OFF
		ld c, JOYTEST1_COLOR_ON
		call @@UPDATE_JOY_PORT

		ld hl, NGN_SPRITE_06
		ld de, NGN_JOY2_UP
		ld b, JOYTEST2_COLOR_OFF
		ld c, JOYTEST2_COLOR_ON
		call @@UPDATE_JOY_PORT

		; Actualiza los atributos de los sprites
		call NGN_SPRITE_UPDATE

		; Espera a la interrupcion del VDP (VSYNC)
		halt

		; Repite el bucle
		jp @@LOOP


	; Updates 6 sprite colors from 6 consecutive input states (UP,DOWN,LEFT,RIGHT,TG1,TG2)
	@@UPDATE_JOY_PORT:
		ld ix, JOY_SPR_COL_OFFSETS
		ld a, 6
		@@PORT_LOOP:
			push af
			ld a, [de]
			and $01
			ld a, b						; Default OFF color (preserves Z flag)
			jr z, @@SET_COL
			ld a, c						; Held ON color
			@@SET_COL:
			push hl
			push bc
			ld b, 0
			ld c, [ix+0]
			add hl, bc
			ld [hl], a
			pop bc
			pop hl
			inc ix
			inc de
			pop af
			dec a
			jr nz, @@PORT_LOOP
		ret

JOY_SPR_COL_OFFSETS:
	db	3, 11, 15, 7, 19, 23





;***********************************************************
; Fin del archivo
;***********************************************************
JOYSTICK_TEST_EOF: