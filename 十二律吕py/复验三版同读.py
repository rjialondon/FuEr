"""以三种现役实现同读跨卷歌词、列律次数和五生引文。"""
import argparse
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


def 改一处(原, 旧, 新):
    if 原.count(旧) != 1:
        raise ValueError(f"试本未能唯一定位「{旧}」")
    return 原.replace(旧, 新)


def 试本列(原):
    首 = "今依冷氏舊譜推衍三譜如左。"
    尾 = "△五音譜類仿對類之書作"
    前, 谱段 = 原.split(首)
    谱, 后 = 谱段.split(尾)
    if 谱.count("慶源發祥") != 4:
        raise ValueError("四曲词首待核")
    释奠 = 原
    for 旧, 新 in (("度越剛聖【見今所用譜", "度越前聖【見今所用譜"),
                    ("維持王化【見今所用譜", "惟持王化【見今所用譜"),
                    ("頒行諧】", "頒行譜】"), ("頌行譜】", "頒行譜】")):
        释奠 = 改一处(释奠, 旧, 新)
    三律 = "或為仲呂，或為黃鍾，或為太蔟"
    整分 = 原
    for 旧, 新 in (("斷兩節間，其長三寸九分而吹之", "斷兩節間，其長二尺四寸三分而吹之"),
                    ("若以三寸九分為黃鍾，如呂氏", "若以二尺四寸三分為黃鍾，如呂氏"),
                    ("至於應鍾止長一寸八分四厘八毫八絲", "至於應鍾止長一尺二寸八分")):
        整分 = 改一处(整分, 旧, 新)
    前五 = "《季夏六月紀》又曰：『黃鍾生林鍾，林鍾生太蔟，太蔟生南呂，南呂生姑洗，姑洗生應鍾，"
    yield "卷二卷三原词", "冷谱", 原, 0, ("太常首曲 4/4", "拟冷氏四曲合")
    yield "四首同改一字", "冷谱", 前+首+谱.replace("慶源發祥", "慶源發詳")+尾+后, 1, ("同词 4/4", "太常首曲 0/4", "拟冷氏四曲有差")
    yield "按语恰列三次", "御章", 释奠, 0, ("实列 3 次，异律 3 种", "释奠文句合")
    yield "三律再列黄钟", "御章", 改一处(释奠, 三律, 三律+"，或為黃鍾"), 1, ("实列 4 次，异律 3 种", "释奠文句有待核")
    yield "整分五生", "五生", 整分, 0, ("应钟独算128，书载128", "逐对 11/11", "对季本所引末数 合")
    yield "第六次易律", "五生", 改一处(整分, 前五+"應鍾生蕤賓", 前五+"應鍾生林鍾"), 1, ("应钟独算128，书载128", "逐对 10/11", "对季本所引末数 待核")
    yield "下生单改分母", "五生", 改一处(整分, "分以上生。三分所生，去其", "分以上生。四分所生，去其"), 1, ("应钟独算729/4，书载128", "逐对 11/11", "对季本所引末数 待核")


def 主():
    本处 = Path(__file__).resolve().parent
    参数 = argparse.ArgumentParser(description=__doc__)
    参数.add_argument("--cpp", required=True, type=Path)
    参数.add_argument("--rust", required=True, type=Path)
    参数.add_argument("--底稿", type=Path, default=本处.parent/"文本底稿/乐律全书·律吕精义.md")
    选 = 参数.parse_args()
    with TemporaryDirectory() as 临:
        卷 = Path(临)/"试本.md"
        for 名, 术, 文, 退, 证点 in 试本列(选.底稿.read_text(encoding="utf-8")):
            卷.write_text(文, encoding="utf-8")
            for 版, 命令, 应退 in (
                ("Python", [sys.executable, "-B", 本处/"十二律吕.py", "--术", 术, 卷], 退),
                ("Rust", [选.rust.resolve(), "--术", 术, 卷], 退),
                ("C++", [选.cpp.resolve(), 卷], 1),
            ):
                # C++ 运行全书，其他术仍有差；须核本术回单。
                跑 = subprocess.run(命令, capture_output=True, text=True, timeout=60)
                if 跑.returncode != 应退 or any(证 not in 跑.stdout for 证 in 证点):
                    raise RuntimeError(f"{版} {名} 实退 {跑.returncode}，应见 {证点}。{跑.stderr}")
            print(f"{名}　三版同读")


if __name__ == "__main__":
    主()
