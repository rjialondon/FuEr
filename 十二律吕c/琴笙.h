#ifndef FUER_QIN_SHENG_H
#define FUER_QIN_SHENG_H
#include "尺法.h"

bool 五声数(字段 *段,unsigned long *值);
void 五数(unsigned long 宫,bool 先益,尺比 列[5]);

typedef struct { 字段 题律,题音; size_t 行; int 簧,徽,按,散; } 琴弦;
extern const char *const 笙谱字[8];
int 琴笙两路(const 底稿 *书,字段 *外,int 内[25],int 字律[8]);
extern const char *const 簧字[7];
bool 取两琴(const 底稿 *书,字段 *七,琴弦 琴[2][7]);
int 以琴定瑟(const 底稿 *书,字段 七,琴弦 两琴[2][7],int 律位[25]);
bool 读平调(字段 六,int 琴[7]);
bool 读一琴(const 底稿 *书,字段 七,bool 午,琴弦 弦[7]);
typedef struct { unsigned long 题,正,半,引弦,引簧,注; int 半律; } 和笙;
bool 读和笙(字段 八,和笙 *和);
bool 读琴数(字段 七,unsigned long *载,unsigned long *总,unsigned long *均,unsigned long *得);
#endif
