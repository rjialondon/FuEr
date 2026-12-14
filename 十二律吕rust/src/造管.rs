use crate::{
    刊数::{律, 数字, 连文},
    密率::正率,
    度数::{刊界, 每分, 读度数},
    生钟分::{卷段, 结果},
    起度::比,
};
use std::fmt::Write;
#[path = "六尺影表.rs"]
mod 影录;
pub(crate) const 六尺: [(&str, &str, i128, i128); 6] = [
    ("纵黍八寸一分", "用縱黍尺", 10, 8100),
    ("纵黍九寸", "用縱黍尺", 9, 6561),
    ("斜黍九寸", "用斜黍尺", 10, 9000),
    ("夏尺", "用夏尺造", 10, 10000),
    ("商尺", "用商尺造", 10, 8000),
    ("周尺", "用周尺造", 10, 12500),
];
pub(crate) const 栏名: [&str; 3] = ["通长", "外径", "内径"];
// 版面跨题续栏。每行先归首栏指定项数，剩余项归续栏。
const 径排: [(usize, usize, Option<usize>); 24] = [
    (0, 12, None),
    (1, 12, None),
    (2, 4, None),
    (4, 3, None),
    (3, 4, None),
    (5, 3, Some(4)),
    (6, 4, Some(5)),
    (7, 4, None),
    (8, 10, None),
    (9, 10, Some(8)),
    (10, 4, None),
    (12, 5, Some(9)),
    (11, 4, None),
    (13, 5, Some(12)),
    (14, 4, Some(13)),
    (15, 4, None),
    (16, 12, None),
    (17, 12, None),
    (18, 4, None),
    (20, 7, None),
    (19, 4, None),
    (21, 7, Some(20)),
    (22, 4, Some(21)),
    (23, 4, None),
];
#[derive(Clone, Copy, Default)]
pub(crate) struct 尺录<'a> {
    pub(crate) 行: usize,
    字: &'a str,
    pub(crate) 毫: Option<i128>,
}
#[derive(Clone, Copy)]
pub(crate) struct 尺数<'a> {
    行: usize,
    字: &'a str,
    位: [i128; 5],
}
fn 折毫(整: i128, 三位: &[i128], 基: i128, 行: usize) -> 结果<i128> {
    let mut 数 = 整;
    for &码 in 三位 {
        if 码 >= 基 {
            return Err(format!("L{行} 尺寸数位超出本尺进制"));
        }
        数 = 数 * 基 + 码;
    }
    Ok(数)
}
impl<'a> 尺数<'a> {
    pub(crate) fn 折(self, 基: i128) -> 结果<尺录<'a>> {
        let 毫 = 折毫(self.位[0] * 10 + self.位[1], &self.位[2..], 基, self.行)?;
        Ok(尺录 {
            行: self.行,
            字: self.字,
            毫: (!self.字.contains('嫠')).then_some(毫),
        })
    }
}
pub(crate) fn 摘尺寸<'a>(段: &mut 卷段<'a>, 是径: bool) -> 结果<尺数<'a>> {
    let 原 = 段.余;
    let 首 = if 是径 {
        2
    } else {
        usize::from(原.chars().nth(1) != Some('尺'))
    };
    let mut 位 = [0; 5];
    let 行 = 段.行();
    for (i, 字) in "尺寸分厘毫".chars().enumerate().skip(首) {
        let mut 列 = 段.余.chars();
        let Some(数) = 列.next().and_then(数字) else {
            if i == 首 {
                return Err(format!("L{行} 尺寸缺起数"));
            }
            break;
        };
        let 数后 = 列.as_str();
        let 单位 = 列.next();
        if 单位 == Some(字) || (i == 3 && matches!(单位, Some('釐' | '嫠'))) {
            段.余 = 列.as_str();
        } else if i > 首 && 单位 == Some('分') {
            break;
        } else if i > 首 && 数 == 0 {
            段.余 = 数后;
        } else {
            return Err(format!("L{} 尺寸单位待核", 段.行()));
        }
        位[i] = 数;
    }
    Ok(尺数 {
        行,
        字: &原[..原.len() - 段.余.len()],
        位,
    })
}

pub(crate) type 六表<'a> = [[[尺录<'a>; 3]; 16]; 6];
pub(crate) fn 读六尺(mut 段: 卷段<'_>) -> 结果<六表<'_>> {
    段.寻("△正律")?;
    段 = 段.截至("黃鍾長九寸【或依《後漢志》")?;
    let mut 实录 = [[[尺录::default(); 3]; 16]; 6];
    let mut 径段: Vec<(usize, bool, Vec<尺数>)> = Vec::new();
    let (mut 组数, mut 项数) = (0usize, 0);
    let 应有 = |组数: usize| if 组数 % 2 == 1 { 12 } else { 4 };
    while !段.余.is_empty() {
        if 段.余.starts_with("△正律") || 段.余.starts_with("△半律") {
            if 组数 == 12 || (组数 > 0 && 项数 != 应有(组数)) {
                return Err("造管尺数或通长律数待核".into());
            }
            段.须(if 组数 % 2 == 0 {
                "△正律"
            } else {
                "△半律"
            })?;
            组数 += 1;
            项数 = 0;
        } else if 段.余.starts_with('△') {
            段.须("△")?;
            let 内 = 段.余.starts_with("內徑");
            径段.push((段.行(), 内, Vec::new()));
            段.须(if 内 { "內徑" } else { "外徑" })?;
        } else if 段.余.chars().next().and_then(数字).is_some() {
            径段
                .last_mut()
                .ok_or("无表头径数")?
                .2
                .push(摘尺寸(&mut 段, true)?);
        } else {
            if 组数 == 0 || 项数 >= 应有(组数) {
                return Err("造管律名或栏界待核".into());
            }
            let 组 = 组数 - 1;
            let 尺 = 组 / 2;
            段.须(&format!("{}長", 律[项数]))?;
            实录[尺][组 % 2 * 12 + 项数][0] = 摘尺寸(&mut 段, false)?.折(六尺[尺].2)?;
            if 组 % 2 == 0 && 项数 == 0 {
                段.须(&format!("【{}，依新法算。】", 六尺[尺].1))?;
            }
            项数 += 1;
        }
    }
    if 组数 != 12 || 项数 != 应有(组数) || 径段.len() != 径排.len() {
        return Err("造管六尺或内外径题数待核".into());
    }
    let mut 各栏: [Vec<尺数>; 24] = std::array::from_fn(|_| Vec::new());
    for ((行, 内, 项), (首, 数量, 续)) in 径段.into_iter().zip(径排) {
        if 内 != (首 % 2 == 1) || 项.len() < 数量 || (续.is_none() && 项.len() != 数量) {
            return Err(format!("L{行} 造管径题或分栏项数待核"));
        }
        各栏[首].extend_from_slice(&项[..数量]);
        if let Some(次) = 续 {
            各栏[次].extend_from_slice(&项[数量..]);
        }
    }
    for (j, 栏) in 各栏.into_iter().enumerate() {
        let 半 = j % 4 >= 2;
        if 栏.len() != if 半 { 4 } else { 12 } {
            return Err("造管径栏缺项或重项".into());
        }
        for (i, 项) in 栏.into_iter().enumerate() {
            实录[j / 4][usize::from(半) * 12 + i][1 + j % 2] = 项.折(六尺[j / 4].2)?;
        }
    }
    Ok(实录)
}
fn 核六尺(表: &六表, 正率: [i128; 12], 单: &mut String) -> 结果<bool> {
    let (mut 影录合, mut 影算合, mut 率合, mut 缺数, mut 缺长) = (0, 0, 0, 0, 0);
    let mut 书合 = [0; 3];
    for (尺, (尺名, _, 基, 首毫)) in 六尺.into_iter().enumerate() {
        let 方 = 首毫 as u128 * 首毫 as u128;
        let 首方 = [1, 400, 800].map(|母| 刊界 { 下: 方, 上: 方 }.换(1, &[], &[母]));
        for (位, 三栏) in 表[尺].iter().enumerate() {
            let 律名 = 律[位 % 12];
            let 类 = if 位 >= 12 { "半律" } else { "正律" };
            for (栏, 项) in 三栏.iter().enumerate() {
                let 算 = 首方[栏].立成整码(if 栏 == 0 { 2 * 位 } else { 位 }, 1)? as i128;
                let 码 = 影录::影表[尺][位][栏];
                let 影 = 折毫(
                    码 / 1000,
                    &[码 / 100 % 10, 码 / 10 % 10, 码 % 10],
                    基,
                    项.行,
                )?;
                影录合 += usize::from(项.毫 == Some(影));
                影算合 += usize::from(影 == 算);
                缺数 += usize::from(项.毫.is_none());
                书合[栏] += usize::from(项.毫 == Some(算));
                if 栏 == 0 {
                    缺长 += usize::from(项.毫.is_none());
                    let 率毫 = 正率[位 % 12] * 首毫 / (正率[0] * if 位 >= 12 { 2 } else { 1 });
                    if 率毫 == 影 {
                        率合 += 1;
                    } else {
                        writeln!(
                            单,
                            "{尺名}{类}{律名} 影长 {影} 毫，卷一正率折尺 {率毫} 毫。"
                        )
                        .unwrap();
                    }
                }
                if 项.毫 != Some(算) || 影 != 算 {
                    let 页 = 106 + (尺 * 16 + 位 + 12) / 24;
                    let 称 = 栏名[栏];
                    let 读数 = 项
                        .毫
                        .map_or_else(|| "缺读".into(), |码| format!(" L{} 读 {码} 毫", 项.行));
                    writeln!(
                        单,
                        "PDF {页} {尺名}{类}{律名}{称}，影读 {影} 毫，独算 {算} 毫，底稿{读数}。"
                    )
                    .unwrap();
                    if 项.毫.is_none() {
                        writeln!(
                            单,
                            "L{} {尺名}{律名} {称}缺读「{}」，独算 {算} 毫",
                            项.行, 项.字
                        )
                        .unwrap();
                    }
                }
            }
        }
    }
    writeln!(
        单,
        "卷五六尺影页：底稿对影 {影录合}/288，缺读 {缺数}，影数对独算 {影算合}/288。"
    )
    .unwrap();
    writeln!(单, "卷一正率折六尺对影页通长 {率合}/96。").unwrap();
    writeln!(
        单,
        "卷五六尺：通长 {}/96，缺读 {缺长}；内外径 {}/192",
        书合[0],
        书合[1] + 书合[2]
    )
    .unwrap();
    Ok(影录合 == 288 && 影算合 == 288 && 率合 == 96 && 书合.iter().sum::<usize>() == 288)
}

#[derive(Clone, Copy)]
struct 尺界 {
    下: 比,
    上: 比,
    下尺: usize,
    上尺: usize,
}
fn 小于(甲: 比, 乙: 比) -> bool {
    甲.0 * 乙.1 < 乙.0 * 甲.1
}
impl 尺界 {
    fn 相交(mut self, 乙: Self) -> Self {
        if 小于(self.下, 乙.下) {
            self.下 = 乙.下;
            self.下尺 = 乙.下尺;
        }
        if 小于(乙.上, self.上) {
            self.上 = 乙.上;
            self.上尺 = 乙.上尺;
        }
        self
    }
    fn 折(self, 首毫: i128) -> (比, 比, i128, i128) {
        let 下 = self.下.倍(首毫);
        let 上 = self.上.倍(首毫);
        (下, 上, 下.0 / 下.1, (上.0 - 1) / 上.1)
    }
}
fn 核同管(表: &六表, 单: &mut String) -> bool {
    let (mut 齐合, mut 缺合, mut 相离, mut 不足, mut 唯一, mut 可推) = (0, 0, 0, 0, 0, 0);
    let mut 附算 = String::new();
    for 位 in 0..16 {
        for (栏, 名) in 栏名.iter().enumerate() {
            let 称 = format!(
                "{}{}{名}",
                if 位 >= 12 { "半律" } else { "正律" },
                律[位 % 12]
            );
            let 各界: Vec<_> = 六尺
                .iter()
                .enumerate()
                .filter_map(|(尺, (_, _, _, 首毫))| {
                    let 码 = 表[尺][位][栏].毫?;
                    Some(尺界 {
                        下: 比::新(码, *首毫),
                        上: 比::新(码 + 1, *首毫),
                        下尺: 尺,
                        上尺: 尺,
                    })
                })
                .collect();
            if 各界.len() < 2 {
                不足 += 1;
                continue;
            }
            let 共 = 各界.iter().copied().reduce(尺界::相交).unwrap();
            let 据 = |尺: usize| format!("L{} {}", 表[尺][位][栏].行, 六尺[尺].0);
            if !小于(共.下, 共.上) {
                相离 += 1;
                writeln!(
                    单,
                    "换尺 {称} 无共同值：{}下界 {}，{}开上界 {}（以黄钟长为一）",
                    据(共.下尺),
                    共.下,
                    据(共.上尺),
                    共.上
                )
                .unwrap();
            } else if 各界.len() == 6 {
                齐合 += 1;
            } else {
                缺合 += 1;
            }
            for (i, (尺名, _, _, 首毫)) in 六尺.into_iter().enumerate() {
                let 余界: Vec<_> = 各界.iter().copied().filter(|界| 界.下尺 != i).collect();
                if 余界.len() != 5 {
                    continue;
                }
                let 共 = 余界.iter().copied().reduce(尺界::相交).unwrap();
                if !小于(共.下, 共.上) {
                    continue;
                }
                let (下, 上, 首, 末) = 共.折(首毫);
                let 刊 = 表[i][位][栏].毫;
                if let Some(码) = 刊 {
                    可推 += 1;
                    唯一 += usize::from(首 == 码 && 末 == 码);
                    if (首..=末).contains(&码) {
                        continue;
                    }
                }
                let 断 = if 刊.is_none() {
                    "缺读"
                } else {
                    "书值相离"
                };
                let 范围 = if 首 == 末 {
                    format!("唯一可能刊数 {首}")
                } else {
                    format!("可能刊数 {首} 至 {末}")
                };
                writeln!(单,"据其余五尺，{尺名}{称} {断}，折入本尺 [{下}, {上}) 毫（下界据 {}，上界据 {}），{范围} 毫",据(共.下尺),据(共.上尺)).unwrap();
                if 刊.is_none() && 首 == 末 {
                    // 一维区间的交集由下界最大者和上界最小者决定，至多需要两尺。
                    let 单尺: Vec<_> = 余界
                        .iter()
                        .filter(|界| {
                            let (_, _, a, b) = 界.折(首毫);
                            a == 首 && b == 末
                        })
                        .map(|界| 六尺[界.下尺].0)
                        .collect();
                    let 最少 = if 单尺.is_empty() {
                        format!("须合用两尺，如{}与{}", 六尺[共.下尺].0, 六尺[共.上尺].0)
                    } else {
                        format!("单尺即足：{}", 单尺.join("、"))
                    };
                    writeln!(附算, "附算 {尺名}{称}，锁定 {首} 毫所需旁证，{最少}").unwrap();
                }
            }
        }
    }
    writeln!(单,"六尺同管 48 栏：六尺齐合 {齐合}，缺尺而余值相容 {缺合}，相离 {相离}，不足两尺 {不足}；其余五尺唯一推出原刊数 {唯一}/{可推} 次").unwrap();
    单.push_str(&附算);
    齐合 == 48
}
pub(crate) fn 度分(词: &str) -> 结果<比> {
    Ok(比::新(读度数(词)?.下 as i128, 每分 as i128))
}
pub(crate) fn 核治竹(mut 段: 卷段, 单: &mut String) -> 结果<bool> {
    段.寻("金門山亦名律管山")?;
    段 = 段.截至("名為合式也。")?;
    let 行 = 段.行();
    let 工序 = [
        "惟用小竹長節者",
        "新采濕竹，待極乾乃造",
        "外用方錯，內用圓錯",
        "先小後大，漸次更換",
        "造成，以尺量之",
    ]
    .iter()
    .all(|句| 段.余.contains(句));
    段.至("假如黃鍾外徑")?;
    let 外 = 度分(段.至("，內徑")?)?;
    let 内 = 度分(段.至("，竹之厚者外徑")?)?;
    let 有外 = 度分(段.至("強，內徑")?)?;
    let 有内 = 度分(段.至("弱，則內外皆有餘，斯可以修治也")?)?;
    段.至("若外徑在")?;
    let 缺外 = 度分(段.至("以下，而內徑在")?)?;
    let 缺内 = 度分(段.至("以上，則內外皆不足，斯不可修治也")?)?;
    段.至("黃鍾倍律錯頭，圓徑")?;
    let 倍 = 度分(段.至("；黃鍾半律錯頭，圓徑")?)?;
    let 半 = 度分(段.至("。")?)?;
    段.至("錯有")?;
    let 等 = 段.数("等，")?;
    let 合 = 外 == 5.into()
        && 有外 == 外
        && 缺外 == 外
        && 内 == 比::新(7, 2)
        && 有内 == 内
        && 缺内 == 内
        && 倍 == 5.into()
        && 倍 == 半.倍(2)
        && 等 == 36
        && 工序;
    writeln!(
        单,
        "治竹黄钟外、内径（分） {外}、{内}；倍、半律锉头 {倍}、{半}；锉 {等} 等"
    )
    .unwrap();
    writeln!(
        单,
        "L{行} 择竹、干制、修治与量尺的纸面条件{}",
        if 合 { "合" } else { "有差" }
    )
    .unwrap();
    Ok(合)
}
pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 行尾) = 连文(正文);
    let 卷 = 卷段::新(&文, &行尾, "## 律吕精义·内篇卷五", "## 律吕精义·内篇卷六")?;
    let 表 = 读六尺(卷)?;
    let mut 单 = String::new();
    let 治 = 核治竹(卷, &mut 单)?;
    let 六 = 核六尺(&表, 正率(&文)?, &mut 单)?;
    let 同 = 核同管(&表, &mut 单);
    Ok((单, 治 && 六 && 同))
}

pub(crate) fn 首径毫(mut 段: 卷段) -> 结果<i128> {
    摘尺寸(&mut 段, true)?
        .折(10)?
        .毫
        .ok_or_else(|| "黄钟正律内径缺读".into())
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 缺一格仍可由两把尺分别锁定() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合 && 单.contains("单尺即足：夏尺、周尺") && 单.contains("影数对独算 288/288"));
        let 试 = 原.replace("五寸六分六嫠九毫", "五寸六分六釐九毫");
        let (单, 合) = 核书(&试).unwrap();
        assert!(合 && 单.contains("六尺齐合 48") && !单.contains("单尺即足"));
    }
    #[test]
    fn 半开区间贴边仍不相交() {
        let (单, 合) = 核书(&原.replacen("一尺【用夏尺", "九寸九分九厘九毫【用夏尺", 1)).unwrap();
        assert!(!合 && 单.contains("夏尺开上界 1（以黄钟长为一）"));
    }
    #[test]
    fn 九进越界与页栏缺项拒读() {
        assert!(折毫(9, &[0, 0, 9], 9, 1).is_err());
        assert_eq!(折毫(9, &[0, 0, 0], 9, 1).unwrap(), 6561);
        let 试 = 原.replacen(
            "三分三厘三毫三分二厘四毫三分○六毫",
            "三分三厘三毫三分二厘四毫",
            1,
        );
        assert!(核书(&试).is_err());
    }
}
