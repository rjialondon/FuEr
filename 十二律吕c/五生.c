#include "书段.h"
#include <gmp.h>
#include <inttypes.h>

// 本段长度以半尘为整数单位。到纤、尘的末位可舍尾，「半」表示确数。
typedef struct { uint64_t 下, 上; } 刊界;
static bool 读长度(字段 字, 刊界 *界) {
    static const char *const 单位[] = {"尺","寸","分","厘","毫","絲","忽","微","纖","塵"};
    static const uint64_t 格[] = {2000000000,200000000,20000000,2000000,200000,20000,2000,200,20,2};
    uint64_t 值 = 0;
    int 前 = -1;
    while (字.首 < 字.末) {
        int 数 = 取名(&字, 数字, 10);
        if (取(&字,"十")) {
            if (数 == 0) return false;
            int 个 = 取名(&字, 数字, 10);
            数 = 10*(数 < 0 ? 1 : 数) + (个 < 0 ? 0 : 个);
        } else if (数 < 0) return false;
        int 阶 = 取名(&字, 单位, 10);
        if (阶 < 0 && 数 == 0 && 前 >= 0) 阶 = 前+1;
        if (阶 < 0 || 阶 >= 10 || (前 >= 0 && (阶 != 前+1 || 数 >= 10))) return false;
        值 += (unsigned)数 * 格[阶];
        前 = 阶;
        if (取(&字,"半")) {
            if (字.首 != 字.末) return false;
            *界 = (刊界){值+格[阶]/2,值+格[阶]/2};
            return true;
        }
    }
    if (前 < 0) return false;
    *界 = (刊界){值,值+(前>=8 ? 格[前] : 0)};
    return true;
}

static bool 取长度(字段 *段, const char *首, const char *末, 刊界 *界) {
    字段 字;
    return 至(段,首,NULL) && 至(段,末,&字) && 读长度(字,界);
}

static void 换分(mpq_t 分, uint64_t 半尘) {
    mpz_import(mpq_numref(分),1,1,sizeof(半尘),0,0,&半尘);
    mpz_set_ui(mpq_denref(分),20000000);
    mpq_canonicalize(分);
}

int 五生(const 底稿 *书) {
    字段 段;
    if (!圈段(书,"莆田李文利著《律呂元聲》","竊意長三寸九分當為",&段)) {
        fputs("外二五生缺段首或段尾\n",stderr); return 2;
    }
    刊界 起, 复, 载;
    if (!取长度(&段,"斷兩節間，其長","而吹之",&起) || !至(&段,"《季夏六月紀》又曰：『",NULL)) goto 缺文;
    int 序合 = 0;
    for (int i=0; i<11; ++i) {
        int 前 = 取名(&段,律名,12);
        if (前 < 0 || !取(&段,"生")) goto 缺文;
        int 后 = 取名(&段,律名,12);
        if (后 < 0 || !取(&段,i==10 ? "。" : "，")) goto 缺文;
        序合 += 前==i*7%12 && 后==(i+1)*7%12;
    }
    unsigned long 上母,益,下母,损;
    if (!率(&段,"分所生，益之",&上母) || !率(&段,"分以上生。",&益) ||
        !率(&段,"分所生，去其",&下母) || !率(&段,"分以下生。",&损) ||
        !上母 || 下母<=损) goto 缺文;
    if (!取长度(&段,"若以","為黃鍾，如呂氏",&复) || !取长度(&段,"至於應鍾止長","，何以",&载)) goto 缺文;

    mpq_t 首,算,上,下,刊下,刊上;
    mpq_inits(首,算,上,下,刊下,刊上,NULL);
    换分(首,起.下);
    换分(刊下,载.下);
    换分(刊上,载.上);
    mpq_set_ui(上,上母+益,上母);
    mpq_set_ui(下,下母-损,下母);
    mpq_canonicalize(上);
    mpq_canonicalize(下);
    mpq_set(算,首);
    for (int i=0; i<5; ++i) mpq_mul(算,算,i%2 ? 上 : 下);
    bool 数合 = mpq_equal(算,刊下) || (mpq_cmp(算,刊下)>0 && mpq_cmp(算,刊上)<0);
    bool 合 = 序合==11 && 起.下==复.下 && 上母==下母 && 数合;
    gmp_printf("李文利五生（分） 起%Qd，应钟独算%Qd，书载%Qd\n",首,算,刊下);
    printf("附算 引文相生逐对 %d/11\n应钟五生对季本所引末数 %s\n",序合,合?"合":"待核");
    mpq_clears(首,算,上,下,刊下,刊上,NULL);
    return 合 ? 0 : 1;

缺文:
    fprintf(stderr,"L%zu 五生律名、度数或损益分母待核\n",行号(书,段.首)); return 2;
}
