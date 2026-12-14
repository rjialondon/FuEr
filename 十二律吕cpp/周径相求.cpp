#include "周径相求.hpp"
#include <gmpxx.h>
#include <algorithm>
#include <array>
#include <iostream>
#include <optional>
#include <iomanip>
#include <sstream>
#include <stdexcept>
#include <string>

using 文 = std::string_view;
using 数 = mpq_class;

区间 读度数(文 原) {
    constexpr std::array<文, 10> 位名{"尺","寸","分","厘","毫","絲","忽","微","纖","塵"};
    std::array<数, 10> 位值{数(100)};
    for (size_t i = 1; i < 位值.size(); ++i) 位值[i] = 位值[i-1] / 10;
    数 值 = 0;
    int 前位 = -1;
    文 句 = 原;
    while (!句.empty()) {
        int 字 = 读数字(句);
        if (摘首(句, "十")) {
            if (字 == 0) throw std::runtime_error("十位待核");
            int 个 = 读数字(句);
            字 = (字 < 0 ? 1 : 字) * 10 + std::max(个, 0);
        }
        if (字 < 0) throw std::runtime_error("度数缺字：" + std::string(原));
        int 位 = 0;
        while (位 < 10 && !摘首(句, 位名[位])) ++位;
        if (位 == 10 && 字 == 0 && 前位 >= 0) 位 = 前位+1;
        if (位 >= 10 || (前位 >= 0 && (位 != 前位+1 || 字 >= 10)))
            throw std::runtime_error("度数位序待核：" + std::string(原));
        值 += 字 * 位值[位];
        前位 = 位;
        if (句 == "半") {
            值 += 位值[位] / 2;
            return {值, 值, true};
        }
    }
    if (前位 < 0) throw std::runtime_error("缺度数");
    if (前位 >= 8) return {值, 值 + 位值[前位], false};
    return {值, 值, true};
}

namespace {
// 以起数的平方为同一把尺。每个中间量要么是 k·起数²，要么是它的正平方根。
// 据此用有理数平方来验开方，每一句都须与前面所有句子共有解。
struct 算程 {
    数 系数 = 1;
    bool 待根 = true;
    std::optional<区间> 可取;
    bool 用到末位余量 = false;

    void 乘(const 数& 倍) { 系数 *= 倍; if (待根) 系数 *= 倍; }
    void 自乘() {
        if (!待根) throw std::logic_error("自乘次序有误");
        待根 = false;
    }
    void 开方() {
        if (待根) throw std::logic_error("开方次序有误");
        待根 = true;
    }
    bool 验(文 原) {
        区间 界 = 读度数(原);
        if (待根) { 界.下 *= 界.下; 界.上 *= 界.上; }
        界.下 /= 系数;
        界.上 /= 系数;
        if (!可取) { 可取 = 界; return true; }
        auto& 已 = *可取;
        if (界.下 > 已.下 || 界.上 < 已.上 || (界.上 == 已.上 && 已.含上 && !界.含上))
            用到末位余量 = true;
        已.下 = std::max(已.下, 界.下);
        if (界.上 < 已.上) { 已.上 = 界.上; 已.含上 = 界.含上; }
        else if (界.上 == 已.上) 已.含上 = 已.含上 && 界.含上;
        return 已.下 < 已.上 || (已.下 == 已.上 && 已.含上);
    }
};

// 分以下七位到尘。根据书载起数单独预测末果，始终不拿中间书值反推这份预测。
std::string 尘位(数 平方, bool 开上界) {
    constexpr long 每分尘 = 10000000;
    平方 *= 每分尘;
    平方 *= 每分尘;
    mpz_class 整部 = 平方.get_num() / 平方.get_den(), 尘;
    mpz_sqrt(尘.get_mpz_t(), 整部.get_mpz_t());
    if (开上界 && 尘 * 尘 == 平方) --尘;
    std::ostringstream 字;
    字 << 尘 / 每分尘 << '.' << std::setfill('0') << std::setw(7) << 尘 % 每分尘;
    return 字.str();
}

struct 步 { 文 动; 文 到; };
constexpr std::array<步, 5> 径术{{
    {"自乘得","，"},{"折半得","為實，"},{"開平方法除之，得","，"},
    {"以四十乘之，得","，"},{"九歸得","，是為"}
}};
constexpr std::array<步, 5> 周术{{
    {"九因得","，"},{"以四十除之，得","，"},{"自乘得","，"},
    {"加倍得","為實，"},{"開平方法除之，得","，是為"}
}};

bool 验一术(文 句, bool 由径, bool 内, size_t 行) {
    算程 算;
    须读(句, 由径 ? "徑求周術：置黃鍾倍律" : "周求徑術：置黃鍾倍律");
    须读(句, 内 ? "內" : "外");
    须读(句, 由径 ? "徑" : "周");
    文 起数 = 读至(句, "，");
    算.验(起数);
    const auto 原界 = *算.可取;
    for (auto [动, 到] : (由径 ? 径术 : 周术)) {
        if (动 != "九歸得" || !摘首(句, "九歸，得")) 须读(句, 动);
        if (动 == "自乘得") 算.自乘();
        else if (动 == "折半得") 算.乘(数(1,2));
        else if (动 == "開平方法除之，得") 算.开方();
        else if (动 == "以四十乘之，得") 算.乘(40);
        else if (动 == "九歸得") 算.乘(数(1,9));
        else if (动 == "九因得") 算.乘(9);
        else if (动 == "以四十除之，得") 算.乘(数(1,40));
        else if (动 == "加倍得") 算.乘(2);
        else throw std::logic_error("未识运算");
        文 书值 = 读至(句, 到);
        if (!算.验(书值)) {
            std::cout << "L" << 行 << " " << 动 << 书值 << "  与此前各句无共同取值\n";
            return false;
        }
    }
    须读(句, 内 ? "內" : "外");
    须读(句, 由径 ? "周。" : "徑。");
    须读(句, 内 == 由径 ? "就置所得為實，依後項乘除之。" : "周、徑互相求，即還原法也。");
    if (!句.empty()) throw std::runtime_error("术末有未读字句");
    auto 下 = 尘位(原界.下 * 算.系数, false);
    std::cout << "L" << 行 << (内 ? " 內" : " 外") << (由径 ? "徑求周" : "周求徑")
              << "  起数 " << 起数 << "  独算到尘 " << 下;
    auto 上 = 尘位(原界.上 * 算.系数, !原界.含上);
    if (上 != 下) std::cout << " 至 " << 上;
    std::cout << " 分  五步"
              << (算.用到末位余量 ? "相容（须计书载末位余量）" : "逐句合") << '\n';
    return true;
}
// 各术之外，再从通长独立约出两个起点。回到书例时仍从该例自己的起数开算。
bool 验通长(文 句, bool 内, size_t 行, std::string& 起数词) {
    须读(句, "先置黃鍾倍律通長");
    文 长文 = 读至(句, "為實，");
    须读(句, 内 ? "四十除之，得" : "九歸得");
    文 果文 = 读至(句, 内 ? "，是為內徑。" : "為其外周。");
    须读(句, "就置所得為實，依後項乘除之。");
    if (!句.empty()) throw std::runtime_error("通长末有未读字句");
    auto 长 = 读度数(长文);
    if (长.下 != 长.上) throw std::runtime_error("通长起数精度待核");
    数 果 = 长.下 / (内 ? 40 : 9);
    auto 书值 = 读度数(果文);
    bool 合 = 果 >= 书值.下 && (果 < 书值.上 || (果 == 书值.上 && 书值.含上));
    起数词 = 果文;
    std::cout << "L" << 行 << " 通長" << 长文 << (内 ? " → 內徑 " : " → 外周 ")
              << 果 << " 分  书载" << 果文 << (合 ? "  合" : "  有差") << '\n';
    return 合;
}

}

bool 验周径(std::istream& 书) {
    const std::array<文, 4> 起句{"周求徑術：置黃鍾倍律外周","徑求周術：置黃鍾倍律外徑",
                                "徑求周術：置黃鍾倍律內徑","周求徑術：置黃鍾倍律內周"};
    std::array<int, 4> 次数{};
    std::array<std::string,2> 起点{};
    std::array<int,2> 起点数{};
    std::string 句;
    bool 合 = true, 十进尺 = false, 总术 = false;
    for (size_t 行 = 1; std::getline(书, 句); ++行) {
        if (!句.empty() && 句.back() == '\r') 句.pop_back();
        if (句.find("此尺每寸十分，每分十厘，每厘十毫，每毫十絲，每絲十忽，每忽十微，每微十纖") != std::string::npos)
            十进尺 = true;
        if (句.find("周求徑者，置周全數，九因，四十除之，所得自乘，倍之為實，開平方法除之，得徑。徑求周者，置徑全數，自乘，半之為實，開平方法除之，所得四十乘之，九歸，得周。") == 0)
            总术 = true;
        if (句.find("先置黃鍾倍律通長") == 0) {
            bool 内 = 句.find("是為內徑") != std::string::npos;
            if (内 || 句.find("為其外周") != std::string::npos) {
                ++起点数[内];
                try {
                    if (!验通长(句, 内, 行, 起点[内])) 合 = false;
                } catch (const std::runtime_error& 错) {
                    throw std::runtime_error("L" + std::to_string(行) + " " + 错.what());
                }
            }
        }
        for (size_t i = 0; i < 起句.size(); ++i) {
            if (句.find(起句[i]) != 0) continue;
            ++次数[i];
            try {
                if (i == 0 || i == 2) {
                    文 算例 = 文(句).substr(起句[i].size());
                    if (读至(算例, "，") != 起点[i == 2]) throw std::runtime_error("算例起数与通长篇所载数词不合");
                }
                if (!验一术(句, i == 1 || i == 2, i >= 2, 行)) 合 = false;
            } catch (const std::runtime_error& 错) {
                throw std::runtime_error("L" + std::to_string(行) + " " + 错.what());
            }
        }
    }
    if (起点数 != std::array<int,2>{1,1}) throw std::runtime_error("缺通长两起点或重复记载");
    if (书.bad() || !十进尺 || !总术 || 次数 != std::array<int,4>{1,1,1,1})
        throw std::runtime_error("周径篇十进尺、总术或四道黄钟算例待核");
    return 合;
}
