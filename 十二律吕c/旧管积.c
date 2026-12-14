#include "黍尺.h"
#include "尺法.h"
#include <string.h>

// 体积 = 长 × 内径² × 乘 / (4 × 除 × √2)。平方后用整数开方辨整与最近。
static void 算管积(尺比 长,尺比 径,unsigned long 乘,unsigned long 除,mpz_t 整,mpz_t 近) {
    mpq_t 方,径量;
    mpq_inits(方,径量,NULL);
    mpq_set_si(方,长.子,长.母); mpq_set_si(径量,径.子,径.母);
    mpq_mul(方,方,径量); mpq_mul(方,方,径量);
    乘比例(方,方,乘,除);
    mpq_div_2exp(方,方,2); mpq_mul(方,方,方); mpq_div_2exp(方,方,1);
    mpz_fdiv_q(整,mpq_numref(方),mpq_denref(方));
    mpz_sqrt(整,整);
    mpz_t 半格;
    mpz_init(半格); mpz_mul_ui(半格,整,2); mpz_add_ui(半格,半格,1); mpz_mul(半格,半格,半格);
    mpq_mul_2exp(方,方,2);
    mpz_set(近,整);
    if (mpq_cmp_z(方,半格)>=0) mpz_add_ui(近,近,1);
    mpz_clear(半格); mpq_clears(方,径量,NULL);
}
static int 一管(const 底稿 *书,字段 卷,const char *名,const char *首,const char *尾,unsigned long 乘,
    unsigned long 除,尺量 *长,尺量 *径) {
    字段 段,长文,径文;
    unsigned long 刊;
    if (!至(&卷,首,NULL)) return 2;
    size_t 行=行号(书,卷.首-strlen(首));
    if (!至(&卷,尾,&段) || !取(&段,"黃鍾長") || !至(&段,"，空徑",&长文) || !至(&段,"，積",&径文) ||
        !取亿数(&段,"分",&刊) || 段.首!=段.末 || !读分量(长文,长) || !读分量(径文,径) ||
        长->下.子<=0 || 径->下.子<=0) return 2;
    mpz_t 整,近;
    mpz_inits(整,近,NULL); 算管积(长->下,径->下,乘,除,整,近);
    bool 合=mpz_cmp_ui(整,刊)==0;
    gmp_printf("L%zu %s 长 %s 分，内径 %s 分，按卷二周径术算积，取整 %Zd，就近 %Zd，书积 %lu，取整%s。\n",
        行,名,印比(长->下).文,印比(径->下).文,整,近,刊,合?"合":"有差");
    mpz_clears(整,近,NULL);
    return !合;
}
static int 对外篇(const 底稿 *书,尺比 李长,尺比 李径) {
    字段 外,表,段;
    const char *首="李照律法。【筭以",*辨="蓋淮南太史公所謂黃鍾長";
    if (!圈段(书,"## 律吕精义·外篇卷一","## 律吕精义·外篇卷二",&外)) return 2;
    表=外;
    if (!至(&表,首,NULL)) return 2;
    size_t 表行=行号(书,表.首-strlen(首));
    unsigned long 表率,表寸,表径;
    if (!至(&表,"林鍾長",&段) || !取亿数(&段,"為率，度用太府尺。】黃鍾長",&表率) ||
        !取亿数(&段,"寸。【凡律，空內皆經",&表寸) || !取亿数(&段,"分。】",&表径) || 段.首!=段.末 ||
        !至(&外,辨,NULL) || !至(&外,"，其相去遠矣",&段)) return 2;
    段.首-=strlen(辨);
    bool 合=true,表合=false;
    mpz_t 积,表分;
    mpz_inits(积,表分,NULL);
    mpz_set_ui(表分,表寸); mpz_mul_ui(表分,表分,表率);
    int 退=2;
    for (int i=0;i<2;++i) {
        size_t 行=行号(书,段.首);
        unsigned long 称,进,例,载;
        if (!取(&段,i?"。照等所謂黃鍾長":辨) || !取亿数(&段,i?"寸者，依《漢志》以":"寸者，依古法以",&称) ||
            !取亿数(&段,"分為寸，",&进) || !取亿数(&段,"寸乃",&例) || !取亿数(&段,"分也",&载)) goto 收;
        mpz_set_ui(积,例); mpz_mul_ui(积,积,进);
        bool 此合=称==例 && mpz_cmp_ui(积,载)==0;
        合=合 && 此合;
        if (i) 表合=表寸==称 && 表率==进 && 李长.母==1 && mpz_cmp_si(表分,李长.子)==0 &&
            李径.母==1 && 表径==(unsigned long)李径.子;
        gmp_printf("L%zu %s 称 %lu 寸，例 %lu 寸 × %lu 分/寸 = %Zd 分，书载 %lu 分，%s。\n",
            行,i?"李照等":"淮南太史公",称,例,进,积,载,此合?"合":"有差");
    }
    if (段.首!=段.末) goto 收;
    gmp_printf("L%zu 李照律表 %lu 寸 × %lu = %Zd 分，径 %lu 分；与外篇寸法及卷五长径%s。\n",
        表行,表寸,表率,表分,表径,表合?"合":"有差");
    退=!(合 && 表合);
收:
    mpz_clears(积,表分,NULL);
    return 退;
}
int 旧管积(const 底稿 *书) {
    字段 二,五;
    unsigned long 乘,除;
    if (!圈段(书,"## 律吕精义·内篇卷二","## 律吕精义·内篇卷三",&二) ||
        !至(&二,"徑求周者，置徑全數，自乘，半之為實，開平方法除之，所得",NULL) || !取亿数(&二,"乘之，",&乘) ||
        !取亿数(&二,"歸，得周。",&除) || !圈段(书,"## 律吕精义·内篇卷五","## 律吕精义·内篇卷六",&五)) return 2;
    尺量 李长,李径,冷长,冷径;
    int 李=一管(书,五,"李照等·太府尺","宋李照範鎮魏漢津所定律，大率依宋太府尺。","，聲比古黃鍾",乘,除,&李长,&李径);
    int 冷=李==2?2:一管(书,五,"冷谦·营造尺","國初冷謙所定律，用今工部營造尺。","，比古黃鍾",乘,除,&冷长,&冷径);
    int 外=冷==2?2:对外篇(书,李长.下,李径.下);
    if (外==2) { fputs("旧管尺寸、体积或寸法引文待核\n",stderr); return 2; }
    return 李 || 冷 || 外;
}
