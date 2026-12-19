;************************************************************
;*    MSX SCREEN 2 Image Data (N'gine)
;*    Label prefix: BG_HELLO
;*    Size: 256x192 pixels
;*    Compression: ZX0 (NGN_BACKGROUND_CREATE_ZX0)
;*    Uncompressed data: 2624 bytes
;*    Total output data: 749 bytes
;************************************************************

BG_HELLO_IMAGE:

; --- CHR Data ---
; Bank 0: 038 tiles, raw 304 bytes [$01$30] -> ZX0 73 bytes
BG_HELLO_CHR_0:
db $81, $00, $28, $f8, $28, $00, $12, $82
db $1f, $86, $00, $a8, $e0, $07, $68, $00
db $1a, $e0, $1a, $00, $5a, $07, $a5, $e0
db $a5, $07, $a5, $f8, $a5, $1f, $f7, $e0
db $df, $c0, $a0, $7c, $26, $3f, $25, $fe
db $3c, $90, $f1, $d6, $dc, $fc, $3d, $94
db $e7, $64, $d7, $80, $dd, $00, $8f, $46
db $40, $78, $20, $f7, $e0, $df, $a6, $5a
db $77, $ea, $77, $ba, $7d, $c0, $d5, $55
db $60

; Bank 1: 021 tiles, raw 168 bytes [$00$a8] -> ZX0 54 bytes
BG_HELLO_CHR_1:
db $96, $00, $86, $e0, $96, $00, $a9, $07
db $00, $1a, $e0, $a1, $07, $ee, $cc, $ff
db $83, $f8, $92, $90, $fa, $1f, $fe, $00
db $42, $8a, $f8, $1f, $5a, $f8, $0a, $03
db $29, $f8, $7d, $2a, $ef, $da, $aa, $3f
db $fe, $e7, $57, $a4, $f3, $e1, $6a, $f9
db $30, $c0, $3d, $f1, $55, $56

; Bank 2: 057 tiles, raw 456 bytes [$01$c8] -> ZX0 102 bytes
BG_HELLO_CHR_2:
db $84, $00, $a0, $f8, $a1, $00, $28, $1f
db $28, $00, $a0, $07, $a2, $00, $82, $e0
db $97, $07, $df, $ba, $8a, $6f, $e0, $fe
db $4e, $d0, $7d, $b0, $ef, $e1, $f8, $fe
db $29, $1f, $7d, $e0, $7d, $16, $f6, $a0
db $f4, $07, $fe, $f7, $d0, $d7, $20, $93
db $60, $8e, $b0, $ea, $e3, $d0, $df, $40
db $80, $77, $da, $77, $60, $76, $aa, $4d
db $c2, $e0, $f5, $00, $fe, $39, $64, $e1
db $b0, $f7, $7a, $77, $14, $df, $fe, $04
db $77, $44, $7d, $44, $e7, $e0, $f1, $ad
db $60, $f0, $50, $77, $da, $5c, $dc, $aa
db $df, $da, $16, $75, $55, $58

; --- CLR Data ---
; Bank 0: 038 tiles, raw 304 bytes [$01$30] -> ZX0 67 bytes
BG_HELLO_CLR_0:
db $91, $ee, $aa, $11, $ee, $28, $e1, $3f
db $e6, $ca, $fe, $ff, $0e, $d0, $4e, $ea
db $2e, $f1, $fe, $28, $ff, $1f, $e0, $7c
db $c0, $f0, $fe, $29, $f1, $57, $df, $1a
db $60, $79, $e0, $f9, $ed, $80, $37, $d6
db $76, $fc, $4f, $e1, $65, $f4, $ff, $ba
db $f0, $7d, $d0, $77, $7a, $6f, $f1, $5a
db $3d, $7a, $e5, $f0, $7d, $b0, $f7, $90
db $55, $55, $80

; Bank 1: 021 tiles, raw 168 bytes [$00$a8] -> ZX0 50 bytes
BG_HELLO_CLR_1:
db $96, $ee, $86, $e1, $a8, $ee, $ff, $6a
db $f1, $91, $ff, $fd, $e1, $c0, $bc, $f1
db $ea, $eb, $d6, $11, $fd, $fe, $e0, $e3
db $e6, $b8, $70, $f0, $ba, $e1, $ff, $f1
db $13, $df, $86, $90, $7d, $da, $e3, $10
db $c7, $be, $8f, $e0, $7a, $77, $d0, $0d
db $55, $56

; Bank 2: 057 tiles, raw 456 bytes [$01$c8] -> ZX0 131 bytes
BG_HELLO_CLR_2:
db $84, $ee, $a0, $e1, $a2, $ee, $83, $11
db $df, $e0, $f0, $5b, $61, $ca, $fe, $66
db $1a, $f6, $f7, $f0, $db, $d0, $e1, $ca
db $fe, $cc, $1a, $fc, $a1, $cc, $aa, $f1
db $c1, $5a, $e1, $56, $96, $51, $86, $55
db $a8, $ff, $55, $6a, $f5, $96, $e1, $96
db $a1, $87, $aa, $fe, $f0, $fe, $a9, $fa
db $a1, $68, $f6, $4e, $00, $38, $f0, $3c
db $fe, $a5, $fc, $a2, $f1, $96, $ff, $82
db $f1, $96, $f5, $8a, $a1, $fa, $42, $96
db $66, $96, $cc, $96, $55, $97, $aa, $77
db $34, $9c, $b4, $dc, $b1, $14, $73, $b7
db $9f, $94, $d1, $71, $24, $fd, $d1, $f0
db $d9, $24, $f9, $ed, $54, $fd, $b1, $d0
db $d9, $64, $f9, $ed, $34, $f9, $d1, $e0
db $f3, $c6, $59, $d6, $d7, $b6, $79, $f0
db $0d, $55, $56

; --- NAM Data ---
; Bank 0: 256 entries, raw 256 bytes [$01$00] -> ZX0 92 bytes
BG_HELLO_NAM_0:
db $81, $00, $a4, $01, $69, $00, $59, $91
db $02, $03, $04, $99, $03, $05, $00, $09
db $95, $06, $07, $08, $98, $09, $0a, $00
db $58, $80, $0b, $08, $6e, $0c, $c2, $48
db $89, $0d, $0e, $7a, $0f, $0e, $10, $11
db $12, $13, $10, $f0, $af, $08, $14, $e0
db $bd, $15, $c0, $28, $16, $89, $17, $08
db $29, $0f, $7d, $80, $60, $a2, $18, $19
db $1a, $18, $1b, $1c, $a5, $1d, $62, $1e
db $1f, $24, $da, $20, $21, $22, $23, $04
db $21, $89, $20, $fe, $f0, $c1, $20, $24
db $25, $d5, $55, $60

; Bank 1: 256 entries, raw 256 bytes [$01$00] -> ZX0 57 bytes
BG_HELLO_NAM_1:
db $92, $00, $65, $01, $02, $03, $66, $04
db $05, $00, $42, $64, $06, $07, $03, $66
db $07, $08, $00, $56, $99, $09, $a2, $0a
db $0b, $03, $0c, $09, $0a, $00, $11, $b8
db $0d, $c1, $e3, $0e, $0f, $ec, $95, $c0
db $99, $10, $11, $00, $42, $65, $12, $13
db $00, $0b, $14, $e5, $85, $fe, $4d, $55
db $56

; Bank 2: 256 entries, raw 256 bytes [$01$00] -> ZX0 123 bytes
BG_HELLO_NAM_2:
db $80, $00, $18, $9b, $01, $02, $03, $fa
db $f1, $f2, $04, $2f, $05, $f0, $e1, $d4
db $e6, $fd, $06, $07, $08, $21, $89, $09
db $00, $0a, $0b, $0c, $22, $0d, $0e, $0f
db $10, $11, $12, $18, $13, $00, $14, $15
db $16, $b8, $17, $c0, $82, $18, $19, $1a
db $1b, $63, $1c, $1d, $f8, $fd, $c0, $26
db $1e, $1f, $1e, $1f, $09, $20, $21, $20
db $21, $2e, $22, $fe, $eb, $c0, $23, $be
db $fe, $c0, $ee, $24, $fe, $c0, $bb, $25
db $fe, $84, $c0, $23, $26, $27, $a0, $fe
db $98, $28, $00, $29, $2a, $66, $2b, $2c
db $2d, $2e, $2f, $09, $30, $00, $31, $32
db $89, $33, $00, $89, $34, $35, $bf, $36
db $f1, $f2, $a2, $37, $fe, $38, $f0, $d4
db $1d, $55, $56
