#ifndef FUER_SHORT_TABLE_H
#define FUER_SHORT_TABLE_H
#include "书段.h"

typedef struct { unsigned long 厘; int 注; size_t 行; } 京项;
typedef struct { unsigned long 毫; size_t 行; } 毫项;
typedef struct { 京项 京[12]; 毫项 斜[12],纵[12]; unsigned long 淮[12]; } 京表;
bool 淮南主月(字段 *段,int 位);
bool 取京表(const 底稿 *书,京表 *表);
extern const char *const 京注[5];
extern const unsigned long 京影厘[12];
extern const int 京影注[12];
int 京表重载(const 底稿 *书,const 京项 *京,bool 外);
#endif
