;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.0
;	ASM Z80 MSX
;	Textos del programa
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Version y Copyright del programa
; ----------------------------------------------------------

; Texto de cabecera de los menus (Nombre y version)
TEXT_MENU_HEADER:

	db	" MSX DIAGNOSTICS v2.0.0", $0D, $0A, $00

; Copyright
TEXT_MAIN_MENU_COPYRIGHT:
	db	" (c) 2027 BY CESAR RINCON", $0D, $0A
	db	" msx-diagnostics-v2.nightfoxandco.com", $0D, $0A
	db	$00



; ----------------------------------------------------------
; Textos generales y menus
; ----------------------------------------------------------

; Textos de la pantalla de reinicio
TEXT_RESTART:

	db	"REBOOTING...", $00

; Barra horizontal
TEXT_DASHED_LINE:

	db $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3
	db $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3
	db $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3
	db $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3
	db $0D, $0A, $00



; Texto cancelar
TEXT_MENU_CANCEL:

	db	$0D, $0A
	db	$20, $CE, " PRESS CANCEL TO BACK TO THE", $0D, $0A
	db	"   MAIN MENU.", $0D, $0A
	db	$00



; Texto de pie de los menus
TEXT_MENU_FOOTER:

	db	$0D, $0A
	db	$0D, $0A
	db	$0D, $0A
	db	" PRESS ACCEPT TO START THE TEST.", $0D, $0A
	db	$00



; Main menu texts (Page 1)
TEXT_MAIN_MENU_P1_TITLE:

	db	$0D, $0A
	db	" PAGE 1 OF 3", $0D, $0A
	db	$00

TEXT_MAIN_MENU_P1_ITEMS:
	db	$0D, $0A
	db	"   1. SCREEN 0", $0D, $0A
	db	"   2. SCREEN 1", $0D, $0A
	db	"   3. SCREEN 2", $0D, $0A
	db	"   4. SCREEN 3", $0D, $0A
	db	"   5. SPRITES", $0D, $0A
	db	"   6. MONITOR COLOR", $0D, $0A
	db	"   7. MIXED MODE", $0D, $0A
	db	"   0. NEXT >>", $0D, $0A
	db	$00



; Main menu texts (Page 2)
TEXT_MAIN_MENU_P2_TITLE:

	db	$0D, $0A
	db	" PAGE 2 OF 3", $0D, $0A
	db	$00

TEXT_MAIN_MENU_P2_ITEMS:
	db	$0D, $0A
	db	"   1. KEYBOARD", $0D, $0A
	db	"   2. JOYSTICK", $0D, $0A
	db	"   3. PSG", $0D, $0A
	db	"   4. AZIMUTH MONITOR", $0D, $0A
	db	"   5. TAPE TEST", $0D, $0A
	db	"   9. BACK <<", $0D, $0A
	db	"   0. NEXT >>", $0D, $0A
	db	$00



; Main menu texts (Page 3)
TEXT_MAIN_MENU_P3_TITLE:

	db	$0D, $0A
	db	" PAGE 3 OF 3", $0D, $0A
	db	$00

TEXT_MAIN_MENU_P3_ITEMS:
	db	$0D, $0A
	db	"   1. SYSTEM INFO", $0D, $0A
	db	"   2. RAM LAYOUT", $0D, $0A
	db	"   3. RAM TEST", $0D, $0A
	db	"   4. VRAM TEST", $0D, $0A
	db	"   5. FLOPPY TEST", $0D, $0A
	db	"   6. DISK TEST", $0D, $0A
	db	"   9. REBOOT", $0D, $0A
	db	"   0. BACK <<", $0D, $0A
	db	$00



; Texto de pie del menu principal
TEXT_MAIN_MENU_FOOTER:

	db	$0D, $0A
	db	" ACCEPT: SPACE / BUTTON 1", $0D, $0A
	db	" CANCEL: ESC / BUTTON 2", $0D, $0A
	db	$00



; Cursor del menu
TEXT_MAIN_MENU_ITEM_ON:		db	$C0, $00	; Cursor
TEXT_MAIN_MENU_ITEM_OFF:	db	$20, $00	; Borra el cursor



; Textos del menu SCREEN 0
TEXT_SCREEN0_MENU_TITLE:

	db	$0D, $0A
	db	" SCREEN 0 TEST", $0D, $0A
	db	$00

TEXT_SCREEN0_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " PRESS RIGHT/LEFT TO CHANGE", $0D, $0A
	db	"   THE TEXT COLOR.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS UP/DOWN TO CHANGE", $0D, $0A
	db	"   THE BACKGROUND COLOR.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS ACCEPT TO RESTORE DEFAULTS.", $0D, $0A
	db	$00



; Textos del menu SCREEN 1
TEXT_SCREEN1_MENU_TITLE:

	db	$0D, $0A
	db	" SCREEN 1 TEST", $0D, $0A
	db	$00

TEXT_SCREEN1_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " PRESS RIGHT/LEFT TO CHANGE", $0D, $0A
	db	"   THE TEXT COLOR.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS UP/DOWN TO CHANGE", $0D, $0A
	db	"   THE BACKGROUND COLOR.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS ACCEPT TO CHANGE THE", $0D, $0A
	db	"   BORDER COLOR.", $0D, $0A
	db	$00



; Textos del menu SCREEN 2
TEXT_SCREEN2_MENU_TITLE:

	db	$0D, $0A
	db	" SCREEN 2 TEST", $0D, $0A
	db	$00

TEXT_SCREEN2_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " PRESS RIGHT/LEFT TO CHANGE", $0D, $0A
	db	"   THE IMAGE.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS UP/DOWN TO CHANGE THE", $0D, $0A
	db	"   BORDER COLOR.", $0D, $0A
	db	$00



; Textos del menu SCREEN 3
TEXT_SCREEN3_MENU_TITLE:

	db	$0D, $0A
	db	" SCREEN 3 TEST", $0D, $0A
	db	$00

TEXT_SCREEN3_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " PRESS RIGHT/LEFT TO CHANGE", $0D, $0A
	db	"   THE PATTERN.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS UP/DOWN TO CHANGE THE", $0D, $0A
	db	"   BORDER COLOR.", $0D, $0A
	db	$00



; Textos del menu SPRITES
TEXT_SPRITES_MENU_TITLE:

	db	$0D, $0A
	db	" SPRITES TEST (16x16 MODE)", $0D, $0A
	db	$00

TEXT_SPRITES_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " PRESS ACCEPT TO START/STOP THE", $0D, $0A
	db	"   SPRITES MOVEMENT.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS UP TO RESET THE POSITIONS.", $0D, $0A
	db	$00



; Textos del menu KEYBOARD
TEXT_KEYBOARD_MENU_TITLE:

	db	$0D, $0A
	db	" KEYBOARD TEST", $0D, $0A
	db	$00

TEXT_KEYBOARD_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " PRESS AND RELEASE THE KEY TO TEST.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " WHEN A KEY PRESS OR RELEASE IS", $0D, $0A
	db	"   DETECTED, YOU'LL BE WARNED WITH A", $0D, $0A
	db	"   TEXT, COLOR CHANGE AND A SOUND.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS SHIFT + ESC OR BUTTON 2 TO", $0D, $0A
	db	"   BACK TO THE MAIN MENU.", $0D, $0A
	db	$00



; Textos del test del KEYBOARD
TEXT_KEYBOARD_TEST_WAIT_RELEASE:

	db	"PLEASE, RELEASE ALL THE KEYS...", $00


TEXT_KEYBOARD_TEST_READY:

	db	"KEYBOARD TEST READY...", $0D, $0A
	db	$0D, $0A, $00


TEXT_KEYBOARD_TEST_PRESSED:

	db	" IS DOWN.", $0D, $0A, $00


TEXT_KEYBOARD_TEST_RELEASED:

	db	" IS UP.", $0D, $0A, $00



; Textos del menu JOYSTICK
TEXT_JOYSTICK_MENU_TITLE:

	db	$0D, $0A
	db	" JOYSTICKS TEST", $0D, $0A
	db	$00

TEXT_JOYSTICK_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " TEST THE 4 DIRECTIONS AND 2 BUTTONS", $0D, $0A
	db	"   OF THE 2 JOYSTICKS.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " COLOR OF THE INDICATORS WILL CHANGE", $0D, $0A
	db	"   IF PRESS IS DETECTED.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS JOY1 UP + BUTTON 1 OR ESC", $0D, $0A
	db	"   TO BACK TO THE MAIN MENU.", $0D, $0A
	db	$00



; Textos del menu PSG
TEXT_PSG_MENU_TITLE:

	db	$0D, $0A
	db	" PSG TEST", $0D, $0A
	db	$00

TEXT_PSG_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " PRESS UP/DOWN TO CHANGE", $0D, $0A
	db	"   THE OPTION.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS LEFT/RIGHT TO CHANGE", $0D, $0A
	db	"   THE VALUE.", $0D, $0A
	db	$00



; Textos de la interfaz del test de sonido
TEXT_PSG_GUI:

	db	$C5, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C6, $0D, $0A
	db	$C4, "   PSG TEST                          ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, " FRQ ", $C4, "  OFF  ", $C4, " 300HZ ", $C4, " 500HZ ", $C4, " 1KHZ  ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, " ", $C0, " A ", $C4, "   ", $C1, "   ", $C4, "   ", $C2, "   ", $C4, "   ", $C2, "   ", $C4, "   ", $C2, "   ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, "   B ", $C4, "   ", $C1, "   ", $C4, "   ", $C2, "   ", $C4, "   ", $C2, "   ", $C4, "   ", $C2, "   ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, "   C ", $C4, "   ", $C1, "   ", $C4, "   ", $C2, "   ", $C4, "   ", $C2, "   ", $C4, "   ", $C2, "   ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CD, $C3, $CC, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, "   VOLUME A  ", $C4, " ", $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, " ", $C4, "     ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, "   VOLUME B  ", $C4, " ", $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, " ", $C4, "     ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, "   VOLUME C  ", $C4, " ", $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, " ", $C4, "     ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, "   NOISE     ", $C4, " OFF ", $C4, "  A  ", $C4, "  B  ", $C4, "  C  ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, "   ENABLE    ", $C4, "  ", $C1, "  ", $C4, "  ", $C2, "  ", $C4, "  ", $C2, "  ", $C4, "  ", $C2, "  ", $C4, $0D, $0A
	db	$C9, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $C3, $CA, $0D, $0A
	db	$C4, "   FREQUENCY ", $C4, " ", $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C1, $C2, $C2, $C2, $C2, $C2, $C2, $C2, " ", $C4, "     ", $C4, $0D, $0A
	db	$C7, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $C3, $C8, $0D, $0A
	db	$00




; Textos de la informacion del sistema

TEXT_SYSTEM_INFO_TITLE:

	db	" SYSTEM INFORMATION", $0D, $0A, $00



TEXT_SYSTEM_INFO_MSX_MODEL:

	db	"MODEL: ", $00

TEXT_SYSTEM_INFO_MSX1:

	db	"MSX", $00

TEXT_SYSTEM_INFO_MSX2:

	db	"MSX2", $00

TEXT_SYSTEM_INFO_MSX2PLUS:

	db	"MSX2+", $00

TEXT_SYSTEM_INFO_MSXTR:

	db	"TURBO-R", $00

TEXT_SYSTEM_INFO_UNKNOW:

	db	"???", $00

TEXT_SYSTEM_INFO_KB:

	db	"KB", $00

TEXT_SYSTEM_INFO_RAM:

	db	"RAM: ", $00

TEXT_SYSTEM_INFO_VRAM:

	db	"VRAM: ", $00


TEXT_SYSTEM_INFO_VDP:

	db	"VDP: ", $00

TEXT_SYSTEM_INFO_TMS9918A:

	db	"TMS9918A/28A", $00

TEXT_SYSTEM_INFO_TMS9929A:

	db	"TMS9929A", $00

TEXT_SYSTEM_INFO_V9938:

	db	"V9938", $00

TEXT_SYSTEM_INFO_V9958:

	db	"V9958", $00


TEXT_SYSTEM_INFO_VDPFREQ:

	db	"FREQ: ", $00

TEXT_SYSTEM_INFO_HZ:

	db	"HZ", $00


TEXT_SYSTEM_INFO_KEYBOARD:

	db	"KEYBOARD: ", $00

TEXT_SYSTEM_INFO_LANG_JAPAN:

	db	"JP", $00

TEXT_SYSTEM_INFO_LANG_INTERNATIONAL:

	db	"INT", $00

TEXT_SYSTEM_INFO_LANG_FRANCE:

	db	"FR", $00

TEXT_SYSTEM_INFO_LANG_UK:

	db	"GB", $00

TEXT_SYSTEM_INFO_LANG_GERMANY:

	db	"DE", $00

TEXT_SYSTEM_INFO_LANG_USSR:

	db	"USSR", $00

TEXT_SYSTEM_INFO_LANG_SPAIN:

	db	"SP", $00


TEXT_SYSTEM_INFO_RTC_DATE:

	db	"DATE", $00

TEXT_SYSTEM_INFO_RTC_TIME:

	db	"TIME", $00


TEXT_SYSTEM_INFO_SLOT_GUI_TOP:

	db	$C5, $C3, $CC, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $CC, $C3, $C3, $C3, $C3, $CC, $C3, $C6, $00

TEXT_SYSTEM_INFO_SLOT_GUI_DATA:

	db	$C4, $20, $C4, $20, $20, $20, $20, $C4, $20, $20, $20, $20, $C4, $20, $20, $20, $20, $C4, $20, $20, $20, $20, $C4, $20, $C4, $00

TEXT_SYSTEM_INFO_SLOT_GUI_LINE:

	db	$C9, $C3, $CB, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $CB, $C3, $C3, $C3, $C3, $CB, $C3, $CA, $00

TEXT_SYSTEM_INFO_SLOT_GUI_BOTTOM:

	db	$C7, $C3, $CD, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $CD, $C3, $C3, $C3, $C3, $CD, $C3, $C8, $00



TEXT_SYSTEM_INFO_EXIT:

	db	" PRESS ACCEPT OR CANCEL TO EXIT."
	db	$00





; Textos del menu MONITOR COLOR
TEXT_MONITOR_COLOR_MENU_TITLE:

	db	$0D, $0A
	db	" MONITOR COLOR TEST", $0D, $0A
	db	$00

TEXT_MONITOR_COLOR_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " PRESS LEFT/RIGHT TO CHANGE", $0D, $0A
	db	"   THE COLOR.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS UP/DOWN TO CHANGE", $0D, $0A
	db	"   THE SPEED (IF AVAILABLE).", $0D, $0A
	db	$00


; Textos de la interfaz del MONITOR COLOR
TEXT_MONITOR_COLOR_TEST:
	db " TEST", $00

TEXT_MONITOR_COLOR_WHITE:
	db "WHITE", $00

TEXT_MONITOR_COLOR_BLACK:
	db "BLACK", $00

TEXT_MONITOR_COLOR_RED:
	db "RED", $00

TEXT_MONITOR_COLOR_GREEN:
	db "GREEN", $00

TEXT_MONITOR_COLOR_BLUE:
	db "BLUE ", $00

TEXT_MONITOR_COLOR_LOOP:
	db "LOOPING", $00





; Textos del test de modo mixto
TEXT_MIXED_MODE_MENU_TITLE:

	db	$0D, $0A
	db	" MIXED MODE TEST", $0D, $0A
	db	$00

TEXT_MIXED_MODE_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " YOU MUST SEE 3 TEXT BLOCKS IF", $0D, $0A
	db	"   YOUR VDP SUPPORTS MIXED MODE.", $0D, $0A
	db	$00

TEXT_MIXED_MODE_MESSAGE:
	db	"  YOU MUST SEE ME THREE TIMES   "




; Textos del test de memoria RAM
TEXT_RAM_INFO_HEADER:
	db	" RAM LAYOUT", $0D, $0A, $00

TEXT_RAM_TEST_HEADER:
	db	" SLOT   PAGE 0  PAGE 1  PAGE 2  PAGE 3", $0D, $0A, $00

TEXT_RAM_TEST_SLOT_ID:
	db	"  0-0 ", $00			; 7 bytes
	;	"  0-0  1111KB  1111KB  1111KB  1111KB"

TEXT_RAM_TEST_MAPPED:
	db	"MAPPED", $00

TEXT_RAM_TEST_PAGES:
	db	"PAGES", $00


; Textos del menu y ejecucion del Test de RAM
TEXT_RAM_TEST_MENU_TITLE:
	db	$0D, $0A
	db	" RAM TEST (NON-DESTRUCTIVE)", $0D, $0A
	db	$00

TEXT_RAM_TEST_MENU_ITEMS:
	db	$0D, $0A
	db	"   1. QUICK TEST ($55/$AA)", $0D, $0A
	db	"   2. EXHAUSTIVE TEST (FULL)", $0D, $0A
	db	$00

TEXT_RAM_TEST_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " QUICK: FAST $55/$AA CELL CHECK.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " EXHAUSTIVE: FULL BLOCK & ADDRESS", $0D, $0A
	db	"   PATTERN TEST (NO DATA LOSS).", $0D, $0A
	db	$00

TEXT_RAM_TEST_MENU_FOOTER:
	db	$0D, $0A
	db	$0D, $0A
	db	$0D, $0A
	db	" PRESS ACCEPT TO SELECT A SLOT.", $0D, $0A
	db	$00

TEXT_RAM_TEST_SELECT_TITLE:
	db	" RAM TEST - SELECT SLOT", $0D, $0A, $00

TEXT_RAM_TEST_SELECT_HELP:
	db	" UP/DOWN: SELECT   ACCEPT: START", $0D, $0A
	db	" CANCEL: BACK TO MODE MENU", $00

TEXT_RAM_TEST_RUN_TITLE:
	db	" RAM TEST", $00

TEXT_RAM_TEST_RUN_QUICK:
	db	" [QUICK]     ", $00

TEXT_RAM_TEST_RUN_EXHAUST:
	db	" [EXHAUSTIVE]", $00

TEXT_RAM_TEST_RUN_SLOT:
	db	" SLOT ", $00

TEXT_RAM_TEST_RUN_BLK256B:
	db	" BLOCK: 256B   TOTAL: ", $00

TEXT_RAM_TEST_RUN_BLK512B:
	db	" BLOCK: 512B   TOTAL: ", $00

TEXT_RAM_TEST_RUN_BLK1K:
	db	" BLOCK: 1KB    TOTAL: ", $00

TEXT_RAM_TEST_RUN_BLK2K:
	db	" BLOCK: 2KB    TOTAL: ", $00

TEXT_RAM_TEST_RUN_BLK4K:
	db	" BLOCK: 4KB    TOTAL: ", $00

TEXT_RAM_TEST_RUN_BLK8K:
	db	" BLOCK: 8KB    TOTAL: ", $00

TEXT_RAM_TEST_RUN_BLK16K:
	db	" BLOCK: 16KB   TOTAL: ", $00

TEXT_RAM_TEST_LEGEND:
	db	$C2, ":PEND ", $2A, ":TEST ", $C1, ":OK ", $58, ":ERR ", $2D, ":EMPTY", $00

TEXT_RAM_TEST_STATUS_SCAN:
	db	"SCAN:", $00

TEXT_RAM_TEST_STATUS_ERR:
	db	"ERR:", $00

TEXT_RAM_TEST_DONE_OK:
	db	" TEST COMPLETED: NO ERRORS!    ", $00

TEXT_RAM_TEST_DONE_ERR:
	db	" TEST FINISHED (ERRORS)!  ", $00

TEXT_RAM_TEST_DONE_ABORT:
	db	" TEST ABORTED BY USER.    ", $00

TEXT_RAM_TEST_ABORT_MSG:
	db	" PRESS CANCEL TO ABORT TEST.   ", $00



; VRAM Test menu and runtime texts
TEXT_VRAM_TEST_MENU_TITLE:
	db	$0D, $0A
	db	" VRAM TEST (NON-DESTRUCTIVE)", $0D, $0A
	db	$00

TEXT_VRAM_TEST_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " QUICK: FAST $55/$AA CELL CHECK.", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " EXHAUSTIVE: FULL BLOCK & ADDRESS", $0D, $0A
	db	"   PATTERN TEST (NO DATA LOSS).", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " PRESS CANCEL TO BACK TO THE", $0D, $0A
	db	"   MAIN MENU.", $0D, $0A
	db	$00

TEXT_VRAM_TEST_MENU_VRAM:
	db	"  VRAM: ", $00

TEXT_VRAM_TEST_RUN_TITLE:
	db	" VRAM TEST", $00

TEXT_VRAM_TEST_RUN_VRAM_HDR:
	db	" VRAM: ", $00

TEXT_VRAM_TEST_RUN_BLK64B:
	db	" BLK: 64B   VDP: ", $00

TEXT_VRAM_TEST_RUN_BLK256B:
	db	" BLK: 256B  VDP: ", $00

TEXT_VRAM_TEST_RUN_BLK512B:
	db	" BLK: 512B  VDP: ", $00

TEXT_VRAM_TEST_RUN_BLK1K:
	db	" BLK: 1KB   VDP: ", $00



; Cassette Test (Azimuth Monitor & Tape I/O) texts
TEXT_CAS_TURBO_R_TITLE:
	db	$0D, $0A
	db	" CASSETTE TEST (CMT)", $0D, $0A
	db	$00

TEXT_CAS_TURBO_R_WARN:
	db	$0D, $0A
	db	$20, $CF, " NOT AVAILABLE ON MSX TURBO-R.", $0D, $0A
	db	$0D, $0A
	db	"   TURBO-R HARDWARE HAS NO CMT PORT.", $0D, $0A
	db	$00

TEXT_AZIMUTH_MENU_TITLE:
	db	$0D, $0A
	db	" AZIMUTH MONITOR (CMT)", $0D, $0A
	db	$00

TEXT_AZIMUTH_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " REAL-TIME SIGNAL & LEVEL MONITOR", $0D, $0A
	db	"   ON PSG R14 BIT 7 (CAS IN).", $0D, $0A
	db	$0D, $0A
	db	$20, $CE, " ENABLE AUDIO MONITOR TO HEAR LIVE", $0D, $0A
	db	"   TAPE SIGNAL THROUGH MSX SPEAKER.", $0D, $0A
	db	$00

TEXT_TAPE_MENU_TITLE:
	db	$0D, $0A
	db	" TAPE TEST (1200/2400 BPS)", $0D, $0A
	db	$00

TEXT_TAPE_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " GUIDED WRITE, REWIND & VERIFY", $0D, $0A
	db	"   TEST VIA BIOS AT 1200/2400 BPS.", $0D, $0A
	db	$0D, $0A
	db	$20, $CF, " DIRECT MIC-TO-EAR PASSIVE CABLE", $0D, $0A
	db	"   DOES NOT WORK (LEVEL MISMATCH).", $0D, $0A
	db	"   USE A DECK OR LEVEL ADAPTER.", $0D, $0A
	db	$00

TEXT_CAS_OPT_HDR:
	db	"OPTIONS", $00

TEXT_CAS_LBL_MOTOR:
	db	"MOTOR RELAY (REM) : OFF", $00

TEXT_CAS_LBL_AUDIO:
	db	"AUDIO MONITOR     : OFF", $00

TEXT_CAS_LBL_BAUD:
	db	"BAUD RATE         : 1200 BPS", $00

TEXT_CAS_LBL_START:
	db	"START TEST        : [RUN]", $00

TEXT_AZIM_HDR_TITLE:
	db	"AZIMUTH MONITOR (CMT)", $00

TEXT_AZIM_HDR_SIG:
	db	"SIGNAL MONITOR (PSG R14 BIT 7)", $00

TEXT_AZIM_LBL_LVL:
	db	"LEVEL :", $00

TEXT_AZIM_LBL_WAVE:
	db	"WAVE  : LOW     STATE : IDLE", $00

TEXT_AZIM_FOOTER:
	db	$0D, $0A
	db	" UP/DOWN: SELECT  ACCEPT/L/R: TOGGLE", $0D, $0A
	db	" CANCEL: BACK TO MAIN MENU", $0D, $0A
	db	$0D, $0A
	db	" ", $CE, " ADJUST DECK VOLUME OR HEAD AZIMUTH", $0D, $0A
	db	"   FOR HIGHEST STABLE LEVEL.", $00

TEXT_TAPE_HDR_TITLE:
	db	"TAPE TEST (CMT BIOS I/O)", $00

TEXT_TAPE_LBL_PAT:
	db	"PATTERN : 1024B (HASHED + 4 PAT)", $00

TEXT_TAPE_LBL_REM:
	db	"REM     : OFF", $00

TEXT_TAPE_LBL_STEP:
	db	"STEP    : READY", $00

TEXT_TAPE_LBL_RES:
	db	"RESULT  : ---", $00

TEXT_TAPE_LBL_DET:
	db	"DETAIL  : ---", $00

TEXT_TAPE_FOOTER:
	db	$0D, $0A
	db	" UP/DOWN: SELECT  ACCEPT/L/R: RUN/SET", $0D, $0A
	db	" CANCEL: BACK / ABORT STEP", $0D, $0A
	db	$0D, $0A
	db	" ", $CE, " HOLD CTRL+STOP TO ABORT ACTIVE I/O.", $00

TEXT_CAS_VAL_OFF:
	db	"OFF", $00

TEXT_CAS_VAL_ON:
	db	"ON ", $00

TEXT_CAS_BAUD_1200:
	db	"1200", $00

TEXT_CAS_BAUD_2400:
	db	"2400", $00

TEXT_CAS_WAVE_LOW:
	db	"LOW ", $00

TEXT_CAS_WAVE_HIGH:
	db	"HIGH", $00

TEXT_CAS_STATE_IDLE:
	db	"IDLE  ", $00

TEXT_CAS_STATE_ACTIVE:
	db	"ACTIVE", $00

TEXT_CAS_STEP_READY:
	db	"READY", $00

TEXT_CAS_STEP_REC:
	db	"PRESS REC & ACCEPT", $00

TEXT_CAS_STEP_WRITING:
	db	"WRITING (CTRL+STOP)...", $00

TEXT_CAS_STEP_REWIND:
	db	"PRESS REWIND & ACCEPT", $00

TEXT_CAS_STEP_READY_VER:
	db	"READY TO VERIFY?", $00

TEXT_CAS_STEP_PLAY:
	db	"PRESS PLAY & ACCEPT", $00

TEXT_CAS_STEP_READING:
	db	"READING (CTRL+STOP)...", $00

TEXT_CAS_STEP_DONE:
	db	"TEST COMPLETE", $00

TEXT_CAS_RES_WAIT_KEY:
	db	"PRESS ACCEPT TO CONTINUE", $00

TEXT_CAS_RES_PASSED:
	db	"PASSED (1024/1024)", $00

TEXT_CAS_RES_FAILED:
	db	"FAILED!", $00

TEXT_CAS_RES_ABORTED:
	db	"ABORTED BY CTRL+STOP", $00

TEXT_CAS_RES_CANCELLED:
	db	"CANCELLED BY USER", $00

TEXT_CAS_DET_CLEAR:
	db	"---", $00

TEXT_CAS_DET_HASH:
	db	"HASH:$", $00

TEXT_CAS_DET_BAD_HASH:
	db	"WRONG HASH ($", $00

TEXT_CAS_DET_NO_FILE:
	db	"NO HANDSHAKE FOUND", $00

TEXT_CAS_DET_AT:
	db	" @$", $00

TEXT_CAS_DET_W:
	db	" W:", $00

TEXT_CAS_DET_R:
	db	" R:", $00



; Floppy Test & Disk Surface Test (SCANDISK) texts
TEXT_FDD_SEL_TITLE:
	db	" FLOPPY TEST - SELECT DRIVE", $0D, $0A, $00

TEXT_DSK_SEL_TITLE:
	db	" DISK TEST - SELECT DRIVE", $0D, $0A, $00

TEXT_FDD_SEL_HEADER:
	db	"   DRIVE   SLOT    LOCAL UNIT", $0D, $0A, $00

TEXT_FDD_SEL_UNIT:
	db	"UNIT ", $00

TEXT_FDD_NO_DRIVES:
	db	" ", $CF, " NO DISK DRIVES FOUND IN DRVTBL.", $00

TEXT_FDD_SEL_HELP:
	db	" UP/DOWN: SELECT   ACCEPT: START", $0D, $0A
	db	" CANCEL: BACK TO MENU", $00

TEXT_FDD_HDR_TITLE:
	db	"FLOPPY TEST - DRV A: [SLOT 0-0]", $00

TEXT_FDD_HDR_TESTS:
	db	"DRIVE DIAGNOSTIC TESTS", $00

TEXT_FDD_OPT_1:
	db	"1. DISK CHANGE SENSOR (DSKCHG)", $00

TEXT_FDD_OPT_2:
	db	"2. SEEK + READ TEST (NON-DESTR.)", $00

TEXT_FDD_OPT_3:
	db	"3. WRITE + VERIFY (TEST DISK!)", $00

TEXT_FDD_LBL_MEDIA:
	db	"MEDIA  : ---        SECS : ---", $00

TEXT_FDD_LBL_STEP1:
	db	"STEP 1 : ---", $00

TEXT_FDD_LBL_STEP2:
	db	"STEP 2 : ---", $00

TEXT_FDD_LBL_STEP3:
	db	"STEP 3 : ---", $00

TEXT_FDD_LBL_STEP4:
	db	"STEP 4 : ---", $00

TEXT_FDD_LBL_STAT:
	db	"STATUS : READY", $00

TEXT_FDD_LBL_CODE:
	db	"CODE   : $00 (NONE)", $00

TEXT_FDD_FOOTER:
	db	$0D, $0A
	db	" UP/DOWN: SELECT   ACCEPT: RUN TEST", $0D, $0A
	db	" CANCEL: BACK TO DRIVE LIST", $00

TEXT_FDD_ST_RUNNING:
	db	"TESTING DRIVE...", $00

TEXT_FDD_ST_OK:
	db	"TEST COMPLETED OK", $00

TEXT_FDD_ST_ERR:
	db	"DRIVE ERROR DETECTED!", $00

TEXT_FDD_ST_WARN_WR:
	db	"  USE A SCRATCH DISK!", $00

TEXT_FDD_ST_WARN_CONF:
	db	"  PRESS ACCEPT / CANCEL", $00

TEXT_FDD_ST_WR_ABORT:
	db	"WRITE TEST CANCELLED", $00

TEXT_FDD_ST_VER_ERR:
	db	"VERIFY MISMATCH ON SECTOR!", $00

TEXT_FDD_CHG_SAME:
	db	"NO CHANGE (B=1)", $00

TEXT_FDD_CHG_UNKNOWN:
	db	"UNKNOWN / MAYBE CHG (B=0)", $00

TEXT_FDD_CHG_CHANGED:
	db	"DISK CHANGED (B=$FF)", $00

TEXT_FDD_SEEK_T0:
	db	"TRK 00 (SEC ", $00

TEXT_FDD_SEEK_TM:
	db	"TRK MID(SEC ", $00

TEXT_FDD_SEEK_TO:
	db	"TRK OUT(SEC ", $00

TEXT_FDD_SEEK_RET:
	db	"RETURN (SEC ", $00

TEXT_FDD_WR_BK:
	db	"BACKUP SEC : ", $00

TEXT_FDD_WR_WR:
	db	"WRITE PAT  : ", $00

TEXT_FDD_WR_VR:
	db	"READ & VER : ", $00

TEXT_FDD_WR_RS:
	db	"RESTORE    : ", $00

TEXT_FDD_OK_TAG:
	db	"OK", $00

TEXT_FDD_FAIL_TAG:
	db	"FAIL", $00

TEXT_FDD_CLOSE_PAREN:
	db	") : ", $00

TEXT_FDD_CODE_NONE:
	db	"$00 (NONE)", $00

TEXT_FDD_MEDIA_144:
	db	"1.44MB", $00

TEXT_FDD_MEDIA_720:
	db	"720KB", $00

TEXT_FDD_MEDIA_360:
TEXT_FDD_MEDIA_360D:
	db	"360KB", $00

TEXT_FDD_MEDIA_320:
	db	"320KB", $00

TEXT_FDD_MEDIA_180:
	db	"180KB", $00

TEXT_FDD_MEDIA_160:
	db	"160KB", $00

TEXT_FDD_MEDIA_CUST:
	db	"CUSTOM", $00

TEXT_FDD_ERR_00:
	db	"WRITE PROT.", $00
TEXT_FDD_ERR_02:
	db	"NOT READY  ", $00
TEXT_FDD_ERR_04:
	db	"CRC/DATA   ", $00
TEXT_FDD_ERR_06:
	db	"SEEK ERROR ", $00
TEXT_FDD_ERR_08:
	db	"REC.N.FOUND", $00
TEXT_FDD_ERR_0A:
	db	"WRITE FAULT", $00
TEXT_FDD_ERR_0C:
	db	"OTHER ERROR", $00


; Disk Surface Test (SCANDISK) texts
TEXT_DSK_MENU_TITLE:
	db	$0D, $0A
	db	" DISK TEST (SECTOR SCANDISK)", $0D, $0A
	db	$00

TEXT_DSK_MENU_ITEMS:
	db	$0D, $0A
	db	"   1. SURFACE READ (NON-DESTR.)", $0D, $0A
	db	"   2. FULL R/W VERIFY (TEST DISK!)", $0D, $0A
	db	$00

TEXT_DSK_MENU_INSTRUCTIONS:
	db	$0D, $0A
	db	$20, $CE, " SURFACE READ: SCANS ALL SECTORS", $0D, $0A
	db	"   WITH NO DATA MODIFICATION.", $0D, $0A
	db	$0D, $0A
	db	$20, $CF, " R/W VERIFY: BACKUP + PAT + RESTORE", $0D, $0A
	db	"   USE ONLY SCRATCH TEST DISKS!", $0D, $0A
	db	$00

TEXT_DSK_RUN_TITLE:
	db	" DISK TEST", $00

TEXT_DSK_RUN_READ:
	db	" [READ]     ", $00

TEXT_DSK_RUN_RW:
	db	" [R/W VER]  ", $00

TEXT_DSK_RUN_DRV:
	db	" DRV ", $00

TEXT_DSK_HDR_CELL:
	db	" CELL: ", $00

TEXT_DSK_HDR_SEC_TOT:
	db	" SEC   TOTAL: ", $00

TEXT_DSK_HDR_SEC_END:
	db	" SEC", $00

TEXT_DSK_READ_BOOT:
	db	" READING DISK GEOMETRY...", $00

TEXT_DSK_NON_FLOPPY:
	db	$20, $CF, " VOLUME > 1.44MB / NOT A FLOPPY!", $0D, $0A
	db	"   DISK TEST SUPPORTS UP TO 2880 SEC.", $00

TEXT_DSK_BOOT_ERR:
	db	$20, $CF, " CANNOT READ SECTOR 0 (BOOT).", $0D, $0A
	db	"   CHECK DISK / DRIVE DOOR.", $00

TEXT_DSK_CONFIRM_RW:
	db	" ", $CF, " R/W MODE WRITES TEST PATTERNS!", $0D, $0A
	db	"   ACCEPT: CONFIRM   CANCEL: ABORT", $00



; ----------------------------------------------------------
; Tabla de caracteres personalizados
; ----------------------------------------------------------

CUSTOM_CHARACTERS_SET:
; Cursor 					$C0
	db	11000000b
	db	11100000b
	db	11110000b
	db	11111000b
	db	11110000b
	db	11100000b
	db	11000000b
	db	00000000b

; Big Square 				$C1
	db	11111100b
	db	11111100b
	db	11111100b
	db	11111100b
	db	11111100b
	db	11111100b
	db	11111100b
	db	00000000b

; Small Square 				$C2
	db	00000000b
	db	00000000b
	db	01111000b
	db	01111000b
	db	01111000b
	db	00000000b
	db	00000000b
	db	00000000b

; Horizontal Line 			$C3
	db	00000000b
	db	00000000b
	db	00000000b
	db	11111111b
	db	00000000b
	db	00000000b
	db	00000000b
	db	00000000b

; Vertical Line				$C4
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b

; Top-left corner			$C5
	db	00000000b
	db	00000000b
	db	00000000b
	db	00011100b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b

; Top-right corner			$C6
	db	00000000b
	db	00000000b
	db	00000000b
	db	11110000b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b

; Bottom-left corner		$C7
	db	00010000b
	db	00010000b
	db	00010000b
	db	00011100b
	db	00000000b
	db	00000000b
	db	00000000b
	db	00000000b

; Bottom-right corner		$C8
	db	00010000b
	db	00010000b
	db	00010000b
	db	11110000b
	db	00000000b
	db	00000000b
	db	00000000b
	db	00000000b

; Left top					$C9
	db	00010000b
	db	00010000b
	db	00010000b
	db	00011100b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b

; Right top					$CA
	db	00010000b
	db	00010000b
	db	00010000b
	db	11110000b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b

; Cross						$CB
	db	00010000b
	db	00010000b
	db	00010000b
	db	11111100b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b

; Cross top					$CC
	db	00000000b
	db	00000000b
	db	00000000b
	db	11111100b
	db	00010000b
	db	00010000b
	db	00010000b
	db	00010000b

; Cross bottom				$CD
	db	00010000b
	db	00010000b
	db	00010000b
	db	11111100b
	db	00000000b
	db	00000000b
	db	00000000b
	db	00000000b

; Big dot					$CE
	db	00000000b
	db	00010000b
	db	00111000b
	db	01111100b
	db	00111000b
	db	00010000b
	db	00000000b
	db	00000000b

; Warning					$CF
	db	00110000b
	db	01111000b
	db	01111000b
	db	00110000b
	db	00000000b
	db	00110000b
	db	00110000b
	db	00000000b



;***********************************************************
; Fin del archivo
;***********************************************************
TEXT_EOF: