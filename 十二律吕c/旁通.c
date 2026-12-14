#include "刊量.h"
#include <string.h>

typedef struct { mpz_t 数; size_t 行; } 图行;
static bool 读图(const 底稿 *书,const mpz_t 一尺,图行 表[12],刊量 *除,刊量 *弦) {
    const char *题="積算旁通圖【此條命尺為京，後條或命寸為兆，或命寸為億，蓋欲多列位數，見開方之妙也。】";
    const char *首注="【本是二尺，進作二百寸為實，以上文所載應鍾倍律之數十寸五分有奇為法除之，餘條仿此。】";
    字段 图,句;
    if (!圈段(书,题,"新造密率二種",&图)) { fputs("缺积算旁通图题或命尺原注\n",stderr); return false; }
    字段 前={书->文,图.首-strlen(题)};
    if (!取末句除率(前,除) || 除->位数!=24) { fputs("应钟倍数须载至尺下二十四位\n",stderr); return false; }
    if (!至(&前,"乃置弦冪為實，開平方法除之，得弦",NULL) ||
        !至(&前,"為方之斜，即圓之徑，亦即蕤賓倍律之率。",&句) || !读尺长(句,弦)) {
        fputs("缺蕤宾倍律的开方弦长\n",stderr); return false;
    }
    for (int i=0;i<12;++i) {
        表[i].行=行号(书,图.首);
        int 位数=0,d;
        while ((d=取名(&图,数字,10))>=0) {
            if (++位数>25) break;
            mpz_mul_ui(表[i].数,表[i].数,10);
            mpz_add_ui(表[i].数,表[i].数,(unsigned)d);
        }
        if (位数!=(i?25:1)) {
            fprintf(stderr,"L%zu 旁通 %s 刊数字位有差\n",表[i].行,律名[i]); return false;
        }
        if (i==0) {
            if (mpz_cmp_ui(表[i].数,2) || !取(&图,首注)) {
                fputs("旁通黄钟须从二尺起算\n",stderr); return false;
            }
            mpz_mul(表[i].数,表[i].数,一尺);
        }
        if (!取(&图,"右乃") || !取(&图,律名[i]) || !取(&图,"倍律積算【置") || !取(&图,律名[i]) ||
            !取(&图,"倍律積算進一位為實，以應鍾倍律積算為法除之，得") || !取(&图,律名[(i+1)%12])) {
            fprintf(stderr,"L%zu 旁通 %s 至 %s 的积算注文有差\n",表[i].行,律名[i],律名[(i+1)%12]); return false;
        }
        取(&图,"。");
        if (!取(&图,"】")) { fputs("旁通注文未收\n",stderr); return false; }
    }
    if (图.首!=图.末) { fputs("应钟回黄钟后有多余字或缺二表题\n",stderr); return false; }
    return true;
}

enum 取法 {留全商,逐步取位,从前行刊数};
static bool 十二除(const 图行 表[12],const mpz_t 一尺,const mpq_t 除,enum 取法 法,bool 近) {
    static const char *const 法名[]={"留全商","逐步取位","从前行刊数"};
    mpq_t 商,半,待取,尺;
    mpq_inits(商,半,待取,尺,NULL);
    mpq_set_z(商,表[0].数);
    mpq_set_ui(半,1,2);
    mpq_set_z(尺,一尺);
    mpz_t 列,差;
    mpz_inits(列,差,NULL);
    int 吻=0;
    for (int i=1;i<=12;++i) {
        if (法==从前行刊数) mpq_set_z(商,表[i-1].数);
        mpq_div(商,商,除);
        if (近) mpq_add(待取,商,半); else mpq_set(待取,商);
        mpz_fdiv_q(列,mpq_numref(待取),mpq_denref(待取));
        if (i==12) break; // 保存最后一次取位之前的全商。
        mpz_sub(差,列,表[i].数);
        if (mpz_sgn(差)==0) ++吻;
        else if (法!=留全商 && !近)
            gmp_printf("L%zu %s %s舍尾，算减刊 %Zd 个末位单位\n",表[i].行,律名[i],法名[法],差);
        if (法==逐步取位) mpq_set_z(商,列);
    }
    bool 还=mpq_equal(商,尺);
    mpz_sub(差,列,一尺);
    gmp_printf("旁通固定除率 %s%s：十一刊数合 %d/11，末步取位减一尺 %Zd 个末位单位；取位前%s\n",
               法名[法],近?"取近":"舍尾",吻,差,还?"恰为一尺":"有余差");
    if (法==留全商 && !近) {
        mpq_sub(商,商,尺);
        if (mpz_cmp_ui(mpq_denref(商),1)==0)
            gmp_printf("十二除全商减一尺（末位单位） = %Qd\n",商);
        else {
            mpz_fdiv_q(列,mpq_numref(商),mpq_denref(商));
            mpz_add_ui(差,列,1);
            gmp_printf("十二除全商减一尺（末位单位） 在 (%Zd, %Zd) 内\n",列,差);
        }
    }
    mpz_clears(列,差,NULL);
    mpq_clears(商,半,待取,尺,NULL);
    return 吻==11 && 还;
}

static int 折两表(const 底稿 *书,const 图行 图[12],const mpz_t 一尺,const 刊量 *弦) {
    字段 段,字;
    uint64_t 刊[2][12];
    if (!取密率段(书,&段)) { fputs("缺新造密率二表\n",stderr); return 2; }
    for (int k=0;k<2;++k)
        for (int i=0;i<12;++i)
            if (!读密率行(&段,k,i,&字,&刊[k][i])) { fprintf(stderr,"%s 密率刊数待核\n",律名[i]); return 2; }
    int 吻[2]={0};
    mpz_t 差[2],书数,格[2];
    mpz_inits(差[0],差[1],书数,格[0],格[1],NULL);
    mpz_ui_pow_ui(格[0],10,7);
    mpz_ui_pow_ui(格[1],10,15);
    mpz_mul_ui(格[1],格[1],2);
    for (int i=0;i<12;++i) {
        for (int k=0;k<2;++k) {
            mpz_import(书数,1,1,sizeof(uint64_t),0,0,&刊[k][i]);
            mpz_fdiv_q(差[k],图[i].数,格[k]);
            mpz_sub(差[k],差[k],书数);
            吻[k]+=mpz_sgn(差[k])==0;
            if (i==6 && k==0) {
                mpz_t 距;
                mpz_init(距);
                mpz_mul(书数,书数,格[k]);
                mpz_sub(距,图[i].数,书数);
                mpq_t 弦差,折;
                mpq_inits(弦差,折,NULL);
                化分(弦差,弦);
                mpq_set_z(折,一尺);
                mpq_mul(弦差,弦差,折);
                mpq_set_z(折,书数);
                mpq_sub(弦差,弦差,折);
                gmp_printf("蕤宾兆数折回倍尺：旁通刊数高出 %Zd，开方弦长高出 %Qd（旁通末位单位），一兆末位占 %Zd 个单位\n",距,弦差,格[k]);
                mpq_clears(弦差,折,NULL);
                mpz_clear(距);
            }
        }
        if (mpz_sgn(差[0]) || mpz_sgn(差[1]))
            gmp_printf("L%zu %s 旁通折兆差 %+Zd，直折亿差 %+Zd\n",图[i].行,律名[i],差[0],差[1]);
    }
    printf("旁通倍尺转倍律兆 %d/12，旁通直转正律亿 %d/12\n",吻[0],吻[1]);
    mpz_clears(差[0],差[1],书数,格[0],格[1],NULL);
    return !(吻[0]==12 && 吻[1]==12);
}
int 旁通(const 底稿 *书) {
    mpz_t 一尺,理论;
    mpz_inits(一尺,理论,NULL);
    mpz_ui_pow_ui(一尺,10,24);
    图行 图[12];
    for (int i=0;i<12;++i) mpz_init(图[i].数);
    刊量 除,弦;
    起量(&除); 起量(&弦);
    int 退=2;
    if (!读图(书,一尺,图,&除,&弦)) goto 收;
    int 吻=0;
    for (int i=1;i<12;++i) {
        倍尺开根(理论,图[0].数,(unsigned)i);
        mpz_sub(理论,图[i].数,理论);
        if (mpz_sgn(理论)==0) ++吻;
        else gmp_printf("L%zu 旁通%s 刊减十二次根舍尾 %+Zd 个末位单位\n",图[i].行,律名[i],理论);
    }
    printf("旁通直接开根舍尾合 %d/11\n",吻);
    mpq_t 除率;
    mpq_init(除率);
    化分(除率,&除);
    bool 逐步合=false;
    for (int 法=留全商;法<=从前行刊数;++法)
        for (int 近=0;近<=1;++近) {
            bool 合=十二除(图,一尺,除率,(enum 取法)法,近);
            if (法==逐步取位 && !近) 逐步合=合;
        }
    mpq_clear(除率);
    退=折两表(书,图,一尺,&弦);
    if (!逐步合 && !退) 退=1;
收:
    收量(&除); 收量(&弦);
    for (int i=0;i<12;++i) mpz_clear(图[i].数);
    mpz_clears(一尺,理论,NULL);
    return 退;
}
