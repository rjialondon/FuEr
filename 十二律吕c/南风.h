#ifndef FUER_NANFENG_H
#define FUER_NANFENG_H
#include "旋宫.h"

typedef enum { 贯珠格,循环格 } 谱格;
typedef struct { int 均,音,实律; } 格端;
typedef struct { int 页; const char *组题,*各题; } 影组;
typedef struct { const char *名,*上,*下; } 影栏;
typedef struct { const char *起毕,*五变; } 变注;
extern const 影组 影题[2][12];
extern const 影栏 影谱[2][12][5];
extern const 变注 底注[12];
extern const int 格音序[2][5];
extern const char *const 通典逆句[11],*const 通志逆句[12];

bool 读格端(字段 *段,谱格 格,格端 *端);
int 核南风(const 底稿 *书,字段 外);
#endif
