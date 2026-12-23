;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.2
;	ASM Z80 MSX
;	Menu Principal (Pagina 2)
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Funcion del Menu Principal (Pagina 2)
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_P2:

	; Valores iniciales
	ld a, [MAINMENU_LAST_ITEM]
	ld [MAINMENU_ITEM_SELECTED], a
	ld [MAINMENU_ITEM_OLD], a

	; Pon la VDP en MODO SCR0 si es necesario
	ld a, [FORCE_SET_SCREEN_0]		; Lee si hay que forzar poner el modo 0 de pantalla
	or a
	jr z, @@CLS_SCREEN
	ld bc, $0F04					; Color de frente/fondo
	ld de, $0128					; Color de borde/ancho en columnas (40)
	call NGN_SCREEN_SET_MODE_0
	; Tabla de caracteres personalizados
	call FUNCTION_SYSTEM_SCREEN0_CHARSET
	; Resetea el flag
	xor a
	ld [FORCE_SET_SCREEN_0], a
	jr @@DRAW_SCREEN

	; Borra la pantalla y pon el color adecuado
	@@CLS_SCREEN:
	call NGN_TEXT_CLS
	ld bc, $0F04
	call NGN_TEXT_COLOR

	; Ejecuta la rutina [DISSCR] para deshabilitar la pantalla
	@@DRAW_SCREEN:
	call $0041

	; Texto del menu
	call FUNCTION_MAIN_MENU_HEADER_PRINT	; Cabecera del menu
	ld hl, $0104							; Posicion inicial del cuerpo de texto
	call NGN_TEXT_POSITION
	ld hl, TEXT_MAIN_MENU_P2_TITLE			; Titulo de la pagina
	call NGN_TEXT_PRINT						; Imprimelo
	ld hl, TEXT_DASHED_LINE					; Linea
	call NGN_TEXT_PRINT						; Imprimelo
	ld hl, TEXT_MAIN_MENU_P2_ITEMS			; Items del menu
	call NGN_TEXT_PRINT						; Imprimelo
	call FUNCTION_MAIN_MENU_FOOTER_PRINT	; Instrucciones y pie del menu

	; Cursor
	call FUNCTION_MAIN_MENU_PRINT_CURSOR

	; Ejecuta la rutina [ENASCR] para habilitar la pantalla
	call $0044

	; Bucle de ejecucion
	@@LOOP:

		; Lectura del HID
		call FUNCTION_SYSTEM_HID_READ


		; ----------------------------------------------------------
		;  Seleccion por pulsacion directa
		; ----------------------------------------------------------

		; Si se pulsa la tecla 1
		ld a, [NGN_KEY_1]								; Tecla 1
		and $02											; Detecta "KEY DOWN"
		jp nz, FUNCTION_MAIN_MENU_KEYBOARD				; Ejecuta la opcion

		; Si se pulsa la tecla 2
		ld a, [NGN_KEY_2]								; Tecla 2
		and $02											; Detecta "KEY DOWN"
		jp nz, FUNCTION_MAIN_MENU_JOYSTICK				; Ejecuta la opcion

		; Si se pulsa la tecla 3
		ld a, [NGN_KEY_3]								; Tecla 3
		and $02											; Detecta "KEY DOWN"
		jp nz, FUNCTION_MAIN_MENU_PSG					; Ejecuta la opcion

		; Key 4: Azimuth Monitor
		ld a, [NGN_KEY_4]
		and $02
		jp nz, FUNCTION_MAIN_MENU_AZIMUTH

		; Key 5: Tape Test
		ld a, [NGN_KEY_5]
		and $02
		jp nz, FUNCTION_MAIN_MENU_TAPE

		; If key 9 is pressed (Back to Page 1)
		ld a, [NGN_KEY_9]								; Key 9
		and $02											; Detect "KEY DOWN"
		jp nz, FUNCTION_MAIN_MENU_GOTO_PAGE1			; Go to page 1

		; If LEFT is pressed (Back to Page 1)
		ld a, [SYSKEY_LEFT]								; Key LEFT
		and $02											; Detect "KEY DOWN"
		jp nz, FUNCTION_MAIN_MENU_GOTO_PAGE1			; Go to page 1

		; If key 0 is pressed (Next to Page 3)
		ld a, [NGN_KEY_0]								; Key 0
		and $02											; Detect "KEY DOWN"
		jp nz, FUNCTION_MAIN_MENU_GOTO_PAGE3			; Go to page 3

		; If RIGHT is pressed (Next to Page 3)
		ld a, [SYSKEY_RIGHT]							; Key RIGHT
		and $02											; Detect "KEY DOWN"
		jp nz, FUNCTION_MAIN_MENU_GOTO_PAGE3			; Go to page 3


		; ----------------------------------------------------------
		;  Seleccion por item seleccionado del menu
		; ----------------------------------------------------------

		; Si se pulsa arriba
		ld a, [SYSKEY_UP]
		and $02								; Detecta "KEY DOWN"
		jr z, @@MM_DOWN
		
		ld a, [MAINMENU_ITEM_SELECTED]		; Carga la opcion actual
		dec a								; Resta una opcion
		cp MAINMENU_FIRST_OPTION_P2			; Si es la primera
		jr nz, @@MM_UPDATE

		ld a, (MAINMENU_FIRST_OPTION_P2 + 1)	; Fijala
		jr @@MM_UPDATE

		; Si se pulsa abajo
		@@MM_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02								; Detecta "KEY DOWN"
		jr z, @@MM_ACCEPT

		ld a, [MAINMENU_ITEM_SELECTED]		; Carga la opcion actual
		inc a								; Suma una opcion
		cp MAINMENU_LAST_OPTION_P2			; Si es la ultima
		jp nz, @@MM_UPDATE

		ld a, (MAINMENU_LAST_OPTION_P2 - 1)		; Fijala
		

		; Actualiza el cursor si es necesario
		@@MM_UPDATE:
		ld [MAINMENU_ITEM_SELECTED], a			; Guarda los datos del cursor
		call FUNCTION_MAIN_MENU_PRINT_CURSOR	; Imprime su posicion actualizada


		; Fin de las rutinas del menu, aceptacion de la opcion
		@@MM_ACCEPT:
		ld a, [SYSKEY_ACCEPT]
		and $02								; Detecta "KEY DOWN"
		jp z, @@MM_END						; Salta si no se pulsa


		; Opcion aceptada
		ld a, [MAINMENU_ITEM_SELECTED]				; Lee la opcion seleccionada
		
		; Opcion 1
		cp 1
		jp z, FUNCTION_MAIN_MENU_KEYBOARD			; Test del teclado
		; Opcion 2
		cp 2
		jp z, FUNCTION_MAIN_MENU_JOYSTICK			; Test de los joysticks
		; Opcion 3
		cp 3
		jp z, FUNCTION_MAIN_MENU_PSG				; Test del PSG
		; Option 4
		cp 4
		jp z, FUNCTION_MAIN_MENU_AZIMUTH			; Azimuth Monitor
		; Option 5
		cp 5
		jp z, FUNCTION_MAIN_MENU_TAPE				; Tape Test
		; Option 6
		cp 6
		jp z, FUNCTION_MAIN_MENU_GOTO_PAGE1			; Previous menu page (p1)
		; Option 7
		cp 7
		jp z, FUNCTION_MAIN_MENU_GOTO_PAGE3			; Next menu page (p3)

		; Error catastrofico (reinicia)
		ret



		; ----------------------------------------------------------
		;  Fin del menu
		; ----------------------------------------------------------

		; Wait for VDP VSYNC
		@@MM_END:
		call NGN_SYSTEM_WAIT_VSYNC

		; Repite el bucle
		jp @@LOOP



; ----------------------------------------------------------
; Ejecuta la opcion KEYBOARD_TEST [1]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_KEYBOARD:

	; Llama la funcion correspondiente
	call FUNCTION_KEYBOARD_TEST_MENU
	; Deshabilita la pantalla para el cambio
	call $0041
	; Vuelve al menu
	ld a, 1
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P2



; ----------------------------------------------------------
; Ejecuta la opcion JOYSTICK_TEST [2]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_JOYSTICK:

	; Llama la funcion correspondiente
	call FUNCTION_JOYSTICK_TEST_MENU
	; Deshabilita la pantalla para el cambio
	call $0041
	; Vuelve al menu
	ld a, 2
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P2



; ----------------------------------------------------------
; Ejecuta la opcion PSG [3]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_PSG:

	; Llama la funcion correspondiente
	call FUNCTION_PSG_TEST_MENU
	; Deshabilita la pantalla para el cambio
	call $0041
	; Vuelve al menu
	ld a, 3
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P2



; ----------------------------------------------------------
; Run AZIMUTH_MONITOR [4]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_AZIMUTH:

	call FUNCTION_AZIMUTH_MONITOR_MENU
	call $0041
	ld a, 4
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P2



; ----------------------------------------------------------
; Run TAPE_TEST [5]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_TAPE:

	call FUNCTION_TAPE_TEST_MENU
	call $0041
	ld a, 5
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P2



; ----------------------------------------------------------
; Previous menu page (Page 1) [9]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_GOTO_PAGE1:

	; Disable display before switching
	call $0041
	; Return to page 1
	ld a, (MAINMENU_FIRST_OPTION_P1 + 1)
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P1



; ----------------------------------------------------------
; Next menu page (Page 3) [0]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_GOTO_PAGE3:

	; Disable display before switching
	call $0041
	; Go to page 3
	ld a, (MAINMENU_FIRST_OPTION_P3 + 1)
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P3



;***********************************************************
; Fin del archivo
;***********************************************************
MAIN_MENU_P2_EOF: