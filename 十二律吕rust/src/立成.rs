use crate::{
    刊数::{律, 数字, 连文},
    实积::立成题,
    度数::{共值, 刊界, 每分},
    律管::{表名, 读取管表, 读表, 起法, 部},
    面幂::{卷三, 积题, 面位, 面题},
};
use std::fmt::Write;

const 六名: [&str; 6] = ["外周", "外徑", "內徑", "內周", "麵冪", "通長"];
const 格尺: u128 = 1_000_000_000_000_000;
// 实刊十四栏。夹注仅见于本栏黄钟，却把整栏十二格同时借给下一组。
const 栏序: [(usize, usize, &str, Option<usize>); 14] = [
    (5, 0, "（尺寸分）", None),
    (5, 1, "（尺寸分）", None),
    (5, 2, "（寸分）", None),
    (0, 0, "（寸分）", None),
    (3, 0, "（寸分）", Some(0)),
    (3, 1, "（寸分）", Some(0)),
    (3, 2, "（分）", None),
    (1, 0, "（分）", None),
    (2, 0, "（分）", Some(1)),
    (2, 1, "（分）", Some(1)),
    (2, 2, "（分）", None),
    (4, 0, "（分）", None),
    (4, 1, "", None),
    (4, 2, "", None),
];
pub(crate) fn 核书(正文: &str) -> Result<(String, bool), String> {
    let (文, 行尾) = 连文(正文);
    let mut 单 = String::new();
    let (卷二, 管) = 读取管表(&文, &行尾, &表名, &mut 单)?;
    let (比, 起合) = 起法(卷二, &管, &mut 单)?;
    let (首, 卷) = 卷三(&文)?;
    let 面首 = 卷.find(面题).ok_or("缺面幂题")? + 面题.len();
    let (面段, _) = 卷[面首..].split_once(积题).ok_or("缺面幂表尾")?;
    let 面 = 读表(面段, "麵冪", 首 + 面首, &行尾, &mut 单)?;
    let 短表 = [&管[1], &管[2], &管[3], &管[4], &面, &管[0]];
    let 首量 = |i: usize| {
        短表[i].得[0]
            .界
            .filter(|界| 界.下 == 界.上 && 界.下 > 0)
            .ok_or("立成须从倍黄钟定径、定长起算")
    };
    let 径 = 首量(2)?;
    let 长 = 首量(5)?;
    let 首方 = [
        比.由径(0, 径),
        比.由径(1, 径),
        比.由径(2, 径),
        比.由径(3, 径),
        径.换(4, &[50], &[81, 每分, 每分, 每分, 每分]),
        长.换(2, &[], &[每分, 每分]),
    ];
    let 左 = 卷.find(立成题).ok_or("缺立成题")? + 立成题.len();
    let (段, _) = 卷[左..].split_once("倍律實積：").ok_or("六栏立成缺表尾")?;
    let mut 余 = 段;
    let 行号 = |余: &str| 行尾.partition_point(|&末| 末 <= 首 + 左 + 段.len() - 余.len()) + 1;
    let 取 = |余: &mut &str, 词: &str| -> Result<(), String> {
        *余 = 余
            .strip_prefix(词)
            .ok_or_else(|| format!("L{} 立成应有 {词}", 行号(余)))?;
        Ok(())
    };
    let mut 账 = [[0; 4]; 6];
    let mut 实刊 = 0;
    let mut 刊合 = 0;
    for (栏, 组, 位头, 借) in 栏序 {
        取(&mut 余, &format!("{}{}：", 部[组], 六名[栏]))?;
        取(&mut 余, 位头)?;
        for (n, 律名) in 律.iter().enumerate() {
            取(&mut 余, 律名)?;
            let 行 = 行号(余);
            let mut 列 = 余.chars();
            let mut 码 = 0;
            for _ in 0..18 {
                码 = 码 * 10
                    + 列
                        .next()
                        .and_then(数字)
                        .ok_or_else(|| format!("L{行} 立成数词不足十八位或遇异字"))?
                        as u128;
            }
            余 = 列.as_str();
            if 余.chars().next().and_then(数字).is_some() {
                return Err(format!("L{行} 立成数词多于十八位"));
            }
            let 格 = 刊界 {
                下: 码, 上: 码 + 1
            };
            if let Some(借栏) = 借 {
                if n == 0 {
                    取(&mut 余, &format!("【與{}{}同】", 部[组 + 1], 六名[借栏]))?;
                }
            }
            实刊 += 1;
            for (k, g) in std::iter::once((栏, 组)).chain(借.map(|k| (k, 组 + 1))) {
                let i = g * 12 + n;
                let 称 = format!("{}{律名}{}", 部[g], 六名[k]);
                let 记 = &mut 账[k];
                记[3] += 1;
                let 单位 = if k == 4 { 面位 } else { 每分 };
                for (侧, 读法, 项) in [(0, "前句", &短表[k].得[i]), (1, "后句", &短表[k].置[i])]
                {
                    if 项
                        .界
                        .is_some_and(|界| 共值(&[界.换(1, &[], &[单位]), 格.换(1, &[], &[格尺])]))
                    {
                        记[侧] += 1;
                    } else {
                        writeln!(
                            单,
                            "L{行} {称} 对{读法} L{}「{}」{}",
                            项.行,
                            项.字,
                            if 项.界.is_some() {
                                "有差"
                            } else {
                                "缺读"
                            }
                        )
                        .unwrap();
                    }
                }
                let 算 = 首方[k].立成整码(if k >= 4 { 2 * i } else { i }, 格尺)?;
                if 算 == 码 {
                    记[2] += 1;
                    刊合 += usize::from(k == 栏);
                } else {
                    let 号 = if 码 < 算 { "-" } else { "" };
                    let 差 = 码.abs_diff(算);
                    writeln!(
                        单,
                        "L{行} {称} 立成与独算相差 {号}{差} 个末位单位（刊减算）"
                    )
                    .unwrap();
                }
            }
        }
    }
    if !余.is_empty() {
        return Err(format!("L{} 六栏立成之后仍有余字", 行号(余)));
    }
    for (名, [前, 后, 独, 总]) in 六名.iter().zip(账) {
        writeln!(
            单,
            "{名}立成：前句 {前}/{总}，后句 {后}/{总}，独算 {独}/{总}"
        )
        .unwrap();
    }
    writeln!(单, "六栏立成实刊 {实刊} 格，独算舍尾相合 {刊合}/{实刊}").unwrap();
    Ok((单, 起合 && 刊合 == 168 && 账 == [[36; 4]; 6]))
}
#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 实刊一格借作两格() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合 && 单.contains("167/168"));
        assert_eq!(单.matches("立成与独算相差 10 个末位单位").count(), 2);
        let 书 = 原.replace("二一【與半律外周同】", "一一【與半律外周同】");
        let (单, 合) = 核书(&书).unwrap();
        assert!(!合 && 单.contains("168/168") && !单.contains("立成与独算相差"));
        assert!(核书(&书.replace("【與半律外周同】", "【與半律內周同】")).is_err());
    }
    #[test]
    fn 整根非整根与不同折半次数() {
        let 方 = 刊界 { 下: 64, 上: 64 }.换(1, &[], &[]);
        assert_eq!(方.立成整码(0, 10).unwrap(), 80);
        assert_eq!(方.立成整码(12, 10).unwrap(), 56);
        assert_eq!(方.立成整码(24, 10).unwrap(), 40);
        let 开方 = 刊界 { 下: 2, 上: 2 }.换(1, &[], &[]);
        assert_eq!(开方.立成整码(0, 10).unwrap(), 14);
    }
}
