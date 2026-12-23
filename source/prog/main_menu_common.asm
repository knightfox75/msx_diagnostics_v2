;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.2
;	ASM Z80 MSX
;	Menu Principal (Funciones comunes)
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Imprime la cabecera del menu
; ----------------------------------------------------------
FUNCTION_MAIN_MENU_HEADER_PRINT:

	ld hl, TEXT_DASHED_LINE			; Linea
	call NGN_TEXT_PRINT				; Imprimelo
	ld hl, TEXT_MENU_HEADER			; Texto de la cabecera
	call NGN_TEXT_PRINT				; Imprimelo
	ld hl, TEXT_DASHED_LINE			; Linea
	call NGN_TEXT_PRINT				; Imprimelo
    ; Vuelve
    ret



; ----------------------------------------------------------
; Imprime el pie del menu
; ----------------------------------------------------------
FUNCTION_MAIN_MENU_FOOTER_PRINT:

	ld hl, $0110						; Anchor ACCEPT/CANCEL prompts near bottom block
	call NGN_TEXT_POSITION
	ld hl, TEXT_MAIN_MENU_FOOTER		; Instrucciones del menu
	call NGN_TEXT_PRINT					; Imprimelo

	ld hl, $0114						; Posicion inicial del cuerpo de texto
	call NGN_TEXT_POSITION
    ld hl, TEXT_DASHED_LINE			    ; Linea
	call NGN_TEXT_PRINT				    ; Imprimelo
	ld hl, TEXT_MAIN_MENU_COPYRIGHT     ; Texto del copyright
	call NGN_TEXT_PRINT				    ; Imprimelo
	ld hl, TEXT_DASHED_LINE			    ; Linea
	call NGN_TEXT_PRINT				    ; Imprimelo

    ; Vuelve
    ret



; ----------------------------------------------------------
; Updates main menu cursor via shared list cursor helper
; ----------------------------------------------------------
FUNCTION_MAIN_MENU_PRINT_CURSOR:
    ld hl, MAINMENU_ITEM_SELECTED
    ld bc, ($0200 + MAINMENU_ITEM_START)
    jp UI_DRAW_LIST_CURSOR



; ----------------------------------------------------------
; Shared 39-column SCREEN 0 box drawing & padding helpers
; ----------------------------------------------------------

UI_BOX_ROW_TOP:
    ld d, $C5
    ld e, $C6
    jr UI_BOX_HORIZ_ROW

UI_BOX_ROW_DIV:
    ld d, $C9
    ld e, $CA
    jr UI_BOX_HORIZ_ROW

UI_BOX_ROW_BOT:
    ld d, $C7
    ld e, $C8

UI_BOX_HORIZ_ROW:
    ld a, d
    call $00A2
    ld b, 37
    @@H_LOOP:
        ld a, $C3
        call $00A2
        djnz @@H_LOOP
    ld a, e
    call $00A2
    ld a, $0D
    call $00A2
    ld a, $0A
    jp $00A2


; Draws B empty 39-column box rows
UI_BOX_DRAW_EMPTY_ROWS:
    push bc
    ld a, $C4
    call $00A2
    ld b, 37
    call UI_PRINT_SPACES
    ld a, $C4
    call $00A2
    ld a, $0D
    call $00A2
    ld a, $0A
    call $00A2
    pop bc
    djnz UI_BOX_DRAW_EMPTY_ROWS
    ret


; Prints B space characters ($20)
UI_PRINT_SPACES:
    ld a, $20
    call $00A2
    djnz UI_PRINT_SPACES
    ret


; Prints [db X, Y / dw TextPtr] table at HL until X == 0
UI_PRINT_LABEL_LIST:
    ld a, [hl]
    or a
    ret z
    ld d, a
    inc hl
    ld e, [hl]
    inc hl
    ld c, [hl]
    inc hl
    ld b, [hl]
    inc hl
    push hl
    ex de, hl
    call NGN_TEXT_POSITION
    ld h, b
    ld l, c
    call NGN_TEXT_PRINT
    pop hl
    jr UI_PRINT_LABEL_LIST


; ----------------------------------------------------------
; Shared 32x8 DEFRAG box, legend, separators and abort line
; ----------------------------------------------------------
UI_DRAW_DEFRAG_FRAME:
    ; Row 4: Separator
    ld hl, $0104
    call NGN_TEXT_POSITION
    ld hl, TEXT_DASHED_LINE
    call NGN_TEXT_PRINT

    ; Row 5: Top border of DEFRAG box (cols 4..37)
    ld hl, $0405
    call NGN_TEXT_POSITION
    ld a, $C5
    call $00A2
    call @@HORIZ_32
    ld a, $C6
    call $00A2

    ; Rows 6..13: Sides of DEFRAG box
    ld b, 8
    ld l, 6
    @@SIDES_LOOP:
        push bc
        push hl
        ld h, $04
        call NGN_TEXT_POSITION
        ld a, $C4
        call $00A2
        pop hl
        push hl
        ld h, $25
        call NGN_TEXT_POSITION
        ld a, $C4
        call $00A2
        pop hl
        pop bc
        inc l
        djnz @@SIDES_LOOP

    ; Row 14: Bottom border of DEFRAG box
    ld hl, $040E
    call NGN_TEXT_POSITION
    ld a, $C7
    call $00A2
    call @@HORIZ_32
    ld a, $C8
    call $00A2

    ; Row 15: Legend
    ld hl, $050F
    call NGN_TEXT_POSITION
    ld hl, TEXT_RAM_TEST_LEGEND
    call NGN_TEXT_PRINT

    ; Row 16: Separator
    ld hl, $0110
    call NGN_TEXT_POSITION
    ld hl, TEXT_DASHED_LINE
    call NGN_TEXT_PRINT

    ; Row 17: Initial error counter (ERR:0)
    ld hl, $1B11
    call NGN_TEXT_POSITION
    ld hl, TEXT_RAM_TEST_STATUS_ERR
    call NGN_TEXT_PRINT
    ld bc, $0000
    call NGN_TEXT_PRINT_INTEGER

    ; Row 18: Separator
    ld hl, $0112
    call NGN_TEXT_POSITION
    ld hl, TEXT_DASHED_LINE
    call NGN_TEXT_PRINT

    ; Row 23: Separator
    ld hl, $0117
    call NGN_TEXT_POSITION
    ld hl, TEXT_DASHED_LINE
    call NGN_TEXT_PRINT

    ; Row 24: Abort prompt
    ld hl, $0118
    call NGN_TEXT_POSITION
    ld hl, TEXT_RAM_TEST_ABORT_MSG
    jp NGN_TEXT_PRINT

    @@HORIZ_32:
        ld b, 32
        @@H32_LOOP:
            ld a, $C3
            call $00A2
            djnz @@H32_LOOP
        ret



; ----------------------------------------------------------
; Shared UI & Formatting Helpers
; ----------------------------------------------------------

; Prints HL as 4 uppercase hex digits (UI_PRINT_HEX_WORD)
; or A as 2 uppercase hex digits (UI_PRINT_HEX_BYTE)
; Modifies: AF
UI_PRINT_HEX_WORD:
    ld a, h
    call UI_PRINT_HEX_BYTE
    ld a, l

UI_PRINT_HEX_BYTE:
    push af
    srl a
    srl a
    srl a
    srl a
    call @@NIBBLE
    pop af
    and $0F
    @@NIBBLE:
    add a, $30
    cp $3A
    jr c, @@OUT
    add a, 7
    @@OUT:
    jp $00A2


; Clears B chars from (D, E), then prints null-terminated string HL at (D, E)
UI_PRINT_FIELD:
    push hl                             ; Preserve string pointer
    push de                             ; Preserve coordinates
    push bc                             ; Preserve clear width
    ex de, hl
    call NGN_TEXT_POSITION
    pop bc
    call UI_PRINT_SPACES
    pop hl                              ; Coordinates (D, E)
    call NGN_TEXT_POSITION
    pop hl                              ; String pointer
    jp NGN_TEXT_PRINT


; Erases cursor at OLD (HL+1) and draws it at OPT (HL)
; Input: HL = &OPT (OLD must be at HL+1), B = X col, C = Y base for index 0
UI_DRAW_LIST_CURSOR:
    push hl
    push bc
    inc hl
    ld a, [hl]                          ; A = OLD
    add a, c
    ld l, a
    ld h, b
    call NGN_TEXT_POSITION
    ld hl, TEXT_MAIN_MENU_ITEM_OFF
    call NGN_TEXT_PRINT

    pop bc
    pop hl
    ld a, [hl]                          ; A = OPT
    inc hl
    ld [hl], a                          ; OLD = OPT
    add a, c
    ld l, a
    ld h, b
    call NGN_TEXT_POSITION
    ld hl, TEXT_MAIN_MENU_ITEM_ON
    jp NGN_TEXT_PRINT


; Draws standard test intro screen and waits for ACCEPT or CANCEL
; Input: HL = title string, DE = instructions string, A = !0 to include TEXT_MENU_CANCEL
; Output: Z=1 if ACCEPT pressed, Z=0 if CANCEL pressed
UI_RUN_SIMPLE_MENU:
    push af
    push de
    push hl

    call NGN_TEXT_CLS
    call $0041                          ; [DISSCR]

    call FUNCTION_MAIN_MENU_HEADER_PRINT
    ld hl, $0104
    call NGN_TEXT_POSITION
    pop hl                              ; Title
    call NGN_TEXT_PRINT
    ld hl, TEXT_DASHED_LINE
    call NGN_TEXT_PRINT
    pop hl                              ; Instructions
    call NGN_TEXT_PRINT

    pop af
    or a
    jr z, @@SKIP_CANCEL
    ld hl, TEXT_MENU_CANCEL
    call NGN_TEXT_PRINT
    @@SKIP_CANCEL:

    ld hl, TEXT_MENU_FOOTER
    call NGN_TEXT_PRINT
    call $0044                          ; [ENASCR]

    @@WAIT_KEY:
        call FUNCTION_SYSTEM_HID_READ
        ld a, [SYSKEY_ACCEPT]
        and $02
        jr nz, @@ACCEPTED
        ld a, [SYSKEY_CANCEL]
        and $02
        jr nz, @@CANCELLED
        call NGN_SYSTEM_WAIT_VSYNC
        jr @@WAIT_KEY

    @@ACCEPTED:
    xor a                               ; Z = 1
    ret

    @@CANCELLED:
    ld a, 1
    or a                                ; Z = 0
    ret



; ----------------------------------------------------------
; Shared DEFRAG Test Helpers (RAM / VRAM / Disk)
; ----------------------------------------------------------

; Draws character A at DEFRAG cell index B (0..255)
UI_DEFRAG_DRAW_CELL:
    push af
    ld a, b
    and $1F
    add a, 5                            ; X = 5 + (cell & 31)
    ld h, a
    ld a, b
    srl a
    srl a
    srl a
    srl a
    srl a
    add a, 6                            ; Y = 6 + (cell >> 5)
    ld l, a
    call NGN_TEXT_POSITION
    pop af
    jp $00A2


; Draws initial 256-cell DEFRAG grid (DE = active cell count <= 256)
UI_DEFRAG_INIT_GRID:
    ld hl, $0000
    @@LOOP:
        ld a, h
        cp 1
        ret nc
        push hl
        push de
        ld b, l                         ; Preserve cell index before SBC modifies HL
        or a
        sbc hl, de
        jr nc, @@EMPTY
        ld a, $C2                       ; Pending
        jr @@DRAW
        @@EMPTY:
        ld a, $2D                       ; Empty
        @@DRAW:
        call UI_DEFRAG_DRAW_CELL
        pop de
        pop hl
        inc hl
        jr @@LOOP


; Prints "ERR:<count>    " at Col 27, Row 17 (BC = 16-bit error count)
UI_DEFRAG_PRINT_ERR_COUNT:
    push bc
    ld hl, $1B11
    call NGN_TEXT_POSITION
    ld hl, TEXT_RAM_TEST_STATUS_ERR
    call NGN_TEXT_PRINT
    pop bc
    call NGN_TEXT_PRINT_INTEGER
    ld b, 4
    jp UI_PRINT_SPACES


; Prints ":$XXXX  W:XX  R:XX" from [AddrLo, AddrHi, Wr, Rd] at HL
UI_DEFRAG_PRINT_ERR_SUFFIX:
    ld a, $3A                           ; ':'
    call $00A2
    ld a, $24                           ; '$'
    call $00A2
    ld e, [hl]                          ; Addr Lo
    inc hl
    ld d, [hl]                          ; Addr Hi
    inc hl
    push hl
    ex de, hl
    call UI_PRINT_HEX_WORD
    pop hl
    ld a, $20
    call $00A2
    call $00A2
    ld a, $57                           ; 'W'
    call $00A2
    ld a, $3A                           ; ':'
    call $00A2
    ld a, [hl]                          ; Written
    inc hl
    push hl
    call UI_PRINT_HEX_BYTE
    pop hl
    ld a, $20
    call $00A2
    call $00A2
    ld a, $52                           ; 'R'
    call $00A2
    ld a, $3A                           ; ':'
    call $00A2
    ld a, [hl]                          ; Read
    jp UI_PRINT_HEX_BYTE


; Displays DEFRAG completion/abort summary, plays SFX, waits for ACCEPT/CANCEL
; Input: A = ABORTED flag (0/!0), BC = ERRORS_COUNT (16-bit)
UI_DEFRAG_FINISH:
    or a
    jr nz, @@SHOW_ABORT

    ld a, b
    or c
    jr nz, @@SHOW_ERR

    ld hl, $0113
    call NGN_TEXT_POSITION
    ld hl, TEXT_RAM_TEST_DONE_OK
    call NGN_TEXT_PRINT
    call SFX_FUNCTION_PLAY_PING
    jr @@WAIT_EXIT

    @@SHOW_ERR:
    push bc
    ld hl, $0111
    call NGN_TEXT_POSITION
    ld hl, TEXT_RAM_TEST_DONE_ERR
    call NGN_TEXT_PRINT
    pop bc
    call UI_DEFRAG_PRINT_ERR_COUNT
    call SFX_FUNCTION_PLAY_PONG
    jr @@WAIT_EXIT

    @@SHOW_ABORT:
    ld a, b
    or c
    jr nz, @@SHOW_ABORT_ERR
    ld hl, $0113
    call NGN_TEXT_POSITION
    ld hl, TEXT_RAM_TEST_DONE_ABORT
    call NGN_TEXT_PRINT
    call SFX_FUNCTION_PLAY_PONG
    jr @@WAIT_EXIT

    @@SHOW_ABORT_ERR:
    push bc
    ld hl, $0111
    call NGN_TEXT_POSITION
    ld hl, TEXT_RAM_TEST_DONE_ABORT
    call NGN_TEXT_PRINT
    pop bc
    call UI_DEFRAG_PRINT_ERR_COUNT
    call SFX_FUNCTION_PLAY_PONG

    @@WAIT_EXIT:
    ld hl, $0118
    call NGN_TEXT_POSITION
    ld hl, TEXT_SYSTEM_INFO_EXIT
    call NGN_TEXT_PRINT

    @@EXIT_LOOP:
        call FUNCTION_SYSTEM_HID_READ
        call SFX_FUNCTION_UPDATE

        ld a, [SYSKEY_ACCEPT]
        and $02
        jr nz, @@CLEAN_EXIT

        ld a, [SYSKEY_CANCEL]
        and $02
        jr nz, @@CLEAN_EXIT

        call NGN_SYSTEM_WAIT_VSYNC
        jr @@EXIT_LOOP

    @@CLEAN_EXIT:
    jp SFX_FUNCTION_CLOSE



;***********************************************************
; Fin del archivo
;***********************************************************
MAIN_MENU_COMMON_EOF: