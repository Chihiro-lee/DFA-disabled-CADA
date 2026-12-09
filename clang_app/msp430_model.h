#ifndef CADA_MSP430_MODEL_H
#define CADA_MSP430_MODEL_H

#include <stdint.h>
#include <stdio.h>
#include <klee/klee.h>
#include "symbolic_libc.h"

static uint8_t P1DIR;
static uint8_t P1OUT;
static uint8_t P2DIR;
static uint8_t P2OUT;
static uint8_t P3DIR;
static uint8_t P3OUT;
static uint8_t P4SEL;
static uint8_t P5DIR;
static uint8_t P5OUT;
static uint8_t UCA1BR0;
static uint8_t UCA1CTL0;
static uint8_t UCA1CTL1;
static uint8_t UCA1IE;
static uint8_t UCA1MCTL;
static uint16_t WDTCTL;

#define BIT0 0x01u
#define BIT1 0x02u
#define BIT2 0x04u
#define BIT3 0x08u
#define BIT4 0x10u
#define BIT5 0x20u
#define BIT6 0x40u
#define BIT7 0x80u
#define WDTPW 0x5a00u
#define WDTHOLD 0x0080u
#define UCSWRST 0x01u
#define UCSSEL_1 0x40u
#define UCRXIE 0x01u

static inline uint8_t msp430_input8(const char *name) {
    uint8_t value;
    klee_make_symbolic(&value, sizeof(value), name);
    klee_assume((unsigned)value <= 255u);
    return value;
}
static inline _Bool msp430_gpio_level(const char *name) {
    uint8_t value;
    klee_make_symbolic(&value, sizeof(value), name);
    klee_assume((unsigned)value <= 1u);
    return (_Bool)value;
}
#define P2IN msp430_input8("P2IN")

#define MSP430_WRITE(reg, op, value) \
    ((reg op (value)), (void)klee_print_expr(#reg "=", (unsigned)(reg)))
#define __eint() ((void)0)
#define __dint() ((void)0)
#define __asm(code) ((void)0)
#endif
