#include "律表.hpp"
#include <iostream>
#include <stdexcept>

namespace 附耳律表 {
namespace {
struct 栏 {
    size_t 列, 组;
    文 位头;
    文 同栏注;
};
constexpr std::array<栏,14> 栏次{{
    {5,0,"（尺寸分）",""},{5,1,"（尺寸分）",""},{5,2,"（寸分）",""},
    {0,0,"（寸分）",""},{3,0,"（寸分）","【與正律外周同】"},
    {3,1,"（寸分）","【與半律外周同】"},{3,2,"（分）",""},
    {1,0,"（分）",""},{2,0,"（分）","【與正律外徑同】"},
    {2,1,"（分）","【與半律外徑同】"},{2,2,"（分）",""},
    {4,0,"（分）",""},{4,1,"",""},{4,2,"",""}
}};

class 表文 {
    std::istream& 书;
    std::string 行字;
    文 余;
public:
    size_t 行 = 0;
    explicit 表文(std::istream& 输入) : 书(输入) {
        constexpr 文 表头 = "新法倍、正、半律，通長、周、徑、冪、積，算率立成。";
        while (换行()) if (摘首(余,表头)) return;
        throw std::runtime_error("未见算率立成表头");
    }
    bool 换行() {
        if (!std::getline(书,行字)) return false;
        if (!行字.empty() && 行字.back() == '\r') 行字.pop_back();
        ++行;
        余 = 行字;
        return true;
    }
    void 续行() {
        while (余.empty()) if (!换行()) throw std::runtime_error("立成表提前收卷");
    }
    void 读(文 字) {
        if (字.empty()) return;
        续行();
        if (!摘首(余,字)) throw std::runtime_error("L" + std::to_string(行) + " 立成应有 " + std::string(字));
    }
    mpz_class 读十八位() {
        mpz_class 格 = 0;
        for (int j=0; j<18; ++j) {
            int 字 = 读数字(余);
            if (字 < 0) throw std::runtime_error("L" + std::to_string(行) + " 立成数词不足十八位或遇异字");
            格 = 格*10 + 字;
        }
        文 试 = 余;
        if (读数字(试) >= 0) throw std::runtime_error("L" + std::to_string(行) + " 立成数词多于十八位");
        return 格;
    }
};

数 方(const 数& x, unsigned n) {
    数 y;
    mpz_pow_ui(y.get_num_mpz_t(),x.get_num_mpz_t(),n);
    mpz_pow_ui(y.get_den_mpz_t(),x.get_den_mpz_t(),n);
    return y;
}

}

// 通长和面积十二律减半，周、径的平方十二律减半。以有理数比较二十四次方。
// 将本单位的精确值乘格尺，再舍尾。卷三的格尺为十的十五次方，造管表按整毫取一。
mpz_class 独算整码(const 数& 首方, size_t i, bool 十二步减半, const mpz_class& 格尺) {
    数 目标 = 方(首方,12) * 方(数(格尺),24);
    目标 /= mpz_class(1) << (i * (十二步减半 ? 2 : 1));
    mpz_class 商 = 目标.get_num() / 目标.get_den(), 根;
    mpz_root(根.get_mpz_t(),商.get_mpz_t(),24);
    return 根;
}

namespace {
struct 统计 { unsigned 前 = 0, 后 = 0, 直推 = 0, 总 = 0; };
}

bool 核六栏立成(std::istream& 书, const std::array<逐表,4>& 周径, const 逐表& 幂,
              const 逐表& 长表, const 数& 首长, const 数& 首径) {
    表文 文本(书);
    const std::array<const 逐表*,6> 短表{&周径[0],&周径[1],&周径[2],&周径[3],&幂,&长表};
    const 数 径方 = 首径 * 首径;
    const std::array<数,6> 首方{方(首长 / 9,2),数(2 * 径方),径方,数(径方 * 数(800,81)),
                                 数(径方 * 径方 * 数(50,81)),方(首长,2)};
    const mpz_class 格尺("1000000000000000");
    std::array<统计,6> 账{};
    unsigned 刊合 = 0, 刊格 = 0;
    for (const auto& 栏 : 栏次) {
        文本.读(std::string(类[栏.组]) + std::string(表名[栏.列]) + "：");
        文本.读(栏.位头);
        for (size_t n=0; n<12; ++n) {
            文本.读(律[n]);
            auto 码 = 文本.读十八位();
            const size_t 行 = 文本.行;
            if (n == 0) 文本.读(栏.同栏注);
            数 下(码,格尺); 下.canonicalize();
            数 上(码+1,格尺); 上.canonicalize();
            区间 格{下,上,false};
            auto 验 = [&](size_t 列, size_t 组) {
                size_t i = 组*12+n;
                const auto& 前 = 短表[列]->书值[i];
                const auto& 后 = i<35 ? 短表[列]->置数[i] : 前;
                auto& 记 = 账[列];
                ++记.总;
                auto 核短 = [&](const 载数& 短, const char* 读法, unsigned& 合数) {
                    if (短.值 && 相交(*短.值,格)) { ++合数; return; }
                    std::cout << "L" << 行 << " " << 类[组] << 律[n] << 表名[列] << " 对" << 读法
                              << " L" << 短.行 << "「" << 短.字 << "」" << (短.值 ? "有差" : "缺读") << '\n';
                };
                核短(前,"前句",记.前);
                核短(后,"后句",记.后);
                mpz_class 算码 = 独算整码(首方[列],i,列>=4,格尺);
                if (算码 == 码) ++记.直推;
                else std::cout << "L" << 行 << " " << 类[组] << 律[n] << 表名[列]
                               << " 立成与独算相差 " << 码-算码 << " 个末位单位（刊减算）\n";
                return 算码 == 码;
            };
            ++刊格;
            刊合 += 验(栏.列,栏.组);
            if (!栏.同栏注.empty()) 验(栏.列 == 3 ? 0 : 1,栏.组+1);
        }
    }
    文本.读("倍律實積：");
    bool 合 = true;
    for (size_t j=0; j<账.size(); ++j) {
        const auto& t = 账[j];
        if (t.总 != 36) throw std::logic_error("立成栏位未齐");
        std::cout << 表名[j] << "立成：前句 " << t.前 << "/36，后句 " << t.后
                  << "/36，独算 " << t.直推 << "/36\n";
        合 = 合 && t.前 == 36 && t.后 == 36 && t.直推 == 36;
    }
    std::cout << "六栏立成实刊 " << 刊格 << " 格，独算舍尾相合 " << 刊合 << "/" << 刊格 << '\n';
    return 合;
}
}
