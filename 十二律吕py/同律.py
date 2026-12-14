"""同一律的倍、正、半三组，各取七个书值归到正律，再验长乘面积。"""
from fractions import Fraction

from 密率 import 律序
from 律管 import 刊界, 共值, 部名
from 面幂 import 同向积


def 核同律(管表, 面积, 实积, 周径方比):
    周径 = dict(zip(("外周","外徑","內徑","內周"),周径方比))
    七表 = [(名,管表[名]) for 名 in 周径]+[("麵冪",面积),("通長",管表["通長"]),("實積",实积)]
    全合 = True
    for 侧, 称 in enumerate(("得数","置数")):
        数合 = 数差 = 数缺 = 0
        for 序, 律 in enumerate(律序):
            诸据 = {名: [] for 名 in ("通长","面幂平方","实积平方")}
            缺 = 差 = False
            题 = "三组"+称+律
            for 组, 率 in enumerate((Fraction(1,2), Fraction(1), Fraction(2))):
                位 = 组*12+序
                for 名, 表 in 七表:
                    项 = 表[侧][位]
                    据 = f"{部名[组]}{名} L{项.行}「{项.字}」"
                    if 项.界 is None:
                        print(f"{题} 缺读 {据}")
                        缺 = True
                        continue
                    if 项.界.上 <= 0:
                        print(f"{题} 管尺寸须为正 {据}")
                        差 = True
                        continue
                    if 名 in 周径:
                        栏 = "面幂平方"
                        界 = 项.界.换算(4,(率/周径[名])**2*Fraction(50,81))
                    elif 名 == "麵冪":
                        栏, 界 = "面幂平方", 项.界.换算(2,率**2)
                    elif 名 == "實積":
                        栏, 界 = "实积平方", 项.界.换算(2,率**4)
                    else:
                        栏, 界 = "通长", 项.界.换算(1,率)
                    诸据[栏].append((界,据))
            交 = {}
            for 栏, 据 in 诸据.items():
                if not 据:
                    continue
                下, 下据 = max(据,key=lambda 对: 对[0].下)
                上, 上据 = min(据,key=lambda 对: (对[0].上, 对[0].下 == 对[0].上))
                if not 共值([界 for 界,_ in 据]):
                    含 = "含" if 上.下 == 上.上 else "不含"
                    print(f"{题} {栏} 无共同值，下界据 {下据}，上界据 {上据}（{含}）")
                    差 = True
                else:
                    交[栏] = 刊界(下.下,上.上)
            if len(交) == 3 and not 共值((同向积(交["通长"].换算(2,1),交["面幂平方"]),交["实积平方"])):
                print(f"{题} 长乘面幂与实积无交")
                差 = True
            if 差:
                数差 += 1
            elif 缺:
                数缺 += 1
            else:
                数合 += 1
        print(f"倍正半七栏按{称}合看：全合 {数合}/12，有差 {数差}，余值相容而缺读 {数缺}")
        全合 = 全合 and 数合 == 12
    return 全合
