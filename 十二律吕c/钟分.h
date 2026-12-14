#ifndef FUER_BELL_FRACTIONS_H
#define FUER_BELL_FRACTIONS_H
#include "黍尺.h"

typedef struct {
    字段 子字,母字;
    unsigned long 母,子,刊;
    size_t 行;
    bool 半;
    mpq_t 正寸;
} 钟题;

// 调用者初始化并释放十二个正寸。
int 生钟本卷(const 底稿 *书,字段 卷,钟题 列[12]);
#endif
