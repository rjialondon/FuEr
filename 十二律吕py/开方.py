"""卷一从句股开方至应钟倍数。原书多写一个圈，刊位会随之改变。"""
import re
from dataclasses import dataclass
from fractions import Fraction

from 密率 import 数字


@dataclass(frozen=True)
class 刊量:
    值: Fraction
    位宽: Fraction

    @classmethod
    def 从十进位(cls, 整, 小):
        格 = 10**len(小)
        return cls(Fraction(整*格 + int(小), 格), Fraction(1, 格))

    def 原位十进数(self):
        码 = self.值 / self.位宽
        位数 = len(str(self.位宽.denominator))-1
        文 = str(int(码)).zfill(位数+1)
        return 文[:-位数] + "." + 文[-位数:]

    def 包根(self, 实, 次, 取近=False):
        下 = self.值 - self.位宽/2 if 取近 else self.值
        return 下**次 <= 实 < (下+self.位宽)**次


def 读尺长(句):
    """卷一三根用尺、寸、分直到纤；末句「十寸○」另写整十寸。"""
    if 句.startswith("十寸○"):
        整, 句, 位列 = 1, 句[3:], "分厘毫絲忽微纖"
        小 = "0"    # 整十寸的寸个位
    else:
        if len(句) < 2 or 句[1] != "尺" or 句[0] not in 数字:
            raise ValueError("长数缺尺位")
        整, 句, 位列 = 数字.index(句[0]), 句[2:], "寸分厘毫絲忽微纖"
        小 = ""
    for 位 in 位列:
        if not 句 or 句[0] not in 数字:
            raise ValueError(f"长数缺{位}位")
        字, 句 = 句[0], 句[1:]
        if 句.startswith(位):
            句 = 句[1:]
        elif 字 != "○":
            raise ValueError(f"长数的{位}位名有差")
        小 += str(数字.index(字))
    if not re.fullmatch(f"[{数字}]+", 句):
        raise ValueError("长数纤下尾数有差")
    return 刊量.从十进位(整, 小+"".join(str(数字.index(字)) for 字 in 句))


def 末句除率(段):
    原句 = re.search("是故各律皆以黃鍾正數十寸乘之為實，皆以應鍾倍數([^，。]+)為法除之，即得其次律也。", 段)
    if not 原句 or not 原句[1].startswith("十寸○"):
        raise ValueError("缺黄钟十寸或应钟除率的整十寸首位")
    return 读尺长(原句[1])


def 整数(句):
    # 本段整数位只用千、百、十和个。位次递降；十或百可单独作首。
    if not 句:
        raise ValueError("缺整数")
    总, 前位 = 0, 10000
    while 句:
        字 = 句[0]
        if 字 in 数字[1:]:
            数, 句 = 数字.index(字), 句[1:]
        elif 字 in "十百" and 前位 == 10000:
            数 = 1
        else:
            raise ValueError(f"整数有未识字位「{句}」")
        位 = {"千":1000, "百":100, "十":10}.get(句[:1], 1)
        if 位 >= 前位:
            raise ValueError("整数位次有差")
        总 += 数*位
        前位 = 位
        if 位 > 1:
            句 = 句[1:]
    return 总


def 读积(句, 次):
    整, 界, 句 = 句.partition("寸")
    if not 界 or not 整:
        raise ValueError("积数缺整寸")
    小 = ""
    for 单位 in "分厘毫絲忽":
        组, 界, 句 = 句.partition(单位)
        # 每个非零位随百、十位名，圈只占位。组尾圈在单位之后。
        位串 = [数字.index(字) for 字 in 组 if 字 in 数字]
        补圈 = 次-len(位串)
        if not 界 or not 位串 or 补圈 < 0 or not 句.startswith("○"*补圈):
            raise ValueError(f"{次}次积{单位}组位数有差")
        位串.extend([0]*补圈)
        字形 = "".join(数字[值] + (("", "十", "百")[次-i-1] if 值 and 次-i-1 else "")
                     for i, 值 in enumerate(位串))
        if 组+"○"*补圈 != 字形:
            raise ValueError(f"{次}次积{单位}组位名有差")
        小 += "".join(map(str, 位串))
        句 = 句[补圈:]
    if not 句 or any(字 not in 数字 for 字 in 句):
        raise ValueError("积数忽下尾数有差")
    return 刊量.从十进位(整数(整), 小+"".join(str(数字.index(字)) for 字 in 句))


def 复算开方(正文):
    首 = "度本起於黃鍾之長，則黃鍾之長即度法一尺。命平方一尺為黃鍾之率。東西"
    各行 = 正文.splitlines()
    全文 = "".join(各行)
    起 = 全文.find(首)
    终 = 全文.find("其詳如左。", 起)
    if 起 < 0 or 终 < 0:
        raise ValueError("缺卷一句股开方段")
    已读 = 0
    for 行, 内容 in enumerate(各行, 1):
        已读 += len(内容)
        if 已读 > 起:
            break
    print(f"L{行} 卷一句股开方")
    段 = 全文[起+len(首):终]
    位 = 0

    def 读至(界):
        nonlocal 位
        尾 = 段.find(界, 位)
        if 尾 < 0:
            raise ValueError(f"开方原句缺「{界}」")
        字 = 段[位:尾]
        位 = 尾+len(界)
        return 字

    句 = 整数(读至("寸為句，自乘得"))
    句幂 = 整数(读至("寸為句冪；南北"))
    股 = 整数(读至("寸為股，自乘得"))
    股幂 = 整数(读至("寸為股冪：相並共得"))
    弦幂 = 整数(读至("寸為弦冪。乃置弦冪為實，開平方法除之，得弦"))
    弦 = 读尺长(读至("為方之斜，即圓之徑，亦即蕤賓倍律之率。以句"))
    再句 = 整数(读至("寸乘之，得平方積"))
    面 = 读积(读至("為實，開平方法除之，得"), 2)
    南吕 = 读尺长(读至("，即南呂倍律之率。仍以句"))
    三句 = 整数(读至("寸乘之，又以股"))
    三股 = 整数(读至("寸乘之，得立方積"))
    体 = 读积(读至("為實，開立方法除之，得"), 3)
    应钟 = 读尺长(读至("，即應鍾倍律之率。"))
    除率 = 末句除率(段[位:])

    def 判(条件):
        return "合" if 条件 else "有差"

    相并 = 句**2 == 句幂 and 股**2 == 股幂 and 句幂+股幂 == 弦幂
    print(f"句股自乘相并 {句幂}+{股幂}={弦幂} 平方寸  {判(相并)}")
    实 = Fraction(弦幂, 100)
    舍尾, 取近 = 弦.包根(实, 2), 弦.包根(实, 2, True)
    print(f"从书载弦幂开平方：舍尾{判(舍尾)}，取最近位{判(取近)}")
    乘数合 = 句 == 再句 == 三句 and 股 == 三股
    print(f"再乘所用句股与起数{判(乘数合)}")
    诸合 = [相并, 舍尾 or 取近, 乘数合]
    # 尺长先乘十归寸，再乘书载句股。数值与刊位宽度分开核。
    for 名, 长, 倍, 积, 次, 根 in (
        ("平方积", 弦, 10*再句, 面, 2, 南吕), ("立方积", 南吕, 10*三句*三股, 体, 3, 应钟)
    ):
        数合 = 长.值*倍 == 积.值
        位合 = 长.位宽*倍 == 积.位宽
        根合 = 根.包根(积.值 / 10**次, 次)
        print(f"{名}书载 {积.原位十进数()}，前刊数乘后{判(数合)}，末位宽度{判(位合)}")
        print(f"从书面{名}开方，舍尾到下一书载长数 {判(根合)}")
        诸合.extend((数合, 位合, 根合))
    print(f"应钟倍数 {除率.原位十进数()} 尺")
    print(f"末句应钟倍数与立方根同值同位 {判(应钟 == 除率)}")
    for 律, 根, 次 in (("蕤宾", 弦, 2), ("南吕", 南吕, 4), ("应钟", 应钟, 12)):
        print(f"{律}直接开{次}次根：舍尾{判(根.包根(2, 次))}，取最近位{判(根.包根(2, 次, True))}")
    return all(诸合) and 应钟 == 除率
