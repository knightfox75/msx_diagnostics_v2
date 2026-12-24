;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.3
;   ASM Z80 MSX
;   Definicion de constantes
;   (C) 2027 Cesar Rincon "NightFox"
;   https://nightfoxandco.com
;
;***********************************************************



; ----------------------------------------------------------
; Sistema
; ----------------------------------------------------------

SYSTEM_KEYS_NUMBER      .EQU	6		; Numero de teclas de sistema

@@SYSTEM:



; ----------------------------------------------------------
; Menu principal
; ----------------------------------------------------------

MAINMENU_ITEM_START		        .EQU	7		; Offset del cursor en Y
MAINMENU_FIRST_OPTION_P1	    .EQU	0		; (1 - 1)
MAINMENU_LAST_OPTION_P1		    .EQU	9		; (8 + 1)
MAINMENU_FIRST_OPTION_P2        .EQU	0		; (1 - 1)
MAINMENU_LAST_OPTION_P2		    .EQU	8		; (7 + 1)
MAINMENU_FIRST_OPTION_P3        .EQU	0		; (1 - 1)
MAINMENU_LAST_OPTION_P3		    .EQU	9		; (8 + 1)

@@MAIN_MENU:



; ----------------------------------------------------------
; Test SCREEN 2
; ----------------------------------------------------------

SCR2TEST_FIRST_IMAGE        .EQU	0	; (1 - 1)	Idx al que saltar a la ultima imagen	
SCR2TEST_LAST_IMAGE		    .EQU	5	; (4 + 1)	Idx al que saltar a la primera imagen

@@SCREEN2_TEST:




; ----------------------------------------------------------
; Test SCREEN 3
; ----------------------------------------------------------

SCR3TEST_FIRST_PATTERN      .EQU	0	; (1 - 1)	Idx al que saltar a la ultimo patron
SCR3TEST_LAST_PATTERN		.EQU	8	; (7 + 1)	Idx al que saltar a la primer patron

@@SCREEN3_TEST:



; ----------------------------------------------------------
; Test JOYSTICK
; ----------------------------------------------------------

JOYTEST1_COLOR_OFF      .EQU	4
JOYTEST1_COLOR_ON		.EQU	10
JOYTEST2_COLOR_OFF		.EQU	6
JOYTEST2_COLOR_ON		.EQU	12

@@JOY_TEST:



; ----------------------------------------------------------
; Test PSG
; ----------------------------------------------------------

PSGTEST_ITEM_START              .EQU	4		; Offset del cursor en Y
PSGTEST_FIRST_OPTION		    .EQU	0		; (1 - 1)
PSGTEST_LAST_OPTION		        .EQU	9		; (8 + 1)
PSGTEST_FREQ_X_START            .EQU    11      ; Offset del cursor X
PSGTEST_FREQ_X_GAP              .EQU    8       ; Espacio entre columnas
PSGTEST_VOL_X_START             .EQU    17      ; Offset del cursor X
PSGTEST_NOISE_CHAN_X_START      .EQU    18      ; Offset del cursor X
PSGTEST_NOISE_CHAN_X_GAP        .EQU    6       ; Espacio entre columnas
PSGTEST_NOISE_FREQ_X_START      .EQU    17      ; Offset del cursor X


; Usa el NGN_RAM_BUFFER, para las variables, define aqui los offsets

PSG_TEST_OPTION_SELECTED    .EQU    0		; Opcion seleccionada del menu (1-3 Freq, 4-6 Vol, 7 Noise Chan, 8 Noise Freq)
SNDCHN1_FRQ                 .EQU    1		; Frecuencia de cada canal (0:off, 1:300Hz, 2:500Hz, 3:1kHz)
SNDCHN2_FRQ                 .EQU	2
SNDCHN3_FRQ                 .EQU	3
SNDCHN1_VOL                 .EQU	4		; Volumen de cada canal (0 - 15)
SNDCHN2_VOL                 .EQU	5
SNDCHN3_VOL                 .EQU	6
SNDNOISE_CHAN               .EQU	7       ; Canal asignado al noise (0:off, 1-3:ON)
SNDNOISE_FRQ                .EQU	8       ; Frecuencia del canal (0 - 15 niveles)
PSG_TEST_CURSOR_X           .EQU    9       ; Posicion del cursor
PSG_TEST_CURSOR_Y           .EQU    10
PSG_TEST_CURSOR_OLD_X       .EQU    11
PSG_TEST_CURSOR_OLD_Y       .EQU    12
PSG_TEST_CHANNEL            .EQU    13       ; Canal actual (1-4)
PSG_TEST_VOLUME             .EQU    14       ; Volumen actual
PSG_TEST_FREQ               .EQU    15       ; Frecuencia actual

@@PSG_TEST:



; ----------------------------------------------------------
; Informacion del sistema
; ----------------------------------------------------------

; Usa el NGN_RAM_BUFFER, para las variables, define aqui los offsets

SYS_INFO_MODEL      .EQU    $80         ; Modelo de MSX         (Puntero de texto)      2 bytes
SYS_INFO_KB         .EQU    $82         ; Layout de teclado     (Puntero de texto)      2 bytes
SYS_INFO_VRAM       .EQU    $84         ; VRAM                  (BCD)                   2 bytes
SYS_INFO_VDP        .EQU    $86         ; VDP                   (Puntero de texto)      2 bytes
SYS_INFO_HZ         .EQU    $88         ; HZ de refresco        (Puntero de texto)      2 bytes
SYS_INFO_RTC_TICK   .EQU    $8A         ; RTC poll countdown    (Frame counter)         1 byte

SYS_INFO_RAM_PAGES_TEXT_POS     .EQU    $100        ; Posicion de escritura     2 bytes

@@SYS_INFO:




; ----------------------------------------------------------
; Test del Color del monitor
; ----------------------------------------------------------

MONITOR_COLOR_ITEM_FIRST        .EQU        1       ; Primer test
MONITOR_COLOR_ITEM_LAST         .EQU        6       ; Ultimo test



; Usa el NGN_RAM_BUFFER, para las variables, define aqui los offsets

MONITOR_COLOR_CURRENT_ITEM      .EQU  0       ; Item seleccionado del test
MONITOR_COLOR_CURRENT_COLOR     .EQU  1       ; Color actual del ciclo de colores
MONITOR_COLOR_DELAY             .EQU  2       ; Numero de frames de espera
MONITOR_COLOR_FRAME             .EQU  3       ; Frame actual

@@MONITOR_COLOR_TEST:



; ----------------------------------------------------------
; Rutinas de configuracion de slots y memoria
; ----------------------------------------------------------

; Puerto para la seleccion de segmento de mapper

MEMORY_MAPPER_TEST_PAGE         .EQU    $0FFF   ; Direccion de la pagina
MEMORY_MAPPER_TEST_PORT         .EQU    $FC     ; Puerto para la pagina [Pagina 0 seleccionada]


; Usa el NGN_RAM_BUFFER, para las variables, define aqui los offsets

MEMORY_PAGE3_SLOT               .EQU    $100    ; Guarda el byte de la seleccion de la pagina 3                     1 byte
MEMORY_IN_CURRENT_SELECTION     .EQU    $101    ; Memoria encontrada en la seleccion actual                         3 bytes
MEMORY_MAPPER_TOTAL_PAGES       .EQU    $104    ; Nº de paginas del mapper                                          2 bytes
MEMORY_MAPPER_PAGES_BACKUP      .EQU    $200    ; Bytes de las paginas del mapper                                   256 bytes

@@MEMORY_ROUTINES:



; ----------------------------------------------------------
; Informes de la memoria RAM
; Test de la memoria RAM
; ----------------------------------------------------------

; Usa el NGN_RAM_BUFFER, para las variables, define aqui los offsets

RAM_TEST_TEMP_CURSOR            .EQU    $200        ; Posicion del cursor (2 bytes)
RAM_TEST_SLOT_INFO_OFFSET       .EQU    $202        ; Offset para poder acceder a la informacion del SLOT (1 byte)
                                                    ; Variable (RAM_SLOT_0...)
RAM_TEST_SLOT_INFO              .EQU    $203        ; Informacion del slot actual   (1 byte)

RAM_TEST_SHOW_ALL_INFO          .EQU    $204        ; Muestra TODA la informacion?      (1 byte)
RAM_TEST_TOTAL_OPTIONS          .EQU    $205        ; Numero de opciones detectadas     (1 byte)
RAM_TEST_OPTION_LIST            .EQU    $206        ; ID's de los slots encontrados (1 byte x 16)
RAM_TEST_SLOT_OK                .EQU    $216        ; El slot/sub-slot actual contiene RAM (1 byte)

RAM_TEST_TEMP_STRING            .EQU    $217        ; Cadena de texto temporal (32 bytes)

@@MEMORY_REPORTS:



; ----------------------------------------------------------
; Test de memoria RAM no destructivo
; ----------------------------------------------------------

RAMTEST_MODE_QUICK              .EQU    0           ; Test rapido ($55 / $AA)
RAMTEST_MODE_EXHAUSTIVE         .EQU    1           ; Test exhaustivo (bloque 1KB + patrones)

RAMTEST_MENU_ITEM_START         .EQU    8           ; Offset Y del cursor en el menu de modo
RAMTEST_MENU_FIRST_OPTION       .EQU    0           ; (1 - 1)
RAMTEST_MENU_LAST_OPTION        .EQU    3           ; (2 + 1)
RAMTEST_SLOT_SELECT_Y_START     .EQU    6           ; Offset Y de la lista de slots con RAM

RAMTEST_GRID_X_START            .EQU    5           ; Columna inicial del mapa DEFRAG
RAMTEST_GRID_Y_START            .EQU    6           ; Fila inicial del mapa DEFRAG

RAMTEST_CHAR_EMPTY              .EQU    $2D         ; Caracter '-' (bloque sin RAM)
RAMTEST_CHAR_PENDING            .EQU    $C2         ; Cuadrado pequeño (pendiente)
RAMTEST_CHAR_TESTING            .EQU    $2A         ; Caracter '*' (analizando)
RAMTEST_CHAR_OK                 .EQU    $C1         ; Cuadrado lleno (correcto)
RAMTEST_CHAR_ERROR              .EQU    $58         ; Caracter 'X' (error detectado)

RAMTEST_ERR_LOG_MAX             .EQU    4           ; Ultimas 4 direcciones con error registradas
RAMTEST_ERR_LOG_ENTRY_SIZE      .EQU    5           ; Bytes por entrada [Pag/Seg, DirLo, DirHi, Wr, Rd]


; Usa el NGN_RAM_BUFFER para las variables, stub y respaldo de 1KB
; NOTA: $00-$02 queda reservado para NGN (NGN_TEXT_PRINT_BCD / NGN_BCD_*)
; NOTA: $200-$236 queda reservado para MEMORY_REPORTS

RAMTEST_MODE                    .EQU    $34         ; Modo de test seleccionado (0:Quick, 1:Exhaustive)
RAMTEST_SCALE_IDX               .EQU    $35         ; Escala de celda (0:256B, 1:512B, 2:1KB, 3:2KB, 4:4KB, 5:8KB, 6:16KB)
RAMTEST_CELLS_PER_SEG           .EQU    $36         ; Celdas por bloque de 16KB (64, 32, 16, 8, 4, 2, 1)
RAMTEST_CELL_SHIFT              .EQU    $37         ; Log2 de celdas por segmento (6..0)
RAMTEST_CHUNK_SIZE              .EQU    $38         ; Bytes por sub-pasada ($0100, $0200, $0400) (2 bytes)
RAMTEST_CHUNKS_PER_CELL         .EQU    $3A         ; Sub-pasadas de CHUNK_SIZE por celda (1..16)
RAMTEST_ACTIVE_SEG              .EQU    $3B         ; Pagina actual (0-3) o segmento actual (0-255)
RAMTEST_MAPPER_SEGS             .EQU    $3C         ; Numero real de segmentos de 16KB del Mapper (2 bytes)
RAMTEST_MENU_OPT                .EQU    $3E         ; Selected mode menu option (1-2)
RAMTEST_MENU_OLD                .EQU    $3F         ; Previous cursor position in mode menu
RAMTEST_SLOT_SEL                .EQU    $03         ; Indice de slot seleccionado en RAM_TEST_OPTION_LIST
RAMTEST_SLOT_OLD                .EQU    $04         ; Posicion anterior del cursor en el selector de slots
RAMTEST_SLOT_ID                 .EQU    $05         ; ID del slot seleccionado (ExxxSSPP)
RAMTEST_SLOT_FLAGS              .EQU    $06         ; Byte RAM_SLOT_x del slot seleccionado
RAMTEST_IS_MAPPER               .EQU    $07         ; Es Memory Mapper? (0:No, !0:Si)
RAMTEST_TOTAL_BLOCKS            .EQU    $08         ; Numero total de bloques a analizar (2 bytes)
RAMTEST_CURR_BLOCK              .EQU    $0A         ; Bloque actual en curso (2 bytes)
RAMTEST_MAPPER_P3_SEG           .EQU    $0C         ; Segmento fisico de P3 ($FF si no aplica)
RAMTEST_CURR_ADDR               .EQU    $0D         ; Direccion base del bloque actual (2 bytes)
RAMTEST_ERRORS_COUNT            .EQU    $0F         ; Total de errores detectados (2 bytes)
RAMTEST_ABORTED                 .EQU    $11         ; Flag de cancelacion por el usuario (0/!0)
RAMTEST_BLOCK_HAS_ERR           .EQU    $12         ; Flag de error en el bloque actual (0/!0)
RAMTEST_ERR_LOG_COUNT           .EQU    $13         ; Numero de entradas guardadas en el log (0-4)
RAMTEST_ERR_LOG_IDX             .EQU    $14         ; Indice circular de escritura del log (0-3)
RAMTEST_TEMP_VAL                .EQU    $15         ; Variable temporal de 1 byte
RAMTEST_EXP_MASK                .EQU    $16         ; Respaldo de subslots / auxiliar
RAMTEST_ERR_LOG                 .EQU    $20         ; Buffer circular de errores (4 x 5 = 20 bytes)

RAMTEST_STUB_ADDR               .EQU    $240        ; Page 3 relocatable stub area (320 bytes: $240-$37F)
RAMTEST_LOG_ERR_ADDR            .EQU    $380        ; Page 3 RAMTEST_LOG_ERROR area (128 bytes: $380-$3FF)
RAMTEST_BACKUP_BUF              .EQU    $400        ; 1KB backup buffer for exhaustive mode (1024 bytes)

@@RAM_TEST:



; ----------------------------------------------------------
; Non-destructive VRAM test (DEFRAG)
; ----------------------------------------------------------

VRAMTEST_MODE_QUICK             .EQU    0           ; Quick test ($55 / $AA)
VRAMTEST_MODE_EXHAUSTIVE        .EQU    1           ; Exhaustive test (block patterns + L^H)

VRAMTEST_MENU_ITEM_START        .EQU    8           ; Y cursor offset in mode menu
VRAMTEST_MENU_FIRST_OPTION      .EQU    0           ; (1 - 1)
VRAMTEST_MENU_LAST_OPTION       .EQU    3           ; (2 + 1)

VRAMTEST_GRID_X_START           .EQU    5           ; DEFRAG grid start column
VRAMTEST_GRID_Y_START           .EQU    6           ; DEFRAG grid start row

VRAMTEST_CHAR_EMPTY             .EQU    $2D         ; '-' (unused cell)
VRAMTEST_CHAR_PENDING           .EQU    $C2         ; Small square (pending)
VRAMTEST_CHAR_TESTING           .EQU    $2A         ; '*' (scanning)
VRAMTEST_CHAR_OK                .EQU    $C1         ; Filled square (ok)
VRAMTEST_CHAR_ERROR             .EQU    $58         ; 'X' (error detected)

VRAMTEST_ERR_LOG_MAX            .EQU    4           ; Last 4 faulty addresses logged
VRAMTEST_ERR_LOG_ENTRY_SIZE     .EQU    5           ; Bytes per entry [BankTag, AddrLo, AddrHi, Wr, Rd]


; NGN_RAM_BUFFER offsets ($00-$02 reserved for NGN_BCD_*, $200-$236 reserved for MEMORY_REPORTS)

VRAMTEST_MODE                   .EQU    $03         ; Selected test mode (0:Quick, 1:Exhaustive)
VRAMTEST_MENU_OPT               .EQU    $04         ; Mode menu selected option (1-2)
VRAMTEST_MENU_OLD               .EQU    $05         ; Mode menu previous cursor option
VRAMTEST_SCALE_IDX              .EQU    $06         ; Cell scale (0:64B, 1:256B, 2:512B, 3:1KB)
VRAMTEST_TOTAL_BLOCKS           .EQU    $08         ; Total grid cells (2 bytes: 192 or 256)
VRAMTEST_CURR_BLOCK             .EQU    $0A         ; Current cell index (2 bytes)
VRAMTEST_CHUNK_SIZE             .EQU    $0C         ; Bytes per cell (2 bytes: $0040-$0400)
VRAMTEST_CURR_ADDR              .EQU    $0E         ; Base VRAM address inside 16KB bank (2 bytes)
VRAMTEST_CURR_BANK              .EQU    $10         ; Active 16KB bank (0-7)
VRAMTEST_CURR_MXC               .EQU    $11         ; Active R#45 MXC mask ($00:Main, $40:Extended)
VRAMTEST_VDP_RD_DATA            .EQU    $12         ; VDP read data port ($98)
VRAMTEST_VDP_RD_CTRL            .EQU    $13         ; VDP read status/ctrl port ($99)
VRAMTEST_VDP_WR_DATA            .EQU    $14         ; VDP write data port ($98)
VRAMTEST_VDP_WR_CTRL            .EQU    $15         ; VDP write ctrl port ($99)
VRAMTEST_ERRORS_COUNT           .EQU    $16         ; Total detected errors (2 bytes)
VRAMTEST_ABORTED                .EQU    $18         ; User abort flag (0/!0)
VRAMTEST_BLOCK_HAS_ERR          .EQU    $19         ; Current cell error flag (0/!0)
VRAMTEST_ERR_LOG_COUNT          .EQU    $1A         ; Number of logged errors (0-4)
VRAMTEST_ERR_LOG_IDX            .EQU    $1B         ; Circular write index (0-3)
VRAMTEST_TURBO_PREV             .EQU    $1C         ; Saved CPU Turbo state
VRAMTEST_TEMP_VAL               .EQU    $1D         ; 1-byte scratch value
VRAMTEST_ERR_LOG                .EQU    $20         ; Circular error log buffer (4 x 5 = 20 bytes)
VRAMTEST_BACKUP_BUF             .EQU    $400        ; 1KB non-destructive backup buffer (1024 bytes)

@@VRAM_TEST:



; ----------------------------------------------------------
; Cassette Test (Azimuth Monitor & Tape I/O)
; ----------------------------------------------------------

CASTEST_BLOCK_SIZE              .EQU    1024        ; Total pattern size in bytes (4 x 256)
CASTEST_BAUD_1200               .EQU    0           ; 1200 bps mode
CASTEST_BAUD_2400               .EQU    1           ; 2400 bps mode

CASTEST_AZIM_ITEM_START         .EQU    6           ; First cursor row in Azimuth console
CASTEST_AZIM_FIRST_OPT          .EQU    0           ; (1 - 1)
CASTEST_AZIM_LAST_OPT           .EQU    3           ; (2 + 1)

CASTEST_TAPE_ITEM_START         .EQU    6           ; First cursor row in Tape Test console
CASTEST_TAPE_FIRST_OPT          .EQU    0           ; (1 - 1)
CASTEST_TAPE_LAST_OPT           .EQU    3           ; (2 + 1)


; NGN_RAM_BUFFER offsets ($00-$02 reserved for NGN_BCD_*, $200-$236 reserved for MEMORY_REPORTS)

CASTEST_MENU_OPT                .EQU    $03         ; Selected console option (1..N)
CASTEST_MENU_OLD                .EQU    $04         ; Previous cursor option
CASTEST_MOTOR_ON                .EQU    $05         ; Motor relay state (0:OFF, 1:ON)
CASTEST_BAUD_RATE               .EQU    $06         ; Baud rate selection (0:1200, 1:2400)
CASTEST_AUDIO_MON               .EQU    $07         ; Live 1-bit PSG audio monitor (0:OFF, 1:ON)
CASTEST_TURBO_PREV              .EQU    $08         ; Saved CPU Turbo state
CASTEST_EDGE_COUNT              .EQU    $09         ; Sampled transitions in window (2 bytes)
CASTEST_ERR_COUNT               .EQU    $0B         ; Byte errors in Read & Verify (2 bytes)
CASTEST_HAS_SESSION             .EQU    $0D         ; Non-zero if session hash was written
CASTEST_SEED_LO                 .EQU    $0E         ; Active/expected random hash low byte
CASTEST_LAST_STATE              .EQU    $0F         ; Last sampled R14 bit 7 ($00 or $80)
CASTEST_FIRST_ERR_IDX           .EQU    $10         ; Offset of first mismatch (2 bytes, 0..1023)
CASTEST_FIRST_ERR_EXP           .EQU    $12         ; Expected byte at first mismatch
CASTEST_FIRST_ERR_GOT           .EQU    $13         ; Received byte at first mismatch
CASTEST_HAS_ERR                 .EQU    $14         ; Non-zero if mismatch occurred
CASTEST_SEED_HI                 .EQU    $15         ; Active/expected random hash high byte
CASTEST_TAPE_SEED_LO            .EQU    $16         ; Read tape hash low byte
CASTEST_TAPE_SEED_HI            .EQU    $17         ; Read tape hash high byte
CASTEST_BUF                     .EQU    $400        ; 1024-byte pattern / verify buffer ($400-$7FF)

@@CASSETTE_TEST:



; ----------------------------------------------------------
; Floppy Drive & Disk Surface Tests (FDD & SCANDISK)
; ----------------------------------------------------------

FDDTEST_MAX_DRIVES              .EQU    8           ; Maximum logical drives A:..H:
FDDTEST_DRV_ENTRY_SIZE          .EQU    3           ; [GlobalIdx, SlotID, LocalIdx]
FDDTEST_SEL_Y_START             .EQU    6           ; First row in drive selector list
FDDTEST_CONS_ITEM_START         .EQU    6           ; First option row in FDD console
FDDTEST_CONS_FIRST_OPT          .EQU    0           ; (1 - 1)
FDDTEST_CONS_LAST_OPT           .EQU    4           ; (3 + 1)

DSKTEST_MODE_READ               .EQU    0           ; Non-destructive surface read scan
DSKTEST_MODE_RW                 .EQU    1           ; Full R/W verify (backup + restore)

DSKTEST_MENU_ITEM_START         .EQU    8           ; Y cursor offset in Disk Test mode menu
DSKTEST_MENU_FIRST_OPT          .EQU    0           ; (1 - 1)
DSKTEST_MENU_LAST_OPT           .EQU    3           ; (2 + 1)

DSKTEST_GRID_X_START            .EQU    5           ; DEFRAG grid start column
DSKTEST_GRID_Y_START            .EQU    6           ; DEFRAG grid start row

DSKTEST_CHAR_EMPTY              .EQU    $2D         ; '-' (unused cell)
DSKTEST_CHAR_PENDING            .EQU    $C2         ; Small square (pending)
DSKTEST_CHAR_TESTING            .EQU    $2A         ; '*' (scanning)
DSKTEST_CHAR_OK                 .EQU    $C1         ; Filled square (ok)
DSKTEST_CHAR_ERROR              .EQU    $58         ; 'X' (error detected)

DSKTEST_ERR_LOG_MAX             .EQU    4           ; Last 4 faulty sectors logged
DSKTEST_ERR_LOG_ENTRY_SIZE      .EQU    5           ; [SecLo, SecHi, ErrCode, Track, Side]


; NGN_RAM_BUFFER offsets ($00-$02 reserved for NGN_BCD_*)

FDD_MENU_OPT                    .EQU    $03         ; Active console menu option (1..3)
FDD_MENU_OLD                    .EQU    $04         ; Previous cursor option
FDD_TOTAL_DRIVES                .EQU    $05         ; Detected drives count (0..8)
FDD_SEL_DRIVE                   .EQU    $06         ; Selected drive index (0..TOTAL-1)
FDD_SEL_OLD                     .EQU    $07         ; Previous selector cursor index
FDD_SEL_SLOT                    .EQU    $08         ; Selected controller Slot ID (ExxxSSPP)
FDD_SEL_LOCAL                   .EQU    $09         ; Selected drive index inside controller
FDD_MEDIA_ID                    .EQU    $0A         ; Media descriptor byte (default $F9)
FDD_TOTAL_SECS                  .EQU    $0B         ; Logical sectors count (2 bytes)
FDD_SECS_PER_TRK                .EQU    $0D         ; Sectors per track (2 bytes, default 9)
FDD_NUM_HEADS                   .EQU    $0F         ; Number of disk sides (1 or 2)
FDD_LAST_ERR                    .EQU    $10         ; Last DSKIO/DSKCHG error code ($00-$0C)
FDD_CHG_STATE                   .EQU    $11         ; DSKCHG state ($01, $00, $FF)
FDD_CURR_SEC                    .EQU    $12         ; Active logical sector (2 bytes)
FDD_DRIVE_LETTER                .EQU    $14         ; Active drive letter ('A'..'H')

DSKTEST_MODE                    .EQU    $15         ; Selected mode (0:Read, 1:R/W)
DSKTEST_SCALE_SECS              .EQU    $16         ; Logical sectors per DEFRAG cell
DSKTEST_TOTAL_CELLS             .EQU    $17         ; Total DEFRAG grid cells (2 bytes, <=256)
DSKTEST_CURR_CELL               .EQU    $19         ; Current DEFRAG cell index (2 bytes)
DSKTEST_ERRORS_COUNT            .EQU    $1B         ; Total detected sector errors (2 bytes)
DSKTEST_ABORTED                 .EQU    $1D         ; User abort flag (0/!0)
DSKTEST_CELL_HAS_ERR            .EQU    $1E         ; Current cell error flag (0/!0)
DSKTEST_ERR_LOG_COUNT           .EQU    $1F         ; Logged errors count (0..4)
DSKTEST_ERR_LOG_IDX             .EQU    $20         ; Circular log write index (0..3)
DSKTEST_CELL_SEC                .EQU    $21         ; Current logical sector in cell (2 bytes)
DSKTEST_BATCH_LEFT              .EQU    $23         ; Remaining sectors in current cell
DSKTEST_BATCH_CNT               .EQU    $24         ; Sectors in current DSKIO batch (1..3)
FDD_TEMP_VAL                    .EQU    $25         ; 1-byte scratch value
FDD_DRIVE_LIST                  .EQU    $28         ; 8 drives x 3 bytes = 24 bytes ($28-$3F)
FDD_DPB_BUF                     .EQU    $40         ; 24-byte writable DPB scratch ($40-$57)
DSKTEST_ERR_LOG                 .EQU    $60         ; 4 x 5 = 20 bytes error log ($60-$73)
FDD_PROM_BACKUP                 .EQU    $74         ; 3-byte backup of $F24F (H.PROM) ($74-$76)
FDD_PROM_STUB                   .EQU    $77         ; 3-byte Page 3 stub: INC SP / INC SP / RET ($77-$79)

FDD_SEC_BUF_A                   .EQU    $200        ; 512B sector buffer A / batch sec 0
FDD_SEC_BUF_B                   .EQU    $400        ; 512B sector buffer B / batch sec 1
FDD_SEC_BUF_C                   .EQU    $600        ; 512B sector buffer C / batch sec 2

@@FLOPPY_AND_DISK_TEST:


;***********************************************************
; Fin del archivo
;***********************************************************
CONSTS_EOF: