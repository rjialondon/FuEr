#pragma once
#include "律表.hpp"

namespace 俯耳律表 {
struct 律准柱 { int 弦,长分,律位; bool 清; };
using 十二柱=std::array<律准柱,12>;
int 柱长分(文 字);
律准柱 读律准柱(文& 句);
bool 核律准旁证(const 十二柱& 本,int 本弦,int 本长);
void 核律准取整(文 路,const std::array<数,12>& 算柱,const 十二柱& 本);
}
