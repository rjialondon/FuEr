#include "黍尺.h"
#include "谱文.h"
#include <limits.h>
#include <string.h>

static const unsigned long 十亿=1000000000UL,九尺=43046721UL,十尺=81000000UL;
static bool 同位(const unsigned long a[8],const unsigned long b[8]) {
    for (int i=0;i<8;++i) if (a[i]!=b[i]) return false;
    return true;
}
static unsigned long 九因(unsigned long 率,unsigned long 列[8]) {
    unsigned long 余=率;
    for (int i=0;i<8;++i) {
        unsigned long 积=余*9;
        列[i]=积/十亿;
        余=积%十亿;
    }
    return 余;
}
static void 印余(unsigned long 余) {
    mpq_t 分;
    mpq_init(分); mpq_set_ui(分,余,十亿); mpq_canonicalize(分);
    gmp_printf("%Qd",分);
    mpq_clear(分);
}
static bool 九进初句(字段 *卷) {
    if (!取(卷,"例曰：此法")) return false;
    for (int i=0;i<7;++i)
        if ((i && !取(卷,"，")) || !取(卷,"每") || !取(卷,尺位[i]) || !取(卷,"九") || !取(卷,尺位[i+1])) return false;
    if (!取(卷,"。皆以九為法，故與十不同。") ||
        !取(卷,"算盤首位為寸位，第二位為分位，第三位為厘位，第四位為毫位，第五位為絲位，第六位為忽位，第七位微位，第八位為纖位。")) return false;
    for (int i=0;i<8;++i)
        if (!取(卷,i?"，又九因至":"初九因至") || !取(卷,尺位[i]) || !取(卷,"位住")) return false;
    return 取(卷,"。雲至分位者，不許至寸位，雲至厘位者，不許至分位。餘仿此。");
}
// 十进非整黄钟至多八个数字，两侧交叉乘积均可用 64 位表示。
static bool 同尺区间(uint64_t 十纤,uint64_t 九纤) {
    if (十纤>=十尺) return false;
    return 十纤*九尺<(九纤+1)*十尺 && 九纤*十尺<(十纤+1)*九尺;
}
static bool 核半律(字段 *卷,unsigned long 黄率,bool *吻) {
    unsigned long 题[8],载[8],算[8],半率;
    if (!取(卷,"黃鍾半律長") || !读八位(卷,9,true,题) || !取(卷,"。新法置黃鍾半率") ||
        !取亿数(卷,"為實，八因九歸，億約為寸，得",&半率) || !读八位(卷,9,false,载) ||
        !取(卷,"，為黃鍾半律。") || 卷->首!=卷->末) return false;
    unsigned long 余=九因(半率,算);
    mpq_t 商;
    mpq_init(商); mpq_set_ui(商,半率,900000000UL); 乘比例(商,商,80000000,1);
    bool 合=半率*2==黄率 && 同位(题,算) && 同位(载,算) && 对刊纤(商,合八位(载,10),false);
    unsigned long 已列=合八位(算,9);
    mpq_set_ui(商,余,十亿);
    mpq_canonicalize(商);
    mpz_addmul_ui(mpq_numref(商),mpq_denref(商),已列);
    mpq_mul_2exp(商,商,1);
    bool 还=mpq_cmp_ui(商,九尺,1)==0;
    mpq_clear(商);
    printf("黄钟半律：九进八位对题长、总句与八因九归字位%s，九因至纤余 %lu/%lu 纤\n",合?"合":"有差",余,十亿);
    printf("黄钟半律：已列 %lu 纤，加余 ",已列);
    印余(余);
    printf(" 纤；倍之还整黄钟%s\n",还?"合":"有差");
    *吻=合 && 还;
    return true;
}
int 九寸(const 底稿 *书) {
    unsigned long 表[13],十进刊[13];
    黍例 纵[12];
    if (!正律表(书,表) || !读黍例(书,纵黍,纵)) { fputs("九寸缺密率表或纵黍算例\n",stderr); return 2; }
    int 十进合=核斜纵(纵黍,纵,表,十进刊),折半=0;
    if (十进合<0) { fputs("纵黍置率待核\n",stderr); return 2; }
    for (int i=0;i<12;++i) 折半+=纵[i].半;
    printf("纵黍八十一分：%d/12 合，折半退位 %d 次\n",十进合,折半);
    字段 卷;
    if (!圈段(书,黍题[3],"謹按：約十為九主意",&卷)) { fputs("九寸缺题或尾注\n",stderr); return 2; }
    unsigned long 黄率,寸;
    if (!取(&卷,"縱黍八十一分作九寸律，依新法算。") || !九进初句(&卷) ||
        !取(&卷,"黃鍾長九寸新法置黃鍾之率") || !取亿数(&卷,"為實，九因至寸位住，得",&黄率) ||
        !取亿数(&卷,"寸，為黃鍾。",&寸)) goto 缺;
    bool 黄合=黄率==表[0] && 寸==9 && 黄率==十亿;
    int 两尺合=黄合 && 十进刊[0]==十尺,步合=0,题合=0,总合=0,率合=0,名合=0,还率合=0;
    for (int i=1;i<12;++i) {
        size_t 行=行号(书,卷.首);
        字段 名;
        unsigned long 题[8],率,算[8],载[8];
        if (!至(&卷,"長",&名) || !读八位(&卷,9,true,题)) goto 缺;
        if (同词(名,律名[i])) ++名合;
        else printf("L%zu 题名「%.*s」，算句所列「%s」\n",行,(int)(名.末-名.首),名.首,律名[i]);
        行=行号(书,卷.首);
        if (!取(&卷,"新法置") || !取(&卷,律名[i]) || !取(&卷,"之率") || !取亿数(&卷,"為實，",&率)) goto 缺;
        unsigned long 余=九因(率,算);
        for (int k=0;k<8;++k) {
            if ((k && !取(&卷,"；") && !取(&卷,"，")) || !取(&卷,k?"又九因至":"初九因至") ||
                !取(&卷,尺位[k]) || !取(&卷,"位住，得")) goto 缺;
            int d=取名(&卷,数字,9);
            if (d<0) { fprintf(stderr,"L%zu 九进位数字须为○至八\n",行号(书,卷.首)); return 2; }
            if (!取(&卷,尺位[k])) goto 缺;
            if (算[k]==(unsigned)d) ++步合;
            else printf("L%zu %s 九因至%s算 %lu，书 %d\n",行,律名[i],尺位[k],算[k],d);
        }
        if (!取(&卷,"。凡九因八遍，共得") || !读八位(&卷,9,false,载) ||
            !取(&卷,"，為") || !取(&卷,律名[i]) || !取(&卷,"。")) goto 缺;
        bool 题同=同位(题,算),总同=同位(载,算),率同=率==表[i];
        题合+=题同; 总合+=总同; 率合+=率同;
        if (!题同 || !总同 || !率同) printf("L%zu %s 九因题长、总句或置率待核\n",行,律名[i]);
        unsigned long 书纤=合八位(载,9);
        if (同尺区间(十进刊[i],书纤)) ++两尺合;
        else printf("L%zu %s 两种书长同归黄钟，末位区间无交\n",行,律名[i]);
        printf("L%zu %s 纤以下余 ",行,律名[i]); 印余(余); puts(" 纤");
        uint64_t 起=(uint64_t)书纤*十亿;
        unsigned long 下=(起+九尺-1)/九尺,上=(起+十亿-1)/九尺;
        bool 还率=起+余==(uint64_t)表[i]*九尺;
        还率合+=还率;
        printf("L%zu %s 八位总句可容整数置率 [%lu,%lu]，加本句所算余数还正率表%s\n",行,律名[i],下,上,还率?"合":"有差");
    }
    printf("纵黍九寸：黄钟整寸%s，逐位九因 %d/88，题长 %d/11，总句 %d/11，置率对表 %d/11，题名 %d/11\n",
           黄合?"合":"有差",步合,题合,总合,率合,名合);
    bool 半合;
    if (!核半律(&卷,表[0],&半合)) goto 缺;
    printf("两种书长同归黄钟：整量或末位区间相容 %d/12\n",两尺合);
    printf("八位总句加本句余数反核正率表 %d/11\n",还率合);
    return !(还率合==11 && 黄合 && 半合 && 十进合==12 && 两尺合==12 && 步合==88 && 题合==11 && 总合==11 && 率合==11 && 名合==11);
缺:
    fprintf(stderr,"L%zu 九寸原句应有相应单位、位数和进位约定\n",行号(书,卷.首));
    return 2;
}
