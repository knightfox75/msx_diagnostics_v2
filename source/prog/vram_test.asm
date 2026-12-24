;***********************************************************
;
;	MSX DIAGNOSTICS
;	;   Version 2.0.3
;	ASM Z80 MSX
;	Non-destructive VRAM Test (DEFRAG dynamic scaling)
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; VRAM Test mode selection menu
; ----------------------------------------------------------

FUNCTION_VRAM_TEST_MENU:

	; Initial menu state
	ld a, 1
	ld [(NGN_RAM_BUFFER + VRAMTEST_MENU_OPT)], a
	ld [(NGN_RAM_BUFFER + VRAMTEST_MENU_OLD)], a

	call NGN_TEXT_CLS
	call $0041								; [DISSCR]

	; Render menu header and mode options
	call FUNCTION_MAIN_MENU_HEADER_PRINT
	ld hl, $0104
	call NGN_TEXT_POSITION
	ld hl, TEXT_VRAM_TEST_MENU_TITLE
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT
	ld hl, TEXT_RAM_TEST_MENU_ITEMS
	call NGN_TEXT_PRINT
	ld hl, TEXT_VRAM_TEST_MENU_INSTRUCTIONS
	call NGN_TEXT_PRINT

	; Footer prompt (prints on row 22 after 3 blank lines from row 19)
	ld hl, $0113
	call NGN_TEXT_POSITION
	ld hl, TEXT_MENU_FOOTER
	call NGN_TEXT_PRINT

	; Detected VDP & VRAM summary on rows 19-20
	ld hl, $0213
	call NGN_TEXT_POSITION
	ld hl, TEXT_SYSTEM_INFO_VDP
	call NGN_TEXT_PRINT
	call FUNCTION_VDP_GET_NAME
	call NGN_TEXT_PRINT
	ld hl, TEXT_VRAM_TEST_MENU_VRAM
	call NGN_TEXT_PRINT
	ld bc, [VRAM_DETECTED]
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_SYSTEM_INFO_KB
	call NGN_TEXT_PRINT

	ld hl, $0114
	call NGN_TEXT_POSITION
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT

	call @@PRINT_MENU_CURSOR
	call $0044								; [ENASCR]

	@@LOOP:

		call FUNCTION_SYSTEM_HID_READ

		; Direct key 1 (Quick)
		ld a, [NGN_KEY_1]
		and $02
		jr z, @@CHECK_KEY_2
		ld a, VRAMTEST_MODE_QUICK
		ld [(NGN_RAM_BUFFER + VRAMTEST_MODE)], a
		call FUNCTION_VRAM_TEST_RUN
		jp FUNCTION_VRAM_TEST_MENU

		; Direct key 2 (Exhaustive)
		@@CHECK_KEY_2:
		ld a, [NGN_KEY_2]
		and $02
		jr z, @@CHECK_UP
		ld a, VRAMTEST_MODE_EXHAUSTIVE
		ld [(NGN_RAM_BUFFER + VRAMTEST_MODE)], a
		call FUNCTION_VRAM_TEST_RUN
		jp FUNCTION_VRAM_TEST_MENU

		; Cursor Up
		@@CHECK_UP:
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@CHECK_DOWN
		ld a, [(NGN_RAM_BUFFER + VRAMTEST_MENU_OPT)]
		dec a
		cp VRAMTEST_MENU_FIRST_OPTION
		jr nz, @@UPDATE_MENU_CURSOR
		ld a, (VRAMTEST_MENU_FIRST_OPTION + 1)
		jr @@UPDATE_MENU_CURSOR

		; Cursor Down
		@@CHECK_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@CHECK_ACCEPT
		ld a, [(NGN_RAM_BUFFER + VRAMTEST_MENU_OPT)]
		inc a
		cp VRAMTEST_MENU_LAST_OPTION
		jr nz, @@UPDATE_MENU_CURSOR
		ld a, (VRAMTEST_MENU_LAST_OPTION - 1)

		@@UPDATE_MENU_CURSOR:
		ld [(NGN_RAM_BUFFER + VRAMTEST_MENU_OPT)], a
		call @@PRINT_MENU_CURSOR

		; Accept
		@@CHECK_ACCEPT:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr z, @@CHECK_CANCEL
		ld a, [(NGN_RAM_BUFFER + VRAMTEST_MENU_OPT)]
		dec a									; 1->0 (Quick), 2->1 (Exhaustive)
		ld [(NGN_RAM_BUFFER + VRAMTEST_MODE)], a
		call FUNCTION_VRAM_TEST_RUN
		jp FUNCTION_VRAM_TEST_MENU

		; Cancel
		@@CHECK_CANCEL:
		ld a, [SYSKEY_CANCEL]
		and $02
		ret nz

		call NGN_SYSTEM_WAIT_VSYNC
		jp @@LOOP


	@@PRINT_MENU_CURSOR:
		ld hl, (NGN_RAM_BUFFER + VRAMTEST_MENU_OPT)
		ld bc, ($0200 + VRAMTEST_MENU_ITEM_START - 1)
		jp UI_DRAW_LIST_CURSOR



; ----------------------------------------------------------
; Non-destructive DEFRAG-style VRAM test execution
; ----------------------------------------------------------

FUNCTION_VRAM_TEST_RUN:

	xor a
	ld [(NGN_RAM_BUFFER + VRAMTEST_ERRORS_COUNT)], a
	ld [(NGN_RAM_BUFFER + VRAMTEST_ERRORS_COUNT + 1)], a
	ld [(NGN_RAM_BUFFER + VRAMTEST_ABORTED)], a
	ld [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_COUNT)], a
	ld [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_IDX)], a

	; Cache BIOS VDP I/O port numbers
	ld a, [$0006]
	ld [(NGN_RAM_BUFFER + VRAMTEST_VDP_RD_DATA)], a
	inc a
	ld [(NGN_RAM_BUFFER + VRAMTEST_VDP_RD_CTRL)], a
	ld a, [$0007]
	ld [(NGN_RAM_BUFFER + VRAMTEST_VDP_WR_DATA)], a
	inc a
	ld [(NGN_RAM_BUFFER + VRAMTEST_VDP_WR_CTRL)], a

	; Configure dynamic grid scaling from VDP_TYPE_ID and VRAM_DETECTED
	call VRAMTEST_CONFIGURE_SCALE

	; Force Z80 3.58 MHz for safe VDP access timing during active scan
	call FUNCTION_VDP_FORCE_Z80_NORMAL
	ld [(NGN_RAM_BUFFER + VRAMTEST_TURBO_PREV)], a

	; Draw DEFRAG UI
	call NGN_TEXT_CLS
	call $0041								; [DISSCR]

	; Row 1: Title, mode and detected VRAM
	ld hl, $0101
	call NGN_TEXT_POSITION
	ld hl, TEXT_VRAM_TEST_RUN_TITLE
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_MODE)]
	or a
	jr nz, @@PRINT_MODE_EXH
	ld hl, TEXT_RAM_TEST_RUN_QUICK
	jr @@PRINT_MODE_DONE
	@@PRINT_MODE_EXH:
	ld hl, TEXT_RAM_TEST_RUN_EXHAUST
	@@PRINT_MODE_DONE:
	call NGN_TEXT_PRINT
	ld hl, TEXT_VRAM_TEST_RUN_VRAM_HDR
	call NGN_TEXT_PRINT
	ld bc, [VRAM_DETECTED]
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_SYSTEM_INFO_KB
	call NGN_TEXT_PRINT

	; Row 2: Separator
	ld hl, $0102
	call NGN_TEXT_POSITION
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT

	; Row 3: Dynamic block scale and VDP model
	ld hl, $0103
	call NGN_TEXT_POSITION
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_SCALE_IDX)]
	add a, a
	ld d, 0
	ld e, a
	ld hl, VRAMTEST_BLK_HDR_TABLE
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	ex de, hl
	call NGN_TEXT_PRINT
	call FUNCTION_VDP_GET_NAME
	call NGN_TEXT_PRINT

	call UI_DRAW_DEFRAG_FRAME

	; Draw initial 256-cell DEFRAG grid
	call VRAMTEST_INIT_GRID

	call $0044								; [ENASCR]


	; ----------------------------------------------------------
	; Main scan loop over grid cells
	; ----------------------------------------------------------
	xor a
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_BLOCK)], a
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_BLOCK + 1)], a

	@@BLOCK_LOOP:

		ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_BLOCK)]
		ld de, [(NGN_RAM_BUFFER + VRAMTEST_TOTAL_BLOCKS)]
		or a
		sbc hl, de
		jp nc, @@TEST_FINISHED

		xor a
		ld [(NGN_RAM_BUFFER + VRAMTEST_BLOCK_HAS_ERR)], a

		; Resolve bank, MXC bit and 14-bit VRAM offset for current cell
		call VRAMTEST_RESOLVE_CELL_ADDR

		; Mark cell as testing '*' and update status line
		ld a, VRAMTEST_CHAR_TESTING
		call VRAMTEST_DRAW_CURRENT_CELL
		call VRAMTEST_PRINT_STATUS_SCAN

		; Execute non-destructive test on current cell
		call VRAMTEST_TEST_CELL

		; Update cell marker (OK / ERROR)
		ld a, [(NGN_RAM_BUFFER + VRAMTEST_BLOCK_HAS_ERR)]
		or a
		jr nz, @@MARK_CELL_ERROR
		ld a, VRAMTEST_CHAR_OK
		call VRAMTEST_DRAW_CURRENT_CELL
		jr @@CHECK_USER_ABORT

		@@MARK_CELL_ERROR:
		ld a, VRAMTEST_CHAR_ERROR
		call VRAMTEST_DRAW_CURRENT_CELL
		call VRAMTEST_PRINT_ERR_COUNT
		call VRAMTEST_PRINT_ERR_LOG

		; Poll HID between cells to allow user cancel
		@@CHECK_USER_ABORT:
		call FUNCTION_SYSTEM_HID_READ
		ld a, [SYSKEY_CANCEL]
		and $02
		jr z, @@NEXT_BLOCK

		ld a, 1
		ld [(NGN_RAM_BUFFER + VRAMTEST_ABORTED)], a
		jr @@TEST_FINISHED

		@@NEXT_BLOCK:
		ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_BLOCK)]
		inc hl
		ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_BLOCK)], hl
		jp @@BLOCK_LOOP


	; ----------------------------------------------------------
	; Test completion summary and exit wait
	; ----------------------------------------------------------
	@@TEST_FINISHED:
	ld bc, [(NGN_RAM_BUFFER + VRAMTEST_ERRORS_COUNT)]
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_ABORTED)]
	call UI_DEFRAG_FINISH
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_TURBO_PREV)]
	jp FUNCTION_VDP_RESTORE_TURBO



; ----------------------------------------------------------
; Selects grid scaling based on VDP_TYPE_ID and VRAM_DETECTED
;   TMS9918A / <=16KB -> 64B  x 256 cells (16KB full diagnostic)
;   64KB              -> 256B x 256 cells
;   128KB             -> 512B x 256 cells
;   192KB             -> 1KB  x 192 cells (6 rows)
; ----------------------------------------------------------
VRAMTEST_CONFIGURE_SCALE:

	ld a, [VDP_TYPE_ID]
	or a
	jr z, @@SCALE_16K						; Always scan full 16KB range on TMS9918A

	ld hl, [VRAM_DETECTED]
	ld a, h
	or l
	jr nz, @@CHK_SIZE
	; Zero usable VRAM reported on V99xx
	xor a
	ld [(NGN_RAM_BUFFER + VRAMTEST_SCALE_IDX)], a
	ld hl, $0040
	ld [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)], hl
	ld hl, $0000
	ld [(NGN_RAM_BUFFER + VRAMTEST_TOTAL_BLOCKS)], hl
	ret

	@@CHK_SIZE:
	ld a, l
	cp 17
	jr c, @@SCALE_16K						; <= 16KB
	cp 65
	jr c, @@SCALE_64K						; <= 64KB
	cp 129
	jr c, @@SCALE_128K						; <= 128KB

	; 192KB: 1KB/cell x 192 cells
	ld a, 3
	ld [(NGN_RAM_BUFFER + VRAMTEST_SCALE_IDX)], a
	ld hl, $0400
	ld [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)], hl
	ld hl, 192
	ld [(NGN_RAM_BUFFER + VRAMTEST_TOTAL_BLOCKS)], hl
	ret

	@@SCALE_16K:
	xor a
	ld [(NGN_RAM_BUFFER + VRAMTEST_SCALE_IDX)], a
	ld hl, $0040
	ld [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)], hl
	ld hl, 256
	ld [(NGN_RAM_BUFFER + VRAMTEST_TOTAL_BLOCKS)], hl
	ret

	@@SCALE_64K:
	ld a, 1
	ld [(NGN_RAM_BUFFER + VRAMTEST_SCALE_IDX)], a
	ld hl, $0100
	ld [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)], hl
	ld hl, 256
	ld [(NGN_RAM_BUFFER + VRAMTEST_TOTAL_BLOCKS)], hl
	ret

	@@SCALE_128K:
	ld a, 2
	ld [(NGN_RAM_BUFFER + VRAMTEST_SCALE_IDX)], a
	ld hl, $0200
	ld [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)], hl
	ld hl, 256
	ld [(NGN_RAM_BUFFER + VRAMTEST_TOTAL_BLOCKS)], hl
	ret



; ----------------------------------------------------------
; Draws all 256 cells of the DEFRAG grid (pending or empty)
; ----------------------------------------------------------
VRAMTEST_INIT_GRID:

	ld de, [(NGN_RAM_BUFFER + VRAMTEST_TOTAL_BLOCKS)]
	jp UI_DEFRAG_INIT_GRID



; ----------------------------------------------------------
; Draws character A at cell VRAMTEST_CURR_BLOCK
; ----------------------------------------------------------
VRAMTEST_DRAW_CURRENT_CELL:

	push af
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_CURR_BLOCK)]
	ld b, a
	pop af
	jp UI_DEFRAG_DRAW_CELL



; ----------------------------------------------------------
; Resolves CURR_MXC, CURR_BANK and CURR_ADDR for CURR_BLOCK
; ----------------------------------------------------------
VRAMTEST_RESOLVE_CELL_ADDR:

	ld a, [(NGN_RAM_BUFFER + VRAMTEST_CURR_BLOCK)]
	ld c, a									; C = cell index (0..255)

	ld a, [(NGN_RAM_BUFFER + VRAMTEST_SCALE_IDX)]
	or a
	jr nz, @@CHK_SCALE_1

	; Scale 0 (16KB, 64B/cell): MXC=0, Bank=0, Addr = C << 6
	xor a
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_MXC)], a
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_BANK)], a
	ld h, 0
	ld l, c
	ld b, 6
	@@SHL6:
		add hl, hl
		djnz @@SHL6
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)], hl
	ret

	@@CHK_SCALE_1:
	cp 1
	jr nz, @@CHK_SCALE_2

	; Scale 1 (64KB, 256B/cell): MXC=0, Bank=C>>6 (0..3), AddrHi=C&$3F
	xor a
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_MXC)], a
	ld a, c
	rlca
	rlca
	and $03
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_BANK)], a
	ld a, c
	and $3F
	ld h, a
	ld l, 0
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)], hl
	ret

	@@CHK_SCALE_2:
	cp 2
	jr nz, @@SCALE_3

	; Scale 2 (128KB, 512B/cell): MXC=0, Bank=C>>5 (0..7), AddrHi=(C&$1F)<<1
	xor a
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_MXC)], a
	ld a, c
	rlca
	rlca
	rlca
	and $07
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_BANK)], a
	ld a, c
	and $1F
	add a, a
	ld h, a
	ld l, 0
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)], hl
	ret

	; Scale 3 (192KB, 1KB/cell): B0..B7 (0..127) and E0..E3 (128..191)
	@@SCALE_3:
	bit 7, c
	jr z, @@S3_MAIN
	ld a, $40
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_MXC)], a
	ld a, c
	and $7F
	jr @@S3_BANK
	@@S3_MAIN:
	xor a
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_MXC)], a
	ld a, c
	@@S3_BANK:
	srl a
	srl a
	srl a
	srl a
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_BANK)], a
	ld a, c
	and $0F
	add a, a
	add a, a
	ld h, a
	ld l, 0
	ld [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)], hl
	ret



; ----------------------------------------------------------
; Updates status line "SCAN:Bx:$XXXX" / "SCAN:Ex:$XXXX"
; ----------------------------------------------------------
VRAMTEST_PRINT_STATUS_SCAN:

	ld hl, $0211
	call NGN_TEXT_POSITION
	ld hl, TEXT_RAM_TEST_STATUS_SCAN
	call NGN_TEXT_PRINT

	ld a, [(NGN_RAM_BUFFER + VRAMTEST_CURR_MXC)]
	or a
	jr nz, @@SCAN_EXT
	ld a, $42								; 'B'
	jr @@SCAN_BANK_NUM
	@@SCAN_EXT:
	ld a, $45								; 'E'
	@@SCAN_BANK_NUM:
	call $00A2
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_CURR_BANK)]
	add a, $30
	call $00A2
	ld a, $3A								; ':'
	call $00A2
	ld a, $24								; '$'
	call $00A2
	ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)]
	call UI_PRINT_HEX_WORD
	ld b, 5
	jp UI_PRINT_SPACES



; ----------------------------------------------------------
; Updates error counter on row 17
; ----------------------------------------------------------
VRAMTEST_PRINT_ERR_COUNT:

	ld bc, [(NGN_RAM_BUFFER + VRAMTEST_ERRORS_COUNT)]
	jp UI_DEFRAG_PRINT_ERR_COUNT



; ----------------------------------------------------------
; Prints circular log of the last 4 faulty VRAM addresses
; ----------------------------------------------------------
VRAMTEST_PRINT_ERR_LOG:

	ld a, [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_COUNT)]
	or a
	ret z

	ld b, a
	ld c, 0

	ld a, [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_COUNT)]
	cp VRAMTEST_ERR_LOG_MAX
	jr c, @@START_FROM_ZERO
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_IDX)]
	jr @@PRINT_LOOP

	@@START_FROM_ZERO:
	xor a

	@@PRINT_LOOP:
		push af
		push bc

		ld h, $02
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
		add a, e							; idx * 5
		ld d, 0
		ld e, a
		ld hl, (NGN_RAM_BUFFER + VRAMTEST_ERR_LOG)
		add hl, de

		; Byte 0: Bank tag (bit 7 = 0 -> 'B', bit 7 = 1 -> 'E', bits 2-0 = 0..7)
		ld a, [hl]
		bit 7, a
		jr nz, @@LOG_EXT
		ld a, $42							; 'B'
		jr @@LOG_BANK_CH
		@@LOG_EXT:
		ld a, $45							; 'E'
		@@LOG_BANK_CH:
		call $00A2
		ld a, [hl]
		and $07
		add a, $30
		call $00A2

		inc hl								; Point to [AddrLo, AddrHi, Wr, Rd]
		call UI_DEFRAG_PRINT_ERR_SUFFIX

		pop bc
		pop af
		inc a
		and $03
		inc c
		dec b
		jp nz, @@PRINT_LOOP

	ret



; ----------------------------------------------------------
; Records a VRAM error into global counter and 4-entry log
; Input: HL = VRAM address ($0000-$3FFF), D = Written, E = Read
; Modifies: AF, BC, DE, HL
; ----------------------------------------------------------
VRAMTEST_LOG_ERROR:

	ld a, 1
	ld [(NGN_RAM_BUFFER + VRAMTEST_BLOCK_HAS_ERR)], a

	; Increment global error counter saturating at $FFFF
	push hl
	push de
	ld hl, [(NGN_RAM_BUFFER + VRAMTEST_ERRORS_COUNT)]
	ld a, h
	and l
	inc a
	jr z, @@SKIP_INC
	inc hl
	ld [(NGN_RAM_BUFFER + VRAMTEST_ERRORS_COUNT)], hl
	@@SKIP_INC:
	pop de
	pop hl

	; Store entry in circular log
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_IDX)]
	ld c, a
	add a, a
	add a, a
	add a, c
	ld b, 0
	ld c, a
	push hl
	ld hl, (NGN_RAM_BUFFER + VRAMTEST_ERR_LOG)
	add hl, bc
	ex de, hl								; DE = log entry ptr, HL = W/R
	ex [sp], hl								; HL = Addr, stack = W/R

	; Byte 0: Bank tag (bit 7 = MXC, bits 2-0 = Bank 0..7)
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_CURR_MXC)]
	or a
	jr z, @@TAG_MAIN
	ld a, $80
	@@TAG_MAIN:
	ld b, a
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_CURR_BANK)]
	or b
	ld [de], a
	inc de

	; Bytes 1-2: Addr Lo / Hi
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	inc de

	; Bytes 3-4: Written / Read
	pop hl
	ld a, h
	ld [de], a
	inc de
	ld a, l
	ld [de], a

	ld a, [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_IDX)]
	inc a
	and $03
	ld [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_IDX)], a

	ld a, [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_COUNT)]
	cp VRAMTEST_ERR_LOG_MAX
	ret nc
	inc a
	ld [(NGN_RAM_BUFFER + VRAMTEST_ERR_LOG_COUNT)], a
	ret



; ----------------------------------------------------------
; Non-destructive VRAM cell test (backup -> test -> restore)
; Runs entirely under DI at 3.58 MHz with >50 T-state VDP gaps
; Restores R#14=0 and R#45=0 on V99xx before returning
; ----------------------------------------------------------
VRAMTEST_TEST_CELL:

	di

	; Select V99xx bank/MXC registers if applicable (never on TMS9918A)
	ld a, [VDP_TYPE_ID]
	or a
	jr z, @@DO_BACKUP

	ld a, [(NGN_RAM_BUFFER + VRAMTEST_CURR_MXC)]
	call VRAMTEST_SET_MXC
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_CURR_BANK)]
	call VRAMTEST_SET_BANK

	; --- Step 1: Backup VRAM cell into NGN_RAM_BUFFER + VRAMTEST_BACKUP_BUF ---
	@@DO_BACKUP:
	ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)]
	call VRAMTEST_SETUP_READ				; C = VDP read data port ($98)
	ld de, [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)]
	ld ix, (NGN_RAM_BUFFER + VRAMTEST_BACKUP_BUF)
	@@BK_LOOP:
		in a, [c]							; 12T
		ld [ix+0], a						; 19T
		inc ix								; 10T
		dec de								; 6T
		ld a, d								; 4T
		or e								; 4T
		jr nz, @@BK_LOOP					; 12T (55T gap between INs)

	; --- Step 2: Run Quick or Exhaustive pattern passes ---
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_MODE)]
	or a
	jr nz, @@MODE_EXHAUSTIVE

	; Quick mode: $55 and $AA
	ld b, $55
	call VRAMTEST_PASS_CONST
	ld b, $AA
	call VRAMTEST_PASS_CONST
	jr @@DO_RESTORE

	; Exhaustive mode: $55, $AA, $00, $FF, and L^H address pattern
	@@MODE_EXHAUSTIVE:
	ld b, $55
	call VRAMTEST_PASS_CONST
	ld b, $AA
	call VRAMTEST_PASS_CONST
	ld b, $00
	call VRAMTEST_PASS_CONST
	ld b, $FF
	call VRAMTEST_PASS_CONST
	call VRAMTEST_PASS_ADDR_LH

	; --- Step 3: Restore original VRAM bytes from backup buffer ---
	@@DO_RESTORE:
	ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)]
	call VRAMTEST_SETUP_WRITE				; C = VDP write data port ($98)
	ld de, [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)]
	ld ix, (NGN_RAM_BUFFER + VRAMTEST_BACKUP_BUF)
	@@REST_LOOP:
		ld a, [ix+0]						; 19T
		out [c], a							; 12T
		inc ix								; 10T
		dec de								; 6T
		ld a, d								; 4T
		or e								; 4T
		jr nz, @@REST_LOOP					; 12T (55T gap between OUTs)

	; Always restore R#45 = 0 and R#14 = 0 on V99xx before screen updates
	ld a, [VDP_TYPE_ID]
	or a
	jr z, @@CELL_DONE
	xor a
	call VRAMTEST_SET_MXC
	xor a
	call VRAMTEST_SET_BANK

	@@CELL_DONE:
	ei
	ret



; ----------------------------------------------------------
; Constant-pattern pass (Fill + Verify)
; Input: B = test pattern byte
; Preserves: none
; ----------------------------------------------------------
VRAMTEST_PASS_CONST:

	; Fill phase
	ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)]
	call VRAMTEST_SETUP_WRITE				; Preserves B, HL; C = write port
	ld de, [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)]
	@@FILL_LOOP:
		out [c], b							; 12T
		nop									; 4T
		nop									; 4T
		nop									; 4T
		nop									; 4T
		inc hl								; 6T
		dec de								; 6T
		ld a, d								; 4T
		or e								; 4T
		jr nz, @@FILL_LOOP					; 12T (56T gap between OUTs)

	; Verify phase
	ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)]
	call VRAMTEST_SETUP_READ				; Preserves B, HL; C = read port
	ld de, [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)]
	@@VER_LOOP:
		in a, [c]							; 12T
		cp b								; 4T
		jr nz, @@VER_ERR					; 7T (not taken)
	@@VER_CONT:
		nop									; 4T
		nop									; 4T
		inc hl								; 6T
		dec de								; 6T
		ld a, d								; 4T
		or e								; 4T
		jr nz, @@VER_LOOP					; 12T (51T+ gap between INs)
	ret

	@@VER_ERR:
	push bc
	push de
	push hl
	ld d, b									; D = Written
	ld e, a									; E = Read
	call VRAMTEST_LOG_ERROR
	pop hl
	pop de
	pop bc
	jr @@VER_CONT



; ----------------------------------------------------------
; Address-pattern pass (L XOR H across A0-A13 lines)
; ----------------------------------------------------------
VRAMTEST_PASS_ADDR_LH:

	; Fill phase
	ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)]
	call VRAMTEST_SETUP_WRITE				; C = write port
	ld de, [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)]
	@@FILL_LOOP:
		ld a, l								; 4T
		xor h								; 4T
		out [c], a							; 12T
		nop									; 4T
		nop									; 4T
		nop									; 4T
		inc hl								; 6T
		dec de								; 6T
		ld a, d								; 4T
		or e								; 4T
		jr nz, @@FILL_LOOP					; 12T (52T gap between OUTs)

	; Verify phase
	ld hl, [(NGN_RAM_BUFFER + VRAMTEST_CURR_ADDR)]
	call VRAMTEST_SETUP_READ				; C = read port
	ld de, [(NGN_RAM_BUFFER + VRAMTEST_CHUNK_SIZE)]
	@@VER_LOOP:
		in a, [c]							; 12T
		ld b, a								; 4T (Read)
		ld a, l								; 4T
		xor h								; 4T (Written)
		cp b								; 4T
		jr nz, @@VER_ERR					; 7T (not taken)
	@@VER_CONT:
		nop									; 4T
		inc hl								; 6T
		dec de								; 6T
		ld a, d								; 4T
		or e								; 4T
		jr nz, @@VER_LOOP					; 12T (55T gap between INs)
	ret

	@@VER_ERR:
	push bc
	push de
	push hl
	ld d, a									; D = Written (L^H)
	ld e, b									; E = Read
	call VRAMTEST_LOG_ERROR
	pop hl
	pop de
	pop bc
	jr @@VER_CONT



; ----------------------------------------------------------
; Low-level VDP register helpers (DI, 3.58 MHz, >50 T-states safe)
; Modifies: AF, BC, D (preserves E, HL, IX)
; ----------------------------------------------------------
VRAMTEST_SET_BANK:
	ld b, a
	ld c, 14
	jr VRAMTEST_WRITE_REG

VRAMTEST_SET_MXC:
	ld b, a
	ld c, 45

VRAMTEST_WRITE_REG:
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_VDP_WR_CTRL)]
	ld d, c
	ld c, a
	out [c], b
	nop
	nop
	ld a, d
	or $80
	out [c], a
	ret


; Sets VDP address HL for READ; returns C = read data port ($98)
; Waits > 70 T-states before returning so first IN is safe
; Preserves B, DE, HL, IX
VRAMTEST_SETUP_READ:
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_VDP_WR_CTRL)]
	ld c, a
	out [c], l
	nop
	nop
	ld a, h
	and $3F
	out [c], a
	ld a, 3
	@@RD_WAIT:
		dec a
		jr nz, @@RD_WAIT
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_VDP_RD_DATA)]
	ld c, a
	ret


; Sets VDP address HL for WRITE; returns C = write data port ($98)
; Waits > 70 T-states before returning so first OUT is safe
VRAMTEST_SETUP_WRITE:
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_VDP_WR_CTRL)]
	ld c, a
	out [c], l
	nop
	nop
	ld a, h
	and $3F
	or $40
	out [c], a
	ld a, 3
	@@WR_WAIT:
		dec a
		jr nz, @@WR_WAIT
	ld a, [(NGN_RAM_BUFFER + VRAMTEST_VDP_WR_DATA)]
	ld c, a
	ret



; ----------------------------------------------------------
; Local header table
; ----------------------------------------------------------
VRAMTEST_BLK_HDR_TABLE:
	dw	TEXT_VRAM_TEST_RUN_BLK64B
	dw	TEXT_VRAM_TEST_RUN_BLK256B
	dw	TEXT_VRAM_TEST_RUN_BLK512B
	dw	TEXT_VRAM_TEST_RUN_BLK1K



;***********************************************************
; End of file
;***********************************************************
VRAM_TEST_EOF: