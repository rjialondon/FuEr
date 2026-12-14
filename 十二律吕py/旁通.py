"""内篇卷一《積算旁通圖》。长数以尺下二十四位的整数记账。"""
import re
from bisect import bisect_right
from fractions import Fraction
from itertools import accumulate

from 开方 import 末句除率, 读尺长
from 密率 import 律序, 数字, 按刊位舍尾

一尺 = 10**24
转码 = str.maketrans(数字, "0123456789")
图题 = "積算旁通圖【此條命尺為京，後條或命寸為兆，或命寸為億，蓋欲多列位數，見開方之妙也。】"
首注 = "【本是二尺，進作二百寸為實，以上文所載應鍾倍律之數十寸五分有奇為法除之，餘條仿此。】"


def 读除率(开方段):
    率 = 末句除率(开方段)
    if 率.位宽 != Fraction(1, 一尺):
        raise ValueError("应钟倍数须载至尺下二十四位")
    return 率.值


def 读旁通(正文):
    各行 = 正文.splitlines()
    行尾 = list(accumulate(map(len, 各行)))
    全文 = "".join(各行)
    起 = 全文.find(图题)
    if 起 < 0:
        raise ValueError("缺积算旁通图题或命尺原注")
    除率 = 读除率(全文[:起])
    位 = 起 + len(图题)
    表 = []
    for 步, 律 in enumerate(律序):
        行 = bisect_right(行尾, 位) + 1
        数文 = re.match(f"[{数字}]+", 全文[位:位+26])
        if not 数文 or len(数文[0]) != (25 if 步 else 1):
            raise ValueError(f"L{行} 旁通 {律} 刊数字位有差")
        原字 = 数文[0]
        刊数 = int(原字.translate(转码))
        位 += len(原字)
        if 步 == 0:
            if 原字 != "二" or not 全文.startswith(首注, 位):
                raise ValueError(f"L{行} 旁通黄钟须从二尺起算")
            位 += len(首注)
            刊数 *= 一尺
        表.append((行, 刊数))
        下律 = 律序[(步+1) % 12]
        注 = f"右乃{律}倍律積算【置{律}倍律積算進一位為實，以應鍾倍律積算為法除之，得{下律}"
        if not 全文.startswith(注, 位):
            raise ValueError(f"L{行} 旁通 {律} 至 {下律} 的积算注文有差")
        位 += len(注)
        if 全文.startswith("。", 位):
            位 += 1
        if not 全文.startswith("】", 位):
            raise ValueError(f"L{行} 旁通注文未收")
        位 += 1
    if not 全文.startswith("新造密率二種", 位):
        raise ValueError("应钟回黄钟后有多余字或缺二表题")
    return 除率, 表


def 读蕤宾弦长(正文):
    开方段 = "".join(正文.splitlines()).partition(图题)[0]
    弦句 = re.search(r"乃置弦冪為實，開平方法除之，得弦([^，。]+?)為方之斜，即圓之徑，亦即蕤賓倍律之率。", 开方段)
    if not 弦句:
        raise ValueError("缺蕤宾倍律的开方弦长")
    return 读尺长(弦句[1]).值


def 复算旁通(正文, 两表):
    除率, 书率 = 读旁通(正文)
    弦尺 = 读蕤宾弦长(正文)
    独算合 = 0
    for 步, (行, 刊数) in enumerate(书率[1:], 1):
        理论 = 按刊位舍尾(2*一尺, 步)
        if 刊数 == 理论:
            独算合 += 1
        else:
            print(f"L{行} 旁通{律序[步]} 刊减十二次根舍尾 {刊数-理论:+d} 个末位单位")
    print(f"旁通直接开根舍尾合 {独算合}/11")
    for 法 in ("留全商", "逐步取位", "从前行刊数"):
        for 近 in (False, True):
            前 = 书率[0][1]
            合 = 0
            for 步 in range(1, 13):
                if 法 == "从前行刊数":
                    前 = 书率[步-1][1]
                商 = 前 / 除率
                列数 = int(商 + Fraction(1, 2)) if 近 else int(商)
                if 步 < 12:
                    行, 刊数 = 书率[步]
                    if 列数 == 刊数:
                        合 += 1
                    elif 法 == "逐步取位" and not 近:
                        print(f"L{行} {律序[步]} 逐步取位舍尾，算减刊 {列数-刊数} 个末位单位")
                前 = 列数 if 法 == "逐步取位" else 商
            取位 = "取近" if 近 else "舍尾"
            收 = "恰为一尺" if 商 == 一尺 else "有余差"
            print(f"旁通固定除率 {法}{取位}：十一刊数合 {合}/11，末步取位减一尺 {列数-一尺} 个末位单位；取位前{收}")
            if 法 == "留全商" and not 近:
                余 = 商 - 一尺
                if 余.denominator == 1:
                    print(f"十二除全商减一尺（末位单位） = {余}")
                else:
                    下 = 余.numerator // 余.denominator
                    print(f"十二除全商减一尺（末位单位） 在 ({下}, {下+1}) 内")
            if 法 == "逐步取位" and not 近:
                逐步合 = 合 == 11 and 商 == 一尺
    兆合 = 亿合 = 0
    for (行, 刊数), 兆, 亿 in zip(书率, 两表[:12], 两表[12:]):
        折兆 = 刊数 * 10 * 10**16 // 一尺
        折亿 = 刊数 * 5 * 10**8 // 一尺
        兆合 += 折兆 == 兆.刊数
        亿合 += 折亿 == 亿.刊数
        if 兆.律 == "蕤賓":
            每兆末位 = 一尺 // (10*10**16)
            兆折回 = 兆.刊数 * 每兆末位
            print(f"蕤宾兆数折回倍尺：旁通刊数高出 {刊数-兆折回}，开方弦长高出 {弦尺*一尺-兆折回}（旁通末位单位），一兆末位占 {每兆末位} 个单位")
        if 折兆 != 兆.刊数 or 折亿 != 亿.刊数:
            print(f"L{行} {兆.律} 旁通折兆差 {折兆-兆.刊数:+d}，直折亿差 {折亿-亿.刊数:+d}")
    print(f"旁通倍尺转倍律兆 {兆合}/12，旁通直转正律亿 {亿合}/12")
    return 逐步合 and 兆合 == 亿合 == 12
