"""复跑 C 的已收入口；可带入 C++ 和 Rust 成品，对四版共同的证点。"""
import argparse
from pathlib import Path
import subprocess
import sys
import tempfile

本处 = Path(__file__).resolve().parent
sys.path.insert(0, str(本处.parent/"十二律吕py"))
from 复验寻徽 import 验寻徽
from 复验操谱 import 验谱
from 复验旋宫 import 验旋宫, 验引方
from 复验五声 import 验五声
from 复验琴瑟 import 验琴瑟
from 复验瑟谱 import 验瑟谱
from 复验鼓钟 import 验鼓钟
from 复验审度 import 验审度
from 复验嘉量 import 验嘉量
from 复验河图 import 验河图
from 复验琴笙 import 验琴笙
from 复验箫籥 import 验箫籥, 验器用逐词
from 复验竹管 import 验竹管
from 复验试律 import 验试律
from 复验六尺 import 验造管
from 复验管口 import 验管口
from 复验旧律 import 验旧律
from 复验京表 import 验京表
from 复验钟分 import 验钟分
from 复验立成 import 验立成
from 复验幂积 import 验幂积
from 复验面幂 import 验面幂
from 复验卷二 import 验卷二
from 复验尺法 import 验尺法
from 复验黍尺 import 验黍尺
from 复验开方 import 验卷一
from 复验律谱 import 添律谱案
from 复验拟谱 import 添拟谱案
from 复验歌舞 import 添歌舞案
from 复验章诗 import 添章诗案
from 复验三版同读 import 试本列, 改一处


def 跑(命令, 退, 证点=(), 错讯=""):
    p = subprocess.run(命令, capture_output=True, timeout=45)
    文 = p.stdout.decode()
    if p.returncode != 退 or any(字 not in 文 for 字 in 证点) or 错讯 not in p.stderr.decode():
        raise RuntimeError(f"{命令} 实退{p.returncode}，应退{退}，应见{证点}\n{文[-600:]}\n{p.stderr!r}")
    return 文


def 表内试本(原):
    yield "原刊", 原, 0, (12,12,12)
    yield "细表减一位", 改一处(原,"三十三萬八千六百九十九","三十三萬八千六百九十八"), 1, (11,12,12)
    同移 = 改一处(原,"六百二十五億三千六百三十三萬八千六百九十九","六百二十七億三千六百三十三萬八千六百九十九")
    yield "两表同移", 改一处(同移,"大呂之率九億四千三百八十七萬四千三百一十二","大呂之率九億四千三百八十七萬四千三百一十三"), 1, (11,11,12)
    for 旧,新 in (("十兆○五千九百四十六萬","十兆五千九百四十六萬"),("七十萬○○五百","七十○萬○五百"),
                 ("太蔟之率八億","夾鍾之率八億"),("三百八十七萬四千三百一十二","三百八十七萬四千三百一十二三")):
        yield "坏刊位"+旧, 改一处(原,旧,新), 2, None
    yield "跨行排数", 改一处(原,"三十三萬八千六百九十九","三十三萬\r\n八千六百九十九"), 0, (12,12,12)


def 密率试本(原):
    首 = "新造密率二種【倍律命寸為兆，正律命寸為億，欲初學者知命法之變通云耳。】"
    末 = "論曰：造率始於黃鍾"
    前, 后 = 原.split(首)
    表, 后 = 后.split(末, 1)
    for 名, 文, 退, 数 in 表内试本(表):
        yield 名, 前+首+文+末+后, 退, 数


def 主():
    参数 = argparse.ArgumentParser(description=__doc__)
    参数.add_argument("C",type=Path)
    参数.add_argument("--对拍",nargs=2,type=Path,metavar=("CPP","RUST"))
    选 = 参数.parse_args()
    炉 = 选.C.resolve()
    原 = (本处.parent/"文本底稿/乐律全书·律吕精义.md").read_text()
    if 选.对拍:
        cpp, rust = (p.resolve() for p in 选.对拍)
        py = [sys.executable, "-B", 本处.parent/"十二律吕py/十二律吕.py"]
    with tempfile.TemporaryDirectory() as 临:
        卷 = Path(临)/"试本.md"
        for 名,文,退,数 in 密率试本(原):
            卷.write_bytes(文.encode())
            证 = () if 数 is None else ("倍律兆表独算 %d/12，正律亿表独算 %d/12，倍律折回正律 %d/12" % 数,)
            回 = 跑([炉,"--术","密率",卷],退,证)
            if 选.对拍:
                for 命令 in (py,[rust]):
                    另 = 跑([*命令,"--术","密率",卷],退,证)
                    if 退<2 and 回!=另:
                        raise RuntimeError(f"{名} 密率逐行回单不同")
                证 = () if 数 is None else (f"倍律兆表独算 {数[0]}/12，正律亿表独算 {数[1]}/12",f"正倍互校 {数[2]}/12")
                if 名 == "两表同移":
                    # C++ 全书先核大吕的算例引数，原算例仍引用旧亿数。
                    跑([cpp,卷],2,错讯="大呂率文待核")
                else:
                    跑([cpp,卷],2 if 退==2 else 1,证)
            print("密率",名,"合")
        for 名,术,文,退,证 in 试本列(原):
            卷.write_text(文)
            c名 = {"冷谱":"冷氏对词","御章":"释奠","五生":"五生"}[术]
            # C 的两个谱文入口各验原大入口的一个子项。
            c证 = {"冷谱":证[:2] if 退 else 证[:1],"御章":证[:1],"五生":证}[术]
            跑([炉,"--术",c名,卷],退,c证)
            if 选.对拍:
                for 命令 in (py,[rust]):
                    跑([*命令,"--术",术,卷],退,证)
                跑([cpp,卷],1,证)
            print(c名,名,"合")
        诸案 = []
        添律谱案(诸案,原,改一处)
        添章诗案(诸案,原,改一处)
        添拟谱案(诸案,原,改一处)
        添歌舞案(诸案,原,改一处)
        for 名,术,文,退,证,对旧 in 诸案:
            if 术 not in ("冷谱","御章","韵脚","舞佾","移宫","歌器","投壶","舞表","宋舞","四始","诗乐","乡饮","人舞","二南","歌鼓","太常旧谱"):
                continue
            卷.write_text(文)
            证点 = 证 if 退<2 else ()
            回 = 跑([炉,"--术",术,卷],退,证点,证[0] if 退==2 else "")
            if 选.对拍:
                for 命令 in (py,[rust]):
                    另 = 跑([*命令,"--术",术,卷],退,证点)
                    if 退<2 and 回!=另:
                        raise RuntimeError(f"{名} {术}逐行回单不同")
                if 对旧:
                    跑([cpp,卷],2 if 退==2 else 1,证点)
            print(术,名,"合")
        验卷一(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验黍尺(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验尺法(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验卷二(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验面幂(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验幂积(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验立成(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验钟分(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验京表(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验旧律(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验管口(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验器用逐词(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验引方(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验谱(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验寻徽(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验旋宫(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验五声(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验琴瑟(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验审度(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验嘉量(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验河图(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验鼓钟(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验瑟谱(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验琴笙(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验箫籥(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验竹管(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验试律(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        验造管(跑,炉,卷,原,(py,rust,cpp) if 选.对拍 else None)
        试坏 = [("五生", 原.replace("分以上生。三分所生，去其","分以上生。○分所生，去其",1)),
              ("冷氏对词", 原.replace("慶源發祥世德惟崇致我祖宗開基建功","慶源!祥世德惟崇致我祖宗開基建功",1)),
              ("释奠", 原.replace("或為仲呂，或為黃鍾，或為太蔟","或為仲呂，或為黃鍾，或為闕名",1))]
        for 术,文 in 试坏:
            if 文==原: raise ValueError("试本未改动")
            卷.write_text(文)
            跑([炉,"--术",术,卷],2)
        卷.write_text(原)
        分 = [跑([炉,"--术",名,卷],退) for 名,退 in (("密率",0),("五生",1),("冷氏对词",0),("释奠",1),("冷谱",0),("御章",1),("移宫",0),("歌器",0),("投壶",0),("舞表",0),("宋舞",1),("舞佾",0),("韵脚",1),("开方",0),("旁通",1),("蕤宾",1),("九寸",1),("三黍",0),("四法",1),("起度",0),("钱尺",0),("篪钱",0),("七品",1),("周径",0),("律管",1),("面幂",1),("幂术",1),("实积",1),("同律",1),("立成",1),("生钟分",0),("朔余",0),("小分",0),("淮南",0),("旧法三黍",1),("郑蔡",0),("旧管积",0),("吹口",0),("候气",0),("造管",1),("试律",1),("竹管",1),("排箫",0),("器用",0),("夏籥",0),("古笛",0),("吹篪",0),("大小埙",0),("笙竽",1),("琴瑟尺",0),("律准",1),("五声倍半",0),("四清",0),("蔡氏围径",0),("律差",0),("定瑟",0),("七音琴",1),("笙定瑟",0),("民间笛谱",0),("关雎谱位",0),("关雎瑟指",0),("瑟指",0),("诸鼓",0),("钟磬",1),("器礼",0),("平衡",0),("审度五声",0),("累黍分度",0),("嘉量",0),("河图",1),("诗乐",1),("四始",1),("乡饮",0),("人舞",0),("二南",1),("歌鼓",0),("太常旧谱",1),("旋宫",0),("姜夔",0),("三调",1),("操缦",1),("操缦谱位",0),("六十调",1),("南风",0),("寻徽",0))]
        if 跑([炉,卷],1) != "".join(分): raise RuntimeError("全部与分跑不合")
        卷.write_bytes(b"\x00")
        跑([炉,卷],2)
        跑([炉,"--术","未收"],2)
    print("坏文、全部合跑与入口边界均合")


if __name__=="__main__":
    主()
