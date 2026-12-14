"""逐字改器形、周鬴两家量或另卷律管，核四器独算及跨卷证据。"""
from 复验衡度 import 添衡度案
from 复验三版同读 import 改一处


def 验嘉量(跑,炉,卷,原,对拍):
    旧案=[]
    添衡度案(旧案,原,改一处)
    for 名,术,文,退,证,比 in 旧案:
        if 术!="嘉量":
            continue
        卷.write_text(文)
        回=跑([炉,"--术",术,卷],退,证 if 退<2 else (),证[-1] if 退==2 else "")
        if 对拍:
            py,rust,cpp=对拍
            锈=跑([rust,"--术",术,卷],退)
            蟒=跑([*py,"--术",术,卷],退)
            if 退<2:
                通文="".join(行 for 行 in 回.splitlines(True) if not 行.startswith("附算 "))
                if 回!=锈 or 通文!=蟒:
                    raise ValueError(f"{名}逐行对读有差")
            if 比:
                跑([cpp,卷],2 if 退==2 else 1,证 if 退<2 else ())
        print(术,名,"合")
    旧="開平方法除之，所得四十乘之，九歸，得周。周求積者"
    卷.write_text(改一处(原,旧,旧.replace("九歸","八歸")))
    证=("尺寸、分容及重置 31/31","卷二径求周 5，卷十嘉量周方率 40/9，两卷有差","两路有差")
    回=跑([炉,"--术","嘉量",卷],1,证)
    if 对拍:
        py,rust,cpp=对拍
        if 跑([rust,"--术","嘉量",卷],1,证)!=回:
            raise ValueError("卷二径法单改有差")
        跑([*py,"--术","嘉量",卷],0)
    print("嘉量 卷二径法独改 合")
