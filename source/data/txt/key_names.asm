;***********************************************************
;
;   MSX DIAGNOSTICS
;   Version 2.0.2
;	ASM Z80 MSX
;	Nombres de las teclas
;	(C) 2027 Cesar Rincon "NightFox"
;	https://nightfoxandco.com
;
;***********************************************************

KEY_NAMES_TOP_ROW:
	
	db	"0", "1", "2", "3", "4", "5", "6", "7"		; ROW 0


KEY_NAMES_INTERNATIONAL:

	db	"8", "9", "-", "=", $5C, "[", "]", $3B		; ROW 1
	db	"'", "`", ",", ".", "/", $C1, "A", "B"		; ROW 2
	db	"C", "D", "E", "F", "G", "H", "I", "J"		; ROW 3
	db	"K", "L", "M", "N", "O", "P", "Q", "R"		; ROW 4
	db	"S", "T", "U", "V", "W", "X", "Y", "Z"		; ROW 5


KEY_NAMES_FRANCE:

	db	"8", "9", ")", "-", "<", "^", "$", "M"		; ROW 1	*
	db	"%", "#", $3B, ":", "=", $C1, "Q", "B"		; ROW 2	*
	db	"C", "D", "E", "F", "G", "H", "I", "J"		; ROW 3
	db	"K", "L", ",", "N", "O", "P", "A", "R"		; ROW 4	*
	db	"S", "T", "U", "V", "Z", "X", "Y", "W"		; ROW 5	*


KEY_NAMES_SPECIAL_ROWS:

	; ROW 6
	db	"SHIFT", $00, "CTRL", $00, "GRAPH", $00, "CAPS", $00
	db	"CODE", $00, "F1", $00, "F2", $00, "F3", $00
	; ROW 7
	db	"F4", $00, "F5", $00, "ESC", $00, "TAB", $00
	db	"STOP", $00, "BS", $00, "SELECT", $00, "RETURN", $00
	; ROW 8
	db	"SPACE", $00, "HOME", $00, "INS", $00, "DEL", $00
	db	"LEFT", $00, "UP", $00, "DOWN", $00, "RIGHT", $00


KEY_NAME_DEAD:

	db	"DEAD", $00


KEY_NAMES_NUMPAD_ROWS:

	db	"*", "+", "/", "0", "1", "2", "3", "4"		; ROW 9
	db	"5", "6", "7", "8", "9", "-", ",", "."		; ROW 10



;***********************************************************
; Fin del archivo
;***********************************************************
KEY_NAMES_EOF: