	.file	"sha256_msp430.c"
.text
	.section	.tcm:codeUpper,"ax",@progbits
	.balign 2
	.type	sha256_update_chain, @function
sha256_update_chain:
; start of function
; attributes: 
; framesize_regs:     20
; framesize_locals:   268
; framesize_outgoing: 0
; framesize:          288
; elim ap -> fp       24
; elim fp -> sp       268
; saved regs: R4 R5 R6 R9 R10
	; start of prologue
	PUSHM.A	#2, R10
	PUSHM.A	#3, R6
	SUBA	#268, R1
	; end of prologue
	MOV.W	R12, R4
	MOV.W	R13, R9
	MOV.W	R14, R10
	MOV.W	R15, R5
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOVA	R1, R12
	ADDA	#184, R12
	CALLA	#memset
	MOVA	#g_msg40, R6
	MOV.B	#32, R14
	MOVA	#g_sha256_state, R13
	MOVA	R6, R12
	CALLA	#memcpy
	MOV.B	R4, R12
	AND	#0xff, R12
	MOV.W	R12, 8(R1)
	MOV.B	R12, 32(R6)
	MOV.W	R4, R8
	MOV.W	R5, R11
	MOV.B	#8, R12
	CALLA	#__mspabi_srlll
	AND	#0xff, R12
	MOV.W	R12, 10(R1)
	MOV.B	R12, 33(R6)
	MOV.W	R4, R8
	MOV.W	R5, R11
	MOV.B	#16, R12
	CALLA	#__mspabi_srlll
	AND	#0xff, R12
	MOV.W	R12, @R1
	MOV.B	R12, 34(R6)
	MOV.W	R4, R8
	MOV.W	R5, R11
	MOV.B	#24, R12
	CALLA	#__mspabi_srlll
	AND	#0xff, R12
	MOV.W	R12, 12(R1)
	MOV.B	R12, 35(R6)
	MOV.W	R4, R8
	MOV.W	R5, R11
	MOV.B	#32, R12
	CALLA	#__mspabi_srlll
	AND	#0xff, R12
	MOV.W	R12, 14(R1)
	MOV.B	R12, 36(R6)
	MOV.W	R4, R8
	MOV.W	R5, R11
	MOV.B	#40, R12
	CALLA	#__mspabi_srlll
	AND	#0xff, R12
	MOV.W	R12, 4(R1)
	MOV.B	R12, 37(R6)
	MOV.W	R4, R8
	MOV.W	R5, R11
	MOV.B	#48, R12
	CALLA	#__mspabi_srlll
	AND	#0xff, R12
	MOV.W	R12, 18(R1)
	MOV.B	R12, 38(R6)
	MOV.W	R4, R8
	MOV.W	R5, R11
	MOV.B	#56, R12
	CALLA	#__mspabi_srlll
	MOV.B	R12, 39(R6)
	MOV.B	@R6, R10
	RPT	#8 { RLAX.W	R10
	MOV.B	1(R6), R14
	BIS.W	R14, R10
	MOVX.B	2(R6),R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.B	3(R6), R9
	BIS.W	R14, R9
	MOV.W	R9, 140(R1)
	BIS.W	R15, R10
	MOV.W	R10, 142(R1)
	MOV.B	4(R6), R10
	RPT	#8 { RLAX.W	R10
	MOV.B	5(R6), R14
	BIS.W	R14, R10
	MOVX.B	6(R6),R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.B	7(R6), R9
	BIS.W	R14, R9
	MOV.W	R9, 144(R1)
	BIS.W	R15, R10
	MOV.W	R10, 146(R1)
	MOV.B	8(R6), R10
	RPT	#8 { RLAX.W	R10
	MOV.B	9(R6), R14
	BIS.W	R14, R10
	MOVX.B	10(R6),R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.B	11(R6), R9
	BIS.W	R14, R9
	MOV.W	R9, 148(R1)
	BIS.W	R15, R10
	MOV.W	R10, 150(R1)
	MOV.B	12(R6), R10
	RPT	#8 { RLAX.W	R10
	MOV.B	13(R6), R14
	BIS.W	R14, R10
	MOVX.B	14(R6),R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.B	15(R6), R9
	BIS.W	R14, R9
	MOV.W	R9, 152(R1)
	BIS.W	R15, R10
	MOV.W	R10, 154(R1)
	MOV.B	16(R6), R10
	RPT	#8 { RLAX.W	R10
	MOV.B	17(R6), R14
	BIS.W	R14, R10
	MOVX.B	18(R6),R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.B	19(R6), R9
	BIS.W	R14, R9
	MOV.W	R9, 156(R1)
	BIS.W	R15, R10
	MOV.W	R10, 158(R1)
	MOV.B	20(R6), R10
	RPT	#8 { RLAX.W	R10
	MOV.B	21(R6), R14
	BIS.W	R14, R10
	MOVX.B	22(R6),R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.B	23(R6), R9
	BIS.W	R14, R9
	MOV.W	R9, 160(R1)
	BIS.W	R15, R10
	MOV.W	R10, 162(R1)
	MOV.B	24(R6), R10
	RPT	#8 { RLAX.W	R10
	MOV.B	25(R6), R14
	BIS.W	R14, R10
	MOVX.B	26(R6),R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.B	27(R6), R9
	BIS.W	R14, R9
	MOV.W	R9, 164(R1)
	BIS.W	R15, R10
	MOV.W	R10, 166(R1)
	MOV.B	28(R6), R10
	RPT	#8 { RLAX.W	R10
	MOV.B	29(R6), R14
	BIS.W	R14, R10
	MOVX.B	30(R6),R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.B	31(R6), R6
	BIS.W	R14, R6
	MOV.W	R6, 168(R1)
	BIS.W	R15, R10
	MOV.W	R10, 170(R1)
	MOV.W	8(R1), R10
	RPT	#8 { RLAX.W	R10
	BIS.W	10(R1), R10
	MOV.W	@R1, R9
	MOV.B	R9,R14 { CLR	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	MOV.W	12(R1), R9
	BIS.W	R14, R9
	MOV.W	R9, 172(R1)
	BIS.W	R15, R10
	MOV.W	R10, 174(R1)
	MOV.W	14(R1), R14
	RPT	#8 { RLAX.W	R14
	BIS.W	4(R1), R14
	BIS.W	R13, R14
	MOV.W	18(R1), R13
	MOV.B	R13,R10 { CLR	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	BIS.W	R10, R12
	MOV.W	R12, 176(R1)
	BIS.W	R11, R14
	MOV.W	R14, 178(R1)
	MOV.W	#0, 180(R1)
	MOV.W	#-32768, 182(R1)
	MOV.W	#320, 200(R1)
	MOV.W	#0, 202(R1)
	MOV.B	#64, R14
	MOV.B	#0, R13
	MOVA	R1, R12
	ADDA	#76, R12
	CALLA	#memset
	MOVX.A	#0, 14(R1)
	MOV.W	#0, 12(R1)
	MOV.W	#-2758, 34(R1)
	MOV.W	#-23217, 42(R1)
	MOV.W	#-6553, 8(R1)
	MOV.W	#27145, 10(R1)
	MOV.W	#-3214, 18(R1)
	MOV.W	#15470, 22(R1)
	MOV.W	#-20859, 20(R1)
	MOV.W	#-17561, 24(R1)
	MOV.W	#-9813, 28(R1)
	MOV.W	#8067, 36(R1)
	MOV.W	#26764, 32(R1)
	MOV.W	#-25851, 38(R1)
	MOV.W	#-13031, 30(R1)
	MOV.W	#23520, 40(R1)
	MOV.W	#21119, R11
	MOV.W	#20750, R13
	BRA	#.L4
.L2:
	MOV.W	12(R1), R14
	ADD.W	#-2, R14
	AND.B	#15, R14
	MOV.W	R14, R14
	RLAM.A	#2, R14
	MOV.W	#268, R9
	ADDA	R1, R9
	ADDA	R9, R14
	MOV.W	-190(R14), R15
	MOV.W	-192(R14), R14
	MOV.W	12(R1), R10
	ADD.W	#-15, R10
	AND.B	#15, R10
	MOV.W	R10, R10
	RLAM.A	#2, R10
	ADDA	R9, R10
	MOV.W	-192(R10), @R1
	MOV.W	-190(R10), 2(R1)
	MOV.W	12(R1), R10
	ADD.W	#-7, R10
	AND.B	#15, R10
	MOV.W	R10, R10
	RLAM.A	#2, R10
	ADDA	R9, R10
	MOV.W	R12, R12
	RLAM.A	#2, R12
	ADDA	R9, R12
	ADDA	#-192, R12
	MOVA	R12, 4(R1)
	MOV.W	-192(R10), R9
	ADDX	@R12, R9 ; cy
	MOV.W	-190(R10), R5
	ADDCX	2(R12), R5
	MOV.W	R14, R6
	RRUM.W	#1, R6
	MOV.W	R15, R12
	RPT	#15 { RLAX.W	R12
	BIS.W	R12, R6
	MOV.W	R15, R10
	RRUM.W	#1, R10
	MOV.W	R14, R12
	RPT	#15 { RLAX.W	R12
	BIS.W	R12, R10
	MOV.W	R10, 26(R1)
	MOV.W	R14, R4
	RRUM.W	#3, R4
	MOV.W	R15, R12
	RPT	#13 { RLAX.W	R12
	BIS.W	R12, R4
	MOV.W	R15, R10
	RRUM.W	#3, R10
	MOV.W	R14, R12
	RPT	#13 { RLAX.W	R12
	BIS.W	R10, R12
	XOR.W	26(R1), R12
	XOR.W	R4, R6
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	XOR.W	R14, R12
	XOR.W	R15, R6
	ADD	R12, R9 ; cy
	ADDC	R5, R6
	MOV.W	2(R1), R14
	RPT	#9 { RLAX.W	R14
	MOV.W	@R1, R12
	RPT	#7 { RRUX.W	R12
	BIS.W	R14, R12
	MOV.W	@R1, R10
	RPT	#9 { RLAX.W	R10
	MOV.W	2(R1), R14
	RPT	#7 { RRUX.W	R14
	BIS.W	R14, R10
	MOV.W	@R1, R5
	RRUM.W	#2, R5
	MOV.W	2(R1), R14
	RPT	#14 { RLAX.W	R14
	BIS.W	R14, R5
	MOV.W	2(R1), R15
	RRUM.W	#2, R15
	MOV.W	@R1, R14
	RPT	#14 { RLAX.W	R14
	BIS.W	R15, R14
	XOR.W	R12, R14
	XOR.W	R5, R10
	MOV.W	@R1, R4
	MOV.W	2(R1), R5
	CLRC { RRC.W	R5 { RRC.W	R4
	CLRC { RRC.W	R5 { RRC.W	R4
	CLRC { RRC.W	R5 { RRC.W	R4
	XOR.W	R4, R14
	XOR.W	R5, R10
	ADD	R14, R9 ; cy
	MOV.W	R6, R4
	ADDC	R10, R4
	MOVA	4(R1), R14
	MOV.W	R9, @R14
	MOV.W	R4, 2(R14)
.L3:
	MOV.W	R11, R15
	RPT	#6 { RRUX.W	R15
	MOV.W	R13, R14
	RPT	#10 { RLAX.W	R14
	BIS.W	R15, R14
	MOV.W	R13, R12
	RPT	#6 { RRUX.W	R12
	MOV.W	R11, R10
	RPT	#10 { RLAX.W	R10
	BIS.W	R12, R10
	MOV.W	R11, R12
	RPT	#11 { RRUX.W	R12
	MOV.W	R13, R15
	RPT	#5 { RLAX.W	R15
	BIS.W	R12, R15
	MOV.W	R13, R5
	RPT	#11 { RRUX.W	R5
	MOV.W	R11, R12
	RPT	#5 { RLAX.W	R12
	BIS.W	R5, R12
	XOR.W	R14, R15
	XOR.W	R12, R10
	MOV.W	R13, R5
	RPT	#7 { RLAX.W	R5
	MOV.W	R11, R12
	RPT	#9 { RRUX.W	R12
	BIS.W	R5, R12
	MOV.W	R11, R6
	RPT	#7 { RLAX.W	R6
	MOV.W	R13, R14
	RPT	#9 { RRUX.W	R14
	BIS.W	R6, R14
	XOR.W	R14, R15
	XOR.W	R10, R12
	MOV.W	28(R1), R10
	BIC.W	R11, R10
	MOV.W	32(R1), R14
	AND.W	R11, R14
	XOR.W	R10, R14
	MOV.W	36(R1), R10
	BIC.W	R13, R10
	MOV.W	38(R1), R5
	AND.W	R13, R5
	XOR.W	R5, R10
	ADD	R14, R15 ; cy
	ADDC	R10, R12
	MOVA	14(R1), R14
	ADDX	K256(R14), R15 ; cy
	ADDCX	K256+2(R14), R12
	ADD	R15, R9 ; cy
	ADDC	R4, R12
	ADDX	30(R1), R9 ; cy
	MOV.W	40(R1), R5
	ADDC	R12, R5
	MOV.W	8(R1), R12
	RRUM.W	#2, R12
	MOV.W	10(R1), R15
	RPT	#14 { RLAX.W	R15
	BIS.W	R12, R15
	MOV.W	10(R1), R10
	RRUM.W	#2, R10
	MOV.W	8(R1), R14
	RPT	#14 { RLAX.W	R14
	BIS.W	R14, R10
	MOV.W	8(R1), R14
	RPT	#13 { RRUX.W	R14
	MOV.W	10(R1), R12
	RLAM.W	#3, R12
	BIS.W	R14, R12
	MOV.W	10(R1), R6
	RPT	#13 { RRUX.W	R6
	MOV.W	8(R1), R14
	RLAM.W	#3, R14
	BIS.W	R6, R14
	XOR.W	R12, R15
	XOR.W	R10, R14
	MOV.W	10(R1), R12
	RPT	#10 { RLAX.W	R12
	MOV.W	8(R1), R10
	RPT	#6 { RRUX.W	R10
	BIS.W	R12, R10
	MOV.W	8(R1), R12
	RPT	#10 { RLAX.W	R12
	MOV.W	10(R1), R6
	RPT	#6 { RRUX.W	R6
	BIS.W	R6, R12
	XOR.W	R12, R15
	XOR.W	R10, R14
	MOV.W	18(R1), R12
	XOR.W	20(R1), R12
	MOV.W	8(R1), R6
	AND.W	R12, R6
	MOV.W	22(R1), R10
	XOR.W	24(R1), R10
	AND.W	10(R1), R10
	MOV.W	18(R1), R12
	AND.W	20(R1), R12
	XOR.W	R6, R12
	MOV.W	22(R1), R6
	AND.W	24(R1), R6
	XOR.W	R6, R10
	ADD	R15, R12 ; cy
	ADDC	R10, R14
	MOV.W	34(R1), R15
	ADD	R9, R15 ; cy
	MOV.W	42(R1), R4
	ADDC	R5, R4
	ADD	R9, R12 ; cy
	ADDC	R5, R14
	ADD.W	#1, 12(R1)
	ADDX.A	#4, 14(R1)
	MOV.W	28(R1), 30(R1)
	MOV.W	36(R1), 40(R1)
	MOV.W	18(R1), 34(R1)
	MOV.W	22(R1), 42(R1)
	CMP.W	#64, 12(R1) { JEQ	.L7
	MOV.W	20(R1), 18(R1)
	MOV.W	24(R1), 22(R1)
	MOV.W	8(R1), 20(R1)
	MOV.W	10(R1), 24(R1)
	MOV.W	R12, 8(R1)
	MOV.W	R14, 10(R1)
	MOV.W	32(R1), 28(R1)
	MOV.W	38(R1), 36(R1)
	MOV.W	R11, 32(R1)
	MOV.W	R13, 38(R1)
	MOV.W	R15, R11
	MOV.W	R4, R13
.L4:
	MOV.W	12(R1), R12
	AND.B	#15, R12
	MOV.B	#15, R14
	CMP.W	12(R1), R14 { JLO	.L2
	MOV.B	#140, R10
	ADDA	R1, R10
	ADDX.A	14(R1), R10
	MOV.B	#76, R14
	ADDA	R1, R14
	ADDX.A	14(R1), R14
	MOV.W	@R10, @R14
	MOV.W	2(R10), 2(R14)
	MOV.W	R12, R10
	RLAM.A	#2, R10
	MOV.W	#268, R15
	ADDA	R1, R15
	ADDA	R15, R10
	MOV.W	-192(R10), R9
	MOV.W	-190(R10), R4
	BRA	#.L3
.L7:
	MOV.W	R15, R10
	MOV.W	R4, R6
	MOV.W	R14, R4
	ADD	#-6553, R12 ; cy
	MOV.W	R12, 44(R1)
	ADDC	#27145, R4
	MOV.W	R4, 46(R1)
	MOV.W	8(R1), R15
	ADD	#-20859, R15 ; cy
	MOV.W	R15, 48(R1)
	MOV.W	10(R1), R9
	ADDC	#-17561, R9
	MOV.W	R9, 50(R1)
	MOV.W	20(R1), R12
	ADD	#-3214, R12 ; cy
	MOV.W	R12, 52(R1)
	MOV.W	24(R1), R14
	ADDC	#15470, R14
	MOV.W	R14, 54(R1)
	MOV.W	18(R1), R15
	ADD	#-2758, R15 ; cy
	MOV.W	R15, 56(R1)
	MOV.W	22(R1), R9
	ADDC	#-23217, R9
	MOV.W	R9, 58(R1)
	ADD	#21119, R10 ; cy
	MOV.W	R10, 60(R1)
	ADDC	#20750, R6
	MOV.W	R6, 62(R1)
	ADD	#26764, R11 ; cy
	MOV.W	R11, 64(R1)
	ADDC	#-25851, R13
	MOV.W	R13, 66(R1)
	MOV.W	32(R1), R12
	ADD	#-9813, R12 ; cy
	MOV.W	R12, 68(R1)
	MOV.W	38(R1), R13
	ADDC	#8067, R13
	MOV.W	R13, 70(R1)
	MOV.W	28(R1), R14
	ADD	#-13031, R14 ; cy
	MOV.W	R14, 72(R1)
	MOV.W	36(R1), R15
	ADDC	#23520, R15
	MOV.W	R15, 74(R1)
	MOVA	#g_sha256_state, R12
	MOV.W	R4, R13
	RPT	#8 { RRUX.W	R13
	MOV.B	R13, @R12
	MOV.B	R4, 1(R12)
	MOV.W	44(R1), R14
	MOV.W	46(R1), R15
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	MOV.B	R14, 2(R12)
	MOV.B	44(R1), 3(R12)
	MOV.W	50(R1), R13
	RPT	#8 { RRUX.W	R13
	MOV.B	R13, 4(R12)
	MOV.W	50(R1), R13
	MOV.B	R13, 5(R12)
	MOV.W	48(R1), R14
	MOV.W	50(R1), R15
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	MOV.B	R14, 6(R12)
	MOV.B	48(R1), 7(R12)
	MOV.W	54(R1), R13
	RPT	#8 { RRUX.W	R13
	MOV.B	R13, 8(R12)
	MOV.W	54(R1), R13
	MOV.B	R13, 9(R12)
	MOV.W	52(R1), R14
	MOV.W	54(R1), R15
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	MOV.B	R14, 10(R12)
	MOV.B	52(R1), 11(R12)
	MOV.W	R9, R13
	RPT	#8 { RRUX.W	R13
	MOV.B	R13, 12(R12)
	MOV.B	R9, 13(R12)
	MOV.W	56(R1), R14
	MOV.W	58(R1), R15
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	MOV.B	R14, 14(R12)
	MOV.B	56(R1), 15(R12)
	MOV.W	R6, R13
	RPT	#8 { RRUX.W	R13
	MOV.B	R13, 16(R12)
	MOV.B	R6, 17(R12)
	MOV.W	60(R1), R14
	MOV.W	62(R1), R15
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	MOV.B	R14, 18(R12)
	MOV.B	60(R1), 19(R12)
	MOV.W	66(R1), R13
	RPT	#8 { RRUX.W	R13
	MOV.B	R13, 20(R12)
	MOV.W	66(R1), R13
	MOV.B	R13, 21(R12)
	MOV.W	64(R1), R14
	MOV.W	66(R1), R15
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	MOV.B	R14, 22(R12)
	MOV.B	64(R1), 23(R12)
	MOV.W	70(R1), R13
	RPT	#8 { RRUX.W	R13
	MOV.B	R13, 24(R12)
	MOV.W	70(R1), R13
	MOV.B	R13, 25(R12)
	MOV.W	68(R1), R14
	MOV.W	70(R1), R15
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	MOV.B	R14, 26(R12)
	MOV.B	68(R1), 27(R12)
	MOV.W	74(R1), R13
	RPT	#8 { RRUX.W	R13
	MOV.B	R13, 28(R12)
	MOV.W	74(R1), R13
	MOV.B	R13, 29(R12)
	MOV.W	72(R1), R14
	MOV.W	74(R1), R15
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	CLRC { RRC.W	R15 { RRC.W	R14
	MOV.B	R14, 30(R12)
	MOV.B	72(R1), 31(R12)
	; start of epilogue
	ADDA	#268, R1
	POPM.A	#3, r6
	POPM.A	#2, r10
	RETA
	.size	sha256_update_chain, .-sha256_update_chain
	.balign 2
	.global	sha256_compute
	.type	sha256_compute, @function
sha256_compute:
; start of function
; attributes: 
; framesize_regs:     4
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          4
; elim ap -> fp       8
; elim fp -> sp       0
; saved regs: R10
	; start of prologue
	PUSHM.A	#1, R10
	; end of prologue
	MOVX.W	#23168, &WDTCTL
 ; 186 "core/src_compile/sha256_msp430.c" 1
	dint { nop
 ; 0 "" 2
 ; 188 "core/src_compile/sha256_msp430.c" 1
	mov.w r8, &write_count_lee
 ; 0 "" 2
	BISX.B	#48, &PBSEL_H
	BISX.B	#1, &UCA1CTLW0_L
	BISX.B	#64, &UCA1CTLW0_L
	MOVX.B	#3, &UCA1BRW_L
	MOVX.B	#-42, &UCA1MCTL
	MOVX.B	#0, &UCA1CTLW0_H
	BICX.B	#1, &UCA1CTLW0_L
	BISX.B	#1, &UCA1ICTL_L
	MOVX.W	&r6_value, R12
	MOVX.W	&r6_value+2, R13
	MOVX.W	&r6_value+4, R14
	MOVX.W	&r6_value+6, R15
	CALLA	#sha256_update_chain
	MOV.B	#32, R13
	MOVA	#g_sha256_state, R12
	CALLA	#uart_send_hex_data
	MOVA	#uart_send_byte, R10
	MOV.B	#84, R12
	CALLA	R10
	MOV.B	#10, R12
	CALLA	R10
	MOV.B	#13, R12
	CALLA	R10
 ; 208 "core/src_compile/sha256_msp430.c" 1
	mov.w &write_count_lee, r8
 ; 0 "" 2
	; start of epilogue
	POPM.A	#1, r10
	RETA
	.size	sha256_compute, .-sha256_compute
	.balign 2
	.global	sha256_compute_no_send
	.type	sha256_compute_no_send, @function
sha256_compute_no_send:
; start of function
; attributes: 
; framesize_regs:     0
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          0
; elim ap -> fp       4
; elim fp -> sp       0
; saved regs:(none)
	; start of prologue
	; end of prologue
	MOVX.W	#23168, &WDTCTL
 ; 215 "core/src_compile/sha256_msp430.c" 1
	dint { nop
 ; 0 "" 2
 ; 217 "core/src_compile/sha256_msp430.c" 1
	mov.w r8, &write_count_lee
 ; 0 "" 2
	MOVX.W	&r6_value, R12
	MOVX.W	&r6_value+2, R13
	MOVX.W	&r6_value+4, R14
	MOVX.W	&r6_value+6, R15
	CALLA	#sha256_update_chain
 ; 223 "core/src_compile/sha256_msp430.c" 1
	mov.w &write_count_lee, r8
 ; 0 "" 2
	; start of epilogue
	RETA
	.size	sha256_compute_no_send, .-sha256_compute_no_send
	.balign 2
	.global	sha256_send
	.type	sha256_send, @function
sha256_send:
; start of function
; attributes: 
; framesize_regs:     4
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          4
; elim ap -> fp       8
; elim fp -> sp       0
; saved regs: R10
	; start of prologue
	PUSHM.A	#1, R10
	; end of prologue
	MOVX.W	#23168, &WDTCTL
 ; 230 "core/src_compile/sha256_msp430.c" 1
	dint { nop
 ; 0 "" 2
 ; 232 "core/src_compile/sha256_msp430.c" 1
	mov.w r8, &write_count_lee
 ; 0 "" 2
	BISX.B	#48, &PBSEL_H
	BISX.B	#1, &UCA1CTLW0_L
	BISX.B	#64, &UCA1CTLW0_L
	MOVX.B	#3, &UCA1BRW_L
	MOVX.B	#-42, &UCA1MCTL
	MOVX.B	#0, &UCA1CTLW0_H
	BICX.B	#1, &UCA1CTLW0_L
	BISX.B	#1, &UCA1ICTL_L
	MOV.B	#32, R13
	MOVA	#g_sha256_state, R12
	CALLA	#uart_send_hex_data
	MOVA	#uart_send_byte, R10
	MOV.B	#84, R12
	CALLA	R10
	MOV.B	#10, R12
	CALLA	R10
	MOV.B	#13, R12
	CALLA	R10
 ; 248 "core/src_compile/sha256_msp430.c" 1
	mov.w &write_count_lee, r8
 ; 0 "" 2
	; start of epilogue
	POPM.A	#1, r10
	RETA
	.size	sha256_send, .-sha256_send
	.balign 2
	.global	sha256_send_with_write_count
	.type	sha256_send_with_write_count, @function
sha256_send_with_write_count:
; start of function
; attributes: 
; framesize_regs:     8
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          8
; elim ap -> fp       12
; elim fp -> sp       0
; saved regs: R6 R10
	; start of prologue
	PUSHM.A	#1, R10
	PUSHM.A	#1, R6
	; end of prologue
	MOVX.W	#23168, &WDTCTL
 ; 255 "core/src_compile/sha256_msp430.c" 1
	dint { nop
 ; 0 "" 2
 ; 257 "core/src_compile/sha256_msp430.c" 1
	mov.w r8, &write_count_lee
 ; 0 "" 2
	BISX.B	#48, &PBSEL_H
	BISX.B	#1, &UCA1CTLW0_L
	BISX.B	#64, &UCA1CTLW0_L
	MOVX.B	#3, &UCA1BRW_L
	MOVX.B	#-42, &UCA1MCTL
	MOVX.B	#0, &UCA1CTLW0_H
	BICX.B	#1, &UCA1CTLW0_L
	BISX.B	#1, &UCA1ICTL_L
	MOVA	#uart_send_hex_data, R10
	MOV.B	#32, R13
	MOVA	#g_sha256_state, R12
	CALLA	R10
	MOVA	#write_count_lee_bytes, R6
	MOVA	R6, R13
	MOVX.W	&write_count_lee, R12
	CALLA	#uint16_to_bytes
	MOV.B	#2, R13
	MOVA	R6, R12
	CALLA	R10
	MOVA	#uart_send_byte, R10
	MOV.B	#84, R12
	CALLA	R10
	MOV.B	#10, R12
	CALLA	R10
	MOV.B	#13, R12
	CALLA	R10
 ; 278 "core/src_compile/sha256_msp430.c" 1
	mov.w &write_count_lee, r8
 ; 0 "" 2
	; start of epilogue
	POPM.A	#1, r6
	POPM.A	#1, r10
	RETA
	.size	sha256_send_with_write_count, .-sha256_send_with_write_count
	.section	.tcm:rodata,"a"
	.balign 2
	.type	K256, @object
	.size	K256, 256
K256:
	.long	1116352408
	.long	1899447441
	.long	-1245643825
	.long	-373957723
	.long	961987163
	.long	1508970993
	.long	-1841331548
	.long	-1424204075
	.long	-670586216
	.long	310598401
	.long	607225278
	.long	1426881987
	.long	1925078388
	.long	-2132889090
	.long	-1680079193
	.long	-1046744716
	.long	-459576895
	.long	-272742522
	.long	264347078
	.long	604807628
	.long	770255983
	.long	1249150122
	.long	1555081692
	.long	1996064986
	.long	-1740746414
	.long	-1473132947
	.long	-1341970488
	.long	-1084653625
	.long	-958395405
	.long	-710438585
	.long	113926993
	.long	338241895
	.long	666307205
	.long	773529912
	.long	1294757372
	.long	1396182291
	.long	1695183700
	.long	1986661051
	.long	-2117940946
	.long	-1838011259
	.long	-1564481375
	.long	-1474664885
	.long	-1035236496
	.long	-949202525
	.long	-778901479
	.long	-694614492
	.long	-200395387
	.long	275423344
	.long	430227734
	.long	506948616
	.long	659060556
	.long	883997877
	.long	958139571
	.long	1322822218
	.long	1537002063
	.long	1747873779
	.long	1955562222
	.long	2024104815
	.long	-2067236844
	.long	-1933114872
	.long	-1866530822
	.long	-1538233109
	.long	-1090935817
	.long	-965641998
	.global	r6_value
	.section .bss
	.balign 2
	.type	r6_value, @object
	.size	r6_value, 8
r6_value:
	.zero	8
	.local	g_msg40
	.comm	g_msg40,40,1
	.local	g_sha256_state
	.comm	g_sha256_state,32,1
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.2.0.50) 9.2.0"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 2
