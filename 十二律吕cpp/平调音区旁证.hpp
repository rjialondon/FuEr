#pragma once
#include <array>

namespace 附耳律表 {
// Penttinen 等，JASA 120 (2006)，第 II 节。C2 D2 F2 G2 A2 C3 D3。
// 一弦作零，只用相对半音。古书本身没给这里的现代音高基准。
inline constexpr std::array<int,7> 今琴相对音区{0,2,5,7,9,12,14};

inline bool 可比平调音区(const std::array<int,7>& 平) {
    for (int i=0;i<7;++i)
        if ((平[i]-平[0]+12)%12!=今琴相对音区[i]%12) return false;
    return true;
}
}
