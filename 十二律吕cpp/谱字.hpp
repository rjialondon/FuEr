#pragma once
#include "律表.hpp"
#include <stdexcept>

namespace 附耳律表 {
// 两张谱类范表的取字次序。次字遇尾字时，第三字还须避开首字。
inline bool 谱类第三字可用(int 首,int 次,int 三,int 尾) {
    return 三!=次 && 三!=(次==尾?首:尾);
}
template<size_t N> int 取名(文& 句,const std::array<文,N>& 表) {
    for (size_t i=0;i<N;++i) if (摘首(句,表[i])) return static_cast<int>(i);
    throw std::runtime_error("旧谱缺字名「"+std::string(句.substr(0,24))+"」");
}
// 底稿中的歌词按汉字码点计数。谱注中的标点不得混入歌词。
inline 文 取歌字(文& 句) {
    unsigned 首=static_cast<unsigned char>(句.front());
    size_t 宽=首>=0xf0 ? 4 : 3;
    if (句.size()<宽 || 首<0xe0 || 首>0xf4) throw std::runtime_error("旧谱歌词遇未识字句");
    unsigned 值=首&(宽==4?7:15);
    for (size_t i=1;i<宽;++i) {
        unsigned 字节=static_cast<unsigned char>(句[i]);
        if ((字节&0xc0)!=0x80) throw std::runtime_error("旧谱歌词编码待核");
        值=(值<<6)|(字节&63);
    }
    if (!(宽==3 && 值>=0x3400 && 值<=0x9fff) && !(宽==4 && 值>=0x20000 && 值<=0x323af))
        throw std::runtime_error("旧谱歌词遇标点或非汉字");
    文 字=句.substr(0,宽); 句.remove_prefix(宽);
    return 字;
}

}
