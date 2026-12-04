// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    slli t0, a0, 3
    add  t0, t0, a0
    slli t1, t0, 7
    slli t2, t0, 2
    add  t1, t1, t0
    add  a0, t1, t2
    add  a0, a0, a1
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    lui  t1, %hi(quiz_states)
    slli t0, a0, 7
    slli a0, a0, 1
    addi t1, t1, %lo(quiz_states)
    add  a0, a0, t0
    add  a0, a0, t1
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
        beq  a0, a1, 1f
    lui  t0, %hi(quiz_states)
    slli t1, a0, 7
    slli a0, a0, 1
    slli t2, a1, 7
    slli a1, a1, 1
    addi t0, t0, %lo(quiz_states)
    add  a0, a0, t1
    add  a1, a1, t2
    add  a0, a0, t0
    add  a1, a1, t0

    lw   t0, 0(a1)
    lw   t1, 4(a1)
    lw   t2, 8(a1)
    lw   t3, 12(a1)
    sw   t0, 0(a0)
    sw   t1, 4(a0)
    sw   t2, 8(a0)
    sw   t3, 12(a0)

    lw   t0, 16(a1)
    lw   t1, 20(a1)
    lw   t2, 24(a1)
    lw   t3, 28(a1)
    sw   t0, 16(a0)
    sw   t1, 20(a0)
    sw   t2, 24(a0)
    sw   t3, 28(a0)

    lw   t0, 32(a1)
    lw   t1, 36(a1)
    lw   t2, 40(a1)
    lw   t3, 44(a1)
    sw   t0, 32(a0)
    sw   t1, 36(a0)
    sw   t2, 40(a0)
    sw   t3, 44(a0)

    lw   t0, 48(a1)
    lw   t1, 52(a1)
    lw   t2, 56(a1)
    lw   t3, 60(a1)
    sw   t0, 48(a0)
    sw   t1, 52(a0)
    sw   t2, 56(a0)
    sw   t3, 60(a0)

    lw   t0, 64(a1)
    lw   t1, 68(a1)
    lw   t2, 72(a1)
    lw   t3, 76(a1)
    sw   t0, 64(a0)
    sw   t1, 68(a0)
    sw   t2, 72(a0)
    sw   t3, 76(a0)

    lw   t0, 80(a1)
    lw   t1, 84(a1)
    lw   t2, 88(a1)
    lw   t3, 92(a1)
    sw   t0, 80(a0)
    sw   t1, 84(a0)
    sw   t2, 88(a0)
    sw   t3, 92(a0)

    lw   t0, 96(a1)
    lw   t1, 100(a1)
    lw   t2, 104(a1)
    lw   t3, 108(a1)
    sw   t0, 96(a0)
    sw   t1, 100(a0)
    sw   t2, 104(a0)
    sw   t3, 108(a0)

    lw   t0, 112(a1)
    lw   t1, 116(a1)
    lw   t2, 120(a1)
    lw   t3, 124(a1)
    lhu  t4, 128(a1)
    sw   t0, 112(a0)
    sw   t1, 116(a0)
    sw   t2, 120(a0)
    sw   t3, 124(a0)
    sh   t4, 128(a0)
1:
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    beqz a1, 9f
    beqz a0, 8f
    xor  t2, a0, a1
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
    li   a0, 0
4:
    andi t1, a1, 1
    beqz t1, 5f
    add  a0, a0, t0
5:
    andi t1, a1, 2
    slli t0, t0, 1
    srli a1, a1, 2
    beqz t1, 6f
    add  a0, a0, t0
6:
    beqz a1, 7f
    slli t0, t0, 1
    andi t1, a1, 1
    beqz t1, 10f
    add  a0, a0, t0
10:
    andi t1, a1, 2
    slli t0, t0, 1
    srli a1, a1, 2
    beqz t1, 11f
    add  a0, a0, t0
11:
    slli t0, t0, 1
    bnez a1, 4b
7:
    bgez t2, 8f
    sub  a0, zero, a0
8:
    ret
9:
    li   a0, 0
    ret
    .size quiz_mul16, .-quiz_mul16
.Lmul_s:
    beqz a1, 9f
    beqz a0, 8f
    xor  t2, a0, a1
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
    li   a0, 0
4:
    andi t1, a1, 1
    beqz t1, 5f
    add  a0, a0, t0
5:
    andi t1, a1, 2
    slli t0, t0, 1
    srli a1, a1, 2
    beqz t1, 6f
    add  a0, a0, t0
6:
    beqz a1, 7f
    slli t0, t0, 1
    andi t1, a1, 1
    beqz t1, 10f
    add  a0, a0, t0
10:
    andi t1, a1, 2
    slli t0, t0, 1
    srli a1, a1, 2
    beqz t1, 11f
    add  a0, a0, t0
11:
    slli t0, t0, 1
    bnez a1, 4b
7:
    bgez t2, 8f
    sub  a0, zero, a0
8:
    jr   t6
9:
    li   a0, 0
    jr   t6

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    addi sp, sp, -32
    sw   ra, 28(sp)
    sw   s0, 24(sp)
    sw   s1, 20(sp)
    sw   s2, 16(sp)
    sw   s3, 12(sp)
    sw   s4, 8(sp)
    sw   s5, 4(sp)
    sw   s6, 0(sp)

    mv   s0, a0
    mv   s1, a1
    addi s2, a1, 16
    addi s3, a1, 50
    lh   s4, 48(a1)
    lui  s5, 4
    lui  s6, 8
    slli s4, s4, 12
    addi s6, s6, -1

.Lnet_loop:
    lh   a0, 0(s1)
    mv   a1, s0
    lh   t3, 16(s1)
    jal  t6, .Lmul_s
    srai a0, a0, 12
    add  a0, a0, t3

    add  t3, a0, s5
    bgez t3, 1f
    li   t3, 0
    j    2f
1:
    blt  t3, s6, 2f
    mv   t3, s6
2:
    srli t0, t3, 10
    slli t0, t0, 1
    add  t0, s3, t0
    lh   t4, 0(t0)
    lh   a0, 2(t0)
    andi a1, t3, 0x3ff
    sub  a0, a0, t4
    jal  t6, .Lmul_s
    srai a0, a0, 10
    add  a1, t4, a0

    lh   a0, 32(s1)
    addi s1, s1, 2
    jal  t6, .Lmul_s
    add  s4, s4, a0
    bne  s1, s2, .Lnet_loop

    srai a0, s4, 12
    lw   s6, 0(sp)
    lw   s5, 4(sp)
    lw   s4, 8(sp)
    lw   s3, 12(sp)
    lw   s2, 16(sp)
    lw   s1, 20(sp)
    lw   s0, 24(sp)
    lw   ra, 28(sp)
    addi sp, sp, 32
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    beqz a0, 1f
    addi sp, sp, -16
    xor  t0, a1, a0
    sw   ra, 4(sp)
    sw   t0, 0(sp)
    addi a0, a0, -1
    call quiz_dfs
    lw   t0, 0(sp)
    lw   ra, 4(sp)
    add  a0, a0, t0
    addi sp, sp, 16
    ret
1:
    mv   a0, a1
    ret
    .size quiz_dfs, .-quiz_dfs
