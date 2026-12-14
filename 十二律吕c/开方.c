#include "刊量.h"

#include <string.h>

void 起量(刊量 *量) {
    mpz_inits(量->码,量->格,NULL);
    mpz_set_ui(量->格,1);
    量->位数=0;
}
void 收量(刊量 *量) { mpz_clears(量->码,量->格,NULL); }
static void 接位(刊量 *量, unsigned 位) {
    mpz_mul_ui(量->码,量->码,10);
    mpz_add_ui(量->码,量->码,位);
    ++量->位数;
}
static bool 接尾(字段 文,刊量 *量) {
    if (文.首==文.末) return false;
    while (文.首<文.末) {
        int 位=取名(&文,数字,10);
        if (位<0) return false;
        接位(量,(unsigned)位);
    }
    mpz_ui_pow_ui(量->格,10,量->位数);
    return true;
}
bool 读尺长(字段 文,刊量 *量) {
    static const char *const 单位[]={"寸","分","厘","毫","絲","忽","微","纖"};
    int i=0;
    if (取(&文,"十寸○")) {
        mpz_set_ui(量->码,1);
        接位(量,0);
        i=1;
    } else {
        int 整=取名(&文,数字,10);
        if (整<0 || !取(&文,"尺")) return false;
        mpz_set_ui(量->码,(unsigned)整);
    }
    for (;i<8;++i) {
        int d=取名(&文,数字,10);
        if (d<0 || (!取(&文,单位[i]) && d!=0)) return false;
        接位(量,(unsigned)d);
    }
    return 接尾(文,量);
}
bool 取末句除率(字段 段,刊量 *量) {
    字段 文;
    if (!至(&段,"是故各律皆以黃鍾正數十寸乘之為實，皆以應鍾倍數",NULL) ||
        !至(&段,"為法除之，即得其次律也。",&文)) return false;
    字段 首=文;
    return 取(&首,"十寸○") && 读尺长(文,量);
}
void 化分(mpq_t 值,const 刊量 *量) {
    mpq_set_num(值,量->码);
    mpq_set_den(值,量->格);
    mpq_canonicalize(值);
}

// 这一段用实写的整寸，只有句首的十、百可省「一」。
bool 取整寸(字段 *段,const char *界,unsigned long *值) {
    字段 文;
    if (!至(段,界,&文) || 文.首==文.末) return false;
    return 读整字(文,值);
}
bool 读整字(字段 文,unsigned long *值) {
    if (文.首==文.末) return false;
    unsigned 前位=10000;
    *值=0;
    while (文.首<文.末) {
        int d=取名(&文,数字,10);
        unsigned 阶=取(&文,"千")?1000:取(&文,"百")?100:取(&文,"十")?10:1;
        if (d==0 || 阶>=前位) return false;
        if (d<0) {
            if (前位!=10000 || (阶!=10 && 阶!=100)) return false;
            d=1;
        }
        *值+=(unsigned)d*阶;
        前位=阶;
    }
    return true;
}
static bool 读积(字段 文,int 次,刊量 *量) {
    static const char *const 单位[]={"分","厘","毫","絲","忽"};
    static const char *const 位名[]={"","十","百"};
    unsigned long 整;
    if (!取整寸(&文,"寸",&整)) return false;
    mpz_set_ui(量->码,整);
    for (int i=0;i<5;++i) {
        字段 组;
        if (!至(&文,单位[i],&组) || 组.首==组.末) return false;
        字段 扫=组,组后=文;
        int 书位=0;
        while (扫.首<扫.末) {
            if (取名(&扫,数字,10)>=0) ++书位;
            else if (!取(&扫,"百") && !取(&扫,"十")) return false;
        }
        int 位数=书位;
        while (位数<次 && 取(&组后,"○")) ++位数;
        if (!书位 || 位数!=次) {
            fprintf(stderr,"%d次积%s组位数有差\n",次,单位[i]);
            return false;
        }
        for (int j=0;j<次;++j) {
            if (组.首==组.末) {
                接位(量,0);
            } else {
                int d=取名(&组,数字,10);
                if (d<0 || (d && !取(&组,位名[次-j-1]))) return false;
                接位(量,(unsigned)d);
            }
        }
        if (组.首!=组.末) return false;
        文=组后;
    }
    return 接尾(文,量);
}
static bool 量至(字段 *段,const char *界,int 次,刊量 *量) {
    字段 文;
    return 至(段,界,&文) && (次==1 ? 读尺长(文,量) : 读积(文,次,量));
}
static const char *判(bool 合) { return 合?"合":"有差"; }

// 以原刊末位的一格（取近时半格）构造半开区间，交叉相乘判根。
static bool 包根(const 刊量 *根,const mpq_t 实,unsigned 次,bool 近) {
    mpz_t 下,上,分,被开;
    mpz_inits(下,上,分,被开,NULL);
    unsigned 倍=近?2:1;
    mpz_mul_ui(下,根->码,倍);
    if (近) mpz_sub_ui(下,下,1);
    mpz_add_ui(上,下,倍);
    mpz_mul_ui(分,根->格,倍);
    mpz_pow_ui(分,分,次);
    mpz_mul(被开,分,mpq_numref(实));
    mpz_pow_ui(下,下,次);
    mpz_pow_ui(上,上,次);
    mpz_mul(下,下,mpq_denref(实));
    mpz_mul(上,上,mpq_denref(实));
    bool 合=mpz_cmp(下,被开)<=0 && mpz_cmp(被开,上)<0;
    mpz_clears(下,上,分,被开,NULL);
    return 合;
}
static void 印量(const 刊量 *量) {
    mpz_t 整,余;
    mpz_inits(整,余,NULL);
    mpz_fdiv_qr(整,余,量->码,量->格);
    gmp_printf("%Zd.",整);
    // GMP 的十进制位数估算可多一位，取实串再补前圈。
    char *串=mpz_get_str(NULL,10,余);
    for (size_t i=strlen(串);i<量->位数;++i) putchar('0');
    fputs(串,stdout);
    void (*释)(void *,size_t);
    mp_get_memory_functions(NULL,NULL,&释);
    释(串,strlen(串)+1);
    mpz_clears(整,余,NULL);
}
static bool 核积(const char *名,const 刊量 *长,unsigned long 倍,const 刊量 *积,unsigned 次,const 刊量 *根) {
    mpq_t 前,后,实;
    mpq_inits(前,后,实,NULL);
    化分(前,长);
    mpq_set_ui(实,倍,1);
    mpq_mul(前,前,实);
    化分(后,积);
    bool 值合=mpq_equal(前,后);
    mpz_mul_ui(mpq_numref(实),积->格,倍);
    bool 位合=mpz_cmp(mpq_numref(实),长->格)==0;
    mpq_set_ui(实,次==2?100:1000,1);
    mpq_div(实,后,实);
    bool 根合=包根(根,实,次,false);
    printf("%s书载 ",名);
    印量(积);
    printf("，前刊数乘后%s，末位宽度%s\n",判(值合),判(位合));
    printf("从书面%s开方，舍尾到下一书载长数 %s\n",名,判(根合));
    mpq_clears(前,后,实,NULL);
    return 值合 && 位合 && 根合;
}
int 开方(const 底稿 *书) {
    const char *首="度本起於黃鍾之長，則黃鍾之長即度法一尺。命平方一尺為黃鍾之率。東西";
    字段 段;
    if (!圈段(书,首,"其詳如左。",&段)) { fputs("缺卷一句股开方段\n",stderr); return 2; }
    printf("L%zu 卷一句股开方\n",行号(书,段.首-strlen(首)));
    刊量 弦,面,南,体,应,除;
    刊量 *诸量[]={&弦,&面,&南,&体,&应,&除};
    for (int i=0;i<6;++i) 起量(诸量[i]);
    unsigned long 句,句幂,股,股幂,弦幂,再句,三句,三股;
    int 退=2;
    if (!取整寸(&段,"寸為句，自乘得",&句) || !取整寸(&段,"寸為句冪；南北",&句幂) ||
        !取整寸(&段,"寸為股，自乘得",&股) || !取整寸(&段,"寸為股冪：相並共得",&股幂) ||
        !取整寸(&段,"寸為弦冪。乃置弦冪為實，開平方法除之，得弦",&弦幂) ||
        !量至(&段,"為方之斜，即圓之徑，亦即蕤賓倍律之率。以句",1,&弦) ||
        !取整寸(&段,"寸乘之，得平方積",&再句) || !量至(&段,"為實，開平方法除之，得",2,&面) ||
        !量至(&段,"，即南呂倍律之率。仍以句",1,&南) ||
        !取整寸(&段,"寸乘之，又以股",&三句) || !取整寸(&段,"寸乘之，得立方積",&三股) ||
        !量至(&段,"為實，開立方法除之，得",3,&体) || !量至(&段,"，即應鍾倍律之率。",1,&应) ||
        !取末句除率(段,&除)) { fputs("卷一句股开方原句、数量或位名待核\n",stderr); goto 收; }
    bool 并=句*句==句幂 && 股*股==股幂 && 句幂+股幂==弦幂;
    printf("句股自乘相并 %lu+%lu=%lu 平方寸  %s\n",句幂,股幂,弦幂,判(并));
    mpq_t 实;
    mpq_init(实);
    mpq_set_ui(实,弦幂,100);
    mpq_canonicalize(实);
    bool 舍=包根(&弦,实,2,false),近=包根(&弦,实,2,true);
    bool 乘=句==再句 && 句==三句 && 股==三股;
    printf("从书载弦幂开平方：舍尾%s，取最近位%s\n",判(舍),判(近));
    printf("再乘所用句股与起数%s\n",判(乘));
    bool 平=核积("平方积",&弦,10*再句,&面,2,&南);
    bool 立=核积("立方积",&南,10*三句*三股,&体,3,&应);
    bool 同=应.位数==除.位数 && mpz_cmp(应.码,除.码)==0;
    printf("应钟倍数 "); 印量(&除); printf(" 尺\n末句应钟倍数与立方根同值同位 %s\n",判(同));
    mpq_set_ui(实,2,1);
    const char *const 律[]={"蕤宾","南吕","应钟"};
    const unsigned 次[]={2,4,12};
    for (int i=0;i<3;++i)
        printf("%s直接开%u次根：舍尾%s，取最近位%s\n",律[i],次[i],判(包根(诸量[i*2],实,次[i],false)),判(包根(诸量[i*2],实,次[i],true)));
    mpq_clear(实);
    退=!(并 && (舍||近) && 乘 && 平 && 立 && 同);
收:
    for (int i=0;i<6;++i) 收量(诸量[i]);
    return 退;
}
