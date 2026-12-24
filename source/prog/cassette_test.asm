;***********************************************************
;
;	MSX DIAGNOSTICS
;	;   Version 2.0.3
;	ASM Z80 MSX
;	Cassette Tests (Azimuth Monitor & Tape BIOS I/O)
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Helper: Blocks CMT tests on MSX turbo R ([$002D] == 3)
; Output: Z=1 if CMT supported, Z=0 if turbo R (user exited)
; ----------------------------------------------------------
CAS_CHECK_TURBO_R:

	ld a, [$002D]
	cp 3
	jr z, @@IS_TURBO_R
	xor a								; Z = 1 (CMT supported)
	ret

	@@IS_TURBO_R:
	call NGN_TEXT_CLS
	call $0041							; [DISSCR]

	call FUNCTION_MAIN_MENU_HEADER_PRINT
	ld hl, $0104
	call NGN_TEXT_POSITION
	ld hl, TEXT_CAS_TURBO_R_TITLE
	call NGN_TEXT_PRINT
	ld hl, TEXT_DASHED_LINE
	call NGN_TEXT_PRINT
	ld hl, TEXT_CAS_TURBO_R_WARN
	call NGN_TEXT_PRINT
	ld hl, TEXT_MENU_CANCEL
	call NGN_TEXT_PRINT

	call $0044							; [ENASCR]

	@@WAIT_LOOP:
		call FUNCTION_SYSTEM_HID_READ
		ld a, [SYSKEY_CANCEL]
		and $02
		jr nz, @@EXIT_UNSUP
		call NGN_SYSTEM_WAIT_VSYNC
		jr @@WAIT_LOOP

	@@EXIT_UNSUP:
	ld a, 1
	or a								; Z = 0 (unsupported)
	ret



; ----------------------------------------------------------
; 4. Azimuth Monitor Menu & Console
; ----------------------------------------------------------
FUNCTION_AZIMUTH_MONITOR_MENU:

	call CAS_CHECK_TURBO_R
	ret nz

	ld hl, TEXT_AZIMUTH_MENU_TITLE
	ld de, TEXT_AZIMUTH_MENU_INSTRUCTIONS
	ld a, 1
	call UI_RUN_SIMPLE_MENU
	ret nz
	jp FUNCTION_AZIMUTH_MONITOR_RUN



; ----------------------------------------------------------
; Live Azimuth & Signal Monitor execution
; ----------------------------------------------------------
FUNCTION_AZIMUTH_MONITOR_RUN:

	; Initial state
	xor a
	ld [(NGN_RAM_BUFFER + CASTEST_MOTOR_ON)], a
	ld [(NGN_RAM_BUFFER + CASTEST_AUDIO_MON)], a
	ld [(NGN_RAM_BUFFER + CASTEST_EDGE_COUNT)], a
	ld [(NGN_RAM_BUFFER + CASTEST_EDGE_COUNT + 1)], a
	ld [(NGN_RAM_BUFFER + CASTEST_LAST_STATE)], a

	ld a, 1
	ld [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)], a
	ld [(NGN_RAM_BUFFER + CASTEST_MENU_OLD)], a

	; Lock CPU at 3.58 MHz for consistent R14 sampling
	call FUNCTION_VDP_FORCE_Z80_NORMAL
	ld [(NGN_RAM_BUFFER + CASTEST_TURBO_PREV)], a

	call NGN_PSG_INIT

	; Draw Azimuth console
	call NGN_TEXT_CLS
	call $0041							; [DISSCR]

	call CAS_AZIM_DRAW_FRAME

	call @@PRINT_CURSOR
	call $0044							; [ENASCR]

	@@LOOP:

		call FUNCTION_SYSTEM_HID_READ

		; Cancel exits cleanly
		ld a, [SYSKEY_CANCEL]
		and $02
		jp nz, @@EXIT

		; Cursor Up
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@CHECK_DOWN
		ld a, [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)]
		dec a
		cp CASTEST_AZIM_FIRST_OPT
		jr nz, @@UPDATE_CURSOR
		ld a, (CASTEST_AZIM_FIRST_OPT + 1)
		jr @@UPDATE_CURSOR

		; Cursor Down
		@@CHECK_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@CHECK_TOGGLE
		ld a, [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)]
		inc a
		cp CASTEST_AZIM_LAST_OPT
		jr nz, @@UPDATE_CURSOR
		ld a, (CASTEST_AZIM_LAST_OPT - 1)

		@@UPDATE_CURSOR:
		ld [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)], a
		call @@PRINT_CURSOR

		; Toggle active option via ACCEPT / LEFT / RIGHT
		@@CHECK_TOGGLE:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr nz, @@DO_TOGGLE
		ld a, [SYSKEY_RIGHT]
		and $02
		jr nz, @@DO_TOGGLE
		ld a, [SYSKEY_LEFT]
		and $02
		jr z, @@DO_SAMPLE

		@@DO_TOGGLE:
		ld a, [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)]
		cp 1
		jr nz, @@TOGGLE_AUDIO

		; Toggle Motor Relay (REM)
		ld a, [(NGN_RAM_BUFFER + CASTEST_MOTOR_ON)]
		xor 1
		call CAS_SET_MOTOR
		ld l, 6
		call CAS_PRINT_ON_OFF_ROW
		jr @@DO_SAMPLE

		; Toggle 1-bit PSG Audio Monitor
		@@TOGGLE_AUDIO:
		ld a, [(NGN_RAM_BUFFER + CASTEST_AUDIO_MON)]
		xor 1
		ld [(NGN_RAM_BUFFER + CASTEST_AUDIO_MON)], a
		or a
		jr z, @@DISABLE_AUDIO
		di
		ld a, 7
		out [$A0], a
		ld a, $BF						; Disable tones/noise, keep R14=in R15=out
		out [$A1], a
		ld a, 8
		out [$A0], a
		xor a
		out [$A1], a
		ei
		jr @@PRINT_AUDIO_STATE

		@@DISABLE_AUDIO:
		call NGN_PSG_INIT

		@@PRINT_AUDIO_STATE:
		ld l, 7
		ld a, [(NGN_RAM_BUFFER + CASTEST_AUDIO_MON)]
		call CAS_PRINT_ON_OFF_ROW

		; Sample PSG R14 bit 7 (CAS IN) and update UI
		@@DO_SAMPLE:
		call CAS_AZIMUTH_SAMPLE
		call CAS_AZIMUTH_DRAW_METRICS

		call NGN_SYSTEM_WAIT_VSYNC
		jp @@LOOP


	@@EXIT:
	xor a
	call CAS_SET_MOTOR
	call NGN_PSG_INIT
	ld a, [(NGN_RAM_BUFFER + CASTEST_TURBO_PREV)]
	jp FUNCTION_VDP_RESTORE_TURBO


	@@PRINT_CURSOR:
		ld hl, (NGN_RAM_BUFFER + CASTEST_MENU_OPT)
		ld bc, ($0300 + CASTEST_AZIM_ITEM_START - 1)
		jp UI_DRAW_LIST_CURSOR



; ----------------------------------------------------------
; Samples PSG R14 bit 7 for ~9.6 ms (384 iterations @ 3.58 MHz)
; Optionally drives PSG Channel A R8 as 1-bit audio DAC
; ----------------------------------------------------------
CAS_AZIMUTH_SAMPLE:

	ld a, [(NGN_RAM_BUFFER + CASTEST_AUDIO_MON)]
	ld c, a

	di
	ld a, 14
	out [$A0], a
	in a, [$A2]
	and $80
	ld b, a								; B = initial CAS IN bit 7

	ld hl, $0000						; HL = edge transition count
	ld de, 384							; Fixed sampling window

	@@SAMPLE_LOOP:
		ld a, 14
		out [$A0], a
		in a, [$A2]
		and $80
		cp b
		jr z, @@NO_EDGE
		ld b, a
		inc hl
		@@NO_EDGE:
		ld a, c
		or a
		jr z, @@SKIP_AUDIO

		; Drive Channel A volume as 1-bit DAC
		ld a, 8
		out [$A0], a
		ld a, b
		or a
		jr z, @@VOL_ZERO
		ld a, 12
		@@VOL_ZERO:
		out [$A1], a
		jr @@NEXT_ITER

		; Timing compensation when audio monitor is off (~69T raw / 78T w/ M1)
		@@SKIP_AUDIO:
		ld a, 3
		@@PAD_WAIT:
			dec a
			jr nz, @@PAD_WAIT
		ld a, 0								; 7T pad (do not optimize to XOR A)

		@@NEXT_ITER:
		dec de
		ld a, d
		or e
		jr nz, @@SAMPLE_LOOP

	ei

	ld [(NGN_RAM_BUFFER + CASTEST_EDGE_COUNT)], hl
	ld a, b
	ld [(NGN_RAM_BUFFER + CASTEST_LAST_STATE)], a
	ret



; ----------------------------------------------------------
; Updates Level bar, Edge count, Wave and Activity state
; ----------------------------------------------------------
CAS_AZIMUTH_DRAW_METRICS:

	; Draw 16-segment level bar = min(16, EDGE_COUNT / 2)
	ld hl, [(NGN_RAM_BUFFER + CASTEST_EDGE_COUNT)]
	srl h
	rr l
	ld a, h
	or a
	jr nz, @@BAR_MAX
	ld a, l
	cp 17
	jr c, @@BAR_READY
	@@BAR_MAX:
	ld a, 16

	@@BAR_READY:
	ld c, a								; C = filled blocks (0..16)
	ld hl, $0B0B						; Col 11, Row 11
	call NGN_TEXT_POSITION
	ld b, 16
	ld d, 0
	@@BAR_LOOP:
		ld a, d
		cp c
		jr nc, @@BAR_OFF
		ld a, $C1						; Filled square
		jr @@BAR_OUT
		@@BAR_OFF:
		ld a, $C2						; Small square
		@@BAR_OUT:
		call $00A2
		inc d
		djnz @@BAR_LOOP

	; Print transition count at Col 29, Row 11
	ld hl, $1D0B
	call NGN_TEXT_POSITION
	ld a, [(NGN_RAM_BUFFER + CASTEST_EDGE_COUNT)]
	ld c, a
	ld a, [(NGN_RAM_BUFFER + CASTEST_EDGE_COUNT + 1)]
	ld b, a
	call NGN_TEXT_PRINT_INTEGER
	ld b, 3
	call UI_PRINT_SPACES

	; Print WAVE (LOW/HIGH) at Col 11, Row 12
	ld hl, $0B0C
	call NGN_TEXT_POSITION
	ld a, [(NGN_RAM_BUFFER + CASTEST_LAST_STATE)]
	or a
	jr nz, @@WAVE_HIGH
	ld hl, TEXT_CAS_WAVE_LOW
	jr @@PRINT_WAVE
	@@WAVE_HIGH:
	ld hl, TEXT_CAS_WAVE_HIGH
	@@PRINT_WAVE:
	call NGN_TEXT_PRINT

	; Print STATE (ACTIVE if EDGE_COUNT >= 4, else IDLE) at Col 27, Row 12
	ld hl, $1B0C
	call NGN_TEXT_POSITION
	ld hl, [(NGN_RAM_BUFFER + CASTEST_EDGE_COUNT)]
	ld de, 4
	or a
	sbc hl, de
	jr c, @@STATE_IDLE
	ld hl, TEXT_CAS_STATE_ACTIVE
	jr @@PRINT_STATE
	@@STATE_IDLE:
	ld hl, TEXT_CAS_STATE_IDLE
	@@PRINT_STATE:
	jp NGN_TEXT_PRINT



; ----------------------------------------------------------
; 5. Tape Test Menu (1200 / 2400 bps BIOS I/O)
; ----------------------------------------------------------
FUNCTION_TAPE_TEST_MENU:

	call CAS_CHECK_TURBO_R
	ret nz

	ld hl, TEXT_TAPE_MENU_TITLE
	ld de, TEXT_TAPE_MENU_INSTRUCTIONS
	ld a, 1
	call UI_RUN_SIMPLE_MENU
	ret nz
	jp FUNCTION_TAPE_TEST_RUN



; ----------------------------------------------------------
; Tape Test Console execution
; ----------------------------------------------------------
FUNCTION_TAPE_TEST_RUN:

	xor a
	ld [(NGN_RAM_BUFFER + CASTEST_MOTOR_ON)], a
	ld [(NGN_RAM_BUFFER + CASTEST_BAUD_RATE)], a
	ld [(NGN_RAM_BUFFER + CASTEST_HAS_SESSION)], a
	ld [(NGN_RAM_BUFFER + CASTEST_SEED_LO)], a
	ld [(NGN_RAM_BUFFER + CASTEST_SEED_HI)], a

	ld a, 1
	ld [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)], a
	ld [(NGN_RAM_BUFFER + CASTEST_MENU_OLD)], a

	; Lock CPU at 3.58 MHz for consistent BIOS tape I/O timing
	call FUNCTION_VDP_FORCE_Z80_NORMAL
	ld [(NGN_RAM_BUFFER + CASTEST_TURBO_PREV)], a

	call NGN_TEXT_CLS
	call $0041							; [DISSCR]

	call CAS_TAPE_DRAW_FRAME

	call @@PRINT_CURSOR
	call $0044							; [ENASCR]

	@@LOOP:

		call FUNCTION_SYSTEM_HID_READ
		call SFX_FUNCTION_UPDATE

		; Cancel exits cleanly
		ld a, [SYSKEY_CANCEL]
		and $02
		jp nz, @@EXIT

		; Cursor Up
		ld a, [SYSKEY_UP]
		and $02
		jr z, @@CHECK_DOWN
		ld a, [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)]
		dec a
		cp CASTEST_TAPE_FIRST_OPT
		jr nz, @@UPDATE_CURSOR
		ld a, (CASTEST_TAPE_FIRST_OPT + 1)
		jr @@UPDATE_CURSOR

		; Cursor Down
		@@CHECK_DOWN:
		ld a, [SYSKEY_DOWN]
		and $02
		jr z, @@CHECK_ACTION
		ld a, [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)]
		inc a
		cp CASTEST_TAPE_LAST_OPT
		jr nz, @@UPDATE_CURSOR
		ld a, (CASTEST_TAPE_LAST_OPT - 1)

		@@UPDATE_CURSOR:
		ld [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)], a
		call @@PRINT_CURSOR

		; Trigger action on ACCEPT (or LEFT/RIGHT for option 1: Baud)
		@@CHECK_ACTION:
		ld a, [SYSKEY_ACCEPT]
		and $02
		jr nz, @@RUN_OPTION

		ld a, [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)]
		cp 2
		jr nc, @@WAIT_VSYNC				; Left/Right only affect Baud Rate

		ld a, [SYSKEY_RIGHT]
		and $02
		jr nz, @@RUN_OPTION
		ld a, [SYSKEY_LEFT]
		and $02
		jr z, @@WAIT_VSYNC

		@@RUN_OPTION:
		ld a, [(NGN_RAM_BUFFER + CASTEST_MENU_OPT)]
		cp 1
		jr nz, @@OPT_2

		; Option 1: Toggle 1200 / 2400 bps
		ld a, [(NGN_RAM_BUFFER + CASTEST_BAUD_RATE)]
		xor 1
		ld [(NGN_RAM_BUFFER + CASTEST_BAUD_RATE)], a
		call CAS_APPLY_BAUD_TIMING
		call @@PRINT_BAUD_VAL
		jr @@WAIT_VSYNC

		@@OPT_2:
		; Option 2: Guided Write -> Rewind -> Read & Verify test
		call CAS_TAPE_RUN_SEQUENCE

		@@WAIT_VSYNC:
		call NGN_SYSTEM_WAIT_VSYNC
		jp @@LOOP


	@@EXIT:
	call SFX_FUNCTION_CLOSE
	xor a
	call CAS_SET_MOTOR
	xor a
	ld [(NGN_RAM_BUFFER + CASTEST_BAUD_RATE)], a
	call CAS_APPLY_BAUD_TIMING			; Always restore default 1200 bps
	ld a, [(NGN_RAM_BUFFER + CASTEST_TURBO_PREV)]
	jp FUNCTION_VDP_RESTORE_TURBO


	@@PRINT_CURSOR:
		ld hl, (NGN_RAM_BUFFER + CASTEST_MENU_OPT)
		ld bc, ($0300 + CASTEST_TAPE_ITEM_START - 1)
		jp UI_DRAW_LIST_CURSOR

	@@PRINT_BAUD_VAL:
		ld hl, $1906					; Col 25, Row 6
		call NGN_TEXT_POSITION
		ld a, [(NGN_RAM_BUFFER + CASTEST_BAUD_RATE)]
		or a
		jr nz, @@BAUD_2400
		ld hl, TEXT_CAS_BAUD_1200
		jp NGN_TEXT_PRINT
		@@BAUD_2400:
		ld hl, TEXT_CAS_BAUD_2400
		jp NGN_TEXT_PRINT



; ----------------------------------------------------------
; Guided Write -> Rewind -> Read & Verify test sequence
; ----------------------------------------------------------
CAS_TAPE_RUN_SEQUENCE:

	call CAS_CLEAR_DETAIL

	; Step 1: Prompt user to press REC & ACCEPT
	ld hl, TEXT_CAS_STEP_REC
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_WAIT_KEY
	call CAS_PRINT_RESULT
	call CAS_WAIT_STEP_KEY
	jr nz, @@USER_CANCEL

	; Write 1024-byte test block to tape (turns REM OFF on completion)
	call CAS_TAPE_WRITE_BLOCK
	ret nz								; Aborted by CTRL+STOP

	; Step 2: Prompt user to press REWIND & ACCEPT (turns REM ON if accepted)
	ld hl, TEXT_CAS_STEP_REWIND
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_WAIT_KEY
	call CAS_PRINT_RESULT
	call CAS_WAIT_STEP_KEY
	jr nz, @@USER_CANCEL

	ld a, 1
	call CAS_TAPE_SET_MOTOR				; Engage REM so cassette can rewind

	; Step 3: Rewinding / Ready to Verify? (turns REM OFF on ACCEPT or CANCEL)
	ld hl, TEXT_CAS_STEP_READY_VER
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_WAIT_KEY
	call CAS_PRINT_RESULT
	call CAS_WAIT_STEP_KEY
	push af								; Preserve Z/NZ (ACCEPT/CANCEL)
	xor a
	call CAS_TAPE_SET_MOTOR				; Always stop motor before continuing/exiting
	pop af
	jr nz, @@USER_CANCEL

	; Step 4: Prompt user to press PLAY & ACCEPT
	ld hl, TEXT_CAS_STEP_PLAY
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_WAIT_KEY
	call CAS_PRINT_RESULT
	call CAS_WAIT_STEP_KEY
	jr nz, @@USER_CANCEL

	; Read back & verify 1024-byte block
	jp CAS_TAPE_READ_VERIFY

	@@USER_CANCEL:
	ld hl, TEXT_CAS_STEP_READY
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_CANCELLED
	call CAS_PRINT_RESULT
	jp SFX_FUNCTION_PLAY_PONG


; Waits for ACCEPT (Z=1) or CANCEL (Z=0) between guided steps
CAS_WAIT_STEP_KEY:
	@@WAIT:
		call FUNCTION_SYSTEM_HID_READ
		call SFX_FUNCTION_UPDATE

		ld a, [SYSKEY_ACCEPT]
		and $02
		jr nz, @@ACCEPT

		ld a, [SYSKEY_CANCEL]
		and $02
		jr nz, @@CANCEL

		call NGN_SYSTEM_WAIT_VSYNC
		jr @@WAIT

	@@ACCEPT:
	xor a								; Z = 1
	ret

	@@CANCEL:
	ld a, 1
	or a								; Z = 0
	ret



; ----------------------------------------------------------
; Writes 1024-byte handshake + hashed pattern via BIOS TAPOON/TAPOUT
; Output: Z=1 if completed, Z=0 if aborted by CTRL+STOP
; ----------------------------------------------------------
CAS_TAPE_WRITE_BLOCK:

	call SFX_FUNCTION_CLOSE
	ld hl, TEXT_CAS_STEP_WRITING
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_DET_CLEAR
	call CAS_PRINT_RESULT
	call CAS_CLEAR_DETAIL

	; Stir PRNG with Z80 R refresh register and generate 16-bit session hash
	ld a, r
	ld b, a
	ld a, [NGN_RANDOM_SEED]
	xor b
	ld [NGN_RANDOM_SEED], a
	call NGN_SYSTEM_RANDOM_NUMBER
	ld [(NGN_RAM_BUFFER + CASTEST_SEED_LO)], a
	ld [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_LO)], a
	call NGN_SYSTEM_RANDOM_NUMBER
	ld [(NGN_RAM_BUFFER + CASTEST_SEED_HI)], a
	ld [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_HI)], a
	ld a, 1
	ld [(NGN_RAM_BUFFER + CASTEST_HAS_SESSION)], a

	; Build 1024-byte frame ("MSXD" + seed + ~seed + seeded 4 patterns)
	ld hl, (NGN_RAM_BUFFER + CASTEST_BUF)
	ld de, $0000
	@@FILL_PAT:
		call CAS_GET_PATTERN_BYTE
		ld [hl], a
		inc hl
		inc de
		ld a, d
		cp 4
		jr nz, @@FILL_PAT

	; Apply selected baud rate timing ($F3FC / $F401 -> $F406)
	call CAS_APPLY_BAUD_TIMING

	; Reflect BIOS motor ON during TAPOON..TAPOOF
	ld a, 1
	ld [(NGN_RAM_BUFFER + CASTEST_MOTOR_ON)], a
	ld hl, $0D0A
	call CAS_PRINT_ON_OFF_POS

	; Start tape write with long header (A = 1)
	ld a, 1
	call $00EA							; [TAPOON]
	jr c, @@WRITE_ABORT

	ld hl, (NGN_RAM_BUFFER + CASTEST_BUF)
	ld de, CASTEST_BLOCK_SIZE			; 1024 bytes
	@@WR_LOOP:
		push de
		push hl
		ld a, [hl]
		call $00ED						; [TAPOUT]
		pop hl
		pop de
		jr c, @@WRITE_ABORT
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@WR_LOOP

	call $00F0							; [TAPOOF]
	ei

	; Sync Motor OFF state (BIOS TAPOOF turns motor off)
	xor a
	call CAS_TAPE_SET_MOTOR

	call CAS_PRINT_TAPE_HASH
	call SFX_FUNCTION_PLAY_PING
	xor a								; Z = 1 (success)
	ret

	@@WRITE_ABORT:
	call $00F0							; [TAPOOF]
	ei
	xor a
	call CAS_TAPE_SET_MOTOR

	ld hl, TEXT_CAS_STEP_READY
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_ABORTED
	call CAS_PRINT_RESULT
	call SFX_FUNCTION_PLAY_PONG
	ld a, 1
	or a								; Z = 0 (aborted)
	ret



; ----------------------------------------------------------
; Reads & verifies 1024-byte handshake + hashed block via TAPION/TAPIN
; ----------------------------------------------------------
CAS_TAPE_READ_VERIFY:

	call SFX_FUNCTION_CLOSE
	ld hl, TEXT_CAS_STEP_READING
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_DET_CLEAR
	call CAS_PRINT_RESULT
	call CAS_CLEAR_DETAIL

	; Reflect BIOS motor ON during TAPION..TAPIOF
	ld a, 1
	ld [(NGN_RAM_BUFFER + CASTEST_MOTOR_ON)], a
	ld hl, $0D0A
	call CAS_PRINT_ON_OFF_POS

	; Wait for tape header (BIOS auto-detects 1200/2400 bps)
	call $00E1							; [TAPION]
	jp c, @@READ_ABORT

	ld hl, (NGN_RAM_BUFFER + CASTEST_BUF)
	ld de, CASTEST_BLOCK_SIZE			; 1024 bytes
	@@RD_LOOP:
		push de
		push hl
		call $00E4						; [TAPIN]
		pop hl
		pop de
		jp c, @@READ_ABORT
		ld [hl], a
		inc hl
		dec de
		ld a, d
		or e
		jr nz, @@RD_LOOP

	call $00E7							; [TAPIOF]
	ei

	; Sync Motor OFF state (BIOS TAPIOF turns motor off)
	xor a
	call CAS_TAPE_SET_MOTOR

	; 1. Verify "MSXD" magic handshake at bytes 0..3
	ld hl, (NGN_RAM_BUFFER + CASTEST_BUF)
	ld de, CAS_MAGIC_HDR
	ld b, 4
	@@CHK_MAGIC:
		ld a, [de]
		cp [hl]
		jp nz, @@NO_HANDSHAKE
		inc hl
		inc de
		djnz @@CHK_MAGIC

	; 2. Read tape hash (bytes 4..5) and verify complement (bytes 6..7)
	ld a, [(NGN_RAM_BUFFER + CASTEST_BUF + 4)]
	ld [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_LO)], a
	ld c, a
	ld a, [(NGN_RAM_BUFFER + CASTEST_BUF + 5)]
	ld [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_HI)], a
	ld b, a

	ld a, [(NGN_RAM_BUFFER + CASTEST_BUF + 6)]
	xor $FF
	cp c
	jp nz, @@HDR_CORRUPT
	ld a, [(NGN_RAM_BUFFER + CASTEST_BUF + 7)]
	xor $FF
	cp b
	jp nz, @@HDR_CORRUPT

	; 3. Verify tape hash matches current write session
	ld a, [(NGN_RAM_BUFFER + CASTEST_HAS_SESSION)]
	or a
	jr z, @@DO_VERIFY

	ld a, [(NGN_RAM_BUFFER + CASTEST_SEED_LO)]
	cp c
	jp nz, @@HASH_MISMATCH
	ld a, [(NGN_RAM_BUFFER + CASTEST_SEED_HI)]
	cp b
	jr z, @@DO_VERIFY

	@@HASH_MISMATCH:
	ld hl, TEXT_CAS_STEP_DONE
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_FAILED
	call CAS_PRINT_RESULT
	call CAS_PRINT_BAD_HASH
	jp SFX_FUNCTION_PLAY_PONG

	@@HDR_CORRUPT:
	ld a, [(NGN_RAM_BUFFER + CASTEST_HAS_SESSION)]
	or a
	jr z, @@DO_VERIFY
	ld a, [(NGN_RAM_BUFFER + CASTEST_SEED_LO)]
	ld [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_LO)], a
	ld a, [(NGN_RAM_BUFFER + CASTEST_SEED_HI)]
	ld [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_HI)], a

	; 4. Verify all 1024 received bytes against expected header + seeded payload
	@@DO_VERIFY:
	xor a
	ld [(NGN_RAM_BUFFER + CASTEST_ERR_COUNT)], a
	ld [(NGN_RAM_BUFFER + CASTEST_ERR_COUNT + 1)], a
	ld [(NGN_RAM_BUFFER + CASTEST_HAS_ERR)], a

	ld hl, (NGN_RAM_BUFFER + CASTEST_BUF)
	ld de, $0000						; D = block (0..3), E = offset (0..255)
	@@VER_LOOP:
		call CAS_GET_PATTERN_BYTE
		ld c, a							; C = expected byte
		ld b, [hl]						; B = received byte
		cp b
		jr z, @@VER_NEXT

		; Record first mismatch details
		ld a, [(NGN_RAM_BUFFER + CASTEST_HAS_ERR)]
		or a
		jr nz, @@INC_ERR
		ld a, 1
		ld [(NGN_RAM_BUFFER + CASTEST_HAS_ERR)], a
		ld [(NGN_RAM_BUFFER + CASTEST_FIRST_ERR_IDX)], de
		ld a, c
		ld [(NGN_RAM_BUFFER + CASTEST_FIRST_ERR_EXP)], a
		ld a, b
		ld [(NGN_RAM_BUFFER + CASTEST_FIRST_ERR_GOT)], a

		@@INC_ERR:
		push hl
		ld hl, [(NGN_RAM_BUFFER + CASTEST_ERR_COUNT)]
		inc hl
		ld [(NGN_RAM_BUFFER + CASTEST_ERR_COUNT)], hl
		pop hl

		@@VER_NEXT:
		inc hl
		inc de
		ld a, d
		cp 4
		jr nz, @@VER_LOOP

	ld a, [(NGN_RAM_BUFFER + CASTEST_HAS_ERR)]
	or a
	jr nz, @@VERIFY_FAIL

	ld hl, TEXT_CAS_STEP_DONE
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_PASSED
	call CAS_PRINT_RESULT
	call CAS_PRINT_TAPE_HASH
	jp SFX_FUNCTION_PLAY_PING

	@@NO_HANDSHAKE:
	ld hl, TEXT_CAS_STEP_DONE
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_FAILED
	call CAS_PRINT_RESULT
	ld hl, TEXT_CAS_DET_NO_FILE
	call CAS_PRINT_DETAIL
	jp SFX_FUNCTION_PLAY_PONG

	@@VERIFY_FAIL:
	ld hl, TEXT_CAS_STEP_DONE
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_FAILED
	call CAS_PRINT_RESULT

	ld hl, $0D0D
	call NGN_TEXT_POSITION
	ld hl, TEXT_RAM_TEST_STATUS_ERR
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + CASTEST_ERR_COUNT)]
	ld c, a
	ld a, [(NGN_RAM_BUFFER + CASTEST_ERR_COUNT + 1)]
	ld b, a
	call NGN_TEXT_PRINT_INTEGER
	ld hl, TEXT_CAS_DET_AT
	call NGN_TEXT_PRINT
	ld hl, [(NGN_RAM_BUFFER + CASTEST_FIRST_ERR_IDX)]
	call UI_PRINT_HEX_WORD
	ld hl, TEXT_CAS_DET_W
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + CASTEST_FIRST_ERR_EXP)]
	call UI_PRINT_HEX_BYTE
	ld hl, TEXT_CAS_DET_R
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + CASTEST_FIRST_ERR_GOT)]
	call UI_PRINT_HEX_BYTE
	jp SFX_FUNCTION_PLAY_PONG

	@@READ_ABORT:
	call $00E7							; [TAPIOF]
	ei
	xor a
	call CAS_TAPE_SET_MOTOR

	ld hl, TEXT_CAS_STEP_READY
	call CAS_PRINT_STEP
	ld hl, TEXT_CAS_RES_ABORTED
	call CAS_PRINT_RESULT
	jp SFX_FUNCTION_PLAY_PONG



; ----------------------------------------------------------
; Procedural Frame & Field Helpers
; ----------------------------------------------------------

CAS_AZIM_DRAW_FRAME:
	call UI_BOX_ROW_TOP
	ld b, 1
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 1
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 2
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 1
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 2
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_BOT
	ld hl, TEXT_AZIM_FOOTER
	call NGN_TEXT_PRINT
	ld hl, CAS_AZIM_LABELS
	jp UI_PRINT_LABEL_LIST

CAS_AZIM_LABELS:
	db	3, 2
	dw	TEXT_AZIM_HDR_TITLE
	db	3, 4
	dw	TEXT_CAS_OPT_HDR
	db	5, 6
	dw	TEXT_CAS_LBL_MOTOR
	db	5, 7
	dw	TEXT_CAS_LBL_AUDIO
	db	3, 9
	dw	TEXT_AZIM_HDR_SIG
	db	3, 11
	dw	TEXT_AZIM_LBL_LVL
	db	3, 12
	dw	TEXT_AZIM_LBL_WAVE
	db	0

CAS_TAPE_DRAW_FRAME:
	call UI_BOX_ROW_TOP
	ld b, 1
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 1
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 2
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_DIV
	ld b, 5
	call UI_BOX_DRAW_EMPTY_ROWS
	call UI_BOX_ROW_BOT
	ld hl, TEXT_TAPE_FOOTER
	call NGN_TEXT_PRINT
	ld hl, CAS_TAPE_LABELS
	jp UI_PRINT_LABEL_LIST

CAS_TAPE_LABELS:
	db	3, 2
	dw	TEXT_TAPE_HDR_TITLE
	db	3, 4
	dw	TEXT_CAS_OPT_HDR
	db	5, 6
	dw	TEXT_CAS_LBL_BAUD
	db	5, 7
	dw	TEXT_CAS_LBL_START
	db	3, 9
	dw	TEXT_TAPE_LBL_PAT
	db	3, 10
	dw	TEXT_TAPE_LBL_REM
	db	3, 11
	dw	TEXT_TAPE_LBL_STEP
	db	3, 12
	dw	TEXT_TAPE_LBL_RES
	db	3, 13
	dw	TEXT_TAPE_LBL_DET
	db	0

CAS_PRINT_STEP:
	ld e, 11
	jr CAS_PRINT_FIELD

CAS_PRINT_RESULT:
	ld e, 12
	jr CAS_PRINT_FIELD

CAS_CLEAR_DETAIL:
	ld hl, TEXT_CAS_DET_CLEAR

CAS_PRINT_DETAIL:
	ld e, 13

; Clears Col 13..38 (26 chars) on Row E, then prints HL at (13, E)
CAS_PRINT_FIELD:
	ld d, $0D
	ld b, 26
	jp UI_PRINT_FIELD



; ----------------------------------------------------------
; Low-level CMT helpers
; ----------------------------------------------------------

; Input: A = 0 (OFF) or 1 (ON)
CAS_SET_MOTOR:
	ld [(NGN_RAM_BUFFER + CASTEST_MOTOR_ON)], a
	push af
	call $00F3							; [STMOTR]
	pop af
	ret


; Copies 5-byte BIOS baud timing block (CS120 or CS240) to $F406
CAS_APPLY_BAUD_TIMING:
	ld a, [(NGN_RAM_BUFFER + CASTEST_BAUD_RATE)]
	or a
	jr nz, @@SEL_2400
	ld hl, $F3FC						; [CS120]
	jr @@COPY_TIMING
	@@SEL_2400:
	ld hl, $F401						; [CS240]
	@@COPY_TIMING:
	ld de, $F406						; [LOW/HIGH/HEADER]
	ld bc, 5
	ldir
	ret


; Sets motor state A (0/!0) and updates Tape Test REM indicator at (13, 10)
CAS_TAPE_SET_MOTOR:
	call CAS_SET_MOTOR
	ld hl, $0D0A						; Col 13, Row 10

; Prints "ON " or "OFF" at HL according to A (0/!0)
CAS_PRINT_ON_OFF_POS:
	push af
	call NGN_TEXT_POSITION
	pop af
	or a
	jr nz, @@IS_ON
	ld hl, TEXT_CAS_VAL_OFF
	jp NGN_TEXT_PRINT
	@@IS_ON:
	ld hl, TEXT_CAS_VAL_ON
	jp NGN_TEXT_PRINT


; Prints "ON " or "OFF" at Col 25, Row L according to A (0/!0)
CAS_PRINT_ON_OFF_ROW:
	ld h, $19							; Col 25
	jr CAS_PRINT_ON_OFF_POS


; Prints "HASH:$XXXX" in the DETAIL field
CAS_PRINT_TAPE_HASH:
	ld hl, $0D0D
	call NGN_TEXT_POSITION
	ld hl, TEXT_CAS_DET_HASH
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_HI)]
	call UI_PRINT_HEX_BYTE
	ld a, [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_LO)]
	jp UI_PRINT_HEX_BYTE


; Prints "WRONG HASH ($XXXX)" in the DETAIL field
CAS_PRINT_BAD_HASH:
	ld hl, $0D0D
	call NGN_TEXT_POSITION
	ld hl, TEXT_CAS_DET_BAD_HASH
	call NGN_TEXT_PRINT
	ld a, [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_HI)]
	call UI_PRINT_HEX_BYTE
	ld a, [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_LO)]
	call UI_PRINT_HEX_BYTE
	ld a, $29							; ')'
	jp $00A2


; Returns expected byte in A for block D (0..3) and offset E (0..255)
; Uses CASTEST_TAPE_SEED_LO/HI for header (0..7) and payload XOR
; Preserves BC, DE, HL
CAS_GET_PATTERN_BYTE:
	ld a, d
	or a
	jr nz, @@PAYLOAD_PAT
	ld a, e
	cp 8
	jr nc, @@PAYLOAD_PAT

	; Header bytes 0..7: "MSXD" + SEED_LO/HI + ~SEED_LO/HI
	cp 4
	jr nc, @@HDR_SEED
	push hl
	ld hl, CAS_MAGIC_HDR
	add a, l
	ld l, a
	jr nc, @@HDR_NO_CARRY
	inc h
	@@HDR_NO_CARRY:
	ld a, [hl]
	pop hl
	ret

	@@HDR_SEED:
	cp 4
	jr nz, @@HDR_S5
	ld a, [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_LO)]
	ret
	@@HDR_S5:
	cp 5
	jr nz, @@HDR_S6
	ld a, [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_HI)]
	ret
	@@HDR_S6:
	cp 6
	jr nz, @@HDR_S7
	ld a, [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_LO)]
	xor $FF
	ret
	@@HDR_S7:
	ld a, [(NGN_RAM_BUFFER + CASTEST_TAPE_SEED_HI)]
	xor $FF
	ret

	@@PAYLOAD_PAT:
	ld a, d
	or a
	jr nz, @@PAT_B1
	ld a, e
	xor $55
	jr @@APPLY_SEED
	@@PAT_B1:
	cp 1
	jr nz, @@PAT_B2
	ld a, e
	xor $AA
	jr @@APPLY_SEED
	@@PAT_B2:
	cp 2
	jr nz, @@PAT_B3
	xor a
	jr @@APPLY_SEED
	@@PAT_B3:
	ld a, $FF

	@@APPLY_SEED:
	bit 0, e
	jr nz, @@USE_SEED_HI
	push hl
	ld hl, (NGN_RAM_BUFFER + CASTEST_TAPE_SEED_LO)
	xor [hl]
	pop hl
	ret
	@@USE_SEED_HI:
	push hl
	ld hl, (NGN_RAM_BUFFER + CASTEST_TAPE_SEED_HI)
	xor [hl]
	pop hl
	ret

CAS_MAGIC_HDR:
	db	"MSXD"



;***********************************************************
; End of file
;***********************************************************
CASSETTE_TEST_EOF: