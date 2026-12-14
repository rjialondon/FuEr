use crate::{
    三调::判,
    刊数::{律, 歌字, 连文},
    旋宫::{声, 收, 片, 若, 距, 选},
    生钟分::{卷段, 结果},
};
use std::{collections::BTreeMap, fmt::Write};
#[path = "太庙叠字.rs"]
mod 太庙叠字;
const 谱首: &str = "今引太常樂譜為證，其圖如左。";
const 评末: [&str; 4] = [
    "張認最低為黃鍾，誤矣。",
    "而黃鍾之下非無濁聲也。",
    "未見其所謂陵犯也。",
    "泥於用清以避陵犯，不亦謬乎？",
];
const 三区: [&str; 3] = ["濁", "中", "清"];
#[derive(PartialEq)]
struct 端 {
    均: usize,
    音: usize,
    律: usize,
}
struct 注 {
    区: usize,
    音: usize,
    参: usize,
    高: bool,
    重逗: bool,
}
struct 曲 {
    行: usize,
    词: String,
    起: 端,
    毕: 端,
    注: Vec<注>,
    载: BTreeMap<(usize, usize), i128>,
    句数: i128,
    字数: i128,
}
fn 读曲(段: &mut 卷段) -> 结果<曲> {
    let 行 = 段.行();
    let mut 词 = String::new();
    let mut 起 = None;
    let mut 注 = Vec::new();
    let 毕 = loop {
        if 三区
            .iter()
            .any(|c| 段.余.strip_prefix(c).is_some_and(|s| s.starts_with("聲之")))
        {
            let 区 = 选(段, &三区)?;
            段.须("聲之")?;
            let 音 = 选(段, &声)?;
            段.须("，")?;
            let 重逗 = 若(段, "，");
            段.须("聲")?;
            let 高 = 选(段, &["低", "高"])? == 1;
            段.须("於")?;
            let 参 = 选(段, &声)?;
            注.push(注 {
                区,
                音,
                参,
                高,
                重逗,
            });
            continue;
        }
        if 律
            .iter()
            .any(|名| 段.余.strip_prefix(名).is_some_and(|s| s.starts_with('之')))
        {
            let 均 = 选(段, &律)?;
            段.须("之")?;
            let 音 = 选(段, &声)?;
            段.须("，")?;
            let 端 = 端 {
                均,
                音,
                律: 选(段, &律)?,
            };
            if 若(段, "起調") {
                if 起.replace(端).is_some() {
                    return Err("起调毕曲次序待核".into());
                }
            } else {
                段.须("畢曲")?;
                break 端;
            }
            continue;
        }
        let 字 = 段
            .余
            .chars()
            .next()
            .filter(|&c| 歌字(c))
            .ok_or_else(|| format!("L{} 旧谱歌词或毕曲待核", 段.行()))?;
        词.push(字);
        段.余 = &段.余[字.len_utf8()..];
    };
    let 起 = 起.ok_or("起调毕曲次序待核")?;
    if !若(段, "右樂譜") {
        段.须("右譜")?
    }
    let 句数 = 段.数("句，共計")?;
    let 字数 = 段.数("字。其間用")?;
    let mut 载 = BTreeMap::new();
    loop {
        let 区 = 选(段, &三区)?;
        段.须("聲之")?;
        let 音 = 选(段, &声)?;
        段.须("者")?;
        let 数 = 段.数("字")?;
        if 载.insert((区, 音), 数).is_some() {
            return Err("旧谱小结重出同声".into());
        }
        if !若(段, "，用") {
            break;
        }
    }
    段.须("。")?;
    Ok(曲 {
        行,
        词,
        起,
        毕,
        注,
        载,
        句数,
        字数,
    })
}
fn 谱段(全: 卷段) -> 结果<卷段> {
    let mut 段 = 片(全, 谱首, "旋宮久廢，初學難曉")?;
    段.须(谱首)?;
    Ok(段)
}
pub(crate) fn 首曲词(全: 卷段) -> 结果<String> {
    Ok(读曲(&mut 谱段(全)?)?.词)
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let 全 = 卷段::全(&文, &尾);
    let mut 段 = 谱段(全)?;
    let mut 曲列 = Vec::new();
    for 末 in 评末 {
        曲列.push(读曲(&mut 段)?);
        段.至(末)?;
    }
    let mut 单 = String::new();
    let mut 全合 = true;
    let mut 均表 = BTreeMap::new();
    for _ in 0..2 {
        let 行 = 段.行();
        let 均 = 选(&mut 段, &律)?;
        段.须("之均：")?;
        let mut 表 = [0; 5];
        for (i, 音) in 声.iter().enumerate() {
            表[i] = 选(&mut 段, &律)?;
            段.须("為")?;
            段.须(音)?;
            段.须(if i == 4 { "。" } else { "，" })?;
            if 表[i] != (均 + 距[i]) % 12 {
                全合 = false;
                writeln!(单, "L{行} {}均{音}律位有差", 律[均]).unwrap();
            }
        }
        if 均表.insert(均, 表).is_some() {
            return Err("重复均表".into());
        }
    }
    收(段)?;
    let mut 他 = 片(全, "今依冷氏舊譜推衍", "以上一曲，宮調曲也。")?;
    他.须("今依冷氏舊譜推衍")?;
    他.数("譜如左。")?;
    let 词合 = 曲列[0].词 == 他.余;
    for (i, 曲) in 曲列.iter().enumerate() {
        let 表 = 均表.get(&曲.起.均);
        let 端合 = 曲.起 == 曲.毕
            && 表.is_some_and(|t| t[曲.起.音] == 曲.起.律)
            && 曲.载.get(&(1, 曲.起.音)).copied().unwrap_or(0) >= 2;
        let mut 注数 = BTreeMap::new();
        let (mut 高低合, mut 重逗) = (0, 0);
        for 注 in &曲.注 {
            *注数.entry((注.区, 注.音)).or_insert(0i128) += 1;
            重逗 += usize::from(注.重逗);
            if let Some(t) = 表 {
                let 差 = t[注.音] as i32 + [-12, 0, 12][注.区] - t[注.参] as i32;
                高低合 += usize::from(if 注.高 { 差 > 0 } else { 差 < 0 });
            }
        }
        let 未超 = 注数
            .iter()
            .all(|(k, n)| *n <= 曲.载.get(k).copied().unwrap_or(0));
        let 实字 = 曲.词.chars().count();
        let 总字: i128 = 曲.载.values().sum();
        let 字合 = 实字 as i128 == 曲.字数 && 总字 == 曲.字数 && 曲.句数 * 4 == 总字;
        全合 &= 字合 && 端合 && 未超 && 高低合 == 曲.注.len();
        writeln!(单,"L{} 曲{} 歌词 {实字} 字，书 {} 句 {} 字，各声合计 {总字}；起毕{}，显注高低 {高低合}/{}，显注数对小结{}，重逗 {重逗}",曲.行,i+1,曲.句数,曲.字数,判(端合),曲.注.len(),if 未超{"未超"}else{"超出"}).unwrap();
    }
    全合 &= 词合;
    writeln!(
        单,
        "首曲歌词与外篇卷三逐字{}；太常四谱互核{}",
        if 词合 { "相合" } else { "有差" },
        判(全合)
    )
    .unwrap();
    let 次 = &曲列[1];
    let mut 用律 = [false; 12];
    if let Some(表) = 均表.get(&次.起.均) {
        for (_, 音) in 次.载.keys() {
            用律[表[*音]] = true;
        }
    }
    let 叠合 = 太庙叠字::核叠字(全, &曲列[0].词, &次.词, 用律, &mut 单)?;
    Ok((单, 全合 && 叠合))
}

#[cfg(test)]
mod 验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 两处异读与两兮先后() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合 && 单.contains("太常四谱互核合") && 单.contains("11/12"));
        let 试 = 原
            .replace("至「於其主在室」，共計", "至「其主在室」，共計")
            .replace("神其燕矣安其所適", "神其燕娭安其所適");
        assert!(核书(&试).unwrap().1);
        let (单, 合) =
            核书(&试.replace("一個是南呂，一個是黃鍾", "一個是黃鍾，一個是南呂")).unwrap();
        assert!(!合 && 单.contains("四律集合与两兮次序对外五有差"));
    }
}
