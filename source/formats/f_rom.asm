;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.2
;	ASM Z80 MSX
;	Directivas de compilacion para ROM de 32kb
;
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;
;	Compilar con asMSX 0.19 o superior
;	https://github.com/Fubukimaru/asMSX
;
;***********************************************************



;***********************************************************
; Directivas para el compilador
;***********************************************************

OUTPUT_FORMAT = 2                       ; Select 32KB ROM cartridge output format

; ----------------------------------------------------------
; Variables at base of Page 3 ($C000) to avoid HIMEM / Disk-ROM collisions
; ----------------------------------------------------------

.ORG $C000
.INCLUDE "ngn/ngn_vars.asm"         ; 2293 bytes
.INCLUDE "prog/vars.asm"            ; 174 bytes


; ----------------------------------------------------------
; Directivas del formato
; ----------------------------------------------------------

.PAGE 1										        ; Selecciona la pagina 1 [$4000] (Codigo del programa)
.ROM												; Se creara el binario en formato ROM de hasta 32kb
.SIZE 32                                            ; Tamaño de salida forzado a 32kb
.db "MSX_DIAG", 0, 0, 0, 0                          ; Optional ASCII ROM signature at $4010

; Indicale al compilador donde empieza el programa
.START PROGRAM_START_ADDRESS


;***********************************************************
; Fin del archivo
;***********************************************************
F_ROM_EOF: