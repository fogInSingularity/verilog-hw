#define UARTDR 0x9000000
#define MULDEV 0x9008000

typedef unsigned char uint8_t;
typedef long long unsigned int uint64_t;

void pl011_putc(const uint8_t c) {
    *(volatile uint8_t *)UARTDR = c;
}

void muldev_set(const uint64_t a, const uint64_t b) {
    *(volatile uint64_t *)(MULDEV + 0x00) = a;
    *(volatile uint64_t *)(MULDEV + 0x08) = b;
}

uint64_t muldev_get() {
    return *(volatile uint64_t *)(MULDEV + 0x10);
}

void entry() {
    muldev_set(2, 3);
    pl011_putc('0' + muldev_get());
    pl011_putc('\n');
}
