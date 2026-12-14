// 依书表顺序：四调各二十行，每行并列六个不同的起字。
use crate::{
    三调::判,
    刊数::连文,
    四始::{外五, 限数},
    旋宫::{声, 片, 选},
    生钟分::{卷段, 结果},
};
use std::fmt::Write;
const 六字: [char; 6] = ['合', '一', '勾', '尺', '工', '凡'];
fn 推栏(首: char, 尾: char) -> Vec<[char; 4]> {
    let mut 列 = Vec::with_capacity(20);
    for 次 in 六字.into_iter().filter(|字| *字 != 首) {
        let 避 = if 次 == 尾 { 首 } else { 尾 };
        for 三 in 六字.into_iter().filter(|字| *字 != 次 && *字 != 避) {
            列.push([首, 次, 三, 尾]);
        }
    }
    列
}
fn 书格(段: &mut 卷段) -> 结果<String> {
    let 格: String = 段.余.chars().take(4).collect();
    if 格.chars().count() != 4 || !格.chars().all(|字| 六字.contains(&字) || 字 == '四') {
        return Err(format!("L{} 四调韵脚缺字名", 段.行()));
    }
    段.须(&格)?;
    Ok(格)
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let mut 段 = 片(外五(&文, &尾)?, "△宮調韻腳【正《大雅》", "△起調畢曲新說")?;
    let mut 单 = String::new();
    let (mut 总合, mut 商数, mut 题合) = (0, 0, 0);
    for (部, 应篇, 应调, 协, 尾) in [
        ("正《大雅》", 18, "宮", "徵", '合'),
        ("正《小雅》", 16, "徵", "宮", '尺'),
        ("《二南》", 25, "角", "羽", '一'),
        ("《周頌》", 31, "羽", "角", '工'),
    ] {
        段.须("△")?;
        let 调 = 声[选(&mut 段, &声)?];
        段.须("調韻腳【")?;
        段.须(部)?;
        let 篇 = 限数(&mut 段, "篇起調畢曲用", 100)?;
        let 端 = 声[选(&mut 段, &声)?];
        段.须("，韻腳或")?;
        let 一 = 声[选(&mut 段, &声)?];
        段.须("或")?;
        let 二 = 声[选(&mut 段, &声)?];
        段.须("，通不用商。】")?;
        let 题同 = 调 == 应调 && 调 == 端 && 端 == 一 && 二 == 协 && 篇 == 应篇;
        题合 += usize::from(题同);
        writeln!(
            单,
            "{部}题记 {篇} 篇，{调}调，韵脚{一}或{二}，题记{}",
            判(题同)
        )
        .unwrap();
        let 各栏 = 六字.map(|首| 推栏(首, 尾));
        let mut 本合 = 0;
        for i in 0..20 {
            for (j, 栏) in 各栏.iter().enumerate() {
                let 推: String = 栏[i].iter().collect();
                let 行 = 段.行();
                let 原 = 书格(&mut 段)?;
                商数 += 原.chars().filter(|&字| 字 == '四').count();
                if 应调 == "羽" && (i, j) == (19, 5) {
                    let 影 = "凡工尺工";
                    writeln!(
                        单,
                        "羽调末格影「{影}」，推与影{}，底稿与影{}",
                        判(推 == 影),
                        判(原 == 影)
                    )
                    .unwrap();
                }
                if 原 == 推 {
                    本合 += 1;
                } else {
                    writeln!(
                        单,
                        "L{行} {应调}调第{}行第{}栏，书「{原}」，推「{推}」",
                        i + 1,
                        j + 1
                    )
                    .unwrap();
                }
            }
        }
        总合 += 本合;
        writeln!(单, "{应调}调 {本合}/120").unwrap();
    }
    if !段.余.is_empty() {
        return Err("四调韵脚末有余文".into());
    }
    writeln!(单, "四调韵脚逐例 {总合}/480，商字 {商数} 处，题记 {题合}/4").unwrap();
    Ok((单, 总合 == 480 && 商数 == 0 && 题合 == 4))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 次字遇尾改避首字() {
        let 例 = 推栏('凡', '工');
        assert_eq!(例.len(), 20);
        assert_eq!(例[19], ['凡', '工', '尺', '工']);
        for 尾 in ['合', '尺', '一', '工'] {
            let 集: std::collections::BTreeSet<_> =
                六字.into_iter().flat_map(|首| 推栏(首, 尾)).collect();
            assert_eq!(集.len(), 120);
        }
    }
    #[test]
    fn 羽末推值与底稿及影读分核() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合 && 单.contains("影「凡工尺工」，推与影合，底稿与影有差"));
        let 试 = 原.replace("凡工凡工△起調畢曲新說", "凡工尺工△起調畢曲新說");
        let (单, 合) = 核书(&试).unwrap();
        assert!(合 && 单.contains("逐例 480/480"));
        assert!(核书(&原.replace("凡工凡工△起調畢曲新說", "凡工工△起調畢曲新說")).is_err());
    }
}
