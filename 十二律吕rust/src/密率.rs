use crate::刊数::{亿数, 兆数, 切段, 律};
use crate::长数::独算;
use std::fmt::Write;

type 结果<T> = Result<T, String>;
const 表首: &str = "新造密率二種【倍律命寸為兆，正律命寸為億，欲初學者知命法之變通云耳。】";
const 表尾: &str = "論曰：造率始於黃鍾";
const 黄正: &str = "黃鍾之率十億【本是十寸，命作十億。】";
const 黄倍: &str = "黃鍾之率二十兆【本是二十寸，命作二十兆。】";
const 每正末位: u64 = 2 * 100_000_000;
const 正首: u64 = 1_000_000_000;
const 倍首: u64 = 200_000_000_000_000_000;

struct 刊项<'a> {
    字节: usize,
    字: &'a str,
    数: u64,
}

// 两表各以整量黄钟起，另十一律须逐个读足本表的四位组。
fn 读表(段: &str, 倍: bool) -> 结果<Vec<刊项<'_>>> {
    let (首, 字, 基, 名) = if 倍 {
        (黄倍, "二十兆", 倍首, "倍律兆")
    } else {
        (黄正, "十億", 正首, "正律亿")
    };
    let mut 余 = 段
        .strip_prefix(首)
        .ok_or_else(|| format!("{名}黄钟首数或原注有差"))?;
    let mut 表 = vec![刊项 {
        字节: 0,
        字,
        数: 基,
    }];
    for i in 1..12 {
        let 偏移 = 段.len() - 余.len();
        let 题 = format!("{}之率", 律[i]);
        let 本 = 余
            .strip_prefix(&题)
            .ok_or_else(|| format!("{名}应见{题}"))?;
        let 末 = if i == 11 {
            本.len()
        } else {
            本.find(&format!("{}之率", 律[i + 1]))
                .ok_or_else(|| format!("{名}{}缺下律题", 律[i]))?
        };
        let 字 = &本[..末];
        let 数 = if 倍 {
            兆数(字)
        } else if 字.starts_with('十') || !字.contains('萬') {
            Err("正律亿首位或两个四位组有差".into())
        } else {
            亿数(字)
        }
        .map_err(|错| format!("{名} {}「{字}」：{错}", 律[i]))?;
        表.push(刊项 {
            字节: 偏移,
            字,
            数: 数 as u64,
        });
        余 = &本[末..];
    }
    Ok(表)
}

pub(crate) fn 正率(全文: &str) -> 结果<[i128; 12]> {
    // 三黍单项只用正律，不因倍律表内异文而更改自身的判定。
    let 段 = 切段(全文, "新造密率二種【", 表尾)?;
    let 首 = 段.find(黄正).ok_or("缺正律亿表首注")?;
    let 表 = 读表(&段[首..], false)?;
    Ok(std::array::from_fn(|i| i128::from(表[i].数)))
}

fn 两表(全文: &str) -> 结果<(Vec<刊项<'_>>, Vec<刊项<'_>>, usize, usize)> {
    let 首 = 全文.find(表首).ok_or("缺新造密率二种表题或原注")? + 表首.len();
    let (全段, _) = 全文[首..].split_once(表尾).ok_or("缺密率段尾")?;
    let 分 = 全段.find("黃鍾之率十億").ok_or("缺正律亿表")?;
    let 倍 = 读表(&全段[..分], true)?;
    let 正 = 读表(&全段[分..], false)?;
    Ok((倍, 正, 首, 分))
}

pub(crate) fn 无射兆率(全文: &str) -> 结果<(&str, u128)> {
    let (倍, _, _, _) = 两表(全文)?;
    Ok((倍[10].字, 倍[10].数.into()))
}

pub(crate) fn 两表刊数(全文: &str) -> 结果<([u64; 12], [u64; 12])> {
    let (倍, 正, _, _) = 两表(全文)?;
    Ok((
        std::array::from_fn(|i| 倍[i].数),
        std::array::from_fn(|i| 正[i].数),
    ))
}

pub fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (全文, 行尾) = crate::刊数::连文(正文);
    let (倍, 正, 首, 分) = 两表(&全文)?;
    let mut 单 = String::new();
    let mut 计 = [0; 2];
    for (序, (名, 表, 基, 起)) in [("倍律兆", &倍, 倍首, 首), ("正律亿", &正, 正首, 首 + 分)]
        .into_iter()
        .enumerate()
    {
        let 逐律 = 独算(基.into());
        for (i, 项) in 表.iter().enumerate() {
            let 行 = 行尾.partition_point(|&尾| 尾 <= 起 + 项.字节) + 1;
            let 差 = 逐律[i] as i128 - i128::from(项.数);
            writeln!(
                单,
                "L{行} {名} {} {}　刊 {}　算 {}　差 {差:+}",
                律[i], 项.字, 项.数, 逐律[i]
            )
            .unwrap();
            计[序] += usize::from(差 == 0);
        }
    }
    let mut 互合 = 0;
    for (i, (倍项, 正项)) in 倍.iter().zip(&正).enumerate() {
        let 折回 = 倍项.数 / 每正末位;
        if 折回 == 正项.数 {
            互合 += 1;
        } else {
            writeln!(单, "{} 倍律折半换位舍尾 {折回}，正律刊 {}", 律[i], 正项.数).unwrap();
        }
    }
    writeln!(
        单,
        "倍律兆表独算 {}/12，正律亿表独算 {}/12，倍律折回正律 {互合}/12",
        计[0], 计[1]
    )
    .unwrap();
    Ok((单, 计 == [12, 12] && 互合 == 12))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    fn 底稿() -> String {
        std::fs::read_to_string(
            std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
                .join("../文本底稿/乐律全书·律吕精义.md"),
        )
        .unwrap()
    }
    #[test]
    fn 二十四项逐根复算() {
        let (单, 合) = 核书(&底稿()).unwrap();
        assert!(合 && 单.lines().filter(|行| 行.starts_with('L')).count() == 24);
        assert!(单.contains("L100 正律亿 黃鍾 十億　刊 1000000000"));
        assert!(单.contains("L104 正律亿 夷則"));
    }
    #[test]
    fn 粗表看不出一细位() {
        let 卷 = 底稿().replacen("三十三萬八千六百九十九", "三十三萬八千六百九十八", 1);
        let (单, 合) = 核书(&卷).unwrap();
        assert!(
            !合 && 单.ends_with("倍律兆表独算 11/12，正律亿表独算 12/12，倍律折回正律 12/12\n")
        );
    }
    #[test]
    fn 倍正同移互校仍合() {
        let 卷 = 底稿()
            .replacen(
                "六百二十五億三千六百三十三萬八千六百九十九",
                "六百二十七億三千六百三十三萬八千六百九十九",
                1,
            )
            .replacen(
                "三百八十七萬四千三百一十二",
                "三百八十七萬四千三百一十三",
                1,
            );
        let (单, 合) = 核书(&卷).unwrap();
        assert!(
            !合 && 单.ends_with("倍律兆表独算 11/12，正律亿表独算 11/12，倍律折回正律 12/12\n")
        );
    }
    #[test]
    fn 兆下四组和亿下两组均守圈位() {
        let 卷 = 底稿();
        for (旧, 新) in [
            ("十兆○五千九百四十六萬", "十兆五千九百四十六萬"),
            ("七億○七百一十萬", "七億七百一十萬"),
            ("七十萬○○五百", "七十○萬○五百"),
            ("太蔟之率八億", "夾鍾之率八億"),
        ] {
            assert!(核书(&卷.replacen(旧, 新, 1)).is_err(), "{旧}");
        }
    }
}
