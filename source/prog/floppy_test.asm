;***********************************************************
;
;	MSX DIAGNOSTICS
;	;   Version 2.0.3
;	ASM Z80 MSX
;	Floppy Drive Test & Shared Disk-ROM Helpers
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; 6. Floppy Test Entry Point
; ----------------------------------------------------------
FUNCTION_FLOPPY_TEST_MENU:

	@@SEL_LOOP:
	ld hl, TEXT_FDD_SEL_TITLE
	call FDD_SELECT_DRIVE_SCREEN
	ret nz

	call FDD_INSTALL_PROMPT_HOOK
	call FUNCTION_FDD_CONSOLE
	call FDD_RESTORE_PROMPT_HOOK
	jp @@SEL_LOOP



; ----------------------------------------------------------
; Shared: Scans DRVTBL ($FB21) and builds FDD_DRIVE_LIST
; Output: FDD_TOTAL_DRIVES (0..8), FDD_DRIVE_LIST populated
; ----------------------------------------------------------
FDD_SCAN_DRVTBL:

	xor a
	ld [(NGN_RAM_BUFFER + FDD_TOTAL_DRIVES)], a

	ld hl, $FB21						; [DRVTBL] (4 entries x 2 bytes)
	ld de, (NGN_RAM_BUFFER + FDD_DRIVE_LIST)
	ld b, 4
	ld c, 0								; Global drive index (0=A:, 1=B:, ...)

	@@CTRL_LOOP:
		push bc
		ld a, [hl]						; Number of drives on this controller
		inc hl
		ld b, a
		ld a, [hl]						; Controller Slot ID (ExxxSSPP)
		inc hl

		push hl
		ld l, a							; L = Slot ID
		ld a, b
		or a
		jr z, @@NEXT_CTRL

		ld h, 0							; H = Local drive index (0..n-1)
		@@DRV_LOOP:
			ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_DRIVES)]
			cp FDDTEST_MAX_DRIVES
			jr nc, @@DRV_CAP

			; Store [GlobalIdx, SlotID, LocalIdx]
			ld a, c
			ld [de], a
			inc de
			ld a, l
			ld [de], a
			inc de
			ld a, h
			ld [de], a
			inc de

			ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_DRIVES)]
			inc a
			ld [(NGN_RAM_BUFFER + FDD_TOTAL_DRIVES)], a

			inc c
			inc h
			djnz @@DRV_LOOP

		@@DRV_CAP:
		@@NEXT_CTRL:
		pop hl
		pop af							; Restore B (controller loop) while keeping C
		ld b, a
		djnz @@CTRL_LOOP

	ret



; ----------------------------------------------------------
; Shared: Interactive Drive Selector Screen
; Input: HL = title string pointer
; Output: Z=1 if drive selected (FDD_SEL_* set), Z=0 if cancelled
; ----------------------------------------------------------
FDD_SELECT_DRIVE_SCREEN:

	push hl
	call NGN_TEXT_CLS
	call $0041							; [DISSCR]

	pop hl
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT

	ld hl, $0104
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_SEL_HEADER
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT

	call FDD_SCAN_DRVTBL

	ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_DRIVES)]
	or a
	jr nz, @@LIST_DRIVES

	ld hl, $0207
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_NO_DRIVES
	call NGN_TEXT_PRINT
	jp @@DRAW_FOOTER

	@@LIST_DRIVES:
	ld b, a
	ld c, 0
	ld hl, (NGN_RAM_BUFFER + FDD_DRIVE_LIST)
	@@PRINT_LOOP:
		push bc							; Save B=remaining, C=row index
		push hl							; Save entry ptr [GlobalIdx, SlotID, LocalIdx]

		ld a, FDDTEST_SEL_Y_START
		add a, c
		ld [(NGN_RAM_BUFFER + FDD_TEMP_VAL)], a

		; Col 4: Drive letter ("A:")
		ld l, a
		ld h, 4
		call NGN_TEXT_POSITION
		pop hl
		push hl
		ld a, [hl]						; Global drive index
		add a, $41						; 'A'..'H'
		call $00A2
		ld a, $3A						; ':'
		call $00A2

		; Col 12: Controller Slot ("P-S")
		ld a, [(NGN_RAM_BUFFER + FDD_TEMP_VAL)]
		ld l, a
		ld h, 12
		call NGN_TEXT_POSITION
		pop hl
		push hl
		inc hl
		ld a, [hl]						; Slot ID (ExxxSSPP)
		push af
		and $03
		add a, $30
		call $00A2
		ld a, $2D						; '-'
		call $00A2
		pop af
		srl a
		srl a
		and $03
		add a, $30
		call $00A2

		; Col 20: Local unit ("UNIT n")
		ld a, [(NGN_RAM_BUFFER + FDD_TEMP_VAL)]
		ld l, a
		ld h, 20
		call NGN_TEXT_POSITION
		ld hl, TEXT_FDD_SEL_UNIT
		call NGN_TEXT_PRINT
		pop hl
		push hl
		inc hl
		inc hl
		ld a, [hl]						; Local drive index
		add a, $30
		call $00A2

		pop hl
		ld de, FDDTEST_DRV_ENTRY_SIZE
		add hl, de
		pop bc
		inc c
		djnz @@PRINT_LOOP

	@@DRAW_FOOTER:
	ld hl, $0116
	call NGN_TEXT_POSITION
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT
	ld hl, $0117
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_SEL_HELP
	call NGN_TEXT_PRINT

	xor a
	ld [(NGN_RAM_BUFFER + FDD_SEL_DRIVE)], a
	ld [(NGN_RAM_BUFFER + FDD_SEL_OLD)], a

	ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_DRIVES)]
	or a
	jr z, @@ENABLE_SCR
	call @@PRINT_CURSOR

	@@ENABLE_SCR:
	call $0044							; [ENASCR]

	@@LOOP:
		call FUNCTION_SYSTEM_HID_READ

		ld a, [SYSKEY_CANCEL]
		and $02
		jr z, @@CHK_HAS_DRV
		ld a, 1
		or a							; Z = 0 (cancelled)
		ret

		@@CHK_HAS_DRV:
		ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_DRIVES)]
		or a
		jr z, @@WAIT_VSYNC

		; Up
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@CHK_DOWN
		ld a, [(NGN_RAM_BUFFER + FDD_SEL_DRIVE)]
		or a
		jr z, @@CHK_ACCEPT
		dec a
		jr @@UPDATE_CURSOR

		; Down
		@@CHK_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@CHK_ACCEPT
		ld a, [(NGN_RAM_BUFFER + FDD_SEL_DRIVE)]
		inc a
		ld b, a
		ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_DRIVES)]
		cp b
		jr z, @@CHK_ACCEPT
		jr c, @@CHK_ACCEPT
		ld a, b

		@@UPDATE_CURSOR:
		ld [(NGN_RAM_BUFFER + FDD_SEL_DRIVE)], a
		call @@PRINT_CURSOR

		; Accept
		@@CHK_ACCEPT:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr z, @@WAIT_VSYNC

		; Load selected drive details
		ld a, [(NGN_RAM_BUFFER + FDD_SEL_DRIVE)]
		ld b, a
		add a, a
		add a, b						; idx * 3
		ld d, 0
		ld e, a
		ld hl, (NGN_RAM_BUFFER + FDD_DRIVE_LIST)
		add hl, de
		ld a, [hl]
		add a, $41
		ld [(NGN_RAM_BUFFER + FDD_DRIVE_LETTER)], a
		inc hl
		ld a, [hl]
		ld [(NGN_RAM_BUFFER + FDD_SEL_SLOT)], a
		inc hl
		ld a, [hl]
		ld [(NGN_RAM_BUFFER + FDD_SEL_LOCAL)], a

		xor a							; Z = 1 (selected)
		ret

		@@WAIT_VSYNC:
		call NGN_SYSTEM_WAIT_VSYNC
		jp @@LOOP


	@@PRINT_CURSOR:
		ld hl, (NGN_RAM_BUFFER + FDD_SEL_DRIVE)
		ld bc, ($0200 + FDDTEST_SEL_Y_START)
		jp UI_DRAW_LIST_CURSOR



; ----------------------------------------------------------
; 6. Floppy Drive Diagnostic Console
; ----------------------------------------------------------
FUNCTION_FDD_CONSOLE:

	ld a, 1
	ld [(NGN_RAM_BUFFER + FDD_MENU_OPT)], a
	ld [(NGN_RAM_BUFFER + FDD_MENU_OLD)], a

	ld a, $F9
	ld [(NGN_RAM_BUFFER + FDD_MEDIA_ID)], a
	ld hl, 1440
	ld [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)], hl
	ld hl, 9
	ld [(NGN_RAM_BUFFER + FDD_SECS_PER_TRK)], hl
	ld a, 2
	ld [(NGN_RAM_BUFFER + FDD_NUM_HEADS)], a

	call NGN_TEXT_CLS
	call $0041							; [DISSCR]

	call FDD_DRAW_FRAME

	; Patch Drive Letter & Controller Slot in Header (Row 2)
	ld hl, $1502						; Col 21, Row 2
	call NGN_TEXT_POSITION
	ld a, [(NGN_RAM_BUFFER + FDD_DRIVE_LETTER)]
	call $00A2

	ld hl, $1E02						; Col 30, Row 2
	call NGN_TEXT_POSITION
	ld a, [(NGN_RAM_BUFFER + FDD_SEL_SLOT)]
	and $03
	add a, $30
	call $00A2
	ld a, $2D
	call $00A2
	ld a, [(NGN_RAM_BUFFER + FDD_SEL_SLOT)]
	srl a
	srl a
	and $03
	add a, $30
	call $00A2

	call @@PRINT_CURSOR
	call $0044							; [ENASCR]

	@@LOOP:

		call FUNCTION_SYSTEM_HID_READ
		call SFX_FUNCTION_UPDATE

		ld a, [SYSKEY_CANCEL]
		and $02
		jp nz, @@EXIT

		; Cursor Up
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@CHK_DOWN
		ld a, [(NGN_RAM_BUFFER + FDD_MENU_OPT)]
		dec a
		cp FDDTEST_CONS_FIRST_OPT
		jr nz, @@UPDATE_CURSOR
		ld a, (FDDTEST_CONS_FIRST_OPT + 1)
		jr @@UPDATE_CURSOR

		; Cursor Down
		@@CHK_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@CHK_RUN
		ld a, [(NGN_RAM_BUFFER + FDD_MENU_OPT)]
		inc a
		cp FDDTEST_CONS_LAST_OPT
		jr nz, @@UPDATE_CURSOR
		ld a, (FDDTEST_CONS_LAST_OPT - 1)

		@@UPDATE_CURSOR:
		ld [(NGN_RAM_BUFFER + FDD_MENU_OPT)], a
		call @@PRINT_CURSOR

		; Accept runs selected test
		@@CHK_RUN:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr z, @@WAIT_VSYNC

		ld a, [(NGN_RAM_BUFFER + FDD_MENU_OPT)]
		cp 1
		jr nz, @@CHK_OPT2
		call FDD_TEST_DSKCHG
		jr @@WAIT_VSYNC

		@@CHK_OPT2:
		cp 2
		jr nz, @@CHK_OPT3
		call FDD_TEST_SEEK_READ
		jr @@WAIT_VSYNC

		@@CHK_OPT3:
		call FDD_TEST_WRITE_VERIFY

		@@WAIT_VSYNC:
		call NGN_SYSTEM_WAIT_VSYNC
		jp @@LOOP


	@@EXIT:
	jp SFX_FUNCTION_CLOSE


	@@PRINT_CURSOR:
		ld hl, (NGN_RAM_BUFFER + FDD_MENU_OPT)
		ld bc, ($0300 + FDDTEST_CONS_ITEM_START - 1)
		jp UI_DRAW_LIST_CURSOR



; ----------------------------------------------------------
; Test 1: Disk Change Sensor (DSKCHG $4013)
; ----------------------------------------------------------
FDD_TEST_DSKCHG:

	call FDD_CLEAR_STEPS
	ld hl, TEXT_FDD_ST_RUNNING
	call FDD_PRINT_STATUS
	ld hl, TEXT_FDD_CODE_NONE
	call FDD_PRINT_CODE_TEXT

	call FDD_CALL_DSKCHG
	jr c, @@CHG_ERR

	ld a, b
	ld [(NGN_RAM_BUFFER + FDD_CHG_STATE)], a
	push bc
	ld hl, $0C0B						; Col 12, Row 11 (STEP 1)
	call NGN_TEXT_POSITION
	pop bc
	ld a, b
	cp 1
	jr nz, @@CHK_ZERO
	ld hl, TEXT_FDD_CHG_SAME
	jr @@PRINT_RES
	@@CHK_ZERO:
	or a
	jr nz, @@IS_CHANGED
	ld hl, TEXT_FDD_CHG_UNKNOWN
	jr @@PRINT_RES
	@@IS_CHANGED:
	ld hl, TEXT_FDD_CHG_CHANGED

	@@PRINT_RES:
	call NGN_TEXT_PRINT
	ld hl, TEXT_FDD_ST_OK
	call FDD_PRINT_STATUS
	ld hl, TEXT_FDD_CODE_NONE
	call FDD_PRINT_CODE_TEXT
	jp SFX_FUNCTION_PLAY_PING

	@@CHG_ERR:
	ld [(NGN_RAM_BUFFER + FDD_LAST_ERR)], a
	ld hl, $0C0B
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_FAIL_TAG
	call NGN_TEXT_PRINT
	ld hl, TEXT_FDD_ST_ERR
	call FDD_PRINT_STATUS
	ld a, [(NGN_RAM_BUFFER + FDD_LAST_ERR)]
	call FDD_PRINT_ERR_CODE_LINE
	jp SFX_FUNCTION_PLAY_PONG



; ----------------------------------------------------------
; Test 2: Non-destructive Seek + Read (Track 0 -> Mid -> Out -> 0)
; ----------------------------------------------------------
FDD_TEST_SEEK_READ:

	call FDD_CLEAR_STEPS
	ld hl, TEXT_FDD_ST_RUNNING
	call FDD_PRINT_STATUS
	ld hl, TEXT_FDD_CODE_NONE
	call FDD_PRINT_CODE_TEXT

	; Step 1: Read Sector 0 & detect floppy geometry
	ld hl, $0C0B						; Row 11
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_SEEK_T0
	call NGN_TEXT_PRINT
	ld bc, $0000
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_FDD_CLOSE_PAREN
	call NGN_TEXT_PRINT

	call FDD_READ_GEOMETRY
	jp c, @@FAIL_STEP1

	ld hl, TEXT_FDD_OK_TAG
	call NGN_TEXT_PRINT
	call FDD_UPDATE_MEDIA_HDR

	; Step 2: Middle track (TOTAL_SECS / 2)
	ld hl, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	srl h
	rr l
	ld [(NGN_RAM_BUFFER + FDD_CURR_SEC)], hl

	ld hl, $0C0C						; Row 12
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_SEEK_TM
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + FDD_CURR_SEC)]
	ld c, a
	ld a, [(NGN_RAM_BUFFER + FDD_CURR_SEC + 1)]
	ld b, a
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_FDD_CLOSE_PAREN
	call NGN_TEXT_PRINT

	ld b, 1
	ld de, [(NGN_RAM_BUFFER + FDD_CURR_SEC)]
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
	call FDD_CALL_DSKIO_READ
	jp c, @@FAIL_STEP

	ld hl, TEXT_FDD_OK_TAG
	call NGN_TEXT_PRINT

	; Step 3: Outer track (TOTAL_SECS - SECS_PER_TRK * NUM_HEADS)
	ld hl, [(NGN_RAM_BUFFER + FDD_SECS_PER_TRK)]
	ld a, [(NGN_RAM_BUFFER + FDD_NUM_HEADS)]
	cp 2
	jr nz, @@HEADS_1
	add hl, hl
	@@HEADS_1:
	ex de, hl
	ld hl, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	or a
	sbc hl, de
	jr nc, @@OUT_OK
	ld hl, $0000
	@@OUT_OK:
	ld [(NGN_RAM_BUFFER + FDD_CURR_SEC)], hl

	ld hl, $0C0D						; Row 13
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_SEEK_TO
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + FDD_CURR_SEC)]
	ld c, a
	ld a, [(NGN_RAM_BUFFER + FDD_CURR_SEC + 1)]
	ld b, a
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_FDD_CLOSE_PAREN
	call NGN_TEXT_PRINT

	ld b, 1
	ld de, [(NGN_RAM_BUFFER + FDD_CURR_SEC)]
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
	call FDD_CALL_DSKIO_READ
	jp c, @@FAIL_STEP

	ld hl, TEXT_FDD_OK_TAG
	call NGN_TEXT_PRINT

	; Step 4: Return to Track 0 (Sector 0)
	ld hl, $0C0E						; Row 14
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_SEEK_RET
	call NGN_TEXT_PRINT
	ld bc, $0000
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_FDD_CLOSE_PAREN
	call NGN_TEXT_PRINT

	ld b, 1
	ld de, $0000
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
	call FDD_CALL_DSKIO_READ
	jp c, @@FAIL_STEP

	ld hl, TEXT_FDD_OK_TAG
	call NGN_TEXT_PRINT
	ld hl, TEXT_FDD_ST_OK
	call FDD_PRINT_STATUS
	ld hl, TEXT_FDD_CODE_NONE
	call FDD_PRINT_CODE_TEXT
	jp SFX_FUNCTION_PLAY_PING

	@@FAIL_STEP1:
	ld [(NGN_RAM_BUFFER + FDD_LAST_ERR)], a
	jr @@PRINT_FAIL_CONT

	@@FAIL_STEP:
	ld [(NGN_RAM_BUFFER + FDD_LAST_ERR)], a

	@@PRINT_FAIL_CONT:
	ld hl, TEXT_FDD_FAIL_TAG
	call NGN_TEXT_PRINT
	ld hl, TEXT_FDD_ST_ERR
	call FDD_PRINT_STATUS
	ld a, [(NGN_RAM_BUFFER + FDD_LAST_ERR)]
	call FDD_PRINT_ERR_CODE_LINE
	jp SFX_FUNCTION_PLAY_PONG



; ----------------------------------------------------------
; Test 3: Write + Verify on last logical sector (with confirmation)
; ----------------------------------------------------------
FDD_TEST_WRITE_VERIFY:

	ld hl, TEXT_FDD_ST_WARN_WR
	call FDD_PRINT_STATUS
	ld hl, TEXT_FDD_ST_WARN_CONF
	call FDD_PRINT_CODE_TEXT

	@@CONF_LOOP:
		call FUNCTION_SYSTEM_HID_READ
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr nz, @@CONFIRMED
		ld a, [SYSKEY_CANCEL]
		and $02
		jr nz, @@ABORT_WR
		call NGN_SYSTEM_WAIT_VSYNC
		jr @@CONF_LOOP

	@@ABORT_WR:
	ld hl, TEXT_FDD_ST_WR_ABORT
	call FDD_PRINT_STATUS
	ld hl, TEXT_FDD_CODE_NONE
	jp FDD_PRINT_CODE_TEXT

	@@CONFIRMED:
	call FDD_CLEAR_STEPS
	ld hl, TEXT_FDD_ST_RUNNING
	call FDD_PRINT_STATUS
	ld hl, TEXT_FDD_CODE_NONE
	call FDD_PRINT_CODE_TEXT

	; Detect geometry first (sector 0)
	call FDD_READ_GEOMETRY
	jp c, @@WR_STEP1_FAIL
	call FDD_UPDATE_MEDIA_HDR

	; Reject invalid / non-floppy volumes (TOTAL_SECS == 0 or > 2880)
	ld hl, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	ld a, h
	or l
	jr z, @@WR_BAD_GEOM
	ld de, 2881
	or a
	sbc hl, de
	jr nc, @@WR_BAD_GEOM

	; Target = TOTAL_SECS - 1 (last logical sector)
	ld hl, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	dec hl
	ld [(NGN_RAM_BUFFER + FDD_CURR_SEC)], hl
	jr @@WR_START_BK

	@@WR_BAD_GEOM:
	ld a, $0C							; Other error (invalid/non-floppy volume size)
	jp @@WR_STEP1_FAIL

	@@WR_START_BK:

	; Step 1: Backup target sector into FDD_SEC_BUF_A
	ld hl, $0C0B
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_WR_BK
	call NGN_TEXT_PRINT
	ld b, 1
	ld de, [(NGN_RAM_BUFFER + FDD_CURR_SEC)]
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
	call FDD_CALL_DSKIO_READ
	jr nc, @@BK_OK

	@@WR_STEP1_FAIL:
	ld [(NGN_RAM_BUFFER + FDD_LAST_ERR)], a
	ld hl, $0C0B
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_WR_BK
	call NGN_TEXT_PRINT
	ld hl, TEXT_FDD_FAIL_TAG
	call NGN_TEXT_PRINT
	jp @@WR_SHOW_ERR

	@@BK_OK:
	ld hl, TEXT_FDD_OK_TAG
	call NGN_TEXT_PRINT

	; Build 512-byte pattern in FDD_SEC_BUF_B
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_B)
	ld bc, 512
	ld d, 0
	@@PAT_LOOP:
		ld a, d
		xor $55
		ld [hl], a
		inc d
		inc hl
		dec bc
		ld a, b
		or c
		jr nz, @@PAT_LOOP

	; Step 2: Write pattern from FDD_SEC_BUF_B
	ld hl, $0C0C
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_WR_WR
	call NGN_TEXT_PRINT
	ld b, 1
	ld de, [(NGN_RAM_BUFFER + FDD_CURR_SEC)]
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_B)
	call FDD_CALL_DSKIO_WRITE
	jr nc, @@WR_OK

	ld [(NGN_RAM_BUFFER + FDD_LAST_ERR)], a
	ld hl, TEXT_FDD_FAIL_TAG
	call NGN_TEXT_PRINT
	jp @@WR_SHOW_ERR

	@@WR_OK:
	ld hl, TEXT_FDD_OK_TAG
	call NGN_TEXT_PRINT

	; Step 3: Read back into FDD_SEC_BUF_C and compare
	ld hl, $0C0D
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_WR_VR
	call NGN_TEXT_PRINT

	; Pre-clear FDD_SEC_BUF_C
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_C)
	ld de, (NGN_RAM_BUFFER + FDD_SEC_BUF_C + 1)
	ld bc, 511
	xor a
	ld [hl], a
	ldir

	ld b, 1
	ld de, [(NGN_RAM_BUFFER + FDD_CURR_SEC)]
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_C)
	call FDD_CALL_DSKIO_READ
	jr nc, @@CMP_SEC

	ld [(NGN_RAM_BUFFER + FDD_LAST_ERR)], a
	ld hl, TEXT_FDD_FAIL_TAG
	call NGN_TEXT_PRINT
	call @@TRY_RESTORE
	jp @@WR_SHOW_ERR

	@@CMP_SEC:
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_B)
	ld de, (NGN_RAM_BUFFER + FDD_SEC_BUF_C)
	ld bc, 512
	@@CMP_LOOP:
		ld a, [de]
		cp [hl]
		jr nz, @@MISMATCH
		inc hl
		inc de
		dec bc
		ld a, b
		or c
		jr nz, @@CMP_LOOP

	ld hl, TEXT_FDD_OK_TAG
	call NGN_TEXT_PRINT

	; Step 4: Restore original sector from FDD_SEC_BUF_A
	call @@TRY_RESTORE
	jr c, @@WR_SHOW_ERR

	ld hl, TEXT_FDD_ST_OK
	call FDD_PRINT_STATUS
	ld hl, TEXT_FDD_CODE_NONE
	call FDD_PRINT_CODE_TEXT
	jp SFX_FUNCTION_PLAY_PING

	@@MISMATCH:
	ld hl, TEXT_FDD_FAIL_TAG
	call NGN_TEXT_PRINT
	call @@TRY_RESTORE
	jr c, @@WR_SHOW_ERR
	ld hl, TEXT_FDD_ST_VER_ERR
	call FDD_PRINT_STATUS
	jp SFX_FUNCTION_PLAY_PONG

	@@WR_SHOW_ERR:
	ld hl, TEXT_FDD_ST_ERR
	call FDD_PRINT_STATUS
	ld a, [(NGN_RAM_BUFFER + FDD_LAST_ERR)]
	call FDD_PRINT_ERR_CODE_LINE
	jp SFX_FUNCTION_PLAY_PONG

	@@TRY_RESTORE:
	ld hl, $0C0E
	call NGN_TEXT_POSITION
	ld hl, TEXT_FDD_WR_RS
	call NGN_TEXT_PRINT
	ld b, 1
	ld de, [(NGN_RAM_BUFFER + FDD_CURR_SEC)]
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
	call FDD_CALL_DSKIO_WRITE
	jr c, @@RS_FAIL
	ld hl, TEXT_FDD_OK_TAG
	call NGN_TEXT_PRINT
	xor a								; Carry = 0
	ret
	@@RS_FAIL:
	ld [(NGN_RAM_BUFFER + FDD_LAST_ERR)], a
	ld hl, TEXT_FDD_FAIL_TAG
	call NGN_TEXT_PRINT
	scf
	ret



; ----------------------------------------------------------
; Shared Low-Level Disk-ROM Callers (CALSLT $001C)
; ----------------------------------------------------------

; Calls DSKCHG ($4013) on selected controller & local drive
; Output: Carry=0 (B=1 same, 0 unknown, $FF changed), Carry=1 (A=err)
; Suppresses Disk-ROM "Insert diskette..." prompt via H.PROM ($F24F)
FDD_INSTALL_PROMPT_HOOK:

	di
	ld hl, $F24F
	ld de, (NGN_RAM_BUFFER + FDD_PROM_BACKUP)
	ld bc, 3
	ldir

	ld hl, (NGN_RAM_BUFFER + FDD_PROM_STUB)
	ld [hl], $33						; INC SP (discard PROMPT return addr LSB)
	inc hl
	ld [hl], $33						; INC SP (discard PROMPT return addr MSB)
	inc hl
	ld [hl], $C9						; RET preserving all registers and flags

	ld hl, $F24F
	ld [hl], $C3						; JP FDD_PROM_STUB
	inc hl
	ld de, (NGN_RAM_BUFFER + FDD_PROM_STUB)
	ld [hl], e
	inc hl
	ld [hl], d
	ei
	ret


; Restores original H.PROM ($F24F) 3-byte hook
FDD_RESTORE_PROMPT_HOOK:

	di
	ld hl, (NGN_RAM_BUFFER + FDD_PROM_BACKUP)
	ld de, $F24F
	ld bc, 3
	ldir
	ei
	ret


FDD_CALL_DSKCHG:

	ld a, [(NGN_RAM_BUFFER + FDD_SEL_SLOT)]
	ld d, a
	ld e, 0
	push de
	pop iy								; IYh = Controller Slot ID
	ld a, [(NGN_RAM_BUFFER + FDD_MEDIA_ID)]
	ld b, a
	ld c, a
	ld a, [(NGN_RAM_BUFFER + FDD_SEL_LOCAL)]
	ld hl, (NGN_RAM_BUFFER + FDD_DPB_BUF)
	ld ix, $4013						; [DSKCHG]
	call $001C							; [CALSLT]
	ei
	ret


; Calls DSKIO ($4010) READ (Carry=0)
; Input: B = sector count, DE = logical sector, HL = Page 3 RAM buffer
; Output: Carry=0 OK, Carry=1 error (A=code)
FDD_CALL_DSKIO_READ:

	push hl
	push de
	push bc
	ld a, [(NGN_RAM_BUFFER + FDD_SEL_SLOT)]
	ld d, a
	ld e, 0
	push de
	pop iy								; IYh = Controller Slot ID
	pop bc
	ld a, [(NGN_RAM_BUFFER + FDD_MEDIA_ID)]
	ld c, a
	ld a, [(NGN_RAM_BUFFER + FDD_SEL_LOCAL)]
	pop de
	pop hl
	ld ix, $4010						; [DSKIO]
	or a								; Carry = 0 (READ)
	call $001C							; [CALSLT]
	ei
	ret


; Calls DSKIO ($4010) WRITE (Carry=1)
; Input: B = sector count, DE = logical sector, HL = Page 3 RAM buffer
; Output: Carry=0 OK, Carry=1 error (A=code)
FDD_CALL_DSKIO_WRITE:

	push hl
	push de
	push bc
	ld a, [(NGN_RAM_BUFFER + FDD_SEL_SLOT)]
	ld d, a
	ld e, 0
	push de
	pop iy								; IYh = Controller Slot ID
	pop bc
	ld a, [(NGN_RAM_BUFFER + FDD_MEDIA_ID)]
	ld c, a
	ld a, [(NGN_RAM_BUFFER + FDD_SEL_LOCAL)]
	pop de
	pop hl
	ld ix, $4010						; [DSKIO]
	scf									; Carry = 1 (WRITE)
	call $001C							; [CALSLT]
	ei
	ret



; ----------------------------------------------------------
; Shared: Reads Sector 0 and parses BPB disk geometry
; Output: Carry=0 if readable (FDD_* updated), Carry=1 on read error (A=err)
; ----------------------------------------------------------
FDD_READ_GEOMETRY:

	; Default 720KB geometry
	ld a, $F9
	ld [(NGN_RAM_BUFFER + FDD_MEDIA_ID)], a
	ld hl, 1440
	ld [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)], hl
	ld hl, 9
	ld [(NGN_RAM_BUFFER + FDD_SECS_PER_TRK)], hl
	ld a, 2
	ld [(NGN_RAM_BUFFER + FDD_NUM_HEADS)], a

	ld b, 1
	ld de, $0000
	ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
	call FDD_CALL_DSKIO_READ
	jr nc, @@PARSE_BPB

	; Retry Sector 0 with alternative media descriptors ($F8, $F0, $FD)
	ld ix, FDD_MEDIA_FALLBACK
	ld b, 3
	@@RETRY_MEDIA:
		push bc
		push ix
		ld a, [ix+0]
		ld [(NGN_RAM_BUFFER + FDD_MEDIA_ID)], a
		ld b, 1
		ld de, $0000
		ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
		call FDD_CALL_DSKIO_READ
		pop ix
		pop bc
		jr nc, @@PARSE_BPB
		inc ix
		djnz @@RETRY_MEDIA
	ret									; Preserves Carry=1 and error code in A

	@@PARSE_BPB:
	; Check BPB media byte at offset $15 ($F0 or $F8..$FF)
	ld a, [(NGN_RAM_BUFFER + FDD_SEC_BUF_A + $15)]
	cp $F0
	jr z, @@VALID_BPB
	cp $F8
	jr nc, @@VALID_BPB

	; Non-FAT boot sector: keep 720KB defaults
	ld a, $F9
	ld [(NGN_RAM_BUFFER + FDD_MEDIA_ID)], a
	xor a								; Carry = 0
	ret

	@@VALID_BPB:
	ld [(NGN_RAM_BUFFER + FDD_MEDIA_ID)], a

	; Verify 512 bytes/sector (BPB offset $0B-$0C == $0200)
	ld hl, [(NGN_RAM_BUFFER + FDD_SEC_BUF_A + $0B)]
	ld de, 512
	or a
	sbc hl, de
	jr z, @@BPS_OK
	ld a, $0C							; Other error (unsupported sector size)
	scf
	ret
	@@BPS_OK:

	; Total sectors (16-bit LE at offset $13-$14)
	ld hl, [(NGN_RAM_BUFFER + FDD_SEC_BUF_A + $13)]
	ld [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)], hl

	; Sectors per track (offset $18-$19, sanity 1..32)
	ld hl, [(NGN_RAM_BUFFER + FDD_SEC_BUF_A + $18)]
	ld a, h
	or a
	jr nz, @@KEEP_SPT
	ld a, l
	or a
	jr z, @@KEEP_SPT
	cp 33
	jr nc, @@KEEP_SPT
	ld [(NGN_RAM_BUFFER + FDD_SECS_PER_TRK)], hl
	@@KEEP_SPT:

	; Heads (offset $1A-$1B, sanity 1..2)
	ld hl, [(NGN_RAM_BUFFER + FDD_SEC_BUF_A + $1A)]
	ld a, h
	or a
	jr nz, @@CHK_HEAD_MEDIA
	ld a, l
	cp 1
	jr z, @@STORE_HEADS
	cp 2
	jr z, @@STORE_HEADS

	@@CHK_HEAD_MEDIA:
	ld a, [(NGN_RAM_BUFFER + FDD_MEDIA_ID)]
	cp $F8
	jr z, @@SINGLE_HEAD
	cp $FC
	jr z, @@SINGLE_HEAD
	cp $FE
	jr z, @@SINGLE_HEAD
	ld a, 2
	jr @@STORE_HEADS
	@@SINGLE_HEAD:
	ld a, 1
	@@STORE_HEADS:
	ld [(NGN_RAM_BUFFER + FDD_NUM_HEADS)], a

	xor a								; Carry = 0
	ret



; ----------------------------------------------------------
; Shared UI & Formatting Helpers
; ----------------------------------------------------------

FDD_DRAW_FRAME:
	call UI_BOX_ROW_TOP
	ld b, 1
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 1
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 3
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 5
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 2
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_BOT
	ld hl, TEXT_FDD_FOOTER
	call NGN_TEXT_PRINT
	ld hl, FDD_FRAME_LABELS
	jp UI_PRINT_LABEL_LIST

FDD_FRAME_LABELS:
	db	3, 2
	dw	TEXT_FDD_HDR_TITLE
	db	3, 4
	dw	TEXT_FDD_HDR_TESTS
	db	5, 6
	dw	TEXT_FDD_OPT_1
	db	5, 7
	dw	TEXT_FDD_OPT_2
	db	5, 8
	dw	TEXT_FDD_OPT_3
	db	3, 10
	dw	TEXT_FDD_LBL_MEDIA
	db	3, 11
	dw	TEXT_FDD_LBL_STEP1
	db	3, 12
	dw	TEXT_FDD_LBL_STEP2
	db	3, 13
	dw	TEXT_FDD_LBL_STEP3
	db	3, 14
	dw	TEXT_FDD_LBL_STEP4
	db	3, 16
	dw	TEXT_FDD_LBL_STAT
	db	3, 17
	dw	TEXT_FDD_LBL_CODE
	db	0


FDD_CLEAR_STEPS:
	ld b, 4
	ld l, 11
	@@LOOP:
		push bc
		push hl
		ld h, $0C						; Col 12
		call NGN_TEXT_POSITION
		ld b, 27
		call UI_PRINT_SPACES
		pop hl
		pop bc
		inc l
		djnz @@LOOP
	ret


FDD_PRINT_STATUS:
	ld e, 16
	jr FDD_PRINT_FIELD_27

FDD_PRINT_CODE_TEXT:
	ld e, 17

FDD_PRINT_FIELD_27:
	ld d, $0C
	ld b, 27
	jp UI_PRINT_FIELD


FDD_PRINT_ERR_CODE_LINE:
	push af
	ld hl, $0C11
	call NGN_TEXT_POSITION
	ld b, 27
	call UI_PRINT_SPACES
	ld hl, $0C11
	call NGN_TEXT_POSITION
	pop af
	; Fall through into shared FDD_PRINT_ERR_DESC


; Prints "$XX (DESCRIPTION)" for DSKIO/DSKCHG error code A
FDD_PRINT_ERR_DESC:
	push af
	ld a, $24							; '$'
	call $00A2
	pop af
	push af
	call UI_PRINT_HEX_BYTE
	ld a, $20
	call $00A2
	ld a, $28							; '('
	call $00A2
	pop af
	call FDD_GET_ERR_TEXT
	call NGN_TEXT_PRINT
	ld a, $29							; ')'
	jp $00A2


; Returns pointer in HL for MSX-DOS 1 error code A ($00..$0C)
FDD_GET_ERR_TEXT:
	bit 0, a
	jr nz, @@OTHER
	cp $0D
	jr nc, @@OTHER
	ld d, 0
	ld e, a
	ld hl, FDD_ERR_TEXT_TABLE
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	ex de, hl
	ret
	@@OTHER:
	ld hl, TEXT_FDD_ERR_0C
	ret


FDD_UPDATE_MEDIA_HDR:
	ld hl, $0C0A						; Col 12, Row 10
	call NGN_TEXT_POSITION
	ld b, 10
	call UI_PRINT_SPACES
	ld hl, $0C0A
	call NGN_TEXT_POSITION
	call FDD_GET_MEDIA_STR
	call NGN_TEXT_PRINT

	ld hl, $1E0A						; Col 30, Row 10
	call NGN_TEXT_POSITION
	ld b, 9
	call UI_PRINT_SPACES
	ld hl, $1E0A
	call NGN_TEXT_POSITION
	ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	ld c, a
	ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS + 1)]
	ld b, a
	jp NGN_TEXT_PRINT_INTEGER


FDD_GET_MEDIA_STR:
	ld a, [(NGN_RAM_BUFFER + FDD_MEDIA_ID)]
	cp $F0
	jr nz, @@CHK_F9
	ld hl, TEXT_FDD_MEDIA_144
	ret
	@@CHK_F9:
	cp $F9
	jr nz, @@CHK_F8
	ld hl, TEXT_FDD_MEDIA_720
	ret
	@@CHK_F8:
	cp $F8
	jr nz, @@CHK_FD
	ld hl, TEXT_FDD_MEDIA_360
	ret
	@@CHK_FD:
	cp $FD
	jr nz, @@CHK_FF
	ld hl, TEXT_FDD_MEDIA_360D
	ret
	@@CHK_FF:
	cp $FF
	jr nz, @@CHK_FC
	ld hl, TEXT_FDD_MEDIA_320
	ret
	@@CHK_FC:
	cp $FC
	jr nz, @@CHK_FE
	ld hl, TEXT_FDD_MEDIA_180
	ret
	@@CHK_FE:
	cp $FE
	jr nz, @@IS_CUST
	ld hl, TEXT_FDD_MEDIA_160
	ret
	@@IS_CUST:
	ld hl, TEXT_FDD_MEDIA_CUST
	ret


FDD_MEDIA_FALLBACK:
	db	$F8, $F0, $FD

FDD_ERR_TEXT_TABLE:
	dw	TEXT_FDD_ERR_00
	dw	TEXT_FDD_ERR_02
	dw	TEXT_FDD_ERR_04
	dw	TEXT_FDD_ERR_06
	dw	TEXT_FDD_ERR_08
	dw	TEXT_FDD_ERR_0A
	dw	TEXT_FDD_ERR_0C



;***********************************************************
; End of file
;***********************************************************
FLOPPY_TEST_EOF: