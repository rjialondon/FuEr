use crate::{
    三调::判,
    六十调::{外八, 格, 题},
    刊数::{律, 连文},
    南风影录::{
        循环全谱, 循环底注, 循环影题, 组题, 谱栏, 贯珠全谱, 贯珠影题
    },
    旋宫::{片, 距},
    生钟分::{卷段, 结果},
};
use std::fmt::Write;

const 歌词: &str = "南風之薰兮可以解吾民之慍兮南風之時兮可以阜吾民之財兮";
type 曲 = [usize; 26];
type 谱 = [[曲; 5]; 12];
type 变 = (usize, usize);
struct 五注 {
    起毕: usize,
    变: [变; 5],
}
fn 读全谱(格: 格, 影题: &[组题; 12], 影: &[[谱栏; 5]; 12]) -> 结果<谱> {
    let mut 谱 = [[[0; 26]; 5]; 12];
    for (i, &(页, 组, 列)) in 影题.iter().enumerate() {
        if !列.split_whitespace().eq(影[i].iter().map(|栏| 栏.0)) {
            return Err(format!("PDF {页} {组} 组谱题有差"));
        }
        for (j, &(名, 上, 下)) in 影[i].iter().enumerate() {
            格.解题(名)
                .map_err(|_| format!("PDF {页} {名} 南风调题待核"))?;
            if [上, 下].iter().any(|句| 句.chars().count() != 13) {
                return Err(format!("PDF {页} {名} 南风半句须为十三谱字"));
            }
            for (位, 字) in 谱[i][j].iter_mut().zip(上.chars().chain(下.chars())) {
                *位 = 律
                    .iter()
                    .position(|律名| 律名.starts_with(字))
                    .ok_or_else(|| format!("PDF {页} {名} 南风缺律字：{字}"))?;
            }
        }
    }
    Ok(谱)
}
fn 律位(名: &str) -> 结果<usize> {
    律.iter()
        .position(|&字| 字 == 名)
        .ok_or_else(|| format!("南风底注律名待核：{名}"))
}
fn 注列(组注: &[(&str, &str); 12]) -> 结果<Vec<五注>> {
    let mut 全 = Vec::new();
    for &(名, 列) in 组注 {
        let 起毕 = 律位(名)?;
        let mut 各 = [(0, 0); 5];
        let mut 句 = 列.split_whitespace();
        for (次, 变) in 各.iter_mut().enumerate() {
            let 字 = 句.next().ok_or("南风底注须五变")?;
            let 首 = ["一變", "二變", "三變", "四變", "五變"][次];
            let (旧, 新) = 字
                .strip_prefix(首)
                .and_then(|字| 字.split_once("而為"))
                .ok_or_else(|| format!("{名}组第{}变 南风变律次序或律名待核", 次 + 1))?;
            *变 = (律位(旧)?, 律位(新)?);
        }
        if 句.next().is_some() {
            return Err("南风底注超出五变".into());
        }
        全.push(五注 { 起毕, 变: 各 });
    }
    Ok(全)
}
fn 逐字(算: &曲, 载: &曲, 题: &str, 单: &mut String) -> usize {
    let mut 合 = 0;
    for (j, ((&音, &录), 字)) in 算.iter().zip(载).zip(歌词.chars()).enumerate() {
        if 音 == 录 {
            合 += 1
        } else {
            writeln!(
                单,
                "{题} 第{}字「{字}」推 {}，影谱 {}。",
                j + 1,
                律[音],
                律[录]
            )
            .unwrap()
        }
    }
    合
}
fn 核贯珠(贯: &谱, 环: &谱, 单: &mut String) -> 结果<(usize, bool)> {
    let (mut 全合, mut 同合, mut 首合, mut 题合) = (0, 0, 0, true);
    for (均, 组) in 贯.iter().enumerate() {
        for (次, 载) in 组.iter().enumerate() {
            let 序 = 格::贯珠.音序();
            let 音 = 序[次];
            let 实律 = (均 + 距[音]) % 12;
            let 算 = std::array::from_fn(|i| (均 + 距[序[(次 + i) % 5]]) % 12);
            let 名 = 贯珠全谱[均][次].0;
            let 合 = 逐字(&算, 载, 名, 单);
            全合 += 合;
            if 均 == 0 {
                首合 += 合
            }
            if 格::贯珠.解题(名)? != (题 { 均, 音, 实律 }) {
                writeln!(单, "贯珠{}组第{}栏的谱题与推谱次序有差。", 律[均], 次 + 1).unwrap();
                题合 = false;
            }
            let 栏 = 格::循环.音序().iter().position(|&k| k == 音).unwrap();
            同合 += 逐字(载, &环[实律][栏], 循环全谱[实律][栏].0, 单);
        }
    }
    writeln!(
        单,
        "贯珠六十栏逐字对影 {全合}/1560，两格同均同音逐字 {同合}/1560。"
    )
    .unwrap();
    Ok((首合, 题合 && 全合 == 1560 && 同合 == 1560))
}
fn 换律(曲: 曲, (旧, 新): 变) -> 曲 {
    曲.map(|音| if 音 == 旧 { 新 } else { 音 })
}
fn 首五变(贯: &谱, 环: &谱, 注: &五注, 贯首: usize, 单: &mut String) -> bool {
    let 起 = &贯[0][4];
    let 同题合 = 逐字(起, &环[0][0], 循环全谱[0][0].0, 单);
    let mut 五变合 = 0;
    for (次, &变) in 注.变.iter().enumerate() {
        let 前 = 环[0][次];
        let (组, 栏) = ((次 + 1) / 5, (次 + 1) % 5);
        let 后题 = 循环全谱[组][栏].0;
        let 此合 = 逐字(&换律(前, 变), &环[组][栏], 后题, 单);
        let 动 = 前.iter().filter(|&&音| 音 == 变.0).count();
        writeln!(
            单,
            "第{}变 {}至{}，动 {动} 字，接{后题} {此合}/26。",
            次 + 1,
            律[变.0],
            律[变.1]
        )
        .unwrap();
        五变合 += 此合;
    }
    let 大吕 = 逐字(&起.map(|音| (音 + 1) % 12), &环[1][0], "五变后大吕", 单);
    writeln!(单, "五变后较黄钟宫高一律位 {大吕}/26。").unwrap();
    writeln!(
        单,
        "南风贯珠黄钟五调逐字 {贯首}/130，两格黄钟宫同谱 {同题合}/26，循环五变逐字 {五变合}/130。"
    )
    .unwrap();
    贯首 == 130 && 五变合 == 130 && 同题合 == 26 && 大吕 == 26
}
fn 核连推(环: &谱, 注: &[五注], 单: &mut String) -> 结果<bool> {
    let 首 = 环[0][0];
    let mut 当前 = 首;
    let mut 动次 = [0; 26];
    let (mut 题合, mut 注合, mut 末合, mut 影合, mut 整移合) = (0, 0, 0, 0, 0);
    for (组, 五注) in 注.iter().enumerate() {
        let 组首 = 当前;
        for (次, &(旧, 新)) in 五注.变.iter().enumerate() {
            let 名 = 循环全谱[组][次].0;
            let 题 = 格::循环.解题(名)?;
            let 实有 = 当前.iter().fold(0u16, |罩, 音| 罩 | 1 << 音);
            let 应有 = 距.iter().fold(0u16, |罩, 间| 罩 | 1 << ((题.均 + 间) % 12));
            if 实有 == 应有 && 当前[0] == 五注.起毕 && 当前[25] == 五注.起毕 && 五注.起毕 == 题.实律
            {
                题合 += 1
            } else {
                writeln!(单, "{}组 {名} 起毕或五音与连推谱有差。", 律[五注.起毕]).unwrap()
            }
            let 合 = 逐字(&当前, &环[组][次], 名, 单);
            影合 += 合;
            if 组 == 11 {
                末合 += 合
            }
            let mut 动 = 0;
            for (音, 动次) in 当前.iter_mut().zip(&mut 动次) {
                if *音 == 旧 {
                    *音 = 新;
                    *动次 += 1;
                    动 += 1
                }
            }
            if 新 == (旧 + 1) % 12 && 动 == if 次 == 4 { 6 } else { 5 } {
                注合 += 1
            } else {
                writeln!(
                    单,
                    "{}组第{}变 {}至{}，动 {动} 字，待核。",
                    律[五注.起毕],
                    次 + 1,
                    律[旧],
                    律[新]
                )
                .unwrap()
            }
        }
        let 整移 = 组首.map(|音| (音 + 1) % 12);
        整移合 += 当前.iter().zip(整移).filter(|(实, 应)| **实 == *应).count();
    }
    let 复位 = 逐字(&当前, &首, "应钟末变回黄钟", 单);
    let 周全 = 动次.iter().filter(|&&n| n == 12).count();
    writeln!(
        单,
        "循环连推：各栏起毕及五音 {题合}/60，底注逐变 {注合}/60，应钟末组影谱 {末合}/130。"
    )
    .unwrap();
    writeln!(单, "末变回黄钟 {复位}/26，每字走十二步 {周全}/26。").unwrap();
    writeln!(单, "循环六十栏逐字对影 {影合}/1560。").unwrap();
    writeln!(
        单,
        "附算 每组五变后的整曲对本组首栏上移一律位，逐字 {整移合}/312（含末组回黄钟）。"
    )
    .unwrap();
    Ok(题合 == 60
        && 注合 == 60
        && 末合 == 130
        && 影合 == 1560
        && 复位 == 26
        && 周全 == 26
        && 整移合 == 312)
}
pub(crate) fn 核谱(外: 卷段, 单: &mut String) -> 结果<bool> {
    let 首 = "《南風之詩》，舜所作也。";
    let mut 段 = 片(外, 首, "夏訓一首")?;
    段.须(首)?;
    let 词合 = 段.余 == 歌词;
    writeln!(
        单,
        "L{} 南风影本两句各十三字，对底稿歌词{}。",
        段.行(),
        判(词合)
    )
    .unwrap();
    let 贯 = 读全谱(格::贯珠, &贯珠影题, &贯珠全谱)?;
    let 环 = 读全谱(格::循环, &循环影题, &循环全谱)?;
    let 注 = 注列(&循环底注)?;
    let (首, 贯合) = 核贯珠(&贯, &环, 单)?;
    let 五合 = 首五变(&贯, &环, &注[0], 首, 单);
    let 连合 = 核连推(&环, &注, 单)?;
    Ok(词合 && 贯合 && 五合 && 连合)
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let mut 单 = String::new();
    let 合 = 核谱(外八(&文, &尾)?, &mut 单)?;
    Ok((单, 合))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 原刊与换词试本各自对谱() {
        let (单, 合) = 核书(原).unwrap();
        assert!(
            合 && 单.contains("两格同均同音逐字 1560/1560")
                && 单.contains("回黄钟 26/26")
                && 单.contains("逐字 312/312")
        );
        let (单, 合) = 核书(&原.replace("吾民之財兮夏訓", "吾民之心兮夏訓")).unwrap();
        assert!(
            !合 && 单.contains("对底稿歌词有差") && 单.contains("循环六十栏逐字对影 1560/1560")
        );
    }
    #[test]
    fn 末变错一律可保留六十栏全合() {
        let 环 = 读全谱(格::循环, &循环影题, &循环全谱).unwrap();
        let mut 注 = 注列(&循环底注).unwrap();
        注[11].变[4] = (11, 1);
        let mut 单 = String::new();
        assert!(!核连推(&环, &注, &mut 单).unwrap());
        for 文 in [
            "底注逐变 59/60",
            "末变回黄钟 20/26",
            "循环六十栏逐字对影 1560/1560",
            "逐字 306/312",
        ] {
            assert!(单.contains(文), "{文}")
        }
    }
    #[test]
    fn 末栏末字换律与整栏漏字分判() {
        let mut 影 = 贯珠全谱;
        let (题, 上, 下) = 影[11][4];
        let 截 = &下[..下.char_indices().last().unwrap().0];
        let 替 = format!("{截}黃");
        影[11][4] = (题, 上, &替);
        let 贯 = 读全谱(格::贯珠, &贯珠影题, &影).unwrap();
        let 环 = 读全谱(格::循环, &循环影题, &循环全谱).unwrap();
        let mut 单 = String::new();
        assert!(
            !核贯珠(&贯, &环, &mut 单).unwrap().1
                && 单.contains("第26字「兮」")
                && 单.contains("逐字对影 1559/1560，两格同均同音逐字 1559/1560")
        );
        影[11][4] = (题, 上, 截);
        assert!(读全谱(格::贯珠, &贯珠影题, &影)
            .unwrap_err()
            .contains("半句须为十三谱字"));
        影[11][4] = (影[11][3].0, 上, 下);
        assert!(读全谱(格::贯珠, &贯珠影题, &影)
            .unwrap_err()
            .contains("组谱题有差"));
    }
    #[test]
    fn 循环每条注各错一次都能定位() {
        let 环 = 读全谱(格::循环, &循环影题, &循环全谱).unwrap();
        for 步 in 0..60 {
            let mut 注 = 注列(&循环底注).unwrap();
            let (组, 次) = (步 / 5, 步 % 5);
            let (旧, 新) = 注[组].变[次];
            注[组].变[次] = (旧, (新 + 1) % 12);
            let mut 单 = String::new();
            assert!(!核连推(&环, &注, &mut 单).unwrap());
            assert!(单.contains(&format!(
                "{}组第{}变 {}至{}，动",
                律[组],
                次 + 1,
                律[旧],
                律[(新 + 1) % 12]
            )));
        }
    }
    #[test]
    fn 末页林钟之角的两句与底注() {
        let (题, 上, 下) = 循环全谱[11][4];
        assert_eq!(
            (题, 上, 下),
            (
                "林鍾之角",
                "應南林姑太應南林姑太應南林",
                "姑太應南林姑太應南林姑太應"
            )
        );
        assert!(循环底注[11].1.ends_with("五變應鍾而為黃鍾"));
    }
}
