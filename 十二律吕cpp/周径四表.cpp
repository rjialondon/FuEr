#include "律表.hpp"
#include <algorithm>
#include <array>
#include <iostream>
#include <optional>
#include <stdexcept>
#include <string>

namespace 附耳律表 {
载数 录数(文 字, size_t 行, size_t 列) {
    载数 数词{行, std::string(字), {}};
    try { if (列 == 4) 数词.值 = 读幂(字);
        else if (列 == 6) 数词.值 = 读实积(字);
        else 数词.值 = 读度数(字); }
    catch (const std::runtime_error& 错) {
        std::cout << "L" << 行 << " 数词待核「" << 字 << "」 " << 错.what() << '\n';
    }
    return 数词;
}

bool 相交(const 区间& 甲, const 区间& 乙) {
    if (甲.上 == 乙.下) return 甲.含上;
    if (乙.上 == 甲.下) return 乙.含上;
    return 甲.上 > 乙.下 && 乙.上 > 甲.下;
}

void 逐表::读句(文 句, size_t 列, size_t 行, 文 兆率) {
    size_t i = 句数++;
    if (i >= 35) throw std::runtime_error("表内多出递推句");
    须读(句, "置");
    须读(句, 律[i % 12]);
    须读(句, 类[i / 12]);
    须读(句, 表名[列]);
    auto 起 = 录数(读至(句, "為實，以"), 行, 列);
    文 乘文 = 读至(句, "之，以");
    bool 正乘 = 乘文 == (列 == 6 ? "十兆乘" : "十億乘");
    if (!正乘) std::cout << "L" << 行 << " 乘句待核「以" << 乘文 << "之」\n";
    文 除文 = 读至(句, "除之，得");
    // 每句读所刊除数；异字单报，不能用邻句的除数补齐。
    文 共率 = 列 >= 4 ? "十億○五千九百四十六萬三千○九十四" : "十億○二千九百三十萬○二千二百三十六";
    bool 正除 = 除文 == (列 == 6 ? 兆率 : 共率);
    if (!正除) std::cout << "L" << 行 << " 除数待核「" << 除文 << "」\n";
    auto 得 = 录数(读至(句, "，為"), 行, 列);
    if (句 != 律[(i+1)%12]) throw std::runtime_error("得数失配律名");
    置数[i] = 起;
    if (i == 0) 书值[0] = 起;
    else if (书值[i].字 == 起.字) ++接数合;
    else std::cout << "L" << 书值[i].行 << "→L" << 行 << " 接数异文 "
                   << 类[i/12] << 律[i%12] << 表名[列] << "「" << 书值[i].字
                   << "」/「" << 起.字 << "」\n";
    书值[i+1] = 得;
    if (!正乘 || !正除) { ++递推待核; return; }
    数 比;
    if (列 == 6) 比 = 十兆比(除文);
    else 比 = 数(static_cast<long>(读率("十億")), static_cast<long>(读率(除文, 2000000000)));
    比.canonicalize();
    刊比[i]=比;
    if (!起.值 || !得.值) { ++递推待核; return; }
    区间 算{起.值->下 * 比, 起.值->上 * 比, 起.值->含上};
    if (相交(算, *得.值)) ++递推合;
    else std::cout << "L" << 行 << " 递推有差 " << 类[i/12] << 律[i%12] << 表名[列]
                   << "「" << 起.字 << "」→「" << 得.字 << "」\n";
}
enum class 核况 { 合, 有差, 缺读 };

核况 横验(const std::array<逐表,4>& 表, size_t i, bool 按置数) {
    // 四列换到同一个内径平方。外周/内径=40/9，外径²/内径²=2，内周²/内径²=800/81。
    std::optional<区间> 共同;
    for (size_t j = 0; j < 表.size(); ++j) {
        const auto& 载 = 按置数 && i < 35 ? 表[j].置数[i] : 表[j].书值[i];
        if (!载.值) return 核况::缺读;
        const auto& 值 = *载.值;
        区间 界{值.下 * 值.下 / 周径对内径平方比[j], 值.上 * 值.上 / 周径对内径平方比[j], 值.含上};
        if (!共同) { 共同 = 界; continue; }
        if (!相交(*共同, 界)) return 核况::有差;
        共同->下 = std::max(共同->下, 界.下);
        if (界.上 < 共同->上) { 共同->上 = 界.上; 共同->含上 = 界.含上; }
        else if (界.上 == 共同->上) 共同->含上 = 共同->含上 && 界.含上;
    }
    return 核况::合;
}
// 卷三由「三十五律……仿此」另起递推，以内径的四次方直接验每个面积。
// L748 说余三十五律仿黄钟。表给内周、内径和面幂，未列六术中间数。
// 平方、四次方只在正量上取，整个计算保留刊位开闭端点。
区间 同向积(const 区间& 甲,const 区间& 乙) {
    return {甲.下*乙.下,甲.上*乙.上,甲.含上 && 乙.含上};
}
区间 乘比(const 区间& 值,const 数& 比) {
    return {值.下*比,值.上*比,值.含上};
}
bool 仿六术(const std::array<逐表,4>& 周径,const 逐表& 面积) {
    std::array<int,6> 相容数{};
    for (size_t i=1;i<36;++i) {
        const auto& 周=周径[3].书值[i].值;
        const auto& 径=周径[2].书值[i].值;
        const auto& 幂=面积.书值[i].值;
        if (!周 || !径 || !幂) continue;
        auto 周方=同向积(*周,*周), 径方=同向积(*径,*径);
        auto 周四=同向积(周方,周方), 径四=同向积(径方,径方), 幂方=同向积(*幂,*幂);
        auto 半周=乘比(*周,数(1,2)), 半径=乘比(*径,数(1,2));
        std::array<bool,6> 合{
            相交(乘比(周四,数(81,12800)),幂方),相交(乘比(幂方,数(12800,81)),周四),
            相交(乘比(径四,数(50,81)),幂方),相交(乘比(幂方,数(81,50)),径四),
            相交(乘比(同向积(*周,*径),数(1,4)),*幂),相交(同向积(半周,半径),*幂)};
        for (size_t j=0;j<合.size();++j) {
            相容数[j]+=合[j];
            if (!合[j]) std::cout<<类[i/12]<<律[i%12]<<" 仿第"<<j+1<<"术末数有差\n";
        }
    }
    std::cout<<"大吕以下三十五律据得数仿六术，各术末数相容";
    for (int n:相容数) std::cout<<' '<<n<<"/35";
    std::cout<<"（正反算同一关系；无逐步书值）\n";
    return std::all_of(相容数.begin(),相容数.end(),[](int n){return n==35;});
}

bool 验面积表(std::istream& 书, const std::array<逐表,4>& 周径) {
    const auto& 内径 = 周径[2];
    逐表 面积{};
    std::optional<区间> 长率;
    size_t 长率行 = 0;
    bool 在表 = false, 收表 = false;
    std::string 行文;
    for (size_t 行 = 1; std::getline(书,行文); ++行) {
        if (!行文.empty() && 行文.back() == '\r') 行文.pop_back();
        文 比句 = 行文;
        if (摘首(比句,"右乃無射倍律積算【置無射倍律積算進一位為實，以應鍾倍律積算為法除之，得應鍾。】")) {
            if (长率) throw std::runtime_error("应钟倍律积算重出");
            须读(比句,"一");
            长率 = 读列位(1,比句);
            长率行 = 行;
        }
        if (行文 == "大呂倍律以下三十五律，周、徑、麵冪相求法皆仿此。") { 在表 = true; continue; }
        if (!在表 || 行文.empty()) continue;
        if (行文 == "次求三十六律實積真數，") { 收表 = true; break; }
        文 余 = 行文;
        try {
            while (!余.empty()) 面积.读句(读至(余,"。"),4,行);
        } catch (const std::runtime_error& 错) {
            throw std::runtime_error("L" + std::to_string(行) + " " + 错.what());
        }
    }
    if (!收表 || 面积.句数 != 35) throw std::runtime_error("面积表起讫或三十五句递推待核");
    if (!长率) throw std::runtime_error("未读到应钟倍律积算长率");
    size_t 长率合 = 0;
    for (size_t i=0; i<35; ++i) {
        const auto& 起 = 面积.置数[i].值;
        const auto& 得 = 面积.书值[i+1].值;
        if (!起 || !得) continue;
        // 得数 × 正的除率回到起数。除率上界不含，乘积上界也不含。
        区间 回推{得->下 * 长率->下, 得->上 * 长率->上, false};
        if (相交(*起,回推)) ++长率合;
        else std::cout << "L" << 面积.置数[i].行 << " 另取积算长率仍有差\n";
    }
    std::cout << "另取 L" << 长率行 << " 应钟倍律长率试算 " << 长率合
              << "/35 相容（含除数异字句）\n";
    size_t 横合 = 0;
    for (size_t i=0; i<36; ++i) {
        const auto& d = 内径.书值[i];
        const auto& a = 面积.书值[i];
        if (d.值 && a.值) {
            auto 径算 = *d.值;
            径算.下 *= 径算.下; 径算.下 *= 径算.下; 径算.下 *= 数(50,81);
            径算.上 *= 径算.上; 径算.上 *= 径算.上; 径算.上 *= 数(50,81);
            auto 幂方 = *a.值;
            幂方.下 *= 幂方.下;
            幂方.上 *= 幂方.上;
            if (相交(径算,幂方)) { ++横合; continue; }
        }
        std::cout << 类[i/12] << 律[i%12] << " 径幂待核 L" << d.行 << "「" << d.字
                  << "」 L" << a.行 << "「" << a.字 << "」\n";
    }
    std::cout << "麵冪 书值36  接数同字 " << 面积.接数合 << "/34  刊率递推相容 "
              << 面积.递推合 << "/35  有差 " << 35-面积.递推合-面积.递推待核
              << "  待核 " << 面积.递推待核 << "\n内径与面积同位共解 " << 横合 << "/36\n";
    书.clear();
    书.seekg(0);
    bool 余律合 = 仿六术(周径,面积);
    bool 长积合 = 验长积(书, 面积, 周径);
    return 余律合 && 长积合 && 横合 == 36 && 长率合 == 35 && 面积.递推合 == 35 && 面积.接数合 == 34;
}

}

bool 验四表(std::istream& 书, bool 连验幂表) {
    using namespace 附耳律表;
    std::array<逐表,4> 表{};
    size_t 列数 = 0;
    std::array<std::string,4> 黄钟起数{};
    const std::array<文,4> 黄钟句{"周求徑術：置黃鍾倍律外周", "徑求周術：置黃鍾倍律外徑",
                                 "徑求周術：置黃鍾倍律內徑", "周求徑術：置黃鍾倍律內周"};
    bool 入表 = false;
    std::string 行文;
    for (size_t 行 = 1; std::getline(书, 行文); ++行) {
        if (!行文.empty() && 行文.back() == '\r') 行文.pop_back();
        for (size_t j = 0; j < 黄钟句.size(); ++j) {
            文 句 = 行文;
            if (摘首(句, 黄钟句[j])) 黄钟起数[j] = 读至(句, "，");
        }
        if (列数 < 表.size() && 行文 == "次求三十六律" + std::string(表名[列数]) + "真數") {
            ++列数;
            入表 = true;
            continue;
        }
        if (入表 && 行文.find("## ") == 0) 入表 = false;
        if (!入表 || 行文.empty()) continue;
        if (表[列数-1].句数 == 0 && (行文.find("先置") == 0 ||
                行文.find("徑求周術：") == 0 || 行文.find("周求徑術：") == 0)) continue;
        文 余 = 行文;
        try {
            while (!余.empty()) 表[列数-1].读句(读至(余, "。"), 列数-1, 行);
        } catch (const std::runtime_error& 错) {
            throw std::runtime_error("L" + std::to_string(行) + " " + 错.what());
        }
    }
    bool 合 = true;
    for (size_t j = 0; j < 表.size(); ++j) {
        const auto& t = 表[j];
        if (t.句数 != 35) throw std::runtime_error(std::string(表名[j]) + "应有三十五句递推");
        if (t.书值[0].字 != 黄钟起数[j]) {
            std::cout << "L" << t.书值[0].行 << " 黄钟" << 表名[j]
                      << "起数异文：表「" << t.书值[0].字 << "」 术「" << 黄钟起数[j] << "」\n";
            合 = false;
        }
        std::cout << 表名[j] << " 书值36  接数同字 " << t.接数合 << "/34  刊率递推相容 "
                  << t.递推合 << "/35  有差 " << 35-t.递推合-t.递推待核
                  << "  待核 " << t.递推待核 << '\n';
        if (t.递推合 != 35 || t.接数合 != 34) 合 = false;
    }
    for (bool 按置数 : {false,true}) {
        size_t 横合 = 0, 缺读 = 0;
        for (size_t i = 0; i < 36; ++i) {
            auto 判 = 横验(表, i, 按置数);
            if (判 == 核况::合) { ++横合; continue; }
            缺读 += 判 == 核况::缺读;
            std::cout << (按置数 ? "置数" : "得数")
                      << (判 == 核况::缺读 ? "缺读 " : "无共同取值 ") << 类[i/12] << 律[i%12];
            for (size_t j = 0; j < 表.size(); ++j) {
                const auto& 载 = 按置数 && i < 35 ? 表[j].置数[i] : 表[j].书值[i];
                std::cout << " L" << 载.行 << " " << 表名[j] << "「" << 载.字 << "」";
            }
            std::cout << '\n';
        }
        std::cout << (按置数 ? "置数" : "得数") << "四表同位共解 " << 横合
                  << "/36  有差 " << 36-横合-缺读 << "  缺读 " << 缺读 << '\n';
        if (横合 != 36) 合 = false;
    }
    if (连验幂表) {
        书.clear();
        书.seekg(0);
        合 = 验面积表(书, 表) && 合;
    }
    return 合;
}
