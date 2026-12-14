#!/bin/sh
set -eu
[ "$#" = 1 ] || { echo "用法：编译.sh 输出文件" >&2; exit 2; }
case "$1" in
    /*) output=$1 ;;
    *) output="$PWD/$1" ;;
esac
cd "$(dirname "$0")"
if ! command -v pkg-config >/dev/null || ! pkg-config --exists gmpxx; then
    echo "需要 GMP 和 pkg-config。在 macOS 可用 brew install gmp pkgconf。" >&2
    exit 2
fi
c++ -std=c++17 -Wall -Wextra -Werror -O2 十二律吕.cpp 密率.cpp 周径相求.cpp 周径四表.cpp 周径求幂.cpp 实积.cpp 三组同律.cpp 六栏立成.cpp 开方与旁通.cpp 横黍四法.cpp 三黍换尺.cpp 纵黍.cpp 生钟分.cpp 淮南取分.cpp 审度五声.cpp 五声倍半.cpp 河图五声.cpp 郑蔡九寸.cpp 小分强弱.cpp 朔余.cpp 造管定式.cpp 累黍分度.cpp 琴瑟尺度.cpp 吹篪活法.cpp 竹音器表.cpp 排箫.cpp 夏籥.cpp 古笛.cpp 笙竽相生.cpp 大小埙.cpp 钟磬尺度.cpp 诸鼓考证.cpp 嘉量.cpp 黄钟倍正半.cpp 周鬴辨疑.cpp 平衡.cpp 篪钱比量.cpp 钱径与尺.cpp 蔡氏围径.cpp 起度.cpp 古今律差.cpp 旧管容积.cpp 七品校尺.cpp 太庙叠字.cpp 太常旧谱.cpp 冷氏旋宫谱.cpp 御制乐章.cpp 射节与歌鼓.cpp 操缦节奏.cpp 乡饮乐次.cpp 初学诗乐.cpp 舞佾.cpp 人舞舞谱.cpp 二南拟谱.cpp 四始旋宫.cpp 四调韵脚.cpp 听瑟散声.cpp 笙定瑟.cpp 民间笛谱.cpp 律准旁证.cpp 王朴律准.cpp 编钟四清.cpp 新旧律试验.cpp 琴徽相应.cpp 旋宫琴谱.cpp 三调定弦.cpp 姜夔五调.cpp 六十调两格.cpp 南风逐字.cpp 七音琴.cpp 定瑟.cpp 器用与瑟礼.cpp 器用边界.cpp 关雎对弹.cpp 歌谱与舞次.cpp -isystem "$(pkg-config --variable=includedir gmpxx)" $(pkg-config --libs gmpxx) -o "$output"
