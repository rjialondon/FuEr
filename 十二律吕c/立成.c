#include "律管.h"

typedef struct { int k,组; const char *头; int 借; } 成栏;
static const 成栏 各栏[]={
    {0,0,"（尺寸分）",-1},{0,1,"（尺寸分）",-1},{0,2,"（寸分）",-1},
    {1,0,"（寸分）",-1},{4,0,"（寸分）",1},{4,1,"（寸分）",1},{4,2,"（分）",-1},
    {2,0,"（分）",-1},{3,0,"（分）",2},{3,1,"（分）",2},{3,2,"（分）",-1},
    {5,0,"（分）",-1},{5,1,"",-1},{5,2,"",-1}
};
static bool 应见(const 底稿 *书,字段 *段,const char *字) {
    if (取(段,字)) return true;
    fprintf(stderr,"L%zu 立成应有 %s\n",行号(书,段->首),字); return false;
}
// 独算整码 = floor(24次根((首方 × 格尺²)^12 / 2^步))。GMP在整数域舍尾。
void 独算码(mpz_t 根,const mpq_t 首方,unsigned 步,unsigned long 格尺) {
    mpz_t 子,母; mpz_inits(子,母,NULL);
    mpz_mul_ui(子,mpq_numref(首方),格尺); mpz_mul_ui(子,子,格尺);
    mpz_pow_ui(子,子,12); mpz_pow_ui(母,mpq_denref(首方),12); mpz_mul_2exp(母,母,步);
    mpz_fdiv_q(子,子,母); mpz_root(根,子,24);
    mpz_clears(子,母,NULL);
}
static int 验格(const 底稿 *书,字段 段,const 管表 表[6],mpq_t 方比[4]) {
    const 管值 *径=&表[3].得[0],*长=&表[0].得[0];
    if (!径->可读 || !长->可读 || 径->数.宽.子 || 长->数.宽.子 || 径->数.下.子<=0 || 长->数.下.子<=0) {
        fputs("六栏立成须从倍黄钟确定的内径、通长起算\n",stderr); return 2;
    }
    mpq_t 首方[6],一; mpq_init(一); mpq_set_ui(一,1,1);
    for (int k=0;k<6;++k) mpq_init(首方[k]);
    刊界 项,刊; 开界(&项); 开界(&刊);
    量入界(&项,长->数,2,一); mpq_set(首方[0],项.下);
    量入界(&项,径->数,2,一);
    for (int k=1;k<=4;++k) mpq_div(首方[k],项.下,方比[k-1]);
    mpq_set_ui(首方[5],50,81); mpq_mul(首方[5],首方[5],项.下); mpq_mul(首方[5],首方[5],项.下);
    mpz_t 根; mpz_init(根);
    const unsigned long 格尺=1000000000000000UL;
    int 账[6][3]={{0}},实刊=0,刊合=0,退=2;
    for (size_t col=0;col<sizeof 各栏/sizeof 各栏[0];++col) {
        成栏 栏=各栏[col]; char 题[96];
        snprintf(题,sizeof 题,"%s%s：",管部名[栏.组],管名[栏.k]);
        if (!应见(书,&段,题) || !应见(书,&段,栏.头)) goto 收;
        for (int n=0;n<12;++n) {
            if (!应见(书,&段,律名[n])) goto 收;
            size_t 行=行号(书,段.首);
            unsigned long 码=0;
            for (int j=0;j<18;++j) {
                int d=取名(&段,数字,10);
                if (d<0) { fprintf(stderr,"L%zu 立成数词不足十八位或遇异字\n",行); goto 收; }
                码=10*码+(unsigned)d;
            }
            字段 探=段;
            if (取名(&探,数字,10)>=0) { fprintf(stderr,"L%zu 立成数词多于十八位\n",行); goto 收; }
            if (栏.借>=0 && n==0) {
                snprintf(题,sizeof 题,"【與%s%s同】",管部名[栏.组+1],管名[栏.借]);
                if (!应见(书,&段,题)) goto 收;
            }
            ++实刊; mpq_set_ui(刊.下,码,格尺); mpq_canonicalize(刊.下);
            mpq_set_ui(刊.上,码+1,格尺); mpq_canonicalize(刊.上); 刊.含上=false;
            for (int 借=0;借<=(栏.借>=0);++借) {
                int k=借?栏.借:栏.k,组=栏.组+借,i=12*组+n;
                for (int 侧=0;侧<2;++侧) {
                    const 管值 *值=侧?&表[k].置[i]:&表[k].得[i];
                    if (值->可读) { 量入界(&项,值->数,1,一); if (交界(&项,&刊)) { ++账[k][侧]; continue; } }
                    printf("L%zu %s%s%s 对%s L%zu「%.*s」%s\n",行,管部名[组],律名[n],管名[k],侧?"后句":"前句",值->行,印段(值->字),值->可读?"有差":"缺读");
                }
                独算码(根,首方[k],(unsigned)((k==0 || k==5)?2*i:i),格尺);
                if (!mpz_cmp_ui(根,码)) { ++账[k][2]; if (!借) ++刊合; }
                else {
                    mpz_ui_sub(根,码,根); gmp_printf("L%zu %s%s%s 立成与独算相差 %Zd 个末位单位（刊减算）\n",行,管部名[组],律名[n],管名[k],根);
                }
            }
        }
    }
    if (段.首!=段.末) { fprintf(stderr,"L%zu 六栏立成之后仍有余字\n",行号(书,段.首)); goto 收; }
    退=刊合!=168 || 实刊!=168;
    for (int j=0;j<6;++j) {
        int k=(j+1)%6;
        printf("%s立成：前句 %d/36，后句 %d/36，独算 %d/36\n",管名[k],账[k][0],账[k][1],账[k][2]);
        if (账[k][0]!=36 || 账[k][1]!=36 || 账[k][2]!=36) 退=1;
    }
    printf("六栏立成实刊 %d 格，独算舍尾相合 %d/%d\n",实刊,刊合,实刊);
收:
    mpz_clear(根); 收界(&项); 收界(&刊); for (int k=0;k<6;++k) mpq_clear(首方[k]);
    mpq_clear(一); return 退;
}
int 立成(const 底稿 *书) {
    管表 表[6]; mpq_t 方比[4];
    for (int j=0;j<4;++j) mpq_init(方比[j]);
    int 退=读六表(书,表,方比);
    if (退<2) {
        字段 卷,段;
        if (!圈段(书,"## 律吕精义·内篇卷三","## 律吕精义·内篇卷四",&卷) ||
            !至(&卷,"新法倍、正、半律，通長、周、徑、冪、積，算率立成。",NULL) || !至(&卷,"倍律實積：",&段)) {
            fputs("卷三六栏立成首尾待核\n",stderr); 退=2;
        } else { int 格=验格(书,段,表,方比); if (格>退) 退=格; }
    }
    for (int j=0;j<4;++j) mpq_clear(方比[j]);
    return 退;
}
