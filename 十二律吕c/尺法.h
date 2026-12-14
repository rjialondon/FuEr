#ifndef FUER_SCALE_H
#define FUER_SCALE_H
#include "书段.h"

// 这里的尺寸以「分」为单位；下限和末位宽另存，半位为确数。
typedef struct { long 子,母; } 尺比;
typedef struct { char 文[64]; } 尺字;
typedef struct { 尺比 下,宽; } 尺量;
尺比 分比(long 子,long 母);
尺比 比乘(尺比 a,尺比 b);
bool 比同(尺比 a,尺比 b);
尺字 印比(尺比 a);
const char *读分量详(字段 文,尺量 *量);
bool 读分量(字段 文,尺量 *量);
typedef struct { const 底稿 *书; 字段 余; size_t 行; } 尺段;
bool 尺圈(尺段 *段,const 底稿 *书,const char *首,const char *尾);
// # 取正整数，~ 取有无半寸，@ 取一段文字，% 取原书尺寸的分值。
bool 尺寻(尺段 *段,const char *式,...);
bool 尺接(尺段 *段,const char *式,...);
int 钱尺引文(const 底稿 *书,long 汉钱,尺比 商,long 商载夏分);
#endif
