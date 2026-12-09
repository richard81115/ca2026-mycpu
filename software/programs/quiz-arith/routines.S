// SPDX-License-Identifier: MIT
// quiz-arith: write the routines of Problem C of the quiz here, in RV32I
// assembly. The contracts are in quiz-arith.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    mv   t0, a0
    bgeu a0, a1, 1f
    mv   t0, a1
    mv   a1, a0
1:
    li   a0, 0
    beqz a1, 4f
2:
    andi t1, a1, 1
    srli a1, a1, 1
    beqz t1, 3f
    add  a0, a0, t0
3:
    slli t0, t0, 1
    bnez a1, 2b
4:
    ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    xor  t3, a0, a1
    bgez a0, 1f
    sub  a0, zero, a0
1:
    bgez a1, 2f
    sub  a1, zero, a1
2:
    mv   t0, a0
    bgeu a0, a1, 3f
    mv   t0, a1
    mv   a1, a0
3:
    lui  a0, 4
    beqz a1, 6f
4:
    andi t1, a1, 1
    srli a1, a1, 1
    beqz t1, 5f
    add  a0, a0, t0
5:
    slli t0, t0, 1
    bnez a1, 4b
6:
    srli a0, a0, 15
    bgez t3, 7f
    sub  a0, zero, a0
7:
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    bltu a0, a1, 4f
    mv   t2, a0
    li   a0, 0
    li   t0, 1
    bltz a1, 2f
1:
    slli t1, a1, 1
    bltu t2, t1, 2f
    mv   a1, t1
    slli t0, t0, 1
    bgez a1, 1b
2:
    bltu t2, a1, 3f
    sub  t2, t2, a1
    or   a0, a0, t0
3:
    srli t0, t0, 1
    srli a1, a1, 1
    bnez t0, 2b
    mv   a1, t2
    ret
4:
    mv   a1, a0
    li   a0, 0
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    mv   a1, a0
    li   a0, 0
    beqz a1, 4f
    lui  t0, 0x40000
    bgeu a1, t0, 2f
1:
    srli t0, t0, 2
    bltu a1, t0, 1b
2:
    add  t1, a0, t0
    srli a0, a0, 1
    bltu a1, t1, 3f
    sub  a1, a1, t1
    add  a0, a0, t0
3:
    srli t0, t0, 2
    bnez t0, 2b
4:
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    slt t0, a0, a1
    sub t0, zero, t0
    xor a0, a0, a1
    and a0, a0, t0
    xor a0, a1, a0
    ret
    .size quiz_smin, .-quiz_smin

.globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = x (uint32_t), returns clz(x) in a0 (32 if x == 0)
    srli t0, a0, 16
    srli t3, a0, 24
    la   t2, .Lclz_lut
    beqz t0, .Lclz_lo16
    beqz t3, .Lclz_b2
    add  t2, t2, t3
    lbu  a0, 0(t2)
    ret

.Lclz_b2:
    add  t2, t2, t0
    lbu  t0, 0(t2)
    addi a0, t0, 8
    ret

.Lclz_lo16:
    srli t0, a0, 8
    bnez t0, .Lclz_b1
    add  t2, t2, a0
    lbu  t0, 0(t2)
    addi a0, t0, 24
    ret

.Lclz_b1:
    add  t2, t2, t0
    lbu  t0, 0(t2)
    addi a0, t0, 16
    ret
    .size quiz_clz5, .-quiz_clz5

    .section .rodata
.Lclz_lut:
    .fill 1, 1, 8
    .fill 1, 1, 7
    .fill 2, 1, 6
    .fill 4, 1, 5
    .fill 8, 1, 4
    .fill 16, 1, 3
    .fill 32, 1, 2
    .fill 64, 1, 1
    .fill 128, 1, 0
    .text
