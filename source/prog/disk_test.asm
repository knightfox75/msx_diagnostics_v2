;***********************************************************
;
;	MSX DIAGNOSTICS
;	Version 2.0.0
;	ASM Z80 MSX
;	Disk Surface Test (Sector-level SCANDISK with DEFRAG UI)
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; 7. Disk Test Mode Menu
; ----------------------------------------------------------
FUNCTION_DISK_TEST_MENU:

	; Disable H.KEYI patch so H.TIMI stops motor during Disk-ROM calls
	call NGN_SYSTEM_FD9A_PATCH_OFF

	@@MENU_REDRAW:
	ld a, 1
	ld [(NGN_RAM_BUFFER + FDD_MENU_OPT)], a
	ld [(NGN_RAM_BUFFER + FDD_MENU_OLD)], a

	call NGN_TEXT_CLS
	call $0041							; [DISSCR]

	call FUNCTION_MAIN_MENU_HEADER_PRINT
	ld hl, $0104
	call NGN_TEXT_POSITION
	ld hl, TEXT_DSK_MENU_TITLE
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT
	ld hl, TEXT_DSK_MENU_ITEMS
	call NGN_TEXT_PRINT
	ld hl, TEXT_DSK_MENU_INSTRUCTIONS
	call NGN_TEXT_PRINT
	ld hl, TEXT_MENU_CANCEL
	call NGN_TEXT_PRINT
	ld hl, TEXT_MENU_FOOTER
	call NGN_TEXT_PRINT

	call @@PRINT_MENU_CURSOR
	call $0044							; [ENASCR]

	@@LOOP:
		call FUNCTION_SYSTEM_HID_READ

		; Direct key 1 (Surface Read)
		ld a, [NGN_KEY_1]
		and $02
		jr z, @@CHK_KEY_2
		xor a							; DSKTEST_MODE_READ
		ld [(NGN_RAM_BUFFER + DSKTEST_MODE)], a
		call DSKTEST_DRIVE_LOOP
		jp @@MENU_REDRAW

		; Direct key 2 (R/W Verify)
		@@CHK_KEY_2:
		ld a, [NGN_KEY_2]
		and $02
		jr z, @@CHK_UP
		ld a, DSKTEST_MODE_RW
		ld [(NGN_RAM_BUFFER + DSKTEST_MODE)], a
		call DSKTEST_DRIVE_LOOP
		jp @@MENU_REDRAW

		; Cursor Up
		@@CHK_UP:
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@CHK_DOWN
		ld a, [(NGN_RAM_BUFFER + FDD_MENU_OPT)]
		dec a
		cp DSKTEST_MENU_FIRST_OPT
		jr nz, @@UPDATE_CURSOR
		ld a, (DSKTEST_MENU_FIRST_OPT + 1)
		jr @@UPDATE_CURSOR

		; Cursor Down
		@@CHK_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@CHK_ACCEPT
		ld a, [(NGN_RAM_BUFFER + FDD_MENU_OPT)]
		inc a
		cp DSKTEST_MENU_LAST_OPT
		jr nz, @@UPDATE_CURSOR
		ld a, (DSKTEST_MENU_LAST_OPT - 1)

		@@UPDATE_CURSOR:
		ld [(NGN_RAM_BUFFER + FDD_MENU_OPT)], a
		call @@PRINT_MENU_CURSOR

		; Accept
		@@CHK_ACCEPT:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr z, @@CHK_CANCEL
		ld a, [(NGN_RAM_BUFFER + FDD_MENU_OPT)]
		dec a
		ld [(NGN_RAM_BUFFER + DSKTEST_MODE)], a
		call DSKTEST_DRIVE_LOOP
		jp @@MENU_REDRAW

		; Cancel exits to Page 2 menu
		@@CHK_CANCEL:
		ld a, [SYSKEY_CANCEL]
		and $02
		jr nz, @@EXIT

		halt
		jp @@LOOP

	@@EXIT:
	jp NGN_SYSTEM_FD9A_PATCH_ON


	@@PRINT_MENU_CURSOR:
		ld hl, (NGN_RAM_BUFFER + FDD_MENU_OPT)
		ld bc, ($0200 + DSKTEST_MENU_ITEM_START - 1)
		jp UI_DRAW_LIST_CURSOR



; ----------------------------------------------------------
; Drive Selection Loop for Disk Surface Test
; ----------------------------------------------------------
DSKTEST_DRIVE_LOOP:

	@@SEL:
	ld hl, TEXT_DSK_SEL_TITLE
	call FDD_SELECT_DRIVE_SCREEN
	ret nz								; User cancelled

	call FDD_INSTALL_PROMPT_HOOK
	call FUNCTION_DISK_TEST_RUN
	call FDD_RESTORE_PROMPT_HOOK
	jr @@SEL



; ----------------------------------------------------------
; Runs Sector-Level DEFRAG Disk Surface Scan
; ----------------------------------------------------------
FUNCTION_DISK_TEST_RUN:

	; Confirm destructive R/W risk before touching disk
	ld a, [(NGN_RAM_BUFFER + DSKTEST_MODE)]
	or a
	jr z, @@READ_BOOT_INFO

	call NGN_TEXT_CLS
	call $0041							; [DISSCR]
	call FUNCTION_MAIN_MENU_HEADER_PRINT
	ld hl, $0108
	call NGN_TEXT_POSITION
	ld hl, TEXT_DSK_CONFIRM_RW
	call NGN_TEXT_PRINT
	call $0044							; [ENASCR]

	@@CONF_LOOP:
		call FUNCTION_SYSTEM_HID_READ
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr nz, @@READ_BOOT_INFO
		ld a, [SYSKEY_CANCEL]
		and $02
		ret nz
		halt
		jr @@CONF_LOOP

	; Read Sector 0 to detect floppy geometry
	@@READ_BOOT_INFO:
	call NGN_TEXT_CLS
	call $0041							; [DISSCR]
	call FUNCTION_MAIN_MENU_HEADER_PRINT
	ld hl, $0106
	call NGN_TEXT_POSITION
	ld hl, TEXT_DSK_READ_BOOT
	call NGN_TEXT_PRINT
	call $0044							; [ENASCR]

	call FDD_READ_GEOMETRY
	jr nc, @@CHK_SIZE

	; Boot sector unreadable
	ld [(NGN_RAM_BUFFER + FDD_LAST_ERR)], a
	ld hl, $0109
	call NGN_TEXT_POSITION
	ld hl, TEXT_DSK_BOOT_ERR
	call NGN_TEXT_PRINT
	ld hl, $040C
	call NGN_TEXT_POSITION
	ld a, [(NGN_RAM_BUFFER + FDD_LAST_ERR)]
	call FDD_PRINT_ERR_DESC
	jp DSKTEST_WAIT_KEY_ONLY

	; Reject non-floppy / > 1.44MB volumes (TOTAL_SECS == 0 or > 2880)
	@@CHK_SIZE:
	ld hl, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	ld a, h
	or l
	jr z, @@NON_FLOPPY
	ld de, 2881
	or a
	sbc hl, de
	jr c, @@INIT_SCAN

	@@NON_FLOPPY:
	ld hl, $0109
	call NGN_TEXT_POSITION
	ld hl, TEXT_DSK_NON_FLOPPY
	call NGN_TEXT_PRINT
	jp DSKTEST_WAIT_KEY_ONLY

	; Initialize scan state and DEFRAG grid scale
	@@INIT_SCAN:
	xor a
	ld [(NGN_RAM_BUFFER + DSKTEST_ERRORS_COUNT)], a
	ld [(NGN_RAM_BUFFER + DSKTEST_ERRORS_COUNT + 1)], a
	ld [(NGN_RAM_BUFFER + DSKTEST_ABORTED)], a
	ld [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_COUNT)], a
	ld [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_IDX)], a
	ld [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)], a
	ld [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC + 1)], a

	call DSKTEST_CONFIGURE_SCALE

	; Prebuild 512-byte pattern in FDD_SEC_BUF_B for R/W mode
	ld a, [(NGN_RAM_BUFFER + DSKTEST_MODE)]
	or a
	jr z, @@DRAW_UI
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

	; Draw DEFRAG UI
	@@DRAW_UI:
	call NGN_TEXT_CLS
	call $0041							; [DISSCR]

	; Row 1: Title, mode, drive and media
	ld hl, $0101
	call NGN_TEXT_POSITION
	ld hl, TEXT_DSK_RUN_TITLE
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + DSKTEST_MODE)]
	or a
	jr nz, @@HDR_RW
	ld hl, TEXT_DSK_RUN_READ
	jr @@HDR_MODE_DONE
	@@HDR_RW:
	ld hl, TEXT_DSK_RUN_RW
	@@HDR_MODE_DONE:
	call NGN_TEXT_PRINT
	ld hl, TEXT_DSK_RUN_DRV
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + FDD_DRIVE_LETTER)]
	call $00A2
	ld a, $3A							; ':'
	call $00A2
	ld a, $20
	call $00A2
	call FDD_GET_MEDIA_STR
	call NGN_TEXT_PRINT

	; Row 2: Separator
	ld hl, $0102
	call NGN_TEXT_POSITION
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT

	; Row 3: Sectors/cell and total sectors
	ld hl, $0103
	call NGN_TEXT_POSITION
	ld hl, TEXT_DSK_HDR_CELL
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + DSKTEST_SCALE_SECS)]
	ld c, a
	ld b, 0
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_DSK_HDR_SEC_TOT
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	ld c, a
	ld a, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS + 1)]
	ld b, a
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_DSK_HDR_SEC_END
	call NGN_TEXT_PRINT

	call UI_DRAW_DEFRAG_FRAME

	call DSKTEST_INIT_GRID
	call $0044							; [ENASCR]


	; ----------------------------------------------------------
	; Main scan loop over DEFRAG cells
	; ----------------------------------------------------------
	xor a
	ld [(NGN_RAM_BUFFER + DSKTEST_CURR_CELL)], a
	ld [(NGN_RAM_BUFFER + DSKTEST_CURR_CELL + 1)], a

	@@CELL_LOOP:

		ld hl, [(NGN_RAM_BUFFER + DSKTEST_CURR_CELL)]
		ld de, [(NGN_RAM_BUFFER + DSKTEST_TOTAL_CELLS)]
		or a
		sbc hl, de
		jp nc, @@SCAN_FINISHED

		xor a
		ld [(NGN_RAM_BUFFER + DSKTEST_CELL_HAS_ERR)], a

		ld a, DSKTEST_CHAR_TESTING
		call DSKTEST_DRAW_CURRENT_CELL

		call DSKTEST_SCAN_CURRENT_CELL

		ld a, [(NGN_RAM_BUFFER + DSKTEST_CELL_HAS_ERR)]
		or a
		jr nz, @@MARK_ERR
		ld a, DSKTEST_CHAR_OK
		call DSKTEST_DRAW_CURRENT_CELL
		jr @@POLL_ABORT

		@@MARK_ERR:
		ld a, DSKTEST_CHAR_ERROR
		call DSKTEST_DRAW_CURRENT_CELL
		call DSKTEST_PRINT_ERR_COUNT
		call DSKTEST_PRINT_ERR_LOG

		@@POLL_ABORT:
		call FUNCTION_SYSTEM_HID_READ
		ld a, [SYSKEY_CANCEL]
		and $02
		jr z, @@NEXT_CELL

		ld a, 1
		ld [(NGN_RAM_BUFFER + DSKTEST_ABORTED)], a
		jr @@SCAN_FINISHED

		@@NEXT_CELL:
		ld hl, [(NGN_RAM_BUFFER + DSKTEST_CURR_CELL)]
		inc hl
		ld [(NGN_RAM_BUFFER + DSKTEST_CURR_CELL)], hl
		jp @@CELL_LOOP


	; ----------------------------------------------------------
	; Completion summary
	; ----------------------------------------------------------
	@@SCAN_FINISHED:
	ld bc, [(NGN_RAM_BUFFER + DSKTEST_ERRORS_COUNT)]
	ld a, [(NGN_RAM_BUFFER + DSKTEST_ABORTED)]
	jp UI_DEFRAG_FINISH



; ----------------------------------------------------------
; Waits for ACCEPT or CANCEL on error banner
; ----------------------------------------------------------
DSKTEST_WAIT_KEY_ONLY:

	ld hl, $0118
	call NGN_TEXT_POSITION
	ld hl, TEXT_SYSTEM_INFO_EXIT
	call NGN_TEXT_PRINT

	@@LOOP:
		call FUNCTION_SYSTEM_HID_READ
		ld a, [SYSKEY_ACCEPT]
		and $02
		ret nz
		ld a, [SYSKEY_CANCEL]
		and $02
		ret nz
		halt
		jr @@LOOP



; ----------------------------------------------------------
; Computes DSKTEST_SCALE_SECS and DSKTEST_TOTAL_CELLS (<=256)
; Aligns 1 cell = 1 physical track-side when possible
; ----------------------------------------------------------
DSKTEST_CONFIGURE_SCALE:

	ld a, [(NGN_RAM_BUFFER + FDD_SECS_PER_TRK)]
	ld e, a								; Candidate sectors per cell

	@@TRY_SCALE:
	ld d, 0
	ld hl, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	ld bc, $0000						; BC = ceil(TOTAL_SECS / E)
	@@DIV_LOOP:
		ld a, h
		or l
		jr z, @@DIV_DONE
		inc bc
		or a
		sbc hl, de
		jr nc, @@DIV_LOOP

	@@DIV_DONE:
	; Check if BC <= 256 ($0100)
	ld a, b
	or a
	jr z, @@SCALE_OK
	cp 1
	jr nz, @@GROW_SCALE
	ld a, c
	or a
	jr z, @@SCALE_OK

	@@GROW_SCALE:
	ld a, [(NGN_RAM_BUFFER + FDD_SECS_PER_TRK)]
	add a, e
	ld e, a
	jr @@TRY_SCALE

	@@SCALE_OK:
	ld a, e
	ld [(NGN_RAM_BUFFER + DSKTEST_SCALE_SECS)], a
	ld [(NGN_RAM_BUFFER + DSKTEST_TOTAL_CELLS)], bc
	ret



; ----------------------------------------------------------
; Draws initial 256-cell DEFRAG grid
; ----------------------------------------------------------
DSKTEST_INIT_GRID:

	ld de, [(NGN_RAM_BUFFER + DSKTEST_TOTAL_CELLS)]
	jp UI_DEFRAG_INIT_GRID



; ----------------------------------------------------------
; Draws character A at cell DSKTEST_CURR_CELL
; ----------------------------------------------------------
DSKTEST_DRAW_CURRENT_CELL:

	push af
	ld a, [(NGN_RAM_BUFFER + DSKTEST_CURR_CELL)]
	ld b, a
	pop af
	jp UI_DEFRAG_DRAW_CELL



; ----------------------------------------------------------
; Scans all sectors belonging to current DEFRAG cell
; ----------------------------------------------------------
DSKTEST_SCAN_CURRENT_CELL:

	; BATCH_LEFT = min(SCALE_SECS, TOTAL_SECS - CELL_SEC)
	ld hl, [(NGN_RAM_BUFFER + FDD_TOTAL_SECS)]
	ld de, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
	or a
	sbc hl, de
	ret c
	ret z

	ld a, [(NGN_RAM_BUFFER + DSKTEST_SCALE_SECS)]
	ld b, a
	ld a, h
	or a
	jr nz, @@LEFT_SET
	ld a, l
	cp b
	jr nc, @@LEFT_SET
	ld b, a
	@@LEFT_SET:
	ld a, b
	ld [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)], a

	ld a, [(NGN_RAM_BUFFER + DSKTEST_MODE)]
	or a
	jp nz, DSKTEST_SCAN_CELL_RW

	; --- SURFACE READ MODE (fast 3-sector batch with 1-by-1 fallback) ---
	@@READ_BATCH_LOOP:
		ld a, [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)]
		or a
		ret z

		cp 4
		jr c, @@CNT_OK
		ld a, 3
		@@CNT_OK:
		ld [(NGN_RAM_BUFFER + DSKTEST_BATCH_CNT)], a

		call DSKTEST_PRINT_SCAN_STATUS

		ld a, [(NGN_RAM_BUFFER + DSKTEST_BATCH_CNT)]
		ld b, a
		ld de, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
		ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
		call FDD_CALL_DSKIO_READ
		jr c, @@FALLBACK_1BY1

		; Batch succeeded: advance CELL_SEC by BATCH_CNT
		ld a, [(NGN_RAM_BUFFER + DSKTEST_BATCH_CNT)]
		ld e, a
		ld d, 0
		ld hl, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
		add hl, de
		ld [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)], hl

		ld a, [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)]
		sub e
		ld [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)], a
		jr @@READ_BATCH_LOOP

		; Batch failed: isolate faulty sector 1 by 1
		@@FALLBACK_1BY1:
		ld a, [(NGN_RAM_BUFFER + DSKTEST_BATCH_CNT)]
		ld b, a
		@@ONE_LOOP:
			push bc
			call DSKTEST_PRINT_SCAN_STATUS
			ld b, 1
			ld de, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
			ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
			call FDD_CALL_DSKIO_READ
			jr nc, @@ONE_OK
			call DSKTEST_LOG_ERROR
			@@ONE_OK:
			ld hl, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
			inc hl
			ld [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)], hl
			ld a, [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)]
			dec a
			ld [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)], a
			pop bc
			djnz @@ONE_LOOP
		jr @@READ_BATCH_LOOP



; --- R/W VERIFY MODE (sector-by-sector backup -> write -> verify -> restore) ---
DSKTEST_SCAN_CELL_RW:

	@@RW_LOOP:
		ld a, [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)]
		or a
		ret z

		call DSKTEST_PRINT_SCAN_STATUS

		; 1. Backup sector into FDD_SEC_BUF_A
		ld b, 1
		ld de, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
		ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
		call FDD_CALL_DSKIO_READ
		jr nc, @@RW_WRITE
		call DSKTEST_LOG_ERROR
		jp @@RW_ADVANCE

		; 2. Write prebuilt pattern from FDD_SEC_BUF_B
		@@RW_WRITE:
		ld b, 1
		ld de, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
		ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_B)
		call FDD_CALL_DSKIO_WRITE
		jr nc, @@RW_VERIFY
		push af
		call DSKTEST_LOG_ERROR
		pop af
		or a							; $00 = Write Protected
		jp z, @@RW_ADVANCE
		cp $02							; $02 = Not Ready
		jp z, @@RW_ADVANCE
		jr @@RW_RESTORE

		; 3. Clear FDD_SEC_BUF_C, read back and compare 512 bytes
		@@RW_VERIFY:
		ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_C)
		ld de, (NGN_RAM_BUFFER + FDD_SEC_BUF_C + 1)
		ld bc, 511
		xor a
		ld [hl], a
		ldir

		ld b, 1
		ld de, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
		ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_C)
		call FDD_CALL_DSKIO_READ
		jr nc, @@RW_CMP
		call DSKTEST_LOG_ERROR
		jr @@RW_RESTORE

		@@RW_CMP:
		ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_B)
		ld de, (NGN_RAM_BUFFER + FDD_SEC_BUF_C)
		ld bc, 512
		@@CMP_BYTE:
			ld a, [de]
			cp [hl]
			jr nz, @@CMP_FAIL
			inc hl
			inc de
			dec bc
			ld a, b
			or c
			jr nz, @@CMP_BYTE
		jr @@RW_RESTORE

		@@CMP_FAIL:
		ld a, $04						; Data / Verify mismatch error
		call DSKTEST_LOG_ERROR

		; 4. Restore original sector from FDD_SEC_BUF_A
		@@RW_RESTORE:
		ld b, 1
		ld de, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
		ld hl, (NGN_RAM_BUFFER + FDD_SEC_BUF_A)
		call FDD_CALL_DSKIO_WRITE
		jr nc, @@RW_ADVANCE
		call DSKTEST_LOG_ERROR

		@@RW_ADVANCE:
		ld hl, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
		inc hl
		ld [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)], hl
		ld a, [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)]
		dec a
		ld [(NGN_RAM_BUFFER + DSKTEST_BATCH_LEFT)], a
		jp @@RW_LOOP



; ----------------------------------------------------------
; Converts DSKTEST_CELL_SEC to physical Track (B) & Side (C)
; ----------------------------------------------------------
DSKTEST_CALC_TRACK_SIDE:

	ld hl, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
	ld de, [(NGN_RAM_BUFFER + FDD_SECS_PER_TRK)]
	ld bc, $0000						; 16-bit linear track count
	@@DIV_TRK:
		or a
		sbc hl, de
		jr c, @@TRK_DONE
		inc bc
		jr @@DIV_TRK

	@@TRK_DONE:
	ld a, [(NGN_RAM_BUFFER + FDD_NUM_HEADS)]
	cp 2
	jr z, @@TWO_SIDES
	ld e, 0								; Side = 0
	jr @@CLAMP_TRK

	@@TWO_SIDES:
	srl b
	rr c								; BC = linear >> 1, Carry = linear & 1
	ld e, 0
	jr nc, @@CLAMP_TRK
	inc e								; Side = 1

	@@CLAMP_TRK:
	ld a, b
	or a
	jr nz, @@MAX_TRK
	ld a, c
	cp 100
	jr c, @@TRK_OK
	@@MAX_TRK:
	ld a, 99
	@@TRK_OK:
	ld b, a								; B = Track (0..99)
	ld c, e								; C = Side (0..1)
	ret



; ----------------------------------------------------------
; Status Line, Error Counter & Circular Log Printers
; ----------------------------------------------------------

DSKTEST_PRINT_SCAN_STATUS:

	ld hl, $0211
	call NGN_TEXT_POSITION
	ld hl, TEXT_RAM_TEST_STATUS_SCAN
	call NGN_TEXT_PRINT

	call DSKTEST_CALC_TRACK_SIDE		; B = Track, C = Side
	push bc
	ld a, $54							; 'T'
	call $00A2
	pop bc
	push bc
	ld a, b
	call DSKTEST_PRINT_DEC_2
	ld a, $2F							; '/'
	call $00A2
	pop bc
	ld a, c
	add a, $30
	call $00A2

	ld a, $20
	call $00A2
	ld a, $53							; 'S'
	call $00A2
	ld a, $3A							; ':'
	call $00A2
	ld a, $24							; '$'
	call $00A2
	ld hl, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
	call UI_PRINT_HEX_WORD
	ld b, 2
	jp UI_PRINT_SPACES


; Records sector error (Input: A = error code)
DSKTEST_LOG_ERROR:

	push af
	ld a, 1
	ld [(NGN_RAM_BUFFER + DSKTEST_CELL_HAS_ERR)], a

	ld hl, [(NGN_RAM_BUFFER + DSKTEST_ERRORS_COUNT)]
	ld a, h
	and l
	inc a
	jr z, @@SKIP_INC
	inc hl
	ld [(NGN_RAM_BUFFER + DSKTEST_ERRORS_COUNT)], hl
	@@SKIP_INC:

	call DSKTEST_CALC_TRACK_SIDE		; B = Track, C = Side
	pop af								; A = error code
	push bc
	push af

	ld a, [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_IDX)]
	ld e, a
	add a, a
	add a, a
	add a, e							; idx * 5
	ld d, 0
	ld e, a
	ld hl, (NGN_RAM_BUFFER + DSKTEST_ERR_LOG)
	add hl, de

	ld de, [(NGN_RAM_BUFFER + DSKTEST_CELL_SEC)]
	ld [hl], e							; Sec Lo
	inc hl
	ld [hl], d							; Sec Hi
	inc hl
	pop af
	ld [hl], a							; ErrCode
	inc hl
	pop bc
	ld [hl], b							; Track
	inc hl
	ld [hl], c							; Side

	ld a, [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_IDX)]
	inc a
	and $03
	ld [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_IDX)], a

	ld a, [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_COUNT)]
	cp DSKTEST_ERR_LOG_MAX
	ret nc
	inc a
	ld [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_COUNT)], a
	ret


DSKTEST_PRINT_ERR_COUNT:

	ld bc, [(NGN_RAM_BUFFER + DSKTEST_ERRORS_COUNT)]
	jp UI_DEFRAG_PRINT_ERR_COUNT


DSKTEST_PRINT_ERR_LOG:

	ld a, [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_COUNT)]
	or a
	ret z

	ld b, a
	ld c, 0

	cp DSKTEST_ERR_LOG_MAX
	jr c, @@START_ZERO
	ld a, [(NGN_RAM_BUFFER + DSKTEST_ERR_LOG_IDX)]
	jr @@PRINT_LOOP

	@@START_ZERO:
	xor a

	@@PRINT_LOOP:
		push af
		push bc

		ld h, 2
		ld a, 19
		add a, c
		ld l, a
		call NGN_TEXT_POSITION

		pop bc
		pop af
		push af
		push bc

		ld e, a
		add a, a
		add a, a
		add a, e
		ld d, 0
		ld e, a
		ld hl, (NGN_RAM_BUFFER + DSKTEST_ERR_LOG)
		add hl, de

		ld e, [hl]						; Sec Lo
		inc hl
		ld d, [hl]						; Sec Hi
		inc hl
		ld a, [hl]						; ErrCode
		inc hl
		ld b, [hl]						; Track
		inc hl
		ld c, [hl]						; Side

		push af
		push de
		push bc
		ld a, $54						; 'T'
		call $00A2
		pop bc
		push bc
		ld a, b
		call DSKTEST_PRINT_DEC_2
		ld a, $2F						; '/'
		call $00A2
		pop bc
		ld a, c
		add a, $30
		call $00A2

		ld a, $20
		call $00A2
		ld a, $53						; 'S'
		call $00A2
		ld a, $3A						; ':'
		call $00A2
		ld a, $24						; '$'
		call $00A2
		pop hl							; HL = Sector
		call UI_PRINT_HEX_WORD
		ld a, $20
		call $00A2
		pop af
		call FDD_PRINT_ERR_DESC

		pop bc
		pop af
		inc a
		and $03
		inc c
		dec b
		jp nz, @@PRINT_LOOP

	ret


; Prints A (0..99) as 2 zero-padded decimal digits
DSKTEST_PRINT_DEC_2:
	cp 100
	jr c, @@DEC_OK
	ld a, 99
	@@DEC_OK:
	ld b, 0
	@@TENS:
		cp 10
		jr c, @@OUT
		sub 10
		inc b
		jr @@TENS
	@@OUT:
	push af
	ld a, b
	add a, $30
	call $00A2
	pop af
	add a, $30
	jp $00A2



;***********************************************************
; End of file
;***********************************************************
DISK_TEST_EOF: