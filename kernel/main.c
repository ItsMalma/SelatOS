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

#define MIN(value, min) (((value) < (min)) ? (value) : (min))
#define MAX(value, max) (((value) > (max)) ? (value) : (max))

typedef void Void;

typedef unsigned char Uint8;
typedef unsigned short Uint16;
typedef unsigned int Uint32;
typedef unsigned long long int Uint64;

typedef signed char Int8;
typedef signed short Int16;
typedef signed int Int32;
typedef signed long long int Int64;

typedef const char* String;

typedef struct StructExceptionFrame {
    Uint32 edi;
    Uint32 esi;
    Uint32 ebp;
    Uint32 esp;
    Uint32 ebx;
    Uint32 edx;
    Uint32 ecx;
    Uint32 eax;

    Uint32 vector;
    Uint32 errorCode;

    Uint32 eip;
    Uint32 cs;
    Uint32 eflags;
} ExceptionFrame;

static Uint8 textColor = 0x0F;
static Uint8 textRow = 0;
static Uint8 textCol = 0;

static Void setTextColor(Uint8 backgroundColor, Uint8 foregroundColor) {
    backgroundColor = MIN(backgroundColor, WHITE);
    foregroundColor = MIN(foregroundColor, WHITE);

    textColor = (backgroundColor << 4) | foregroundColor;
}

static Void setTextPosition(Uint8 row, Uint8 col) {
    row = MIN(row, VGA_ROWS - 1);
    col = MIN(col, VGA_COLS - 1);

    textRow = row;
    textCol = col;
}

static Void printText(String text) {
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

Uint32 handleException(const ExceptionFrame* frame) {
    if (frame->vector == 0x00000003) {
        setTextColor(BLACK, YELLOW);
        printText("Breakpoint exception occured\n");

        return 1;
    } else {
        setTextColor(BLACK, RED);
        printText("Kernel exception: ");

        setTextColor(BLACK, WHITE);
        switch (frame->vector) {
            case 0x00000000:
                printText("division error\n");
                break;
            case 0x0000000D:
                printText("general protection fault\n");
                break;
            default:
                printText("unknown\n");
                break;
        }

        return 0;
    }
}

Void kernelMain() {
    setTextColor(BLACK, LIGHT_GREEN);
    printText("Welcome to SelatOS\n");
}