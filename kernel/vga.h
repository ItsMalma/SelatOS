#ifndef __SELAT_KERNEL_VGA_H
#define __SELAT_KERNEL_VGA_H

#include "types.h"

#define VGA         0x000B8000
#define VGA_ROWS    25
#define VGA_COLS    80
#define VGA_SIZE    VGA_ROWS*VGA_COLS

#define BLACK           0
#define BLUE            1
#define GREEN           2
#define CYAN            3
#define RED             4
#define MAGENTA         5
#define BROWN           6
#define GRAY            7
#define DARK_GRAY       8
#define LIGHT_BLUE      9
#define LIGHT_GREEN     10
#define LIGHT_CYAN      11
#define LIGHT_RED       12
#define LIGHT_MAGENTA   13
#define YELLOW          14
#define WHITE           15

extern Void VGA_setColor(Uint8 backgroundColor, Uint8 foregroundColor);
extern Void VGA_setPosition(Uint8 row, Uint8 col);
extern Void VGA_writeString(ConstantString string);
extern Void VGA_writeHex(Uint32 number);
extern Void VGA_writeDecimal(Uint32 number);

#endif