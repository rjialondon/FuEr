#pragma once
#include <set>
#include "周径相求.hpp"
#include <array>
#include <utility>
#include <optional>

struct 书长 { std::int64_t 纤; bool 还元; };
书长 读书长(std::string_view 句);
std::string 寸数(std::int64_t 纤);

namespace 附耳律表 {
using 文 = std::string_view;
using 数 = mpq_class;

inline constexpr std::array<文,7> 表名{"外周","外徑","內徑","內周","麵冪","通長","實積"};
inline constexpr std::array<文,3> 类{"倍律","正律","半律"};
inline constexpr std::array<文,12> 律{"黃鍾","大呂","太蔟","夾鍾","姑洗","仲呂",
                                "蕤賓","林鍾","夷則","南呂","無射","應鍾"};

struct 载数 {
    size_t 行 = 0;
    std::string 字;
    std::optional<区间> 值;
};

struct 逐表 {
    std::array<载数,36> 书值;  // 第一项取首句起数，往后各项取前句书载得数。
    std::array<载数,35> 置数;  // 保留后句自己的写法，作第二路横验。
    std::array<std::optional<数>,35> 刊比;  // 各步原句的乘除文通过核读后才有值。
    size_t 句数 = 0, 递推合 = 0, 递推待核 = 0, 接数合 = 0;

    void 读句(文 句, size_t 列, size_t 行, 文 兆率 = {});
};

inline const std::array<数,4> 周径对内径平方比{数(1600,81),数(2),数(1),数(800,81)};
bool 核三组同律(const std::array<逐表,4>& 周径,const 逐表& 面积,const 逐表& 通,const 逐表& 积);
bool 相交(const 区间& 甲, const 区间& 乙);
using 十二数 = std::array<std::int64_t,12>;
mpz_class 独算整码(const 数& 首方, size_t i, bool 十二步减半, const mpz_class& 格尺);
inline constexpr std::array<文,5> 五音名{"宮","商","角","徵","羽"};
// 宫生徵，徵生商，商生羽，羽生角。
inline constexpr std::array<int,5> 五音律距{0,14%12,28%12,7,21%12};
struct 七音计数 { std::int64_t 总=0,均=0,音=0; };
bool 核射节与歌鼓(std::istream& 书);
bool 核操缦节奏(std::istream& 书);
bool 核乡饮乐次(std::istream& 书);
bool 核二南拟谱(std::istream& 书);
bool 核人舞舞谱(std::istream& 书);
bool 核舞佾(std::istream& 书);
bool 核初学诗乐(std::istream& 书);
bool 核四始旋宫(std::istream& 书,const 七音计数& 琴数);
bool 核四调韵脚(std::istream& 书);
using 瑟律位=std::array<int,25>;
using 定瑟字律=std::array<int,8>;
inline constexpr std::array<文,8> 瑟谱字{"尺","工","凡","合","四","一","勾","上"};
bool 核听瑟散声(std::istream& 书,const 瑟律位& 定后,const 定瑟字律& 字律);
bool 核笙定瑟(std::istream& 书,const 瑟律位& 内七,定瑟字律& 字律);
bool 核民间笛谱(std::istream& 书,const 定瑟字律& 字律);
struct 和笙组成 {
    std::int64_t 题簧, 正数, 半数, 引准弦, 引笙簧;
    int 半律位;
};
bool 核王朴律准(std::istream& 书,const 和笙组成& 和笙);
bool 核编钟四清(std::istream& 书);
bool 核御制乐章(std::istream& 书);
bool 核冷氏旋宫谱(std::istream& 书);
bool 核太庙叠字(std::istream& 书,文 首曲,文 次曲,const std::array<bool,12>& 次曲用律);
std::string 太常首曲词(std::istream& 书);
bool 核太常旧谱(std::istream& 书);
bool 核七品校尺(std::istream& 书);
bool 核旧管容积(std::istream& 书);
bool 核古今律差(std::istream& 书);
bool 核起度(std::istream& 书,const 数& 商尺,const 数& 周尺);
struct 篪折法 {
    std::set<数> 界;
    long 载界,侧;
    bool 合() const { return 界.count(数(1,2)) && static_cast<long>(界.size())==载界 && 载界==侧+1; }
};
篪折法 读篪折法(std::istream& 书,size_t& 行);
bool 核篪钱比量(std::istream& 书,long 夏钱);
bool 核大小埙(std::istream& 书);
bool 核蔡氏围径(std::istream& 书);
bool 核钱尺(std::istream& 书);
bool 核平衡(std::istream& 书);
struct 夏籥度量衡 { size_t 行; 数 长分,容合,重两; long 均数; };
夏籥度量衡 读夏籥度量衡(std::istream& 书);
bool 核黄钟倍正半(std::istream& 书,const 数& 一龠积方,long 龠黍);
bool 核周鬴(std::istream& 书,const std::array<long,3>& 器率,long 龠黍);
bool 核嘉量(std::istream& 书);
bool 核诸鼓(std::istream& 书);
bool 核定瑟(std::istream& 书,const std::array<int,7>& 子散,const std::array<int,7>& 午散,瑟律位& 内七);
inline constexpr std::array<文,7> 七声音名{"宮","商","角","中","徵","羽","和"};
using 七簧律位=std::array<int,7>;
inline constexpr std::array<文,7> 簧字{"上","尺","工","凡","合","四","一"};
bool 核七音琴(std::istream& 书,std::array<int,7>& 黄钟七声,七簧律位& 笙律,七音计数& 琴数,瑟律位& 内七,std::array<int,7>& 子散);
using 点笙十二对 = std::array<std::pair<int,int>,12>;
bool 核笙竽(std::istream& 书,const 七簧律位& 笙律,const 点笙十二对& 相协,和笙组成& 和笙);
bool 核琴徽相应(std::istream& 书,const std::array<std::array<int,7>,12>& 弦表,size_t& 行);
bool 核南风逐字(std::istream& 书,size_t& 行);
bool 核姜夔五调(std::istream& 书,const std::array<std::array<int,7>,12>& 表,
              const std::array<std::string,12>& 调名,size_t& 行);
bool 核六十调两格(std::istream& 书,const std::array<std::array<int,7>,12>& 弦表,size_t& 行);
bool 核三调定弦(std::istream& 书,const std::array<int,7>& 平,size_t& 行);
bool 核五音旋宫(std::istream& 书,std::array<int,7>& 平);
struct 京刊小分 { int 厘; 文 字样; size_t 行; };
using 京刊十二项=std::array<京刊小分,12>;
bool 核新旧律试验(std::istream& 书, const 京刊十二项& 京刊, 点笙十二对& 相协);
int 读书毫(文& 句);
bool 核朔余(std::istream& 书);
bool 核京氏短表(std::istream& 书, const 十二数& 正率, const 十二数& 斜纤, const 十二数& 纵纤, 京刊十二项& 京刊);
bool 核郑蔡九寸(std::istream& 书);
void 读淮南月序(文& 句, size_t 步);
bool 核淮南取分(std::istream& 书, const 十二数& 正率, 十二数& 旧表);
bool 核河图五声(std::istream& 书,const 十二数& 正率);
long 读五声数(文 字,long 上限=10000);
bool 核五声倍半(std::istream& 书,const 十二数& 旧表,const std::array<int,7>& 平,const std::array<int,7>& 子散);
bool 核审度五声(std::istream& 书, const 十二数& 旧表);
bool 核生钟分(std::istream& 书, const std::array<std::int64_t,12>& 正率);
bool 核纵黍(std::istream& 书, const 十二数& 正率, 十二数& 十进书纤);
struct 横黍步 { size_t 行; int 至; 数 全商纤; std::int64_t 书纤; };
using 横黍四路 = std::array<std::array<横黍步,12>,4>;
bool 核横黍四法(std::istream& 书, const 十二数& 正率, 横黍四路& 四路);
bool 核三黍换尺(const 横黍四路& 四路, const 十二数& 斜纤, const 十二数& 纵纤);
bool 核开方旁通(std::istream& 书, const std::array<std::int64_t,12>& 正率);
bool 核六栏立成(std::istream& 书, const std::array<逐表,4>& 周径, const 逐表& 幂,
               const 逐表& 长表, const 数& 首长, const 数& 首径);
bool 验长积(std::istream& 书, const 逐表& 面积, const std::array<逐表,4>& 周径);
}
