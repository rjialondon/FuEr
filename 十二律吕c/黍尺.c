#include "黍尺.h"
#include "谱文.h"
#include <limits.h>
#include <stdlib.h>
#include <string.h>

const char *const 黍题[]={"橫黍百分律，依新法算。黃鍾長十寸",
    "以上橫黍百分之律，依新密率四法算竟。斜黍九十分律，依新法算。黃鍾長九寸【每寸十分，餘律做此。】",
    "縱黍八十一分律，依新法算。黃鍾長八寸一分",
    "以上斜黍九十分律，及縱黍八十一分律，各具四法。今載其一，餘三法皆仿此，故不悉載。"};
const char *const 尺位[]={"寸","分","厘","毫","絲","忽","微","纖"};

// 此处是算例内的普通数词。億、萬分组；小位递降；圈可占空位。
bool 亿数(字段 文,unsigned long *值) {
    unsigned long 总=0,组=0,前大=ULONG_MAX,前小=10000;
    int 字=-1;
    while (文.首<文.末) {
        int d=取名(&文,数字,10);
        if (d>=0) {
            if (字>0) return false;
            字=d;
            continue;
        }
        unsigned long 位=取(&文,"千")?1000:取(&文,"百")?100:取(&文,"十")?10:0;
        if (位) {
            if (位>=前小 || 字==0 || (字<0 && (位!=10 || 组))) return false;
            组+=(unsigned long)(字<0?1:字)*位;
            前小=位;
        } else {
            位=取(&文,"億")?100000000:取(&文,"萬")?10000:0;
            组+=(unsigned long)(字<0?0:字);
            if (!位 || 位>=前大 || !组 || 组>(ULONG_MAX-总)/位) return false;
            总+=组*位;
            组=0; 前小=10000; 前大=位;
        }
        字=-1;
    }
    组+=(unsigned long)(字<0?0:字);
    if (组>ULONG_MAX-总) return false;
    *值=总+组;
    return *值!=0;
}
bool 取亿数(字段 *段,const char *界,unsigned long *值) {
    字段 数;
    return 至(段,界,&数) && 亿数(数,值);
}
// 器谱的计数可单书「百」，其数词最高到万。
bool 取书数(字段 *段,const char *界,unsigned long *值) {
    字段 字;
    if (!至(段,界,&字)) return false;
    if (取(&字,"百")) {
        if (字.首!=字.末) return false;
        *值=100;
        return true;
    }
    字段 查=字;
    return !至(&查,"億",NULL) && 亿数(字,值);
}
bool 读八位(字段 *段,unsigned 进,bool 省零,unsigned long 位[8]) {
    for (int i=0;i<8;++i) {
        while (取(段," ")) {}
        int d=取名(段,数字,进);
        if (d<0 || (!取(段,尺位[i]) && !(省零 && !d))) return false;
        位[i]=(unsigned)d;
    }
    return true;
}
unsigned long 合八位(const unsigned long 位[8],unsigned 进) {
    unsigned long 值=0;
    for (int i=0;i<8;++i) 值=值*进+位[i];
    return 值;
}
bool 正律表(const 底稿 *书,unsigned long 表[13]) {
    字段 段,字;
    if (!取密率段(书,&段)) return false;
    for (int k=0;k<2;++k)
        for (int i=0;i<12;++i) {
            uint64_t 刊;
            if (!读密率行(&段,k,i,&字,&刊)) return false;
            if (k) 表[i]=(unsigned long)刊;
        }
    表[12]=表[0]/2;
    return true;
}
bool 黍刊长(字段 文,字段 得,unsigned long *纤) {
    bool 黄=同词(得,"黃鍾");
    if (黄 || 同词(得,"黃鍾半律")) {
        unsigned long 寸,分=0;
        if (!取亿数(&文,"寸",&寸) || 寸>(ULONG_MAX-9000000)/10000000) return false;
        字段 余=文;
        int d=取名(&余,数字,10);
        if (d>0 && 取(&余,"分")) { 文=余; 分=(unsigned)d; }
        if (黄 && !取(&文,"【還元】") && !取(&文,"（還元）")) return false;
        *纤=寸*10000000+分*1000000;
    } else {
        unsigned long 位[8];
        if (!读八位(&文,10,true,位)) return false;
        *纤=合八位(位,10);
    }
    return 文.首==文.末;
}
static bool 读一例(字段 句,enum 黍尺 尺,黍例 *例) {
    if (取(&句,"黃鍾半率")) {
        const char *半黄="黃鍾半律";
        例->起=(字段){半黄,半黄+strlen(半黄)};
    } else if (!至(&句,"之率",&例->起)) return false;
    例->半=false;
    if (尺==纵黍) {
        if (!至(&句,"，以",&例->置文) || !取亿数(&句,"乘之，",&例->乘)) return false;
        例->半=取(&句,"折半");
        if (!取(&句,"退位為實，")) return false;
    } else {
        if (!至(&句,"為實，",&例->置文) || !取亿数(&句,"乘之，",&例->乘)) return false;
        const char *半="折半";
        size_t 长=strlen(半);
        if (尺==斜黍 && (size_t)(例->置文.末-例->置文.首)>=长 && !memcmp(例->置文.末-长,半,长)) {
            例->半=true;
            例->置文.末-=长;
        }
    }
    return 取亿数(&句,"除之，所得億約為寸，得",&例->除) && 至(&句,"。",&例->得) &&
        至(&句,"長",&例->长名) && 黍刊长(句,例->得,&例->刊);
}
bool 读黍例(const 底稿 *书,enum 黍尺 尺,黍例 *列) {
    字段 段;
    if (!圈段(书,黍题[尺],黍题[尺+1],&段)) return false;
    int n=尺==横黍?48:12;
    for (int i=0;i<n;++i) {
        列[i].行=行号(书,段.首);
        if (!取(&段,"新法置")) return false;
        字段 句=段;
        const char *次=strstr(段.首,"新法置");
        if (次 && 次<段.末) 句.末=次;
        if (!读一例(句,尺,&列[i])) return false;
        段.首=句.末;
    }
    return 段.首==段.末;
}
void 乘比例(mpq_t 得,const mpq_t 值,unsigned long 分子,unsigned long 分母) {
    mpz_mul_ui(mpq_numref(得),mpq_numref(值),分子);
    mpz_mul_ui(mpq_denref(得),mpq_denref(值),分母);
    mpq_canonicalize(得);
}
bool 对刊纤(const mpq_t 商,unsigned long 刊,bool 须整) {
    if (须整) return mpq_cmp_ui(商,刊,1)==0;
    mpz_t 舍;
    mpz_init(舍);
    mpz_fdiv_q(舍,mpq_numref(商),mpq_denref(商));
    bool 合=mpz_cmp_ui(舍,刊)==0;
    mpz_clear(舍);
    return 合;
}
int 核斜纵(enum 黍尺 尺,const 黍例 列[12],const unsigned long 表[13],unsigned long 刊[13]) {
    const char *名=尺==纵黍?"纵":"斜";
    unsigned long 法乘=尺==纵黍?8100000000UL:900000000UL;
    int 合数=0;
    for (int i=0;i<12;++i) {
        const 黍例 *例=&列[i];
        int 起=i*7%12,至=(i+1)*7%12;
        unsigned long 实;
        if (!亿数(例->置文,&实)) return -1;
        mpq_t 商;
        mpq_init(商);
        mpq_set_ui(商,实,尺==纵黍?100:10);
        乘比例(商,商,例->乘,例->除);
        if (例->半) mpq_div_2exp(商,商,1);
        刊[至]=例->刊;
        bool 合=同词(例->起,律名[起]) && 同词(例->得,律名[至]) && 同词(例->长名,律名[至]) &&
            实==表[起] && 例->乘==法乘 && 例->半==(起<至) && 例->除==表[5] && 对刊纤(商,例->刊,i==11);
        mpq_clear(商);
        if (合) ++合数;
        else printf("L%zu %s黍 %s生%s 本句置率、乘除、律名或书长有差\n",例->行,名,律名[起],律名[至]);
    }
    printf("%s黍其一原文逐句核置率、折半退位、乘除与刊长 %d/12\n",名,合数);
    刊[12]=刊[0]/2;
    return 合数;
}

bool 读量数(字段 字,unsigned long *数) {
    if (同词(字,"兩")) { *数=2; return true; }
    if (同词(字,"百")) { *数=100; return true; }
    if (字.末-字.首>=3 && !memcmp(字.首,"千",3)) {
        size_t n=(size_t)(字.末-字.首);
        char *文=malloc(n+3);
        if (!文) return false;
        memcpy(文,"一",3); memcpy(文+3,字.首,n);
        bool 合=亿数((字段){文,文+n+3},数);
        free(文); return 合;
    }
    return 亿数(字,数);
}

bool 取量数(字段 *段,const char *尾,unsigned long *数) {
    字段 字;
    return 至(段,尾,&字) && 读量数(字,数);
}
