#ifndef FUER_SCORE_H
#define FUER_SCORE_H
#include "书段.h"

extern const char *const 声[5];
extern const int 音距[5];
bool 歌字(字段 *段);
typedef struct { 字段 词; size_t 字数; int 调, 宫, 律, 音, 端; } 冷曲;
char *读太常首词(const 底稿 *书, size_t *字数);
bool 取冷曲(字段 *段, 冷曲 *曲);
bool 同字(字段 a, 字段 b);
bool 同词(字段 a, const char *字);
int 核释奠(const 底稿 *书, bool 详录);
#endif
