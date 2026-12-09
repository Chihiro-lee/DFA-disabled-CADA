#ifndef CADA_SYMBOLIC_LIBC_H
#define CADA_SYMBOLIC_LIBC_H

#include <ctype.h>
#include <stdlib.h>
#include <string.h>

static inline int cada_isdigit(int c) {
    return c >= '0' && c <= '9';
}

static inline long cada_atol(const char *input) {
    while (*input == ' ' || (*input >= '\t' && *input <= '\r'))
        ++input;
    int negative = *input == '-';
    if (*input == '-' || *input == '+')
        ++input;
    unsigned long value = 0;
    while (cada_isdigit((unsigned char)*input)) {
        value = value * 10 + (unsigned char)*input - '0';
        ++input;
    }

    return negative ? (long)(0UL - value) : (long)value;
}

static inline int cada_strcmp(const char *a, const char *b) {
    while (*a && (unsigned char)*a == (unsigned char)*b) {
        ++a;
        ++b;
    }
    return (int)(unsigned char)*a - (int)(unsigned char)*b;
}

#undef isdigit
#define isdigit(c) cada_isdigit(c)
#define atol(s) cada_atol(s)
#define strcmp(a, b) cada_strcmp((a), (b))
#endif
