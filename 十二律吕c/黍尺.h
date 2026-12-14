#ifndef FUER_MILLET_H
#define FUER_MILLET_H
#include "刊量.h"

enum 黍尺 {横黍,斜黍,纵黍};
typedef struct {
    字段 起,得,长名,置文;
    size_t 行;
    unsigned long 乘,除,刊;
    bool 半;
} 黍例;
extern const char *const 黍题[4],*const 尺位[8];
bool 亿数(字段 文,unsigned long *值);
bool 取书数(字段 *段,const char *界,unsigned long *值);
bool 读量数(字段 字,unsigned long *数);
bool 取量数(字段 *段,const char *尾,unsigned long *数);
bool 取亿数(字段 *段,const char *界,unsigned long *值);
bool 读八位(字段 *段,unsigned 进,bool 省零,unsigned long 位[8]);
unsigned long 合八位(const unsigned long 位[8],unsigned 进);
bool 正律表(const 底稿 *书,unsigned long 表[13]);
bool 黍刊长(字段 文,字段 得,unsigned long *纤);
bool 读黍例(const 底稿 *书,enum 黍尺 尺,黍例 *列);
int 核斜纵(enum 黍尺 尺,const 黍例 列[12],const unsigned long 表[13],unsigned long 刊[13]);
void 乘比例(mpq_t 得,const mpq_t 值,unsigned long 分子,unsigned long 分母);
bool 对刊纤(const mpq_t 商,unsigned long 刊,bool 须整);
#endif
