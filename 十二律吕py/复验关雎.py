"""复验《关雎》十二均影栏、章句、移调与起毕音。"""
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
import subprocess
import sys
import tempfile
from unittest.mock import patch

import 关雎对弹
from 密率 import 律序
from 律管 import 连文定位


def 查栏(回单):
    行列 = [行.split("\t") for 行 in 回单.splitlines() if 行.startswith("关雎谱格\t")]
    铺栏 = [(页,栏) for 页 in range(26,107) for 栏 in range(1,13)]
    歌栏 = [栏 for 位,栏 in enumerate(铺栏) if 位%81]  # 每均第一栏题名。
    if len(行列)!=len(歌栏) or len(歌栏)!=960:
        raise ValueError("关雎十二题九百六十个歌词栏数有差")
    for i,(行,栏) in enumerate(zip(行列,歌栏)):
        _, 均, 章, 句, 字序, 字, 实, 推, 页, 栏号 = 行
        均序, 律内 = divmod(i,80)
        章序, 章内 = divmod(律内,16)
        句序, 句内 = divmod(章内,4)
        if ((均,int(章),int(句),int(字序))!=(律序[均序],章序+1,句序+1,句内+1)
                or 字!=关雎对弹.歌诗[章序][章内] or 实!=推 or (int(页),int(栏号))!=栏):
            raise ValueError(f"关雎第{i+1}个歌词栏有差")
    if 行列[0][5:8]!=["關","姑洗","姑洗"] or 行列[-1][5:8]!=["之","夾鍾","夾鍾"]:
        raise ValueError("关雎首末题圈有差")


def 复验关雎(原文, 路径, 对拍):
    题 = "關雎五章，章四句。"
    if 原文.count(题)!=1:
        raise ValueError("关雎题句待核")
    with tempfile.TemporaryDirectory() as 工作:
        卷 = Path(工作)/"关雎试读.md"
        for 名,新题,退 in (("关雎十二均全谱",题,0),("关雎首题少一章","關雎四章，章四句。",1),
                        ("关雎首题少一句","關雎五章，章三句。",1),("关雎首题跨行","關雎五章，章\r\n四句。",0)):
            卷.write_text(原文.replace(题,新题),encoding="utf8")
            跑 = subprocess.run([sys.executable,"-B",str(路径/"十二律吕.py"),"--术","关雎谱位",str(卷)],
                              capture_output=True,text=True,timeout=60)
            尾 = "各均角起角毕 "+("合" if 退==0 else "待核")
            if 跑.returncode!=退 or not 跑.stdout.rstrip().endswith(尾):
                raise ValueError(f"{名} 实退 {跑.returncode}，应见 {尾}")
            查栏(跑.stdout)
            if 对拍:
                旧 = subprocess.run([str(对拍.resolve()),str(卷),"--关雎谱位"],capture_output=True,text=True,timeout=60)
                if 旧.returncode!=退 or 旧.stdout!=跑.stdout:
                    raise ValueError(名+" C++ 谱位回单有差")
            print(名+"　合")

    文,行号 = 连文定位(原文)
    def 改影(名, 改法, 退, 诸讯):
        影 = [list(均) for 均 in 关雎对弹.影圈]
        改法(影)
        回单 = StringIO()
        with patch.object(关雎对弹,"影圈",影),redirect_stdout(回单):
            try:
                实退 = 0 if 关雎对弹.核关雎(文,行号) else 1
            except ValueError as 错:
                实退 = 2
                print(错)
        if 实退!=退 or any(讯 not in 回单.getvalue() for 讯 in 诸讯):
            raise ValueError(f"{名} 实退 {实退}，应见 {诸讯}")
        print(名+"　合")

    def 错末圈(影):
        影[-1][-1] = 影[-1][-1][:-1]+"姑"
    def 移全谱首音(影):
        for 均 in 影:
            原 = 关雎对弹.简称.index(均[0][0])
            均[0] = 关雎对弹.简称[(原+1)%12]+均[0][1:]
    def 改黄钟底圈(影):
        影[0][0] = 影[0][0][:1]+"大"+影[0][0][2:]
    def 缺一格(影):
        影[-1][4] = 影[-1][4][:-1]
    def 未识圈(影):
        影[-1][4] = 影[-1][4][:-1]+"甲"

    改影("关雎独改末圈",错末圈,1,("959/960","之\t姑洗\t夾鍾\t106\t12"))
    改影("关雎十二均同移首音",移全谱首音,1,("960/960","各均角起角毕 待核"))
    改影("关雎黄钟改一中格",改黄钟底圈,1,("949/960",))
    改影("关雎应钟末章缺格",缺一格,2,("應鍾均第5章应有十六格",))
    改影("关雎末栏圈字待识",未识圈,2,("PDF 106 页第12栏",))
