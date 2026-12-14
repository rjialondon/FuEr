#include "律管.h"
#include "黍尺.h"
#include <limits.h>
#include <string.h>

static bool 百进组(字段 字,long *值) {
    int 高=取名(&字,数字,10);
    if (高==0) {
        int 低=取名(&字,数字,10);
        if (低<0 || 字.首!=字.末) return false;
        *值=低; return true;
    }
    if (!取(&字,"十")) return false;
    int 低=取名(&字,数字,10);
    if (低==0 || 字.首!=字.末) return false;
    *值=10*(高<0?1:高)+(低<0?0:低); return true;
}
bool 读平方分(字段 字,尺量 *量,字段 *错字,const char **因) {
    static const char *const 位[]={"分","厘","毫","絲","忽"};
    static const char *const 缺[]={"面积缺分位","面积缺厘位","面积缺毫位","面积缺絲位","面积缺忽位"};
    static const char *const 错[]={"面积分数待核","面积厘的两位数待核","面积毫的两位数待核","面积絲的两位数待核","面积忽的两位数待核"};
    字段 文=字;
    long 码=0,格=1;
    for (int i=0;i<5;++i) {
        字段 组; long 数;
        if (!至(&文,位[i],&组) || 组.首==组.末) { *因=缺[i]; *错字=字; return false; }
        if (!i) {
            unsigned long 整=0;
            if (!同词(组,"○") && (!亿数(组,&整) || 整>LONG_MAX)) { *因=错[i]; *错字=组; return false; }
            数=(long)整;
        } else {
            if (!百进组(组,&数)) { *因=错[i]; *错字=组; return false; }
            格*=100;
        }
        if (码>(LONG_MAX-数)/100) { *因="面积超出可收刊位"; *错字=字; return false; }
        码=100*码+数;
        if (组.末-组.首>=3 && !memcmp(组.末-3,"十",3)) 取(&文,"○");
        if (文.首==文.末) {
            量->下=分比(码,格); 量->宽=分比(i?1:0,格); return true;
        }
    }
    *因="面积忽位之后仍有余字"; *错字=文; return false;
}
static int 长率步(const 管表 *面,const 刊界 *率,bool 逐行) {
    刊界 甲,乙; 开界(&甲); 开界(&乙); mpq_t 一; mpq_init(一); mpq_set_ui(一,1,1);
    int 合=0;
    for (int i=0;i<35;++i) {
        const 管值 *置=&面->置[i],*得=&面->得[i+1];
        if (置->可读 && 得->可读) {
            量入界(&甲,置->数,1,一); 量入界(&乙,得->数,1,一); 界相乘(&乙,率);
            if (交界(&甲,&乙)) { ++合; continue; }
        }
        if (逐行) printf("L%zu 另取积算长率仍有差\n",置->行);
    }
    收界(&甲); 收界(&乙); mpq_clear(一); return 合;
}
static int 长率复算(const 底稿 *书,const 管表 *面) {
    const char *题="右乃無射倍律積算【置無射倍律積算進一位為實，以應鍾倍律積算為法除之，得應鍾。】";
    字段 段={书->文,书->文+strlen(书->文)},字;
    if (!至(&段,题,NULL) || strstr(段.首,题) || !至(&段,"右乃應鍾倍律積算",&字)) { fputs("卷一应钟积算长率缺失或重出\n",stderr); return 2; }
    size_t 行=行号(书,字.首);
    if (!取(&字,"一") || 字.首==字.末) { fputs("应钟长率缺整数一或尾数\n",stderr); return 2; }
    mpz_t 码,格; mpz_inits(码,格,NULL); mpz_set_ui(码,1); mpz_set_ui(格,1);
    刊界 率; 开界(&率);
    size_t 位=0,首合=0; bool 曾合=false; int 前合=0,上次=0,足=0,退=2;
    while (true) {
        mpq_set_num(率.下,码); mpq_set_den(率.下,格); mpq_canonicalize(率.下);
        mpq_set(率.上,率.下); 率.含上=true;
        足=长率步(面,&率,false);
        if (!曾合 && 足==35) { 曾合=true; 首合=位; 前合=上次; }
        上次=足;
        if (字.首==字.末) break;
        int d=取名(&字,数字,10);
        if (d<0) { fputs("应钟积算长率有异字\n",stderr); goto 收; }
        mpz_mul_ui(码,码,10); mpz_add_ui(码,码,(unsigned)d); mpz_mul_ui(格,格,10); ++位;
    }
    mpz_add_ui(码,码,1); mpq_set_num(率.上,码); mpq_set_den(率.上,格); mpq_canonicalize(率.上); 率.含上=false;
    int 长合=长率步(面,&率,true);
    printf("另取 L%zu 应钟倍律长率试算 %d/35 相容（含除数异字句）\n",行,长合);
    printf("附算 长率舍到小数后逐位作定数，原刊尾数 %zu 位",位);
    if (曾合) {
        if (首合) printf("，前一位只合 %d/35",前合);
        printf("，首次三十五步全合在第 %zu 位",首合);
    } else fputs("，无一档三十五步全合",stdout);
    printf("；足位 %d/35\n",足); 退=长合!=35;
收:
    收界(&率); mpz_clears(码,格,NULL); return 退;
}
static bool 仿六术(const 管表 *径,const 管表 *周,const 管表 *面) {
    mpq_t 一,半,四归,径比,周比,乘;
    mpq_inits(一,半,四归,径比,周比,乘,NULL);
    mpq_set_ui(一,1,1); mpq_set_ui(半,1,2); mpq_set_ui(四归,1,4); mpq_set_ui(径比,50,81);
    mpq_set_ui(乘,9,40); mpq_mul(乘,乘,乘); mpq_mul(乘,乘,乘); mpq_mul(周比,乘,径比); mpq_mul_2exp(周比,周比,2);
    刊界 幂方,幂,甲,乙; 开界(&幂方); 开界(&幂); 开界(&甲); 开界(&乙);
    int 径合=0,各合[6]={0};
    for (int i=0;i<36;++i) {
        const 管值 *径项=&径->得[i],*周项=&周->得[i],*幂项=&面->得[i];
        bool 径幂=false,周幂=false;
        if (幂项->可读) {
            量入界(&幂方,幂项->数,2,一);
            if (径项->可读) { 量入界(&甲,径项->数,4,径比); 径幂=交界(&甲,&幂方); }
            if (周项->可读) { 量入界(&甲,周项->数,4,周比); 周幂=交界(&甲,&幂方); }
        }
        if (径幂) ++径合;
        else printf("%s%s 径幂待核 L%zu「%.*s」 L%zu「%.*s」\n",管部名[i/12],律名[i%12],径项->行,印段(径项->字),幂项->行,印段(幂项->字));
        if (!i) continue;
        各合[0]+=周幂; 各合[1]+=周幂; 各合[2]+=径幂; 各合[3]+=径幂;
        if (!周项->可读 || !径项->可读 || !幂项->可读) continue;
        量入界(&幂,幂项->数,1,一);
        量入界(&甲,周项->数,1,四归); 量入界(&乙,径项->数,1,一); 界相乘(&甲,&乙); 各合[4]+=交界(&甲,&幂);
        量入界(&甲,周项->数,1,半); 量入界(&乙,径项->数,1,半); 界相乘(&甲,&乙); 各合[5]+=交界(&甲,&幂);
    }
    printf("内径与面积同位共解 %d/36\n大吕以下三十五律据得数仿六术，各术末数相容",径合);
    bool 全合=径合==36;
    for (int i=0;i<6;++i) { printf(" %d/35",各合[i]); if (各合[i]!=35) 全合=false; }
    puts("（正反算同一关系；无逐步书值）");
    收界(&幂方); 收界(&幂); 收界(&甲); 收界(&乙); mpq_clears(一,半,四归,径比,周比,乘,NULL);
    return 全合;
}
int 面幂(const 底稿 *书) {
    字段 卷; 管表 表[5],面;
    if (!圈段(书,"## 律吕精义·内篇卷二","## 律吕精义·内篇卷三",&卷)) { fputs("缺卷二\n",stderr); return 2; }
    if (读管表(书,卷,(1u<<3)|(1u<<4),表)==2) return 2;
    int 退=读面积表(书,&面); if (退==2) return 2;
    int 长=长率复算(书,&面); if (长==2) return 2;
    return 退 | 长 | !仿六术(&表[3],&表[4],&面);
}
