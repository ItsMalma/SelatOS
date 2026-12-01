#include "vga.h"

#include "math.h"

static Uint8 textColor = 0x0F;
static Uint8 textRow = 0;
static Uint8 textCol = 0;

Void VGA_setColor(Uint8 backgroundColor, Uint8 foregroundColor) {
    backgroundColor = MIN(backgroundColor, WHITE);
    foregroundColor = MIN(foregroundColor, WHITE);

    textColor = (backgroundColor << 4) | foregroundColor;
}

Void VGA_setPosition(Uint8 row, Uint8 col) {
    row = MIN(row, VGA_ROWS - 1);
    col = MIN(col, VGA_COLS - 1);

    textRow = row;
    textCol = col;
}

Void VGA_writeString(ConstantString text) {
    volatile Uint16* vga = (volatile Uint16*)VGA;
    Uint32 index = 0;

    while (1) {
        Uint32 offset = (textRow * VGA_COLS) + textCol;

        Uint8 character = text[index++];
        if (character == 0) {
            break;
        } else if (character == '\n') {
            textRow++;
            textCol = 0;
            continue;
        } else {
            textCol++;
            if (textCol >= VGA_COLS) {
                textRow++;
                textCol = 0;
            }
        }

        vga[offset] = ((Uint16)textColor << 8) | character;
    }
}

Void VGA_writeHex(Uint32 number) {
    VGA_writeString("0x");

    Uint8 shifter = 28;
    Bool foundNonZero = FALSE;

    while (shifter > 0) {
        Uint8 digit = (number >> shifter) & 0xF;

        if (digit == 0 && !foundNonZero && shifter > 4) {
            shifter -= 4;
            continue;
        }

        switch (digit) {
            case 0:
                VGA_writeString("0");
                break;
            case 1:
                VGA_writeString("1");
                break;
            case 2:
                VGA_writeString("2");
                break;
            case 3:
                VGA_writeString("3");
                break;
            case 4:
                VGA_writeString("4");
                break;
            case 5:
                VGA_writeString("5");
                break;
            case 6:
                VGA_writeString("6");
                break;
            case 7:
                VGA_writeString("7");
                break;
            case 8:
                VGA_writeString("8");
                break;
            case 9:
                VGA_writeString("9");
                break;
            case 10:
                VGA_writeString("A");
                break;
            case 11:
                VGA_writeString("B");
                break;
            case 12:
                VGA_writeString("C");
                break;
            case 13:
                VGA_writeString("D");
                break;
            case 14:
                VGA_writeString("E");
                break;
            case 15:
                VGA_writeString("F");
                break;
        }

        shifter -= 4;
        foundNonZero = TRUE;
    }
}

Void VGA_writeDecimal(Uint32 number) {
    Uint32 divisor = 1000000000;
    Bool foundNonZero = FALSE;

    while (divisor >= 10) {
        Uint8 digit = (number / divisor) % 10;

        if (digit == 0 && !foundNonZero && divisor > 10) {
            divisor /= 10;
            continue;
        }

        switch (digit) {
            case 0:
                VGA_writeString("0");
                break;
            case 1:
                VGA_writeString("1");
                break;
            case 2:
                VGA_writeString("2");
                break;
            case 3:
                VGA_writeString("3");
                break;
            case 4:
                VGA_writeString("4");
                break;
            case 5:
                VGA_writeString("5");
                break;
            case 6:
                VGA_writeString("6");
                break;
            case 7:
                VGA_writeString("7");
                break;
            case 8:
                VGA_writeString("8");
                break;
            case 9:
                VGA_writeString("9");
                break;
        }

        divisor /= 10;
        foundNonZero = TRUE;
    }
}
