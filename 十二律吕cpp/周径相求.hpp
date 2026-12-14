#pragma once
#include <gmpxx.h>
#include <cstdint>
#include <iosfwd>
#include <string_view>
#include <string>

// 共用字句读取，遇到缺句即报告。
void 须读(std::string_view&, std::string_view);
std::string_view 读至(std::string_view&, std::string_view);
int 读数字(std::string_view&);
bool 摘首(std::string_view&, std::string_view);

bool 验周径(std::istream& 书);

// 度数统一用分。细数按书载末位舍尾，整数及半数作为定数。
struct 区间 {
    mpq_class 下, 上;
    bool 含上;
};

区间 读度数(std::string_view 原);
std::int64_t 读率(std::string_view 句, std::int64_t 上限 = 1000000000);
区间 读幂(std::string_view 原);
bool 验四表(std::istream& 书, bool 连验幂表);
bool 验幂(std::istream& 书);

区间 读列位(long 整部, std::string_view 尾);

区间 读实积(std::string_view 原);
mpq_class 十兆比(std::string_view 率);
bool 核实积起句(std::string_view 句, std::string& 载积, std::string& 通长, 区间& 乘积, std::size_t 行);

区间 续尾数(const 区间& 主, std::string_view 尾文);
区间 读平方寸长数(std::string_view 句);
区间 读立方寸长数(std::string_view 句);

区间 读兆数(std::string_view 率);
