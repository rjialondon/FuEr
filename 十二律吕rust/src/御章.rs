use crate::{
    三调::判,
    刊数::歌字,
    刊数::{律, 连文},
    四始::限数,
    旋宫::{声, 收, 片, 若, 距, 选},
    生钟分::{卷段, 结果},
};
use std::{collections::BTreeSet, fmt::Write};
const 仪节: [&str; 7] = [
    "大祈穀獻香",
    "大祈穀獻茶",
    "大祈穀初獻",
    "大祈穀亞獻",
    "洪應殿送神",
    "大祈穀獻玉帛",
    "大祈穀送神",
];
fn 核七章(全: 卷段, 单: &mut String) -> 结果<bool> {
    let 首 = "在人摘而用之耳。但樂章有";
    let mut 段 = 片(全, 首, "臣謹按：孟子曰")?;
    段.须(首)?;
    let mut 前言 = BTreeSet::new();
    let mut 所举 = BTreeSet::new();
    loop {
        let 言 = 限数(&mut 段, "言", 32)? as usize;
        if !前言.insert(言) {
            return Err("御制前言重列言数".into());
        }
        if !若(&mut 段, "、") {
            break;
        }
    }
    段.至("△嘗宗肅皇帝御製樂章譜")?;
    let (mut 可分, mut 起合, mut 毕合, mut 总字) = (0, 0, 0, 0);
    for (i, 仪) in 仪节.iter().enumerate() {
        let 行 = 段.行();
        段.须(仪)?;
        段.须("，樂奏《")?;
        let 题 = 段.至("》")?;
        若(&mut 段, "。");
        段.须("【")?;
        let 宫 = 选(&mut 段, &律)?;
        段.须("之")?;
        let 调 = 选(&mut 段, &声)?;
        选(&mut 段, &["。", "，"])?;
        段.须("用")?;
        let 起 = 选(&mut 段, &律)?;
        段.须("起調，")?;
        let 毕 = 选(&mut 段, &律)?;
        段.须("畢曲。】")?;
        let 言 = 限数(&mut 段, "言", 32)? as usize;
        所举.insert(言);
        let 歌 = if let Some(下) = 仪节.get(i + 1) {
            段.截至(下)?.余
        } else {
            段.余
        };
        段.须(歌)?;
        if !歌.chars().all(歌字) {
            return Err(format!("L{行} 乐章歌词遇标点或非汉字"));
        }
        let 字 = 歌.chars().count();
        let (整, 余) = (字 / 言, 字 % 言);
        let 应律 = (宫 + 距[调]) % 12;
        可分 += usize::from(字 > 0 && 余 == 0);
        起合 += usize::from(起 == 应律);
        毕合 += usize::from(毕 == 应律);
        总字 += 字;
        write!(
            单,
            "L{行} {仪}《{题}》{言} 言 {字} 字，整句 {整} 余 {余}；推 {}，起 {}，毕 {}",
            律[应律], 律[起], 律[毕]
        )
        .unwrap();
        let 兮: Vec<_> = 歌
            .chars()
            .enumerate()
            .filter_map(|(j, c)| (c == '兮').then_some((j / 言, j % 言)))
            .collect();
        if let Some(&(_, 位)) = 兮.first() {
            let 齐 = 余 == 0
                && 兮.len() == 整
                && 兮.iter().enumerate().all(|(j, &词位)| 词位 == (j, 位));
            write!(单, "；兮 {} 次，", 兮.len()).unwrap();
            if 齐 {
                write!(单, "均在每句第 {} 字", 位 + 1).unwrap()
            } else {
                单.push_str("句位未齐")
            }
        }
        单.push('\n');
    }
    收(段)?;
    writeln!(
        单,
        "七章共 {总字} 字，依题分句 {可分}/7，起调 {起合}/7，毕曲 {毕合}/7，所举言数与前言{}",
        判(前言 == 所举)
    )
    .unwrap();
    Ok(可分 == 7 && 起合 == 7 && 毕合 == 7 && 前言 == 所举)
}
fn 核释奠(全: 卷段, 单: &mut String) -> 结果<bool> {
    let 首 = "釋奠《大成樂章》新舊譜同異考";
    let mut 段 = 片(全, 首, "「瞻之洋洋，威儀雍雍」")?;
    段.须(首)?;
    let mut 题目 = Vec::new();
    let (mut 注合, mut 对句, mut 组合) = (0, 0, 0);
    for _ in 0..10 {
        let 行 = 段.行();
        let 题 = 段.至("【")?;
        if 题.chars().count() != 4 || !题.chars().all(歌字) {
            return Err("释奠题句未足或超出四字，或有非歌字".into());
        }
        题目.push(题);
        let 注 = 段.至("】")?;
        if 注 == "見今所用譜元朝頒行譜" {
            注合 += 1
        } else {
            writeln!(单, "L{行} 释奠《{题}》夹注异字「{注}」").unwrap();
        }
    }
    段.须("可見譜無定法")?;
    段.至("觀其")?;
    let mut 目录 = 题目.into_iter();
    let mut 圣律 = BTreeSet::new();
    let mut 列律 = 0;
    let mut 字合 = true;
    for 字 in ["聖", "神", "王"] {
        let mut 数 = 0;
        while 段.余.starts_with('「') {
            let 行 = 段.行();
            段.须("「")?;
            let 按 = 段.至("」之")?;
            段.须(字)?;
            段.须("，")?;
            let 题 = 目录.next().ok_or("释奠按语多出题句")?;
            字合 &= 按.contains(字)
                && 题.contains(字)
                && 按.chars().count() == 4
                && 按.chars().all(歌字);
            数 += 1;
            if 题 == 按 {
                对句 += 1
            } else {
                writeln!(单, "L{行} 释奠目录「{题}」，按语「{按}」有差").unwrap();
            }
        }
        段.须("此")?;
        组合 += usize::from(数 == 限数(&mut 段, 字, 100)?);
        if 字 == "聖" {
            段.须("字於律")?;
            loop {
                段.须("或為")?;
                圣律.insert(选(&mut 段, &律)?);
                列律 += 1;
                if !若(&mut 段, "，") {
                    break;
                }
            }
            段.须("。")?;
        } else {
            段.须(if 字 == "神" {
                "字於律亦各不同。"
            } else {
                "字律皆異焉。"
            })?;
        }
    }
    收(段)?;
    if 目录.next().is_some() {
        return Err("释奠题句或按语未尽".into());
    }
    writeln!(
        单,
        "释奠题句与按语同字 {对句}/10，同式夹注 {注合}/10，重字分组 {组合}/3，三圣列律 {} 种",
        圣律.len()
    )
    .unwrap();
    writeln!(单, "附算 三圣按语实列 {列律} 次，异律 {} 种", 圣律.len()).unwrap();
    Ok(对句 == 10 && 注合 == 10 && 组合 == 3 && 字合 && 圣律.len() == 3 && 列律 == 3)
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let 全 = 卷段::全(&文, &尾);
    let mut 单 = String::new();
    let 七章 = 核七章(全, &mut 单)?;
    let 释奠 = 核释奠(全, &mut 单)?;
    writeln!(
        单,
        "御制七章{}，释奠文句{}",
        判(七章),
        if 释奠 { "合" } else { "有待核" }
    )
    .unwrap();
    Ok((单, 七章 && 释奠))
}

#[cfg(test)]
mod 验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 三圣三律亦须恰有三次() {
        let 试 = 原
            .replace("度越剛聖【見今所用譜", "度越前聖【見今所用譜")
            .replace("維持王化【見今所用譜", "惟持王化【見今所用譜")
            .replace("頒行諧】", "頒行譜】")
            .replace("頌行譜】", "頒行譜】");
        assert!(核书(&试).unwrap().1);
        let (单, 合) = 核书(&试.replace(
            "或為仲呂，或為黃鍾，或為太蔟",
            "或為仲呂，或為黃鍾，或為太蔟，或為黃鍾",
        ))
        .unwrap();
        assert!(!合 && 单.contains("实列 4 次，异律 3 种"));
    }
}
