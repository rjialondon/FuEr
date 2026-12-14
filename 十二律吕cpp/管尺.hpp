#pragma once
#include "律表.hpp"
#include <stdexcept>

namespace 附耳律表 {
struct 尺数 {
    std::array<int,5> 位{};
    文 字;
    bool 可读=true;
    long 毫(int 基) const {
        // 本表「尺」只出现在十进夏尺、周尺。寸以下从各尺的分度。
        long 值=位[0]*10+位[1];
        for (size_t j=2;j<位.size();++j) {
            if (位[j]>=基) throw std::runtime_error("尺寸数位超出本尺进制");
            值=值*基+位[j];
        }
        return 值;
    }
};

尺数 读尺数(文& 句,bool 径);

// 卷五每尺的十二正律及前四半律，三列依次为通长、外径、内径。
struct 管数 { long 毫; size_t 行; };
using 造管短表=std::array<std::array<std::optional<管数>,3>,16>;
struct 造管尺法 { 文 名, 注; int 基, 首毫; };
inline constexpr std::array<造管尺法,6> 造管尺{{
    {"纵黍八寸一分","【用縱黍尺，依新法算。】",10,8100},
    {"纵黍九寸","【用縱黍尺，依新法算。】",9,6561},
    {"斜黍九寸","【用斜黍尺，依新法算。】",10,9000},
    {"夏尺","【用夏尺造，依新法算。】",10,10000},
    {"商尺","【用商尺造，依新法算。】",10,8000},
    {"周尺","【用周尺造，依新法算。】",10,12500}
}};
using 六尺实录=std::array<造管短表,造管尺.size()>;
using 夏尺短表=造管短表;
bool 核琴瑟尺度(std::istream&,const 十二数&,const 夏尺短表&);
bool 核累黍分度(std::istream&,const 六尺实录&,const 十二数&);
bool 核造管定式(std::istream&,六尺实录&,const 十二数&);
bool 核钟磬尺度(std::istream&,const 夏尺短表&);
bool 核吹篪活法(std::istream& 书,size_t& 行);
using 竹管实录=std::array<std::array<std::array<管数,12>,3>,3>;
bool 核夏籥(std::istream& 书,const 竹管实录& 管,const std::array<int,7>& 七声,
            long 截,const std::array<long,3>& 孔,long 黄例径,size_t& 行);
bool 核古笛(std::istream& 书,const 竹管实录& 管,size_t& 行);
bool 核排箫(std::istream& 书,const 竹管实录& 管,size_t& 行);
bool 核竹音器表(std::istream&,const 六尺实录&,const std::array<int,7>& 黄钟七声);
}
