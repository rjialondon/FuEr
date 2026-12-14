#ifndef FUER_TUNING_TEST_H
#define FUER_TUNING_TEST_H
#include "短表.h"
#include "尺法.h"

typedef struct { 字段 字; size_t 行; 尺比 寸; bool 单位齐; } 蔡长;
typedef struct { size_t 行; int 起,至; } 笙对;
bool 读点笙(const 底稿 *书,字段 五,笙对 对[12]);
bool 蔡读长(字段 *句,size_t 行,蔡长 *项);
尺比 两比差(尺比 a,尺比 b);
bool 余向合(尺比 差,int 注);
extern const char *const 蔡影[12];
bool 核尺图(const 蔡长 蔡[12],unsigned long 歆进,unsigned long 蔡进,unsigned long 留,尺比 胡径);
bool 核冷管(const 蔡长 蔡[12],const 京项 京[12]);
#endif
