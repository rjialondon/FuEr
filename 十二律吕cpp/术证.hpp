#pragma once
#include "书段.hpp"
#include "律表.hpp"
#include <iostream>

namespace 俯耳律表 {
// 只在已经圈定的原文内找界，数词交给全书同一读法。
inline 文 两界间(文 段, 文 起, 文 止) {
    读至(段, 起);
    return 读至(段, 止);
}
inline long 句中数(文 段, 文 起, 文 止) {
    文 数字=两界间(段, 起, 止);
    if (数字=="百") return 100; // “百步则一”的百不冠一。
    try { return 读率(数字, 10000); }
    catch (const std::runtime_error& 错) {
        throw std::runtime_error(std::string(起)+"「"+std::string(数字)+"」"+错.what());
    }
}
inline long 正量(文 字) {
    long 值 = 读率(字, 10000);
    if (值 <= 0) throw std::runtime_error("分母或量须为正数");
    return 值;
}
inline size_t 出现数(文 段, 文 字) {
    size_t 次 = 0, 位;
    while ((位 = 段.find(字)) != 文::npos) {
        ++次;
        段.remove_prefix(位 + 字.size());
    }
    return 次;
}
inline bool 验况(文 名, bool 合) {
    std::cout << 名 << (合 ? " 合" : " 待核") << '\n';
    return 合;
}
bool 核关雎(std::istream&,bool 列谱);
bool 核器用边界(std::istream&);
bool 列操缦谱位(std::istream&);
bool 核器用与瑟礼(std::istream&);
bool 核歌谱与舞次(std::istream&);
}
