#include "操缦.h"
#include <string.h>

static const char *const 四指[]={"正","應","和","同"};
static const char *const 指题[]={"正者","應者","和者","同者"};
static const char *const 手位[]={"右手中指鼓","左手中指彈","右手大指擘","兩手聲一般"};
static const char *判(bool 合) { return 合?"合":"待核"; }

// 第六册第25页的另一栏留有印形与律字，独立反推手法。
static const char *const 影印[]={"圓黃","方黃","圓黃","方林","圓黃","方黃","圓黃","方林",
                               "圓黃","方黃","圓黃","方黃","圓黃","方林","圓黃","方黃"};
static int 比三字(字段 谱,unsigned long 长,unsigned long 短,bool *谱合) {
    const char *刊="正應正和正應〓正和正應〓正應正和正應";
    const char *const 印名[]={"圓黃","方黃","方林"};
    size_t 指数=0,重数=0;
    *谱合=同词(谱,刊);
    fputs("瑟指三字谱（按刊序） ",stdout);
    while (谱.首<谱.末) {
        if (指数 || 重数) putchar(' ');
        if (取(&谱,"〓")) {
            *谱合 &= (重数==0 && 指数==6) || (重数==1 && 指数==10);
            fputs("[〓]",stdout); ++重数;
        } else {
            int 位=取名(&谱,四指,3);
            if (位<0) { fputs("三字谱遇未列指字\n",stderr); return 2; }
            *谱合 &= 指数<16 && strcmp(影印[指数],印名[位])==0;
            fputs(手位[位],stdout); ++指数;
        }
    }
    *谱合 &= 指数==16 && 重数==2;
    printf("；实指%zu，重号%zu，题%lu字；四字谱题%lu字\n",指数,重数,长,短);
    printf("十六指对原刊两栏，底稿两号在第6、10指后，影页留距 %s\n",判(*谱合));
    *谱合 &= 指数==长;
    return 0;
}

// 每字只收入一义。四义由本段释字决定。
static bool 下一字(字段 *列,字段 *字) {
    if (列->首==列->末) return false;
    字->首=列->首++;
    while (列->首<列->末 && ((unsigned char)*列->首&0xc0)==0x80) ++列->首;
    字->末=列->首;
    return true;
}
static int 指义(字段 字,const 字段 义[],int 数) {
    for (int i=0;i<数;++i) {
        字段 列=义[i],此;
        while (下一字(&列,&此)) if (同字(字,此)) return i;
    }
    return -1;
}
static bool 读四义(字段 外,字段 义[4],int *称合) {
    for (int i=0;i<4;++i) {
        字段 称;
        if (!至(&外,指题[i],NULL) || !至(&外,"『",NULL) || !至(&外,"』",&义[i]) ||
            !至(&外,"是也。",&称) || 义[i].首==义[i].末) return false;
        int 宣数=同词(称,"二字")?2:(同词(称,"一字") || 同词(称,"字"));
        if (!宣数) return false;
        size_t 数=0;
        字段 列=义[i],字;
        while (下一字(&列,&字)) {
            字段 已={义[i].首,字.首};
            if (同词(字,"『")) return false;
            if (指义(字,义,i)>=0 || 指义(字,&已,1)>=0) {
                fputs("操缦一字两义\n",stderr); return false;
            }
            ++数;
        }
        *称合+=数==(unsigned)宣数;
    }
    return 外.首==外.末;
}
static int 配词(字段 词,const 字段 义[],bool 分句,bool *义合,size_t *字数) {
    const char *准="正應正和同，正和同，正應正和同";
    字段 余={准,准+sizeof("正應正和同，正和同，正應正和同")-1};
    bool 空句=true;
    *字数=0;
    while (词.首<词.末) {
        if (取(&词,"，") || 取(&词,"。")) {
            if (空句) return 2;
            *义合 &= 取(&余,"，"); 空句=true;
            if (分句) fputs("，",stdout);
            continue;
        }
        字段 字={词.首,词.首};
        if (!歌字(&词)) return 2;
        字.末=词.首;
        int 位=指义(字,义,4);
        if (位<0) { fputs("操缦别传有字无义\n",stderr); return 2; }
        if (!分句 && *字数) putchar(' ');
        fputs(四指[位],stdout);
        *义合 &= 取(&余,四指[位]); ++*字数; 空句=false;
    }
    *义合 &= 余.首==余.末;
    return 空句?2:0;
}
int 瑟指(const 底稿 *书) {
    字段 七,段,外,词,义[4];
    unsigned long 短,长;
    if (!圈段(书,"## 律吕精义·内篇卷七","## 律吕精义·内篇卷八",&七) ||
        !至(&七,"△瑟譜四字指法【",NULL) || !至(&七,"關雎五章，章四句",&段) ||
        !读指法字数(&段,&短,&长)) return 2;
    for (int i=0;i<4;++i) {
        字段 手;
        if (!至(&段,指题[i],NULL) || !至(&段,"。",&手) || !至(&手,手位[i],NULL)) {
            fputs("瑟指手位待核\n",stderr); return 2;
        }
    }
    bool 谱合,义合=true;
    if (!至(&段,"△正應和三字譜",NULL) || 比三字(段,长,短,&谱合)) return 2;
    if (!圈段(书,"## 律吕精义·外篇卷八","## 律吕精义·外篇卷九",&外) ||
        !至(&外,"別傅譜雲『",NULL) || !至(&外,"風清二聲為同",&段) || !至(&段,"』",&词)) return 2;
    int 称合=0;
    if (!读四义(段,义,&称合)) return 2;
    fputs("外八别传词依四义配内七手法 ",stdout);
    size_t 数;
    if (配词(词,义,false,&义合,&数)) return 2;
    printf(" 共%zu字（跨卷推读）\n十三字别传三句逐位：",数);
    if (配词(词,义,true,&义合,&数)) return 2;
    printf(" %s\n附算 四义所引字数各对释句 %d/4。\n",判(义合),称合);
    bool 合=谱合 && 义合 && 数==短 && 称合==4;
    printf("瑟指明字逐位；重号另存 %s\n",判(合));
    return !合;
}
