;************************************************************
;*    MSX SCREEN 2 Image Data (N'gine)
;*    Label prefix: BG_COLOR_BARS
;*    Size: 256x192 pixels
;*    Compression: ZX0 (NGN_BACKGROUND_CREATE_ZX0)
;*    Uncompressed data: 2192 bytes
;*    Total output data: 449 bytes
;************************************************************

BG_COLOR_BARS_IMAGE:

; --- CHR Data ---
; Bank 0: 035 tiles, raw 280 bytes [$01$18] -> ZX0 22 bytes
BG_COLOR_BARS_CHR_0:
db $78, $00, $80, $bf, $fc, $bd, $00, $fe
db $55, $88, $01, $fd, $6d, $bf, $d5, $e0
db $4b, $fd, $cd, $fe, $55, $56

; Bank 1: 018 tiles, raw 144 bytes [$00$90] -> ZX0 13 bytes
BG_COLOR_BARS_CHR_1:
db $39, $bf, $80, $fc, $bd, $00, $fe, $54
db $a5, $fd, $d5, $55, $60

; Bank 2: 036 tiles, raw 288 bytes [$01$20] -> ZX0 22 bytes
BG_COLOR_BARS_CHR_2:
db $39, $bf, $80, $fc, $bd, $00, $fe, $54
db $a5, $fd, $d9, $e0, $88, $80, $00, $01
db $48, $d5, $01, $00, $55, $60

; --- CLR Data ---
; Bank 0: 035 tiles, raw 280 bytes [$01$18] -> ZX0 104 bytes
BG_COLOR_BARS_CLR_0:
db $24, $ff, $f1, $8f, $ff, $11, $fc, $79
db $fe, $98, $ff, $11, $22, $66, $ff, $11
db $33, $19, $86, $ff, $11, $44, $61, $ff
db $11, $55, $98, $ff, $11, $66, $66, $ff
db $11, $77, $19, $86, $ff, $11, $88, $61
db $ff, $11, $99, $98, $ff, $11, $aa, $66
db $ff, $11, $bb, $19, $86, $ff, $11, $cc
db $61, $ff, $11, $dd, $98, $ff, $11, $ee
db $7b, $1c, $9a, $fe, $f1, $52, $96, $11
db $96, $22, $96, $33, $96, $44, $96, $55
db $96, $66, $96, $77, $96, $88, $96, $99
db $96, $aa, $96, $bb, $96, $cc, $96, $dd
db $96, $ee, $dd, $ff, $f2, $35, $55, $58

; Bank 1: 018 tiles, raw 144 bytes [$00$90] -> ZX0 41 bytes
BG_COLOR_BARS_CLR_1:
db $96, $f1, $39, $ff, $11, $fc, $f6, $fe
db $96, $22, $96, $33, $96, $44, $96, $55
db $96, $66, $96, $77, $96, $88, $96, $99
db $96, $aa, $96, $bb, $96, $cc, $96, $dd
db $96, $ee, $96, $ff, $97, $f1, $55, $55
db $80

; Bank 2: 036 tiles, raw 288 bytes [$01$20] -> ZX0 94 bytes
BG_COLOR_BARS_CLR_2:
db $96, $f1, $39, $ff, $11, $fc, $f6, $fe
db $96, $22, $96, $33, $96, $44, $96, $55
db $96, $66, $96, $77, $96, $88, $96, $99
db $96, $aa, $96, $bb, $96, $cc, $96, $dd
db $96, $ee, $96, $ff, $94, $f1, $b7, $ff
db $e4, $29, $ff, $22, $11, $ff, $48, $92
db $11, $ff, $24, $11, $ff, $89, $11, $ff
db $22, $11, $ff, $48, $92, $11, $ff, $24
db $11, $ff, $89, $11, $ff, $22, $11, $ff
db $48, $92, $11, $ff, $24, $11, $ff, $89
db $11, $ff, $22, $11, $ff, $4a, $11, $5f
db $f1, $77, $f0, $55, $55, $80

; --- NAM Data ---
; Bank 0: 256 entries, raw 256 bytes [$01$00] -> ZX0 57 bytes
BG_COLOR_BARS_NAM_0:
db $6a, $00, $01, $02, $03, $aa, $04, $05
db $aa, $06, $07, $aa, $08, $09, $aa, $0a
db $0b, $aa, $0c, $0d, $aa, $0e, $0f, $86
db $10, $11, $12, $01, $13, $aa, $14, $15
db $aa, $16, $17, $aa, $18, $19, $aa, $1a
db $1b, $aa, $1c, $1d, $aa, $1e, $1f, $a8
db $20, $e5, $21, $22, $c0, $55, $d5, $55
db $60

; Bank 1: 256 entries, raw 256 bytes [$01$00] -> ZX0 31 bytes
BG_COLOR_BARS_NAM_1:
db $6a, $00, $01, $02, $03, $aa, $04, $05
db $aa, $06, $07, $aa, $08, $09, $aa, $0a
db $0b, $aa, $0c, $0d, $aa, $0e, $0f, $8f
db $10, $11, $c0, $15, $5d, $55, $56

; Bank 2: 256 entries, raw 256 bytes [$01$00] -> ZX0 65 bytes
BG_COLOR_BARS_NAM_2:
db $6a, $00, $01, $02, $03, $aa, $04, $05
db $aa, $06, $07, $aa, $08, $09, $aa, $0a
db $0b, $aa, $0c, $0d, $aa, $0e, $0f, $8e
db $10, $11, $c0, $55, $58, $00, $d5, $12
db $13, $14, $14, $15, $15, $16, $16, $17
db $17, $18, $18, $19, $19, $1a, $1a, $1b
db $1b, $1c, $1c, $1d, $1d, $1e, $1e, $1f
db $1f, $20, $20, $21, $21, $22, $23, $55
db $60
