use crate::{
    七音琴::{弦, 读一琴},
    刊数::{律, 连文},
    操缦::内七,
    旋宫::{弦字, 收, 片, 琴, 若, 选},
    生钟分::{卷段, 结果},
};
use std::{
    collections::{BTreeMap, BTreeSet},
    fmt::Write,
};
fn 展音区(琴: &[弦; 7]) -> 琴 {
    let mut 音区 = 琴.map(|弦| 弦.散);
    for i in 1..7 {
        while 音区[i] <= 音区[i - 1] {
            音区[i] += 12
        }
    }
    音区
}
struct 签位 {
    号: i32,
    位: i32,
    短: String,
}
fn 隔弦(mut 段: 卷段, 签表: &BTreeMap<&str, 签位>, 单: &mut String) -> 结果<bool> {
    let (mut 顺, mut 跨合, mut 指合) = (0, 0, 0);
    let mut 路 = Vec::with_capacity(25);
    let mut 见 = BTreeSet::from([0]);
    let mut 前 = 0;
    for _ in 0..24 {
        let 行 = 段.行();
        let 自 = 段.至("隔")?;
        let 隔 = 段.数("")?;
        let 下 = 选(&mut 段, &["下生", "上生"])? == 0;
        let 至 = 段.至("【")?;
        let 谱 = 段.至("）。】")?;
        let 起 = 签表.get(自).ok_or("隔弦句未识弦签")?;
        let 止 = 签表.get(至).ok_or("隔弦句未识弦签")?;
        if 路.is_empty() {
            路.push(起.位);
        }
        let 新 = 见.insert(止.号);
        let 顺对 = 起.号 == 前 && 新;
        顺 += usize::from(顺对);
        前 = 止.号;
        路.push(止.位);
        let 跨 = 止.号 - 起.号;
        let 应跨隔 = if 下 { (7, 8) } else { (-5, 6) };
        let 跨对 = 跨 == 止.位 - 起.位 && (跨, 隔) == 应跨隔;
        跨合 += usize::from(跨对);
        let 应 = if 下 {
            format!("勾{}擘{}", 起.短, 止.短)
        } else {
            format!("擘{}抹{}", 起.短, 止.短)
        };
        指合 += usize::from(应 == 谱);
        if !(顺对 && 跨对 && 应 == 谱) {
            writeln!(
                单,
                "L{行} {自}至{至}，实际弦号差 {跨}，书指「{谱}」，依上下生应「{应}」"
            )
            .unwrap()
        }
    }
    段.须("下生順行，隔八相和。用右手中指鉤，大指擘【猶琴家大間勾）。】上生逆行，隔六相和。用右於食指抹，大指擘【猶琴家小間勾）。】")?;
    收(段)?;
    writeln!(
        单,
        "瑟相生：自黄中接至小黄清 {顺}/24，顺隔八逆隔六 {跨合}/24，勾擘抹指法 {指合}/24，经 {} 弦",
        见.len()
    )
    .unwrap();
    let 重 = 路
        .iter()
        .zip(&路[12..])
        .filter(|(甲, 乙)| **乙 - **甲 == 12)
        .count();
    writeln!(
        单,
        "附算 书列相生路第0、12、24步的律位为 {}、{}、{}；相隔十二步逐对高一八度 {重}/13。",
        路[0], 路[12], 路[24]
    )
    .unwrap();
    Ok(前 == 24 && 见.len() == 25 && (顺, 跨合, 指合) == (24, 24, 24) && 重 == 13)
}
pub(crate) fn 以琴定瑟(
    七: 卷段,
    两琴: &[[弦; 7]; 2],
    单: &mut String,
) -> 结果<([usize; 25], bool)> {
    let 首 = "後項白文";
    let mut 段 = 片(七, 首, "古人鼓瑟，別有指法")?;
    段.须(首)?;
    let 总 = 段.数("字，寫紙條，貼嶽上。")?;
    let 子 = 展音区(&两琴[0]);
    let 午 = 展音区(&两琴[1]);
    let mut 表 = BTreeMap::new();
    let mut 律位 = [0; 25];
    let (mut 字数, mut 签合, mut 弦合, mut 双) = (0, 0, 0, 0);
    for (i, 实) in 律位.iter_mut().enumerate() {
        let 行 = 段.行();
        let 签 = 段.至("第")?;
        if 签.is_empty() || 签.contains(['，', '。']) {
            return Err("瑟弦签待核".into());
        }
        if 段.数("弦")? != i as i128 + 1 {
            return Err("瑟弦号次序待核".into());
        }
        let 小 = 若(&mut 段, "小");
        let 名 = 选(&mut 段, &律)?;
        let 清 = 选(&mut 段, &["中", "清"])? == 1;
        段.须("聲，與")?;
        let 用 = 选(&mut 段, &["子午二琴", "子琴", "午琴"])?;
        段.须("第")?;
        let 号 = 选(&mut 段, &弦字)?;
        段.须("弦")?;
        let 按 = 选(&mut 段, &["散聲", "七徽實音"])?;
        段.须("同。")?;
        *实 = 名 + 12 * usize::from(清) + 12 * usize::from(小);
        let 短 = format!(
            "{}{}",
            if 小 { "小" } else { "" },
            律[名].chars().next().unwrap()
        );
        let 声 = if 清 { "清" } else { "中" };
        let 签对 = 签 == format!("{短}{声}") && *实 == i && 小 == (i == 24) && 清 == (i >= 12);
        if 表
            .insert(
                签,
                签位 {
                    号: i as i32,
                    位: *实 as i32,
                    短,
                },
            )
            .is_some()
        {
            return Err("瑟弦签重名".into());
        }
        let 抬 = 按 * 12;
        let 真配 = [子[号] + 抬 == *实, 午[号] + 抬 == *实];
        let 弦对 = 真配 == [[true, true], [true, false], [false, true]][用] && (按 == 1) == 清;
        弦合 += usize::from(弦对);
        签合 += usize::from(签对);
        双 += usize::from(用 == 0);
        字数 += 签.chars().count() as i128;
        if !弦对 || !签对 {
            writeln!(
                单,
                "L{行} 瑟第{}弦「{签}」，所引琴弦、音区或签名有差",
                i + 1
            )
            .unwrap()
        }
    }
    writeln!(单,"定瑟：纸条 {字数} 字（书 {总}），签名与音区 {签合}/25，以琴定弦 {弦合}/25，其中两琴同证 {双} 弦").unwrap();
    let 生合 = 隔弦(段, &表, 单)?;
    Ok((律位, 字数 == 总 && 签合 == 25 && 弦合 == 25 && 生合))
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let 七 = 内七(&文, &尾)?;
    let 两琴 = [读一琴(七, false)?, 读一琴(七, true)?];
    let mut 单 = String::new();
    let (_, 合) = 以琴定瑟(七, &两琴, &mut 单)?;
    Ok((单, 合))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 两个八度逐弦与隔十二步互校() {
        let (文, 尾) = 连文(原);
        let 七 = 内七(&文, &尾).unwrap();
        let 两琴 = [读一琴(七, false).unwrap(), 读一琴(七, true).unwrap()];
        let mut 单 = String::new();
        let (位, 合) = 以琴定瑟(七, &两琴, &mut 单).unwrap();
        assert!(合 && 单.contains("0、12、24；相隔十二步逐对高一八度 13/13"));
        assert_eq!(位, std::array::from_fn(|i| i));
    }
    #[test]
    fn 同律错音区与漏一琴分别可检() {
        for (旧, 新) in [
            (
                "小黃鍾清聲，與午琴第七弦七徽實音同",
                "小黃鍾清聲，與子琴第一弦七徽實音同",
            ),
            (
                "蕤中第七弦蕤賓中聲，與子午二琴",
                "蕤中第七弦蕤賓中聲，與子琴",
            ),
        ] {
            let (单, 合) = 核书(&原.replace(旧, 新)).unwrap();
            assert!(!合 && 单.contains("以琴定弦 24/25"));
        }
    }
}
