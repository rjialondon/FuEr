"""《律吕精义》内篇卷一「新造密率二種」。读数与数学复算各走一路。"""
from bisect import bisect_right
from dataclasses import dataclass
from itertools import accumulate

律序 = "黃鍾 大呂 太蔟 夾鍾 姑洗 仲呂 蕤賓 林鍾 夷則 南呂 無射 應鍾".split()
数字 = "○一二三四五六七八九"
表首 = "新造密率二種【倍律命寸為兆，正律命寸為億，欲初學者知命法之變通云耳。】"
段尾 = "論曰：造率始於黃鍾"


@dataclass(frozen=True)
class 律数:
    表: str
    律: str
    行: int
    原字: str
    刊数: int
    独算: int


def 四位原字(四位, 组名):
    字串 = "".join(数字[int(位)] + (单位 if 位 != "0" else "")
                 for 位, 单位 in zip(四位, ("千", "百", "十", "")))
    if not 组名 or 四位 == "0000":
        return 字串 + 组名
    # 本段逢万、亿，组末的占位圈移到组名后面。
    首 = 字串.rstrip("○")
    return 首 + 组名 + 字串[len(首):]


def 读刊数(原字, 倍律, 首律):
    大位, 位数 = ("兆", 16) if 倍律 else ("億", 8)
    if 首律:
        期望 = "二十兆" if 倍律 else "十億"
        if 原字 != 期望:
            raise ValueError(f"黄钟首数应为「{期望}」")
        return (20 if 倍律 else 10) * 10**位数
    头, 界, 尾 = 原字.partition(大位)
    if 倍律:
        if 头 == "十":
            高 = 10
            if not 尾.startswith("○"):
                raise ValueError("十兆之后缺个位圈")
            尾 = 尾[1:]
        elif len(头) == 2 and 头[0] == "十" and 头[1] in 数字[1:]:
            高 = 10 + 数字.index(头[1])
        else:
            raise ValueError("兆数首部字位有差")
    elif len(头) == 1 and 头 in 数字[1:]:
        高 = 数字.index(头)
    else:
        raise ValueError("亿数首部字位有差")
    位串 = "".join(str(数字.index(字)) for 字 in 尾 if 字 in 数字)
    if not 界 or len(位串) != 位数:
        raise ValueError(f"{大位}下应有{位数}位")
    组名 = ("萬", "億", "萬", "") if 倍律 else ("萬", "")
    还原 = "".join(四位原字(位串[i*4:i*4+4], 名) for i, 名 in enumerate(组名))
    if 还原 != 尾:
        raise ValueError("圈位或千百十、万亿位置有差")
    return 高 * 10**位数 + int(位串)


def 按刊位舍尾(黄钟, 律步):
    """最大整数 n，使 n**12 * 2**律步 <= 黄钟**12。"""
    起实 = 黄钟**12
    下, 上 = 0, 黄钟 + 1
    while 上 - 下 > 1:
        中 = (上 + 下) // 2
        if (中**12 << 律步) <= 起实:
            下 = 中
        else:
            上 = 中
    return 下


def 读两表(正文):
    行文 = 正文.splitlines()
    行尾 = list(accumulate(map(len, 行文)))
    串 = "".join(行文)
    起 = 串.find(表首)
    if 起 < 0:
        raise ValueError("缺卷一新造密率二种表题或原注")
    位 = 起 + len(表首)
    末 = 串.find(段尾, 位)
    if 末 < 0:
        raise ValueError("缺新造密率段尾")
    结果 = []
    for 倍律, 表, 基 in ((True, "倍律兆", 20*10**16), (False, "正律亿", 10**9)):
        for 步, 名 in enumerate(律序):
            行 = bisect_right(行尾, 位) + 1
            题 = 名 + "之率"
            try:
                if not 串.startswith(题, 位):
                    raise ValueError(f"应见{题}")
                位 += len(题)
                if 步 == 0:
                    注 = "【本是二十寸，命作二十兆。】" if 倍律 else "【本是十寸，命作十億。】"
                    终 = 串.index(注, 位, 末)
                    原字 = 串[位:终]
                    位 = 终 + len(注)
                else:
                    下题 = 律序[(步 + 1) % 12] + "之率"
                    终 = 末 if 步 == 11 and not 倍律 else 串.index(下题, 位, 末)
                    原字 = 串[位:终]
                    位 = 终
                刊数 = 读刊数(原字, 倍律, 步 == 0)
            except ValueError as 错:
                raise ValueError(f"L{行} {表} {名}「{题}」读表有误：{错}") from 错
            结果.append(律数(表, 名, 行, 原字, 刊数, 按刊位舍尾(基, 步)))
    return 结果
