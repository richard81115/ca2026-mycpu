#include <stdio.h>

#define ZICSR_ON ".option push\n.option arch, +zicsr\n"
#define ZICSR_OFF "\n.option pop\n"

int main(void)
{
    __asm__ volatile(
        "li   t4, 100\n\t"
        "nop\n\t"
        "nop\n\t"
        "nop\n\t"
        "1:\n\t" ZICSR_ON "csrr a0, mhpmcounter7\n\t" ZICSR_OFF
        "add  a1, a0, a0\n\t"
        "addi t4, t4, -1\n\t"
        "nop\n\t"
        "nop\n\t"
        "nop\n\t"
        "bnez t4, 1b\n\t"
        :
        :
        : "a0", "a1", "t4");
    puts("ok");
    return 0;
}
