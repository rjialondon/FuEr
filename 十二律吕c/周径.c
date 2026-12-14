#include "刊界.h"
#include <string.h>

typedef struct { const char *动,*尾; unsigned 乘,除,次; } 求步;
static const 求步 周求[]={
    {"九因得","，",9,1,0},{"以四十除之，得","，",1,40,0},{"自乘得","，",1,1,1},
    {"加倍得","為實，",2,1,0},{"開平方法除之，得","，是為",1,1,2}
};
static const 求步 径求[]={
    {"自乘得","，",1,1,1},{"折半得","為實，",1,2,0},{"開平方法除之，得","，",1,1,2},
    {"以四十乘之，得","，",40,1,0},{"九歸得","，是為",1,9,0}
};
static bool 独见(字段 段,const char *题,字段 *后) {
    *后=段;
    if (至(后,题,NULL)) {
        字段 余=*后;
        if (!至(&余,题,NULL)) return true;
    }
    fprintf(stderr,"周径原句缺失或重出「%s」\n",题);
    return false;
}
// 求 floor(sqrt(平方)×10^7)。开上界恰落尘格时，末个可取格须向前一格。
static unsigned long 尘格(const mpq_t 平方,bool 开上) {
    mpz_t 实,商,根,验;
    mpz_inits(实,商,根,验,NULL);
    mpz_ui_pow_ui(实,10,14);
    mpz_mul(实,实,mpq_numref(平方));
    mpz_fdiv_q(商,实,mpq_denref(平方));
    mpz_sqrt(根,商);
    mpz_mul(验,根,根);
    mpz_mul(验,验,mpq_denref(平方));
    unsigned long 码=mpz_get_ui(根);
    if (开上 && mpz_cmp(验,实)==0) --码;
    mpz_clears(实,商,根,验,NULL);
    return 码;
}
static void 印尘(unsigned long 格) { printf("%lu.%07lu",格/10000000,格%10000000); }

typedef struct { 字段 起,末; } 首尾;
static int 求术(const 底稿 *书,字段 卷,const char *部,bool 从周,bool 顺,
                const 字段 *承,mpq_t 锚,首尾 *两端) {
    const char *源=从周?"周":"徑",*至名=从周?"徑":"周";
    char 题[128],收句[100];
    snprintf(题,sizeof 题,"%s求%s術：置黃鍾倍律%s%s",源,至名,部,源);
    snprintf(收句,sizeof 收句,"%s%s。%s",部,至名,顺?"就置所得為實，依後項乘除之。":"周、徑互相求，即還原法也。");
    字段 段;
    if (!独见(卷,题,&段)) return 2;
    size_t 首行=行号(书,段.首-strlen(题));
    尺量 起;
    if (!至(&段,"，",&两端->起) || !读分量(两端->起,&起)) {
        fprintf(stderr,"L%zu 周径起数待核\n",首行); return 2;
    }
    if (承 && !同字(*承,两端->起)) {
        fprintf(stderr,"L%zu 算例起数与通长篇所载数词不合\n",首行); return 2;
    }
    const 求步 *术=从周?周求:径求;
    刊界 交,本,项;
    开界(&交); 开界(&本); 开界(&项);
    mpq_t 系,比,倒;
    mpq_inits(系,比,倒,NULL); mpq_set_ui(系,1,1);
    量入界(&交,起,2,系); 量入界(&本,起,2,系);
    unsigned 次=2;
    int 退=2;
    const char *差动=NULL; 字段 差字={0}; size_t 差行=0;
    for (int i=0;i<5;++i) {
        const char *动=术[i].动;
        size_t 行=行号(书,段.首);
        if (!从周 && i==4 && 取(&段,"九歸，得")) 动="九歸，得";
        else if (!取(&段,动)) { fprintf(stderr,"L%zu 周径原句应有「%s」\n",行,动); goto 收; }
        if (术[i].次) 次=术[i].次;
        else {
            mpq_set_ui(比,术[i].乘,术[i].除);
            if (次==2) mpq_mul(比,比,比);
            mpq_mul(系,系,比);
        }
        尺量 数;
        if (!至(&段,术[i].尾,&两端->末) || !读分量(两端->末,&数)) {
            fprintf(stderr,"L%zu 周径「%s」刊数待核\n",行,动); goto 收;
        }
        mpq_inv(倒,系); 量入界(&项,数,次,倒);
        if (!差动 && !交界(&交,&项)) { 差动=动; 差字=两端->末; 差行=行; }
    }
    if (!取(&段,收句)) { fputs("周径术末所得名有差\n",stderr); goto 收; }
    if (差动) {
        printf("L%zu %s%.*s  与此前各句无共同取值\n",差行,差动,印段(差字));
        退=1;
    } else {
        bool 刊面=在界(&交,本.下),锚合=在界(&交,锚);
        mpq_mul(本.下,本.下,系); mpq_mul(本.上,本.上,系);
        unsigned long 下=尘格(本.下,false),上=尘格(本.上,!本.含上);
        printf("L%zu %s%s求%s  起数 %.*s  独算到尘 ",首行,部,源,至名,印段(两端->起));
        印尘(下); if (上!=下) { fputs(" 至 ",stdout); 印尘(上); }
        printf(" 分  五步%s\n",刊面?"逐句合":"相容（须计书载末位余量）");
        if (!锚合) printf("L%zu %s%s求%s 五步可共解，但与通长给定的起数无交\n",首行,部,源,至名);
        退=!锚合;
    }
    mpq_mul(锚,锚,系);
收:
    mpq_clears(系,比,倒,NULL); 收界(&交); 收界(&本); 收界(&项);
    return 退;
}
static int 往返(const 底稿 *书,字段 卷,bool 外) {
    const char *部=外?"外":"內",*源=外?"周":"徑",*题="先置黃鍾倍律通長";
    const char *尾=外?"為其外周。就置所得為實，依後項乘除之。":"，是為內徑。就置所得為實，依後項乘除之。";
    字段 尾后,段,前,长字;
    if (!独见(卷,尾,&尾后)) return 2;
    前=(字段){卷.首,尾后.首-strlen(尾)};
    if (!至(&前,题,NULL)) { fputs("倍黄钟缺通长起句\n",stderr); return 2; }
    do { 段=前; } while (至(&前,题,NULL));
    size_t 行=行号(书,段.首-strlen(题));
    尺量 长,起;
    if (!至(&段,外?"為實，九歸得":"為實，四十除之，得",&长字) ||
        !读分量(长字,&长) || 长.宽.子 || !读分量(段,&起)) {
        fprintf(stderr,"L%zu 通长起句或刊数待核\n",行); return 2;
    }
    mpq_t 锚,原,一;
    mpq_inits(锚,原,一,NULL); mpq_set_ui(一,1,1);
    尺比 商=比乘(长.下,分比(1,外?9:40));
    mpq_set_si(锚,商.子,商.母);
    刊界 界; 开界(&界); 量入界(&界,起,1,一);
    bool 起合=在界(&界,锚);
    printf("L%zu 通長%.*s → %s%s %s 分  书载%.*s  %s\n",行,印段(长字),部,源,印比(商).文,印段(段),起合?"合":"有差");
    mpq_mul(锚,锚,锚); mpq_set(原,锚);
    首尾 顺,逆;
    int 去=求术(书,卷,部,外,true,&段,锚,&顺);
    int 回=去==2?2:求术(书,卷,部,!外,false,NULL,锚,&逆);
    int 退=2;
    if (回<2) {
        bool 接=同字(顺.末,逆.起) && 同字(顺.起,逆.末);
        bool 还=!去 && !回 && mpq_equal(锚,原);
        printf("%s周径互求首尾原字%s\n",部,接?"相接":"有差");
        printf("%s周径从通长所定真数顺推再回验%s\n",部,还?"合":"有差");
        退=!(起合 && 接 && 还);
    }
    收界(&界); mpq_clears(锚,原,一,NULL);
    return 退;
}
int 周径(const 底稿 *书) {
    const char *总诀="周求徑者，置周全數，九因，四十除之，所得自乘，倍之為實，開平方法除之，得徑。徑求周者，置徑全數，自乘，半之為實，開平方法除之，所得四十乘之，九歸，得周。";
    字段 卷,后;
    if (!圈段(书,"## 律吕精义·内篇卷二","## 律吕精义·内篇卷三",&卷)) { fputs("缺卷二\n",stderr); return 2; }
    if (!strstr(书->文,"此尺每寸十分，每分十厘，每厘十毫，每毫十絲，每絲十忽，每忽十微，每微十纖")) {
        fputs("缺十进寸分至纤位法\n",stderr); return 2;
    }
    if (!独见(卷,总诀,&后)) return 2;
    int 外=往返(书,卷,true);
    if (外==2) return 2;
    int 内=往返(书,卷,false);
    return 内>外?内:外;
}
