// 卷八倍、正、半三组，先实读，不以卷五或独算结果填入刊表。
use crate::{
    刊数::{律, 连文},
    吹口,
    度数::刊界,
    旋宫::{收, 片, 若},
    生钟分::{卷段, 结果},
    造管::{六尺, 六表, 摘尺寸, 栏名, 读六尺},
};
use std::fmt::Write;
pub(crate) fn 内八<'a>(文: &'a str, 尾: &'a [usize]) -> 结果<卷段<'a>> {
    卷段::新(文, 尾, "## 律吕精义·内篇卷八", "## 律吕精义·内篇卷九")
}
const 组名: [&str; 3] = ["倍律", "正律", "半律"];
#[derive(Clone, Copy, Default)]
pub(crate) struct 管项 {
    行: usize,
    pub(crate) 毫: i128,
}
pub(crate) type 管表 = [[[管项; 12]; 3]; 3];
pub(crate) fn 读竹管(八: 卷段) -> 结果<管表> {
    let mut 段 = 片(八, "#### △倍律", "右倍、正、半三十六律，吹口")?;
    let mut 表 = [[[管项::default(); 12]; 3]; 3];
    for (组, 三栏) in 表.iter_mut().enumerate() {
        for (j, 栏) in 三栏.iter_mut().enumerate() {
            if !若(&mut 段, "#### ") {
                若(&mut 段, "===");
            }
            段.须("△")?;
            段.须([组名[组], "外徑", "內徑"][j])?;
            for (i, 项) in 栏.iter_mut().enumerate() {
                if j == 0 {
                    段.须(律[i])?;
                    段.须("長")?;
                }
                let 录 = 摘尺寸(&mut 段, j != 0)?.折(10)?;
                *项 = 管项 {
                    行: 录.行,
                    毫: 录
                        .毫
                        .ok_or_else(|| format!("L{} 器表尺寸单位缺读", 录.行))?,
                };
                if (组, j, i) == (0, 0, 0) {
                    段.须("【樂器皆用夏尺造，造尺法見第十卷。】")?;
                }
                if (组, j, i) == (0, 0, 1) {
                    段.须("，")?;
                }
            }
        }
    }
    收(段)?;
    Ok(表)
}
fn 核竹表(管: &管表, 五: &六表, 单: &mut String) -> 结果<bool> {
    let 首方 = [20000 * 20000, 500 * 500 * 2, 500 * 500];
    let (mut 共合, mut 重合) = (0, 0);
    for (组, 三栏) in 管.iter().enumerate() {
        for (j, 栏) in 三栏.iter().enumerate() {
            let 方 = 刊界 {
                下: 首方[j],
                上: 首方[j],
            }
            .换(1, &[], &[]);
            for (i, 项) in 栏.iter().enumerate() {
                let 序 = 组 * 12 + i;
                let 算 = 方.立成整码(if j == 0 { 2 * 序 } else { 序 }, 1)? as i128;
                if 项.毫 == 算 {
                    共合 += 1;
                } else {
                    writeln!(
                        单,
                        "L{} {}{}{}书 {}，独算 {算} 毫",
                        项.行, 组名[组], 律[i], 栏名[j], 项.毫
                    )
                    .unwrap();
                }
                if (12..28).contains(&序) {
                    let 另 = 五[3][序 - 12][j];
                    if 另.毫 == Some(项.毫) {
                        重合 += 1;
                    } else {
                        let 记 = 另.毫.map_or_else(
                            || "卷五缺读".into(),
                            |毫| format!("卷五 L{} {毫} 毫", 另.行),
                        );
                        writeln!(
                            单,
                            "卷八 L{} {}{}{} {} 毫，{记}",
                            项.行, 组名[组], 律[i], 栏名[j], 项.毫
                        )
                        .unwrap();
                    }
                }
            }
        }
    }
    let 同径 = 管
        .windows(2)
        .flat_map(|对| 对[0][2].iter().zip(&对[1][1]))
        .filter(|(内, 外)| 内.毫 == 外.毫)
        .count();
    writeln!(
        单,
        "卷八三十六管：三栏独算 {共合}/108，对卷五夏尺实读 {重合}/48，上组内径对下组外径 {同径}/24"
    )
    .unwrap();
    Ok((共合, 重合, 同径) == (108, 48, 24))
}
// 平方界都以 1/16 夏毫平方为单位。长度跨组要平方倍长比，径的平方只按一倍变动。
fn 平方界(毫: i128, 来源: usize, 目标: usize, 栏: usize) -> (i128, i128) {
    let 次 = 4 + (来源 as i32 - 目标 as i32) * if 栏 == 0 { 2 } else { 1 };
    let 倍 = 1i128 << 次;
    (毫 * 毫 * 倍, (毫 + 1) * (毫 + 1) * 倍)
}
fn 核异组(管: &管表, 五: &六表, 单: &mut String) -> bool {
    let (mut 唯一, mut 多值, mut 有差, mut 缺读, mut 无交) = (0, 0, 0, 0, 0);
    for (位, _) in 五[3].iter().enumerate() {
        let 目标 = 1 + 位 / 12;
        let i = 位 % 12;
        let 另组 = 3 - 目标;
        for (j, 栏) in 栏名.iter().enumerate() {
            let 名 = format!("{}{}{栏}", 组名[目标], 律[i]);
            let 倍 = 管[0][j][i];
            let 另 = 管[另组][j][i];
            let 甲 = 平方界(倍.毫, 0, 目标, j);
            let 乙 = 平方界(另.毫, 另组, 目标, j);
            let 下 = 甲.0.max(乙.0);
            let 上 = 甲.1.min(乙.1);
            if 下 >= 上 {
                无交 += 1;
                writeln!(
                    单,
                    "卷八异组无交：{名}，据 L{}、L{}，六尺本栏暂缺推数",
                    倍.行, 另.行
                )
                .unwrap();
                continue;
            }
            for (k, (尺名, _, _, 首毫)) in 六尺.iter().enumerate() {
                let 母 = 16 * 六尺[3].3.pow(2);
                let 首 = (下 * 首毫.pow(2) / 母).isqrt();
                let 末 = ((上 * 首毫.pow(2) - 1) / 母).isqrt();
                let 项 = 五[k][位][j];
                if 项.毫.is_some_and(|数| (首..=末).contains(&数)) {
                    if 首 == 末 {
                        唯一 += 1;
                    } else {
                        多值 += 1;
                    }
                    continue;
                }
                let 记 = if let Some(数) = 项.毫 {
                    有差 += 1;
                    format!("卷五 L{} 载 {数} 毫有差", 项.行)
                } else {
                    缺读 += 1;
                    "卷五缺读".into()
                };
                let 范围 = if 首 == 末 {
                    首.to_string()
                } else {
                    format!("{首} 至 {末}")
                };
                writeln!(
                    单,
                    "卷八 L{}、L{} 异组还推{尺名}{名}，可能刊数 {范围} 毫，{记}",
                    倍.行, 另.行
                )
                .unwrap();
            }
        }
    }
    writeln!(单,"卷八异组还推卷五：唯一且合 {唯一}，多值含书数 {多值}，书数有差 {有差}，缺读 {缺读}，两来源无交 {无交}/48 栏").unwrap();
    唯一 + 多值 == 288
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let 管 = 读竹管(内八(&文, &尾)?)?;
    let 表 = 读六尺(卷段::新(
        &文,
        &尾,
        "## 律吕精义·内篇卷五",
        "## 律吕精义·内篇卷六",
    )?)?;
    let mut 单 = String::new();
    let 同 = 核竹表(&管, &表, &mut 单)?;
    let 异 = 核异组(&管, &表, &mut 单);
    let (口, 口合) = 吹口::核书(原)?;
    单.push_str(&口);
    Ok((单, 同 && 异 && 口合))
}

#[cfg(test)]
mod 试 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 缺字与推数并列() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合);
        assert!(单.contains("可能刊数 5669 毫，卷五缺读"));
        assert!(单.contains("三栏独算 108/108"));
    }
    #[test]
    fn 异组恰好碰界不计相交() {
        let 试本 = 原.replacen(
            "黃鍾長二尺【樂器皆用夏尺",
            "黃鍾長一尺九寸九分九厘九毫【樂器皆用夏尺",
            1,
        );
        let (单, 合) = 核书(&试本).unwrap();
        assert!(!合);
        assert!(单.contains("两来源无交 2/48 栏"));
    }
    #[test]
    fn 试本补字能独立复算() {
        let 试本 = 原.replacen("五寸六分六嫠九毫", "五寸六分六厘九毫", 1);
        let (单, 合) = 核书(&试本).unwrap();
        assert!(合);
        assert!(单.contains("唯一且合 165，多值含书数 123，书数有差 0，缺读 0"));
    }
}
