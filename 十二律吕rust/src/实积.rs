use crate::{
    刊数::{律, 数字, 算例数, 连文},
    密率::无射兆率,
    度数::{交界, 共值, 刊界, 每分, 比界, 约数, 读度数},
    律管::{书值, 刊率, 按率读表, 核影, 管表, 读取管表, 读表, 部},
    面幂::{卷三, 积题, 面位, 面题},
};
use std::fmt::Write;
type 结果<T> = Result<T, String>;
pub(crate) const 积位: u128 = 1_000_000_000_000;
const 十兆: u128 = 100_000_000_000_000_000;
pub(crate) const 立成题: &str = "新法倍、正、半律，通長、周、徑、冪、積，算率立成。";
const 立成末: &str = "立成圖者，校正算術所用";
const 无射题: &str =
    "右乃南呂倍律積算【置南呂倍律積算進一位為實，以應鍾倍律積算為法除之，得無射。】";
const 数字列: [char; 10] = ['○', '一', '二', '三', '四', '五', '六', '七', '八', '九'];

fn 三位字(n: usize) -> String {
    let (百, 十, 个) = (n / 100, n / 10 % 10, n % 10);
    let mut 字 = String::from(数字列[百]);
    if 百 > 0 {
        字.push('百');
    }
    if 十 > 0 {
        字.push(数字列[十]);
        字.push('十');
    } else if 个 > 0 || 百 == 0 {
        字.push('○');
    }
    if 个 > 0 || n == 0 {
        字.push(数字列[个]);
    }
    字
}
fn 摘<'a>(余: &mut &'a str, 末: &str) -> 结果<&'a str> {
    let (词, 后) = 余.split_once(末).ok_or_else(|| format!("实积缺「{末}」"))?;
    if 词.is_empty() || 词.contains(['，', '。']) {
        return Err(format!("实积字段待核「{词:.48}」"));
    }
    *余 = 后;
    Ok(词)
}
pub(crate) fn 读实积(原: &str) -> 结果<刊界> {
    let mut 余 = 原;
    let 整 = 摘(&mut 余, "分")?;
    let mut 值 = if 整 == "○" {
        0
    } else {
        算例数(整)? as u128
    };
    for 位 in ["厘", "毫", "絲", "忽"] {
        let 字 = 摘(&mut 余, 位)?;
        let 数 = if 字 == "○○○" {
            0
        } else {
            算例数(字)? as usize
        };
        if 数 >= 1000 || 三位字(数) != 字 {
            return Err(format!("立方数三位组待核「{字}{位}」"));
        }
        // 末尾的十位或百位在单位字之后补圈。下一组开头仍可有自己的圈。
        for 阶 in [10, 100] {
            if 数 != 0 && 数 % 阶 == 0 {
                余 = 余
                    .strip_prefix('○')
                    .ok_or_else(|| format!("立方数{位}后缺占位圈「{原}」"))?;
            }
        }
        值 = 值 * 1000 + 数 as u128;
    }
    if !余.is_empty() {
        return Err(format!("实积忽后余字「{余}」"));
    }
    Ok(刊界 {
        下: 值, 上: 值 + 1
    })
}

struct 首积 {
    字面: 比界,
    含余: 比界,
    从径平方: 比界,
    下位: Vec<比界>,
    相容: bool,
}

fn 起算(引: &str, 六术: &str, 长项: 书值, 行: usize, 单: &mut String) -> 结果<首积> {
    let mut 余 = 引
        .strip_prefix("先置黃鍾倍律麵冪全數")
        .ok_or("实积缺面幂全数")?;
    let 整 = 算例数(摘(&mut 余, "分")?)? as u128;
    let 尾 = 摘(&mut 余, "為實，以黃鍾倍律通長")?;
    let 长字 = 摘(&mut 余, "乘之，得")?;
    let 积字 = 余
        .strip_suffix("，是為實積。就置所得為實，依後項乘除之。")
        .ok_or("实积起算缺乘句")?;
    let 长 = 长项
        .界
        .filter(|界| 界.上 == 界.下 && 界.下 > 0 && 长字 == 长项.字)
        .ok_or("实积所取通长与表首待核")?;
    if 尾.is_empty() {
        return Err("实积面幂全数缺尾数".into());
    }
    let 首刊 = 读实积(积字)?;
    let 长分 = 长.换(1, &[], &[每分]);
    let 字面 = 比界::十进(整, 尾, false, 1)?.乘(&长分);
    let 含余 = 比界::十进(整, 尾, true, 1)?.乘(&长分);
    let 直合 = 共值(&[字面.clone(), 首刊.换(1, &[], &[积位])]);
    let 相容 = 共值(&[含余.clone(), 首刊.换(1, &[], &[积位])]);
    let 尾码: String = 尾
        .chars()
        .filter_map(数字)
        .map(|n| (b'0' + n as u8) as char)
        .collect();
    let 商 = format!("{整}{尾码}")
        .parse::<u128>()
        .ok()
        .and_then(|码| {
            Some((
                码.checked_mul(长.下)?,
                10u128
                    .checked_pow(尾码.len().try_into().ok()?)?
                    .checked_mul(每分)?,
            ))
        })
        .map(|(子, 母)| 约数(子, 母))
        .unwrap_or_else(|| format!("{整}.{尾码} × {}", 约数(长.下, 每分)));
    writeln!(
        单,
        "L{行} 黄钟实积：全数书面值乘通长 = {商} 立方分，书载末位{}，计入全数末位余量{}",
        if 直合 { "相合" } else { "有差" },
        if 相容 { "相容" } else { "有差" }
    )
    .unwrap();
    // 径求幂两次自乘，乘、除各一次后开平方。保留积的平方，不近似开根。
    let (_, mut 径句) = 六术
        .split_once("徑求冪術：置黃鍾倍律內徑")
        .ok_or("缺径求幂术")?;
    let 径 = 读度数(摘(&mut 径句, "，自乘得")?)?;
    if 径.下 == 0 || 径.上 != 径.下 {
        return Err("实积须由正的定径起算".into());
    }
    摘(&mut 径句, "，又自乘得")?;
    摘(&mut 径句, "，以")?;
    let 乘 = 算例数(摘(&mut 径句, "乘之，得")?)? as u128;
    摘(&mut 径句, "，以")?;
    let 除 = 算例数(摘(&mut 径句, "除之，得")?)? as u128;
    摘(&mut 径句, "為實，開平方法除之，得")?;
    摘(&mut 径句, "，是為麵冪。")?;
    let 从径平方 = 径
        .换(4, &[乘], &[除, 每分, 每分, 每分, 每分])
        .乘(&长分.乘(&长分));
    let 下位 = 数字列
        .iter()
        .map(|字| Ok(比界::十进(整, &format!("{尾}{字}"), true, 1)?.乘(&长分)))
        .collect::<结果<_>>()?;
    Ok(首积 {
        字面,
        含余,
        从径平方,
        下位,
        相容,
    })
}

fn 贯通(表: &管表, 首: &首积, 单: &mut String) -> bool {
    if 表.步比.iter().any(Option::is_none)
        || 表
            .得
            .iter()
            .zip(&表.置)
            .any(|(得, 置)| 得.界.is_none() || 得.字 != 置.字)
    {
        writeln!(单, "实积累计待核：先查各步刊率、书值及前得后置").unwrap();
        return false;
    }
    let mut 历除 = Vec::new();
    let mut 历乘 = vec![积位];
    let mut 各界 = Vec::new();
    let mut 已报字面差 = false;
    for (i, 项) in 表.得.iter().enumerate() {
        if i > 0 {
            历除.push(表.步比[i - 1].unwrap());
            历乘.push(十兆);
        }
        let 界 = 项.界.unwrap().换(1, &历除, &历乘);
        let 律位 = format!("{}{}", 部[i / 12], 律[i % 12]);
        if i > 0 && !已报字面差 && !共值(&[首.字面.clone(), 界.clone()]) {
            writeln!(单, "L{} 从首乘积书面值直推首差 {律位}", 项.行).unwrap();
            已报字面差 = true;
        }
        各界.push(界);
        if !共值(&各界) {
            各界.pop();
            writeln!(单, "L{} 实积累计首差 {律位}", 项.行).unwrap();
            break;
        }
    }
    let 数 = 各界.len();
    let 完 = 数 == 36;
    if let (true, Some((下, 上, Some(交)))) = (完, 交界(&各界)) {
        writeln!(
            单,
            "附算 三十六格反推首积，共同下界取自 L{} {}{}，共同上界取自 L{} {}{}",
            表.得[下].行,
            部[下 / 12],
            律[下 % 12],
            表.得[上].行,
            部[上 / 12],
            律[上 % 12]
        )
        .unwrap();
        let mut 表容 = String::new();
        let mut 径容 = String::new();
        for (i, 界) in 首.下位.iter().enumerate() {
            if let Some((_, _, Some(容))) = 交界(&[交.clone(), 界.clone()]) {
                表容.push(数字列[i]);
                if 共值(&[容.乘(&容), 首.从径平方.clone()]) {
                    径容.push(数字列[i]);
                }
            }
        }
        writeln!(
            单,
            "附算 首面幂续写一位，三十六格可容「{表容}」，再与内径同核可容「{径容}」"
        )
        .unwrap();
    }
    let 直合 = 完 && !已报字面差 && 共值(&[首.字面.clone(), 各界[0].clone()]);
    各界.push(首.含余.clone());
    let 余合 = 完 && 共值(&各界);
    let mut 各方: Vec<_> = 各界.iter().map(|界| 界.乘(界)).collect();
    各方.push(首.从径平方.clone());
    let 方合 = 完 && 共值(&各方);
    writeln!(单, "实积刊率从首格无中途取位，连续共解 {数}/36").unwrap();
    writeln!(
        单,
        "首乘积至三十六格：书面值{}，计末位余量{}",
        if 直合 { "贯通" } else { "未贯通" },
        if 余合 { "贯通" } else { "未贯通" }
    )
    .unwrap();
    writeln!(
        单,
        "从内径求幂再乘通长，独立起数{}",
        if 方合 {
            "贯通全表"
        } else {
            "未贯通全表"
        }
    )
    .unwrap();
    余合 && 方合
}

fn 横核(面: &管表, 长: &管表, 积: &管表, 单: &mut String) -> bool {
    let mut 合 = true;
    for (名, 面, 长, 积) in [
        ("得数", &面.得, &长.得, &积.得),
        ("置数", &面.置, &长.置, &积.置),
    ] {
        let (mut 同, mut 缺) = (0, 0);
        for (i, ((a, b), c)) in 面.iter().zip(长).zip(积).enumerate() {
            if let (Some(幂), Some(长), Some(积)) = (a.界, b.界, c.界) {
                let 算 = 幂.换(1, &[], &[面位]).乘(&长.换(1, &[], &[每分]));
                if 共值(&[算, 积.换(1, &[], &[积位])]) {
                    同 += 1;
                    continue;
                }
            } else {
                缺 += 1;
            }
            writeln!(
                单,
                "{名}{}{} 幂长积待核 L{}「{}」 L{}「{}」 L{}「{}」",
                部[i / 12],
                律[i % 12],
                a.行,
                a.字,
                b.行,
                b.字,
                c.行,
                c.字
            )
            .unwrap();
        }
        writeln!(
            单,
            "{名}面积乘通长与实积相容 {同}/36  有差 {}  缺读 {缺}",
            36 - 同 - 缺
        )
        .unwrap();
        合 &= 同 == 36;
    }
    合
}

fn 核立成(
    段: &str,
    前文: &str,
    表: &管表,
    首方: &比界,
    行号: impl Fn(&str) -> usize,
    单: &mut String,
) -> 结果<bool> {
    let mut 处 = 前文.match_indices(无射题);
    let (位, _) = 处.next().ok_or("缺卷一无射长率")?;
    if 处.next().is_some() {
        return Err("卷一无射长率题重出".into());
    }
    let (字, _) = 前文[位 + 无射题.len()..]
        .split_once("右乃無射倍律積算")
        .ok_or("无射长率缺末题")?;
    let 尾 = 字
        .strip_prefix('一')
        .filter(|s| !s.is_empty())
        .ok_or("无射长率缺整数一或尾数")?;
    let 率方 = 比界::十进(1, 尾, true, 2)?;
    let mut 累方 = 比界::十进(1, "", false, 1)?;
    let mut 余 = &段[段.find("倍律實積：").ok_or("缺实积立成")?..];
    let (mut 短合, mut 长合) = (0, 0);
    for (i, 项) in 表.得.iter().enumerate() {
        if i % 12 == 0 {
            let 题 = format!(
                "{}實積：{}",
                部[i / 12],
                if i == 0 {
                    "（千百十分）"
                } else {
                    "（百十分）"
                }
            );
            余 = 余
                .strip_prefix(&题)
                .ok_or_else(|| format!("实积立成应见「{题}」"))?;
        }
        let 行 = 行号(余);
        余 = 余
            .strip_prefix(律[i % 12])
            .ok_or_else(|| format!("L{行} 实积立成应见{}", 律[i % 12]))?;
        let mut 列 = 余.chars();
        let mut 码 = 0;
        for _ in 0..18 {
            let n = 列
                .next()
                .and_then(数字)
                .ok_or_else(|| format!("L{行} 实积立成须十八位"))?;
            码 = 码 * 10 + n as u128;
        }
        余 = 列.as_str();
        let 刊 = 刊界 {
            下: 码, 上: 码 + 1
        };
        const 每格: u128 = 100_000_000_000_000;
        if 项
            .界
            .is_some_and(|界| 共值(&[界.换(1, &[], &[积位]), 刊.换(1, &[], &[每格])]))
        {
            短合 += 1;
        } else {
            writeln!(
                单,
                "L{行} 实积立成与 L{} 短表有差 {}{}",
                项.行,
                部[i / 12],
                律[i % 12]
            )
            .unwrap();
        }
        let 回方 = 刊.换(2, &[], &[每格, 每格]).乘(&累方);
        if 共值(&[回方, 首方.clone()]) {
            长合 += 1;
        } else {
            writeln!(
                单,
                "L{行} 实积立成与卷一长率直推有差 {}{}",
                部[i / 12],
                律[i % 12]
            )
            .unwrap();
        }
        累方 = 累方.乘(&率方);
    }
    if !余.starts_with(立成末) {
        return Err("实积立成末句或三十六律后余字待核".into());
    }
    writeln!(
        单,
        "实积立成：短表互校 {短合}/36，内径起算用无射长率直推 {长合}/36"
    )
    .unwrap();
    Ok(短合 == 36 && 长合 == 36)
}
pub(crate) struct 幂积表<'a> {
    pub(crate) 面: 管表<'a>,
    pub(crate) 积: 管表<'a>,
    面段: &'a str,
    积段: &'a str,
    立成: &'a str,
    卷首: usize,
    卷末: usize,
    积首: usize,
}
pub(crate) fn 读幂积表<'a>(
    文: &'a str,
    行尾: &[usize],
    单: &mut String,
) -> 结果<幂积表<'a>> {
    let (除字, 除) = 无射兆率(文)?;
    let (首, 卷) = 卷三(文)?;
    let 面首 = 卷.find(面题).ok_or("卷三缺面幂题")? + 面题.len();
    let (面段, 后) = 卷[面首..].split_once(积题).ok_or("卷三缺实积题")?;
    let 面 = 读表(面段, "麵冪", 首 + 面首, 行尾, 单)?;
    let 积首 = 首 + 卷.len() - 后.len();
    let (积段, 立成) = 后.split_once(立成题).ok_or("卷三缺立成题")?;
    let 积 = 按率读表(
        积段,
        "實積",
        积首,
        行尾,
        单,
        刊率 {
            乘字: "十兆乘",
            乘: 十兆,
            除字,
            除,
        },
    )?;
    Ok(幂积表 {
        面,
        积,
        面段,
        积段,
        立成,
        卷首: 首,
        卷末: 首 + 卷.len(),
        积首,
    })
}
pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 行尾) = 连文(正文);
    let mut 单 = String::new();
    let (_, 管) = 读取管表(&文, &行尾, &["通長", "外徑"], &mut 单)?;
    let 影合 = 核影(&管[0], &管[1], &mut 单)?;
    let 幂积表 {
        面,
        积,
        面段,
        积段,
        立成,
        卷首,
        卷末,
        积首,
    } = 读幂积表(&文, &行尾, &mut 单)?;
    let (引, _) = 积段
        .split_once("置黃鍾倍律實積")
        .ok_or("实积表缺黄钟首行")?;
    let 行号 = |位: usize| 行尾.partition_point(|&末| 末 <= 位) + 1;
    let 首积 = 起算(引, 面段, 管[0].得[0], 行号(积首), &mut 单)?;
    let 连合 = 贯通(&积, &首积, &mut 单);
    let 横合 = 横核(&面, &管[0], &积, &mut 单);
    let 格合 = 核立成(
        立成,
        &文[..卷首],
        &积,
        &首积.从径平方,
        |余| 行号(卷末 - 余.len()),
        &mut 单,
    )?;
    Ok((单, 影合 && 积.合 && 首积.相容 && 连合 && 横合 && 格合))
}
#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 立方位圈归属与进千() {
        let 字 = "三千九百二十八分三百七十一厘○○六毫五百九十一絲九百三十忽○";
        assert_eq!(
            读实积(字).unwrap(),
            刊界 {
                下: 3_928_371_006_591_930,
                上: 3_928_371_006_591_931
            }
        );
        for 改 in [
            字.replace("○○六", "○六"),
            字.replace("忽○", "忽"),
            字.replace("三百七十一厘", "○三百七十一厘"),
        ] {
            assert!(读实积(&改).is_err());
        }
        for n in 0..1000 {
            let 圈 =
                "○".repeat(usize::from(n > 0 && n % 10 == 0) + usize::from(n > 0 && n % 100 == 0));
            let 值 = 读实积(&format!("○分○○○厘○○○毫○○○絲{}忽{圈}", 三位字(n))).unwrap();
            assert_eq!((值.下, 值.上), (n as u128, n as u128 + 1));
        }
    }
    #[test]
    fn 书面首差与下一位() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合 && 单.contains("书面值直推首差 倍律大呂"));
        assert!(单.contains("L822 倍律大呂，共同上界取自 L842 倍律應鍾"));
        assert!(单.contains("三十六格可容「○一二三」，再与内径同核可容「三」"));
        let 试 = 原.replace("二寸八分○六毫一線", "二寸八分○六毫一絲");
        for (i, 字) in 数字列.iter().enumerate() {
            let 书 = 试.replace(
                "二九五九六五為實，以黃鍾倍律通長",
                &format!("二九五九六五{字}為實，以黃鍾倍律通長"),
            );
            let (单, 合) = 核书(&书).unwrap();
            assert_eq!(合, i == 3);
            assert_eq!(单.contains("计末位余量贯通"), i <= 3);
        }
    }
    #[test]
    fn 相邻各合而全表有差() {
        let 字 = "二千七百七十七分七百七十七厘七百七十七毫七百七十七絲七百七十七忽";
        let 试 = 原.replace(字, &字.replace("七十七忽", "七十八忽"));
        let (单, 合) = 核书(&试).unwrap();
        assert!(!合 && 单.contains("實積 书值36  接数同字 34/34  刊率递推相容 35/35"));
        assert!(单.contains("实积累计首差"));
    }
    #[test]
    fn 十八位表能检出短表所容的差一() {
        let 试 = 原.replace(
            "黃鍾三九二八三七一○○六五九一九三○六九",
            "黃鍾三九二八三七一○○六五九一九三○六八",
        );
        let (单, 合) = 核书(&试).unwrap();
        assert!(!合 && 单.contains("短表互校 36/36，内径起算用无射长率直推 35/36"));
    }
}
