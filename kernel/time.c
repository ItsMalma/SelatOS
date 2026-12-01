#include "time.h"

static volatile Uint32 ticks = 0;

Void handleTimer() {
    ticks++;
}