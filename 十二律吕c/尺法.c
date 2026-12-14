#include "尺法.h"
#include "刊量.h"
#include <stdarg.h>
#include <string.h>

static long 公因(long a,long b) {
    if (a<0) a=-a;
    while (b) { long 余=a%b; a=b; b=余; }
    return a;
}
尺比 分比(long 子,long 母) {
    long g=公因(子,母);
    return (尺比){子/g,母/g};
}
尺比 比乘(尺比 a,尺比 b) {
    long g=公因(a.子,b.母),h=公因(b.子,a.母);
    return (尺比){(a.子/g)*(b.子/h),(a.母/h)*(b.母/g)};
}
bool 比同(尺比 a,尺比 b) { return a.子==b.子 && a.母==b.母; }
尺字 印比(尺比 a) {
    尺字 s;
    if (a.母==1) snprintf(s.文,sizeof s.文,"%ld",a.子);
    else snprintf(s.文,sizeof s.文,"%ld/%ld",a.子,a.母);
    return s;
}
const char *读分量详(字段 文,尺量 *量) {
    static const char *const 名[]={"尺","寸","分","厘","毫","絲","忽","微","纖","塵"};
    long 码=0,格=1;
    int 前=-1;
    bool 半=false;
    while (文.首<文.末) {
        int d=取名(&文,数字,10);
        if (取(&文,"十")) {
            if (d==0) return "度数缺字或十位有差";
            int 个=取名(&文,数字,10);
            d=(d<0?1:d)*10+(个<0?0:个);
        }
        if (d<0) return "度数缺字或十位有差";
        int 阶=取名(&文,名,10);
        if (阶<0 && d==0 && 前>=0) 阶=前+1;
        if (阶<0) return "度数位名有差";
        if (阶>=10 || (前>=0 && (阶!=前+1 || d>=10))) return "度数位序待核";
        if (前<0) for (int i=0;i<阶;++i) 格*=10;
        else 格*=10;
        码=码*10+d; 前=阶;
        if (取(&文,"半")) { 半=true; break; }
    }
    if (前<0) return "缺度数";
    if (文.首!=文.末) return "度数尾句待核";
    量->下=半?分比(100*(2*码+1),2*格):分比(100*码,格);
    量->宽=前>=8 && !半?分比(100,格):分比(0,1);
    return NULL;
}
bool 读分量(字段 文,尺量 *量) { return 读分量详(文,量)==NULL; }
bool 尺圈(尺段 *段,const 底稿 *书,const char *首,const char *尾) {
    if (!圈段(书,首,尾,&段->余)) return false;
    段->余.首-=strlen(首);
    段->书=书; 段->行=行号(书,段->余.首);
    return true;
}
static bool 数字符(字段 *文) {
    return 取名(文,数字,10)>=0 || 取(文,"十") || 取(文,"百") || 取(文,"千");
}
typedef struct { long 整; 尺比 比; 字段 字; } 取值;
static bool 匹配(字段 *文,const char *式,取值 值[16],bool *坏数) {
    size_t i=0;
    while (*式) {
        size_t n=strcspn(式,"#~@%");
        if ((size_t)(文->末-文->首)<n || memcmp(文->首,式,n)) return false;
        文->首+=n; 式+=n;
        if (!*式) break;
        if (i>=16) return false;
        char 类=*式++;
        字段 原={文->首,文->首};
        if (类=='#') {
            while (数字符(文)) {}
            原.末=文->首;
            if (原.首==原.末) return false;
            unsigned long 得;
            if (!读整字(原,&得)) { *坏数=true; 得=0; }
            值[i].整=(long)得;
        } else if (类=='~') 值[i].整=取(文,"有半寸");
        else {
            // 名称或尺寸由下一个原文片段收口，禁止跨句借数。
            size_t 界=strcspn(式,"#~@%");
            if (!界) return false;
            while ((size_t)(文->末-文->首)>=界 && memcmp(文->首,式,界)) {
                if ((size_t)(文->末-文->首)>=3 && (!memcmp(文->首,"。",3) || !memcmp(文->首,"，",3) || !memcmp(文->首,"；",3))) return false;
                ++文->首;
            }
            原.末=文->首;
            if (原.首==原.末) return false;
            if (类=='@') 值[i].字=原;
            else {
                尺量 量;
                if (!读分量(原,&量)) return false;
                值[i].比=量.下;
            }
        }
        ++i;
    }
    return true;
}
static bool 读式(尺段 *段,const char *式,bool 寻,va_list args) {
    字段 探=段->余;
    while (探.首<探.末) {
        字段 文=探;
        取值 值[16];
        bool 坏数=false;
        if (匹配(&文,式,值,&坏数)) {
            段->行=行号(段->书,探.首);
            if (坏数) { fprintf(stderr,"L%zu 起度数词待核「%s」\n",段->行,式); return false; }
            size_t i=0;
            for (const char *p=式;*p;++p) {
                if (*p=='#' || *p=='~') *va_arg(args,long *)=值[i++].整;
                else if (*p=='@') *va_arg(args,字段 *)=值[i++].字;
                else if (*p=='%') *va_arg(args,尺比 *)=值[i++].比;
            }
            段->余=文;
            return true;
        }
        if (!寻) break;
        ++探.首;
        while (探.首<探.末 && ((unsigned char)*探.首&0xc0)==0x80) ++探.首;
    }
    fprintf(stderr,"L%zu 缺原句「%s」\n",行号(段->书,段->余.首),式);
    return false;
}
bool 尺寻(尺段 *段,const char *式,...) {
    va_list args; va_start(args,式); bool 合=读式(段,式,true,args); va_end(args); return 合;
}
bool 尺接(尺段 *段,const char *式,...) {
    va_list args; va_start(args,式); bool 合=读式(段,式,false,args); va_end(args); return 合;
}
