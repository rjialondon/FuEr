#ifndef FUER_PRINTED_MEASURE_H
#define FUER_PRINTED_MEASURE_H
#include "书段.h"
#include <gmp.h>

// 数码保留原书所写的末位；添一圈后，值相同而刊位不同。
typedef struct { mpz_t 码, 格; size_t 位数; } 刊量;
void 起量(刊量 *量);
void 收量(刊量 *量);
bool 读整字(字段 文,unsigned long *值);
bool 取整寸(字段 *段,const char *界,unsigned long *值);
bool 读尺长(字段 文, 刊量 *量);
bool 取末句除率(字段 段, 刊量 *量);
void 化分(mpq_t 值, const 刊量 *量);
void 倍尺开根(mpz_t 得,const mpz_t 基,unsigned 步);
bool 读刊率(字段 字,bool 倍,bool 首律,uint64_t *值);
bool 取密率段(const 底稿 *书, 字段 *段);
bool 读密率行(字段 *段,int 表,int 步,字段 *字,uint64_t *刊);
#endif
