#include "密率.hpp"

namespace 俯耳律表 {
十二率文 读密率表(std::istream& 书,密率种 种) {
    auto 段=读表段(书,"新造密率二種","論曰：造率始於黃鍾");
    文 句=段.字;
    须读(句,"新造密率二種【倍律命寸為兆，正律命寸為億，欲初學者知命法之變通云耳。】");
    constexpr 文 正首="黃鍾之率十億【本是十寸，命作十億。】";
    auto 界=句.find(正首);
    if (界==文::npos) throw std::runtime_error("新造密率缺正律亿表首注");
    if (种==密率种::正律亿) 句.remove_prefix(界);
    // 余文始终是从当前位置到全段末尾，供行号反查。
    十二率文 表;
    for (size_t i=0;i<表.size();++i) {
        auto 行=段.行号(句);
        try {
            须读(句,律[i]); 须读(句,"之率");
            文 字;
            if (i==0) {
                字=读至(句,种==密率种::正律亿?"【本是十寸，命作十億。】":"【本是二十寸，命作二十兆。】");
                if (字!=(种==密率种::正律亿?"十億":"二十兆")) throw std::runtime_error("黄钟率与首注不合");
            } else if (i+1<表.size()) {
                std::string 下题=std::string(律[i+1])+"之率";
                auto 下=句.find(下题);
                if (下==文::npos) throw std::runtime_error("缺下律题 "+下题);
                字=句.substr(0,下);
                句.remove_prefix(下);
            } else {
                字=种==密率种::正律亿 ? 句 : 读至(句,正首);
            }
            表[i]={行,std::string(字)};
        } catch (const std::runtime_error& 错) {
            throw std::runtime_error("L"+std::to_string(行)+" "+错.what());
        }
    }
    return 表;
}
}

using 俯耳律表::文;
using 俯耳律表::数;

// 两张表都按千、百、十、个逐位写。组尾的占位圈有时跟在「萬」「億」之后。
static long 读率四位组(文& 率,文 界,文 表名) {
    constexpr std::array<文,10> 字形{"○","一","二","三","四","五","六","七","八","九"};
    constexpr std::array<文,4> 位名{"千","百","十",""};
    文 原 = 界.empty() ? 率 : 读至(率,界);
    long 组 = 原 == "○○○○" ? 0 : static_cast<long>(读率(原,9999));
    // 千百十个各占一字位，末尾占位○在萬、億之后。最后一组无组名。
    std::string 形;
    unsigned 余 = static_cast<unsigned>(组), 除 = 1000;
    for (文 位 : 位名) {
        unsigned 字 = 余 / 除;
        形 += 字形[字];
        if (字) 形 += 位;
        余 %= 除;
        除 /= 10;
    }
    size_t 后圈 = 0;
    if (!界.empty() && 组 != 0)
        for (long n=组; n%10 == 0; n/=10) { 形.resize(形.size()-文("○").size()); ++后圈; }
    if (原 != 形) throw std::runtime_error(std::string(表名)+"四位组待核「" + std::string(原) + "」");
    for (size_t i=0;i<后圈;++i) 须读(率,"○");
    if (界.empty()) 率={};
    return 组;
}

std::int64_t 俯耳律表::读正律亿数(文 字) {
    if (字=="十億") return 1000000000;
    int 头=读数字(字);
    if (头<=0) throw std::runtime_error("亿率缺首位");
    须读(字,"億");
    long 高=读率四位组(字,"萬","亿数");
    long 低=读率四位组(字,"","亿数");
    return 头*100000000LL+高*10000+低;
}

// 卷一「无射之率」用兆下四组，每组以万为层。保留本段的命数，直接除掉共同的兆。
区间 读兆数(文 率) {
    文 首字 = 读至(率,"兆");
    long 头 = static_cast<long>(读率(首字,99));
    constexpr 文 字形[]{"○","一","二","三","四","五","六","七","八","九"};
    std::string 首形;
    if (头>=20) 首形+=字形[头/10];
    if (头>=10) 首形+="十";
    if (头%10) 首形+=字形[头%10];
    if (首字!=首形) throw std::runtime_error("兆数首部字位待核「"+std::string(首字)+"」");
    if (率.empty()) return {头,头,true};
    if (头 % 10 == 0) 须读(率,"○");
    mpz_class 码 = 头, 尺 = 1;
    for (文 界 : {"萬","億","萬",""}) {
        long 组=读率四位组(率,界,"兆数");
        码 = 码*10000+组;
        尺 *= 10000;
    }
    数 下(码,尺), 上(码+1,尺);
    下.canonicalize(); 上.canonicalize();
    return {下,上,false};
}
