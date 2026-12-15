#pragma once
#include "律表.hpp"
#include <initializer_list>
#include <stdexcept>

namespace 俯耳律表 {
// 《乐律全书·论准徽与琴徽不同第十》。自岳山起，占全弦的长度。
inline std::array<数,14> 取琴徽弦长() {
    std::array<数,14> 位{};
    auto 定=[&](int 徽,int 子,int 母) {
        数 长(子,母);
        长.canonicalize();
        if (位[徽]!=0 && 位[徽]!=长) throw std::runtime_error("折纸重得同徽而长度不同");
        位[徽]=长;
    };
    auto 等分=[&](int 折,std::initializer_list<int> 徽次) {
        int 子=1;
        for (int 徽:徽次) 定(徽,子++,折);
    };
    等分(4,{4,7,10});
    等分(5,{3,6,8,11});
    等分(6,{2,5,7,9,12});
    定(1,1,8);
    定(13,7,8);
    for (int i=1;i<=13;++i)
        if (位[i]<=位[i-1] || 位[i]+位[14-i]!=1)
            throw std::runtime_error("十三徽次序或首尾互补有差");
    return 位;
}
}
