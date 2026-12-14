// 第六册每页十二栏，每均一题栏、八十歌栏；页码沿用所收影本。
use crate::{
    关雎影录::影圈,
    刊数::{律, 连文},
    四始诗文::關雎,
    操缦::内七,
    旋宫::{片, 距},
    生钟分::{卷段, 结果},
};
use std::fmt::Write;

pub(super) fn 圈位(字: char, 格: usize) -> 结果<usize> {
    律.iter().position(|名| 名.starts_with(字)).ok_or_else(|| {
        format!(
            "关雎影录 PDF {} 页第{}栏，律字「{字}」待识",
            26 + 格 / 12,
            格 % 12 + 1
        )
    })
}
fn 核圈(七: 卷段, 圈: &[[&str; 5]; 12]) -> 结果<(String, bool)> {
    let mut 段 = 片(七, "△正應和三字譜", "凡《大雅》皆宮調曲")?;
    段.至("關雎")?;
    let 章数 = 段.数("章，章")?;
    let 句数 = 段.数("句。")?;
    段.至("前代石經作《關雎》")?;
    let 石经章数 = 段.数("章，今從之。")?;
    let mut 单 = String::new();
    let mut 总合 = 0;
    let mut 端合 = true;
    for (均, 各章) in 圈.iter().enumerate() {
        for (章, ((词, 基), 影)) in 關雎.iter().zip(圈[0]).zip(各章).enumerate() {
            if [词, &基, 影].iter().any(|列| 列.chars().count() != 16) {
                return Err(format!("关雎{}均第{}章应有十六格", 律[均], 章 + 1));
            }
            for (i, ((字, 本字), 录字)) in 词.chars().zip(基.chars()).zip(影.chars()).enumerate()
            {
                let 本格 = 1 + 章 * 16 + i;
                let 格 = 均 * 81 + 本格;
                let 推 = (圈位(本字, 本格)? + 均) % 12;
                let 实 = 圈位(录字, 格)?;
                总合 += usize::from(实 == 推);
                if 本格 == 1 || 本格 == 80 {
                    端合 &= 实 == (均 + 距[2]) % 12;
                }
                writeln!(
                    单,
                    "关雎谱格\t{}\t{}\t{}\t{}\t{字}\t{}\t{}\t{}\t{}",
                    律[均],
                    章 + 1,
                    i / 4 + 1,
                    i % 4 + 1,
                    律[实],
                    律[推],
                    26 + 格 / 12,
                    格 % 12 + 1
                )
                .unwrap();
            }
        }
    }
    if 石经章数 != 章数 {
        writeln!(
            单,
            "附算 谱题 {章数} 章，文中所引石经 {石经章数} 章，有差。"
        )
        .unwrap();
    }
    let 合 = 总合 == 960 && 端合 && 章数 == 5 && 句数 == 4 && 石经章数 == 章数;
    writeln!(
        单,
        "关雎十二均题圈对黄钟均移律 {总合}/960，五章各四句，各均角起角毕 {}",
        if 合 { "合" } else { "待核" }
    )
    .unwrap();
    Ok((单, 合))
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    核圈(内七(&文, &尾)?, &影圈)
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 题栏不计入歌栏() {
        let (单, 合) = 核书(原).unwrap();
        assert!(合);
        let mut 歌格 = 单.lines().filter(|行| 行.starts_with("关雎谱格\t"));
        for i in 0..972 {
            if i % 81 == 0 {
                continue;
            }
            let 行 = 歌格.next().unwrap();
            let 格: Vec<_> = 行.split('\t').collect();
            assert_eq!(格.len(), 10);
            assert_eq!(
                (
                    格[8].parse::<usize>().unwrap(),
                    格[9].parse::<usize>().unwrap()
                ),
                (26 + i / 12, 1 + i % 12)
            );
            assert_eq!(格[6], 格[7]);
        }
        assert!(歌格.next().is_none());
    }
    #[test]
    fn 移律同合时另核起毕() {
        let (文, 尾) = 连文(原);
        let 七 = 内七(&文, &尾).unwrap();
        let 改: Vec<_> = 影圈
            .iter()
            .enumerate()
            .map(|(均, 章)| {
                let 首 = 律[(均 + 距[2] + 1) % 12].chars().next().unwrap();
                format!("{首}{}", 章[0].chars().skip(1).collect::<String>())
            })
            .collect();
        let mut 试 = 影圈;
        for (列, 新) in 试.iter_mut().zip(&改) {
            列[0] = 新;
        }
        let (单, 合) = 核圈(七, &试).unwrap();
        assert!(!合 && 单.contains("960/960，五章各四句，各均角起角毕 待核"));
    }
    #[test]
    fn 石经章数与谱格末字分别查() {
        let (单, 合) =
            核书(&原.replace("前代石經作《關雎》五章", "前代石經作《關雎》六章")).unwrap();
        assert!(!合 && 单.contains("文中所引石经 6 章，有差"));
        let (文, 尾) = 连文(原);
        let 七 = 内七(&文, &尾).unwrap();
        let mut 试 = 影圈;
        试[11][4] = "夾應無夷仲夷仲夾應夾應夷無夷仲姑";
        let (单, 合) = 核圈(七, &试).unwrap();
        assert!(!合 && 单.contains("959/960") && 单.contains("之\t姑洗\t夾鍾\t106\t12"));
        试[11][4] = "夾應無夷仲夷仲夾應夾應夷無夷仲甲";
        assert!(核圈(七, &试).unwrap_err().contains("PDF 106 页第12栏"));
        试[11][4] = "夾應";
        assert!(核圈(七, &试).unwrap_err().contains("第5章应有十六格"));
    }
}
