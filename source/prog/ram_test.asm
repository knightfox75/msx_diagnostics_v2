;***********************************************************
;
;	MSX DIAGNOSTICS
;	;   Version 2.0.3
;	ASM Z80 MSX
;	Non-destructive RAM Test (DEFRAG dynamic scaling)
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; RAM Test mode selection menu
; ----------------------------------------------------------

FUNCTION_RAM_TEST_MENU:

	; Initial menu state
	ld a, 1
	ld [(NGN_RAM_BUFFER + RAMTEST_MENU_OPT)], a
	ld [(NGN_RAM_BUFFER + RAMTEST_MENU_OLD)], a

	call NGN_TEXT_CLS
	call $0041								; DISSCR

	; Render menu text
	call FUNCTION_MAIN_MENU_HEADER_PRINT
	ld hl, $0104
	call NGN_TEXT_POSITION
	ld hl, TEXT_RAM_TEST_MENU_TITLE
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT
	ld hl, TEXT_RAM_TEST_MENU_ITEMS
	call NGN_TEXT_PRINT
	ld hl, TEXT_RAM_TEST_MENU_INSTRUCTIONS
	call NGN_TEXT_PRINT
	ld hl, TEXT_MENU_CANCEL
	call NGN_TEXT_PRINT
	ld hl, TEXT_RAM_TEST_MENU_FOOTER
	call NGN_TEXT_PRINT

	call @@PRINT_MENU_CURSOR
	call $0044								; ENASCR

	@@LOOP:

		call FUNCTION_SYSTEM_HID_READ

		; Direct key 1 (Quick)
		ld a, [NGN_KEY_1]
		and $02
		jr z, @@CHECK_KEY_2
		ld a, RAMTEST_MODE_QUICK
		ld [(NGN_RAM_BUFFER + RAMTEST_MODE)], a
		call FUNCTION_RAM_TEST_SELECT_SLOT
		jp FUNCTION_RAM_TEST_MENU

		; Direct key 2 (Exhaustive)
		@@CHECK_KEY_2:
		ld a, [NGN_KEY_2]
		and $02
		jr z, @@CHECK_UP
		ld a, RAMTEST_MODE_EXHAUSTIVE
		ld [(NGN_RAM_BUFFER + RAMTEST_MODE)], a
		call FUNCTION_RAM_TEST_SELECT_SLOT
		jp FUNCTION_RAM_TEST_MENU

		; Cursor Up
		@@CHECK_UP:
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@CHECK_DOWN
		ld a, [(NGN_RAM_BUFFER + RAMTEST_MENU_OPT)]
		dec a
		cp RAMTEST_MENU_FIRST_OPTION
		jr nz, @@UPDATE_MENU_CURSOR
		ld a, (RAMTEST_MENU_FIRST_OPTION + 1)
		jr @@UPDATE_MENU_CURSOR

		; Cursor Down
		@@CHECK_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@CHECK_ACCEPT
		ld a, [(NGN_RAM_BUFFER + RAMTEST_MENU_OPT)]
		inc a
		cp RAMTEST_MENU_LAST_OPTION
		jr nz, @@UPDATE_MENU_CURSOR
		ld a, (RAMTEST_MENU_LAST_OPTION - 1)

		@@UPDATE_MENU_CURSOR:
		ld [(NGN_RAM_BUFFER + RAMTEST_MENU_OPT)], a
		call @@PRINT_MENU_CURSOR

		; Accept
		@@CHECK_ACCEPT:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr z, @@CHECK_CANCEL
		ld a, [(NGN_RAM_BUFFER + RAMTEST_MENU_OPT)]
		dec a									; 1->0 (Quick), 2->1 (Exhaustive)
		ld [(NGN_RAM_BUFFER + RAMTEST_MODE)], a
		call FUNCTION_RAM_TEST_SELECT_SLOT
		jp FUNCTION_RAM_TEST_MENU

		; Cancel
		@@CHECK_CANCEL:
		ld a, [SYSKEY_CANCEL]
		and $02
		ret nz

		call NGN_SYSTEM_WAIT_VSYNC
		jp @@LOOP


	@@PRINT_MENU_CURSOR:
		ld hl, (NGN_RAM_BUFFER + RAMTEST_MENU_OPT)
		ld bc, ($0200 + RAMTEST_MENU_ITEM_START - 1)
		jp UI_DRAW_LIST_CURSOR



; ----------------------------------------------------------
; RAM slot selector (reuses memory_reports.asm layout)
; ----------------------------------------------------------

FUNCTION_RAM_TEST_SELECT_SLOT:

	call NGN_TEXT_CLS
	call $0041								; DISSCR

	ld hl, TEXT_RAM_TEST_SELECT_TITLE
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT

	ld hl, $0104
	call NGN_TEXT_POSITION
	ld hl, TEXT_RAM_TEST_HEADER
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT

	; List only slots/subslots containing RAM
	xor a
	ld [(NGN_RAM_BUFFER + RAM_TEST_SHOW_ALL_INFO)], a
	ld hl, $0906
	call FUNCTION_MEMORY_REPORTS_PRINT_RAM_LAYOUT

	ld hl, $0116
	call NGN_TEXT_POSITION
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT
	ld hl, $0117
	call NGN_TEXT_POSITION
	ld hl, TEXT_RAM_TEST_SELECT_HELP
	call NGN_TEXT_PRINT

	xor a
	ld [(NGN_RAM_BUFFER + RAMTEST_SLOT_SEL)], a
	ld [(NGN_RAM_BUFFER + RAMTEST_SLOT_OLD)], a

	ld a, [(NGN_RAM_BUFFER + RAM_TEST_TOTAL_OPTIONS)]
	or a
	jr z, @@ENABLE_SCREEN

	call @@PRINT_SLOT_CURSOR

	@@ENABLE_SCREEN:
	call $0044								; ENASCR

	@@LOOP:

		call FUNCTION_SYSTEM_HID_READ

		ld a, [SYSKEY_CANCEL]
		and $02
		ret nz

		ld a, [(NGN_RAM_BUFFER + RAM_TEST_TOTAL_OPTIONS)]
		or a
		jr z, @@WAIT_VSYNC

		; Up
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@CHECK_DOWN
		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_SEL)]
		or a
		jr z, @@CHECK_ACCEPT
		dec a
		jr @@UPDATE_SLOT_CURSOR

		; Down
		@@CHECK_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@CHECK_ACCEPT
		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_SEL)]
		inc a
		ld b, a
		ld a, [(NGN_RAM_BUFFER + RAM_TEST_TOTAL_OPTIONS)]
		cp b
		jr z, @@CHECK_ACCEPT
		jr c, @@CHECK_ACCEPT
		ld a, b

		@@UPDATE_SLOT_CURSOR:
		ld [(NGN_RAM_BUFFER + RAMTEST_SLOT_SEL)], a
		call @@PRINT_SLOT_CURSOR

		; Accept
		@@CHECK_ACCEPT:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr z, @@WAIT_VSYNC

		; Retrieve selected slot ID (ExxxSSPP)
		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_SEL)]
		ld d, 0
		ld e, a
		ld hl, (NGN_RAM_BUFFER + RAM_TEST_OPTION_LIST)
		add hl, de
		ld a, [hl]
		ld [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)], a
		ld [MEMORY_SLOT_ID], a

		; Save associated RAM_SLOT_x flags byte
		call FUNCION_MEMORY_GET_CURRENT_SLOT_VARIABLE
		ld a, [hl]
		ld [(NGN_RAM_BUFFER + RAMTEST_SLOT_FLAGS)], a

		call FUNCTION_RAM_TEST_RUN
		jp FUNCTION_RAM_TEST_SELECT_SLOT

		@@WAIT_VSYNC:
		call NGN_SYSTEM_WAIT_VSYNC
		jp @@LOOP


	@@PRINT_SLOT_CURSOR:
		ld hl, (NGN_RAM_BUFFER + RAMTEST_SLOT_SEL)
		ld bc, ($0100 + RAMTEST_SLOT_SELECT_Y_START)
		jp UI_DRAW_LIST_CURSOR



; ----------------------------------------------------------
; Non-destructive DEFRAG-style RAM test execution
; Scratch bytes in NGN_RAM_BUFFER:
;   $17 = Backup of expanded slot [$FFFF] (P0-P2)
;   $18 = Fixed $00 byte for bus capacitance discharge
;   $19 = Backup of port $FC/$FD (Mapper Page 0/1)
;   $1A = Temporary $A8 value for P3 Mapper detection
;   $1B = Temporary original byte in BIOS fallback
;   $1C..$1F = 4-pattern table ($55,$AA,$00,$FF) in P3
; ----------------------------------------------------------

FUNCTION_RAM_TEST_RUN:

	xor a
	ld [(NGN_RAM_BUFFER + RAMTEST_ERRORS_COUNT)], a
	ld [(NGN_RAM_BUFFER + RAMTEST_ERRORS_COUNT + 1)], a
	ld [(NGN_RAM_BUFFER + RAMTEST_ABORTED)], a
	ld [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_COUNT)], a
	ld [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_IDX)], a
	ld [(NGN_RAM_BUFFER + $18)], a			; DUMMY_ZERO = $00 for bus discharge

	; Copy exhaustive patterns ($55,$AA,$00,$FF) into NGN_RAM_BUFFER ($1C..$1F)
	ld hl, RAMTEST_PATTERNS
	ld de, (NGN_RAM_BUFFER + $1C)
	ld bc, 4
	ldir

	; Copy relocatable stub to NGN_RAM_BUFFER + RAMTEST_STUB_ADDR
	ld hl, RAMTEST_STUB_START
	ld de, (NGN_RAM_BUFFER + RAMTEST_STUB_ADDR)
	ld bc, (RAMTEST_STUB_END - RAMTEST_STUB_START)
	ldir

	; Copy RAMTEST_LOG_ERROR to Page 3 so P2 faults never jump to P2 mid-test
	ld hl, RAMTEST_LOG_ERROR
	ld de, (NGN_RAM_BUFFER + RAMTEST_LOG_ERR_ADDR)
	ld bc, (RAMTEST_LOG_ERROR_END - RAMTEST_LOG_ERROR)
	ldir

	; Determine whether selected slot is Mapper or flat RAM
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_FLAGS)]
	bit 7, a
	jr z, @@SETUP_FLAT_RAM

	; Memory Mapper: read segment count from RAM_BANK_SIZE page 1 (Big-Endian)
	ld a, 1
	ld [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)], a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	ld [MEMORY_SLOT_ID], a
	ld a, 1
	ld [MEMORY_CURRENT_PAGE], a
	call FUNCION_MEMORY_GET_RAM_BANK_SIZE_VARIABLE
	ld d, [hl]
	inc hl
	ld e, [hl]
	ld a, e
	ld [(NGN_RAM_BUFFER + RAMTEST_MAPPER_SEGS)], a
	ld a, d
	ld [(NGN_RAM_BUFFER + RAMTEST_MAPPER_SEGS + 1)], a
	call RAMTEST_CONFIGURE_MAPPER_SCALE
	jr @@DRAW_UI

	; Flat RAM: 256 blocks of 256 bytes (64 cells per 16KB page = 32x8 full grid)
	@@SETUP_FLAT_RAM:
	xor a
	ld [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)], a
	ld [(NGN_RAM_BUFFER + RAMTEST_SCALE_IDX)], a		; Scale 0 = 256B
	ld a, 64
	ld [(NGN_RAM_BUFFER + RAMTEST_CELLS_PER_SEG)], a
	ld a, 6
	ld [(NGN_RAM_BUFFER + RAMTEST_CELL_SHIFT)], a
	ld hl, $0100
	ld [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)], hl
	ld [(NGN_RAM_BUFFER + RAMTEST_TOTAL_BLOCKS)], hl
	ld a, 1
	ld [(NGN_RAM_BUFFER + RAMTEST_CHUNKS_PER_CELL)], a


	; Draw DEFRAG-style UI
	@@DRAW_UI:
	call NGN_TEXT_CLS
	call $0041								; DISSCR

	; Row 1: Title, mode and slot
	ld hl, $0101
	call NGN_TEXT_POSITION
	ld hl, TEXT_RAM_TEST_RUN_TITLE
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + RAMTEST_MODE)]
	or a
	jr nz, @@PRINT_MODE_EXH
	ld hl, TEXT_RAM_TEST_RUN_QUICK
	jr @@PRINT_MODE_DONE
	@@PRINT_MODE_EXH:
	ld hl, TEXT_RAM_TEST_RUN_EXHAUST
	@@PRINT_MODE_DONE:
	call NGN_TEXT_PRINT
	ld hl, TEXT_RAM_TEST_RUN_SLOT
	call NGN_TEXT_PRINT

	; Print "X-X" slot identifier
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	and $03
	add a, $30
	call $00A2
	ld a, $2D								; '-'
	call $00A2
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	srl a
	srl a
	and $03
	add a, $30
	call $00A2

	; Row 2: Separator
	ld hl, $0102
	call NGN_TEXT_POSITION
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT

	; Row 3: Dynamic block scale and total slot RAM
	ld hl, $0103
	call NGN_TEXT_POSITION
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SCALE_IDX)]
	add a, a
	ld d, 0
	ld e, a
	ld hl, RAMTEST_BLK_HDR_TABLE
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	ex de, hl
	call NGN_TEXT_PRINT

	ld a, [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)]
	or a
	jr nz, @@PRINT_TOTAL_MAPPER
	call RAMTEST_CALC_FLAT_TOTAL_KB
	jr @@PRINT_TOTAL_KB
	@@PRINT_TOTAL_MAPPER:
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	ld [MEMORY_SLOT_ID], a
	xor a
	ld [MEMORY_CURRENT_PAGE], a
	call FUNCION_MEMORY_GET_RAM_BANK_SIZE_VARIABLE
	ld b, [hl]
	inc hl
	ld c, [hl]
	@@PRINT_TOTAL_KB:
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_SYSTEM_INFO_KB
	call NGN_TEXT_PRINT

	call UI_DRAW_DEFRAG_FRAME

	; Draw initial grid cells
	call RAMTEST_INIT_GRID

	; Detect active Mapper segment currently mapped in Page 3
	ld a, $FF
	ld [(NGN_RAM_BUFFER + RAMTEST_MAPPER_P3_SEG)], a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)]
	or a
	call nz, RAMTEST_DETECT_P3_MAPPER_SEG

	call $0044								; ENASCR


	; ----------------------------------------------------------
	; Main scan loop over grid blocks
	; ----------------------------------------------------------
	xor a
	ld [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)], a
	ld [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK + 1)], a

	@@BLOCK_LOOP:

		ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)]
		ld de, [(NGN_RAM_BUFFER + RAMTEST_TOTAL_BLOCKS)]
		or a
		sbc hl, de
		jp nc, @@TEST_FINISHED

		xor a
		ld [(NGN_RAM_BUFFER + RAMTEST_BLOCK_HAS_ERR)], a

		ld a, [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)]
		or a
		jr nz, @@RUN_MAPPER_BLOCK

		; --- FLAT RAM CELL (256 bytes, blocks 0..255 -> $0000..$FF00) ---
		ld a, [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)]
		rlca
		rlca
		and $03								; Page 0..3
		ld [(NGN_RAM_BUFFER + RAMTEST_ACTIVE_SEG)], a
		call RAMTEST_CHECK_FLAT_PAGE_PRESENT
		jp z, @@NEXT_BLOCK					; Skip empty pages

		ld a, RAMTEST_CHAR_TESTING
		call RAMTEST_DRAW_CURRENT_CELL

		ld a, [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)]
		ld h, a
		ld l, 0
		ld [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)], hl

		call RAMTEST_PRINT_STATUS_SCAN
		call RAMTEST_TEST_CHUNK_BLOCK
		jr @@BLOCK_DONE


		; --- MEMORY MAPPER CELL (256B..16KB scaled dynamically) ---
		@@RUN_MAPPER_BLOCK:
		ld a, RAMTEST_CHAR_TESTING
		call RAMTEST_DRAW_CURRENT_CELL
		call RAMTEST_TEST_MAPPER_CELL


		; Update cell status (OK / ERROR)
		@@BLOCK_DONE:
		ld a, [(NGN_RAM_BUFFER + RAMTEST_BLOCK_HAS_ERR)]
		or a
		jr nz, @@MARK_CELL_ERROR
		ld a, RAMTEST_CHAR_OK
		call RAMTEST_DRAW_CURRENT_CELL
		jr @@CHECK_USER_ABORT

		@@MARK_CELL_ERROR:
		ld a, RAMTEST_CHAR_ERROR
		call RAMTEST_DRAW_CURRENT_CELL
		call RAMTEST_PRINT_ERR_COUNT
		call RAMTEST_PRINT_ERR_LOG

		; Poll HID between cells to allow user cancel
		@@CHECK_USER_ABORT:
		call FUNCTION_SYSTEM_HID_READ
		ld a, [SYSKEY_CANCEL]
		and $02
		jr z, @@NEXT_BLOCK

		ld a, 1
		ld [(NGN_RAM_BUFFER + RAMTEST_ABORTED)], a
		jr @@TEST_FINISHED

		@@NEXT_BLOCK:
		ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)]
		inc hl
		ld [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)], hl
		jp @@BLOCK_LOOP


	; ----------------------------------------------------------
	; Test completion summary and exit wait
	; ----------------------------------------------------------
	@@TEST_FINISHED:
	ld bc, [(NGN_RAM_BUFFER + RAMTEST_ERRORS_COUNT)]
	ld a, [(NGN_RAM_BUFFER + RAMTEST_ABORTED)]
	jp UI_DEFRAG_FINISH



; ----------------------------------------------------------
; Selects optimal grid scale (256B..16KB) for Memory Mapper
; Input: RAMTEST_MAPPER_SEGS (4..256)
; Sets: SCALE_IDX, CELLS_PER_SEG, CELL_SHIFT, TOTAL_BLOCKS,
;       CHUNK_SIZE, CHUNKS_PER_CELL
; ----------------------------------------------------------
RAMTEST_CONFIGURE_MAPPER_SCALE:

	ld de, [(NGN_RAM_BUFFER + RAMTEST_MAPPER_SEGS)]
	ld a, d
	or a
	jr z, @@CHECK_SEG_RANGE

	; 256 segments (4MB) -> scale 6 (16KB/cell)
	ld a, 6
	jr @@APPLY_SCALE

	@@CHECK_SEG_RANGE:
	ld a, e
	cp 5
	jr nc, @@CHK_512
	xor a									; <= 4 segs -> 256B
	jr @@APPLY_SCALE

	@@CHK_512:
	cp 9
	jr nc, @@CHK_1K
	ld a, 1									; <= 8 segs -> 512B
	jr @@APPLY_SCALE

	@@CHK_1K:
	cp 17
	jr nc, @@CHK_2K
	ld a, 2									; <= 16 segs -> 1KB
	jr @@APPLY_SCALE

	@@CHK_2K:
	cp 33
	jr nc, @@CHK_4K
	ld a, 3									; <= 32 segs -> 2KB
	jr @@APPLY_SCALE

	@@CHK_4K:
	cp 65
	jr nc, @@CHK_8K
	ld a, 4									; <= 64 segs -> 4KB
	jr @@APPLY_SCALE

	@@CHK_8K:
	cp 129
	jr nc, @@CHK_16K
	ld a, 5									; <= 128 segs -> 8KB
	jr @@APPLY_SCALE

	@@CHK_16K:
	ld a, 6									; <= 255 segs -> 16KB

	@@APPLY_SCALE:
	ld [(NGN_RAM_BUFFER + RAMTEST_SCALE_IDX)], a

	; CELL_SHIFT = 6 - SCALE_IDX
	ld c, a									; C = SCALE_IDX
	ld a, 6
	sub c
	ld [(NGN_RAM_BUFFER + RAMTEST_CELL_SHIFT)], a

	; CELLS_PER_SEG = 1 << CELL_SHIFT
	ld b, a
	ld a, 1
	inc b									; Test B == 0 without altering A
	dec b
	jr z, @@CELLS_READY
	@@SHIFT_CELLS:
		add a, a
		djnz @@SHIFT_CELLS
	@@CELLS_READY:
	ld [(NGN_RAM_BUFFER + RAMTEST_CELLS_PER_SEG)], a

	; TOTAL_BLOCKS = RAMTEST_MAPPER_SEGS << CELL_SHIFT
	ld hl, [(NGN_RAM_BUFFER + RAMTEST_MAPPER_SEGS)]
	ld a, [(NGN_RAM_BUFFER + RAMTEST_CELL_SHIFT)]
	or a
	jr z, @@TOTAL_READY
	ld b, a
	@@SHIFT_TOTAL:
		add hl, hl
		djnz @@SHIFT_TOTAL
	@@TOTAL_READY:
	ld [(NGN_RAM_BUFFER + RAMTEST_TOTAL_BLOCKS)], hl

	; Configure CHUNK_SIZE ($0100/$0200/$0400) and CHUNKS_PER_CELL (1..16)
	ld a, c									; A = SCALE_IDX (0..6)
	cp 3
	jr nc, @@MULTI_KB_SCALE

	; Sub-1KB or 1KB cell: 1 chunk of (1 << SCALE_IDX) * 256 bytes
	ld b, a
	ld a, 1
	or b
	jr z, @@CHUNK_SZ_SET
	ld a, 1
	@@SHIFT_CHUNK:
		add a, a
		djnz @@SHIFT_CHUNK
	@@CHUNK_SZ_SET:
	ld h, a
	ld l, 0
	ld [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)], hl
	ld a, 1
	ld [(NGN_RAM_BUFFER + RAMTEST_CHUNKS_PER_CELL)], a
	ret

	; >= 2KB cell: N chunks of 1KB ($0400), N = 1 << (SCALE_IDX - 2)
	@@MULTI_KB_SCALE:
	ld hl, $0400
	ld [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)], hl
	sub 2
	ld b, a
	ld a, 1
	@@SHIFT_CHUNKS_CNT:
		add a, a
		djnz @@SHIFT_CHUNKS_CNT
	ld [(NGN_RAM_BUFFER + RAMTEST_CHUNKS_PER_CELL)], a
	ret



; ----------------------------------------------------------
; Draws initial DEFRAG grid cells
; ----------------------------------------------------------
RAMTEST_INIT_GRID:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)]
	or a
	jr z, @@FLAT_GRID
	ld de, [(NGN_RAM_BUFFER + RAMTEST_TOTAL_BLOCKS)]
	jp UI_DEFRAG_INIT_GRID

	@@FLAT_GRID:
	ld hl, $0000
	@@LOOP:
		ld a, h
		cp 1
		ret nc								; Done after 256 cells ($0100)

		push hl
		ld a, l
		ld [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)], a

		; Flat RAM: 64 cells per page -> bits 7-6 of cell index select Page 0..3
		rlca
		rlca
		and $03
		call RAMTEST_CHECK_FLAT_PAGE_PRESENT
		jr nz, @@DRAW_PENDING
		ld a, RAMTEST_CHAR_EMPTY
		jr @@DRAW_CELL

		@@DRAW_PENDING:
		ld a, RAMTEST_CHAR_PENDING

		@@DRAW_CELL:
		call RAMTEST_DRAW_CURRENT_CELL

		pop hl
		inc hl
		jr @@LOOP



; ----------------------------------------------------------
; Checks if page A (0..3) has RAM in RAM_SLOT_x
; Returns Z=1 if empty, Z=0 if present
; ----------------------------------------------------------
RAMTEST_CHECK_FLAT_PAGE_PRESENT:

	ld b, a
	inc b
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_FLAGS)]
	@@SHIFT:
		dec b
		jr z, @@TEST_BIT
		srl a
		jr @@SHIFT
	@@TEST_BIT:
	and $01
	ret



; ----------------------------------------------------------
; Draws character A at cell RAMTEST_CURR_BLOCK
; ----------------------------------------------------------
RAMTEST_DRAW_CURRENT_CELL:

	push af
	ld a, [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)]
	ld b, a
	pop af
	jp UI_DEFRAG_DRAW_CELL



; ----------------------------------------------------------
; Computes total KB of a flat RAM slot in BC
; ----------------------------------------------------------
RAMTEST_CALC_FLAT_TOTAL_KB:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	ld [MEMORY_SLOT_ID], a
	ld hl, $0000
	ld bc, $0400
	@@LOOP:
		push bc
		push hl
		ld a, c
		ld [MEMORY_CURRENT_PAGE], a
		call FUNCION_MEMORY_GET_RAM_BANK_SIZE_VARIABLE
		ld d, [hl]
		inc hl
		ld e, [hl]
		pop hl
		add hl, de
		pop bc
		inc c
		djnz @@LOOP
	ld b, h
	ld c, l
	ret



; ----------------------------------------------------------
; Updates status line "SCAN:..." on row 17
; ----------------------------------------------------------
RAMTEST_PRINT_STATUS_SCAN:

	ld hl, $0211
	call NGN_TEXT_POSITION
	ld hl, TEXT_RAM_TEST_STATUS_SCAN
	call NGN_TEXT_PRINT

	ld a, [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)]
	or a
	jr nz, @@SCAN_MAPPER

	; Flat RAM: "Px:$XXXX     "
	ld a, $50								; 'P'
	call $00A2
	ld a, [(NGN_RAM_BUFFER + RAMTEST_ACTIVE_SEG)]
	add a, $30
	call $00A2
	ld a, $3A								; ':'
	call $00A2
	ld a, $24								; '$'
	call $00A2
	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	call UI_PRINT_HEX_WORD
	ld b, 5
	jp UI_PRINT_SPACES

	; Mapper: "Sxx:$XXXX    " (segment in hex + $0000-$3FFF offset)
	@@SCAN_MAPPER:
	ld a, $53								; 'S'
	call $00A2
	ld a, [(NGN_RAM_BUFFER + RAMTEST_ACTIVE_SEG)]
	call UI_PRINT_HEX_BYTE
	ld a, $3A								; ':'
	call $00A2
	ld a, $24								; '$'
	call $00A2
	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld a, h
	and $3F
	ld h, a
	call UI_PRINT_HEX_WORD
	ld b, 4
	jp UI_PRINT_SPACES



; ----------------------------------------------------------
; Updates error counter on row 17
; ----------------------------------------------------------
RAMTEST_PRINT_ERR_COUNT:

	ld bc, [(NGN_RAM_BUFFER + RAMTEST_ERRORS_COUNT)]
	jp UI_DEFRAG_PRINT_ERR_COUNT



; ----------------------------------------------------------
; Prints circular log of the last 4 faulty addresses
; ----------------------------------------------------------
RAMTEST_PRINT_ERR_LOG:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_COUNT)]
	or a
	ret z

	ld b, a
	ld c, 0

	ld a, [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_COUNT)]
	cp RAMTEST_ERR_LOG_MAX
	jr c, @@START_FROM_ZERO
	ld a, [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_IDX)]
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
		ld hl, (NGN_RAM_BUFFER + RAMTEST_ERR_LOG)
		add hl, de

		ld a, [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)]
		or a
		jr nz, @@LOG_MAPPER_ID

		ld a, $50							; 'P'
		call $00A2
		ld a, [hl]							; Page 0..3
		add a, $30
		call $00A2
		ld a, $20
		call $00A2
		jr @@LOG_ADDR

		@@LOG_MAPPER_ID:
		ld a, $53							; 'S'
		call $00A2
		ld a, [hl]							; Segment 00..FF
		call UI_PRINT_HEX_BYTE

		@@LOG_ADDR:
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
; Relocatable error logger (copied to NGN_RAM_BUFFER + $380)
; Input: HL = Address, D = Written, E = Read
; Modifies: AF, BC, DE, HL
; ----------------------------------------------------------
RAMTEST_LOG_ERROR:

	ld a, 1
	ld [(NGN_RAM_BUFFER + RAMTEST_BLOCK_HAS_ERR)], a

	; Increment global error counter saturating at $FFFF
	push hl
	push de
	ld hl, [(NGN_RAM_BUFFER + RAMTEST_ERRORS_COUNT)]
	ld a, h
	and l
	inc a
	jr z, @@SKIP_INC
	inc hl
	ld [(NGN_RAM_BUFFER + RAMTEST_ERRORS_COUNT)], hl
	@@SKIP_INC:
	pop de
	pop hl

	; Mask high address bits for Mapper ($0000-$3FFF offset inside segment)
	ld a, [(NGN_RAM_BUFFER + RAMTEST_IS_MAPPER)]
	or a
	jr z, @@STORE_ENTRY
	ld a, h
	and $3F
	ld h, a

	@@STORE_ENTRY:
	ld a, [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_IDX)]
	ld c, a
	add a, a
	add a, a
	add a, c
	ld b, 0
	ld c, a
	push hl
	ld hl, (NGN_RAM_BUFFER + RAMTEST_ERR_LOG)
	add hl, bc
	ex de, hl								; DE = log slot pointer, HL = W/R
	ex [sp], hl								; HL = Addr, stack = W/R

	; Byte 0: Segment (Mapper) or Page (Flat)
	ld a, [(NGN_RAM_BUFFER + RAMTEST_ACTIVE_SEG)]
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

	ld a, [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_IDX)]
	inc a
	and $03
	ld [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_IDX)], a

	ld a, [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_COUNT)]
	cp RAMTEST_ERR_LOG_MAX
	ret nc
	inc a
	ld [(NGN_RAM_BUFFER + RAMTEST_ERR_LOG_COUNT)], a
	ret

RAMTEST_LOG_ERROR_END:



; ----------------------------------------------------------
; Detects which Mapper segment matches active Page 3
; Probes via Page 0 ($FC) to avoid Page 1 ROM conflicts
; Stores segment in RAMTEST_MAPPER_P3_SEG ($FF if none)
; ----------------------------------------------------------
RAMTEST_DETECT_P3_MAPPER_SEG:

	ld hl, (NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)
	ld a, $5A
	ld [hl], a

	di

	ld c, $FC								; Probe Page 0 mapper port ($FC)
	ld d, $03								; Standard MSX fallback if write-only
	call RAMTEST_SAVE_MAPPER_PORT
	ld [(NGN_RAM_BUFFER + $19)], a

	xor a									; Prepare Page 0 subslot
	call RAMTEST_PREPARE_SUBSLOT_P012

	in a, [$A8]
	ld [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)], a
	and $FC
	ld b, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	and $03
	or b
	ld [(NGN_RAM_BUFFER + $1A)], a

	ld hl, RAMTEST_P3_DETECT_STUB_START
	ld de, (NGN_RAM_BUFFER + RAMTEST_BACKUP_BUF)
	ld bc, (RAMTEST_P3_DETECT_STUB_END - RAMTEST_P3_DETECT_STUB_START)
	ldir

	call (NGN_RAM_BUFFER + RAMTEST_BACKUP_BUF)

	xor a									; Restore Page 0 subslot
	call RAMTEST_RESTORE_SUBSLOT_P012
	ld a, [(NGN_RAM_BUFFER + $19)]
	out [$FC], a
	ei
	ret

RAMTEST_P3_DETECT_STUB_START:

	ld hl, (NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)
	ld a, h
	and $3F									; Map into Page 0 ($0000-$3FFF)
	ld h, a

	ld bc, [(NGN_RAM_BUFFER + RAMTEST_MAPPER_SEGS)]
	ld e, 0

	@@DET_SEG_LOOP:
		ld a, e
		out [$FC], a

		ld a, [(NGN_RAM_BUFFER + $1A)]
		out [$A8], a

		ld a, [hl]
		cp $5A
		jr nz, @@DET_SEG_NEXT

		ld a, $A5
		ld [(NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)], a
		ld a, [hl]
		ld d, a
		ld a, $5A
		ld [(NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)], a
		ld a, d
		cp $A5
		jr nz, @@DET_SEG_NEXT

		ld a, [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)]
		out [$A8], a
		ld a, e
		ld [(NGN_RAM_BUFFER + RAMTEST_MAPPER_P3_SEG)], a
		ret

		@@DET_SEG_NEXT:
		ld a, [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)]
		out [$A8], a

		inc e
		dec bc
		ld a, b
		or c
		jr nz, @@DET_SEG_LOOP

	ret

RAMTEST_P3_DETECT_STUB_END:



; ----------------------------------------------------------
; Probes mapper port C ($FC/$FD) for true readback (expects DI)
; Output: A = original segment if readable, else fallback D ($03/$02)
; Tolerates partial readback where unused upper bits read as 1
; Modifies: AF, B, E
; ----------------------------------------------------------
RAMTEST_SAVE_MAPPER_PORT:

	in a, [c]
	ld b, a									; B = candidate saved value
	xor a
	out [c], a
	in a, [c]
	ld e, a									; E = readback after writing 0
	and $03
	jr nz, @@MP_WRITE_ONLY
	ld a, 1
	out [c], a
	in a, [c]								; A = readback after writing 1
	xor e									; Only bit 0 may differ
	cp 1
	jr nz, @@MP_WRITE_ONLY
	ld a, b									; Readable port: keep original value
	ret
	@@MP_WRITE_ONLY:
	ld a, d									; Write-only port: use MSX default
	ret



; ----------------------------------------------------------
; Tests a dynamically scaled Memory Mapper cell (256B..16KB)
; ----------------------------------------------------------
RAMTEST_TEST_MAPPER_CELL:

	; Compute segment = CURR_BLOCK >> CELL_SHIFT
	ld a, [(NGN_RAM_BUFFER + RAMTEST_CURR_BLOCK)]
	ld c, a									; Save cell index in C
	ld a, [(NGN_RAM_BUFFER + RAMTEST_CELL_SHIFT)]
	or a
	jr z, @@SEG_READY
	ld b, a
	ld a, c
	@@SHIFT_SEG:
		srl a
		djnz @@SHIFT_SEG
	jr @@STORE_SEG
	@@SEG_READY:
	ld a, c
	@@STORE_SEG:
	ld [(NGN_RAM_BUFFER + RAMTEST_ACTIVE_SEG)], a

	; Compute offset_hi inside 16KB segment = (CURR_BLOCK & (CELLS_PER_SEG - 1)) << SCALE_IDX
	ld a, [(NGN_RAM_BUFFER + RAMTEST_CELLS_PER_SEG)]
	dec a
	and c									; A = sub-cell index within segment
	ld c, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SCALE_IDX)]
	or a
	jr z, @@OFF_READY
	ld b, a
	ld a, c
	@@SHIFT_OFF:
		sla a
		djnz @@SHIFT_OFF
	jr @@SET_OFF_HL
	@@OFF_READY:
	ld a, c
	@@SET_OFF_HL:
	ld h, a									; H = $00..$3F
	ld l, 0

	; Route to Page 3 if this segment is active in Page 3
	ld a, [(NGN_RAM_BUFFER + RAMTEST_ACTIVE_SEG)]
	ld b, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_MAPPER_P3_SEG)]
	cp b
	jr nz, @@TEST_VIA_P1

	; Active in Page 3: map base to $C000-$FFFF
	ld a, h
	or $C0
	ld h, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_CHUNKS_PER_CELL)]
	ld b, a
	@@P3_CELL_LOOP:
		push bc
		push hl
		ld [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)], hl
		call RAMTEST_PRINT_STATUS_SCAN
		call RAMTEST_TEST_CHUNK_P3
		pop hl
		pop bc
		ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
		add hl, de
		djnz @@P3_CELL_LOOP
	ret

	; Map segment into Page 1 ($4000-$7FFF) only during each chunk test
	@@TEST_VIA_P1:
	ld a, h
	or $40
	ld h, a

	di
	ld c, $FD								; Probe Page 1 mapper port ($FD)
	ld d, $02								; Standard MSX fallback if write-only
	call RAMTEST_SAVE_MAPPER_PORT
	ld [(NGN_RAM_BUFFER + $19)], a
	out [$FD], a							; Restore baseline $FD before UI calls
	ei

	ld a, [(NGN_RAM_BUFFER + RAMTEST_CHUNKS_PER_CELL)]
	ld b, a
	@@P1_CELL_LOOP:
		push bc
		push hl
		ld [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)], hl
		call RAMTEST_PRINT_STATUS_SCAN		; Runs with baseline $FD intact
		di
		ld a, [(NGN_RAM_BUFFER + RAMTEST_ACTIVE_SEG)]
		out [$FD], a
		call RAMTEST_TEST_CHUNK_P012
		di
		ld a, [(NGN_RAM_BUFFER + $19)]
		out [$FD], a						; Restore baseline $FD immediately
		ei
		pop hl
		pop bc
		ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
		add hl, de
		djnz @@P1_CELL_LOOP
	ret



; ----------------------------------------------------------
; Dispatches chunk test according to RAMTEST_CURR_ADDR page
; ----------------------------------------------------------
RAMTEST_TEST_CHUNK_BLOCK:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR + 1)]
	cp $C0
	jp nc, RAMTEST_TEST_CHUNK_P3
	jr RAMTEST_TEST_CHUNK_P012



; ----------------------------------------------------------
; Tests RAMTEST_CHUNK_SIZE bytes in Pages 0, 1 or 2
; ----------------------------------------------------------
RAMTEST_TEST_CHUNK_P012:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR + 1)]
	srl a
	srl a
	srl a
	srl a
	srl a
	srl a
	ld c, a									; C = page (0, 1 or 2)

	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	bit 7, a
	jr z, @@USE_FAST_STUB

	ld a, c
	cp 1
	jr nz, @@CHK_P2_CONFLICT
	call RAMTEST_IS_ROM_CONFLICT_P1
	jp nz, RAMTEST_TEST_CHUNK_BIOS_FALLBACK
	jr @@USE_FAST_STUB

	@@CHK_P2_CONFLICT:
	cp 2
	jr nz, @@USE_FAST_STUB
	call RAMTEST_IS_ROM_CONFLICT_P2
	jp nz, RAMTEST_TEST_CHUNK_BIOS_FALLBACK

	@@USE_FAST_STUB:
	di

	ld a, c
	push bc
	call RAMTEST_PREPARE_SUBSLOT_P012
	pop bc

	in a, [$A8]
	ld [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)], a
	ld d, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	and $03
	ld e, a
	ld b, $03

	ld a, c
	or a
	jr z, @@MASK_READY
	@@SHIFT_MASK:
		sla b
		sla b
		sla e
		sla e
		dec a
		jr nz, @@SHIFT_MASK

	@@MASK_READY:
	ld a, b
	cpl
	and d
	or e
	ld [(NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)], a

	push bc
	call (NGN_RAM_BUFFER + RAMTEST_STUB_ADDR)
	pop bc

	ld a, c
	call RAMTEST_RESTORE_SUBSLOT_P012

	ei
	ret



; ----------------------------------------------------------
; Checks if running code occupies expanded slot in P1/P2
; ----------------------------------------------------------
RAMTEST_IS_ROM_CONFLICT_P1:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	bit 7, a
	ret z
	and $03
	ld b, a
	in a, [$A8]
	srl a
	srl a
	and $03
	cp b
	jr nz, @@NO_CONF1
	ld a, 1
	or a
	ret
	@@NO_CONF1:
	xor a
	ret

RAMTEST_IS_ROM_CONFLICT_P2:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	bit 7, a
	ret z
	and $03
	ld b, a
	in a, [$A8]
	srl a
	srl a
	srl a
	srl a
	and $03
	cp b
	jr nz, @@NO_CONF2
	ld a, 1
	or a
	ret
	@@NO_CONF2:
	xor a
	ret



; ----------------------------------------------------------
; Configures and restores subslot for Page A (0..2) under DI
; ----------------------------------------------------------
RAMTEST_PREPARE_SUBSLOT_P012:

	ld c, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	bit 7, a
	ret z

	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	srl a
	srl a
	and $03
	ld l, a
	ld h, $03
	ld a, c
	or a
	jr z, @@SUB_READY
	@@SUB_SHIFT:
		sla h
		sla h
		sla l
		sla l
		dec a
		jr nz, @@SUB_SHIFT
	@@SUB_READY:
	ld a, h
	cpl
	ld h, a

	in a, [$A8]
	ld d, a
	and $3F
	ld b, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	rrc a
	rrc a
	and $C0
	or b
	out [$A8], a

	ld a, [$FFFF]
	cpl
	ld e, a
	and h
	or l
	ld [$FFFF], a

	ld a, d
	out [$A8], a

	ld a, e
	ld [(NGN_RAM_BUFFER + $17)], a
	ret


RAMTEST_RESTORE_SUBSLOT_P012:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	bit 7, a
	ret z

	ld a, [(NGN_RAM_BUFFER + $17)]
	ld e, a
	in a, [$A8]
	ld d, a
	and $3F
	ld b, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	rrc a
	rrc a
	and $C0
	or b
	out [$A8], a
	ld a, e
	ld [$FFFF], a
	ld a, d
	out [$A8], a
	ret



; ----------------------------------------------------------
; RDSLT/WRSLT fallback when expanded slot shares active P1/P2
; ----------------------------------------------------------
RAMTEST_TEST_CHUNK_BIOS_FALLBACK:

	di

	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]

	@@BYTE_LOOP:
		push de
		push hl

		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
		call $000C							; RDSLT
		ld [(NGN_RAM_BUFFER + $1B)], a

		ld a, [(NGN_RAM_BUFFER + RAMTEST_MODE)]
		or a
		jr nz, @@FB_EXH
		ld b, 2
		jr @@FB_PAT_START
		@@FB_EXH:
		ld b, 6

		@@FB_PAT_START:
		ld ix, RAMTEST_PATTERNS
		@@PAT_LOOP:
			push bc
			ld e, [ix+0]
			ld d, e
			push de
			ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
			pop de
			push de
			call $0014						; WRSLT
			pop de
			pop bc
			pop hl
			push hl
			push bc
			push de
			ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
			call $000C						; RDSLT
			pop de
			pop bc
			cp d
			jr z, @@PAT_OK

			push af
			ld a, [(NGN_RAM_BUFFER + $1B)]
			ld e, a
			ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
			pop bc
			push bc
			push de
			call $0014						; WRSLT
			pop de
			pop bc
			ld e, b
			pop hl
			push hl
			call (NGN_RAM_BUFFER + RAMTEST_LOG_ERR_ADDR)
			jr @@BYTE_NEXT

			@@PAT_OK:
			inc ix
			djnz @@PAT_LOOP

		ld a, [(NGN_RAM_BUFFER + $1B)]
		ld e, a
		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
		pop hl
		push hl
		call $0014							; WRSLT

		@@BYTE_NEXT:
		pop hl
		pop de
		inc hl
		dec de
		ld a, d
		or e
		jp nz, @@BYTE_LOOP

	ld a, [(NGN_RAM_BUFFER + RAMTEST_MODE)]
	or a
	jp z, @@FB_EXIT

	; Exhaustive mode: chunk-level L^H pass for address-line shorts (P1/P2 only)
	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	ld ix, (NGN_RAM_BUFFER + RAMTEST_BACKUP_BUF)
	@@FB_LH_BK:
		push de
		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
		call $000C							; RDSLT (preserves HL, IX)
		pop de
		ld [ix+0], a
		inc ix
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@FB_LH_BK

	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	@@FB_LH_FILL:
		push de
		ld a, l
		xor h
		ld e, a
		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
		call $0014							; WRSLT (preserves HL)
		pop de
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@FB_LH_FILL

	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	@@FB_LH_VER:
		push de
		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
		call $000C							; RDSLT (preserves HL)
		pop de
		ld b, a								; B = read byte
		ld a, l
		xor h								; A = expected (L^H)
		cp b
		jr z, @@FB_LH_VER_OK
		push hl
		push de
		ld d, a								; D = written (expected)
		ld e, b								; E = read
		call (NGN_RAM_BUFFER + RAMTEST_LOG_ERR_ADDR)
		pop de
		pop hl
		@@FB_LH_VER_OK:
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@FB_LH_VER

	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	ld ix, (NGN_RAM_BUFFER + RAMTEST_BACKUP_BUF)
	@@FB_LH_REST:
		push de
		ld e, [ix+0]
		ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
		call $0014							; WRSLT (preserves HL, IX)
		pop de
		inc ix
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@FB_LH_REST

	@@FB_EXIT:
	ei
	ret



; ----------------------------------------------------------
; Tests RAMTEST_CHUNK_SIZE bytes in Page 3 (skips $FFFF)
; ----------------------------------------------------------
RAMTEST_TEST_CHUNK_P3:

	di

	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	ld a, h
	add a, d
	jr nz, @@LEN_OK
	dec de									; Omit $FFFF when chunk reaches top of P3
	@@LEN_OK:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_MODE)]
	or a
	jr nz, @@P3_EXH
	ld a, 2
	jr @@P3_SET_AF
	@@P3_EXH:
	ld a, 6
	@@P3_SET_AF:
	ex af, af'

	push hl
	push de
	in a, [$A8]
	ld b, a									; B' = original $A8
	and $3F
	ld c, a
	ld a, [(NGN_RAM_BUFFER + RAMTEST_SLOT_ID)]
	ld d, a
	and $03
	rrc a
	rrc a
	or c
	ld c, a									; C' = $A8 with target slot on P3

	bit 7, d
	jr z, @@P3_NO_EXP

	ld a, d
	and $0C
	sla a
	sla a
	sla a
	sla a
	ld e, a
	ld a, c
	out [$A8], a
	ld a, [$FFFF]
	cpl
	ld h, a									; H' = original [$FFFF]
	and $3F
	or e
	ld l, a									; L' = [$FFFF] with target subslot on P3
	ld a, b
	out [$A8], a
	ld d, $80
	jr @@P3_SHADOW_READY

	@@P3_NO_EXP:
	ld d, 0

	@@P3_SHADOW_READY:
	exx
	pop de
	pop hl

	exx
	ld a, c
	out [$A8], a
	ld a, d
	or a
	jr z, @@P3_ENTER_LOOP
	ld a, l
	ld [$FFFF], a
	@@P3_ENTER_LOOP:
	exx

	@@P3_BYTE_LOOP:
		ld b, [hl]
		ex af, af'
		ld c, a
		ex af, af'
		ld ix, RAMTEST_PATTERNS

		@@P3_PAT_LOOP:
			ld a, [ix+0]
			ld [hl], a
			ld a, [RAMTEST_BUS_ZERO_ROM]
			ld a, [hl]
			cp [ix+0]
			jr z, @@P3_PAT_OK

			ld [hl], b
			ld b, a
			ld a, [ix+0]
			exx
			ld e, a
			ld a, d
			or a
			jr z, @@P3_REST_SYS
			ld a, c
			out [$A8], a
			ld a, h
			ld [$FFFF], a
			@@P3_REST_SYS:
			ld a, b
			out [$A8], a
			ld a, e
			exx
			ld d, a
			ld e, b

			push hl
			push de
			push bc
			push ix
			call (NGN_RAM_BUFFER + RAMTEST_LOG_ERR_ADDR)
			pop ix
			pop bc
			pop de
			pop hl

			exx
			ld a, c
			out [$A8], a
			ld a, d
			or a
			jr z, @@P3_REENTER
			ld a, l
			ld [$FFFF], a
			@@P3_REENTER:
			exx
			jr @@P3_NEXT_BYTE

			@@P3_PAT_OK:
			inc ix
			dec c
			jr nz, @@P3_PAT_LOOP

		ld [hl], b

		@@P3_NEXT_BYTE:
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@P3_BYTE_LOOP

	exx
	ld a, d
	or a
	jr z, @@P3_EXIT_SYS
	ld a, c
	out [$A8], a
	ld a, h
	ld [$FFFF], a
	@@P3_EXIT_SYS:
	ld a, b
	out [$A8], a

	; Exhaustive L^H chunk pass only on INACTIVE Page 3 slots/subslots
	; (active Page 3 holds NGN_RAM_BUFFER, stack and BIOS work area)
	ld a, [(NGN_RAM_BUFFER + RAMTEST_MODE)]
	or a
	jp z, @@P3_LH_SKIP
	ld a, b
	cp c
	jr nz, @@P3_DO_LH						; Different primary slot -> safe
	ld a, d
	or a
	jp z, @@P3_LH_SKIP						; Same non-expanded slot -> active P3
	ld a, h
	cp l
	jp z, @@P3_LH_SKIP						; Same expanded subslot -> active P3

	@@P3_DO_LH:
	; Shadow regs: B=sys $A8, C=tgt $A8, D=$80/0, H=sys [$FFFF], L=tgt [$FFFF]
	exx
	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld bc, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	ld a, h
	add a, b
	jr nz, @@P3_LH_LEN_OK
	dec bc									; Omit $FFFF when chunk hits top of P3
	@@P3_LH_LEN_OK:
	push hl
	push bc									; Save [addr, len] on active P3 stack

	; 1. Backup target P3 chunk into active P3 BACKUP_BUF
	ld ix, (NGN_RAM_BUFFER + RAMTEST_BACKUP_BUF)
	@@P3_LH_BK:
		exx									; Enter target P3
		ld a, c
		out [$A8], a
		ld a, d
		or a
		jr z, @@P3_LH_BK_RD
		ld a, l
		ld [$FFFF], a
		@@P3_LH_BK_RD:
		exx
		ld e, [hl]
		exx									; Return to active P3
		ld a, d
		or a
		jr z, @@P3_LH_BK_SYS
		ld a, h
		ld [$FFFF], a
		@@P3_LH_BK_SYS:
		ld a, b
		out [$A8], a
		exx
		ld [ix+0], e
		inc ix
		inc hl
		dec bc
		ld a, b
		or c
		jr nz, @@P3_LH_BK

	; 2. Fill target P3 chunk with L^H
	pop bc
	pop hl
	push hl
	push bc
	exx										; Enter target P3
	ld a, c
	out [$A8], a
	ld a, d
	or a
	jr z, @@P3_LH_FILL_GO
	ld a, l
	ld [$FFFF], a
	@@P3_LH_FILL_GO:
	exx
	@@P3_LH_FILL:
		ld a, l
		xor h
		ld [hl], a
		inc hl
		dec bc
		ld a, b
		or c
		jr nz, @@P3_LH_FILL

	; Restore active P3 before popping [addr, len]
	exx
	ld a, d
	or a
	jr z, @@P3_LH_F_SYS
	ld a, h
	ld [$FFFF], a
	@@P3_LH_F_SYS:
	ld a, b
	out [$A8], a
	exx
	pop bc
	pop hl
	push hl
	push bc

	; 3. Verify target P3 chunk against L^H
	exx										; Enter target P3
	ld a, c
	out [$A8], a
	ld a, d
	or a
	jr z, @@P3_LH_VER_GO
	ld a, l
	ld [$FFFF], a
	@@P3_LH_VER_GO:
	exx
	@@P3_LH_VER:
		ld a, [RAMTEST_BUS_ZERO_ROM]
		ld a, [hl]
		ld e, a								; E = read byte
		ld a, l
		xor h								; A = expected (L^H)
		cp e
		jr z, @@P3_LH_VER_OK
		exx									; Return to active P3 before logging
		ld e, a								; Save expected in unused E'
		ld a, d
		or a
		jr z, @@P3_LH_E_SYS
		ld a, h
		ld [$FFFF], a
		@@P3_LH_E_SYS:
		ld a, b
		out [$A8], a
		ld a, e
		exx
		ld d, a								; D = expected (L^H), E = read
		push hl
		push bc
		push ix
		call (NGN_RAM_BUFFER + RAMTEST_LOG_ERR_ADDR)
		pop ix
		pop bc
		pop hl
		exx									; Re-enter target P3
		ld a, c
		out [$A8], a
		ld a, d
		or a
		jr z, @@P3_LH_E_RE
		ld a, l
		ld [$FFFF], a
		@@P3_LH_E_RE:
		exx
		@@P3_LH_VER_OK:
		inc hl
		dec bc
		ld a, b
		or c
		jr nz, @@P3_LH_VER

	; Restore active P3 before popping [addr, len]
	exx
	ld a, d
	or a
	jr z, @@P3_LH_V_SYS
	ld a, h
	ld [$FFFF], a
	@@P3_LH_V_SYS:
	ld a, b
	out [$A8], a
	exx
	pop bc
	pop hl

	; 4. Restore target P3 chunk from active P3 BACKUP_BUF
	ld ix, (NGN_RAM_BUFFER + RAMTEST_BACKUP_BUF)
	@@P3_LH_REST:
		ld e, [ix+0]
		exx									; Enter target P3
		ld a, c
		out [$A8], a
		ld a, d
		or a
		jr z, @@P3_LH_RS_WR
		ld a, l
		ld [$FFFF], a
		@@P3_LH_RS_WR:
		exx
		ld [hl], e
		exx									; Return to active P3
		ld a, d
		or a
		jr z, @@P3_LH_RS_SYS
		ld a, h
		ld [$FFFF], a
		@@P3_LH_RS_SYS:
		ld a, b
		out [$A8], a
		exx
		inc ix
		inc hl
		dec bc
		ld a, b
		or c
		jr nz, @@P3_LH_REST
	jr @@P3_LH_DONE

	@@P3_LH_SKIP:
	exx

	@@P3_LH_DONE:
	ei
	ret



; ----------------------------------------------------------
; Relocatable stub executed from NGN_RAM_BUFFER (Page 3)
; NOTE: Use ONLY relative jumps (JR/DJNZ) inside the stub.
; NOTE: Max size MUST stay <= $140 (320 bytes: $240-$37F)
;       to avoid overwriting RAMTEST_LOG_ERR_ADDR ($380).
; ----------------------------------------------------------
RAMTEST_STUB_START:

	ld a, [(NGN_RAM_BUFFER + RAMTEST_MODE)]
	or a
	jr nz, @@STUB_EXHAUSTIVE

	; --- QUICK MODE ($55 / $AA per byte) ---
	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	ld a, [(NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)]
	out [$A8], a

	@@Q_LOOP:
		ld b, [hl]
		ld [hl], $55
		ld a, [(NGN_RAM_BUFFER + $18)]
		ld a, [hl]
		cp $55
		jr z, @@Q_TRY_AA
		ld c, $55
		jr @@Q_ERR

		@@Q_TRY_AA:
		ld [hl], $AA
		ld a, [(NGN_RAM_BUFFER + $18)]
		ld a, [hl]
		cp $AA
		jr z, @@Q_OK
		ld c, $AA

		@@Q_ERR:
		ld [hl], b
		push hl
		push de
		ld e, a
		ld d, c
		ld a, [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)]
		out [$A8], a
		call (NGN_RAM_BUFFER + RAMTEST_LOG_ERR_ADDR)
		ld a, [(NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)]
		out [$A8], a
		pop de
		pop hl
		jr @@Q_NEXT

		@@Q_OK:
		ld [hl], b

		@@Q_NEXT:
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@Q_LOOP

	ld a, [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)]
	out [$A8], a
	ret


	; --- EXHAUSTIVE MODE (Chunk backup + 4 block patterns + L^H) ---
	@@STUB_EXHAUSTIVE:
	ld a, [(NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)]
	out [$A8], a

	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, (NGN_RAM_BUFFER + RAMTEST_BACKUP_BUF)
	ld bc, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	ldir

	ld b, 4
	ld ix, (NGN_RAM_BUFFER + $1C)
	@@EX_PASS_LOOP:
		push bc
		ld b, [ix+0]

		ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
		ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
		@@EX_FILL:
			ld [hl], b
			inc hl
			dec de
			ld a, d
			or e
			jr nz, @@EX_FILL

		ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
		ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
		@@EX_VERIFY:
			ld a, [(NGN_RAM_BUFFER + $18)]
			ld a, [hl]
			cp b
			jr z, @@EX_VER_OK
			push hl
			push de
			push bc
			ld e, a
			ld d, b
			ld a, [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)]
			out [$A8], a
			call (NGN_RAM_BUFFER + RAMTEST_LOG_ERR_ADDR)
			ld a, [(NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)]
			out [$A8], a
			pop bc
			pop de
			pop hl
			@@EX_VER_OK:
			inc hl
			dec de
			ld a, d
			or e
			jr nz, @@EX_VERIFY

		inc ix
		pop bc
		djnz @@EX_PASS_LOOP

	; Pass 5: Address pattern (L XOR H) for A0-A9 lines
	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	@@EX_ADDR_FILL:
		ld a, l
		xor h
		ld [hl], a
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@EX_ADDR_FILL

	ld hl, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	@@EX_ADDR_VERIFY:
		ld a, l
		xor h
		ld b, a
		ld a, [(NGN_RAM_BUFFER + $18)]
		ld a, [hl]
		cp b
		jr z, @@EX_ADDR_OK
		push hl
		push de
		push bc
		ld e, a
		ld d, b
		ld a, [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)]
		out [$A8], a
		call (NGN_RAM_BUFFER + RAMTEST_LOG_ERR_ADDR)
		ld a, [(NGN_RAM_BUFFER + RAMTEST_TEMP_VAL)]
		out [$A8], a
		pop bc
		pop de
		pop hl
		@@EX_ADDR_OK:
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@EX_ADDR_VERIFY

	ld hl, (NGN_RAM_BUFFER + RAMTEST_BACKUP_BUF)
	ld de, [(NGN_RAM_BUFFER + RAMTEST_CURR_ADDR)]
	ld bc, [(NGN_RAM_BUFFER + RAMTEST_CHUNK_SIZE)]
	ldir

	ld a, [(NGN_RAM_BUFFER + RAMTEST_EXP_MASK)]
	out [$A8], a
	ret

RAMTEST_STUB_END:



; ----------------------------------------------------------
; Local constant tables (< $C000)
; ----------------------------------------------------------
RAMTEST_BLK_HDR_TABLE:
	dw	TEXT_RAM_TEST_RUN_BLK256B
	dw	TEXT_RAM_TEST_RUN_BLK512B
	dw	TEXT_RAM_TEST_RUN_BLK1K
	dw	TEXT_RAM_TEST_RUN_BLK2K
	dw	TEXT_RAM_TEST_RUN_BLK4K
	dw	TEXT_RAM_TEST_RUN_BLK8K
	dw	TEXT_RAM_TEST_RUN_BLK16K

RAMTEST_PATTERNS:
	db	$55, $AA, $00, $FF, $33, $CC

RAMTEST_BUS_ZERO_ROM:
	db	$00



;***********************************************************
; Fin del archivo
;***********************************************************
RAM_TEST_EOF: