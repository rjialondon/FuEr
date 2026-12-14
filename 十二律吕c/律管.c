#include "律管.h"
#include "黍尺.h"
#include <string.h>

static bool 同量(尺量 a,尺量 b) { return 比同(a.下,b.下) && 比同(a.宽,b.宽); }
// 原刊的「線」只在影本对读这一处分开试读。保留初读状态和原字。
static bool 换读(字段 字,const char *旧,const char *新,尺量 *量) {
    char 读[128];
    size_t n=(size_t)(字.末-字.首);
    if (n>=sizeof 读) return false;
    memcpy(读,字.首,n); 读[n]=0;
    char *位=strstr(读,旧);
    if (!位 || strlen(旧)!=strlen(新)) return false;
    memcpy(位,新,strlen(新));
    return 读分量((字段){读,读+n},量);
}
static bool 影字(const 管值 *原,尺量 影) {
    尺量 量;
    const char *法="缺读"; bool 同=false;
    if (原->可读) { 法="原读"; 同=同量(原->数,影); }
    else if (换读(原->字,"線","絲",&量)) { 法="试線作絲"; 同=同量(量,影); }
    printf("%s%s",法,同?"同数":"未合"); return 同;
}
bool 核管影(const 管表 表[5]) {
    static const struct { int k,i; const char *页,*字; } 旁[]={
        {0,34,"第40页","二十八分○六毫一絲五忽五微一纖"},
        {2,28,"第47、48页","三分一釐四毫九絲八忽○二纖"}
    };
    bool 全合=true;
    mpq_t 一,率,逆; mpq_inits(一,率,逆,NULL); mpq_set_ui(一,1,1);
    刊界 入,出,影; 开界(&入); 开界(&出); 开界(&影);
    for (int j=0;j<2;++j) {
        int k=旁[j].k,i=旁[j].i; const 管表 *此=&表[k];
        字段 字={旁[j].字,旁[j].字+strlen(旁[j].字)};
        尺量 影量;
        if (!读分量(字,&影量) && !换读(字,"釐","厘",&影量)) { 全合=false; break; }
        printf("哈佛第四册%s %s%s%s「%.*s」： L%zu得数",旁[j].页,管部名[i/12],律名[i%12],管名[k],印段(字),此->得[i].行);
        bool 得=影字(&此->得[i],影量);
        printf(" L%zu置数",此->置[i].行);
        bool 置=影字(&此->置[i],影量);
        if (!此->有率[i-1] || !此->有率[i] || !此->置[i-1].可读 || !此->得[i+1].可读) {
            puts("；邻步缺数或刊率待核。"); 全合=false; continue;
        }
        mpq_set_ui(率,此->乘,此->除); mpq_canonicalize(率); mpq_inv(逆,率);
        量入界(&影,影量,1,一); 量入界(&入,此->置[i-1].数,1,率); 量入界(&出,此->得[i+1].数,1,逆);
        bool 入合=交界(&入,&影),出合=交界(&出,&影),共=入合 && 出合 && 交界(&入,&出);
        printf("；前置顺推%s，后得逆推%s，影数与两步%s共值。\n",入合?"合":"有差",出合?"合":"有差",共?"有":"无");
        if (!(得 && 置 && 共)) 全合=false;
    }
    mpq_clears(一,率,逆,NULL); 收界(&入); 收界(&出); 收界(&影); return 全合;
}
static bool 间数(字段 段,const char *前,const char *后,unsigned long *得) {
    return 至(&段,前,NULL) && 取亿数(&段,后,得);
}
static int 管起法(字段 卷,const 管表 表[5],mpq_t 方比[4]) {
    unsigned long 九,四十,乘,除;
    字段 互=卷;
    if (!间数(卷,"置黃鍾倍律","而一，以為外周",&九) || !间数(卷,"又置倍律","而一，以為內徑",&四十) ||
        !至(&互,"周求徑者，置周全數，",NULL) || !取亿数(&互,"因，",&乘) ||
        !取亿数(&互,"除之，所得自乘，倍之為實，開平方法除之，得徑。",&除)) {
        fputs("卷二缺外周、内径起法或周求径原句\n",stderr); return 2;
    }
    mpq_t 一,率,式; mpq_inits(一,率,式,NULL); mpq_set_ui(一,1,1);
    刊界 算,刊; 开界(&算); 开界(&刊);
    int 退=0;
    for (int i=0;i<2;++i) {
        int k=i?3:1; 字段 段=表[k].引段,字; 尺量 起,得; unsigned long 法;
        if (!至(&段,"先置黃鍾倍律通長",NULL) || !至(&段,"為實，",&字) || !读分量(字,&起) ||
            !取亿数(&段,i?"除之，得":"歸得",&法) || !至(&段,i?"，是為內徑":"為其外周",&字) || !读分量(字,&得)) {
            fputs("卷二外周或内径起句待核\n",stderr); 退=2; break;
        }
        mpq_set_ui(率,1,法); 量入界(&算,起,1,率); 量入界(&刊,得,1,一);
        bool 合=表[0].得[0].可读 && 表[k].得[0].可读 &&
            同量(起,表[0].得[0].数) && 同量(得,表[k].得[0].数) && 法==(i?四十:九);
        gmp_printf("倍黄钟%s起数：%s 分除以 %lu，得 %Qd 分，对书",i?"内径":"外周",印比(起.下).文,法,算.下);
        合=交界(&算,&刊) && 合;
        puts(合?"合":"有差"); if (!合) 退=1;
    }
    if (退!=2) {
        bool 法合=九==乘 && 四十==除;
        printf("周求径的乘除与通长起法%s\n",法合?"合":"有差");
        if (!法合) 退=1;
        // 四栏的平方分别乘下列因子，化作同一内径平方。
        mpq_set_ui(率,九,四十); mpq_canonicalize(率);
        mpq_mul(方比[0],率,率);
        mpq_set_ui(率,乘,除); mpq_canonicalize(率); mpq_mul(式,率,率); mpq_mul_2exp(式,式,1);
        mpq_div(方比[1],方比[0],式); mpq_set_ui(方比[2],1,1); mpq_set(方比[3],式);
    }
    mpq_clears(一,率,式,NULL); 收界(&算); 收界(&刊); return 退;
}
static bool 同位(const 管表 表[5],bool 置,mpq_t 方比[4]) {
    const char *称=置?"置数":"得数";
    刊界 交,项; 开界(&交); 开界(&项);
    int 合=0,缺=0;
    for (int i=0;i<36;++i) {
        bool 可共=true,可读=true;
        const 管值 *行[4];
        for (int j=0;j<4;++j) {
            行[j]=置?&表[j+1].置[i]:&表[j+1].得[i];
            if (!行[j]->可读) { 可读=false; continue; }
            if (!可读) continue;
            量入界(j?&项:&交,行[j]->数,2,方比[j]);
            if (j && !交界(&交,&项)) 可共=false;
        }
        if (可读 && 可共) { ++合; continue; }
        if (!可读) ++缺;
        printf("%s%s%s四表待核",称,管部名[i/12],律名[i%12]);
        for (int j=0;j<4;++j) printf(" L%zu %.*s",行[j]->行,印段(行[j]->字));
        putchar('\n');
    }
    printf("%s四表同位共解 %d/36  有差 %d  缺读 %d\n",称,合,36-合-缺,缺);
    收界(&交); 收界(&项); return 合==36;
}
int 律管(const 底稿 *书) {
    字段 卷; 管表 表[5];
    if (!圈段(书,"## 律吕精义·内篇卷二","## 律吕精义·内篇卷三",&卷)) { fputs("缺卷二\n",stderr); return 2; }
    int 退=读管表(书,卷,31u,表); if (退==2) return 2;
    if (!核管影(表)) 退=1;
    mpq_t 方比[4];
    for (int i=0;i<4;++i) mpq_init(方比[i]);
    int 起=管起法(卷,表,方比);
    if (起==2) 退=2;
    else {
        退|=起;
        if (!同位(表,false,方比)) 退=1;
        if (!同位(表,true,方比)) 退=1;
        for (int i=0;i<5;++i) 管表共起(&表[i],管名[i]);
    }
    for (int i=0;i<4;++i) mpq_clear(方比[i]);
    return 退;
}

int 读六表(const 底稿 *书,管表 表[6],mpq_t 方比[4]) {
    字段 卷;
    if (!圈段(书,"## 律吕精义·内篇卷二","## 律吕精义·内篇卷三",&卷)) { fputs("缺卷二\n",stderr); return 2; }
    if (读管表(书,卷,31u,表)==2) return 2;
    int 起=管起法(卷,表,方比);
    if (起==2 || 读面积表(书,&表[5])==2) return 2;
    return 起;
}
