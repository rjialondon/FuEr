#ifndef FUER_MEASURE_INTERVAL_H
#define FUER_MEASURE_INTERVAL_H
#include "尺法.h"
#include "谱文.h"
#include <gmp.h>

// 长度用分，面积用平方分。舍尾区间上开，确数两端闭合。
// 量入界支持一次、平方和四次方，换算率须为正。
typedef struct { mpq_t 下,上; bool 含上; } 刊界;
void 界相乘(刊界 *积,const 刊界 *乙);
void 开界(刊界 *界);
void 收界(刊界 *界);
void 量入界(刊界 *界,尺量 量,unsigned 次,const mpq_t 率);
bool 交界(刊界 *交,const 刊界 *另);
bool 在界(const 刊界 *界,const mpq_t 点);
#define 印段(x) (int)((x).末-(x).首),(x).首
bool 十进刊界(unsigned long 整,字段 尾,刊界 *界);
bool 取全数(字段 *段,刊界 *界);
#endif
