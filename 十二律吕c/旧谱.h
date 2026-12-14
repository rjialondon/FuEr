#ifndef FUER_OLD_SCORE_H
#define FUER_OLD_SCORE_H
#include "谱文.h"
typedef struct {int 均,音,律;} 曲端;
typedef struct {
    char *词;
    size_t 行,字数,重逗,注[3][5][5][2];
    曲端 起,毕;
    unsigned long 句载,字载,声载[3][5];
    bool 有声[3][5];
} 旧曲;
bool 拆旧曲(字段 段,旧曲 *曲);
int 核叠字(const 底稿 *书,const char *首词,const char *次词,unsigned 次律);
#endif
