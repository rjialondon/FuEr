#include "六尺.h"
#include "黍尺.h"
#include "刊界.h"

typedef struct { mpz_t 全[8]; unsigned long 进[7]; bool 合; } 分度尺;
static const char *判(bool 合) { return 合?"合":"有差"; }

static bool 每位(字段 *段,int i) {
    if (取(段,"每") && 取(段,尺位[i])) return true;
    fprintf(stderr,"原句应有 每%s\n",尺位[i]); return false;
}
static bool 读全尺(字段 *段,bool 纵,分度尺 *尺) {
    const char *名=纵?"纵黍":"横黍";
    unsigned long 寸分,寸,复寸,复分,自乘,法;
    if (!取(段,纵?"縱黍累者，名曰律尺。以一櫃黍之縱長為一分，":"橫黍累者，名曰度尺，以一租黍之橫廣為一分，") ||
        !取书数(段,"分為寸，",&寸分) || !取书数(段,"寸為尺，是為黃鍾之長",&寸) ||
        !至(段,"黃鍾之長",NULL) || !取书数(段,"寸，凡",&复寸) || !取书数(段,"分者，",&复分) ||
        !取(段,纵?"取象洛書之":"取象河圖之") || !取书数(段,"自相乘之數也。此尺",&自乘)) return false;
    mpz_set_ui(尺->全[0],寸);
    for (int i=0;i<7;++i) {
        if (!每位(段,i) || !取书数(段,尺位[i+1],&尺->进[i]) || !取(段,"，")) return false;
        mpz_mul_ui(尺->全[i+1],尺->全[i],尺->进[i]);
    }
    if (!取(段,"所謂以") || !取书数(段,"為法者也。",&法)) return false;
    尺->合=法==(纵?9u:10u) && 寸==复寸 && 寸分==尺->进[0] && mpz_cmp_ui(尺->全[1],复分)==0 &&
        自乘 && 复分/自乘==自乘 && 复分%自乘==0;
    for (int i=0;i<7;++i) if (尺->进[i]!=法) {
        尺->合=false; printf("%s 每%s载 %lu %s，本段总法 %lu\n",名,尺位[i],尺->进[i],尺位[i+1],法);
    }
    gmp_printf("%s%s 全长 %lu 寸，%Zd 分，%Zd 毫，%Zd 纤，逐级进位与复述%s\n",名,纵?"律尺":"度尺",寸,尺->全[1],尺->全[3],尺->全[7],判(尺->合));
    return true;
}
static bool 对管表(const char *名,const 分度尺 *尺,const unsigned long 率[13],const 六表 *表,int 尺号) {
    mpq_t 推; mpq_init(推); mpz_t 整; mpz_init(整);
    int 合=0;
    for (int i=0;i<16;++i) {
        mpq_set_z(推,尺->全[3]); 乘比例(推,推,率[i%12],率[0]);
        if (i>=12) mpq_div_2exp(推,推,1);
        mpz_fdiv_q(整,mpq_numref(推),mpq_denref(推));
        尺录 刊=表->管[尺号][i][0];
        if (刊.毫>=0 && mpz_cmp_ui(整,(unsigned)刊.毫)==0) ++合;
        else {
            gmp_printf("%s%s%s 由卷一率及卷十分度得 %Qd 毫，卷五",名,i>=12?"半律":"正律",律名[i%12],推);
            if (刊.毫<0) puts("缺读"); else printf(" L%zu 载 %d 毫\n",刊.行,刊.毫);
        }
    }
    printf("%s以卷一正率折卷五通长 %d/16\n",名,合);
    mpz_clear(整); mpq_clear(推); return 合==16;
}
int 累黍分度(const 底稿 *书) {
    字段 述,十,九;
    if (!圈段(书,"△累黍詳說","二種之度寸數雖異",&述) ||
        !圈段(书,"所得億約為寸，得黃鍾半律。","新法置黃鍾半率",&十) ||
        !圈段(书,"例曰：此法每寸","新法置黃鍾半率",&九)) return 2;
    分度尺 纵,横;
    for (int i=0;i<8;++i) mpz_inits(纵.全[i],横.全[i],NULL);
    mpz_t 纤; mpz_init(纤);
    mpq_t 横余,纵余,值; mpq_inits(横余,纵余,值,NULL);
    unsigned long 半寸,总法;
    int 退=2;
    if (!读全尺(&述,true,&纵) || !读全尺(&述,false,&横) || 述.首!=述.末 || !至(&十,"黃鍾半律長",NULL) ||
        !取书数(&十,"寸",&半寸) || 十.首!=十.末) goto 收;
    int 对位=0;
    for (int i=0;i<7;++i) {
        if (i && (!取(&九,"，") || !每位(&九,i))) goto 收;
        size_t 行=行号(书,九.首);
        unsigned long 率;
        if (!取书数(&九,尺位[i+1],&率)) goto 收;
        if (率==纵.进[i]) ++对位;
        else printf("附算 L%zu 卷一每%s载 %lu %s，卷十载 %lu\n",行,尺位[i],率,尺位[i+1],纵.进[i]);
    }
    if (!取(&九,"。皆以") || !取书数(&九,"為法，故與十不同。",&总法) || !至(&九,"黃鍾半律長",NULL)) goto 收;
    printf("附算 卷一与卷十纵黍逐位 %d/7，卷一总法 %lu\n",对位,总法);
    bool 位合=true;
    for (int i=0;i<8;++i) {
        字段 词;
        if (!至(&九,尺位[i],&词)) goto 收;
        字段 探=词;
        int 数=取名(&探,数字,10);
        if (数<0 || 探.首!=探.末) { fprintf(stderr,"半律题长%s位待核「%.*s」\n",尺位[i],印段(词)); goto 收; }
        if (i>0) {
            if ((unsigned)数>=纵.进[i-1]) {
                位合=false; printf("纵黍半律%s位载 %d，越出本位进率 %lu\n",尺位[i],数,纵.进[i-1]);
            }
            mpz_mul_ui(纤,纤,纵.进[i-1]);
        }
        mpz_add_ui(纤,纤,(unsigned)数);
    }
    if (!取(&九,"。") || 九.首!=九.末) goto 收;
    mpq_set_z(横余,横.全[0]); mpq_div_2exp(横余,横余,1); mpq_set_ui(值,半寸,1); mpq_sub(横余,横余,值);
    mpq_set_z(纵余,纵.全[7]); mpq_div_2exp(纵余,纵余,1); mpq_set_z(值,纤); mpq_sub(纵余,纵余,值);
    gmp_printf("卷一半黄钟，横黍题长 %lu 寸，距半尺 %Qd 寸。纵黍题长 %Zd 纤，距半尺 %Qd 纤\n",半寸,横余,纤,纵余);
    bool 合=对位==7 && 总法==9 && 位合 && 纵.合 && 横.合 && mpq_sgn(横余)==0 && mpq_sgn(纵余)>=0 && mpq_cmp_ui(纵余,1,1)<0;
    unsigned long 率[13]; 六表 表;
    if (!读六尺(书,&表) || !正律表(书,率) || !率[0]) goto 收;
    合 &= 对管表("纵黍九寸",&纵,率,&表,1);
    合 &= 对管表("横黍十寸",&横,率,&表,3);
    退=!合;
收:
    mpq_clears(横余,纵余,值,NULL); mpz_clear(纤);
    for (int i=0;i<8;++i) mpz_clears(纵.全[i],横.全[i],NULL);
    return 退;
}
