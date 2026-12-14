use crate::{
    刊数::{律, 算例数, 连文},
    度数::{共值, 刊界, 每分, 比界, 约数, 读度数},
};
use std::fmt::Write;
type 结果<T> = Result<T, String>;
pub(crate) const 表名: [&str; 5] = ["通長", "外周", "外徑", "內徑", "內周"];
const 题名: [&str; 5] = [
    "先求三十六律通常真數",
    "次求三十六律外周真數",
    "次求三十六律外徑真數",
    "次求三十六律內徑真數",
    "次求三十六律內周真數",
];
const 周径尾: &str = "周、徑互相求，即還原法也。";
const 依后: &str = "就置所得為實，依後項乘除之。";
pub(crate) const 部: [&str; 3] = ["倍律", "正律", "半律"];
const 乘率: u128 = 1_000_000_000;
#[derive(Clone, Copy)]
pub(crate) struct 书值<'a> {
    pub(crate) 字: &'a str,
    pub(crate) 行: usize,
    pub(crate) 界: Option<刊界>,
}
impl<'a> 书值<'a> {
    fn 录(字: &'a str, 行: usize, 单: &mut String, 读: fn(&str) -> 结果<刊界>) -> Self {
        let 界 = match 读(字) {
            Ok(界) => Some(界),
            Err(错) => {
                writeln!(单, "L{行} 数词待核「{字}」 {错}").unwrap();
                None
            }
        };
        Self { 字, 行, 界 }
    }
}
pub(crate) struct 管表<'a> {
    pub(crate) 得: Vec<书值<'a>>,
    pub(crate) 置: Vec<书值<'a>>,
    pub(crate) 步比: Vec<Option<u128>>,
    pub(crate) 合: bool,
}
fn 取间<'a>(文: &'a str, 首: &str, 尾: &str) -> 结果<&'a str> {
    let (_, 后) = 文.split_once(首).ok_or_else(|| format!("卷二缺「{首}」"))?;
    let (字, _) = 后.split_once(尾).ok_or_else(|| format!("卷二缺「{尾}」"))?;
    Ok(字)
}
fn 摘<'a>(余: &mut &'a str, 尾: &str) -> 结果<&'a str> {
    let (字, 后) = 余
        .split_once(尾)
        .ok_or_else(|| format!("递推句缺「{尾}」"))?;
    if 字.is_empty() || 字.contains(['，', '。']) {
        return Err(format!("递推字段待核「{字:.48}」"));
    }
    *余 = 后;
    Ok(字)
}
pub(crate) fn 读表<'a>(
    段: &'a str,
    名: &str,
    首位: usize,
    行尾: &[usize],
    单: &mut String,
) -> 结果<管表<'a>> {
    let 除字 = if matches!(名, "通長" | "麵冪") {
        "十億○五千九百四十六萬三千○九十四"
    } else {
        "十億○二千九百三十萬○二千二百三十六"
    };
    let 率 = 刊率 {
        乘字: "十億乘",
        乘: 乘率,
        除字,
        除: 算例数(除字)? as u128,
    };
    按率读表(段, 名, 首位, 行尾, 单, 率)
}

pub(crate) struct 刊率<'a> {
    pub(crate) 乘字: &'a str,
    pub(crate) 乘: u128,
    pub(crate) 除字: &'a str,
    pub(crate) 除: u128,
}
pub(crate) fn 按率读表<'a>(
    段: &'a str,
    名: &str,
    首位: usize,
    行尾: &[usize],
    单: &mut String,
    率: 刊率,
) -> 结果<管表<'a>> {
    let (收, 首, 尾) = match 名 {
        "通長" => ("各有十二，共為三十六律。", "黃鍾倍律通長", "，容黍"),
        "外周" => (依后, "歸得", "為其外周"),
        "外徑" => (周径尾, "徑求周術：置黃鍾倍律外徑", "，"),
        "內徑" => (依后, "除之，得", "，是為內徑"),
        "內周" => (周径尾, "周求徑術：置黃鍾倍律內周", "，"),
        "實積" => (依后, "乘之，得", "，是為實積。"),
        "麵冪" => (
            "大呂倍律以下三十五律，周、徑、麵冪相求法皆仿此。",
            "開平方法除之，得",
            "，是為麵冪",
        ),
        _ => return Err(format!("未收递推表「{名}」")),
    };
    let (引, mut 余) = 段.split_once(收).ok_or_else(|| format!("{名}缺起算段尾"))?;
    let 引数 = 取间(引, 首, 尾)?;

    let 读数 = match 名 {
        "麵冪" => crate::面幂::读面幂,
        "實積" => crate::实积::读实积,
        _ => 读度数,
    };
    let 除字 = 率.除字;
    let 除率 = 率.除;
    let (mut 接合, mut 递合, mut 缺) = (0, 0, 0);
    let 行号 = |余: &str| 行尾.partition_point(|&末| 末 <= 首位 + 段.len() - 余.len()) + 1;
    let mut 表 = 管表 {
        得: Vec::with_capacity(36),
        置: Vec::with_capacity(36),
        步比: Vec::with_capacity(35),
        合: false,
    };
    for i in 0..35 {
        let 行 = 行号(余);
        let 起 = format!("{}{}{名}", 律[i % 12], 部[i / 12]);
        余 = 余
            .strip_prefix(&format!("置{起}"))
            .ok_or_else(|| format!("L{行} {名}第{}步应有「置{起}」", i + 1))?;
        let mut 读 = || -> 结果<_> {
            let 置行 = 行号(余);
            let 置字 = 摘(&mut 余, "為實，以")?;
            let 乘 = 摘(&mut 余, "之，以")?;
            let 除 = 摘(&mut 余, "除之，得")?;
            let 得行 = 行号(余);
            let 得字 = 摘(&mut 余, "，為")?;
            let 得名 = 摘(&mut 余, "。")?;
            if 得名 != 律[(i + 1) % 12] {
                return Err(format!("所得律名应为{}", 律[(i + 1) % 12]));
            }
            Ok((置字, 置行, 得字, 得行, 乘, 除))
        };
        let (置字, 置行, 得字, 得行, 乘, 除) = 读().map_err(|错| format!("L{行} {名}{错}"))?;
        let 置 = 书值::录(置字, 置行, 单, 读数);
        let 得 = 书值::录(得字, 得行, 单, 读数);
        if let Some(前) = 表.得.last() {
            if 前.字 == 置.字 {
                接合 += 1;
            } else {
                writeln!(
                    单,
                    "L{}→L{} 接数异文 {}{}{名}「{}」/「{}」",
                    前.行,
                    置.行,
                    部[i / 12],
                    律[i % 12],
                    前.字,
                    置.字
                )
                .unwrap();
            }
        } else {
            表.得.push(置);
        }
        表.得.push(得);
        表.置.push(置);
        if 乘 != 率.乘字 {
            writeln!(单, "L{行} 乘句待核「以{乘}之」").unwrap();
        }
        if 除 != 除字 {
            writeln!(单, "L{行} 除数待核「{除}」").unwrap();
        }
        let 比 = (乘 == 率.乘字 && 除 == 除字).then_some(除率);
        表.步比.push(比);
        if let (Some(甲), Some(乙), Some(除)) = (置.界, 得.界, 比) {
            if 共值(&[甲.换(1, &[率.乘], &[除]), 乙.换(1, &[], &[])]) {
                递合 += 1;
            } else {
                writeln!(单, "L{行} 递推有差 {起}「{}」→「{}」", 置.字, 得.字).unwrap();
            }
        } else {
            缺 += 1;
        }
    }
    if !余.is_empty() {
        return Err(format!("L{} {名}三十五步之后仍有余句", 行号(余)));
    }
    表.置.push(表.得[35]);
    let 本首 = 表.得[0];
    let 首合 = 本首.字 == 引数;
    if !首合 {
        writeln!(
            单,
            "L{} 黄钟{名}表首「{}」与引术「{引数}」有差",
            本首.行, 本首.字
        )
        .unwrap();
    }
    writeln!(
        单,
        "{名} 书值36  接数同字 {接合}/34  刊率递推相容 {递合}/35  有差 {}  待核 {缺}",
        35 - 递合 - 缺
    )
    .unwrap();
    表.合 = 首合 && 接合 == 34 && 递合 == 35;
    Ok(表)
}
fn 判(合: bool) -> &'static str {
    if 合 {
        "合"
    } else {
        "有差"
    }
}
pub(crate) fn 核影(通长: &管表, 外径: &管表, 单: &mut String) -> 结果<bool> {
    let mut 全合 = true;
    for (表, 名, i, 页, 影字) in [
        (通长, "通長", 34, "第40页", "二十八分○六毫一絲五忽五微一纖"),
        (外径, "外徑", 28, "第47、48页", "三分一釐四毫九絲八忽○二纖"),
    ] {
        let 影 = 读度数(&影字.replace('釐', "厘"))?;

        write!(
            单,
            "哈佛第四册{页} {}{}{}「{影字}」：",
            部[i / 12],
            律[i % 12],
            名
        )
        .unwrap();
        for (项, 侧) in [(表.得[i], "得数"), (表.置[i], "置数")] {
            let (界, 读法) = match 项.界 {
                Some(界) => (Some(界), "原读"),
                None => {
                    match 项
                        .字
                        .contains('線')
                        .then(|| 读度数(&项.字.replacen('線', "絲", 1)).ok())
                        .flatten()
                    {
                        Some(界) => (Some(界), "试線作絲"),
                        None => (None, "缺读"),
                    }
                }
            };
            全合 &= 界 == Some(影);
            write!(
                单,
                " L{}{侧}{读法}{}",
                项.行,
                if 界 == Some(影) { "同数" } else { "未合" }
            )
            .unwrap();
        }
        if let (Some(前), Some(后), Some(入), Some(出)) =
            (表.置[i - 1].界, 表.得[i + 1].界, 表.步比[i - 1], 表.步比[i])
        {
            let 三界 = [
                前.换(1, &[乘率], &[入]),
                影.换(1, &[], &[]),
                后.换(1, &[出], &[乘率]),
            ];
            let 同 = 共值(&三界);
            writeln!(
                单,
                "；前置顺推{}，后得逆推{}，影数与两步{}共值。",
                判(共值(&三界[..2])),
                判(共值(&三界[1..])),
                if 同 { "有" } else { "无" }
            )
            .unwrap();
            全合 &= 同;
        } else {
            writeln!(单, "；邻步缺数或刊率待核。").unwrap();
            全合 = false;
        }
    }
    Ok(全合)
}
pub(crate) struct 方比 {
    九: u128,
    四十: u128,
    乘: u128,
    除: u128,
}
impl 方比 {
    // 周径各栏的平方乘此比即为内径平方；反用同一对因子可由径起算各栏。
    fn 因子(&self, 序: usize) -> (Vec<u128>, Vec<u128>) {
        let Self {
            九, 四十, 乘, 除
        } = *self;
        match 序 {
            0 => (vec![九, 九], vec![四十, 四十]),
            1 => (vec![九, 九, 除, 除], vec![四十, 四十, 2, 乘, 乘]),
            2 => (vec![], vec![]),
            3 => (vec![2, 乘, 乘], vec![除, 除]),
            _ => unreachable!(),
        }
    }
    pub(crate) fn 同位(&self, 序: usize, 界: 刊界) -> 比界 {
        let (子, 母) = self.因子(序);
        界.换(2, &子, &母)
    }
    pub(crate) fn 由径(&self, 序: usize, 径: 刊界) -> 比界 {
        let (mut 母, 子) = self.因子(序);
        母.extend([每分; 2]);
        径.换(2, &子, &母)
    }
}
pub(crate) fn 起法(卷: &str, 表: &[管表], 单: &mut String) -> 结果<(方比, bool)> {
    let 数 = |字: &str| 算例数(字).map(|n| n as u128);
    let 九 = 数(取间(卷, "置黃鍾倍律", "而一，以為外周")?)?;
    let 四十 = 数(取间(卷, "又置倍律", "而一，以為內徑")?)?;
    let 互 = 取间(
        卷,
        "周求徑者，置周全數，",
        "除之，所得自乘，倍之為實，開平方法除之，得徑。",
    )?;
    let (乘, 除) = 互.split_once("因，").ok_or("卷二周求径缺因数")?;
    let (乘, 除) = (数(乘)?, 数(除)?);
    let mut 合 = true;
    for (序, 名, 应除, 归, 尾) in [
        (1, "外周", 九, "歸得", "為其外周"),
        (3, "内径", 四十, "除之，得", "，是為內徑"),
    ] {
        let 段 = 取间(卷, 题名[序], 依后)?;
        let 起 = 读度数(取间(段, "先置黃鍾倍律通長", "為實，")?)?;
        let 法 = 数(取间(段, "為實，", 归)?)?;
        let 得 = 读度数(取间(段, 归, 尾)?)?;
        let 本合 = 表[0].得[0].界 == Some(起)
            && 法 == 应除
            && 表[序].得[0].界 == Some(得)
            && 共值(&[起.换(1, &[], &[法]), 得.换(1, &[], &[])]);
        writeln!(
            单,
            "倍黄钟{名}起数：{} 分除以 {法}，得 {} 分，对书{}",
            约数(起.下, 每分),
            约数(起.下, 每分 * 法),
            判(本合)
        )
        .unwrap();
        合 &= 本合;
    }
    let 法合 = 乘 == 九 && 除 == 四十;
    writeln!(单, "周求径的乘除与通长起法{}", 判(法合)).unwrap();
    Ok((
        方比 {
            九, 四十, 乘, 除
        },
        合 && 法合,
    ))
}

// 附算每个得数允许的起点。逆推时使用该行之前所有已读刊率，途中不重新置数。
fn 共用起点(名: &str, 表: &管表, 单: &mut String) {
    let mut 界 = Vec::new();
    let mut 历除 = Vec::new();
    let mut 历乘 = Vec::new();
    let mut 首差 = None;
    for (i, 数) in 表.得.iter().enumerate() {
        if i > 0 {
            let Some(除) = 表.步比[i - 1] else {
                break;
            };
            历除.push(除);
            历乘.push(乘率);
        }
        if let Some(区) = 数.界 {
            界.push(区.换(1, &历除, &历乘));
            if 首差.is_none() && !共值(&界) {
                首差 = Some((i, 数.行));
            }
        }
    }
    write!(单, "附算 {名}以同一起数连推，可反推的书值 {}/36", 界.len()).unwrap();
    if let Some((i, 行)) = 首差 {
        writeln!(单, "，至 L{行} {}{} 首次无共同起数", 部[i / 12], 律[i % 12]).unwrap();
    } else if 界.len() == 36 {
        writeln!(单, "，全表有共同起数").unwrap();
    } else {
        writeln!(单, "，全表待核").unwrap();
    }
}

pub(crate) fn 读取管表<'a>(
    文: &'a str,
    行尾: &[usize],
    所需: &[&str],
    单: &mut String,
) -> 结果<(&'a str, Vec<管表<'a>>)> {
    let 首 = 文.find("## 律吕精义·内篇卷二").ok_or("缺内篇卷二")?;
    let (卷, _) = 文[首..]
        .split_once("## 律吕精义·内篇卷三")
        .ok_or("卷二缺卷尾")?;
    let mut 位 = 0;
    let mut 界 = Vec::new();
    for 题 in 题名 {
        位 += 卷[位..]
            .find(题)
            .ok_or_else(|| format!("卷二缺表题「{题}」"))?;
        界.push(位);
        位 += 题.len();
    }
    界.push(卷.len());

    let mut 表 = Vec::new();
    for (序, 两端) in 界.windows(2).enumerate() {
        if !所需.contains(&表名[序]) {
            continue;
        }
        let 起 = 两端[0] + 题名[序].len();
        表.push(读表(&卷[起..两端[1]], 表名[序], 首 + 起, 行尾, 单)?);
    }
    Ok((卷, 表))
}
pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 行尾) = 连文(正文);
    let mut 单 = String::new();
    let (卷, 表) = 读取管表(&文, &行尾, &表名, &mut 单)?;
    let mut 合 = 核影(&表[0], &表[2], &mut 单)? && 表.iter().all(|表| 表.合);
    let (比, 起合) = 起法(卷, &表, &mut 单)?;
    合 &= 起合;
    for (所得, 侧) in [(true, "得数"), (false, "置数")] {
        let (mut 同, mut 缺) = (0, 0);
        for i in 0..36 {
            let 各: Vec<_> = 表[1..]
                .iter()
                .map(|表| if 所得 { 表.得[i] } else { 表.置[i] })
                .collect();
            let 各界: Option<Vec<_>> = 各
                .iter()
                .enumerate()
                .map(|(序, 项)| 项.界.map(|界| 比.同位(序, 界)))
                .collect();
            match 各界 {
                Some(界) if 共值(&界) => {
                    同 += 1;
                    continue;
                }
                None => 缺 += 1,
                _ => {}
            }
            write!(单, "{侧}{}{}四表待核", 部[i / 12], 律[i % 12]).unwrap();
            for 项 in 各 {
                write!(单, " L{} {}", 项.行, 项.字).unwrap();
            }
            单.push('\n');
        }
        writeln!(
            单,
            "{侧}四表同位共解 {同}/36  有差 {}  缺读 {缺}",
            36 - 同 - 缺
        )
        .unwrap();
        合 &= 同 == 36;
    }
    for (名, 表) in 表名.iter().zip(&表) {
        共用起点(名, 表, &mut 单);
    }
    Ok((单, 合))
}
#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    const 改: [(&str, &str); 4] = [
        (
            "二寸八分○六毫一線五忽五微一纖",
            "二寸八分○六毫一絲五忽五微一纖",
        ),
        ("三分一厘四毫九線八忽○二纖", "三分一厘四毫九絲八忽○二纖"),
        ("置蕤賓正律內周九分二厘", "置蕤賓正律內周九分三厘"),
        (
            "以十億承之，以十億○二千九百三十萬○二千二百三十六",
            "以十億乘之，以十億○二千九百三十萬○二千二百三十六",
        ),
    ];
    #[test]
    fn 五表原刊分层核算() {
        let (单, 合) = 核书(原).unwrap();
        assert!(
            !合 && 单.contains("得数四表同位共解 36/36") && 单.contains("置数四表同位共解 34/36")
        );
        assert_eq!(单.matches("影数与两步有共值").count(), 2);
        assert!(单.contains("外周 书值36  接数同字 34/34  刊率递推相容 35/35"));
        assert!(单.contains("至 L462 正律太蔟 首次无共同起数"));
    }
    #[test]
    fn 四处底稿试读独立() {
        for 遮 in 0..16 {
            let mut 书 = 原.to_owned();
            for (i, (前, 后)) in 改.iter().enumerate() {
                if 遮 & (1 << i) != 0 {
                    书 = 书.replacen(前, 后, 1);
                }
            }
            let (单, 合) = 核书(&书).unwrap();
            assert_eq!(合, 遮 == 15);
            assert_eq!(单.contains("L428 数词待核"), 遮 & 1 == 0);
            assert_eq!(单.contains("L568 数词待核"), 遮 & 2 == 0);
            assert_eq!(单.contains("L698 递推有差"), 遮 & 4 == 0);
            assert_eq!(单.contains("L716 乘句待核"), 遮 & 8 == 0);
        }
    }
    #[test]
    fn 跨行接读与真实行号() {
        let (单, _) =
            核书(&原.replacen("得二寸八分○六毫一線", "得\r\n二寸八分○六毫一線", 1)).unwrap();
        assert!(单.contains("L429 数词待核") && 单.contains("L429→L431 接数异文"));
        assert!(核书(&原.replacen("置大呂倍律外徑", "置大呂正律外徑", 1)).is_err());
    }
}
