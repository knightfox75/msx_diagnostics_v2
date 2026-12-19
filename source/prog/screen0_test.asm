;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.0
;	ASM Z80 MSX
;	Test SCREEN 0
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Menu del Test SCREEN 0
; ----------------------------------------------------------

FUNCTION_SCREEN0_TEST_MENU:

	ld hl, TEXT_SCREEN0_MENU_TITLE
	ld de, TEXT_SCREEN0_MENU_INSTRUCTIONS
	ld a, 1
	call UI_RUN_SIMPLE_MENU
	ret nz
	jp FUNCTION_SCREEN0_TEST_RUN



; ----------------------------------------------------------
; Ejecuta el test
; ----------------------------------------------------------

FUNCTION_SCREEN0_TEST_RUN:

	; Fuerza recargar el modo 0 al volver al menu
	ld a, 1
	ld [FORCE_SET_SCREEN_0], a

	; Colores de la pantalla
	ld bc, $0F04					; Color de frente/fondo
	ld de, $0128					; Color de borde/ancho en columnas (40)
	call NGN_SCREEN_SET_MODE_0

	; Ejecuta la rutina [DISSCR] para deshabilitar la pantalla
	call $0041

	; Rellena la pantalla con todos los caracteres disponibles
	
	ld a, 32		; Primer caracter de la tabla ASCII (32, Espacio)
	ld bc, $0000	; Fila 0, Columna 0

	@@DRAW:

		call $00A2		; Imprime el caracter del registro A. Rutina [CHPUT] de la BIOS

		; Siguiente caracter
		inc a		; Sumale 1
		cp 127		; Si es el caracter "DEL", evitalo
		jr nz, @@SKIP_DEL
		inc a		; Sumale 1 mas para saltarte el caracter "DEL"

		@@SKIP_DEL:
		cp 255		; Si llegas al final de la tabla, reinicia
		jr nz, @@NEXT_CHAR
		ld a, 32	; Reinicia la tabla

		@@NEXT_CHAR:
		ld d, a		; Guarda el caracter actual
		inc c		; Siguiente columna
		ld a, c
		cp 40		; Si es la ultima columna, cambia de fila y reinicia la columna
		jr nz, @@NEXT_COLUMN

		ld c, 0		; Fila a 0
		inc b		; Columna +1
		ld a, b
		cp 23		; Si es la ultima fila, sal
		jr z, @@MAIN_PROGRAM 

		@@NEXT_COLUMN:
		ld a, d		; Recupera el caracter actual
		jr @@DRAW	; Y repite el bucle



	@@MAIN_PROGRAM:

	; Ejecuta la rutina [ENASCR] para habilitar la pantalla
	call $0044

	; Colores por defecto
	ld bc, $0F04	; Texto blanco, Fondo Azul

	; Bucle de ejecucion
	@@LOOP:

		; Guarda los colores actuales
		push bc

		; Lectura del HID
		call FUNCTION_SYSTEM_HID_READ

		; Recupera los colores actuales
		pop bc

		; Si se pulsa "ARRIBA", cambia el color de fondo (+)
		ld a, [SYSKEY_UP]
		and $02					; Detecta "KEY DOWN"
		jp nz, @@BG_COLOR_UP

		; Si se pulsa "ABAJO", cambia el color de fondo (-)
		ld a, [SYSKEY_DOWN]
		and $02					; Detecta "KEY DOWN"
		jp nz, @@BG_COLOR_DOWN

		; If RIGHT is pressed, change text color (+)
		ld a, [SYSKEY_RIGHT]
		and $02					; Detect "KEY DOWN"
		jp nz, @@TEXT_COLOR_UP

		; If LEFT is pressed, change text color (-)
		ld a, [SYSKEY_LEFT]
		and $02					; Detect "KEY DOWN"
		jp nz, @@TEXT_COLOR_DOWN

		; Si se pulsa "ACEPTAR", restaura los colores
		ld a, [SYSKEY_ACCEPT]
		and $02					; Detecta "KEY DOWN"
		jp nz, @@RESTORE_COLORS

		; Punto de final del bucle
		@@LOOP_END:

		; Si se pulsa la tecla  "CANCELAR"
		ld a, [SYSKEY_CANCEL]
		and $02					; Detecta "KEY DOWN"
		ret nz					; Vuelve al menu principal

		; Espera a la interrupcion del VDP (VSYNC)
		halt

		; Repite el bucle
		jp @@LOOP


	; Color de fondo arriba
	@@BG_COLOR_UP:
		ld a, c
		inc a
		cp 16			; Si es el ultimo color, repite
		jr nz, @@NEXT_BG_UP
		ld a, 1			; Primer color
		@@NEXT_BG_UP:
		ld c, a
		push bc			; Guarda el color actual
		call NGN_TEXT_COLOR	; Actualiza el color
		pop bc			; Recupera el color actual
		jp @@LOOP_END 

	; Color de fondo abajo
	@@BG_COLOR_DOWN:
		ld a, c
		dec a
		cp 0			; Si es el ultimo color, repite
		jr nz, @@NEXT_BG_DOWN
		ld a, 15		; Primer color
		@@NEXT_BG_DOWN:
		ld c, a
		push bc			; Guarda el color actual
		call NGN_TEXT_COLOR	; Actualiza el color
		pop bc			; Recupera el color actual
		jp @@LOOP_END

	; Color de texto arriba
	@@TEXT_COLOR_UP:
		ld a, b
		inc a
		cp 16			; Si es el ultimo color, repite
		jr nz, @@NEXT_TEXT_UP
		ld a, 1			; Primer color
		@@NEXT_TEXT_UP:
		ld b, a
		push bc			; Guarda el color actual
		call NGN_TEXT_COLOR	; Actualiza el color
		pop bc			; Recupera el color actual
		jp @@LOOP_END

	; Color de texto abajo
	@@TEXT_COLOR_DOWN:
		ld a, b
		dec a
		cp 0			; Si es el ultimo color, repite
		jr nz, @@NEXT_TEXT_DOWN
		ld a, 15		; Primer color
		@@NEXT_TEXT_DOWN:
		ld b, a
		push bc			; Guarda el color actual
		call NGN_TEXT_COLOR	; Actualiza el color
		pop bc			; Recupera el color actual
		jp @@LOOP_END


	; Restaura los colores
	@@RESTORE_COLORS:
		ld bc, $0F04	; Blanco(15) / Azul(4)
		push bc			; Guarda el color actual
		call NGN_TEXT_COLOR	; Actualiza el color
		pop bc			; Recupera el color actual
		jp @@LOOP_END



;***********************************************************
; Fin del archivo
;***********************************************************
SCREEN0_TEST_EOF: