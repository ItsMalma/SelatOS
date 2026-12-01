#include "vga.h"
#include "time.h"

Void kernelMain() {
    VGA_setColor(BLACK, LIGHT_GREEN);
    VGA_writeString("Welcome to SelatOS\n");
}