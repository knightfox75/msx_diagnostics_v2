;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.1
;	ASM Z80 MSX
;	Test del teclado
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Menu del Test KEYBOARD
; ----------------------------------------------------------

FUNCTION_KEYBOARD_TEST_MENU:

	ld hl, TEXT_KEYBOARD_MENU_TITLE
	ld de, TEXT_KEYBOARD_MENU_INSTRUCTIONS
	xor a
	call UI_RUN_SIMPLE_MENU
	ret nz
	jp FUNCTION_KEYBOARD_TEST_WAIT_FREE_KEYS



; ----------------------------------------------------------
; Espera a que el teclado este libre
; ----------------------------------------------------------

FUNCTION_KEYBOARD_TEST_WAIT_FREE_KEYS:

	; Ejecuta la rutina [DISSCR] para deshabilitar la pantalla
	call $0041

	; Borra la pantalla
	call NGN_TEXT_CLS

	; Texto de espera
	ld hl, $060B				; Posicion del cursor de texto [XXYY]
	call NGN_TEXT_POSITION			; Posiciona el cursor
	ld hl, TEXT_KEYBOARD_TEST_WAIT_RELEASE	; Apunta al texto a mostrar
	call NGN_TEXT_PRINT			; E imprimelo en pantalla

	; Ejecuta la rutina [ENASCR] para habilitar la pantalla
	call $0044

	; Espera a que no se pulse ninguna tecla
	@@LOOP:
		
		; Lee la entrada
		call FUNCTION_SYSTEM_HID_READ

		ld a, [NGN_KEY_ANY]		; Si esta pulsada "Cualquier tecla"
		and $FF					; Detecta "KEY DOWN"
		jp z, FUNCTION_KEYBOARD_TEST_RUN	; Ejecuta el test si no hay pulsada ninguna tecla

		ld a, [SYSKEY_CANCEL]	; Si se pulsa "CANCELAR"
		and $02					; Detecta "KEY DOWN"
		ret nz					; Vuelve al menu principal si se pulsa

		; Wait for VDP VSYNC
		call NGN_SYSTEM_WAIT_VSYNC

		; Repite el bucle
		jr @@LOOP



; ----------------------------------------------------------
; Ejecuta el test
; ----------------------------------------------------------

FUNCTION_KEYBOARD_TEST_RUN:

	; Ejecuta la rutina [DISSCR] para deshabilitar la pantalla
	call $0041

	; Borra la pantalla
	call NGN_TEXT_CLS

	; Texto de cabecera
	ld hl, TEXT_KEYBOARD_TEST_READY		; Apunta al texto a mostrar
	call NGN_TEXT_PRINT			; E imprimelo en pantalla

	; Ejecuta la rutina [ENASCR] para habilitar la pantalla
	call $0044

	; Bucle de ejecucion
	@@LOOP:

		; Lee la entrada
		call FUNCTION_SYSTEM_HID_READ

		; Color de fondo segun la pulsacion
		call FUNCTION_KEYBOARD_TEST_BGCOLOR

		; Test de todas las teclas
		call FUNCTION_KEYBOARD_TEST_KEYPRESS

		; Deteccion de salida del test
		ld a, [NGN_JOY1_TG2]		; Si se pulsa "BOTON 2"
		and $02						; Detecta "KEY DOWN"
		jr nz, @@EXIT				; Vuelve al menu principal

		ld a, [NGN_KEY_SHIFT]		; Si se pulsa "SHIFT"
		and $01						; Detecta "KEY HELD"
		jr z, @@NO_ESC				; Si no esta presionada, no verifiques ESC

		ld a, [NGN_KEY_ESC]			; Si se pulsa "ESC"
		and $02						; Detecta "KEY DOWN"
		jr nz, @@EXIT				; Vuelve al menu principal

		; No hay que salir
		@@NO_ESC:

		; Actualiza el sonido
		call SFX_FUNCTION_UPDATE

		; Wait for VDP VSYNC
		call NGN_SYSTEM_WAIT_VSYNC

		; Repite el bucle
		jr @@LOOP


	; Sal al menu principal
	@@EXIT:
		
		call SFX_FUNCTION_CLOSE		; Cierra el sonido
		ret							; Vuelve al menu principal



; ----------------------------------------------------------
; Color de fondo segun la presion de las teclas
; ----------------------------------------------------------

FUNCTION_KEYBOARD_TEST_BGCOLOR:

	ld a, [NGN_KEY_ANY]	; Cualquier tecla
	bit 1, a			; Detecta flanco PRESS (primera tecla pulsada)
	jr nz, @@PRESSED
	bit 2, a			; Detecta flanco UP (ultima tecla soltada)
	ret z				; Si no hay cambio de estado, evita actualizar el VDP

	; Ninguna tecla presionada
	ld bc, $0F04
	jp NGN_TEXT_COLOR

	; Alguna tecla presionada
	@@PRESSED:
	ld bc, $040E
	jp NGN_TEXT_COLOR



; ----------------------------------------------------------
; ID de tecla segun la presion de las teclas
; ----------------------------------------------------------

FUNCTION_KEYBOARD_TEST_KEYPRESS:

	ld hl, NGN_KEY_0			; Puntero donde esta la primera tecla
	ld de, $0000				; Numero de tecla

	@@READ_KEYS:			

		ld c, [hl]				; Lee la tecla

		ld a, c
		and $02					; Si es PRESS
		call nz, @@KEY_PRESS

		ld a, c					; Si es RELEASED
		and $04
		call nz, @@KEY_UP

		@@NEXT_KEY:
		inc hl					; Siguiente tecla
		inc e					; Cuenta las teclas iniciadas
		ld a, e
		cp NGN_TOTAL_KEYS - 1	; Cuenta todas las teclas, excepto "ANY KEY"
		jr nz, @@READ_KEYS		; Repite el proceso
	
	; Sal de la funcion
	ret

	
	; Si se ha pulsado la tecla
	@@KEY_PRESS:

		push hl		; Guarda los registros
		push de
		push bc

		call @@KEY_NAME						; Imprime la tecla [Registro DE]
		ld hl, TEXT_KEYBOARD_TEST_PRESSED	; Texto de coletilla
		call NGN_TEXT_PRINT					; Imprime el texto
		call SFX_FUNCTION_PLAY_PING			; Sonido

		pop bc		; Recupera los registros
		pop de
		pop hl

		ret			; Sal de la subrutina


	; Si se ha soltado la tecla
	@@KEY_UP:

		push hl		; Guarda los registros
		push de
		push bc

		call @@KEY_NAME						; Imprime la tecla [Registro DE]
		ld hl, TEXT_KEYBOARD_TEST_RELEASED	; Texto de coletilla
		call NGN_TEXT_PRINT					; Imprime el texto
		call SFX_FUNCTION_PLAY_PONG			; Sonido

		pop bc		; Recupera los registros
		pop de
		pop hl

		ret			; Sal de la subrutina


	; Imprime la tecla pulsada/soltada [Registro DE]
	@@KEY_NAME:

		; Es la fila superior? (ROW 0: 0..7)
		ld a, e
		cp 8
		jr nc, @@CHECK_MIDDLE_ROWS
		ld hl, KEY_NAMES_TOP_ROW	; Apunta a la primera fila
		jr @@PRINT_KEY_CHAR

		; Filas intermedias (ROW 1..5: 8..47, QWERTY o AZERTY)
		@@CHECK_MIDDLE_ROWS:
		cp 48
		jr nc, @@CHECK_SPECIAL_ROWS
		sub 8						; Compensa el desplazamiento de la primera fila
		ld e, a
		ld hl, [KEY_NAMES_TABLE]	; Apunta a la tabla de nombres de teclas
		add hl, de
		ld a, [hl]					; Lee el caracter
		cp $C1						; Es la Dead Key?
		jp nz, $00A2				; Si no, imprime el caracter [CHPUT]
		ld hl, KEY_NAME_DEAD
		jp NGN_TEXT_PRINT			; Imprime "DEAD"

		; Filas de teclas especiales (ROW 6..8: 48..71)
		@@CHECK_SPECIAL_ROWS:
		cp 72
		jr nc, @@NUMPAD_ROWS
		sub 48						; Indice dentro de KEY_NAMES_SPECIAL_ROWS (0..23)
		ld hl, KEY_NAMES_SPECIAL_ROWS
		or a
		jr z, @@PRINT_SPECIAL_STR
		ld b, a
		@@FIND_SPECIAL_STR:
			ld a, [hl]
			inc hl
			or a					; Busca el terminador $00 de la cadena
			jr nz, @@FIND_SPECIAL_STR
			djnz @@FIND_SPECIAL_STR
		@@PRINT_SPECIAL_STR:
		jp NGN_TEXT_PRINT			; Imprime la etiqueta de la tecla

		; Teclado numerico (ROW 9..10: 72..87)
		@@NUMPAD_ROWS:
		sub 72						; Compensa el desplazamiento (Reg E - 72)
		ld e, a
		ld hl, KEY_NAMES_NUMPAD_ROWS

		; Imprime el valor de la tecla (1 caracter)
		@@PRINT_KEY_CHAR:
		add hl, de					; Desplazamiento segun la tecla
		ld a, [hl]					; Lee el caracter
		jp $00A2					; Imprime el caracter. Rutina [CHPUT] de la BIOS



;***********************************************************
; Fin del archivo
;***********************************************************
KEYBOARD_TEST_EOF: