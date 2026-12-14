#include "黍尺.h"

// 书中用同一余日分子，更换分母。保留未约的原分母，回对积实与纵黍长。
typedef struct { unsigned long 子,母,刊; } 刻例;
typedef struct {
    unsigned long 进,长,纵分,乘,被乘,积,日,复母,复长,复积;
    刻例 古,闳,假;
} 朔例;
static bool 取刻(字段 *句,const char *算句,刻例 *例) {
    return 取亿数(句,"分之",&例->母) && 取亿数(句,算句,&例->子) && 取亿数(句,"刻有奇。",&例->刊);
}
static bool 取朔(const 底稿 *书,朔例 *例) {
    字段 卷,句;
    if (!圈段(书,"## 律吕精义·内篇卷四","## 律吕精义·内篇卷五",&卷) ||
        !至(&卷,"論曰：古人算律之妙",NULL) || !至(&卷,"淮南子、太史公、落下閎此三人",&句)) return false;
    if (!至(&句,"一以縱黍之長為分，",NULL) || !取亿数(&句,"分為寸，",&例->进) ||
        !取亿数(&句,"寸為黃鍾，凡",&例->长) || !取亿数(&句,"分，",&例->纵分) ||
        !至(&句,"至歆則又以",NULL) || !取亿数(&句,"分乘",&例->乘) || !取亿数(&句,"分，得",&例->被乘) ||
        !取亿数(&句,"分，命為黃鍾積實",&例->积) || !至(&句,"夫古曆法以",NULL) ||
        !取亿数(&句,"日，",&例->日) || !取刻(&句,"為朔餘算法，除之得",&例->古) ||
        !取(&句,"落下閎以") || !取刻(&句,"為朔餘算法，除之亦得",&例->闳) || !取(&句,"若以")) return false;
    例->假.子=例->闳.子;
    return 取亿数(&句,"為法除之，止得",&例->假.母) && 取亿数(&句,"刻有奇，不滿朔餘之數。",&例->假.刊) &&
        取(&句,"是閎曆以") && 取亿数(&句,"分為法，取象黃鍾一龠之長，非謂積實也。則黃鍾決無長",&例->复母) &&
        取亿数(&句,"分、積",&例->复长) && 取亿数(&句,"分之理矣。",&例->复积) && 句.首==句.末;
}
static const char *判(bool 合) { return 合?"合":"有差"; }
static bool 积合(unsigned long 甲,unsigned long 乙,unsigned long 积) {
    return 甲 && 积/甲==乙 && 积%甲==0;
}
static bool 核刻(const char *名,刻例 例,mpz_t 下,mpz_t 上) {
    mpz_t 整,暂;
    mpq_t 余;
    mpz_inits(整,暂,NULL);
    mpq_init(余);
    mpz_set_ui(暂,例.子);
    mpz_mul_ui(暂,暂,100);
    mpz_fdiv_q_ui(整,暂,例.母);
    mpq_set_ui(余,mpz_fdiv_ui(暂,例.母),例.母);
    mpq_canonicalize(余);
    bool 合=mpz_cmp_ui(整,例.刊)==0 && mpq_sgn(余)>0;
    gmp_printf("%s %lu/%lu 日，折 %Zd 刻余 %Qd 刻；书载 %lu 刻有奇%s\n",名,例.子,例.母,整,余,例.刊,判(合));
    // 「有奇」使两端皆开。求相容的整数日刻后，三例取交集。
    mpz_set_ui(暂,例.刊);
    mpz_mul_ui(暂,暂,例.母);
    mpz_fdiv_q_ui(整,暂,例.子);
    mpz_add_ui(整,整,1);
    if (mpz_cmp(整,下)>0) mpz_set(下,整);
    mpz_add_ui(暂,暂,例.母);
    mpz_sub_ui(暂,暂,1);
    mpz_fdiv_q_ui(整,暂,例.子);
    if (mpz_sgn(上)<0 || mpz_cmp(整,上)<0) mpz_set(上,整);
    mpz_clears(整,暂,NULL);
    mpq_clear(余);
    return 合;
}
int 朔余(const 底稿 *书) {
    朔例 例;
    if (!取朔(书,&例)) { fputs("卷四朔余原句或正数待核\n",stderr); return 2; }
    if (例.古.子>=例.古.母 || 例.闳.子>=例.闳.母 || 例.假.子>=例.假.母) {
        fputs("朔余须小于一日\n",stderr); return 2;
    }
    bool 接=积合(例.进,例.长,例.纵分) && 例.纵分==例.闳.母 && 例.闳.母==例.复母 &&
        例.乘==例.进 && 例.被乘==例.复长 && 积合(例.乘,例.被乘,例.积) && 例.积==例.假.母 && 例.积==例.复积;
    mpz_t 下,上,叉差;
    mpz_inits(下,上,叉差,NULL);
    mpz_set_si(上,-1);
    bool 合=核刻("古历朔余",例.古,下,上);
    合=核刻("落下闳朔余",例.闳,下,上) && 合;
    合=核刻("改以积实为法",例.假,下,上) && 合;
    if (mpz_cmp(下,上)<=0) gmp_printf("仅由三句整刻及有奇，日刻整数范围 %Zd 至 %Zd\n",下,上);
    else puts("三句整刻及有奇没有共同日刻");
    mpq_t 周髀,汉志,古,闳,全,日;
    mpq_inits(周髀,汉志,古,闳,全,日,NULL);
    mpq_set_ui(周髀,(365*4+1)*19,4*(12*19+7)); mpq_canonicalize(周髀);
    mpq_set_ui(汉志,2392,81); mpq_canonicalize(汉志);
    mpq_set_ui(古,例.古.子,例.古.母); mpq_canonicalize(古);
    mpq_set_ui(闳,例.闳.子,例.闳.母); mpq_canonicalize(闳);
    mpq_set_ui(日,例.日,1);
    mpq_add(全,日,古);
    bool 古合=mpq_equal(全,周髀);
    mpq_add(全,日,闳);
    bool 闳合=mpq_equal(全,汉志) && 例.闳.母==81;
    gmp_printf("周髀岁日除岁月 %Qd 日，与古历%s；汉志月法除日法 %Qd 日，与闳法%s\n",周髀,判(古合),汉志,判(闳合));
    mpq_sub(全,闳,古);
    gmp_printf("闳法减古历 %Qd 日；纵黍长数与积实分母回查%s\n",全,判(接));
    mpz_mul(叉差,mpq_numref(闳),mpq_denref(古));
    mpz_submul(叉差,mpq_numref(古),mpq_denref(闳));
    if (mpz_cmpabs_ui(叉差,1)==0) {
        mpz_add(mpq_numref(全),mpq_numref(古),mpq_numref(闳));
        mpz_add(mpq_denref(全),mpq_denref(古),mpq_denref(闳));
        gmp_printf("附算 两朔余之间的正分数，最小分母 %Zd，取 %Qd 日\n",mpq_denref(全),全);
    }
    mpq_clears(周髀,汉志,古,闳,全,日,NULL);
    mpz_clears(下,上,叉差,NULL);
    return !(合 && 接 && 古合 && 闳合);
}
