use crate::{
    三调::判,
    刊数::{律, 连文},
    旋宫::{片, 若, 选},
    生钟分::{卷段, 结果},
    竹管::内八,
};
use std::{collections::BTreeSet, fmt::Write};
const 吹法: [&str; 3] = ["俯", "仰", "仰而急"];
fn 音位(段: &mut 卷段) -> 结果<i128> {
    let 位 = if 若(段, "太簇") {
        2
    } else {
        选(段, &律)? as i128
    };
    Ok(位 + if 若(段, "之半聲") { 12 } else { 0 })
}
fn 名(位: i128) -> String {
    if !(0..24).contains(&位) {
        return format!("律位{位}");
    }
    format!(
        "{}{}",
        律[位 as usize % 12],
        if 位 >= 12 { "半声" } else { "" }
    )
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let mut 段 = 片(内八(&文, &尾)?, "#### △吹篪活法", "#### △今篪非篪")?;
    段.至("唇仰則清")?;
    let 清 = 段.数("律，唇俯則濁")?;
    let 浊 = 段.数("律，仰而急者則為本律之半聲。如第")?;
    let 移 = [-浊, 清, 12];
    let mut 单 = String::new();
    let mut 书音 = BTreeSet::new();
    let mut 推音 = BTreeSet::new();
    let (mut 本合, mut 分布合, mut 算合, mut 明列, mut 推读) = (0, 0, 0, 0, 0);
    for (i, 原本) in [2, 4, 7, 9, 11].into_iter().enumerate() {
        let 孔 = i + 1;
        if 段.数("孔")? != 孔 as i128 {
            return Err(format!("L{} 吹篪孔序须由一至五", 段.行()));
        }
        let 本 = 音位(&mut 段)?;
        段.须("也，")?;
        书音.insert(本);
        本合 += usize::from(本 == 原本);
        let mut 有 = [false; 3];
        loop {
            let 行 = 段.行();
            let 法 = 选(&mut 段, &["俯則兼", "仰則兼", "仰而急則為"])?;
            if 法 == 1 {
                若(&mut 段, "乎");
            }
            if std::mem::replace(&mut 有[法], true) {
                return Err(format!("L{行} 同一篪孔重列同一吹法"));
            }
            let 记 = 音位(&mut 段)?;
            let 算 = 本 + 移[法];
            书音.insert(记);
            明列 += 1;
            算合 += usize::from(记 == 算);
            writeln!(
                单,
                "L{行} 篪{孔}孔{}{}，书 {}，推 {} {}",
                名(本),
                吹法[法],
                名(记),
                名(算),
                判(记 == 算)
            )
            .unwrap();
            if !若(&mut 段, "，") {
                break;
            }
        }
        段.须("。")?;
        分布合 += usize::from(有 == [孔 == 1, true, 孔 < 5]);
        for (法, 已列) in 有.into_iter().enumerate() {
            if !已列 {
                let 位 = 本 + 移[法];
                推读 += 1;
                推音.insert(位);
                writeln!(单, "篪{孔}孔{}据通则推 {}，本孔未明列", 吹法[法], 名(位)).unwrap();
            }
        }
    }
    段.须("故用今之籥、篪、邃、管，欲全乎律呂者，其妙處在兼音也。")?;
    段.至("臣謹按：")?;
    段.须("文察所論俯仰緩急、一孔吹三音者則然，但指某孔為某律則未必然。")?;
    let 书律: BTreeSet<_> = 书音.iter().map(|位| 位.rem_euclid(12) as usize).collect();
    let 合律: BTreeSet<_> = 书律
        .iter()
        .copied()
        .chain(推音.iter().map(|位| 位.rem_euclid(12) as usize))
        .collect();
    writeln!(单,"吹篪五孔：引文本律 {本合}/5，逐孔所载吹法分布 {分布合}/5，明列兼音按通则 {算合}/{明列}，另推 {推读} 项").unwrap();
    writeln!(
        单,
        "计入本律和明列兼音，含音区 {} 位，折同名 {} 律；再计未明列推读 {} 律",
        书音.len(),
        书律.len(),
        合律.len()
    )
    .unwrap();
    let 新: Vec<_> = 合律.difference(&书律).map(|&位| 律[位]).collect();
    writeln!(
        单,
        "附算 仅由未列吹法补入的律名：{}。",
        if 新.is_empty() {
            "无".to_owned()
        } else {
            新.join("、")
        }
    )
    .unwrap();
    Ok((
        单,
        清 == 1 && 浊 == 1 && 本合 == 5 && 分布合 == 5 && 算合 == 明列,
    ))
}

#[cfg(test)]
mod 试 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 补读只增蕤宾() {
        let (单, 合) = 核书(原).unwrap();
        assert!(合);
        assert!(单.contains("另推 5 项"));
        assert!(单.contains("仅由未列吹法补入的律名：蕤賓"));
    }
    #[test]
    fn 改明列须从推读中扣除() {
        let 试本 = 原.replacen("三孔林鍾也，仰則兼", "三孔林鍾也，俯則兼蕤賓，仰則兼", 1);
        let (单, 合) = 核书(&试本).unwrap();
        assert!(!合);
        assert!(单.contains("明列兼音按通则 11/11，另推 4 项"));
        assert!(单.contains("仅由未列吹法补入的律名：无"));
    }
}
