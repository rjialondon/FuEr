"""卷三面幂表。面积以平方分计，每个小位是一组两位。"""
import re
from fractions import Fraction

from 三黍 import 亿数
from 密率 import 数字, 律序
from 律管 import 刊界, 共值, 核逐表, 部名
from 旁通 import 转码


def 读面幂(文):
    原字 = 文
    值, 宽 = 0, Fraction(1)
    for 位, 单位 in enumerate("分厘毫絲忽"):
        组, 隔, 文 = 文.partition(单位)
        if not 隔 or not 组:
            raise ValueError(f"面积缺{单位}位「{原字}」")
        if 位 and 组 == "○○":
            数 = 0
        elif 位:
            if not re.fullmatch(r"○[一二三四五六七八九]|[一二三四五六七八九]?十[一二三四五六七八九]?", 组):
                raise ValueError(f"面积{单位}的两位数待核「{组}」")
            数 = 亿数(组.lstrip("○"))
        else:
            数 = 0 if 组 == "○" else 亿数(组)
        值 += 数*宽
        if 组.endswith("十") and 文.startswith("○"):
            文 = 文[1:]
        if not 文:
            return 刊界(值, 值+宽 if 位 else 值)
        宽 /= 100
    raise ValueError(f"面积忽位之后仍有余字「{文}」")


def 同向积(甲, 乙):
    # 各律的周、径、面幂都是正数。
    return 刊界(甲.下*乙.下, 甲.上*乙.上)


def 应钟长率(全文, 行号):
    题 = "右乃無射倍律積算【置無射倍律積算進一位為實，以應鍾倍律積算為法除之，得應鍾。】"
    句 = re.search(题 + f"(一[{数字}]+)右乃應鍾倍律積算", 全文)
    if 句 is None or 全文.count(题) != 1:
        raise ValueError("卷一应钟积算长率缺失或重出")
    位宽 = Fraction(1, 10**(len(句[1])-1))
    值 = int(句[1].translate(转码))*位宽
    return 刊界(值, 值+位宽), 行号(句.start(1))


def 仿六术(管表, 面积):
    # 卷三「周求冪」「徑求冪」分别折成周四次、径四次与面积平方的关系。
    周比 = 4 * Fraction(9,40)**4 * Fraction(100,162)
    径比 = Fraction(100,162)
    各合 = [0]*6
    径合 = 0
    for i, 项 in enumerate(面积):
        径项 = 管表["內徑"][0][i]
        周项 = 管表["內周"][0][i]
        径, 周, 幂 = 径项.界, 周项.界, 项.界
        径幂合 = 径 and 幂 and 共值((径.换算(4,径比), 幂.换算(2,1)))
        if 径幂合:
            径合 += 1
        else:
            print(f"{部名[i//12]}{律序[i%12]} 径幂待核 L{径项.行}「{径项.字}」 L{项.行}「{项.字}」")
        if not i:
            continue
        if 周 and 幂:
            各合[0] += 共值((周.换算(4,周比), 幂.换算(2,1)))
            各合[1] += 共值((幂.换算(2,1/周比), 周.换算(4,1)))
        if 径 and 幂:
            各合[2] += 径幂合
            各合[3] += 共值((幂.换算(2,1/径比), 径.换算(4,1)))
        if 周 and 径 and 幂:
            各合[4] += 共值((同向积(周,径).换算(1,Fraction(1,4)), 幂))
            各合[5] += 共值((同向积(周.换算(1,Fraction(1,2)),径.换算(1,Fraction(1,2))), 幂))
    print(f"内径与面积同位共解 {径合}/36")
    print("大吕以下三十五律据得数仿六术，各术末数相容 ", " ".join(f"{合}/35" for 合 in 各合),
          "（正反算同一关系；无逐步书值）", sep="")
    return 径合 == 36 and all(合 == 35 for 合 in 各合)


def 读面幂表(全文, 行号):
    卷首 = 全文.index("## 律吕精义·内篇卷三")
    起 = 全文.index("次求三十六律麵冪真數", 卷首)
    末 = 全文.index("次求三十六律實積真數，", 起)
    return 核逐表(全文, 行号, 起, 末, "麵冪", 读面幂)


def 核面幂(全文, 行号, 管表, 面积=None):
    得, 置, 表合 = 面积 if 面积 is not None else 读面幂表(全文, 行号)
    长率, 行 = 应钟长率(全文, 行号)
    长合 = 0
    for 上, 下 in zip(置, 得[1:]):
        if 上.界 and 下.界 and 共值((上.界, 同向积(下.界,长率))):
            长合 += 1
        else:
            print(f"L{上.行} 另取积算长率仍有差")
    print(f"另取 L{行} 应钟倍律长率试算 {长合}/35 相容（含除数异字句）")
    横合 = 仿六术(管表, 得)
    return 表合 and 长合 == 35 and 横合
