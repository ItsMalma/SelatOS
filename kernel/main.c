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

typedef char Char;
typedef Char* String;
typedef const Char* ConstantString;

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

extern Uint32 readPageFaultAddress();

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

static Void printText(ConstantString text) {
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

static String toHexString(Uint32 number) {
    static String result = "0x00000000";
    Uint32 index = 9;
    Uint32 nibble = 0;

    while (index >= 2) {
        nibble = number & 0xF;

        switch (nibble) {
            case 0:
                result[index] = '0';
                break;
            case 1:
                result[index] = '1';
                break;
            case 2:
                result[index] = '2';
                break;
            case 3:
                result[index] = '3';
                break;
            case 4:
                result[index] = '4';
                break;
            case 5:
                result[index] = '5';
                break;
            case 6:
                result[index] = '6';
                break;
            case 7:
                result[index] = '7';
                break;
            case 8:
                result[index] = '8';
                break;
            case 9:
                result[index] = '9';
                break;
            case 10:
                result[index] = 'A';
                break;
            case 11:
                result[index] = 'B';
                break;
            case 12:
                result[index] = 'C';
                break;
            case 13:
                result[index] = 'D';
                break;
            case 14:
                result[index] = 'E';
                break;
            case 15:
                result[index] = 'F';
                break;
        }

        index--;
        number >>= 4;
    }

    return result;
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
            case 0x0000000E:
                printText("page fault at ");
                String faultAddress = toHexString(readPageFaultAddress());
                printText(faultAddress);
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