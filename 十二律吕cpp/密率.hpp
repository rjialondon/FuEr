#pragma once
#include "书段.hpp"
#include "律表.hpp"

namespace 俯耳律表 {
enum class 密率种 { 正律亿, 倍律兆 };
using 十二率文=std::array<书行,12>;
十二率文 读密率表(std::istream& 书,密率种 种);
std::int64_t 读正律亿数(文 字);
}
