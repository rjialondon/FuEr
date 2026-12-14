.DEFAULT_GOAL := all
CC = cc
CFLAGS = -O2 -std=c17 -Wall -Wextra -Wpedantic -Werror
GMP_CFLAGS := $(shell pkg-config --cflags gmp)
GMP_LIBS := $(shell pkg-config --libs gmp)
成品 = 十二律吕
源码 = 十二律吕.c 密率.c 五生.c 谱文.c 冷谱.c 御章.c 礼乐.c 韵脚.c 开方.c 旁通.c 蕤宾.c 黍尺.c 九寸.c 四法.c 尺法.c 起度.c 篪钱.c 七品.c 刊界.c 周径.c 管表.c 律管.c 面幂.c 幂术.c 实积.c 同律.c 立成.c 生钟分.c 朔余.c 小分.c 淮南.c 旧法三黍.c 郑蔡.c 旧管积.c 吹口.c 六尺.c 造管.c 试律.c 尺图.c 竹管.c 排箫.c 器用.c 夏籥.c 古笛.c 吹篪.c 大小埙.c 琴笙.c 笙竽.c 琴瑟尺.c 律准.c 五声倍半.c 四清.c 蔡氏围径.c 律差.c 定瑟.c 七音琴.c 笙定瑟.c 民间笛谱.c 关雎.c 瑟指.c 诸鼓.c 钟磬.c 器礼.c 平衡.c 审度五声.c 累黍分度.c 周鬴辨疑.c 黄钟倍正半.c 嘉量.c 河图.c 诗乐.c 四始.c 乡饮.c 人舞.c 二南.c 歌鼓.c 太庙叠字.c 太常旧谱.c 长短调路.c 散弦间勾.c 旋宫.c 折纸琴徽.c 姜夔.c 三调.c 操缦.c 操缦谱位.c 六十调.c 南风影录.c 南风.c 琴徽互校.c 寻徽.c

.PHONY: all test
all: $(成品)

$(成品): $(源码) 书段.h 刊量.h 黍尺.h 尺法.h 刊界.h 律管.h 谱文.h 六尺.h 六尺影表.h 钟分.h 短表.h 试律.h 竹管.h 夏籥.h 琴笙.h 关雎影录.h 礼乐引文.h 嘉量.h 歌鼓引文.h 旧谱.h 旋宫.h 琴徽.h 姜夔引文.h 操缦.h 南风.h Makefile
	$(CC) $(CPPFLAGS) $(CFLAGS) $(GMP_CFLAGS) $(源码) $(LDFLAGS) $(GMP_LIBS) -o "$@"

test: $(成品)
	python3 -B 复验.py "$(abspath $(成品))"
	python3 -B 复核原书总账.py --全 --成品 "$(abspath $(成品))"
