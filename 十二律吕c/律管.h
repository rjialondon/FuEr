#ifndef FUER_PIPE_TABLE_H
#define FUER_PIPE_TABLE_H
#include "刊界.h"

typedef struct { 字段 字; size_t 行; 尺量 数; bool 可读; } 管值;
typedef struct {
    字段 引段; 管值 得[36],置[36];
    bool 有率[35]; unsigned long 乘,除;
} 管表;
extern const char *const 管名[7],*const 管部名[3];
int 读管表(const 底稿 *书,字段 卷,unsigned 选列,管表 表[5]);
int 读面积表(const 底稿 *书,管表 *表);
bool 读平方分(字段 字,尺量 *量,字段 *错字,const char **因);
int 读体积表(const 底稿 *书,管表 *表,字段 *立成);
bool 读立方分(字段 字,尺量 *量,字段 *错字,const char **因);
void 管表共起(const 管表 *表,const char *名);
bool 核管影(const 管表 表[5]);
int 读六表(const 底稿 *书,管表 表[6],mpq_t 方比[4]);
void 独算码(mpz_t 根,const mpq_t 首方,unsigned 步,unsigned long 格尺);
#endif
