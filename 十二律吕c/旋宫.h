#ifndef FUER_TUNING_H
#define FUER_TUNING_H
#include "谱文.h"

typedef struct { int 弦[7]; } 弦列;
typedef struct { 弦列 琴[12]; 字段 名[12]; } 十二均;
bool 琴段(字段 卷,const char *首,const char *尾,字段 *段);
int 取徽距(字段 *段);
int 取第几弦(字段 *段);
int 取均组(字段 *段);
int 弦上律位(弦列 琴,int 律);
int 置十二均(const 底稿 *书,字段 六,十二均 *表);
int 核散弦间勾(const 底稿 *书,字段 六,const 十二均 *表);
extern const int 平调音区[7];
bool 可比音区(弦列 琴);
#endif
