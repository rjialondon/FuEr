#pragma once
#include <istream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace 附耳律表 {
struct 书行 { size_t 号; std::string 字; };

// 长度标题和算句在底稿中有时同一行，有时另起一行。以字句分段，留行号供回查。
struct 连文 {
    std::string 字;
    std::vector<std::pair<size_t,size_t>> 段尾;
    连文() = default;
    void 添行(size_t 行, std::string_view 此行) {
        字+=此行;
        段尾.emplace_back(字.size(),行);
    }
    explicit 连文(const std::vector<书行>& 各行) {
        for (const auto& 此行 : 各行) {
            添行(此行.号,此行.字);
        }
    }
    size_t 行号(std::string_view 余) const {
        size_t 偏移=字.size()-余.size();
        for (auto [尾,号] : 段尾) if (偏移<尾) return 号;
        return 段尾.empty()?0:段尾.back().second;
    }
};

inline 连文 读表段(std::istream& 书, std::string_view 首, std::string_view 尾) {
    连文 段;
    std::string 字;
    // 每次从底稿起头查段，各卷共用同一套实物行号。
    书.clear(); 书.seekg(0);
    for (size_t 行=1;std::getline(书,字);++行) {
        if (!字.empty() && 字.back()=='\r') 字.pop_back();
        std::string_view 句=字;
        if (段.字.empty()) {
            auto 位=句.find(首);
            if (位==std::string_view::npos) continue;
            句.remove_prefix(位);
        }
        auto 位=句.find(尾);
        段.添行(行,句.substr(0,位));
        if (位!=std::string_view::npos) return 段;
    }
    throw std::runtime_error("短表起讫待核："+std::string(首));
}

}
