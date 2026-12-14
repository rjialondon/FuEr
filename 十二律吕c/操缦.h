#ifndef FUER_CAOMAN_H
#define FUER_CAOMAN_H
#include "旋宫.h"
#include "黍尺.h"

typedef struct {
    字段 原句;
    size_t 字数,句数,前三句长[3];
} 操词;
bool 读内七引(字段 七,操词 两段[2]);
bool 读指法字数(字段 *段,unsigned long *短,unsigned long *长);
bool 取操词字(字段 *段,字段 *字);
#endif
