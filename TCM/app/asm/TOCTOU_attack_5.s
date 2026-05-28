	.file	"TOCTOU_attack_5.c"
.text
	.balign 2
	.global	initUART
	.type	initUART, @function
initUART:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
	
	MOVX.W	#23168, &WDTCTL
 
	dint 
	nop
 
	BISX.B	#48, &PBSEL_H
	BISX.B	#1, &UCA1CTLW0_L
	BISX.B	#64, &UCA1CTLW0_L
	MOVX.B	#3, &UCA1BRW_L
	MOVX.B	#-42, &UCA1MCTL
	MOVX.B	#0, &UCA1CTLW0_H
	BICX.B	#1, &UCA1CTLW0_L
	BISX.B	#1, &UCA1ICTL_L
 
	nop 
	bis.w #8, SR 
	nop
 
	


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

	.size	initUART, .-initUART
	.balign 2
	.global	cada_exit
	.type	cada_exit, @function
cada_exit:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
	
	MOVX.W	#23168, &WDTCTL
 
	dint 
	nop
 
	BISX.B	#48, &PBSEL_H
	BISX.B	#1, &UCA1CTLW0_L
	BISX.B	#64, &UCA1CTLW0_L
	MOVX.B	#3, &UCA1BRW_L
	MOVX.B	#-42, &UCA1MCTL
	MOVX.B	#0, &UCA1CTLW0_H
	BICX.B	#1, &UCA1CTLW0_L
	BISX.B	#1, &UCA1ICTL_L
 
	nop 
	bis.w #8, SR 
	nop
 
	MOVX.B	#10, &UCA1TXBUF
.L4:
	BITX.B	#1, &UCA1STAT 
	JNE	.L4
	MOVX.B	#13, &UCA1TXBUF
.L5:
	BITX.B	#1, &UCA1STAT 
	JNE	.L5
	


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

	.size	cada_exit, .-cada_exit
	.balign 2
	.global	OKrow
	.type	OKrow, @function
OKrow:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
		PUSHX.A R10

	
	MOV.W	R13, R10
	MOV.B	4(R12), R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R10, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R10, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R14, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R10 
	MOV.W &0x04CC, R11 
	POP.W sr
	CMP.W	#0, R14 
	JEQ	.L11
	MOVA	@R12, R11
	RLAM.A #4, R10 
	RRAM.A #4, R10
	MOVA	R11, R12
	ADDA	R10, R12
	ADDA	#1, R11
	ADDA	R10, R11
	ADD.W	#-1, R14
	MOV.W	R14, R10
	ADDA	R11, R10
	BRA	#.L10
.L14:
	CMPA	R10, R12 
	JEQ	.L11
.L10:
	MOV.B	@R12+, R13
	CMP.W	R15, R13 
	JNE	.L14
	MOV.B	#0, R12
	
	POPM.A	#1, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L11:
	MOV.B	#1, R12
	
	POPM.A	#1, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

	.size	OKrow, .-OKrow
	.balign 2
	.global	OKcol
	.type	OKcol, @function
OKcol:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
		PUSHX.A R10
	PUSHX.A R9

	
	MOVA	R12, R10
	MOV.W	R14, R12
	MOV.B	4(R10), R13
	CMP.B	#0, 4(R10) 
	JEQ	.L19
	MOVA	@R10, R14
	CMP.W	#1, R13 
	JNE	.L22
	RLAM.A #4, R12 
	RRAM.A #4, R12
	ADDA	R14, R12
	MOV.B	@R12, R12
	XOR.W	R12, R15
	MOV.W	#0, R12 
	SUB.W	R15, R12
	BIS.W	R12, R15
	MOV.W	R15, R12
	RPT	#15 
	RRUX.W	R12
.L16:
	
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L22:
	MOV.B	R13, R10
	RLAM.A #4, R12 
	RRAM.A #4, R12
	ADDA	R14, R12
	MOV.B	#0, R14
	BRA	#.L18
.L23:
	ADD.W	#1, R14
	ADDA	R10, R12
	CMP.W	R13, R14 
	JEQ	.L19
.L18:
	MOV.B	@R12, R9
	CMP.W	R9, R15 
	JNE	.L23
	MOV.B	#0, R12
	BRA	#.L16
.L19:
	MOV.B	#1, R12
	
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

	.size	OKcol, .-OKcol
	.global	__mspabi_remi
	.balign 2
	.global	OKbox
	.type	OKbox, @function
OKbox:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
		PUSHX.A R10
	PUSHX.A R9

		PUSHX.A R7

	SUBA	#24, R1
	
	MOVA	R12, R11
	MOV.W	R13, R7


; Old Instruction: MOV.W	R14, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R15, R9
	MOV.B	5(R12), R10
	MOVA	#__mspabi_remi, R14
	MOV.W	R10, R13
	MOV.W	R7, R12
	MOVA	R11, 4(R1)
	MOVA	R14, 8(R1)


; Old Instruction: CALLA	R14

	MOV SR, R4
	DINT
	NOP
	MOVX.A R14, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	SUB.W	R12, R7
	MOV.W	R10, R13
	MOV.W	12(R1), R12
	MOVA	8(R1), R14


; Old Instruction: CALLA	R14

	MOV SR, R4
	DINT
	NOP
	MOVX.A R14, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.W	12(R1), R15
	SUB.W	R12, R15
	MOV.W	R10, R12
	ADD.W	R7, R12


; Old Instruction: MOV.W	R12, 14(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #14, R6
	CALL #write_mov_fun
;End safe sequence

	MOVA	4(R1), R11
	CMP.W	R12, R7 
	JGE	.L32
	MOV.W	R10, R14
	ADD.W	R15, R14


; Old Instruction: MOV.W	R14, 16(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV R1, R6
	ADDA #16, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R15, R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	MOVA	R12, R13
	MOV.W	R10, R14
	ADD.W	#-1, R14
	MOVX.A	R14, 20(R1)


; Old Instruction: MOV.W	R15, 18(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV R1, R6
	ADDA #18, R6
	CALL #write_mov_fun
;End safe sequence

.L26:
	CMP.W	16(R1), 18(R1) 
	JGE	.L29
	MOV.B	4(R11), R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R14, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R7, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R7, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R14 
	MOV.W &0x04CC, R15 
	POP.W sr


; Old Instruction: MOV.W	R14, @R1

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV R1, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W	R15, 2(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV R1, R6
	ADDA #2, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R14, R15
	RLAM.A #4, R15 
	RRAM.A #4, R15
	MOVA	R15, R10
	MOVA	R13, R12
	ADDA	R15, R12
	ADDX.A	@R11, R12
	MOVA	@R11, R14
	ADDA	#1, R14
	ADDA	R13, R14
	ADDX.A	20(R1), R14
	ADDA	R15, R14
	BRA	#.L27
.L34:
	CMPA	R14, R12 
	JEQ	.L29
.L27:
	MOV.B	@R12+, R15
	CMP.W	R9, R15 
	JNE	.L34
	MOV.B	#0, R12
	
	ADDA	#24, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L29:
	ADD.W	#1, R7
	CMP.W	14(R1), R7 
	JNE	.L26
.L32:
	MOV.B	#1, R12
	
	ADDA	#24, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

	.size	OKbox, .-OKbox
	.balign 2
	.global	OK
	.type	OK, @function
OK:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
		PUSHX.A R10
	PUSHX.A R9

		PUSHX.A R7

	SUBA	#30, R1
	
	MOVA	R12, R11
	MOV.W	R13, R7


; Old Instruction: MOV.W	R14, 16(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV R1, R6
	ADDA #16, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R15, R9
	MOV.B	4(R12), R15
	MOV.W	R13, R12


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R12, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R15, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R12 
	MOV.W &0x04CC, R13 
	POP.W sr


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W	R13, 14(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R13, R5
	MOV R1, R6
	ADDA #14, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R12, R14
	CMP.W	#0, R15 
	JEQ	.L36
	MOVX.A	@R11, 12(R1)
	RLAM.A #4, R14 
	RRAM.A #4, R14
	MOVA	12(R1), R12
	ADDA	R14, R12
	MOVA	12(R1), R10
	ADDA	#1, R10
	ADDA	R14, R10
	MOV.W	R15, R14
	ADD.W	#-1, R14
	MOV.W	R14, R14
	ADDA	R10, R14
	BRA	#.L38
.L59:
	CMPA	R14, R12 
	JEQ	.L58
.L38:
	MOV.B	@R12+, R13
	CMP.W	R13, R9 
	JNE	.L59
.L48:
	MOV.B	#0, R12
.L57:
	
	ADDA	#30, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L58:
	CMP.W	#1, R15 
	JNE	.L60
	MOV.W	16(R1), R10
	RLAM.A #4, R10 
	RRAM.A #4, R10
	MOVA	R10, R12
	ADDX.A	12(R1), R12
	MOV.B	@R12, R12
	CMP.W	R12, R9 
	JEQ	.L48
.L36:
	MOV.B	5(R11), R10
	MOVA	#__mspabi_remi, R14
	MOV.W	R10, R13
	MOV.W	R7, R12
	MOVA	R11, @R1
	MOVA	R14, 8(R1)
	MOVA	R15, 4(R1)


; Old Instruction: CALLA	R14

	MOV SR, R4
	DINT
	NOP
	MOVX.A R14, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	SUB.W	R12, R7
	MOV.W	R10, R13
	MOV.W	16(R1), R12
	MOVA	8(R1), R14


; Old Instruction: CALLA	R14

	MOV SR, R4
	DINT
	NOP
	MOVX.A R14, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.W	16(R1), R13
	SUB.W	R12, R13


; Old Instruction: MOV.W	R13, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R13, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R10, R12
	ADD.W	R7, R12


; Old Instruction: MOV.W	R12, 20(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #20, R6
	CALL #write_mov_fun
;End safe sequence

	MOVA	@R1, R11
	MOVA	4(R1), R15
	CMP.W	R12, R7 
	JGE	.L50
	ADD.W	R10, R13


; Old Instruction: MOV.W	R13, 22(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R13, R5
	MOV R1, R6
	ADDA #22, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R7, R12


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R12, &0x04C0 

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV #0x04C0, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R15, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R12 
	MOV.W &0x04CC, R13 
	POP.W sr
	MOV.W	R12, R13
	MOV.W	12(R1), R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	MOVA	R12, 16(R1)
	ADD.W	#-1, R10
	MOVX.A	R10, 24(R1)


; Old Instruction: MOV.W	R15, 28(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV R1, R6
	ADDA #28, R6
	CALL #write_mov_fun
;End safe sequence

.L44:
	CMP.W	22(R1), 12(R1) 
	JGE	.L43
	MOVA	@R11, R14
	MOV.W	R13, R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	MOVA	R12, R10
	MOVA	16(R1), R12
	ADDA	R10, R12
	ADDA	R14, R12
	ADDA	#1, R14
	ADDX.A	16(R1), R14
	ADDX.A	24(R1), R14
	ADDA	R10, R14
	BRA	#.L41
.L61:
	CMPA	R12, R14 
	JEQ	.L43
.L41:
	MOV.B	@R12+, R15
	CMP.W	R15, R9 
	JNE	.L61
	BRA	#.L48
.L43:
	ADD.W	#1, R7
	ADD.W	28(R1), R13
	CMP.W	20(R1), R7 
	JNE	.L44
.L50:
	MOV.B	#1, R12
	BRA	#.L57
.L60:
	MOV.B	R15, R14
	MOV.W	16(R1), R10
	RLAM.A #4, R10 
	RRAM.A #4, R10
	MOVA	R10, R12
	ADDX.A	12(R1), R12
	MOV.B	#0, R13
	BRA	#.L40
.L62:
	ADD.W	#1, R13
	ADDA	R14, R12
	CMP.W	R13, R15 
	JEQ	.L36
.L40:
	MOV.B	@R12, R10
	CMP.W	R10, R9 
	JNE	.L62
	BRA	#.L48
	.size	OK, .-OK
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"%i %c"
.text
	.balign 2
	.global	print
	.type	print, @function
print:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
		PUSHX.A R10
	PUSHX.A R9

		PUSHX.A R7

	SUBA	#10, R1
	
	MOVA	R12, R10
	MOV.B	4(R12), R12
	MOV.W	#0, 8(R1)
	CMP.B	#0, 4(R10) 
	JEQ	.L63
.L64:
	MOV.W	R12, R9
	CMP.W	#0, R12 
	JEQ	.L63
	MOV.B	#0, R7
.L69:
	MOV.W	8(R1), R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R14, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R9, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R9, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R14 
	MOV.W &0x04CC, R15 
	POP.W sr
	MOV.W	R14, R12
	ADD.W	R7, R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	ADDX.A	@R10, R12
	MOV.B	@R12, R13
	MOV.W	R9, R12
	ADD.W	#-1, R12
	CMP.W	R7, R12 
	JEQ	.L66
	MOV.W	#32, 6(R1)


; Old Instruction: MOV.W	R13, 4(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R13, R5
	MOV R1, R6
	ADDA #4, R6
	CALL #write_mov_fun
;End safe sequence

	MOVX.A	#.LC0, @R1


; Old Instruction: CALLA	#printf

	MOV SR, R4
	DINT
	NOP
	MOVX.A #printf, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	ADD.W	#1, R7
	MOV.B	4(R10), R9
	MOV.W	R9, R12
	CMP.W	R9, R7 
	JL	.L69
	ADD.W	#1, 8(R1)
	CMP.W	R9, 8(R1) 
	JL	.L64
.L63:
	
	ADDA	#10, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L66:
	MOV.W	#10, 6(R1)


; Old Instruction: MOV.W	R13, 4(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R13, R5
	MOV R1, R6
	ADDA #4, R6
	CALL #write_mov_fun
;End safe sequence

	MOVX.A	#.LC0, @R1


; Old Instruction: CALLA	#printf

	MOV SR, R4
	DINT
	NOP
	MOVX.A #printf, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.W	R9, R7
	MOV.B	4(R10), R9
	MOV.W	R9, R12
	CMP.W	R9, R7 
	JL	.L69
	ADD.W	#1, 8(R1)
	CMP.W	R9, 8(R1) 
	JL	.L64
	BRA	#.L63
	.size	print, .-print
	.balign 2
	.global	get_next_unknown
	.type	get_next_unknown, @function
get_next_unknown:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
		PUSHX.A R10
	PUSHX.A R9

		PUSHX.A R7

	SUBA	#8, R1
	
	MOVA	R13, @R1
	MOVA	R14, 4(R1)
	MOV.B	4(R12), R15
	CMP.B	#0, 4(R12) 
	JEQ	.L78
	MOV.B	R15, R7
	MOVA	@R12, R9
	MOV.B	#0, R11
	MOV.W	R11, R10
.L77:
	MOVA	R9, R14
	MOV.W	R10, R13
	BRA	#.L76
.L79:
	MOV.W	R12, R13
.L76:
	MOV.B	@R14+, R12
	CMP.W	#0, R12 
	JEQ	.L81
	MOV.W	R13, R12
	ADD.W	#1, R12
	CMP.W	R12, R15 
	JNE	.L79
	MOV.W	R11, R12
	ADD.W	#1, R12
	ADDA	R7, R9
	CMP.W	R13, R11 
	JEQ	.L82
	MOV.W	R12, R11
	BRA	#.L77
.L81:
	MOVA	@R1, R12


; Old Instruction: MOV.W	R11, @R12

	MOV SR, R4
	DINT
	NOP
	MOV R11, R5
	MOV R12, R6
	CALL #write_mov_fun
;End safe sequence

	MOVA	4(R1), R12


; Old Instruction: MOV.W	R13, @R12

	MOV SR, R4
	DINT
	NOP
	MOV R13, R5
	MOV R12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.B	#1, R12
.L74:
	
	ADDA	#8, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L78:
	MOV.W	R15, R12
	BRA	#.L74
.L82:
	MOV.B	#0, R12
	BRA	#.L74
	.size	get_next_unknown, .-get_next_unknown
	.global	__mspabi_remu
	.balign 2
	.global	solve
	.type	solve, @function
solve:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
		PUSHX.A R10
	PUSHX.A R9

		PUSHX.A R7

	SUBA	#32, R1
	
	MOVA	R12, 8(R1)
	MOV.B	4(R12), R7
	CMP.B	#0, 4(R12) 
	JEQ	.L84
	MOVX.A	@R12, 4(R1)
	MOV.B	R7, R10
	MOVA	4(R1), R14
	MOV.W	#0, 14(R1)
	MOV.W	14(R1), R15
.L87:
	MOVA	R14, R12
	MOV.B	#0, R9
.L86:
	MOV.B	@R12+, R13
	CMP.W	#0, R13 
	JEQ	.L101
	ADD.W	#1, R9
	CMP.W	R7, R9 
	JNE	.L86
	ADD.W	#1, R15
	ADDA	R10, R14
	CMP.W	R7, R15 
	JNE	.L87
.L84:
	MOV.B	#1, R12
	
	ADDA	#32, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L101:


; Old Instruction: MOV.W	R15, 14(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV R1, R6
	ADDA #14, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.B	#1, R11
	MOV.W	R9, R10
	RLAM.A #4, R10 
	RRAM.A #4, R10
	MOVA	R10, 28(R1)


; Old Instruction: MOV.W	R9, 18(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R9, R5
	MOV R1, R6
	ADDA #18, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R11, R9
	ADDX	#1, &counter.4275 


; Old Instruction: ADDCX	#0, &counter.4275+2

	MOV SR, R4
	DINT
	NOP
	MOVX #0, R5
	MOVX #counter.4275+2, R6
	CALL #write_addcx_fun
;End safe sequence

	MOV.W	14(R1), R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R14, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R7, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R7, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R14 
	MOV.W &0x04CC, R15 
	POP.W sr


; Old Instruction: MOV.W	R14, 16(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV R1, R6
	ADDA #16, R6
	CALL #write_mov_fun
;End safe sequence

	CMP.W	#0, R7 
	JEQ	.L88
.L122:
	MOV.W	R14, R15
	RLAM.A #4, R15 
	RRAM.A #4, R15
	MOVA	4(R1), R12
	ADDA	R15, R12
	MOVA	4(R1), R10
	ADDA	#1, R10
	ADDA	R15, R10
	MOV.W	R7, R14
	ADD.W	#-1, R14
	MOV.W	R14, R14
	ADDA	R10, R14
	BRA	#.L90
.L121:
	CMPA	R12, R14 
	JEQ	.L120
.L90:
	MOV.B	@R12+, R13
	CMP.W	R13, R9 
	JNE	.L121
.L89:
	MOV.B	#13, R12


; Old Instruction: CALLA	#putchar

	MOV SR, R4
	DINT
	NOP
	MOVX.A #putchar, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.B	R9, R12
	ADD.B	#1, R12
	MOV.B	R12, R9
	MOVA	8(R1), R11
	MOV.B	4(R11), R7
	CMP.B	R12, R7 
	JLO	.L102
.L124:
	MOVX.A	@R11, 4(R1)
	ADDX	#1, &counter.4275 


; Old Instruction: ADDCX	#0, &counter.4275+2

	MOV SR, R4
	DINT
	NOP
	MOVX #0, R5
	MOVX #counter.4275+2, R6
	CALL #write_addcx_fun
;End safe sequence

	MOV.W	14(R1), R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R14, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R7, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R7, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R14 
	MOV.W &0x04CC, R15 
	POP.W sr


; Old Instruction: MOV.W	R14, 16(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV R1, R6
	ADDA #16, R6
	CALL #write_mov_fun
;End safe sequence

	CMP.W	#0, R7 
	JNE	.L122
.L88:
	MOVA	8(R1), R14
	MOV.B	5(R14), R10
	MOV.W	R10, R13
	MOV.W	14(R1), R12


; Old Instruction: CALLA	#__mspabi_remi

	MOV SR, R4
	DINT
	NOP
	MOVX.A #__mspabi_remi, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.W	14(R1), R15
	SUB.W	R12, R15


; Old Instruction: MOV.W	R15, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	R10, R13
	MOV.W	18(R1), R12


; Old Instruction: CALLA	#__mspabi_remi

	MOV SR, R4
	DINT
	NOP
	MOVX.A #__mspabi_remi, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.W	18(R1), R11
	SUB.W	R12, R11
	MOV.W	12(R1), R14
	ADD.W	R10, R14


; Old Instruction: MOV.W	R14, 24(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV R1, R6
	ADDA #24, R6
	CALL #write_mov_fun
;End safe sequence

	CMP.W	R14, 12(R1) 
	JGE	.L94
	MOV.W	R10, R15
	ADD.W	R11, R15


; Old Instruction: MOV.W	R15, 26(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV R1, R6
	ADDA #26, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	12(R1), R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R14, &0x04C0 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C0, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R7, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R7, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R14 
	MOV.W &0x04CC, R15 
	POP.W sr
	MOV.W	R14, R15
	MOV.W	R11, R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	MOVA	R12, 20(R1)
	ADD.W	#-1, R10
	MOV.W	R10, R12
	MOVA	20(R1), R14
	ADDA	#1, R14
	ADDA	R14, R12
	MOVA	4(R1), R10
	ADDA	R12, R10
.L100:
	CMP.W	26(R1), R11 
	JGE	.L96
	MOV.W	R15, R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	MOVA	R12, R14
	MOVA	20(R1), R12
	ADDA	R14, R12
	ADDX.A	4(R1), R12
	ADDA	R10, R14
	BRA	#.L93
.L123:
	CMPA	R12, R14 
	JEQ	.L96
.L93:
	MOV.B	@R12+, R13
	CMP.W	R13, R9 
	JNE	.L123
	BRA	#.L89
.L96:
	ADD.W	#1, 12(R1)
	ADD.W	R7, R15
	CMP.W	24(R1), 12(R1) 
	JNE	.L100
.L94:
	MOV.W	16(R1), R12
	ADD.W	18(R1), R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	ADDX.A	4(R1), R12
	MOV.B	R9, @R12
	MOVA	#prefix.4278, R10
	MOVA	#strlen, R14
	MOVA	R10, R12
	MOVA	R14, @R1


; Old Instruction: CALLA	R14

	MOV SR, R4
	DINT
	NOP
	MOVX.A R14, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	ADDA	R10, R12
	MOV.B	#32, @R12
	MOV.B	#32, 1(R12)
	MOV.B	#0, 2(R12)
	MOVA	8(R1), R12


; Old Instruction: CALLA	#solve

	MOV SR, R4
	DINT
	NOP
	MOVX.A #solve, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.B	R12, R7
	MOVA	@R1, R14
	CMP.B	#0, R12 
	JNE	.L84
	MOVA	R10, R12


; Old Instruction: CALLA	R14

	MOV SR, R4
	DINT
	NOP
	MOVX.A R14, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	ADDA	R10, R12
	MOV.B	R7, -2(R12)
	MOVA	8(R1), R14
	MOV.B	4(R14), R10
	MOV.W	14(R1), R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R10, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R10, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R14, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R10 
	MOV.W &0x04CC, R11 
	POP.W sr
	MOV.W	R10, R12
	ADD.W	18(R1), R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	MOVA	8(R1), R10
	ADDX.A	@R10, R12
	MOV.B	R7, @R12
	MOV.B	R9, R12
	ADD.B	#1, R12
	MOV.B	R12, R9
	MOVA	8(R1), R11
	MOV.B	4(R11), R7
	CMP.B	R12, R7 
	JHS	.L124
.L102:
	MOV.B	#0, R12
	
	ADDA	#32, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L120:
	CMP.W	#1, R7 
	JNE	.L125
	MOVA	4(R1), R12
	ADDX.A	28(R1), R12
	MOV.B	@R12, R12
	CMP.W	R12, R9 
	JNE	.L88
	BRA	#.L89
.L125:
	MOV.B	R7, R14
	MOVA	4(R1), R12
	ADDX.A	28(R1), R12
	MOV.B	#0, R13
	BRA	#.L92
.L126:
	ADD.W	#1, R13
	ADDA	R14, R12
	CMP.W	R13, R7 
	JEQ	.L88
.L92:
	MOV.B	@R12, R10
	CMP.W	R10, R9 
	JNE	.L126
	BRA	#.L89
	.size	solve, .-solve
	.section	.rodata
.LC1:
	.string	"\003"
	.string	"\006\005"
	.string	"\b\004"
	.string	""
	.string	"\005\002"
	.string	""
	.string	""
	.string	""
	.string	""
	.string	""
	.string	""
	.string	""
	.string	"\b\007"
	.string	""
	.string	""
	.string	""
	.string	"\003\001"
	.string	""
	.string	"\003"
	.string	"\001"
	.string	""
	.string	"\b"
	.string	"\t"
	.string	""
	.string	"\b\006\003"
	.string	""
	.string	"\005"
	.string	"\005"
	.string	""
	.string	"\t"
	.string	"\006"
	.string	""
	.string	"\001\003"
	.string	""
	.string	""
	.string	""
	.string	"\002\005"
	.string	""
	.string	""
	.string	""
	.string	""
	.string	""
	.string	""
	.string	""
	.string	"\007\004"
	.string	""
	.string	"\005\002"
	.string	"\006\003"
	.string	""
	.section	.rodata.str1.1
.LC2:
	.string	"\003\001\006\005\007\b\004\t\002\005\002\t\001\003\004\007\006\b\004\b\007\006\002\t\005\003\001\002\006\003\004\001\005\t\b\007\t\007\004\b\006\003\001\002\005\b\005\001\007\t\002\006\004\003\001\003\b\t\004\007\002\005\006\006\t\002\003\005\001\b\007\004\007\004\005\002\b\006\003\001\t"
.text
	.balign 2
	.global	test
	.type	test, @function
test:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
		PUSHX.A R10
	PUSHX.A R9

		PUSHX.A R7

	SUBA	#182, R1
	
	MOVA	R1, R10
	ADDA	#20, R10
	MOV.B	#81, R14
	MOVA	#.LC1, R13
	MOVA	R10, R12


; Old Instruction: CALLA	#memcpy

	MOV SR, R4
	DINT
	NOP
	MOVX.A #memcpy, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.W	#777, 18(R1)
	MOVA	R10, 14(R1)
	MOV.W	#0, 12(R1)
	MOV.W	12(R1), R12
.L128:
	CMP.B	#0, @R10 
	JEQ	.L141
	CMP.B	#0, 1(R10) 
	JEQ	.L142
	CMP.B	#0, 2(R10) 
	JEQ	.L143
	CMP.B	#0, 3(R10) 
	JEQ	.L144
	CMP.B	#0, 4(R10) 
	JEQ	.L145
	CMP.B	#0, 5(R10) 
	JEQ	.L146
	CMP.B	#0, 6(R10) 
	JEQ	.L147
	CMP.B	#0, 7(R10) 
	JEQ	.L152
	CMP.B	#0, 8(R10) 
	JEQ	.L140
	ADD.W	#1, R12
	ADDA	#9, R10
	CMP.W	#9, R12 
	JNE	.L128


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOVA	R1, R10
	ADDA	#101, R10
	MOV.B	#81, R14
	MOVA	#.LC2, R13
	MOVA	R10, R12


; Old Instruction: CALLA	#memcpy

	MOV SR, R4
	DINT
	NOP
	MOVX.A #memcpy, R6
	CALLA #safe_calla_fun
;End safe sequence

	; NOP slide!
	NOP
	NOP
	; End NOP slide
	.L134:
	MOV.W	12(R1), R15
	RLAM.A #4, R15 
	RRAM.A #4, R15
	MOVA	R15, 8(R1)
	MOVA	14(R1), R7
	MOVA	R10, 4(R1)
	MOVA	R7, R14
	ADDA	#1, R14
	MOV.W	12(R1), R12
	ADD.W	#-1, R12
	MOV.W	R12, R12
	MOVA	R14, R11
	ADDA	R12, R11
	MOV.B	#0, R15
	MOV.B	#1, R9
.L139:
	MOVA	4(R1), R10
	MOVA	R7, R14
.L138:
	MOV.B	@R14+, R12
	XOR.B	@R10+, R12
	ADD.W	#-1, R12
	RPT	#15 
	RRUX.W	R12


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R12, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R9, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R9, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R12 
	MOV.W &0x04CC, R13 
	POP.W sr
	MOV.W	R12, R9
	AND.B	#1, R9
	CMPA	R11, R14 
	JNE	.L138
	ADD.W	#1, R15
	ADDX.A	8(R1), R7
	ADDX.A	8(R1), 4(R1)
	ADDX.A	8(R1), R11
	CMP.W	12(R1), R15 
	JNE	.L139
.L151:
	MOV.B	R9, R12
	
	ADDA	#182, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L141:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#0, 4(R1)
	MOV.W	R12, R9
.L129:
	MOV.B	#9, R10
	MOV.B	#1, R7
	BRA	#.L137
.L155:
	MOV.W	R10, R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R14, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R9, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R9, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R14 
	MOV.W &0x04CC, R15 
	POP.W sr
	MOV.W	R14, R12
	ADD.W	4(R1), R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	ADDX.A	14(R1), R12
	MOV.B	R7, @R12
	MOVA	#strlen, R14
	MOVA	#prefix.4278, R12
	MOVA	R14, @R1


; Old Instruction: CALLA	R14

	MOV SR, R4
	DINT
	NOP
	MOVX.A R14, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	ADDA	#prefix.4278, R12
	MOV.B	#32, @R12
	MOV.B	#32, 1(R12)
	MOV.B	#0, 2(R12)
	MOVA	R1, R12
	ADDA	#14, R12


; Old Instruction: CALLA	#solve

	MOV SR, R4
	DINT
	NOP
	MOVX.A #solve, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.B	R12, R10
	AND	#0xff, R12
	MOVA	@R1, R14
	CMP.B	#0, R10 
	JNE	.L153
	MOVA	#prefix.4278, R12


; Old Instruction: CALLA	R14

	MOV SR, R4
	DINT
	NOP
	MOVX.A R14, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	ADDA	#prefix.4278, R12
	MOV.B	R10, -2(R12)
	MOV.B	18(R1), R14


; Old Instruction: PUSH.W sr 

	MOV SR, R4
	DINT
	NOP
	DECD SP
	MOV sr, R5
	MOV SP, R6
	CALL #write_mov_fun
;End safe sequence

	DINT 
	NOP 


; Old Instruction: MOV.W R14, &0x04C2 

	MOV SR, R4
	DINT
	NOP
	MOV R14, R5
	MOV #0x04C2, R6
	CALL #write_mov_fun
;End safe sequence



; Old Instruction: MOV.W R9, &0x04C8 

	MOV SR, R4
	DINT
	NOP
	MOV R9, R5
	MOV #0x04C8, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W &0x04CA, R14 
	MOV.W &0x04CC, R15 
	POP.W sr
	MOV.W	R14, R12
	ADD.W	4(R1), R12
	RLAM.A #4, R12 
	RRAM.A #4, R12
	ADDX.A	14(R1), R12
	MOV.B	R10, @R12
	MOV.B	R7, R12
	ADD.B	#1, R12
	MOV.B	R12, R7
	MOV.B	18(R1), R10
	CMP.B	R12, R10 
	JLO	.L154
.L137:
	ADDX	#1, &counter.4275 


; Old Instruction: ADDCX	#0, &counter.4275+2

	MOV SR, R4
	DINT
	NOP
	MOVX #0, R5
	MOVX #counter.4275+2, R6
	CALL #write_addcx_fun
;End safe sequence

	MOV.W	R7, R15
	MOV.W	4(R1), R14
	MOV.W	R9, R13
	MOVA	R1, R12
	ADDA	#14, R12


; Old Instruction: CALLA	#OK

	MOV SR, R4
	DINT
	NOP
	MOVX.A #OK, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	CMP.B	#0, R12 
	JNE	.L155
	MOV.B	#13, R12


; Old Instruction: CALLA	#putchar

	MOV SR, R4
	DINT
	NOP
	MOVX.A #putchar, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	MOV.B	R7, R12
	ADD.B	#1, R12
	MOV.B	R12, R7
	MOV.B	18(R1), R10
	CMP.B	R12, R10 
	JHS	.L137
.L154:
	MOV.B	#0, R9
	MOV.B	R9, R12
	
	ADDA	#182, R1
	POPM.A	#1, r7
	POPM.A	#2, r10


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L153:
	MOV.W	R12, R9
	MOV.B	18(R1), R15


; Old Instruction: MOV.W	R15, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R15, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOVA	R1, R10
	ADDA	#101, R10
	MOV.B	#81, R14
	MOVA	#.LC2, R13
	MOVA	R10, R12


; Old Instruction: CALLA	#memcpy

	MOV SR, R4
	DINT
	NOP
	MOVX.A #memcpy, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	CMP.W	#0, 12(R1) 
	JNE	.L134
	BRA	#.L151
.L142:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#1, 4(R1)
	MOV.W	R12, R9
	BRA	#.L129
.L143:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#2, 4(R1)
	MOV.W	R12, R9
	BRA	#.L129
.L144:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#3, 4(R1)
	MOV.W	R12, R9
	BRA	#.L129
.L145:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#4, 4(R1)
	MOV.W	R12, R9
	BRA	#.L129
.L146:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#5, 4(R1)
	MOV.W	R12, R9
	BRA	#.L129
.L147:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#6, 4(R1)
	MOV.W	R12, R9
	BRA	#.L129
.L152:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#7, 4(R1)
	MOV.W	R12, R9
	BRA	#.L129
.L140:


; Old Instruction: MOV.W	R12, 12(R1)

	MOV SR, R4
	DINT
	NOP
	MOV R12, R5
	MOV R1, R6
	ADDA #12, R6
	CALL #write_mov_fun
;End safe sequence

	MOV.W	#8, 4(R1)
	MOV.W	R12, R9
	BRA	#.L129
	.size	test, .-test
	.balign 2
	.global	main
	.type	main, @function
main:
	; NOP slide!
	NOP
	NOP
	; End NOP slide
	







	
	
	MOVX.W	#23168, &WDTCTL
	BISX.B	#1, &PADIR_L
	BISX.B	#-128, &PBDIR_H
	ANDX.B	#127, &PBOUT_H
	BICX.B	#1, &PAOUT_L


; Old Instruction: CALLA	#test

	MOV SR, R4
	DINT
	NOP
	MOVX.A #test, R6
	CALLA #safe_calla_fun
;End safe sequence

		; NOP slide!
	NOP
	NOP
	; End NOP slide
	CMP.B	#0, R12 
	JEQ	.L157
	BISX.B	#-128, &PBOUT_H
.L158:
	MOV.B	#0, R12
	
	.refsym	__crt0_call_exit


; Old Instruction: RETA

	MOV SR, R4
	DINT
	NOP
	BRA #safe_reta_fun
;End safe sequence

.L157:
	BISX.B	#1, &PAOUT_L
	BRA	#.L158
	.size	main, .-main
	.local	prefix.4278
	.comm	prefix.4278,100,1
	.local	counter.4275
	.comm	counter.4275,4,2
	.ident	"GCC: (lee) 9.2.0"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 2
