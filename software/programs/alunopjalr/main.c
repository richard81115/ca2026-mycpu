#include <stdio.h>

int main(void)
{
    __asm__ volatile(
        "la   t3, 2f\n\t"
        "li   t4, 100\n\t"
        "nop\n\t"
        "nop\n\t"
        "1:\n\t"
        "addi t4, t4, -1\n\t"
        "addi a1, t3, 0\n\t"
        "nop\n\t"
        "jalr zero, 0(a1)\n\t"
        "2:\n\t"
        "bnez t4, 1b\n\t"
        :
        :
        : "a1", "t3", "t4");
    puts("ok");
    return 0;
}
