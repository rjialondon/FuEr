#include "刊量.h"
#include <gmp.h>
#include <inttypes.h>
#include <string.h>

bool 读刊率(字段 字, bool 倍, bool 首律, uint64_t *值) {
    if (首律) {
        *值 = 倍 ? UINT64_C(200000000000000000) : UINT64_C(1000000000);
        return 取(&字, 倍 ? "二十兆" : "十億") && 字.首 == 字.末;
    }
    int 高;
    if (倍) {
        if (!取(&字, "十")) return false;
        高 = 取名(&字, 数字, 10);
        if (高 == 0) return false;
        if (高 < 0) {
            高 = 10;
            if (!取(&字, "兆○")) return false;
        } else {
            高 += 10;
            if (!取(&字, "兆")) return false;
        }
    } else {
        高 = 取名(&字, 数字, 10);
        if (高 < 1 || !取(&字, "億")) return false;
    }
    // 先取写出的十进制位，再依本表规则核每个数量字、组名和占位圈。
    int 位[16], 位数 = 0, 应有 = 倍 ? 16 : 8;
    字段 扫 = 字;
    while (扫.首 < 扫.末) {
        int d = 取名(&扫, 数字, 10);
        if (d >= 0) {
            if (位数 == 应有) return false;
            位[位数++] = d;
        } else if (!取(&扫,"千") && !取(&扫,"百") && !取(&扫,"十") &&
                   !取(&扫,"萬") && !取(&扫,"億")) return false;
    }
    if (位数 != 应有) return false;
    uint64_t n = (uint64_t)高;
    const char *单位[] = {"千","百","十",""};
    for (int 起 = 0; 起 < 位数; 起 += 4) {
        int 序 = 起 / 4;
        const char *界 = 起+4 == 位数 ? "" : 序 == 1 ? "億" : "萬";
        int 刊前 = 4;
        if (*界) {
            while (刊前 > 0 && !位[起+刊前-1]) --刊前;
            if (!刊前) 刊前 = 4;  // 全零组四圈均在组名前。
        }
        for (int i = 0; i < 4; ++i) {
            if (i == 刊前 && !取(&字,界)) return false;
            int d = 位[起+i];
            if (!取(&字,数字[d]) || (d && !取(&字,单位[i]))) return false;
            n = n*10 + (unsigned)d;
        }
        if (刊前 == 4 && !取(&字,界)) return false;
    }
    *值 = n;
    return 字.首 == 字.末;
}

void 倍尺开根(mpz_t 得,const mpz_t 基,unsigned 步) {
    mpz_pow_ui(得,基,12);
    mpz_fdiv_q_2exp(得,得,步);
    mpz_root(得,得,12);
}
static uint64_t 独算(uint64_t 基, unsigned 步) {
    mpz_t 实;
    mpz_init(实);
    mpz_import(实,1,1,sizeof(基),0,0,&基);
    倍尺开根(实,实,步);
    uint64_t 得=0;
    mpz_export(&得,NULL,1,sizeof(得),0,0,实);
    mpz_clear(实);
    return 得;
}
bool 取密率段(const 底稿 *书,字段 *段) {
    return 圈段(书, "新造密率二種【倍律命寸為兆，正律命寸為億，欲初學者知命法之變通云耳。】", "論曰：造率始於黃鍾", 段);
}
bool 读密率行(字段 *段,int 表,int 步,字段 *字,uint64_t *刊) {
    bool 倍=表==0;
    bool 通 = 取(段,律名[步]) && 取(段,"之率");
    if (通) {
        if (!步) 通 = 至(段, 倍 ? "【本是二十寸，命作二十兆。】" : "【本是十寸，命作十億。】", 字);
        else if (!倍 && 步 == 11) { *字 = *段; 段->首 = 段->末; }
        else {
            const char *下律 = 律名[(步+1)%12];
            const char *末 = strstr(段->首, 下律);
            通 = 末 && 末 < 段->末;
            if (通) { *字 = (字段){段->首,末}; 段->首 = 末; }
        }
    }
    return 通 && 读刊率(*字,倍,步==0,刊);
}

int 密率(const 底稿 *书) {
    字段 段;
    if (!取密率段(书,&段)) {
        fputs("卷一新造密率缺表题、原注或段尾\n",stderr); return 2;
    }
    uint64_t 刊[2][12];
    int 吻[2] = {0}, 互合 = 0;
    for (int 表 = 0; 表 < 2; ++表) {
        bool 倍 = 表 == 0;
        for (int 步 = 0; 步 < 12; ++步) {
            size_t 行 = 行号(书, 段.首);
            字段 字;
            if (!读密率行(&段,表,步,&字,&刊[表][步])) {
                fprintf(stderr,"L%zu %s %s 刊位、题注或律名待核\n",行,倍?"倍律兆":"正律亿",律名[步]);
                return 2;
            }
            uint64_t 算 = 独算(刊[表][0], (unsigned)步);
            uint64_t n = 刊[表][步];
            吻[表] += 算 == n;
            printf("L%zu %s %s %.*s　刊 %" PRIu64 "　算 %" PRIu64 "　差 %+" PRId64 "\n",
                   行,倍?"倍律兆":"正律亿",律名[步],(int)(字.末-字.首),字.首,n,算,(int64_t)算-(int64_t)n);
        }
    }
    for (int i=0; i<12; ++i) 互合 += 刊[0][i]/200000000 == 刊[1][i];
    printf("倍律兆表独算 %d/12，正律亿表独算 %d/12，倍律折回正律 %d/12\n",吻[0],吻[1],互合);
    return 吻[0]==12 && 吻[1]==12 && 互合==12 ? 0 : 1;
}
