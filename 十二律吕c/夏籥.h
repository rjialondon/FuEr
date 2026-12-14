#ifndef FUER_XIAYUE_H
#define FUER_XIAYUE_H
#include "尺法.h"

typedef struct { 尺比 通长,容黍,称重; unsigned long 均; } 籥度;
bool 读籥度(字段 八,籥度 *度);
bool 取确分(字段 *段,const char *尾,尺比 *分);
尺比 合分(尺比 a,尺比 b);
extern const char *const 七声名[7],*const 律简称[12];
bool 读七声距(字段 七,int 距[7]);
#endif
