#define VGA 0x000B8000

#define BLACK 0
#define BLUE 1
#define GREEN 2
#define CYAN 3
#define RED 4
#define MAGENTA 5
#define BROWN 6
#define GRAY 7
#define DARK_GRAY 8
#define LIGHT_BLUE 9
#define LIGHT_GREEN 10
#define LIGHT_CYAN 11
#define LIGHT_RED 12
#define LIGHT_MAGENTA 13
#define YELLOW 14
#define WHITE 15

typedef unsigned char uint8;
typedef unsigned short uint16;
typedef unsigned int uint32;
typedef unsigned long long int uint64;

typedef signed char int8;
typedef signed short int16;
typedef signed int int32;
typedef signed long long int int64;

typedef const char* string;

extern void triggerDivisionError();

static uint8 textColor = 0x0F;

static void setTextForeground(uint8 color) {
    if (color > 0xF) {
        return;
    }

    textColor = (textColor & 0xF0) | color;
}

static void setTextBackground(uint8 color) {
    if (color > 0xF) {
        return;
    }

    textColor = (textColor & 0x0F) | (color << 4);
}

static void printString(string s) {
    volatile uint16* vga = (volatile uint16*)VGA;

    for (uint32 index = 0; s[index] != '\0'; index++) {
        vga[index] = ((uint16)textColor << 8) | (uint8)s[index];
    }
}

void handleDivisionError() {
    setTextBackground(BLACK);
    setTextForeground(RED);

    printString("Kernel panic: division error");
}

void kernelMain() {
    setTextForeground(WHITE);
    setTextBackground(BLACK);

    printString("Welcome to TermOS!");
}