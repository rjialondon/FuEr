use crate::{
    刊数::{切段, 律, 数字},
    密率::两表刊数,
    蕤宾::{尺长, 连位},
    长数::{最大合数, 独算, 长数},
};
use std::fmt::Write;
const 一尺: u128 = 10_u128.pow(24);
const 图题: &str =
    "積算旁通圖【此條命尺為京，後條或命寸為兆，或命寸為億，蓋欲多列位數，見開方之妙也。】";
const 首注: &str =
    "二【本是二尺，進作二百寸為實，以上文所載應鍾倍律之數十寸五分有奇為法除之，餘條仿此。】";
type 结果<T> = Result<T, String>;

fn 读图(全文: &str, 行尾: &[usize]) -> 结果<(u128, [u128; 12], [usize; 12])> {
    let (前, 后) = 全文.split_once(图题).ok_or("缺旁通图题或命尺原注")?;
    let 末句 = 切段(
        前,
        "是故各律皆以黃鍾正數十寸乘之為實，皆以應鍾倍數",
        "為法除之，即得其次律也。",
    )?;
    let 尺文 = 末句.strip_prefix("十寸○").ok_or("末句应钟除率缺十寸○")?;
    let 除率 = 尺长(&format!("一尺○{尺文}"))? as u128;
    let (mut 段, _) = 后.split_once("新造密率二種").ok_or("旁通缺段尾")?;
    let mut 表 = [0; 12];
    let mut 行号 = [0; 12];
    let 段末 = 前.len() + 图题.len() + 段.len();
    for (i, 名) in 律.iter().enumerate() {
        行号[i] = 行尾.partition_point(|&尾| 尾 <= 段末 - 段.len()) + 1;
        if i == 0 {
            表[i] = 2 * 一尺;
            段 = 段.strip_prefix(首注).ok_or("黄钟起数或原注有差")?;
        } else {
            let 末 = 段.find(|c| 数字(c).is_none()).ok_or("旁通长数缺注文")?;
            表[i] =
                连位(&段[..末], 25).map_err(|错| format!("L{} 旁通 {名}：{错}", 行号[i]))? as u128;
            段 = &段[末..];
        }
        let 注 = format!(
            "右乃{名}倍律積算【置{名}倍律積算進一位為實，以應鍾倍律積算為法除之，得{}",
            律[(i + 1) % 12]
        );
        段 = 段
            .strip_prefix(&注)
            .ok_or_else(|| format!("旁通{名}接下律的注文有差"))?;
        段 = 段
            .strip_prefix('。')
            .unwrap_or(段)
            .strip_prefix('】')
            .ok_or("旁通注文未收")?;
    }
    if !段.is_empty() {
        return Err("旁通十二律后有余字".into());
    }
    Ok((除率, 表, 行号))
}

#[derive(Clone, Copy)]
enum 接法 {
    全商,
    逐步,
    刊数,
}
impl 接法 {
    fn 名(self) -> &'static str {
        match self {
            Self::全商 => "留全商",
            Self::逐步 => "逐步取位",
            Self::刊数 => "从前行刊数",
        }
    }
}

fn 连除(
    表: &[u128; 12],
    行号: &[usize; 12],
    率: u128,
    法: 接法,
    取近: bool,
    单: &mut String,
) -> bool {
    let mut 分子 = 长数::从(表[0]);
    let mut 分母 = 长数::从(1);
    let mut 前列 = 表[0];
    let mut 中间合 = 0;
    for 步 in 1..=12 {
        match 法 {
            接法::全商 => {}
            接法::逐步 => {
                分子 = 长数::从(前列);
                分母 = 长数::从(1);
            }
            接法::刊数 => {
                分子 = 长数::从(表[步 - 1]);
                分母 = 长数::从(1);
            }
        }
        分子 = 分子.乘(一尺);
        分母 = 分母.乘(率);
        // 所有刊长都以不超过25位的细位数计，末句「十寸○…」保证每除一次数值不增。
        let 足 = 最大合数(10 * 一尺 + 1, |中| !分母.乘(中).比(&分子).is_gt());
        前列 = 足 + u128::from(取近 && !分子.乘(2).比(&分母.乘(2 * 足 + 1)).is_lt());
        if 步 < 12 {
            中间合 += usize::from(前列 == 表[步]);
            if !取近 && 前列 != 表[步] && !matches!(法, 接法::全商) {
                writeln!(
                    单,
                    "L{} {} {}舍尾，算减刊 {} 个末位单位",
                    行号[步],
                    律[步],
                    法.名(),
                    前列 as i128 - 表[步] as i128
                )
                .unwrap();
            }
        } else {
            let 恰回 = 分母.乘(一尺).比(&分子).is_eq();
            writeln!(
                单,
                "旁通固定除率 {}{}：十一刊数合 {中间合}/11，末步取位减一尺 {} 个末位单位；取位前{}",
                法.名(),
                if 取近 { "取近" } else { "舍尾" },
                前列 as i128 - 一尺 as i128,
                if 恰回 { "恰为一尺" } else { "有余差" }
            )
            .unwrap();
            if matches!(法, 接法::全商) && !取近 {
                let 差 = 足 as i128 - 一尺 as i128;
                if 分母.乘(足).比(&分子).is_eq() {
                    writeln!(单, "十二除全商减一尺（末位单位） = {差}").unwrap();
                } else {
                    writeln!(单, "十二除全商减一尺（末位单位） 在 ({差}, {}) 内", 差 + 1).unwrap();
                }
            }
            return 中间合 == 11 && 恰回;
        }
    }
    unreachable!()
}

pub fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 行尾) = crate::刊数::连文(正文);
    let (率, 表, 行号) = 读图(&文, &行尾)?;
    let (倍, 正) = 两表刊数(&文)?;
    let mut 单 = String::new();
    let 理论 = 独算(2 * 一尺);
    let mut 根合 = 0;
    for i in 1..12 {
        let 差 = 表[i] as i128 - 理论[i] as i128;
        if 差 == 0 {
            根合 += 1;
        } else {
            writeln!(
                单,
                "L{} 旁通{} 刊减十二次根舍尾 {差:+} 个末位单位",
                行号[i], 律[i]
            )
            .unwrap();
        }
    }
    writeln!(单, "旁通直接开根舍尾合 {根合}/11").unwrap();
    let mut 逐步合 = false;
    for 法 in [接法::全商, 接法::逐步, 接法::刊数] {
        for 近 in [false, true] {
            let 合 = 连除(&表, &行号, 率, 法, 近, &mut 单);
            if matches!(法, 接法::逐步) && !近 {
                逐步合 = 合;
            }
        }
    }
    let mut 兆合 = 0;
    let mut 亿合 = 0;
    for i in 0..12 {
        let 折兆 = 表[i] / 10_u128.pow(7);
        let 折亿 = 表[i] / (2 * 10_u128.pow(15));
        兆合 += usize::from(折兆 == 倍[i].into());
        亿合 += usize::from(折亿 == 正[i].into());
        if 折兆 != 倍[i].into() || 折亿 != 正[i].into() {
            writeln!(
                单,
                "L{} {} 旁通折兆差 {:+}，直折亿差 {:+}",
                行号[i],
                律[i],
                折兆 as i128 - i128::from(倍[i]),
                折亿 as i128 - i128::from(正[i])
            )
            .unwrap();
        }
    }
    writeln!(单, "旁通倍尺转倍律兆 {兆合}/12，旁通直转正律亿 {亿合}/12").unwrap();
    Ok((单, 逐步合 && 兆合 == 12 && 亿合 == 12))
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
    fn 六种接算和末步余量() {
        let (单, 合) = 核书(&底稿()).unwrap();
        assert!(!合 && 单.contains("末位单位） 在 (3, 4) 内"));
        for 词 in [
            "留全商舍尾：十一刊数合 1/11",
            "留全商取近：十一刊数合 0/11",
            "逐步取位舍尾：十一刊数合 10/11",
            "逐步取位取近：十一刊数合 0/11",
            "从前行刊数舍尾：十一刊数合 9/11",
            "从前行刊数取近：十一刊数合 5/11",
            "旁通倍尺转倍律兆 12/12，旁通直转正律亿 12/12",
        ] {
            assert!(单.contains(词), "{词}");
        }
    }
    #[test]
    fn 蕤宾影读与末句除率独立() {
        let 文 = 底稿();
        let 原 = "一四一四二一三五六二三七三○九五○四八八○二八八九";
        let 影 = 文.replacen(原, &原.replace("二八八九", "一六八九"), 1);
        let (单, 合) = 核书(&影).unwrap();
        assert!(合 && 单.contains("逐步取位舍尾：十一刊数合 11/11"));
        let (单, 合) = 核书(&文.replacen("八二五為法除之", "八二六為法除之", 1)).unwrap();
        assert!(!合 && 单.contains("末位单位） 在 (-8, -7) 内"));
    }
    #[test]
    fn 拆行同数和缺位拒读() {
        let 文 = 底稿();
        let 原 = "一四一四二一三五六二三七三○九五○四八八○二八八九";
        let (单, 合) = 核书(&文.replacen(原, &原.replace("三七", "三\r\n七"), 1)).unwrap();
        assert!(
            !合 && 单.contains("L64 蕤賓 逐步取位舍尾，算减刊 -1200")
                && 单.contains("L67 林鍾 从前行刊数舍尾，算减刊 1133")
        );
        assert!(核书(&文.replacen(原, &原[3..], 1)).is_err());
        assert!(核书(&文.replacen("得蕤賓。】", "得林鍾。】", 1)).is_err());
    }
}
