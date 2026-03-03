#include "xxhash3_msp430.h"
#include <msp430.h>
#include "core.h"

#if defined(__GNUC__)
#  define XXH_FORCE_INLINE  static __attribute__((noinline, section(".tcm:codeUpper")))
#  define XXH_NO_INLINE     static __attribute__((noinline, section(".tcm:codeUpper")))
#else
#  define XXH_FORCE_INLINE  static
#  define XXH_NO_INLINE     static
#endif

#define PRIME32_1   UINT32_C(0x9E3779B1)
#define PRIME32_2   UINT32_C(0x85EBCA77)
#define PRIME64_1   UINT64_C(0x9E3779B185EBCA87)
#define PRIME64_2   UINT64_C(0xC2B2AE3D27D4EB4F)
#define PRIME64_3   UINT64_C(0x165667B19E3779F9)
#define PRIME64_4   UINT64_C(0x85EBCA77C2B2AE63)
#define PRIME64_5   UINT64_C(0x27D4EB2F165667C5)
#define PRIME_MX2   UINT64_C(0x9FB21C651E98DF25)

#define XXH3_SECRET_SIZE   192U
#define XXH3_SECRET_SIZE_MIN 136U
#define XXH3_MIDSIZE_MAX   240U

volatile uint64_t r6_value = 0;
volatile XXH3_hash64_t h = 0;
uint8_t h_bytes[8];

static const uint8_t kSecret[XXH3_SECRET_SIZE] __attribute__((section(".tcm:rodata"))) = {
    0xb8,0xfe,0x6c,0x39,0x23,0xa4,0x4b,0xbe,
    0x7c,0x01,0x81,0x2c,0xf7,0x21,0xad,0x1c,
    0xde,0xd4,0x6d,0xe9,0x83,0x67,0x41,0x99,
    0xbe,0x1a,0x40,0x6f,0x48,0x04,0xb1,0xab,
    0x28,0x2a,0x51,0x83,0x22,0x84,0x9e,0x96,
    0x1f,0x42,0x6f,0x07,0xf3,0xa5,0xd3,0xfa,
    0x18,0x0e,0x81,0x51,0x24,0x3c,0x3e,0x27,
    0xd0,0x4e,0xf2,0x79,0x44,0x67,0x71,0xbc,
    0x19,0x7a,0x3f,0x0f,0x05,0x6f,0xb2,0x0e,
    0xab,0xe5,0x59,0x0e,0x86,0x3a,0x85,0xe1,
    0xe7,0x5e,0x10,0x23,0xef,0xbf,0x2d,0x93,
    0x9c,0x00,0x88,0x64,0x4d,0x67,0x5a,0xc7,
    0xcb,0x00,0x18,0x05,0x83,0x0b,0xb6,0xa2,
    0xc9,0x00,0xca,0x8e,0x94,0x2b,0xe0,0xeb,
    0x59,0x7b,0xca,0xd5,0xe5,0x73,0xd4,0x36,
    0x40,0xd7,0xc0,0xf7,0x4e,0xe7,0x43,0xfd,
    0xc4,0x52,0xfd,0x14,0xa1,0x7e,0xa0,0x1a,
    0x9c,0x64,0x40,0xf4,0x0f,0x24,0x48,0xb0,
    0x1f,0xd2,0x5e,0xac,0x25,0x73,0x69,0xe8,
    0x42,0x6b,0x38,0x85,0xc4,0xb3,0x24,0x96,
    0xce,0x91,0x38,0xce,0xa9,0x81,0xe0,0x15,
    0xb5,0x42,0x88,0x11,0x73,0x96,0xd3,0x04,
    0xfb,0xfa,0x94,0xe4,0xde,0xcc,0xaf,0x70,
    0x67,0xf0,0xcb,0x8f,0xd5,0x63,0xb6,0x7e
};


XXH_FORCE_INLINE uint32_t read_le32(const void *p)
{
    const uint8_t *b = (const uint8_t *)p;
    return (uint32_t)b[0]
         | ((uint32_t)b[1] <<  8)
         | ((uint32_t)b[2] << 16)
         | ((uint32_t)b[3] << 24);
}

XXH_FORCE_INLINE uint64_t read_le64(const void *p)
{
    const uint8_t *b = (const uint8_t *)p;
    return (uint64_t)b[0]
         | ((uint64_t)b[1] <<  8)
         | ((uint64_t)b[2] << 16)
         | ((uint64_t)b[3] << 24)
         | ((uint64_t)b[4] << 32)
         | ((uint64_t)b[5] << 40)
         | ((uint64_t)b[6] << 48)
         | ((uint64_t)b[7] << 56);
}

XXH_FORCE_INLINE uint64_t rotl64(uint64_t x, uint8_t r)
{
    return (x << r) | (x >> (64U - r));
}

XXH_FORCE_INLINE uint32_t swap32(uint32_t x)
{
    return ((x & UINT32_C(0x000000FF)) << 24)
         | ((x & UINT32_C(0x0000FF00)) <<  8)
         | ((x & UINT32_C(0x00FF0000)) >>  8)
         | ((x & UINT32_C(0xFF000000)) >> 24);
}

XXH_FORCE_INLINE uint64_t swap64(uint64_t x)
{
    return ((uint64_t)swap32((uint32_t)x) << 32)
         | (uint64_t)swap32((uint32_t)(x >> 32));
}

XXH_FORCE_INLINE uint64_t mul128_fold64(uint64_t a, uint64_t b)
{
    uint32_t alo = (uint32_t)a;
    uint32_t ahi = (uint32_t)(a >> 32);
    uint32_t blo = (uint32_t)b;
    uint32_t bhi = (uint32_t)(b >> 32);

    uint64_t lo  = (uint64_t)alo * blo;
    uint64_t m1  = (uint64_t)alo * bhi;
    uint64_t m2  = (uint64_t)ahi * blo;
    uint64_t hi  = (uint64_t)ahi * bhi;

    uint64_t mid = (lo >> 32) + (uint32_t)m1 + (uint32_t)m2;
    hi += (m1 >> 32) + (m2 >> 32) + (mid >> 32);
    lo  = ((uint64_t)(uint32_t)lo) | (mid << 32);

    return hi ^ lo;
}

XXH_FORCE_INLINE uint64_t xorshift64(uint64_t v, uint8_t s)
{
    return v ^ (v >> s);
}


XXH_FORCE_INLINE uint64_t avalanche64(uint64_t h)
{
    h ^= h >> 33;
    h *= PRIME64_2;
    h ^= h >> 29;
    h *= PRIME64_3;
    h ^= h >> 32;
    return h;
}

XXH_FORCE_INLINE uint64_t avalanche3(uint64_t h)
{
    h = xorshift64(h, 37);
    h *= UINT64_C(0x165667919E3779F9);
    h = xorshift64(h, 32);
    return h;
}


XXH_FORCE_INLINE uint64_t rrmxmx(uint64_t h, uint64_t len)
{
    h ^= rotl64(h, 49) ^ rotl64(h, 24);
    h *= PRIME_MX2;
    h ^= (h >> 35) + len;
    h *= PRIME_MX2;
    return xorshift64(h, 28);
}

XXH_FORCE_INLINE uint64_t hash_1to3(const uint8_t *in, size_t len,
                                     const uint8_t *sec, uint64_t seed)
{
    uint8_t  c1 = in[0];
    uint8_t  c2 = in[len >> 1];
    uint8_t  c3 = in[len - 1];
    uint32_t combined = ((uint32_t)c1 << 16)
                      | ((uint32_t)c2 << 24)
                      | ((uint32_t)c3 <<  0)
                      | ((uint32_t)len << 8);
    uint64_t bitflip = ((uint64_t)(read_le32(sec) ^ read_le32(sec + 4))) + seed;
    return avalanche64((uint64_t)combined ^ bitflip);
}

XXH_FORCE_INLINE uint64_t hash_4to8(const uint8_t *in, size_t len,
                                     const uint8_t *sec, uint64_t seed)
{
    seed ^= (uint64_t)swap32((uint32_t)seed) << 32;
    uint32_t in1 = read_le32(in);
    uint32_t in2 = read_le32(in + len - 4);
    uint64_t bitflip  = (read_le64(sec + 8) ^ read_le64(sec + 16)) - seed;
    uint64_t input64  = (uint64_t)in2 + ((uint64_t)in1 << 32);
    return rrmxmx(input64 ^ bitflip, len);
}

XXH_FORCE_INLINE uint64_t hash_9to16(const uint8_t *in, size_t len,
                                      const uint8_t *sec, uint64_t seed)
{
    uint64_t bf1    = (read_le64(sec + 24) ^ read_le64(sec + 32)) + seed;
    uint64_t bf2    = (read_le64(sec + 40) ^ read_le64(sec + 48)) - seed;
    uint64_t in_lo  = read_le64(in)         ^ bf1;
    uint64_t in_hi  = read_le64(in + len - 8) ^ bf2;
    uint64_t acc    = (uint64_t)len
                    + swap64(in_lo) + in_hi
                    + mul128_fold64(in_lo, in_hi);
    return avalanche3(acc);
}

XXH_FORCE_INLINE uint64_t hash_0to16(const uint8_t *in, size_t len,
                                     const uint8_t *sec, uint64_t seed)
{
    if (len > 8)  return hash_9to16(in, len, sec, seed);
    if (len >= 4) return hash_4to8(in, len, sec, seed);
    if (len > 0)  return hash_1to3(in, len, sec, seed);
    return avalanche64(seed ^ (read_le64(sec + 56) ^ read_le64(sec + 64)));
}

XXH_FORCE_INLINE uint64_t mix16B(const uint8_t *in,
                                  const uint8_t *sec,
                                  uint64_t seed)
{
    uint64_t in_lo = read_le64(in);
    uint64_t in_hi = read_le64(in + 8);
    return mul128_fold64(
        in_lo ^ (read_le64(sec)     + seed),
        in_hi ^ (read_le64(sec + 8) - seed)
    );
}

XXH_NO_INLINE uint64_t hash_17to128(const uint8_t *in, size_t len,
                                     const uint8_t *sec, uint64_t seed)
{
    uint64_t acc = (uint64_t)len * PRIME64_1;
    int i = (int)((len - 1) >> 5);
    do {
        acc += mix16B(in + (size_t)i * 16,
                      sec + (size_t)i * 32,      seed);
        acc += mix16B(in + len - (size_t)(i + 1) * 16,
                      sec + (size_t)i * 32 + 16, seed);
        --i;
    } while (i >= 0);
    return avalanche3(acc);
}

#define MIDSIZE_STARTOFFSET  3U
#define MIDSIZE_LASTOFFSET  17U

XXH_NO_INLINE uint64_t hash_129to240(const uint8_t *in, size_t len,
                                      const uint8_t *sec, uint64_t seed)
{
    uint64_t acc     = (uint64_t)len * PRIME64_1;
    uint64_t acc_end = 0;
    unsigned nb      = (unsigned)(len / 16U);
    unsigned i;

    for (i = 0; i < 8U; i++) {
        acc += mix16B(in + (size_t)i * 16, sec + (size_t)i * 16, seed);
    }
    acc = avalanche3(acc);

    for (i = 8U; i < nb; i++) {
        acc_end += mix16B(in + (size_t)i * 16,
                          sec + (size_t)(i - 8) * 16 + MIDSIZE_STARTOFFSET,
                          seed);
    }
    acc_end += mix16B(in + len - 16,
                      sec + XXH3_SECRET_SIZE_MIN - MIDSIZE_LASTOFFSET,
                      seed);
    return avalanche3(acc + acc_end);
}

#define STRIPE_LEN          64U
#define SECRET_CONSUME_RATE  8U
#define ACC_NB               8U
#define SECRET_LASTACC_START 7U
#define SECRET_MERGEACCS_START 11U

XXH_FORCE_INLINE void acc_stripe(uint64_t *acc,
                                  const uint8_t *in,
                                  const uint8_t *sec)
{
    uint8_t i;
    for (i = 0; i < ACC_NB; i++) {
        uint64_t data_val = read_le64(in  + (size_t)i * 8);
        uint64_t key_val  = read_le64(sec + (size_t)i * 8);
        uint64_t data_key = data_val ^ key_val;
        uint64_t swapped  = (data_val >> 32) | (data_val << 32);
        acc[i] += swapped + (uint64_t)(uint32_t)data_key
                          * (uint64_t)(uint32_t)(data_key >> 32);
    }
}

XXH_FORCE_INLINE void scramble_acc(uint64_t *acc, const uint8_t *sec)
{
    uint8_t i;
    for (i = 0; i < ACC_NB; i++) {
        uint64_t key64 = read_le64(sec + (size_t)i * 8);
        uint64_t a     = acc[i];
        a ^= (a >> 47);
        a ^= key64;
        a *= PRIME32_1;
        acc[i] = a;
    }
}

XXH_FORCE_INLINE uint64_t merge_accs(const uint64_t *acc,
                                      const uint8_t *sec,
                                      uint64_t start)
{
    uint64_t r = start;
    uint8_t i;
    for (i = 0; i < 4U; i++) {
        r += mul128_fold64(acc[2*i]     ^ read_le64(sec + (size_t)i * 16),
                           acc[2*i + 1] ^ read_le64(sec + (size_t)i * 16 + 8));
    }
    return avalanche3(r);
}

XXH_NO_INLINE uint64_t hash_long(const uint8_t *in, size_t len,
                                   const uint8_t *sec)
{
    size_t const nbStrPerBlock = (XXH3_SECRET_SIZE - STRIPE_LEN) / SECRET_CONSUME_RATE;
    size_t const blockLen      = STRIPE_LEN * nbStrPerBlock;
    size_t const nbBlocks      = (len - 1) / blockLen;

    uint64_t acc[ACC_NB] = {
        UINT64_C(0x00000000C2B2AE3D),
        UINT64_C(0x9E3779B185EBCA87),
        UINT64_C(0xC2B2AE3D27D4EB4F),
        UINT64_C(0x165667B19E3779F9),
        UINT64_C(0x85EBCA77C2B2AE63),
        UINT64_C(0x0000000085EBCA77),
        UINT64_C(0x27D4EB2F165667C5),
        UINT64_C(0x000000009E3779B1)
    };

    size_t n;
    for (n = 0; n < nbBlocks; n++) {
        const uint8_t *blk = in + n * blockLen;
        size_t s;
        for (s = 0; s < nbStrPerBlock; s++) {
            acc_stripe(acc, blk + s * STRIPE_LEN,
                       sec + s * SECRET_CONSUME_RATE);
        }
        scramble_acc(acc, sec + XXH3_SECRET_SIZE - STRIPE_LEN);
    }

    {
        const uint8_t *lastBlk = in + nbBlocks * blockLen;
        size_t nbStrLast = ((len - 1) - nbBlocks * blockLen) / STRIPE_LEN;
        size_t s;
        for (s = 0; s < nbStrLast; s++) {
            acc_stripe(acc, lastBlk + s * STRIPE_LEN,
                       sec + s * SECRET_CONSUME_RATE);
        }
        acc_stripe(acc,
                   in + len - STRIPE_LEN,
                   sec + XXH3_SECRET_SIZE - STRIPE_LEN - SECRET_LASTACC_START);
    }

    return merge_accs(acc,
                      sec + SECRET_MERGEACCS_START,
                      (uint64_t)len * PRIME64_1);
}

/* Chain hash: equivalent to hash_9to16(prev_h || new_val, 16, kSecret, 0)
 * but avoids any temporary buffer and gen_secret() overhead.
 * This is the fastest possible XXH3-based chained hash for two 8-byte values.
 */
static __attribute__((noinline, section(".tcm:codeUpper")))
XXH3_hash64_t chain_hash(XXH3_hash64_t prev_h, uint64_t new_val)
{
    uint64_t bf1   = (read_le64(kSecret + 24) ^ read_le64(kSecret + 32));
    uint64_t bf2   = (read_le64(kSecret + 40) ^ read_le64(kSecret + 48));
    uint64_t in_lo = prev_h  ^ bf1;
    uint64_t in_hi = new_val ^ bf2;
    uint64_t acc   = (uint64_t)16
                   + swap64(in_lo) + in_hi
                   + mul128_fold64(in_lo, in_hi);
    return avalanche3(acc);
}

static __attribute__((section(".tcm:codeUpper"))) void gen_secret(uint8_t *dst, uint64_t seed)
{
    unsigned i;
    for (i = 0; i < XXH3_SECRET_SIZE / 16U; i++) {
        uint64_t lo = read_le64(kSecret + i * 16)     + seed;
        uint64_t hi = read_le64(kSecret + i * 16 + 8) - seed;
        uint8_t *d = dst + i * 16;
        unsigned j;
        for (j = 0; j < 8; j++) { d[j]     = (uint8_t)(lo >> (j * 8)); }
        for (j = 0; j < 8; j++) { d[8 + j] = (uint8_t)(hi >> (j * 8)); }
    }
}

__attribute__((section(".tcm:codeUpper")))
XXH3_hash64_t XXH3_64bits(const void *data, size_t len)
{
    return XXH3_64bits_withSeed(data, len, 0U);
}

__attribute__((section(".tcm:codeUpper")))
XXH3_hash64_t XXH3_64bits_withSeed(const void *data, size_t len,
                                    uint64_t seed)
{
    const uint8_t *in  = (const uint8_t *)data;
    const uint8_t *sec = kSecret;

    uint8_t custom_sec[XXH3_SECRET_SIZE];
    if (seed != 0U) {
        gen_secret(custom_sec, seed);
        sec = custom_sec;
    }

    if (len <= 16U)
        return hash_0to16(in, len, sec, seed);

    if (len <= 128U)
        return hash_17to128(in, len, sec, seed);

    if (len <= XXH3_MIDSIZE_MAX)
        return hash_129to240(in, len, sec, seed);

    return hash_long(in, len, sec);
}

__attribute__((section(".tcm:codeUpper")))
void xxhash3_compute(void)
{
    WDTCTL = WDTPW | WDTHOLD;

    __dint();

    __asm("mov.w r8, &write_count_lee");

    P4SEL |= BIT4+BIT5;    //Configure UART in both TX and RX
    UCA1CTL1 |= UCSWRST;   // Put the USCI state machine in reset
    UCA1CTL1 |= UCSSEL_1;

    //Set the baudrate
    UCA1BR0 = 3;
    UCA1MCTL = 0xD6;
    UCA1CTL0 = 0x00;
    UCA1CTL1 &= ~UCSWRST;

    UCA1IE |= UCRXIE;

    h = chain_hash(h, r6_value);
    uint64_to_bytes(h,h_bytes);
    uart_send_hex_data(h_bytes,8);
    uart_send_byte(0x54);
    uart_send_byte(0x0A);
    uart_send_byte(0x0D);

    __asm("mov.w &write_count_lee, r8");

}

