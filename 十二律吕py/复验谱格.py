"""逐行读取十八题的实际命令输出，独立核手位、词位、影页及两章的复用。"""
from collections import Counter
import re
import subprocess
import sys
from pathlib import Path
import tempfile

高 = {46:1357,47:1355,48:1363,49:1370,50:1366}


def 核格(回单):
    段位, 框次 = Counter(), Counter()
    框位 = {}
    撮数 = 0
    见题 = set()
    各章 = ("滄浪之水清兮之水清兮可以濯我纓兮","滄浪之水濁兮之水濁兮可以濯我足兮")
    for 行 in 回单.splitlines():
        if not 行.startswith("谱格\t"):
            continue
        标, 页, 徽, 按, 散, 长, 章, 序, 字, 奏, 用, 链 = 行.split("\t")
        页, 徽, 按, 散, 长, 章, 序 = map(int,(页,徽,按,散,长,章,序))
        if 页 not in 高 or not (1<=按<=7 and 1<=散<=7) or 散-按 not in {9:(3,-2),10:(2,-3)}.get(徽,()):
            raise ValueError("影题页码、弦号或徽距有差")
        键 = (徽,按,散,长,章)
        段位[键] += 1
        见题.add((徽,按,散))
        if 长 not in (13,16) or 章 not in (1,2) or not 1<=序==段位[键]<=长:
            raise ValueError("谱格段内有重位或跳位")
        长词 = 各章[章-1]
        词 = 长词 if 长==16 else 长词.replace("兮","")
        if 长==13 and 序 in (5,8,13):
            应奏, 应用 = "撮", f"{散}+{按}"
            撮数 += 1
        else:
            行位 = 序 if 长==16 else 序+(序>5)+(序>8)
            应奏, 应用 = ("散",str(散)) if 行位%2 else ("按",str(按))
        if (字,奏,用)!=(词[序-1],应奏,应用):
            raise ValueError("谱格词字、按散或弦号有差")
        合 = re.fullmatch(f"影本旁证/哈佛本第九册/{页:03}全页.jpg#xywh=([0-9]+),([0-9]+),64,52",链)
        if not 合 or int(合[1])+64>1700 or int(合[2])+52>高[页]:
            raise ValueError("谱框越界或未指向本题原页")
        位 = (徽,按,散,长,序)
        if 框位.setdefault(链,位)!=位:
            raise ValueError("同一谱框跨题或跨字位")
        框次[链,章] += 1
    if not (len(见题)==18 and len(段位)==72 and all(n==键[3] for 键,n in 段位.items())
            and sum(段位.values())==1044 and 撮数==108 and len(框位)==522
            and all(框次[链,1]==框次[链,2]==1 for 链 in 框位)):
        raise ValueError("十八题的字位或两章所用影框未齐")


def 复验谱格(原文, 路径, 对拍):
    with tempfile.TemporaryDirectory() as 工作:
        卷 = Path(工作)/"试读.md"
        def 跑(名, 内容, 退, 诸讯, 同拍=True):
            卷.write_text(内容,encoding="utf-8")
            程 = subprocess.run([sys.executable,"-B",str(路径/"十二律吕.py"),"--术","操缦谱位",str(卷)],capture_output=True,text=True,timeout=60)
            if 程.returncode!=退 or any(讯 not in 程.stdout+程.stderr for 讯 in 诸讯):
                raise ValueError(f"{名} 退 {程.returncode}，应见 {诸讯}")
            if 对拍 and 同拍:
                旧 = subprocess.run([str(对拍.resolve()),str(卷),"--操缦谱位"],capture_output=True,text=True,timeout=60)
                if 旧.returncode!=退 or 旧.stdout!=程.stdout:
                    raise ValueError(名+" C++ 独立谱位入口输出有差")
            if 名=="十八题原格":
                核格(程.stdout)
            print(名+"　合")
        跑("十八题原格",原文,0,("十八题两段展开 1044 字位、其中齐撮 108 字位 合","十八首题名与寻徽口诀 合"))
        for 名,旧,新,讯 in [
            ("十八题减一首","△先學五音操縵共十八首","△先學五音操縵共十七首","影题 18/17"),
            ("十八题角改十徽","惟角音按九徽，其餘皆按十徽","惟角音按十徽，其餘皆按十徽","十八首题名与寻徽口诀 待核"),
            ("首章清兮换句界","滄浪之水清兮，之水清兮","滄浪之水清，兮之水清兮","十八题两段展开 0 字位"),
            ("重作改三章","從頭再作，是為二章","從頭再作，是為三章","十八题两段展开 0 字位"),
            ("吸气两段","笙吸入一口氣，亦彈操縵一段","笙吸入一口氣，亦彈操縵二段","笙呼吸各一口，琴各配一段 待核"),
            ("长短式同字数","故不用齊撮；十三字者","故不用齊撮；十六字者","十八题两段展开 0 字位"),
        ]:
            if 原文.count(旧)!=1:
                raise ValueError(名+"试读处待核")
            跑(名,原文.replace(旧,新),1,(讯,))
