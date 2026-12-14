use crate::{
    三调::判,
    刊数::{律, 连文},
    南风,
    南风影录::{循环影题, 组题, 贯珠影题, 通典, 通志},
    旋宫::{内六, 声, 定调, 收, 片, 若, 调表, 距, 选},
    生钟分::{卷段, 结果},
};
use std::{collections::BTreeSet, fmt::Write};

#[derive(Clone, Copy, PartialEq, Eq)]
pub(crate) enum 格 {
    贯珠,
    循环,
}
#[derive(Clone, Copy, PartialEq, Eq)]
pub(crate) struct 题 {
    pub 均: usize,
    pub 音: usize,
    pub 实律: usize,
}
impl 格 {
    pub(crate) fn 读端(self, 段: &mut 卷段) -> 结果<题> {
        let 先 = 选(段, &律)?;
        段.须(match self {
            Self::贯珠 => "為",
            Self::循环 => "之",
        })?;
        let 音 = 选(段, &声)?;
        let 均 = match self {
            Self::贯珠 => (先 + 12 - 距[音]) % 12,
            Self::循环 => 先,
        };
        Ok(题 {
            均,
            音,
            实律: (均 + 距[音]) % 12,
        })
    }
    pub(crate) fn 解题(self, 字: &str) -> 结果<题> {
        let mut 段 = 卷段::全(字, &[]);
        let 题 = self.读端(&mut 段)?;
        收(段)?;
        Ok(题)
    }
    pub(crate) fn 音序(self) -> [usize; 5] {
        match self {
            Self::贯珠 => [4, 3, 2, 1, 0],
            Self::循环 => [0, 3, 1, 4, 2],
        }
    }
    fn 名(self) -> &'static str {
        match self {
            Self::贯珠 => "贯珠",
            Self::循环 => "循环",
        }
    }
}
type 均音集 = BTreeSet<(usize, usize)>;
fn 可奏(表: 调表) -> 均音集 {
    let mut 集 = 均音集::new();
    for (均, 琴) in 表.iter().enumerate() {
        for (音, 间) in 距.iter().enumerate() {
            if 琴[2..].contains(&((均 + 间) % 12)) {
                集.insert((均, 音));
            }
        }
    }
    集
}
fn 核影题(
    格: 格,
    影: &[组题; 12],
    弦位: &均音集,
    端: [题; 2],
    单: &mut String,
) -> 结果<(均音集, bool)> {
    let mut 已 = 均音集::new();
    let (mut 组合, mut 题合, mut 端合) = (0, 0, 0);
    for (i, &(页, 组题, 题列)) in 影.iter().enumerate() {
        let mut 段 = 卷段::全(组题, &[]);
        let 组 = 选(&mut 段, &律)?;
        段.须(if 格 == 格::贯珠 {
            "五調"
        } else {
            "五曲"
        })?;
        收(段)?;
        组合 += usize::from(组 == i);
        let 题列: Vec<_> = 题列.split_whitespace().collect();
        if 题列.len() != 5 {
            return Err(format!("PDF {页} {组题} 组题或题数待核"));
        }
        for (j, 字) in 题列.iter().enumerate() {
            let 题 = 格.解题(字)?;
            let 键 = (题.均, 题.音);
            let 新 = 已.insert(键);
            let 题组 = match 格 {
                格::贯珠 => 题.均,
                格::循环 => 题.实律,
            };
            let 合 = 组 == 题组 && 题.音 == 格.音序()[j] && 弦位.contains(&键) && 新;
            题合 += usize::from(合);
            if !合 {
                writeln!(单, "影本 PDF {页} 页 {组题} 第{}题待核。", j + 1).unwrap()
            }
            if (i, j) == (0, 0) || (i, j) == (11, 4) {
                let 合 = 题 == 端[usize::from(i != 0)];
                端合 += usize::from(合);
                if !合 {
                    writeln!(
                        单,
                        "影题对底稿{}端有差：PDF {页} 页 {}之{}，实律 {}。",
                        if i == 0 { "首" } else { "尾" },
                        律[题.均],
                        声[题.音],
                        律[题.实律]
                    )
                    .unwrap()
                }
            }
        }
    }
    writeln!(
        单,
        "{}影本组序 {组合}/12，逐题 {题合}/60，底稿首尾 {端合}/2。",
        格.名()
    )
    .unwrap();
    Ok((已, (组合, 题合, 端合) == (12, 60, 2)))
}

fn 律号(字: &str) -> Option<usize> {
    let 正 = match 字 {
        "黄鍾" => "黃鍾",
        "大吕" => "大呂",
        "中呂" | "中吕" => "仲呂",
        "㽔賔" | "蕤賔" => "蕤賓",
        "南吕" => "南呂",
        _ => 字,
    };
    律.iter().position(|名| *名 == 正)
}
// 依每句标出的宫商角徵羽落位。《通典》末行四声的次序与前行不同。
fn 读逆句(原: &str) -> 结果<(&str, [&str; 5], bool)> {
    let mut 段 = 卷段::全(原, &[]);
    let 本 = 段.至("之律自")?;
    选(&mut 段, &["爲其宫", "為其宫", "為其宮"])?;
    let mut 各 = [""; 5];
    各[0] = 本;
    若(&mut 段, "〔");
    for _ in 0..4 {
        若(&mut 段, "，");
        段.须("為")?;
        let 名 = 段.至("之")?;
        let 音 = if 若(&mut 段, "徴") {
            3
        } else {
            选(&mut 段, &声)?
        };
        if 名.is_empty() || !各[音].is_empty() {
            return Err("逆查句空律名或重出同声".into());
        }
        各[音] = 名;
    }
    若(&mut 段, "，");
    段.须("此")?;
    if !若(&mut 段, "謂") {
        若(&mut 段, "為");
    }
    let 收名 = 段.至("之五聲也")?;
    选(&mut 段, &["。", "〕"])?;
    收(段)?;
    let 同 = 本 == 收名 || 律号(本).is_some() && 律号(本) == 律号(收名);
    Ok((本, 各, 同))
}
fn 核逆查(书: &str, 行表: &[&str], 弦位: &均音集, 单: &mut String) -> 结果<bool> {
    let (mut 合, mut 待识, mut 复名) = (0, 0, 0);
    let mut 已 = BTreeSet::new();
    for &行 in 行表 {
        let (本, 宫列, 同) = 读逆句(行)?;
        复名 += usize::from(同);
        if !同 {
            writeln!(单, "附算 {书}「{本}」句末重述律名有差。").unwrap()
        }
        let 本律 = 律号(本);
        if !已.insert(本律.map_or(本, |k| 律[k])) {
            return Err(format!("{书}逆查表重行"));
        }
        for (音, 宫) in 宫列.into_iter().enumerate() {
            if let (Some(均), Some(实)) = (律号(宫), 本律) {
                if 弦位.contains(&(均, 音)) && (均 + 距[音]) % 12 == 实 {
                    合 += 1
                } else {
                    writeln!(单, "{书} {本}为{宫}之{}，与弦表有差。", 声[音]).unwrap()
                }
            } else {
                待识 += 1;
                writeln!(单, "{书}「{本}」为「{宫}」之{}，律名待识。", 声[音]).unwrap()
            }
        }
    }
    let 总 = 行表.len() * 5;
    writeln!(
        单,
        "{书} 逆查 {} 律，逐格合 {合}/{总}，待识 {待识}。",
        行表.len()
    )
    .unwrap();
    let 未见: Vec<_> = 律.iter().filter(|字| !已.contains(**字)).copied().collect();
    writeln!(
        单,
        "附算 {书} 逆查句首尾律名 {复名}/{}；未列独立行：{}。",
        行表.len(),
        if 未见.is_empty() {
            "无".to_owned()
        } else {
            未见.join("、")
        }
    )
    .unwrap();
    Ok(合 == 总 && 复名 == 行表.len())
}
pub(crate) fn 外八<'a>(文: &'a str, 尾: &'a [usize]) -> 结果<卷段<'a>> {
    卷段::新(文, 尾, "## 律吕精义·外篇卷八", "## 律吕精义·外篇卷九")
}
pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(正文);
    let mut 内 = 内六(&文, &尾)?;
    let 外 = 外八(&文, &尾)?;
    let mut 单 = String::new();
    let (表, _, 调合) = 定调(内, &mut 单)?;
    let 弦位 = 可奏(表);
    内.寻("△旋宮譜六十調指法")?;
    let mut 段 = 片(内, "右自", "其名曰循環無端格。此二格者")?;
    let 行 = 段.行();
    段.须("右自")?;
    let 贯首 = 格::贯珠.读端(&mut 段)?;
    段.须("，至於")?;
    let 贯尾 = 格::贯珠.读端(&mut 段)?;
    段.须("，凡")?;
    let 调 = 段.数("調，其名曰端如貫珠格。復自")?;
    let 环首 = 格::循环.读端(&mut 段)?;
    段.须("，至於")?;
    let 环尾 = 格::循环.读端(&mut 段)?;
    段.须("，凡")?;
    let 曲 = 段.数("曲，")?;
    收(段)?;
    let 数合 = 调 == 60 && 曲 == 60 && 弦位.len() == 60;
    writeln!(
        单,
        "L{行} 两格题数 {调} 调、{曲} 曲，十二均弦表可奏 {} 格，{}。",
        弦位.len(),
        判(数合)
    )
    .unwrap();
    for (名, 端) in [
        ("贯珠首", 贯首),
        ("贯珠尾", 贯尾),
        ("循环首", 环首),
        ("循环尾", 环尾),
    ] {
        writeln!(
            单,
            "{名} {}均之{}，实律 {}，弦表{}此位。",
            律[端.均],
            声[端.音],
            律[端.实律],
            if 弦位.contains(&(端.均, 端.音)) {
                "有"
            } else {
                "缺"
            }
        )
        .unwrap()
    }
    let (贯, 贯合) = 核影题(格::贯珠, &贯珠影题, &弦位, [贯首, 贯尾], &mut 单)?;
    let (环, 环合) = 核影题(格::循环, &循环影题, &弦位, [环首, 环尾], &mut 单)?;
    let 共见 = 贯.intersection(&环).count();
    writeln!(单, "两格共见均音 {共见}/60。").unwrap();
    let mut 例 = 片(外, "【譜乃", "起調畢曲】")?;
    例.须("【譜乃黃鍾五調，下二首同】【")?;
    let 康首 = 格::循环.读端(&mut 例)?;
    例.须("，")?;
    let 起毕 = 选(&mut 例, &律)?;
    收(例)?;
    let 首合 = 康首 == 贯首 && 起毕 == 贯首.实律;
    writeln!(单, "康衢首题对贯珠格起点{}。", 判(首合)).unwrap();
    let 典合 = 核逆查("通典", &通典, &弦位, &mut 单)?;
    let 志合 = 核逆查("通志", &通志, &弦位, &mut 单)?;
    let 谱合 = 南风::核谱(外, &mut 单)?;
    Ok((
        单,
        调合 && 数合 && 贯合 && 环合 && 共见 == 60 && 首合 && 典合 && 志合 && 谱合,
    ))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 两格同集而旁证留缺() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合);
        for 文 in [
            "两格共见均音 60/60",
            "通典 逆查 11 律，逐格合 55/55",
            "未列独立行：姑洗",
            "通志「姑洗」为「杜鍾」之羽，律名待识",
            "逆查句首尾律名 12/12",
        ] {
            assert!(单.contains(文), "{文}")
        }
    }
    #[test]
    fn 两类格端不可互读() {
        let 试 = 原.replace("至於林鍾之角，凡六十曲", "至於林鍾之商，凡六十曲");
        let (单, 合) = 核书(&试).unwrap();
        assert!(
            !合 && 单.contains("影题对底稿尾端有差：PDF 102 页")
                && 单.contains("两格共见均音 60/60")
        );
        assert!(核书(&原.replace("右自南呂為羽", "右自南呂之羽")).is_err());
    }
    #[test]
    fn 逆查依声名归位且检查句末() {
        let (本, 宫, 复) = 读逆句(通典[10]).unwrap();
        assert!(复);
        assert_eq!(本, "應鍾");
        assert_eq!(宫, ["應鍾", "南呂", "林鍾", "姑洗", "太蔟"]);
        let 错 = 通典[10].replace("此謂應鍾", "此謂黃鍾");
        let (_, 仍为, 合) = 读逆句(&错).unwrap();
        assert!(!合 && 仍为 == 宫);
        let 重 = 通典[10].replace("為太蔟之羽", "為太蔟之角");
        assert!(读逆句(&重).is_err());
    }
}
