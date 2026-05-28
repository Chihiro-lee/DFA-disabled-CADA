	.file	"secureUpdate.c"
.text
	.section	.tcm:codeUpper,"ax",@progbits
	.balign 2
	.global	INTERRUPT_ISR
	.section	__interrupt_vector_1,"ax",@progbits
	.word	INTERRUPT_ISR
		.section	.tcm:codeUpper
	.type	INTERRUPT_ISR, @function
INTERRUPT_ISR:
; start of function
; attributes: interrupt 
; framesize_regs:     8
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          8
; elim ap -> fp       12
; elim fp -> sp       0
; saved regs: R12 R13
	; start of prologue
	PUSHM.A	#2, R13
	; end of prologue
	MOVX.W	&rcvBufCount, R12
	MOV.W	R12, R13
	ADD.W	#1, R13
	MOVX.W	R13, &rcvBufCount
	MOV.W	R12, R12
	MOVX.B	&UCA1RXBUF, rcvBuf(R12)
	MOVX.W	&rcvBufCount, R12
	CMP.W	#512, R12 { JNE	.L1
	BICX.B	#1, &UCA1ICTL_L
.L1:
	; start of epilogue
	POPM.A	#2, r13
	RETI
	.size	INTERRUPT_ISR, .-INTERRUPT_ISR
	.balign 2
	.global	launchVerification
	.type	launchVerification, @function
launchVerification:
; start of function
; attributes: 
; framesize_regs:     20
; framesize_locals:   60
; framesize_outgoing: 0
; framesize:          80
; elim ap -> fp       24
; elim fp -> sp       60
; saved regs: R4 R5 R6 R9 R10
	; start of prologue
	PUSHM.A	#2, R10
	PUSHM.A	#3, R6
	SUBA	#60, R1
	; end of prologue
	MOV.W	R12, R9
	BISX.B	#1, &PAOUT_L
	MOVA	#verify, R10
	MOV.B	#0, R14
	MOV.W	R12, R13
	MOVX.W	&appBottomText, R12
	CALLA	R10
	MOV.B	#1, R14
	MOV.W	R9, R13
	MOVX.W	&appBottomText, R12
	CALLA	R10
	MOVX.W	#-23296, &FCTL3
	MOVX.W	#-23292, &FCTL1
	MOVX.W	&appBottomROdata, R10
	MOVX.W	&appBottomROdata+2, R11
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R12
	MOV.W	#0, @R12
.L5:
	MOVX.W	&FCTL3, R12
	AND.B	#1, R12
	BITX.W	#1, &FCTL3 { JNE	.L5
	MOV.W	R12, 12(R1)
	MOVX.A	R9, 24(R1)
	MOVX.W	&elfAddress, R11
	MOVX.W	&elfAddress+2, R12
	PUSH.W	R12 { PUSH.W	R11 { POPM.A	#1, R14
	MOV.B	@R14, R12
	CMP.B	#0, @R14 { JEQ	.L7
	MOV.W	R11, R4
	ADD	#1, R4 ; cy
	MOVX.W	&elfAddress+2, R5
	ADDC	#0, R5
	PUSH.W	R5 { PUSH.W	R4 { POPM.A	#1, R6
	ADD.B	#-1, R12
	MOV.B	R12, R12
	MOVA	R12, R14
	RLAM.A	#3, R14
	ADDA	R14, R12
	MOVA	R6, R14
	ADDA	#9, R14
	ADDA	R14, R12
	MOVA	R12, @R1
	MOVX.W	&appTopText, R4
	MOV.W	#0,R5
	MOV.W	R4, 4(R1)
	MOV.W	R5, 6(R1)
	MOV.W	R4, 36(R1)
	MOVX.W	&appTopRam, R9
	MOV.W	#0,R10
	MOV.W	R9, 8(R1)
	MOV.W	R10, 10(R1)
	MOV.W	R9, 38(R1)
.L43:
	CMP.B	#0, 6(R6) { JEQ	.L9
	MOV.B	3(R6), R14
	RPT	#8 { RLAX.W	R14
	MOV.B	2(R6), R12
	BIS.W	R14, R12
	MOV.B	5(R6), R14
	RPT	#8 { RLAX.W	R14
	MOV.B	4(R6), R13
	BIS.W	R14, R13
	MOVX.W	&appBottomText, R10
	MOV.W	R10,R4 { MOV.W	#0,R5
	CMP.W	#0, R13 { JNE	.L45
	CMP.W	R10, R12 { JLO	.L10
.L45:
	MOVX.W	&appTopText, R11
	MOV.W	R11,R14 { MOV.W	#0,R15
	CMP.W	#0, R13 { JNE	.L10
	CMP.W	#0, R15 { JNE	.L9
	CMP.W	R12, R14 { JHS	.L9
.L10:
	MOV.B	1(R6), R14
	RPT	#8 { RLAX.W	R14
	MOV.B	@R6, R15
	BIS.W	R15, R14
	CMP.W	#0, R14 { JEQ	.L9
	MOV.B	8(R6), R15
	RPT	#8 { RLAX.W	R15
	MOV.B	7(R6), R9
	BIS.W	R9, R15
	MOVX.W	&appBottomRam, R9
	MOV.W	R9,R10 { MOV.W	#0,R11
	CMP.W	#0, R13 { JNE	.L46
	CMP.W	R10, R12 { JHS	.L46
.L14:
	MOV.W	R5, R9
	CMP.W	R5, R13 { JLO	.L17
	CMP.W	#0, R13 { JNE	.L48
	CMPX.W	&appBottomText, R12 { JHS	.L48
.L17:
	CMPX.W	&appBottomROdata+2, R13 { JLO	.L27
	MOVX.W	&appBottomROdata+2, R10
	CMP.W	R13, R10 { JNE	.L51
	CMPX.W	&appBottomROdata, R12 { JHS	.L51
.L27:
	MOV.W	R13, R10
	CMPX.W	&vectorBottom+2, R13 { JHS	.L79
.L35:
	MOVX.W	#6, &WDTCTL
.L7:
	CALLA	#launchAppCode
	; start of epilogue
	ADDA	#60, R1
	POPM.A	#3, r6
	POPM.A	#2, r10
	RETA
.L48:
	MOV.W	R14,R10 { MOV.W	#0,R11
	MOV.W	R10, R4
	ADD	R12, R4 ; cy
	MOV.W	R4, 18(R1)
	ADDC	R13, R11
	CMP.W	#0, R11 { JNE	.L17
	CMP.W	#0, 6(R1) { JNE	.L49
	CMP.W	R4, 36(R1) { JLO	.L17
.L49:
	MOV.W	R15,R4 { MOV.W	#0,R5
	MOV.W	R4, R9
	ADDX	&elfAddress, R9 ; cy
	MOV.W	R9, 28(R1)
	MOV.W	R5, R10
	ADDCX	&elfAddress+2, R10
	MOV.W	R10, 30(R1)
	MOV.W	28(R1), R4
	MOV.W	30(R1), R5
	PUSH.W	R5 { PUSH.W	R4 { POPM.A	#1, R4
	MOVA	R4, 20(R1)
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R5
	MOVA	R5, 14(R1)
	MOVX.W	#-23296, &FCTL3
	MOV.W	R12, R9
	AND.B	#3, R9
	MOV.W	R9, 32(R1)
	MOV.W	#0, 34(R1)
	MOV.W	32(R1), R4
	MOV.W	34(R1), R5
	PUSH.W	R5 { PUSH.W	R4 { POPM.A	#1, R10
	CMPA	#0, R10 { JEQ	.L20
	MOVX.W	#-23232, &FCTL1
	MOVA	14(R1), R9
	MOVA	20(R1), R4
	ADDX.A	#2, 20(R1)
	MOV.W	@R4+, @R9
	ADDA	#2, R9
	MOVA	R9, 14(R1)
	MOV.W	R14, R5
	ADD.W	#-2, R5
.L21:
	MOV.W	R5, R9
	RRUM.W	#2, R9
	MOVA	20(R1), R4
	MOVA	14(R1), R10
	MOV.W	12(R1), R15
.L22:
	MOV.W	@R4+, @R10
	MOV.W	@R4+, 2(R10)
	ADDA	#4, R10
	ADD.W	#1, R15
	CMP.W	R9, R15 { JLO	.L22
	CMP.W	#0, R9 { JEQ	.L23
	MOV.W	R9, R10
.L24:
	BIT.W	#3, R5 { JEQ	.L25
	MOVX.W	#-23232, &FCTL1
	ADD.W	R10, R10
	MOV.W	R10, R10
	ADDA	R10, R10
	MOVA	20(R1), R4
	ADDA	R10, R4
	ADDX.A	14(R1), R10
	MOV.W	@R4, @R10
.L25:
	MOVA	24(R1), R9
	MOV.W	@R9, R9
	MOV.W	R9,R4 { MOV.W	#0,R5
	CMP.W	#0, R11 { JEQ	.L80
.L50:
	ADD.W	R12, R14
	MOVA	24(R1), R4
	MOV.W	R14, @R4
.L9:
	ADDA	#9, R6
	CMPX.A	@R1, R6 { JNE	.L43
.L81:
	CALLA	#launchAppCode
	; start of epilogue
	ADDA	#60, R1
	POPM.A	#3, r6
	POPM.A	#2, r10
	RETA
.L46:
	MOV.W	R14,R10 { MOV.W	#0,R11
	MOV.W	R10, R9
	ADD	R12, R9 ; cy
	MOV.W	R11, R10
	ADDC	R13, R10
	CMP.W	#0, R10 { JNE	.L14
	CMP.W	#0, 10(R1) { JNE	.L47
	CMP.W	R9, 38(R1) { JLO	.L14
.L47:
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R12
	MOV.W	R15,R10 { MOV.W	#0,R11
	MOV.W	R10, R13
	ADDX	&elfAddress, R13 ; cy
	MOV.W	R13, 56(R1)
	MOV.W	R11, R15
	ADDCX	&elfAddress+2, R15
	MOV.W	R15, 58(R1)
	MOV.W	56(R1), R4
	MOV.W	58(R1), R5
	PUSH.W	R5 { PUSH.W	R4 { POPM.A	#1, R13
	MOV.W	R14, R14
	CALLA	#memcpy
	ADDA	#9, R6
	CMPX.A	@R1, R6 { JNE	.L43
	BRA	#.L81
.L79:
	CMPX.W	R13, &vectorBottom+2 { JEQ	.L82
.L53:
	MOV.W	R14,R10 { MOV.W	#0,R11
	ADD	R12, R10 ; cy
	MOV.W	R11, R9
	ADDC	R13, R9
	CMPX.W	R9, &vectorTop+2 { JLO	.L35
	CMPX.W	R9, &vectorTop+2 { JNE	.L54
	CMPX.W	R10, &vectorTop { JLO	.L35
.L54:
	MOV.W	R15,R10 { MOV.W	#0,R11
	MOV.W	R10, R15
	ADDX	&elfAddress, R15 ; cy
	MOV.W	R15, 48(R1)
	MOV.W	R11, R4
	ADDCX	&elfAddress+2, R4
	MOV.W	R4, 50(R1)
	MOV.W	48(R1), R10
	MOV.W	50(R1), R11
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R9
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R4
	MOVX.W	#-23296, &FCTL3
	MOV.W	R12, R11
	AND.B	#3, R11
	MOV.W	R11, 52(R1)
	MOV.W	#0, 54(R1)
	MOV.W	52(R1), R10
	MOV.W	54(R1), R11
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R12
	CMPA	#0, R12 { JNE	.L83
	MOVX.W	#-23168, &FCTL1
.L39:
	MOV.W	R14, R15
	RRUM.W	#2, R15
	MOVA	R9, R10
	MOVA	R4, R12
	MOV.W	12(R1), R13
.L40:
	MOV.W	@R10+, @R12
	MOV.W	@R10+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R15, R13 { JLO	.L40
.L77:
	CMP.W	#0, R15 { JNE	.L42
	MOV.B	#1, R15
.L42:
	BIT.W	#3, R14 { JEQ	.L9
	MOVX.W	#-23232, &FCTL1
	ADD.W	R15, R15
	MOV.W	R15, R12
	ADDA	R12, R12
	MOVA	R9, R14
	ADDA	R12, R14
	ADDA	R4, R12
	MOV.W	@R14, @R12
	ADDA	#9, R6
	CMPX.A	@R1, R6 { JNE	.L43
	BRA	#.L81
.L51:
	MOV.W	R14,R10 { MOV.W	#0,R11
	ADD	R12, R10 ; cy
	MOV.W	R11, R9
	ADDC	R13, R9
	CMPX.W	R9, &appTopROdata+2 { JLO	.L27
	CMPX.W	R9, &appTopROdata+2 { JNE	.L52
	CMPX.W	R10, &appTopROdata { JLO	.L27
.L52:
	MOV.W	R15,R10 { MOV.W	#0,R11
	MOV.W	R10, R5
	ADDX	&elfAddress, R5 ; cy
	MOV.W	R5, 40(R1)
	MOV.W	R11, R9
	ADDCX	&elfAddress+2, R9
	MOV.W	R9, 42(R1)
	MOV.W	40(R1), R10
	MOV.W	42(R1), R11
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R9
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R4
	MOVX.W	#-23296, &FCTL3
	MOV.W	R12, R11
	AND.B	#3, R11
	MOV.W	R11, 44(R1)
	MOV.W	#0, 46(R1)
	MOV.W	44(R1), R10
	MOV.W	46(R1), R11
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R12
	CMPA	#0, R12 { JNE	.L84
	MOVX.W	#-23168, &FCTL1
.L31:
	MOV.W	R14, R15
	RRUM.W	#2, R15
	MOVA	R9, R10
	MOVA	R4, R12
	MOV.W	12(R1), R13
.L32:
	MOV.W	@R10+, @R12
	MOV.W	@R10+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R15, R13 { JLO	.L32
	BRA	#.L77
.L82:
	MOV.W	R12, R10
	CMPX.W	&vectorBottom, R12 { JHS	.L53
	MOVX.W	#6, &WDTCTL
	BRA	#.L7
.L80:
	MOV.W	R5, R10
	CMP.W	#0, R5 { JNE	.L9
	CMP.W	18(R1), R4 { JHS	.L9
	BRA	#.L50
.L23:
	MOV.B	#1, R10
	BRA	#.L24
.L20:
	MOVX.W	#-23168, &FCTL1
	MOV.W	R14, R5
	BRA	#.L21
.L84:
	MOVX.W	#-23232, &FCTL1
	MOV.W	@R9+, @R4
	ADDA	#2, R4
	ADD.W	#-2, R14
	BRA	#.L31
.L83:
	MOVX.W	#-23232, &FCTL1
	MOV.W	@R9+, @R4
	ADDA	#2, R4
	ADD.W	#-2, R14
	BRA	#.L39
	.size	launchVerification, .-launchVerification
	.balign 2
	.global	overWriteMemory
	.type	overWriteMemory, @function
overWriteMemory:
; start of function
; attributes: 
; framesize_regs:     12
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          12
; elim ap -> fp       16
; elim fp -> sp       0
; saved regs: R4 R6 R10
	; start of prologue
	PUSHM.A	#1, R10
	PUSHM.A	#1, R6
	PUSHM.A	#1, R4
	; end of prologue
	MOVA	R12, R4
	MOVX.W	#-23296, &FCTL3
	MOVA	R14, R12
	ANDX.B	#3, R12
	CMPA	#0, R12 { JEQ	.L86
	MOVX.W	#-23232, &FCTL1
	MOV.W	@R4+, @R14
	ADDA	#2, R14
	ADD.W	#-2, R13
.L87:
	MOV.W	R13, R15
	RRUM.W	#2, R15
	MOVA	R4, R6
	MOVA	R14, R10
	MOV.B	#0, R12
.L88:
	MOV.W	@R6+, @R10
	MOV.W	@R6+, 2(R10)
	ADDA	#4, R10
	ADD.W	#1, R12
	CMP.W	R15, R12 { JLO	.L88
	CMP.W	#0, R15 { JEQ	.L89
	MOV.W	R15, R10
.L90:
	BIT.W	#3, R13 { JEQ	.L91
	MOVX.W	#-23232, &FCTL1
	ADD.W	R10, R10
	MOV.W	R10, R10
	ADDA	R10, R10
	ADDA	R10, R4
	ADDA	R10, R14
	MOV.W	@R4, @R14
.L91:
	MOV.B	#1, R12
	; start of epilogue
	POPM.A	#1, r4
	POPM.A	#1, r6
	POPM.A	#1, r10
	RETA
.L89:
	MOV.B	#1, R10
	BRA	#.L90
.L86:
	MOVX.W	#-23168, &FCTL1
	BRA	#.L87
	.size	overWriteMemory, .-overWriteMemory
	.balign 2
	.global	deploy
	.type	deploy, @function
deploy:
; start of function
; attributes: 
; framesize_regs:     20
; framesize_locals:   64
; framesize_outgoing: 0
; framesize:          84
; elim ap -> fp       24
; elim fp -> sp       64
; saved regs: R4 R5 R6 R9 R10
	; start of prologue
	PUSHM.A	#2, R10
	PUSHM.A	#3, R6
	SUBA	#64, R1
	; end of prologue
	MOVA	R12, 16(R1)
	MOV.B	R13, R11
	MOVX.W	&elfAddress, R12
	MOVX.W	&elfAddress+2, R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R10
	MOV.B	@R10, R12
	CMP.B	#0, @R10 { JEQ	.L136
	MOVX.W	&elfAddress, R14
	ADD	#1, R14 ; cy
	MOVX.W	&elfAddress+2, R15
	ADDC	#0, R15
	PUSH.W	R15 { PUSH.W	R14 { POPM.A	#1, R6
	ADD.B	#-1, R12
	MOV.B	R12, R12
	MOVA	R12, R14
	RLAM.A	#3, R14
	ADDA	R14, R12
	MOVA	R6, R14
	ADDA	#9, R14
	MOVA	R12, R9
	ADDA	R14, R9
	MOVX.W	&appTopText, R13
	MOV.W	#0,R14
	MOV.W	R13, 8(R1)
	MOV.W	R14, 10(R1)
	MOV.W	R13, 26(R1)
	MOVX.W	&appTopRam, R12
	MOV.W	#0,R13
	MOV.W	R12, 12(R1)
	MOV.W	R13, 14(R1)
	MOV.W	R12, 28(R1)
.L135:
	CMP.W	#1, R11 { JEQ	.L168
	CMP.W	#0, R11 { JNE	.L101
	CMP.B	#0, 6(R6) { JEQ	.L101
	MOV.B	3(R6), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	2(R6), R4
	BIS.W	R12, R4
	MOV.B	5(R6), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	4(R6), R5
	BIS.W	R12, R5
	MOVX.W	&appBottomText, R14
	MOV.W	R14,R12 { MOV.W	#0,R13
	MOV.W	R5, R10
	CMP.W	R5, R11 { JNE	.L139
	CMP.W	R12, R4 { JHS	.L139
.L102:
	MOV.B	1(R6), R15
	RPT	#8 { RLAX.W	R15
	MOV.B	@R6, R14
	BIS.W	R14, R15
	CMP.W	#0, R15 { JEQ	.L101
	MOV.B	8(R6), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	7(R6), R10
	BIS.W	R12, R10
	MOV.W	R10, 22(R1)
	MOVX.W	&appBottomRam, R14
	MOV.W	R14,R12 { MOV.W	#0,R13
	CMP.W	#0, R5 { JNE	.L140
	CMP.W	R12, R4 { JHS	.L140
.L107:
	MOVX.W	&appBottomText, R14
	MOV.W	R14,R12 { MOV.W	#0,R13
	MOV.W	R5, R10
	CMP.W	#0, R5 { JNE	.L142
	CMP.W	R12, R4 { JHS	.L142
.L110:
	CMPX.W	&appBottomROdata+2, R5 { JLO	.L120
	CMPX.W	R5, &appBottomROdata+2 { JEQ	.L169
	MOV.W	R15,R12 { MOV.W	#0,R13
	MOV.W	R4, R10
	ADD	R12, R10 ; cy
	MOV.W	R5, R12
	ADDC	R13, R12
	CMPX.W	R12, &appTopROdata+2 { JHS	.L170
.L120:
	CMPX.W	&vectorBottom+2, R5 { JLO	.L138
	CMPX.W	R5, &vectorBottom+2 { JEQ	.L171
.L147:
	MOV.W	R15,R12 { MOV.W	#0,R13
	MOV.W	R4, R10
	ADD	R12, R10 ; cy
	MOV.W	R5, R12
	ADDC	R13, R12
	CMPX.W	R12, &vectorTop+2 { JHS	.L172
.L138:
	MOV.B	#0, R12
.L176:
	; start of epilogue
	ADDA	#64, R1
	POPM.A	#3, r6
	POPM.A	#2, r10
	RETA
.L139:
	MOVX.W	&appTopText, R14
	MOV.W	R14,R12 { MOV.W	#0,R13
	MOV.W	R5, R10
	CMP.W	#0, R5 { JNE	.L102
	CMP.W	#0, R13 { JEQ	.L173
.L101:
	ADDA	#9, R6
	CMPA	R9, R6 { JNE	.L135
.L136:
	MOV.B	#1, R12
	; start of epilogue
	ADDA	#64, R1
	POPM.A	#3, r6
	POPM.A	#2, r10
	RETA
.L140:
	MOV.W	R15,R12 { MOV.W	#0,R13
	MOV.W	R4, R10
	ADD	R12, R10 ; cy
	MOV.W	R5, R12
	ADDC	R13, R12
	CMP.W	#0, R12 { JNE	.L107
	CMP.W	#0, 14(R1) { JNE	.L141
	CMP.W	R10, 28(R1) { JLO	.L107
.L141:
	PUSH.W	R5 { PUSH.W	R4 { POPM.A	#1, R4
	MOV.W	22(R1), R10
	MOV.W	R10,R12 { MOV.W	#0,R13
	MOV.W	R12, R14
	ADDX	&elfAddress, R14 ; cy
	MOV.W	R14, 60(R1)
	MOV.W	R13, R10
	ADDCX	&elfAddress+2, R10
	MOV.W	R10, 62(R1)
	MOV.W	60(R1), R12
	MOV.W	62(R1), R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R10
	MOV.W	R15, R14
	MOVA	R10, R13
	MOVA	R4, R12
	MOVA	R11, @R1
	CALLA	#memcpy
	MOVA	@R1, R11
	ADDA	#9, R6
	CMPA	R9, R6 { JNE	.L135
	BRA	#.L136
.L142:
	MOV.W	R15,R12 { MOV.W	#0,R13
	MOV.W	R4, R14
	MOV.W	R4, R10
	ADD	R12, R14 ; cy
	MOV.W	R14, 20(R1)
	MOV.W	R5, R14
	ADDC	R13, R14
	MOV.W	R14, 4(R1)
	CMP.W	#0, R14 { JNE	.L110
	CMP.W	#0, 10(R1) { JNE	.L143
	CMP.W	20(R1), 26(R1) { JLO	.L110
.L143:
	MOV.W	22(R1), R10
	MOV.W	R10,R12 { MOV.W	#0,R13
	MOV.W	R12, R14
	ADDX	&elfAddress, R14 ; cy
	MOV.W	R14, 34(R1)
	MOV.W	R13, R10
	ADDCX	&elfAddress+2, R10
	MOV.W	R10, 36(R1)
	MOV.W	34(R1), R12
	MOV.W	36(R1), R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R12
	MOVA	R12, 30(R1)
	PUSH.W	R5 { PUSH.W	R4 { POPM.A	#1, R13
	MOVA	R13, 22(R1)
	MOVX.W	#-23296, &FCTL3
	MOV.W	R4, R14
	AND.B	#3, R14
	MOV.W	R14, 38(R1)
	MOV.W	#0, 40(R1)
	MOV.W	38(R1), R13
	MOV.W	40(R1), R14
	PUSH.W	R14 { PUSH.W	R13 { POPM.A	#1, R12
	CMPA	#0, R12 { JNE	.L174
	MOVX.W	#-23168, &FCTL1
	MOV.W	R15, 42(R1)
	MOV.W	R15, R10
.L114:
	RRUM.W	#2, R10
	MOVA	30(R1), R14
	MOVA	22(R1), R12
	MOV.B	#0, R13
.L115:
	MOV.W	@R14+, @R12
	MOV.W	@R14+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R10, R13 { JLO	.L115
	CMP.W	#0, R10 { JNE	.L117
	MOV.B	#1, R10
.L117:
	BITX.W	#3, 42(R1) { JEQ	.L118
	MOVX.W	#-23232, &FCTL1
	ADD.W	R10, R10
	MOV.W	R10, R12
	ADDA	R12, R12
	MOVA	30(R1), R14
	ADDA	R12, R14
	ADDX.A	22(R1), R12
	MOV.W	@R14, @R12
.L118:
	MOVA	16(R1), R14
	MOV.W	@R14, R14
	MOV.W	R14,R12 { MOV.W	#0,R13
	CMP.W	#0, 4(R1) { JEQ	.L175
.L144:
	MOV.W	R4, R13
	ADD.W	R15, R13
	MOVA	16(R1), R12
	MOV.W	R13, @R12
	BRA	#.L101
.L168:
	CMP.B	#1, 6(R6) { JNE	.L101
	MOV.B	3(R6), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	2(R6), R4
	BIS.W	R12, R4
	MOV.B	5(R6), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	4(R6), R5
	BIS.W	R12, R5
	MOVX.W	&appTopText, R14
	MOV.W	R14,R12 { MOV.W	#0,R13
	MOV.W	R5, R10
	CMP.W	#0, R5 { JNE	.L101
	CMP.W	R12, R4 { JLO	.L102
	ADDA	#9, R6
	CMPA	R9, R6 { JNE	.L135
	BRA	#.L136
.L173:
	CMP.W	R4, R12 { JLO	.L102
	ADDA	#9, R6
	CMPA	R9, R6 { JNE	.L135
	BRA	#.L136
.L169:
	CMPX.W	&appBottomROdata, R4 { JLO	.L120
	MOV.W	R15,R12 { MOV.W	#0,R13
	MOV.W	R4, R10
	ADD	R12, R10 ; cy
	MOV.W	R5, R12
	ADDC	R13, R12
	CMPX.W	R12, &appTopROdata+2 { JLO	.L120
	BRA	#.L170
.L171:
	CMPX.W	&vectorBottom, R4 { JHS	.L147
	MOV.B	#0, R12
	BRA	#.L176
.L170:
	CMPX.W	R12, &appTopROdata+2 { JNE	.L146
	CMPX.W	R10, &appTopROdata { JLO	.L120
.L146:
	MOV.W	22(R1), R10
	MOV.W	R10,R12 { MOV.W	#0,R13
	MOV.W	R12, R14
	ADDX	&elfAddress, R14 ; cy
	MOV.W	R14, 44(R1)
	MOV.W	R13, R10
	ADDCX	&elfAddress+2, R10
	MOV.W	R10, 46(R1)
	MOV.W	44(R1), R12
	MOV.W	46(R1), R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R12
	MOVA	R12, 4(R1)
	PUSH.W	R5 { PUSH.W	R4 { POPM.A	#1, R5
	MOVX.W	#-23296, &FCTL3
	MOV.W	R4, R13
	AND.B	#3, R13
	MOV.W	R13, 48(R1)
	MOV.W	#0, 50(R1)
	MOV.W	48(R1), R13
	MOV.W	50(R1), R14
	PUSH.W	R14 { PUSH.W	R13 { POPM.A	#1, R12
	CMPA	#0, R12 { JNE	.L177
	MOVX.W	#-23168, &FCTL1
.L124:
	MOV.W	R15, R10
	RRUM.W	#2, R10
	MOVA	4(R1), R14
	MOVA	R5, R12
	MOV.B	#0, R13
.L125:
	MOV.W	@R14+, @R12
	MOV.W	@R14+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R10, R13 { JLO	.L125
	CMP.W	#0, R10 { JNE	.L127
	MOV.B	#1, R10
.L127:
	BIT.W	#3, R15 { JEQ	.L101
	MOVX.W	#-23232, &FCTL1
	ADD.W	R10, R10
	MOV.W	R10, R12
.L165:
	ADDA	R12, R12
	MOVA	4(R1), R14
	ADDA	R12, R14
	ADDA	R5, R12
	MOV.W	@R14, @R12
	ADDA	#9, R6
	CMPA	R9, R6 { JNE	.L135
	BRA	#.L136
.L172:
	CMPX.W	R12, &vectorTop+2 { JNE	.L148
	CMPX.W	R10, &vectorTop { JLO	.L138
.L148:
	MOV.W	22(R1), R10
	MOV.W	R10,R12 { MOV.W	#0,R13
	MOV.W	R12, R14
	ADDX	&elfAddress, R14 ; cy
	MOV.W	R14, 52(R1)
	MOV.W	R13, R10
	ADDCX	&elfAddress+2, R10
	MOV.W	R10, 54(R1)
	MOV.W	52(R1), R12
	MOV.W	54(R1), R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R12
	MOVA	R12, 4(R1)
	PUSH.W	R5 { PUSH.W	R4 { POPM.A	#1, R5
	MOVX.W	#-23296, &FCTL3
	MOV.W	R4, R13
	AND.B	#3, R13
	MOV.W	R13, 56(R1)
	MOV.W	#0, 58(R1)
	MOV.W	56(R1), R13
	MOV.W	58(R1), R14
	PUSH.W	R14 { PUSH.W	R13 { POPM.A	#1, R12
	CMPA	#0, R12 { JNE	.L178
	MOVX.W	#-23168, &FCTL1
.L131:
	MOV.W	R15, R10
	RRUM.W	#2, R10
	MOVA	4(R1), R14
	MOVA	R5, R12
	MOV.B	#0, R13
.L132:
	MOV.W	@R14+, @R12
	MOV.W	@R14+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R10, R13 { JLO	.L132
	CMP.W	#0, R10 { JEQ	.L133
	MOV.W	R10, R12
.L134:
	BIT.W	#3, R15 { JEQ	.L101
	MOVX.W	#-23232, &FCTL1
	ADD.W	R12, R12
	MOV.W	R12, R12
	BRA	#.L165
.L174:
	MOVX.W	#-23232, &FCTL1
	MOVA	22(R1), R12
	MOVA	30(R1), R13
	ADDX.A	#2, 30(R1)
	MOV.W	@R13+, @R12
	ADDA	#2, R12
	MOVA	R12, 22(R1)
	MOV.W	R15, R14
	ADD.W	#-2, R14
	MOV.W	R14, 42(R1)
	MOV.W	R14, R10
	BRA	#.L114
.L177:
	MOVX.W	#-23232, &FCTL1
	MOVA	4(R1), R12
	ADDX.A	#2, 4(R1)
	MOV.W	@R12+, @R5
	ADDA	#2, R5
	ADD.W	#-2, R15
	BRA	#.L124
.L178:
	MOVX.W	#-23232, &FCTL1
	MOVA	4(R1), R12
	ADDX.A	#2, 4(R1)
	MOV.W	@R12+, @R5
	ADDA	#2, R5
	ADD.W	#-2, R15
	BRA	#.L131
.L175:
	CMP.W	#0, R13 { JNE	.L101
	CMP.W	20(R1), R12 { JHS	.L101
	BRA	#.L144
.L133:
	MOV.B	#1, R12
	BRA	#.L134
	.size	deploy, .-deploy
	.balign 2
	.global	load_elf_segment
	.type	load_elf_segment, @function
load_elf_segment:
; start of function
; attributes: 
; framesize_regs:     20
; framesize_locals:   22
; framesize_outgoing: 0
; framesize:          42
; elim ap -> fp       24
; elim fp -> sp       22
; saved regs: R4 R5 R6 R9 R10
	; start of prologue
	PUSHM.A	#2, R10
	PUSHM.A	#3, R6
	SUBA	#22, R1
	; end of prologue
	MOV.W	R12, R9
	MOV.W	R13, R6
	MOVA	R15, @R1
	MOV.B	1(R14), R15
	RPT	#8 { RLAX.W	R15
	MOV.B	@R14, R10
	BIS.W	R10, R15
	CMP.W	#0, R15 { JEQ	.L234
	MOV.B	3(R14), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	2(R14), R10
	BIS.W	R12, R10
	MOV.B	5(R14), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	4(R14), R11
	BIS.W	R12, R11
	MOV.B	8(R14), R13
	RPT	#8 { RLAX.W	R13
	MOV.B	7(R14), R14
	BIS.W	R14, R13
	MOVX.W	&appBottomRam, R12
	MOV.W	R12,R4 { MOV.W	#0,R5
	CMP.W	#0, R11 { JEQ	.L241
.L213:
	MOV.W	R15,R4 { MOV.W	#0,R5
	MOV.W	R4, R12
	ADD	R10, R12 ; cy
	MOV.W	R12, 8(R1)
	MOV.W	R5, R14
	ADDC	R11, R14
	MOVX.W	&appTopRam, R12
	MOV.W	R12,R4 { MOV.W	#0,R5
	CMP.W	#0, R14 { JEQ	.L242
.L182:
	MOVX.W	&appBottomText, R12
	MOV.W	R12,R4 { MOV.W	#0,R5
	CMP.W	#0, R11 { JNE	.L215
	CMP.W	R4, R10 { JHS	.L215
.L185:
	CMPX.W	&appBottomROdata+2, R11 { JLO	.L196
	CMPX.W	R11, &appBottomROdata+2 { JEQ	.L243
.L218:
	MOV.W	R15,R4 { MOV.W	#0,R5
	MOV.W	R4, R12
	ADD	R10, R12 ; cy
	MOV.W	R5, R14
	ADDC	R11, R14
	CMPX.W	R14, &appTopROdata+2 { JHS	.L244
.L196:
	CMPX.W	&vectorBottom+2, R11 { JLO	.L212
	CMPX.W	R11, &vectorBottom+2 { JEQ	.L245
.L220:
	MOV.W	R15,R4 { MOV.W	#0,R5
	MOV.W	R4, R12
	ADD	R10, R12 ; cy
	MOV.W	R5, R14
	ADDC	R11, R14
	CMPX.W	R14, &vectorTop+2 { JHS	.L246
.L212:
	MOV.B	#0, R12
.L250:
	; start of epilogue
	ADDA	#22, R1
	POPM.A	#3, r6
	POPM.A	#2, r10
	RETA
.L246:
	CMPX.W	R14, &vectorTop+2 { JNE	.L221
	CMPX.W	R12, &vectorTop { JLO	.L212
.L221:
	MOV.W	R13,R12 { MOV.W	#0,R13
	ADD	R12, R9 ; cy
	MOV.W	R9, 18(R1)
	ADDC	R13, R6
	MOV.W	R6, 20(R1)
	MOV.W	18(R1), R12
	MOV.W	20(R1), R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R6
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R14
	MOVX.W	#-23296, &FCTL3
	MOV.W	R10, R12
	AND.B	#3, R12
	MOV.B	#0, R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R12
	CMPA	#0, R12 { JNE	.L247
	MOVX.W	#-23168, &FCTL1
.L207:
	MOV.W	R15, R9
	RRUM.W	#2, R9
	MOVA	R6, R10
	MOVA	R14, R12
	MOV.B	#0, R13
.L208:
	MOV.W	@R10+, @R12
	MOV.W	@R10+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R9, R13 { JLO	.L208
.L239:
	CMP.W	#0, R9 { JEQ	.L209
	MOV.W	R9, R12
.L210:
	BIT.W	#3, R15 { JEQ	.L234
	MOVX.W	#-23232, &FCTL1
	ADD.W	R12, R12
	MOV.W	R12, R12
	ADDA	R12, R12
	ADDA	R12, R6
	ADDA	R12, R14
	MOV.W	@R6, @R14
.L234:
	MOV.B	#1, R12
.L181:
	; start of epilogue
	ADDA	#22, R1
	POPM.A	#3, r6
	POPM.A	#2, r10
	RETA
.L215:
	MOV.W	R15,R4 { MOV.W	#0,R5
	MOV.W	R4, R12
	ADD	R10, R12 ; cy
	MOV.W	R12, 8(R1)
	MOV.W	R5, R14
	ADDC	R11, R14
	MOV.W	R14, 4(R1)
	MOVX.W	&appTopText, R12
	MOV.W	R12,R4 { MOV.W	#0,R5
	CMP.W	#0, R14 { JNE	.L185
	CMP.W	#0, R5 { JNE	.L216
	CMP.W	8(R1), R4 { JLO	.L185
.L216:
	MOV.W	R13,R12 { MOV.W	#0,R13
	ADD	R12, R9 ; cy
	MOV.W	R9, 10(R1)
	ADDC	R13, R6
	MOV.W	R6, 12(R1)
	MOV.W	10(R1), R12
	MOV.W	12(R1), R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R9
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R4
	MOVX.W	#-23296, &FCTL3
	MOV.W	R10, R12
	AND.B	#3, R12
	MOV.B	#0, R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R12
	CMPA	#0, R12 { JNE	.L248
	MOVX.W	#-23168, &FCTL1
	MOV.W	R15, R5
.L189:
	MOV.W	R5, R6
	RRUM.W	#2, R6
	MOVA	R9, R14
	MOVA	R4, R12
	MOV.B	#0, R13
.L190:
	MOV.W	@R14+, @R12
	MOV.W	@R14+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R6, R13 { JLO	.L190
	CMP.W	#0, R6 { JEQ	.L191
	MOV.W	R6, R12
.L192:
	BIT.W	#3, R5 { JEQ	.L193
	MOVX.W	#-23232, &FCTL1
	ADD.W	R12, R12
	MOV.W	R12, R12
	ADDA	R12, R12
	MOVA	R9, R14
	ADDA	R12, R14
	ADDA	R4, R12
	MOV.W	@R14, @R12
.L193:
	MOVA	@R1, R14
	MOV.W	@R14, R14
	MOV.W	R14,R12 { MOV.W	#0,R13
	CMP.W	#0, 4(R1) { JEQ	.L249
.L217:
	ADD.W	R10, R15
	MOVA	@R1, R12
	MOV.W	R15, @R12
	MOV.B	#1, R12
	BRA	#.L181
.L241:
	CMP.W	R4, R10 { JLO	.L182
	BRA	#.L213
.L243:
	CMPX.W	&appBottomROdata, R10 { JLO	.L196
	BRA	#.L218
.L245:
	CMPX.W	&vectorBottom, R10 { JHS	.L220
	MOV.B	#0, R12
	BRA	#.L250
.L244:
	CMPX.W	R14, &appTopROdata+2 { JNE	.L219
	CMPX.W	R12, &appTopROdata { JLO	.L196
.L219:
	MOV.W	R13,R12 { MOV.W	#0,R13
	ADD	R12, R9 ; cy
	MOV.W	R9, 14(R1)
	ADDC	R13, R6
	MOV.W	R6, 16(R1)
	MOV.W	14(R1), R13
	MOV.W	16(R1), R14
	PUSH.W	R14 { PUSH.W	R13 { POPM.A	#1, R6
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R14
	MOVX.W	#-23296, &FCTL3
	MOV.W	R10, R12
	AND.B	#3, R12
	MOV.B	#0, R13
	PUSH.W	R13 { PUSH.W	R12 { POPM.A	#1, R12
	CMPA	#0, R12 { JNE	.L251
	MOVX.W	#-23168, &FCTL1
.L200:
	MOV.W	R15, R9
	RRUM.W	#2, R9
	MOVA	R6, R10
	MOVA	R14, R12
	MOV.B	#0, R13
.L201:
	MOV.W	@R10+, @R12
	MOV.W	@R10+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R9, R13 { JLO	.L201
	BRA	#.L239
.L242:
	CMP.W	#0, R5 { JNE	.L214
	CMP.W	8(R1), R4 { JLO	.L182
.L214:
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R12
	MOV.W	R13,R4 { MOV.W	#0,R5
	MOV.W	R4, R10
	ADD	R9, R10 ; cy
	MOV.W	R10, 4(R1)
	MOV.W	R5, R11
	ADDC	R6, R11
	MOV.W	R11, 6(R1)
	MOV.W	4(R1), R10
	MOV.W	6(R1), R11
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R13
	MOV.W	R15, R14
	CALLA	#memcpy
	MOV.B	#1, R12
	BRA	#.L181
.L248:
	MOVX.W	#-23232, &FCTL1
	MOV.W	@R9+, @R4
	ADDA	#2, R4
	MOV.W	R15, R5
	ADD.W	#-2, R5
	BRA	#.L189
.L251:
	MOVX.W	#-23232, &FCTL1
	MOV.W	@R6+, @R14
	ADDA	#2, R14
	ADD.W	#-2, R15
	BRA	#.L200
.L247:
	MOVX.W	#-23232, &FCTL1
	MOV.W	@R6+, @R14
	ADDA	#2, R14
	ADD.W	#-2, R15
	BRA	#.L207
.L209:
	MOV.B	#1, R12
	BRA	#.L210
.L191:
	MOV.B	#1, R12
	BRA	#.L192
.L249:
	CMP.W	#0, R13 { JNE	.L234
	CMP.W	8(R1), R12 { JHS	.L234
	BRA	#.L217
	.size	load_elf_segment, .-load_elf_segment
	.balign 2
	.global	secureUpdate
	.type	secureUpdate, @function
secureUpdate:
; start of function
; attributes: 
; framesize_regs:     20
; framesize_locals:   366
; framesize_outgoing: 0
; framesize:          386
; elim ap -> fp       24
; elim fp -> sp       366
; saved regs: R4 R5 R6 R9 R10
	; start of prologue
	PUSHM.A	#2, R10
	PUSHM.A	#3, R6
	SUBA	#366, R1
	; end of prologue
	MOVX.W	#23168, &WDTCTL
 ; 56 "core/src_compile/secureUpdate.c" 1
	dint { nop
 ; 0 "" 2
 ; 60 "core/src_compile/secureUpdate.c" 1
	INC.W R8
 ; 0 "" 2
	MOVX.W	#0, &rcvBufCount
	MOV.W	#512, R14
	MOV.B	#0, R13
	MOVA	#rcvBuf, R12
	CALLA	#memset
	BISX.B	#48, &PBSEL_H
	BISX.B	#1, &UCA1CTLW0_L
	BISX.B	#64, &UCA1CTLW0_L
	MOVX.B	#3, &UCA1BRW_L
	MOVX.B	#-42, &UCA1MCTL
	MOVX.B	#0, &UCA1CTLW0_H
	BICX.B	#1, &UCA1CTLW0_L
	BISX.B	#1, &UCA1ICTL_L
	BISX.B	#-128, &PBDIR_H
	ANDX.B	#127, &PBOUT_H
	BICX.B	#1, &PAOUT_L
	MOVX.W	&elfAddress, R10
	MOVX.W	&elfAddress+2, R11
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R12
	MOVX.W	#-23296, &FCTL3
	MOVX.W	#-23292, &FCTL1
	MOV.W	#0, @R12
.L253:
	BITX.W	#1, &FCTL3 { JNE	.L253
	MOVA	R1, R11
	ADDA	#42, R11
	MOVA	R11, @R1
	MOVA	R1, R6
	ADDA	#204, R6
	MOVA	R11, R14
	MOV.W	#65024, R10
	SUBA	R11, R10
.L254:
	MOVA	R14, R12
	ADDA	R10, R12
	MOV.W	@R12, @R14
	ADDA	#2, R14
	CMPA	R6, R14 { JNE	.L254
	MOVX.W	#-23296, &FCTL3
	MOVX.W	#-23294, &FCTL1
	MOV.W	#0, &65024
.L255:
	MOVX.W	&FCTL3, R11
	AND.B	#1, R11
	MOV.W	R11, 38(R1)
	BITX.W	#1, &FCTL3 { JNE	.L255
	MOVX.W	#-23296, &FCTL3
	MOVX.W	#-23232, &FCTL1
	MOVA	#INTERRUPT_ISR, R12
	MOV.W	R12, &65500
	MOV.W	#-15360, &65534
	MOVA	R1, R14
	ADDA	#42, R14
.L256:
	MOVA	R10, R12
	ADDA	R14, R12
	MOV.W	@R14+, @R12
	CMPA	R14, R6 { JNE	.L256
 ; 152 "core/src_compile/secureUpdate.c" 1
	nop { eint { nop
 ; 0 "" 2
	BISX.B	#-128, &PBOUT_H
	MOV.W	38(R1), R5
	MOV.W	#-512, 18(R1)
	MOV.W	#0, 4(R1)
	MOV.W	#0, 6(R1)
	MOVX	&appBottomText, R10
	MOVA	R10, 30(R1)
	MOVA	@R1, R11
	MOVX	R11, 28(R1)
	MOVA	#oldISR+128, R4
	MOVX.W	&appTopText, R10
	MOV.W	#0,R11
	MOV.W	R10, 8(R1)
	MOV.W	R11, 10(R1)
	MOVX.W	&elfAddress, R11
	ADD	#1, R11 ; cy
	MOV.W	R11, 34(R1)
	MOVX.W	&elfAddress+2, R12
	ADDC	#0, R12
	MOV.W	R12, 36(R1)
.L257:
	MOVX.W	&rcvBufCount, R12
	CMP.W	#2, R12 { JEQ	.L320
.L287:
	MOV.W	#0, 12(R1)
.L258:
	MOV.W	R5,R10 { MOV.W	#0,R11
	MOV.W	R10, 14(R1)
	MOV.W	R11, 16(R1)
.L260:
	MOVX.W	&rcvBufCount, R12
	CMP.W	#512, R12 { JEQ	.L262
.L322:
	MOVX.W	&rcvBufCount, R12
	MOV.W	#0,R13
	ADDX	4(R1), R12 ; cy
	ADDCX	6(R1), R13
	CMP.W	R5, R12 { JEQ	.L321
.L263:
	CMP.W	#0, 12(R1) { JEQ	.L257
	MOV.W	6(R1), R12
	CMP.W	16(R1), R12 { JLO	.L260
	CMP.W	#0, R12 { JNE	.L288
	MOV.W	4(R1), R12
	CMP.W	14(R1), R12 { JLO	.L260
.L288:
	ANDX.B	#127, &PBOUT_H
	MOV.W	#0, 40(R1)
	BICX.B	#1, &UCA1ICTL_L
 ; 208 "core/src_compile/secureUpdate.c" 1
	dint { nop
 ; 0 "" 2
	MOVX.W	#-23296, &FCTL3
	MOVX.W	#-23292, &FCTL1
	MOVA	30(R1), R11
	MOV.W	#0, @R11
.L274:
	MOVX.W	&FCTL3, R12
	AND.B	#1, R12
	BITX.W	#1, &FCTL3 { JNE	.L274
	MOVX.W	&appBottomROdata, R10
	MOVX.W	&appBottomROdata+2, R11
	PUSH.W	R11 { PUSH.W	R10 { POPM.A	#1, R14
	MOVX.W	#-23296, &FCTL3
	MOVX.W	#-23292, &FCTL1
	MOV.W	R12, @R14
.L275:
	MOVX.W	&FCTL3, R12
	AND.B	#1, R12
	BITX.W	#1, &FCTL3 { JNE	.L275
	MOVX.W	#-23296, &FCTL3
	MOVX.W	#-23294, &FCTL1
	MOV.W	18(R1), R14
	MOV.W	R12, @R14
.L276:
	BITX.W	#1, &FCTL3 { JNE	.L276
	MOVX.W	#-23296, &FCTL3
	MOVX.W	#-23168, &FCTL1
	MOVA	R1, R14
	ADDA	#42, R14
	MOV.W	18(R1), R13
	SUB.W	28(R1), R13
.L277:
	MOVX	R14, R12
	ADD.W	R13, R12
	MOV.W	R12, R12
	MOV.W	@R14+, @R12
	CMPA	R6, R14 { JNE	.L277
	MOVA	#oldISR, R14
	MOVX	R14, R12
	MOV.W	#-128, R13 { SUB.W	R12, R13
.L278:
	MOVX	R14, R12
	ADD.W	R13, R12
	MOV.W	R12, R12
	MOV.W	@R14+, @R12
	MOV.W	@R14+, 2(R12)
	CMPA	R14, R4 { JNE	.L278
	MOVX.W	&elfAddress, R11
	MOVX.W	&elfAddress+2, R12
	PUSH.W	R12 { PUSH.W	R11 { POPM.A	#1, R14
	MOV.B	@R14, R12
	CMP.B	#0, @R14 { JEQ	.L280
	MOV.W	34(R1), R13
	MOV.W	36(R1), R14
	PUSH.W	R14 { PUSH.W	R13 { POPM.A	#1, R10
	ADD.B	#-1, R12
	MOV.B	R12, R12
	MOVA	R12, R14
	RLAM.A	#3, R14
	ADDA	R14, R12
	MOVA	R10, R14
	ADDA	#9, R14
	MOVA	R12, R9
	ADDA	R14, R9
.L282:
	CMP.B	#1, 6(R10) { JEQ	.L281
.L284:
	ADDA	#9, R10
	CMPA	R10, R9 { JNE	.L282
.L280:
	MOV.W	40(R1), R12
	CALLA	#launchVerification
	MOV.W	#-128, 18(R1)
.L323:
	MOVX.W	&rcvBufCount, R12
	CMP.W	#512, R12 { JNE	.L322
.L262:
	MOVX.W	&rcvBufCount, R10
	MOV.W	4(R1), R11
	ADDX	&elfAddress, R11 ; cy
	MOV.W	R11, 20(R1)
	MOV.W	6(R1), R12
	ADDCX	&elfAddress+2, R12
	MOV.W	R12, 22(R1)
	MOV.W	20(R1), R11
	MOV.W	22(R1), R12
	PUSH.W	R12 { PUSH.W	R11 { POPM.A	#1, R9
	MOVX.W	#-23296, &FCTL3
	AND.B	#3, R11
	MOV.W	R11, 24(R1)
	MOV.W	#0, 26(R1)
	MOV.W	24(R1), R13
	MOV.W	26(R1), R14
	PUSH.W	R14 { PUSH.W	R13 { POPM.A	#1, R12
	CMPA	#0, R12 { JEQ	.L265
	MOVX.W	#-23232, &FCTL1
	MOVX.B	&rcvBuf+1, R12
	RPT	#8 { RLAX.W	R12
	MOVA	#rcvBuf, R14
	MOV.B	@R14, R15
	BIS.W	R12, R15
	MOV.W	R15, @R9
	ADDA	#2, R9
	ADD.W	#-2, R10
	MOVA	#rcvBuf+2, R11
.L266:
	MOV.W	R10, R15
	RRUM.W	#2, R15
	MOVA	R11, R14
	MOVA	R9, R12
	MOV.W	38(R1), R13
.L267:
	MOV.W	@R14+, @R12
	MOV.W	@R14+, 2(R12)
	ADDA	#4, R12
	ADD.W	#1, R13
	CMP.W	R15, R13 { JLO	.L267
	CMP.W	#0, R15 { JEQ	.L268
	MOV.W	R15, R12
.L269:
	BIT.W	#3, R10 { JEQ	.L270
	MOVX.W	#-23232, &FCTL1
	ADD.W	R12, R12
	MOV.W	R12, R12
	ADDA	R12, R12
	MOVA	R11, R14
	ADDA	R12, R14
	ADDA	R9, R12
	MOV.W	@R14, @R12
.L270:
	MOVX.W	&rcvBufCount, R12
	MOV.W	#0,R13
	MOV.W	4(R1), R10
	MOV.W	6(R1), R11
	ADD	R12, R10 ; cy
	ADDC	R13, R11
	MOV.W	R10, 4(R1)
	MOV.W	R11, 6(R1)
	MOVX.W	#0, &rcvBufCount
	BISX.B	#1, &UCA1ICTL_L
	MOVX.B	#84, &UCA1TXBUF
.L271:
	BITX.B	#2, &UCA1ICTL_H { JNE	.L263
	BITX.B	#1, &UCA1STAT { JNE	.L271
	BRA	#.L263
.L281:
	MOV.B	3(R10), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	2(R10), R13
	BIS.W	R12, R13
	MOV.B	5(R10), R12
	RPT	#8 { RLAX.W	R12
	MOV.B	4(R10), R14
	BIS.W	R14, R12
	CMP.W	10(R1), R12 { JLO	.L289
	MOV.B	#0, R15
	CMP.W	R12, R15 { JNE	.L284
	CMP.W	8(R1), R13 { JHS	.L284
.L289:
	MOVA	R1, R15
	ADDA	#40, R15
	MOVA	R10, R14
	MOVX.W	&elfAddress, R12
	MOVX.W	&elfAddress+2, R13
	CALLA	#load_elf_segment
	CMP.B	#0, R12 { JNE	.L284
 ; 259 "core/src_compile/secureUpdate.c" 1
	
	BRA #secureUpdate
 ; 0 "" 2
	MOV.W	40(R1), R12
	CALLA	#launchVerification
	MOV.W	#-128, 18(R1)
	BRA	#.L323
.L321:
	CMP.W	16(R1), R13 { JNE	.L263
	CMP.W	#0, 12(R1) { JNE	.L262
	MOVX.W	&rcvBufCount, R12
	CMP.W	#2, R12 { JNE	.L287
.L320:
	MOVA	#rcvBuf, R13
	MOV.B	@R13, R11
	MOVX.B	&rcvBuf+1, R12
	RPT	#8 { RLAX.W	R11
	MOV.W	R11, R5
	BIS.W	R12, R5
	MOVX.W	#0, &rcvBufCount
	MOVX.B	#84, &UCA1TXBUF
.L261:
	BITX.B	#2, &UCA1ICTL_H { JNE	.L318
	BITX.B	#1, &UCA1STAT { JNE	.L261
.L318:
	MOV.W	#1, 12(R1)
	BRA	#.L258
.L268:
	MOV.B	#1, R12
	BRA	#.L269
.L265:
	MOVX.W	#-23168, &FCTL1
	MOVA	#rcvBuf, R11
	BRA	#.L266
	.size	secureUpdate, .-secureUpdate
	.global	rcvBufCount
	.section .bss
	.balign 2
	.type	rcvBufCount, @object
	.size	rcvBufCount, 2
rcvBufCount:
	.zero	2
	.global	rcvBuf
	.type	rcvBuf, @object
	.size	rcvBuf, 512
rcvBuf:
	.zero	512
	.global	oldISR
	.section	.tcm:rodata,"a"
	.balign 2
	.type	oldISR, @object
	.size	oldISR, 128
oldISR:
	.long	-133629952
	.long	-132581360
	.long	-131532768
	.long	-130484176
	.long	-129435584
	.long	-128386992
	.long	-127338400
	.long	-126289808
	.long	-125241216
	.long	-124192624
	.long	-123144032
	.long	-122095440
	.long	-121046848
	.long	-119998256
	.long	-118949664
	.long	-117901072
	.long	-116852480
	.long	-115803888
	.long	-114755296
	.long	-113706704
	.long	-112658112
	.long	-111609520
	.long	-110560928
	.long	-109512336
	.long	-108463744
	.long	-107415152
	.long	-106366560
	.long	-105317968
	.long	-104269376
	.long	-103220784
	.long	-102172192
	.long	-1006568976
	.global	dataLengthBytes
	.type	dataLengthBytes, @object
	.size	dataLengthBytes, 1
dataLengthBytes:
	.byte	2
	.global	update_cnt
	.section .bss
	.type	update_cnt, @object
	.size	update_cnt, 1
update_cnt:
	.zero	1
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.2.0.50) 9.2.0"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 2
