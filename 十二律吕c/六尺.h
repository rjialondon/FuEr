#ifndef FUER_SIX_RULERS_H
#define FUER_SIX_RULERS_H
#include "书段.h"

typedef struct { const char *名,*注; int 基,首毫; } 造管尺;
typedef struct { 字段 字; size_t 行; int 毫; } 尺录;  // 毫为 -1 表示原文单位缺读
typedef struct { 尺录 管[6][16][3]; } 六表;
extern const 造管尺 六尺[6];
bool 读管尺寸(const 底稿 *书,字段 *段,bool 是径,int 基,尺录 *项);
bool 读六尺(const 底稿 *书,六表 *表);
int 治竹(const 底稿 *书);
#endif
