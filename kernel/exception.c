#include "exception.h"
#include "vga.h"

extern Uint32 readPageFaultAddress();

Uint32 handleException(const ExceptionFrame* frame) {
    if (frame->vector == 0x00000003) {
        VGA_setColor(BLACK, YELLOW);
        VGA_writeString("Breakpoint exception occured\n");

        return 1;
    } else {
        VGA_setColor(BLACK, RED);
        VGA_writeString("Kernel exception: ");

        VGA_setColor(BLACK, WHITE);
        switch (frame->vector) {
            case 0x00000000:
                VGA_writeString("division error\n");
                break;
            case 0x0000000D:
                VGA_writeString("general protection fault\n");
                break;
            case 0x0000000E:
                VGA_writeString("page fault at ");
                VGA_writeHex(readPageFaultAddress());
                break;
            default:
                VGA_writeString("unknown\n");
                break;
        }

        return 0;
    }
}
