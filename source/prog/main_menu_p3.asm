;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.2
;	ASM Z80 MSX
;	Main Menu (Page 3)
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Main Menu Function (Page 3)
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_P3:

	; Initial cursor state
	ld a, [MAINMENU_LAST_ITEM]
	ld [MAINMENU_ITEM_SELECTED], a
	ld [MAINMENU_ITEM_OLD], a

	; Set VDP to SCREEN 0 if requested
	ld a, [FORCE_SET_SCREEN_0]
	or a
	jr z, @@CLS_SCREEN
	ld bc, $0F04					; Foreground / background colors
	ld de, $0128					; Border / 40 columns
	call NGN_SCREEN_SET_MODE_0
	; Load custom charset
	call FUNCTION_SYSTEM_SCREEN0_CHARSET
	; Clear flag
	xor a
	ld [FORCE_SET_SCREEN_0], a
	jr @@DRAW_SCREEN

	; Clear screen and restore default text colors
	@@CLS_SCREEN:
	call NGN_TEXT_CLS
	ld bc, $0F04
	call NGN_TEXT_COLOR

	; Disable display via [DISSCR]
	@@DRAW_SCREEN:
	call $0041

	; Print menu layout
	call FUNCTION_MAIN_MENU_HEADER_PRINT
	ld hl, $0104
	call NGN_TEXT_POSITION
	ld hl, TEXT_MAIN_MENU_P3_TITLE
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT
	ld hl, TEXT_MAIN_MENU_P3_ITEMS
	call NGN_TEXT_PRINT
	call FUNCTION_MAIN_MENU_FOOTER_PRINT

	; Draw cursor
	call FUNCTION_MAIN_MENU_PRINT_CURSOR

	; Enable display via [ENASCR]
	call $0044

	; Main loop
	@@LOOP:

		; Read HID devices
		call FUNCTION_SYSTEM_HID_READ


		; ----------------------------------------------------------
		; Direct numeric / directional shortcuts
		; ----------------------------------------------------------

		; Key 1: System Info
		ld a, [NGN_KEY_1]
		and $02
		jp nz, FUNCTION_MAIN_MENU_SYSTEM_INFO

		; Key 2: RAM Layout
		ld a, [NGN_KEY_2]
		and $02
		jp nz, FUNCTION_MAIN_MENU_RAM_LAYOUT

		; Key 3: RAM Test
		ld a, [NGN_KEY_3]
		and $02
		jp nz, FUNCTION_MAIN_MENU_RAM_TEST

		; Key 4: VRAM Test
		ld a, [NGN_KEY_4]
		and $02
		jp nz, FUNCTION_MAIN_MENU_VRAM_TEST

		; Key 5: Floppy Test
		ld a, [NGN_KEY_5]
		and $02
		jp nz, FUNCTION_MAIN_MENU_FLOPPY

		; Key 6: Disk Test
		ld a, [NGN_KEY_6]
		and $02
		jp nz, FUNCTION_MAIN_MENU_DISK

		; Key 9: Reboot
		ld a, [NGN_KEY_9]
		and $02
		ret nz

		; Key 0: Back to Page 2
		ld a, [NGN_KEY_0]
		and $02
		jp nz, FUNCTION_MAIN_MENU_P3_GOTO_PAGE2

		; Key LEFT: Back to Page 2
		ld a, [SYSKEY_LEFT]
		and $02
		jp nz, FUNCTION_MAIN_MENU_P3_GOTO_PAGE2


		; ----------------------------------------------------------
		; Cursor navigation
		; ----------------------------------------------------------

		; Up
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@MM_DOWN

		ld a, [MAINMENU_ITEM_SELECTED]
		dec a
		cp MAINMENU_FIRST_OPTION_P3
		jr nz, @@MM_UPDATE

		ld a, (MAINMENU_FIRST_OPTION_P3 + 1)
		jr @@MM_UPDATE

		; Down
		@@MM_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@MM_ACCEPT

		ld a, [MAINMENU_ITEM_SELECTED]
		inc a
		cp MAINMENU_LAST_OPTION_P3
		jp nz, @@MM_UPDATE

		ld a, (MAINMENU_LAST_OPTION_P3 - 1)

		; Update cursor position
		@@MM_UPDATE:
		ld [MAINMENU_ITEM_SELECTED], a
		call FUNCTION_MAIN_MENU_PRINT_CURSOR


		; Accept selected item
		@@MM_ACCEPT:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jp z, @@MM_END

		ld a, [MAINMENU_ITEM_SELECTED]

		; Option 1: System Info
		cp 1
		jp z, FUNCTION_MAIN_MENU_SYSTEM_INFO
		; Option 2: RAM Layout
		cp 2
		jp z, FUNCTION_MAIN_MENU_RAM_LAYOUT
		; Option 3: RAM Test
		cp 3
		jp z, FUNCTION_MAIN_MENU_RAM_TEST
		; Option 4: VRAM Test
		cp 4
		jp z, FUNCTION_MAIN_MENU_VRAM_TEST
		; Option 5: Floppy Test
		cp 5
		jp z, FUNCTION_MAIN_MENU_FLOPPY
		; Option 6: Disk Test
		cp 6
		jp z, FUNCTION_MAIN_MENU_DISK
		; Option 7: Reboot
		cp 7
		ret z
		; Option 8: Back to Page 2
		cp 8
		jp z, FUNCTION_MAIN_MENU_P3_GOTO_PAGE2

		; Fallback reboot on unexpected index
		ret


		; ----------------------------------------------------------
		; End of frame
		; ----------------------------------------------------------

		@@MM_END:
		call NGN_SYSTEM_WAIT_VSYNC
		jp @@LOOP



; ----------------------------------------------------------
; Run SYSTEM_INFO [1]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_SYSTEM_INFO:

	call FUNCTION_SYSTEM_INFO
	call $0041
	ld a, 1
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P3



; ----------------------------------------------------------
; Run RAM_LAYOUT [2]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_RAM_LAYOUT:

	call FUNCTION_MEMORY_REPORTS_PRINT_RAM_REPORT
	call $0041
	ld a, 2
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P3



; ----------------------------------------------------------
; Run RAM_TEST [3]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_RAM_TEST:

	call FUNCTION_RAM_TEST_MENU
	call $0041
	ld a, 3
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P3



; ----------------------------------------------------------
; Run VRAM_TEST [4]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_VRAM_TEST:

	call FUNCTION_VRAM_TEST_MENU
	call $0041
	ld a, 4
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P3



; ----------------------------------------------------------
; Run FLOPPY_TEST [5]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_FLOPPY:

	call FUNCTION_FLOPPY_TEST_MENU
	call $0041
	ld a, 5
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P3



; ----------------------------------------------------------
; Run DISK_TEST [6]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_DISK:

	call FUNCTION_DISK_TEST_MENU
	call $0041
	ld a, 6
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P3



; ----------------------------------------------------------
; Previous menu page (Page 2) [0]
; ----------------------------------------------------------

FUNCTION_MAIN_MENU_P3_GOTO_PAGE2:

	call $0041
	ld a, (MAINMENU_FIRST_OPTION_P2 + 1)
	ld [MAINMENU_LAST_ITEM], a
	jp FUNCTION_MAIN_MENU_P2



;***********************************************************
; End of file
;***********************************************************
MAIN_MENU_P3_EOF: