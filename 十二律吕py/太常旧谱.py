"""外篇二四首旧谱。分开读歌词、起毕与声区明注，再对曲后的总数。"""
import re
from collections import Counter
from dataclasses import dataclass
from 三黍 import 亿数
from 小分 import 表段
from 密率 import 律序
from 旋宫 import 律式, 音距
from 操缦 import 至
from 琴徽 import 判
from 太庙叠字 import 核叠字

调端 = re.compile(律式+"之([宮商角徵羽])，"+律式+"(起調|畢曲)")
明注 = re.compile("([濁中清])聲之([宮商角徵羽])(，，?)聲([高低])於([宮商角徵羽])")
总注 = re.compile("([濁中清])聲之([宮商角徵羽])者")
歌字 = re.compile(r"[\u3400-\u9fff\U00020000-\U000323af]")
均头 = re.compile(律式+"之均：")
均位 = re.compile(律式+"為")
声区 = {"濁":-12,"中":0,"清":12}
评语末句 = ("張認最低為黃鍾，誤矣。","而黃鍾之下非無濁聲也。","未見其所謂陵犯也。","泥於用清以避陵犯，不亦謬乎？")


@dataclass
class 曲录:
    行: int
    词: str
    起: tuple
    毕: tuple
    注: list
    载数: dict
    句数: int
    字数: int


def 读曲(段):
    行 = 段.行号(段.位)
    起,词,注 = None,[],[]
    while 段.位<段.末:
        区注 = 明注.match(段.文,段.位,段.末)
        if 区注:
            注.append(区注.groups())
            段.位 = 区注.end()
            continue
        端 = 调端.match(段.文,段.位,段.末)
        if 端:
            均,音,律,题 = 端.groups()
            段.位 = 端.end()
            if 题=="起調" and 起 is None:
                起 = (均,音,律)
                continue
            if 题=="畢曲" and 起 is not None:
                毕 = (均,音,律)
                break
            raise ValueError("起调毕曲次序待核")
        词.append(段.取(歌字,"旧谱歌词")[0])
    else:
        raise ValueError("旧谱缺毕曲")
    段.读("右樂譜" if 段.见("右樂譜") else "右譜")
    句数,字数 = 亿数(至(段,"句，共計")),亿数(至(段,"字。其間用"))
    载数 = {}
    while True:
        声 = 段.取(总注,"旧谱各声小结").groups()
        if 声 in 载数:
            raise ValueError("旧谱小结重出同声")
        载数[声] = 亿数(至(段,"字"))
        if not 段.见("，用"):
            break
        段.读("，用")
    段.读("。")
    return 曲录(行,"".join(词),起,毕,注,载数,句数,字数)


def 太常谱段(文,行号):
    首 = "今引太常樂譜為證，其圖如左。"
    段 = 表段(文,行号,首,"旋宮久廢，初學難曉",0)
    段.读(首)
    return 段


def 太常首曲词(文,行号):
    return 读曲(太常谱段(文,行号)).词


def 核旧谱(文,行号):
    段 = 太常谱段(文,行号)
    曲列 = []
    for 末句 in 评语末句:
        曲列.append(读曲(段))
        至(段,末句)
    均表 = {}
    全合 = True
    for _ in range(2):
        行 = 行号(段.位)
        均 = 段.取(均头,"旧谱均名")[1]
        if 均 in 均表:
            raise ValueError("重复均表")
        表 = {}
        for 音,步 in 音距.items():
            律 = 段.取(均位,"五音配律")[1]
            段.读(音+("。" if 音=="羽" else "，"))
            表[音] = 律序.index(律)
            if 表[音]!=(律序.index(均)+步)%12:
                全合 = False
                print(f"L{行} {均}均{音}律位有差")
        均表[均] = 表
    段.收()
    他 = 表段(文,行号,"今依冷氏舊譜推衍","以上一曲，宮調曲也。",0)
    他.读("今依冷氏舊譜推衍")
    亿数(至(他,"譜如左。"))
    词合 = 曲列[0].词==文[他.位:他.末]
    for i,曲 in enumerate(曲列,1):
        均,首音,首律 = 曲.起
        表 = 均表.get(均,{})
        端合 = 曲.起==曲.毕 and 表.get(首音)==律序.index(首律) and 曲.载数.get(("中",首音),0)>=2
        注数 = Counter((区,音) for 区,音,_,_,_ in 曲.注)
        未超 = all(数<=曲.载数.get(声,0) for 声,数 in 注数.items())
        高低合 = 重逗 = 0
        for 区,音,逗,方向,参 in 曲.注:
            重逗 += 逗=="，，"
            if 表:
                差 = 表[音]+声区[区]-表[参]
                高低合 += 差>0 if 方向=="高" else 差<0
        总字 = sum(曲.载数.values())
        字合 = len(曲.词)==曲.字数==总字==曲.句数*4
        全合 = 全合 and 字合 and 端合 and 未超 and 高低合==len(曲.注)
        print(f"L{曲.行} 曲{i} 歌词 {len(曲.词)} 字，书 {曲.句数} 句 {曲.字数} 字，各声合计 {总字}；起毕{判(端合)}，显注高低 {高低合}/{len(曲.注)}，显注数对小结"+("未超" if 未超 else "超出")+f"，重逗 {重逗}")
    全合 = 全合 and 词合
    print("首曲歌词与外篇卷三逐字"+("相合" if 词合 else "有差")+f"；太常四谱互核{判(全合)}")
    次曲 = 曲列[1]
    次均 = 均表.get(次曲.起[0],{})
    次曲用律 = {律序[次均[音]] for _,音 in 次曲.载数 if 音 in 次均}
    叠合 = 核叠字(文,行号,曲列[0].词,次曲.词,次曲用律)
    return 全合 and 叠合
