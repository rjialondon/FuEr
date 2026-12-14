"""内八倍、正、半管的实读夏毫；用另两组的舍尾区间反推卷五。"""
from fractions import Fraction
from math import isqrt

from 小分 import 表段
from 密率 import 律序
from 立成 import 独算整码
from 造管 import 六尺, 栏名, 摘尺寸, 尺录折毫

三组 = ("倍律","正律","半律")


def 读竹管(文, 行号):
    八 = 文.index("## 律吕精义·内篇卷八")
    段 = 表段(文,行号,"#### △倍律","右倍、正、半三十六律，吹口",八)
    管 = []
    for 组 in 三组:
        三栏 = []
        for j,题 in enumerate((组,"外徑","內徑")):
            if 段.见("#### "):
                段.读("#### ")
            elif 段.见("==="):
                段.读("===")
            段.读("△"+题)
            栏 = []
            for i,律 in enumerate(律序):
                if j==0:
                    段.读(律+"長")
                项 = 尺录折毫(摘尺寸(段,j!=0),10)
                if 项.毫 is None:
                    raise ValueError(f"L{项.行} 器表尺寸单位缺读：{项.原字}")
                栏.append(项)
                if 组=="倍律" and j==0 and i==0:
                    段.读("【樂器皆用夏尺造，造尺法見第十卷。】")
                if 组=="倍律" and j==0 and i==1:
                    段.读("，")
            三栏.append(栏)
        管.append(三栏)
    段.收()
    return 管


def 核竹表(管, 卷五):
    首方 = (20000**2,500**2*2,500**2)
    共合 = 重合 = 0
    for 组,三栏 in enumerate(管):
        for j,栏 in enumerate(三栏):
            for i,项 in enumerate(栏):
                算 = 独算整码(首方[j],组*12+i,j==0,1)
                if 项.毫==算:
                    共合 += 1
                else:
                    print(f"L{项.行} {三组[组]}{律序[i]}{栏名[j]}书 {项.毫}，独算 {算} 毫")
                if 组==1 or (组==2 and i<4):
                    另 = 卷五[3][(组-1)*12+i][j]
                    if 另.毫==项.毫:
                        重合 += 1
                    else:
                        记 = f"卷五 L{另.行} {另.毫} 毫" if 另.毫 is not None else "卷五缺读"
                        print(f"卷八 L{项.行} {三组[组]}{律序[i]}{栏名[j]} {项.毫} 毫，{记}")
    同径 = sum(内.毫==外.毫 for i in range(2) for 内,外 in zip(管[i][2],管[i+1][1]))
    print(f"卷八三十六管：三栏独算 {共合}/108，对卷五夏尺实读 {重合}/48，上组内径对下组外径 {同径}/24")
    return 共合==108 and 重合==48 and 同径==24


def 平方界(项, 来源, 目标, 栏):
    倍 = Fraction(2)**(来源-目标)
    率 = 倍**2 if 栏==0 else 倍
    return 项.毫**2*率, (项.毫+1)**2*率


def 核异组(管, 卷五):
    唯一 = 多值 = 有差 = 缺读 = 无交 = 0
    for 位 in range(16):
        目标, i = 1+位//12, 位%12
        另一组 = 3-目标
        for j,栏 in enumerate(栏名):
            名 = 三组[目标]+律序[i]+栏
            倍, 另 = 管[0][j][i], 管[另一组][j][i]
            甲下,甲上 = 平方界(倍,0,目标,j)
            乙下,乙上 = 平方界(另,另一组,目标,j)
            下,上 = max(甲下,乙下),min(甲上,乙上)
            if 下>=上:
                无交 += 1
                print(f"卷八异组无交：{名}，据 L{倍.行}、L{另.行}，六尺本栏暂缺推数")
                continue
            for k,(尺名,_,_,首毫) in enumerate(六尺):
                尺方 = Fraction(首毫,六尺[3][3])**2
                左,右 = 下*尺方,上*尺方
                首 = isqrt(左.numerator//左.denominator)
                # 右界不取；即使恰为平方整数，也不能算入该刊数。
                末 = isqrt((右.numerator-1)//右.denominator)
                项 = 卷五[k][位][j]
                if 项.毫 is not None and 首<=项.毫<=末:
                    唯一 += 首==末
                    多值 += 首!=末
                    continue
                缺读 += 项.毫 is None
                有差 += 项.毫 is not None
                范围 = str(首) if 首==末 else f"{首} 至 {末}"
                记 = "卷五缺读" if 项.毫 is None else f"卷五 L{项.行} 载 {项.毫} 毫有差"
                print(f"卷八 L{倍.行}、L{另.行} 异组还推{尺名}{名}，可能刊数 {范围} 毫，{记}")
    print(f"卷八异组还推卷五：唯一且合 {唯一}，多值含书数 {多值}，书数有差 {有差}，缺读 {缺读}，两来源无交 {无交}/48 栏")
    return 唯一+多值==288
