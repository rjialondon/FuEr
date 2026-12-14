#include "黍尺.h"
#include "谱文.h"
#include <string.h>
#include <limits.h>

static const char *const 法名[]={"其一","其二","其三","其四"};
static const char *名(int i) { return i==12?"黃鍾半律":律名[i]; }
static int 路(int 法,int 步) {
    static const int 距[]={7,5,1,11};
    if ((法==2 && 步==12) || (法==3 && !步)) return 12;
    return 距[法]*步%12;
}
typedef struct { unsigned long 短,长,除; } 总诀;
static bool 读诀(字段 *段,int 法,总诀 *诀) {
    if (!取(段,法名[法]) || !取(段,"：")) return false;
    for (int i=0;i<12;++i)
        if ((i && !取(段,"，")) || !取(段,名(路(法,i))) || !取(段,"生") || !取(段,名(路(法,i+1)))) return false;
    if (法<2) {
        if (!取(段,"。長生短，") || !取亿数(段,"乘之；短生長，",&诀->短) || !取亿数(段,"乘之。皆以",&诀->长)) return false;
    } else {
        if (!取(段,法==2?"。此係長生短，皆以":"。此係短生長，皆以") ||
            !取亿数(段,"乘之，皆以",法==2?&诀->短:&诀->长)) return false;
    }
    return 取亿数(段,"除之。",&诀->除);
}
static unsigned long 法乘(const 总诀 *诀,int 起,int 至) { return 起<至?诀->短:诀->长; }
static const char *const 章首="○不拘隔八相生第四";
static bool 取诀段(const 底稿 *书,const char *末,字段 *段) {
    if (!圈段(书,章首,末,段) || !至(段,"其一：",NULL)) return false;
    段->首-=strlen("其一：");
    return true;
}
static void 初商(mpq_t 商,unsigned long 率) {
    mpq_set_ui(商,率,10); mpq_canonicalize(商);
}
static void 舍尾(mpq_t 商) {
    mpz_fdiv_q(mpq_numref(商),mpq_numref(商),mpq_denref(商));
    mpz_set_ui(mpq_denref(商),1);
}
// 将三种刊长及其末位宽度都写成横尺的 1/81 纤。末步还元要求三个点全等。
static int 区间(const unsigned long 刊[3],const mpq_t 商,bool 终) {
    const unsigned 宽[]={81,90,100};
    mpz_t 下,上,界;
    mpz_inits(下,上,界,NULL);
    for (int i=0;i<3;++i) {
        mpz_set_ui(界,刊[i]); mpz_mul_ui(界,界,宽[i]);
        if (!i || mpz_cmp(下,界)<0) mpz_set(下,界);
        if (!终) mpz_add_ui(界,界,宽[i]);
        if (!i || mpz_cmp(上,界)>0) mpz_set(上,界);
    }
    int 交=mpz_cmp(下,上);
    int 判=1;
    if (终?交==0:交<0) {
        mpz_mul_ui(界,mpq_numref(商),81);
        mpz_mul(下,下,mpq_denref(商));
        mpz_mul(上,上,mpq_denref(商));
        判=(mpz_cmp(界,下)>=0 && (终?mpz_cmp(界,上)==0:mpz_cmp(界,上)<0))?0:2;
    }
    mpz_clears(下,上,界,NULL);
    return 判;
}

// 三黍只问其一的三种尺长是否可同出一个全商，照原卷取刊长，保留算例置字的独立性。
static bool 取其一刊(const 底稿 *书,enum 黍尺 尺,unsigned long 刊[12]) {
    字段 段;
    if (!圈段(书,黍题[尺],黍题[尺+1],&段)) return false;
    for (int i=0;i<(尺==横黍?48:12);++i) {
        if (!取(&段,"新法置")) return false;
        字段 句=段;
        const char *次=strstr(段.首,"新法置");
        if (次 && 次<段.末) 句.末=次;
        段.首=句.末;
        if (i>=12) continue;
        const char *至名=名(路(0,i+1));
        if (!取(&句,名(路(0,i))) || !取(&句,"之率") || !至(&句,"除之，所得億約為寸，得",NULL) ||
            !取(&句,至名) || !取(&句,"。") || !取(&句,至名) || !取(&句,"長")) return false;
        字段 得={至名,至名+strlen(至名)};
        if (!黍刊长(句,得,&刊[i])) return false;
    }
    return 段.首==段.末;
}
int 三黍(const 底稿 *书) {
    unsigned long 表[13],刊[3][12];
    总诀 诀={0};
    字段 段;
    if (!正律表(书,表) || !取诀段(书,"其二：",&段) || !读诀(&段,0,&诀) || 段.首!=段.末 ||
        !取其一刊(书,横黍,刊[0]) || !取其一刊(书,斜黍,刊[1]) || !取其一刊(书,纵黍,刊[2])) {
        fputs("三黍其一总诀、律序或刊长待核\n",stderr); return 2;
    }
    mpq_t 商;
    mpq_init(商);
    int 合=0;
    for (int i=0;i<12;++i) {
        int 起=路(0,i),至=路(0,i+1);
        初商(商,表[起]); 乘比例(商,商,法乘(&诀,起,至),诀.除);
        unsigned long 三刊[]={刊[0][i],刊[1][i],刊[2][i]};
        int 判=区间(三刊,商,i==11);
        合+=判==0;
        printf("%s生%s　%s\n",名(起),名(至),判==0?"合":判==1?"三种刊长无共同取值":"刊长有共同取值，依总诀所得全商在外");
    }
    mpq_clear(商);
    printf("其一反推三种刊长的共同区间并核全商 %d/12（还元须精确相等）\n",合);
    return 合!=12;
}

typedef struct { mpq_t 全,亿,纤; } 连算;
static void 起算(连算 *算,unsigned long 率) {
    mpq_inits(算->全,算->亿,算->纤,NULL);
    初商(算->全,率); mpq_set_ui(算->亿,率,1); mpq_set_ui(算->纤,率/10,1);
}
static void 毕算(连算 *算) { mpq_clears(算->全,算->亿,算->纤,NULL); }
static void 走一步(连算 *算,unsigned long 乘,unsigned long 除) {
    乘比例(算->全,算->全,乘,除);
    乘比例(算->亿,算->亿,乘,除);
    乘比例(算->纤,算->纤,乘,除);
}
static void 印回差(const mpq_t 全,unsigned long 率,bool 合法) {
    mpq_t 目标,差;
    mpq_inits(目标,差,NULL); 初商(目标,率);
    mpq_sub(差,全,目标);
    if (!mpq_sgn(差)) fputs("正好还元",stdout);
    else {
        printf("%s%s",mpq_sgn(差)>0?"偏长":"偏短",合法?" ":"，差的绝对值在 ");
        mpq_abs(差,差); 乘比例(差,差,1000,1); 舍尾(差);
        gmp_printf("[%Zd,",mpq_numref(差));
        mpz_add_ui(mpq_numref(差),mpq_numref(差),1);
        gmp_printf("%Zd) 千分之一纤",mpq_numref(差));
    }
    mpq_clears(目标,差,NULL);
}
static void 印整差(const mpq_t 数,unsigned long 目标) {
    mpz_t 差; mpz_init(差); mpz_sub_ui(差,mpq_numref(数),目标); gmp_printf("%Zd",差); mpz_clear(差);
}
static void 印寸(const mpq_t 纤) {
    mpz_t 整; mpz_init(整);
    mpz_fdiv_q(整,mpq_numref(纤),mpq_denref(纤));
    unsigned long 尾=mpz_fdiv_q_ui(整,整,10000000);
    gmp_printf("%Zd.%07lu",整,尾); mpz_clear(整);
}
static void 印段(字段 段) { fwrite(段.首,1,(size_t)(段.末-段.首),stdout); }

typedef struct { unsigned long 率[13],斜[13],纵[13]; } 三表;
static int 核法(int 法,const 总诀 *诀,const 黍例 列[12],const 三表 *表) {
    int 置合=0,名合=0,法合=0,句合=0,已读=0,按法合=0,连合=0,亿合=0,纤合=0,中合=0;
    int 斜合=0,纵合=0,逆合=0,刊合[3]={0},退=2;
    mpq_t 商,斜,纵,句商;
    mpq_inits(商,斜,纵,句商,NULL);
    连算 算; 起算(&算,表->率[路(法,0)]);
    for (int i=0;i<12;++i) {
        int 起=路(法,i),至=路(法,i+1);
        const 黍例 *例=&列[i];
        if (!同词(例->起,名(起))) { fprintf(stderr,"L%zu 横黍起律应为%s\n",例->行,名(起)); goto 收; }
        unsigned long 乘=法乘(诀,起,至),实;
        bool 名同=同词(例->得,名(至)) && 同词(例->长名,名(至));
        bool 法同=例->乘==乘 && 例->除==诀->除;
        名合+=名同; 法合+=法同;
        if (!名同 || !法同) {
            printf("L%zu %s生%s 原得",例->行,名(起),名(至)); 印段(例->得);
            printf("、长名"); 印段(例->长名);
            printf("；本句乘除 %lu/%lu，总诀 %lu/%lu\n",例->乘,例->除,乘,诀->除);
        }
        if (!亿数(例->置文,&实)) {
            printf("L%zu 横黍置率缺读：算例数词待核「",例->行); 印段(例->置文); puts("」");
        } else {
            ++已读; 置合+=实==表->率[起];
            初商(句商,实); 乘比例(句商,句商,例->乘,例->除);
            bool 句同=对刊纤(句商,例->刊,i==11); 句合+=句同;
            if (!句同 || 实!=表->率[起]) {
                舍尾(句商);
                gmp_printf("L%zu %s生%s 置率 %lu 对表 %lu；本句舍至纤 %Zd，书载 %lu\n",例->行,名(起),名(至),实,表->率[起],mpq_numref(句商),例->刊);
            }
        }
        初商(商,表->率[起]); 乘比例(商,商,乘,诀->除);
        按法合+=对刊纤(商,例->刊,i==11);
        走一步(&算,乘,诀->除);
        连合+=对刊纤(算.全,例->刊,i==11);
        乘比例(句商,算.亿,1,10);
        亿合+=对刊纤(句商,例->刊,i==11);
        纤合+=对刊纤(算.纤,例->刊,i==11);
        舍尾(算.亿); 舍尾(算.纤);
        中合+=i<11 && mpq_cmp_ui(算.亿,表->率[至],1)==0;
        乘比例(斜,商,9,10); 乘比例(纵,商,81,100);
        斜合+=对刊纤(斜,表->斜[至],至==0 || 至==12);
        纵合+=对刊纤(纵,表->纵[至],至==0 || 至==12);
        printf("横黍L%zu %s %s%s 斜 ",例->行,法名[法],法?"仿算":"校刊",名(至)); 印寸(斜);
        printf(" 寸，纵 "); 印寸(纵); printf(" 寸");
        if (!法) {
            unsigned long 刊[]={例->刊,表->斜[至],表->纵[至]};
            逆合+=区间(刊,商,i==11)==0;
            const unsigned 次源[]={0,1,0},次标[]={1,2,2};
            const char *const 换[]={"横转斜","斜转纵","横转纵"};
            printf("；用刊纤换算减所载（纤）：");
            for (int j=0;j<3;++j) {
                mpq_set_ui(句商,刊[次源[j]],1); 乘比例(句商,句商,j==2?81:9,j==2?100:10); 舍尾(句商);
                刊合[j]+=mpq_cmp_ui(句商,刊[次标[j]],1)==0;
                printf("%s%s ",j?"，":"",换[j]); 印整差(句商,刊[次标[j]]);
            }
        }
        putchar('\n');
    }
    printf("横黍%s：置率对表 %d/12，律名 %d/12，乘除对诀 %d/12，本句书长 %d/%d，依总诀与正律表复算 %d/12\n",法名[法],置合,名合,法合,句合,已读,按法合);
    printf("横黍%s：依总诀连续十二步对书长：留全商 %d/12，逐步舍至亿位 %d/12，逐步舍至纤 %d/12；十一中间亿码同正率表 %d/11\n",法名[法],连合,亿合,纤合,中合);
    int 终=路(法,12);
    unsigned long 目标=表->率[终];
    printf("横黍%s：末步取位后减目标：按亿位 ",法名[法]); 印整差(算.亿,目标);
    printf(" 个亿位，按纤 "); 印整差(算.纤,目标/10); puts(" 纤");
    printf("横黍%s：十二步沿用前商，对%s ",法名[法],名(终)); 印回差(算.全,目标,false); putchar('\n');
    printf("三黍%s %s：斜 %d/12，纵 %d/12\n",法名[法],法?"仿算对其一同律":"对本法刊长",斜合,纵合);
    if (!法) {
        printf("其一反推三种刊长的共同区间并核全商 %d/12（还元须精确相等）\n",逆合);
        printf("其一先取刊纤再换算：横转斜 %d/12，斜转纵 %d/12，横转纵 %d/12\n",刊合[0],刊合[1],刊合[2]);
    }
    退=!(置合==12 && 名合==12 && 法合==12 && 句合==12 && 按法合==12 && 斜合==12 && 纵合==12 && (法 || 逆合==12));
收:
    毕算(&算); mpq_clears(商,斜,纵,句商,NULL);
    return 退;
}
static void 往返(int 甲,int 乙,const 总诀 诀[4],const 三表 *表) {
    int 始=路(甲,0);
    unsigned long 目标=表->率[始];
    连算 算; 起算(&算,目标);
    for (int k=0;k<2;++k) {
        int 法=k?乙:甲;
        for (int i=0;i<12;++i) {
            走一步(&算,法乘(&诀[法],路(法,i),路(法,i+1)),诀[法].除);
            舍尾(算.亿); 舍尾(算.纤);
        }
    }
    printf("附算 %s接%s，二十四步回%s：全商",法名[甲],法名[乙],名(始)); 印回差(算.全,目标,true);
    printf("；逐步舍至亿位差 "); 印整差(算.亿,目标);
    printf(" 个亿位，逐步舍至纤差 "); 印整差(算.纤,目标/10); puts(" 纤");
    毕算(&算);
}
int 四法(const 底稿 *书) {
    三表 表;
    字段 段;
    总诀 诀[4]={0};
    if (!正律表(书,表.率) || !取诀段(书,黍题[0],&段)) goto 缺;
    const int 除律[]={5,7,11,1};
    for (int f=0;f<4;++f) {
        if (!读诀(&段,f,&诀[f])) {
            fprintf(stderr,"横黍%s总诀行次有差\n",法名[f]); return 2;
        }
        if (诀[f].除!=表.率[除律[f]] || (f!=3 && 诀[f].短!=500000000) || (f!=2 && 诀[f].长!=1000000000)) goto 缺;
    }
    黍例 横[48],斜[12],纵[12];
    if (段.首!=段.末 || !读黍例(书,横黍,横) || !读黍例(书,斜黍,斜) || !读黍例(书,纵黍,纵)) goto 缺;
    int 斜合=核斜纵(斜黍,斜,表.率,表.斜);
    int 纵合=核斜纵(纵黍,纵,表.率,表.纵);
    if (斜合<0 || 纵合<0) goto 缺;
    int 折半=0;
    for (int i=0;i<12;++i) 折半+=纵[i].半;
    printf("纵黍八十一分：%d/12 合，折半退位 %d 次\n",纵合,折半);
    int 退=斜合!=12 || 纵合!=12;
    for (int f=0;f<4;++f) {
        int 本=核法(f,&诀[f],横+12*f,&表);
        if (本==2) return 2;
        if (本) 退=1;
    }
    for (int f=0;f<4;++f) 往返(f,f^1,诀,&表);
    return 退;
缺:
    fputs("横黍总诀乘除、原句或三尺算例待核\n",stderr); return 2;
}
