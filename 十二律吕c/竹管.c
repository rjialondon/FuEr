#include "竹管.h"
#include "律管.h"
#include <string.h>

static const char *const 组名[]={"倍律","正律","半律"};
static const char *const 栏名[]={"通长","外径","内径"};
bool 读竹管(const 底稿 *书,竹表 *表) {
    const char *首="#### △倍律";
    字段 八,段;
    if (!圈段(书,"## 律吕精义·内篇卷八","## 律吕精义·内篇卷九",&八) || !至(&八,首,NULL) ||
        !至(&八,"右倍、正、半三十六律，吹口",&段)) return false;
    段.首-=strlen(首);
    for (int g=0;g<3;++g) for (int k=0;k<3;++k) {
        if (!取(&段,"#### ")) 取(&段,"===");
        if (!取(&段,"△") || !取(&段,k==0?组名[g]:k==1?"外徑":"內徑")) return false;
        for (int i=0;i<12;++i) {
            尺录 *项=&表->管[g][k][i];
            if (!k && (!取(&段,律名[i]) || !取(&段,"長"))) return false;
            if (!读管尺寸(书,&段,k!=0,10,项) || 项->毫<0) return false;
            if (!g && !k && !i && !取(&段,"【樂器皆用夏尺造，造尺法見第十卷。】")) return false;
            if (!g && !k && i==1 && !取(&段,"，")) return false;
        }
    }
    return 段.首==段.末;
}
static bool 核竹表(const 竹表 *表,const 六表 *五) {
    const unsigned long 首方[]={20000ul*20000,500*500*2,500*500};
    int 共合=0,重合=0,同径=0;
    mpq_t 方;
    mpz_t 根;
    mpq_init(方); mpz_init(根);
    for (int g=0;g<3;++g) for (int k=0;k<3;++k) {
        mpq_set_ui(方,首方[k],1);
        for (int i=0;i<12;++i) {
            int 序=g*12+i;
            尺录 项=表->管[g][k][i];
            独算码(根,方,k?序:2*序,1);
            if (!mpz_cmp_si(根,项.毫)) ++共合;
            else gmp_printf("L%zu %s%s%s书 %d，独算 %Zd 毫\n",项.行,组名[g],律名[i],栏名[k],项.毫,根);
            if (序>=12 && 序<28) {
                尺录 另=五->管[3][序-12][k];
                if (另.毫==项.毫) ++重合;
                else {
                    printf("卷八 L%zu %s%s%s %d 毫，",项.行,组名[g],律名[i],栏名[k],项.毫);
                    if (另.毫<0) puts("卷五缺读");
                    else printf("卷五 L%zu %d 毫\n",另.行,另.毫);
                }
            }
            if (g && k==1) 同径+=表->管[g-1][2][i].毫==项.毫;
        }
    }
    mpz_clear(根); mpq_clear(方);
    printf("卷八三十六管：三栏独算 %d/108，对卷五夏尺实读 %d/48，上组内径对下组外径 %d/24\n",共合,重合,同径);
    return 共合==108 && 重合==48 && 同径==24;
}
// 统一成十六分之一夏毫平方，端点全为整数；上界开。
typedef struct { unsigned long 下,上; } 方界;
static 方界 折方(unsigned long 毫,int 来源,int 目标,int 栏) {
    int 移=4+(来源-目标)*(栏?1:2);
    return (方界){(毫*毫)<<移,((毫+1)*(毫+1))<<移};
}
static unsigned long 刊端(mpz_t 数,unsigned long 方,int 尺,bool 开) {
    unsigned long 首=(unsigned long)六尺[尺].首毫;
    unsigned long 母=16ul*六尺[3].首毫*六尺[3].首毫;
    mpz_set_ui(数,方); mpz_mul_ui(数,数,首*首);
    if (开) mpz_sub_ui(数,数,1);
    mpz_fdiv_q_ui(数,数,母); mpz_sqrt(数,数);
    return mpz_get_ui(数);
}
static bool 异组还推(const 竹表 *表,const 六表 *五) {
    int 唯一=0,多值=0,有差=0,缺读=0,无交=0;
    mpz_t 数;
    mpz_init(数);
    for (int 位=0;位<16;++位) for (int k=0;k<3;++k) {
        int 目标=1+位/12,i=位%12,另组=3-目标;
        尺录 倍=表->管[0][k][i],另=表->管[另组][k][i];
        方界 a=折方(倍.毫,0,目标,k),b=折方(另.毫,另组,目标,k);
        unsigned long 下=a.下>b.下?a.下:b.下,上=a.上<b.上?a.上:b.上;
        if (下>=上) {
            ++无交;
            printf("卷八异组无交：%s%s%s，据 L%zu、L%zu，六尺本栏暂缺推数\n",组名[目标],律名[i],栏名[k],倍.行,另.行);
            continue;
        }
        for (int h=0;h<6;++h) {
            unsigned long 首=刊端(数,下,h,false),末=刊端(数,上,h,true);
            尺录 项=五->管[h][位][k];
            if (项.毫>=0 && (unsigned)项.毫>=首 && (unsigned)项.毫<=末) {
                if (首==末) ++唯一; else ++多值;
                continue;
            }
            printf("卷八 L%zu、L%zu 异组还推%s%s%s%s，可能刊数 %lu",倍.行,另.行,六尺[h].名,组名[目标],律名[i],栏名[k],首);
            if (首!=末) printf(" 至 %lu",末);
            if (项.毫<0) { ++缺读; puts(" 毫，卷五缺读"); }
            else { ++有差; printf(" 毫，卷五 L%zu 载 %d 毫有差\n",项.行,项.毫); }
        }
    }
    mpz_clear(数);
    printf("卷八异组还推卷五：唯一且合 %d，多值含书数 %d，书数有差 %d，缺读 %d，两来源无交 %d/48 栏\n",唯一,多值,有差,缺读,无交);
    return 唯一+多值==288;
}
int 竹管(const 底稿 *书) {
    竹表 管;
    六表 五;
    if (!读竹管(书,&管) || !读六尺(书,&五)) { fputs("竹管尺寸、律序或六尺表待核\n",stderr); return 2; }
    bool 同=核竹表(&管,&五),异=异组还推(&管,&五);
    int 口=吹口(书);
    return 口==2?2:!(同 && 异 && !口);
}
