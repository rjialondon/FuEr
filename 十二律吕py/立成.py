"""卷三六栏立成。按书面次序读格，仅在读到指定同栏注时展开到另一栏。"""
from dataclasses import dataclass
from fractions import Fraction

from 密率 import 数字, 律序
from 律管 import 刊界, 共值, 部名
from 实积 import 立成题
from 旁通 import 转码


# 每个实刊栏十二律。最后一项为夹注指向的另一量，组次顺延一组。
栏序 = (
    ("通長",0,"（尺寸分）",None), ("通長",1,"（尺寸分）",None), ("通長",2,"（寸分）",None),
    ("外周",0,"（寸分）",None), ("內周",0,"（寸分）","外周"), ("內周",1,"（寸分）","外周"),
    ("內周",2,"（分）",None), ("外徑",0,"（分）",None), ("內徑",0,"（分）","外徑"),
    ("內徑",1,"（分）","外徑"), ("內徑",2,"（分）",None), ("麵冪",0,"（分）",None),
    ("麵冪",1,"",None), ("麵冪",2,"",None),
)


def 独算整码(首方, 步, 十二步减半, 格尺):
    """由首数平方求第几步的刊位整数。根以下舍尾，整根取本数。"""
    if 首方 <= 0 or 步 < 0 or 格尺 <= 0:
        raise ValueError("独算须用正首方、正格尺及非负律步")
    次 = 2*步 if 十二步减半 else 步
    目标 = (Fraction(首方)*格尺**2)**12 / (1 << 次)
    整 = 目标.numerator // 目标.denominator
    下, 上 = 0, 1 << ((整.bit_length()+23)//24)
    while 上-下 > 1:
        中 = (上+下)//2
        if 中**24 <= 整:
            下 = 中
        else:
            上 = 中
    return 下


@dataclass
class 栏账:
    前: int = 0
    后: int = 0
    独: int = 0
    总: int = 0


def 核立成(全文, 行号, 管表, 面积, 方比):
    左 = 全文.index(立成题,全文.index("## 律吕精义·内篇卷三")) + len(立成题)
    右 = 全文.index("倍律實積：",左)
    位 = 左
    def 读(词):
        nonlocal 位
        if not 全文.startswith(词,位,右):
            raise ValueError(f"L{行号(位)} 立成应有 {词}")
        位 += len(词)

    首径, 首长 = (管表[名][0][0].界 for 名 in ("內徑","通長"))
    if any(x is None or x.下 != x.上 or x.下 <= 0 for x in (首径,首长)):
        raise ValueError("六栏立成须从倍黄钟确定的内径、通长起算")
    首方 = {名:首径.下**2*比 for 名,比 in zip(("外周","外徑","內徑","內周"),方比)}
    首方.update(麵冪=首径.下**4*Fraction(50,81), 通長=首长.下**2)
    短表 = dict(管表, 麵冪=面积)
    账 = {名:栏账() for 名 in 首方}
    格尺 = 10**15
    实刊 = 刊合 = 0
    for 名, 组, 位头, 借栏 in 栏序:
        读(部名[组]+名+"：")
        读(位头)
        for n, 律 in enumerate(律序):
            读(律)
            行 = 行号(位)
            字 = 全文[位:位+18]
            if 位+18 > 右 or len(字) != 18 or any(单 not in 数字 for 单 in 字):
                raise ValueError(f"L{行} 立成数词不足十八位或遇异字")
            位 += 18
            if 位 < 右 and 全文[位] in 数字:
                raise ValueError(f"L{行} 立成数词多于十八位")
            码 = int(字.translate(转码))
            格 = 刊界(Fraction(码,格尺),Fraction(码+1,格尺))
            各栏 = [(名,组)]
            if 借栏:
                if n == 0:
                    读(f"【與{部名[组+1]}{借栏}同】")
                各栏.append((借栏,组+1))
            实刊 += 1
            for 所指, 组位 in 各栏:
                i = 组位*12+n
                记 = 账[所指]
                记.总 += 1
                称 = 部名[组位]+律+所指
                for 侧, 读法 in enumerate(("前句","后句")):
                    项 = 短表[所指][侧][i]
                    if 项.界 and 共值((项.界,格)):
                        if 侧 == 0:
                            记.前 += 1
                        else:
                            记.后 += 1
                    else:
                        print(f"L{行} {称} 对{读法} L{项.行}「{项.字}」{'有差' if 项.界 else '缺读'}")
                算 = 独算整码(首方[所指],i,所指 in ("通長","麵冪"),格尺)
                if 算 == 码:
                    记.独 += 1
                    刊合 += 所指 == 名
                else:
                    print(f"L{行} {称} 立成与独算相差 {码-算} 个末位单位（刊减算）")
    if 位 != 右:
        raise ValueError(f"L{行号(位)} 六栏立成之后仍有余字")
    for 名, 记 in 账.items():
        print(f"{名}立成：前句 {记.前}/{记.总}，后句 {记.后}/{记.总}，独算 {记.独}/{记.总}")
    print(f"六栏立成实刊 {实刊} 格，独算舍尾相合 {刊合}/{实刊}")
    return 刊合 == 实刊 == 168 and all(记.前 == 记.后 == 记.独 == 记.总 == 36 for 记 in 账.values())
