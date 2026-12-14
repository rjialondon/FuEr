use crate::{
    三调::判,
    刊数::歌字,
    刊数::{律, 连文},
    太常旧谱::首曲词,
    旋宫::{声, 收, 片, 若, 距, 选},
    生钟分::{卷段, 结果},
};
use std::{collections::BTreeSet, fmt::Write};
const 七字: [&str; 7] = ["合", "四", "一", "上", "尺", "工", "六"];
const 生序: [usize; 5] = [0, 3, 1, 4, 2];
fn 律为音(段: &mut 卷段) -> 结果<(usize, usize)> {
    let 律位 = 选(段, &律)?;
    段.须("為")?;
    let 音 = 选(段, &声)?;
    Ok((律位, 音))
}
fn 核四曲(全: 卷段, 单: &mut String) -> 结果<bool> {
    let 首 = "說宮角徵羽與七聲不合。如何？』曰：『此是降神之樂，如";
    let mut 段 = 片(全, 首, "△五音譜類仿對類之書作")?;
    段.须(首)?;
    let mut 四引 = [(0, 0, 0); 4];
    for 项 in &mut 四引 {
        let (律位, 音) = 律为音(&mut 段)?;
        段.须("，")?;
        *项 = (律位, 音, (律位 + 12 - 距[音]) % 12);
    }
    段.须("自是")?;
    let 书曲 = 段.数("樂。各舉其一者而言之，")?;
    let mut 引合 = 0;
    for (i, 引) in 四引.iter().enumerate().skip(1) {
        let (律位, 音) = 律为音(&mut 段)?;
        段.须("，則")?;
        let 宫 = 选(&mut 段, &律)?;
        段.须("為宮")?;
        引合 += usize::from((律位, 音, 宫) == *引);
        段.须(if i == 3 { "：" } else { "；" })?;
    }
    段.至("今依冷氏舊譜推衍")?;
    let 新数 = 段.数("譜如左。")?;
    let 旧词 = 首曲词(全)?;
    let mut 旧合 = 0;
    let mut 首词 = None;
    let (mut 同词, mut 调合) = (0, 0);
    for (引律, 引音, 引宫) in 四引 {
        let 行 = 段.行();
        let 词 = 段.至("以上一曲，")?;
        if 词.is_empty() || !词.chars().all(歌字) {
            return Err(format!("L{行} 冷氏歌词缺字或遇标点、非汉字"));
        }
        let 调 = 选(&mut 段, &声)?;
        段.须("調曲也。")?;
        let 宫 = 选(&mut 段, &律)?;
        段.须("之宮，")?;
        let (律位, 音) = 律为音(&mut 段)?;
        段.须("，故以")?;
        let 端 = 选(&mut 段, &律)?;
        段.须("起調畢曲。")?;
        let 词同 = *首词.get_or_insert(词) == 词;
        let 调同 = 调 == 音
            && 音 == 引音
            && 宫 == 引宫
            && 律位 == 引律
            && 端 == 律位
            && 律位 == (宫 + 距[音]) % 12;
        同词 += usize::from(词同);
        调合 += usize::from(调同);
        旧合 += usize::from(词 == 旧词);
        writeln!(
            单,
            "L{行} {}调 {} 字，{}为宫，起毕 {}，同词{}，调律{}",
            声[调],
            词.chars().count(),
            律[宫],
            律[端],
            判(词同),
            判(调同)
        )
        .unwrap();
    }
    收(段)?;
    writeln!(
        单,
        "引说逆求宫 {引合}/3，旧谱一首加推衍 {新数}，书称 {书曲} 乐；同词 {同词}/4，调律 {调合}/4"
    )
    .unwrap();
    writeln!(单, "附算 四调歌词逐字对外篇卷二太常首曲 {旧合}/4").unwrap();
    Ok(旧合 == 4 && 引合 == 3 && 新数 == 3 && 书曲 == 4 && 同词 == 4 && 调合 == 4)
}
fn 读五字(全: 卷段) -> 结果<[&'static str; 5]> {
    let 首 = "而所用者止";
    let mut 段 = 片(全, 首, "，其餘則皆設而不用")?;
    段.须(首)?;
    let mut 位表 = [None; 24];
    let mut 用字 = BTreeSet::new();
    for i in 0..7 {
        if i != 0 {
            段.须("，")?
        }
        let 位 = 选(&mut 段, &律)? + if 若(&mut 段, "清") { 12 } else { 0 };
        段.须("之")?;
        let 字 = 七字[选(&mut 段, &七字)?];
        if 位表[位].replace(字).is_some() || !用字.insert(字) {
            return Err("卷二七声谱字重出".into());
        }
    }
    收(段)?;
    let mut 字表 = [""; 5];
    for (i, &步) in 距.iter().enumerate() {
        字表[i] = 位表[步].ok_or("卷二缺黄钟均五声之一")?;
    }
    Ok(字表)
}
fn 核谱类(全: 卷段, 单: &mut String) -> 结果<bool> {
    let 字表 = 读五字(全)?;
    let mut 段 = 片(全, "△五音譜類仿對類之書作", "古人有言，聲不過五")?;
    段.至("初學譜者須看譜類。】")?;
    let mut 栏 = [0; 5];
    for 音 in &mut 栏 {
        *音 = 选(&mut 段, &声)?;
        段.须("調韻腳")?;
    }
    if 栏.iter().collect::<BTreeSet<_>>().len() != 5 {
        return Err("五音谱类栏名重出".into());
    }
    let mut 合数 = [0; 5];
    let mut 行数 = 0;
    for 头 in 字表 {
        for 次 in 字表.into_iter().filter(|c| *c != 头) {
            let 各候 = 栏.map(|音| {
                let 避 = if 次 == 字表[音] { 头 } else { 字表[音] };
                字表
                    .into_iter()
                    .filter(|字| *字 != 次 && *字 != 避)
                    .collect::<Vec<_>>()
            });
            let mut 各候 = 各候.map(Vec::into_iter);
            for _ in 0..3 {
                行数 += 1;
                for (&音, 候) in 栏.iter().zip(&mut 各候) {
                    let 行 = 段.行();
                    let 实 = 段.余.chars().take(4).collect::<String>();
                    if 实.chars().count() != 4 || !实.chars().all(|c| "合四一上尺工六".contains(c))
                    {
                        return Err(format!("L{行} 四字范例缺字名"));
                    }
                    段.须(&实)?;
                    let 三字 = 候.next().ok_or("五音谱类栏内未足三候")?;
                    let 推 = format!("{头}{次}{三字}{}", 字表[音]);
                    if 实 == 推 {
                        合数[音] += 1
                    } else if 行数 - 合数[音] <= 3 {
                        writeln!(单, "L{行} 谱类第{行数}行{}栏「{实}」，推「{推}」", 声[音])
                            .unwrap();
                    }
                }
            }
        }
    }
    let mut 条合 = 0;
    for (i, &音) in 生序.iter().enumerate() {
        段.须("係")?;
        let 调 = if 若(&mut 段, "微") {
            3
        } else {
            选(&mut 段, &声)?
        };
        段.须("調者，起調畢曲皆")?;
        let 端 = 选(&mut 段, &声)?;
        段.须("，韻腳")?;
        let mut 许可 = BTreeSet::new();
        while 若(&mut 段, "或") {
            if !许可.insert(选(&mut 段, &声)?) {
                return Err("韵脚许可重出".into());
            }
        }
        段.须("【")?;
        let 前 = 选(&mut 段, &声)?;
        let 后 = 选(&mut 段, &声)?;
        段.须("相生")?;
        若(&mut 段, "）");
        段.须("。】")?;
        let 应许 = 生序[i.saturating_sub(1)..=(i + 1).min(4)]
            .iter()
            .copied()
            .collect();
        let 邻 = 生序[if i == 4 { 3 } else { i + 1 }];
        条合 += usize::from(
            调 == 栏[i] && 调 == 音 && 端 == 音 && 前 == 音 && 后 == 邻 && 许可 == 应许,
        );
    }
    收(段)?;
    let 总合 = 合数.iter().sum::<usize>();
    let 各栏 = 栏.map(|音| format!("{} {}/60", 声[音], 合数[音])).join(" ");
    writeln!(
        单,
        "五音谱类 {行数} 行 {各栏}；按序逐例 {总合}/300，韵脚条例 {条合}/5"
    )
    .unwrap();
    Ok(总合 == 300 && 条合 == 5)
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let 全 = 卷段::全(&文, &尾);
    let mut 单 = String::new();
    let 曲 = 核四曲(全, &mut 单)?;
    let 表 = 核谱类(全, &mut 单)?;
    writeln!(单, "拟冷氏四曲{}，五音谱类{}", 判(曲), 判(表)).unwrap();
    Ok((单, 曲 && 表))
}

#[cfg(test)]
mod 验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 四曲内部同改须对卷二() {
        let (首, 尾) = 原.split_once("今依冷氏舊譜推衍三譜如左。").unwrap();
        let (谱, 后) = 尾.split_once("△五音譜類仿對類之書作").unwrap();
        assert_eq!(谱.matches("慶源發祥").count(), 4);
        let 试 = format!(
            "{首}今依冷氏舊譜推衍三譜如左。{}△五音譜類仿對類之書作{后}",
            谱.replace("慶源發祥", "慶源發詳")
        );
        let (单, 合) = 核书(&试).unwrap();
        assert!(!合 && 单.contains("同词 4/4，调律 4/4") && 单.contains("太常首曲 0/4"));
        assert!(核书(原).unwrap().1);
    }
}
