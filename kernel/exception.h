#ifndef __SELAT_KERNEL_EXCEPTION_H
#define __SELAT_KERNEL_EXCEPTION_H

#include "types.h"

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

extern Uint32 handleException(const ExceptionFrame* frame);

#endif