use crate::{
    刊数::{律, 数字, 算例数, 连文},
    度数::{共值, 刊界, 每分, 比界},
    律管::{管表, 读取管表, 读表, 部},
};
use std::fmt::Write;
type 结果<T> = Result<T, String>;
pub(crate) const 面位: u128 = 100_000_000;
pub(crate) const 面题: &str = "次求三十六律麵冪真數";
pub(crate) const 积题: &str = "次求三十六律實積真數，";
fn 两位(组: &str) -> Option<u128> {
    let 正 = |字: &char| 数字(*字).is_some_and(|n| n > 0);
    match 组.chars().collect::<Vec<_>>().as_slice() {
        ['○', '○'] => Some(0),
        ['○', 个] if 正(个) => 数字(*个).map(|n| n as u128),
        ['十'] => Some(10),
        ['十', 个] if 正(个) => Some((10 + 数字(*个)?) as u128),
        [高, '十'] if 正(高) => Some((10 * 数字(*高)?) as u128),
        [高, '十', 个] if 正(高) && 正(个) => Some((10 * 数字(*高)? + 数字(*个)?) as u128),
        _ => None,
    }
}
pub(crate) fn 读面幂(原: &str) -> 结果<刊界> {
    let mut 文 = 原;
    let (mut 值, mut 宽) = (0, 面位);
    for (i, 位) in "分厘毫絲忽".chars().enumerate() {
        let (组, 后) = 文
            .split_once(位)
            .filter(|(组, _)| !组.is_empty())
            .ok_or_else(|| format!("面积缺{位}位「{原}」"))?;
        let 数 = if i == 0 {
            if 组 == "○" {
                0
            } else {
                算例数(组)? as u128
            }
        } else {
            两位(组).ok_or_else(|| format!("面积{位}的两位数待核「{组}」"))?
        };
        值 += 数 * 宽;
        文 = if 组.ends_with('十') {
            后.strip_prefix('○').unwrap_or(后)
        } else {
            后
        };
        if 文.is_empty() {
            return Ok(刊界 {
                下: 值,
                上: 值 + if i == 0 { 0 } else { 宽 },
            });
        }
        宽 /= 100;
    }
    Err(format!("面积忽位之后仍有余字「{文}」"))
}
pub(crate) fn 卷三(文: &str) -> 结果<(usize, &str)> {
    let 起 = 文.find("## 律吕精义·内篇卷三").ok_or("缺内篇卷三")?;
    let (卷, _) = 文[起..]
        .split_once("## 律吕精义·内篇卷四")
        .ok_or("卷三缺卷尾")?;
    Ok((起, 卷))
}
fn 仿六术(径: &管表, 周: &管表, 面: &管表, 单: &mut String) -> bool {
    let mut 径合 = 0;
    let mut 六合 = [0; 6];
    for (i, 幂项) in 面.得.iter().enumerate() {
        let 径项 = 径.得[i];
        let 周项 = 周.得[i];
        let 长四次 = |长度: 刊界, 周法: bool| {
            let mut 子 = vec![100];
            let mut 母 = vec![每分; 4];
            母.push(162);
            if 周法 {
                子.extend([4, 9, 9, 9, 9]);
                母.extend([40; 4]);
            }
            长度.换(4, &子, &母)
        };
        let 二次合 = |长度: Option<刊界>, 周法: bool| {
            if let (Some(长), Some(幂)) = (长度, 幂项.界) {
                共值(&[长四次(长, 周法), 幂.换(2, &[], &[面位, 面位])])
            } else {
                false
            }
        };
        let 径幂合 = 二次合(径项.界, false);
        径合 += usize::from(径幂合);
        if !径幂合 {
            writeln!(
                单,
                "{}{} 径幂待核 L{}「{}」 L{}「{}」",
                部[i / 12],
                律[i % 12],
                径项.行,
                径项.字,
                幂项.行,
                幂项.字
            )
            .unwrap();
        }
        if i == 0 {
            continue;
        }
        let 周幂合 = 二次合(周项.界, true);
        // 两组互求各自共用一个等式。两种旧法按所写运算分别检验。
        let (四归, 两半) = if let (Some(周), Some(径), Some(幂)) = (周项.界, 径项.界, 幂项.界)
        {
            let 核积 = |甲: 比界, 乙: 比界| 共值(&[甲.乘(&乙), 幂.换(1, &[], &[面位])]);
            (
                核积(周.换(1, &[], &[每分, 4]), 径.换(1, &[], &[每分])),
                核积(周.换(1, &[], &[每分, 2]), 径.换(1, &[], &[每分, 2])),
            )
        } else {
            (false, false)
        };
        for (计, 合) in 六合
            .iter_mut()
            .zip([周幂合, 周幂合, 径幂合, 径幂合, 四归, 两半])
        {
            *计 += usize::from(合);
        }
    }
    writeln!(单, "内径与面积同位共解 {径合}/36").unwrap();
    writeln!(
        单,
        "大吕以下三十五律据得数仿六术，各术末数相容 {}（正反算同一关系；无逐步书值）",
        六合.map(|n| format!("{n}/35")).join(" ")
    )
    .unwrap();
    径合 == 36 && 六合 == [35; 6]
}
fn 长率复算(全文: &str, 行尾: &[usize], 面: &管表, 单: &mut String) -> 结果<bool> {
    let 题 = "右乃無射倍律積算【置無射倍律積算進一位為實，以應鍾倍律積算為法除之，得應鍾。】";
    let mut 处 = 全文.match_indices(题);
    let (位, _) = 处.next().ok_or("卷一缺无射积算题")?;
    if 处.next().is_some() {
        return Err("卷一无射积算题重出".into());
    }
    let 起 = 位 + 题.len();
    let (字, _) = 全文[起..]
        .split_once("右乃應鍾倍律積算")
        .ok_or("卷一缺应钟积算长率")?;
    let 尾 = 字
        .strip_prefix('一')
        .filter(|列| !列.is_empty())
        .ok_or("应钟长率缺整数一或尾数")?;
    let 行 = 行尾.partition_point(|&末| 末 <= 起) + 1;
    let 核步 = |比: &比界, 上: Option<刊界>, 下: Option<刊界>| match (上, 下) {
        (Some(甲), Some(乙)) => 共值(&[甲.换(1, &[], &[]), 乙.换(1, &[], &[]).乘(比)]),
        _ => false,
    };
    let 率 = 比界::十进(1, 尾, true, 1)?;
    let mut 长合 = 0;
    for (上, 下) in 面.置.iter().zip(&面.得[1..]) {
        if 核步(&率, 上.界, 下.界) {
            长合 += 1;
        } else {
            writeln!(单, "L{} 另取积算长率仍有差", 上.行).unwrap();
        }
    }
    writeln!(
        单,
        "另取 L{行} 应钟倍律长率试算 {长合}/35 相容（含除数异字句）"
    )
    .unwrap();
    // 长率逐位截短，只取刊面确数；每次都让同一个除数去核三十五行。
    let mut 截合 = Vec::new();
    for 止 in 尾
        .char_indices()
        .map(|(i, _)| i)
        .chain(std::iter::once(尾.len()))
    {
        let 截 = 比界::十进(1, &尾[..止], false, 1)?;
        截合.push(
            面.置
                .iter()
                .zip(&面.得[1..])
                .filter(|(上, 下)| 核步(&截, 上.界, 下.界))
                .count(),
        );
    }
    let 数 = 截合.len() - 1;
    write!(单, "附算 长率舍到小数后逐位作定数，原刊尾数 {数} 位").unwrap();
    if let Some(n) = 截合.iter().position(|&合| 合 == 35) {
        if n > 0 {
            write!(单, "，前一位只合 {}/35", 截合[n - 1]).unwrap();
        }
        writeln!(单, "，首次三十五步全合在第 {n} 位；足位 {}/35", 截合[数]).unwrap();
    } else {
        writeln!(单, "，无一档三十五步全合；足位 {}/35", 截合[数]).unwrap();
    }
    Ok(长合 == 35)
}
pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (全文, 行尾) = 连文(正文);
    let mut 单 = String::new();
    let (_, 管) = 读取管表(&全文, &行尾, &["內徑", "內周"], &mut 单)?;
    let (首, 卷) = 卷三(&全文)?;
    let 起 = 卷.find(面题).ok_or("缺面幂表题")? + 面题.len();
    let (段, _) = 卷[起..].split_once(积题).ok_or("缺面幂表尾")?;
    let 面 = 读表(段, "麵冪", 首 + 起, &行尾, &mut 单)?;
    let 长合 = 长率复算(&全文, &行尾, &面, &mut 单)?;
    let 横合 = 仿六术(&管[0], &管[1], &面, &mut 单);
    Ok((单, 面.合 && 长合 && 横合))
}
#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 每平方位进百与刊宽() {
        for (字, 下, 宽) in [
            ("○分", 0, 0),
            ("一十九分", 19 * 面位, 0),
            ("○分○三厘", 3_000_000, 1_000_000),
            ("一分八十厘○二十四毫", 180_240_000, 10_000),
            ("一分○○厘○○毫○○絲○一忽", 100_000_001, 1),
        ] {
            let 界 = 读面幂(字).unwrap();
            assert_eq!((界.下, 界.上 - 界.下), (下, 宽), "{字}");
        }
        for 字 in [
            "",
            "三厘",
            "一分三厘",
            "一分○厘",
            "一分○三毫",
            "一分一十百厘",
            "一分○○厘○○毫○○絲○○忽○",
        ] {
            assert!(读面幂(字).is_err(), "{字}");
        }
    }
    #[test]
    fn 原刊短长率分开() {
        let (单, 合) = 核书(原).unwrap();
        assert!(
            !合 && 单.contains("麵冪 书值36  接数同字 34/34  刊率递推相容 31/35  有差 3  待核 1")
        );
        assert!(单.contains("前一位只合 32/35，首次三十五步全合在第 10 位；足位 35/35"));
        let (单, 合) = 核书(&原.replace("十憶○五千九百四十六萬", "十億○五千九百四十六萬")).unwrap();
        assert!(!合 && 单.contains("刊率递推相容 32/35  有差 3  待核 0"));
    }
    #[test]
    fn 同一短率算刊面与计余不同() {
        let 题 = "右乃無射倍律積算【置無射倍律積算進一位為實，以應鍾倍律積算為法除之，得應鍾。】";
        let 首 = 原.find(题).unwrap() + 题.len();
        let mut 书 = 原.to_owned();
        let 尾 = 首 + 原[首..].find('\n').unwrap();
        书.replace_range(首..尾, "一○五九四六三○九四");
        let (单, 合) = 核书(&书).unwrap();
        assert!(
            !合 && 单.contains("另取 L74 应钟倍律长率试算 35/35")
                && 单.contains("无一档三十五步全合；足位 32/35")
        );
    }
}
