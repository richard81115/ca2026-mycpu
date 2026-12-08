#include <stdint.h>
#include <stdio.h>
#include "mmio.h"

#define ITERS 250
#define UNROLL 4
#define STORES (ITERS * UNROLL)

static volatile uint32_t ram_sink;

__attribute__((noinline)) static void store_device(uint32_t iters)
{
    uint32_t addr = VGA_BASE + VGA_PALETTE;
    for (uint32_t i = 0; i < iters; i++) {
        mmio_write32(addr, 0x00112233u);
        mmio_write32(addr, 0x00445566u);
        mmio_write32(addr, 0x00778899u);
        mmio_write32(addr, 0x00aabbccu);
    }
}

__attribute__((noinline)) static void store_ram(uint32_t iters)
{
    for (uint32_t i = 0; i < iters; i++) {
        ram_sink = 0x00112233u;
        ram_sink = 0x00445566u;
        ram_sink = 0x00778899u;
        ram_sink = 0x00aabbccu;
    }
}

int main(void)
{
    uint64_t t0, t1;
    uint32_t dev_cycles, ram_cycles;

    t0 = read_cycle();
    store_device(ITERS);
    t1 = read_cycle();
    dev_cycles = (uint32_t) (t1 - t0);

    t0 = read_cycle();
    store_ram(ITERS);
    t1 = read_cycle();
    ram_cycles = (uint32_t) (t1 - t0);

    /* Restore palette entry 0 to black. */
    mmio_write32(VGA_BASE + VGA_PALETTE, 0u);

    printf("perf: device stores=%u cycles=%u\n", (unsigned) STORES,
           (unsigned) dev_cycles);
    printf("perf: ram    stores=%u cycles=%u\n", (unsigned) STORES,
           (unsigned) ram_cycles);
    puts("q3store: ok");
    return 0;
}
