use std::fmt::Write;

use crate::刊数::{一位, 亿数, 切段, 律, 数字};
use crate::密率::正率;
const 每寸纤: i128 = 10_000_000;
type 结果<T> = Result<T, String>;

pub(crate) fn 整步长(句: &str) -> 结果<i128> {
    let (寸, 分) = 句.split_once('寸').ok_or("整量缺寸")?;
    let 寸 = if 寸 == "十" {
        10
    } else {
        一位(寸).ok_or("还元寸数待核")?
    };
    let 分 = if 分.is_empty() {
        0
    } else {
        分.strip_suffix('分').and_then(一位).ok_or("还元分数待核")?
    };
    Ok(寸 * 每寸纤 + 分 * 每寸纤 / 10)
}

pub(crate) fn 书长(s: &str, 还元: bool) -> 结果<i128> {
    if 还元 {
        let 句 = s
            .strip_suffix("（還元）")
            .or_else(|| s.strip_suffix("【還元】"))
            .ok_or("黄钟缺还元注")?;
        return 整步长(句);
    }
    逐位长(s, "寸分厘毫絲忽微纖")
}
pub(crate) fn 逐位长(s: &str, 位列: &str) -> 结果<i128> {
    let mut 列 = s.chars().peekable();
    let mut 总 = 0;
    for 位 in 位列.chars() {
        let 数 = 列
            .next()
            .and_then(数字)
            .ok_or_else(|| format!("书长缺{位}位「{s}」"))?;
        if 列.peek() == Some(&位) {
            列.next();
        } else if 数 != 0 {
            return Err(format!("书长位名应为{位}「{s}」"));
        }
        总 = 总 * 10 + 数;
    }
    if 列.next().is_some() {
        return Err(format!("书长有余字「{s}」"));
    }
    Ok(总)
}
fn 十二刊(段: &str, 总条数: usize) -> 结果<[i128; 12]> {
    let 例: Vec<_> = 段
        .strip_prefix("新法置")
        .ok_or("缺新法置")?
        .split("新法置")
        .collect();
    if 例.len() != 总条数 {
        return Err(format!("应有{总条数}例，读得{}", 例.len()));
    }
    let mut 刊 = [0; 12];
    for (i, 句) in 例.iter().take(12).enumerate() {
        let 起 = 律[i * 7 % 12];
        let 至 = 律[(i + 1) * 7 % 12];
        if !句.starts_with(&format!("{起}之率")) {
            return Err(format!("第{}步起律应为{起}", i + 1));
        }
        let (算句, 长) = 句
            .split_once("除之，所得億約為寸，得")
            .ok_or("算例缺所得句")?;
        if 算句.is_empty() {
            return Err("算例缺乘除".into());
        }
        let 数文 = 长
            .strip_prefix(&format!("{至}。{至}長"))
            .ok_or_else(|| format!("{起}所得或题长应为{至}"))?;
        刊[i] = 书长(数文, 至 == 律[0]).map_err(|错| format!("{起}生{至}：{错}"))?;
    }
    Ok(刊)
}
struct 总诀 {
    长生短: i128,
    短生长: i128,
    除数: i128,
}
fn 读诀(段: &str) -> 结果<总诀> {
    let (路, 法) = 段.split_once("。長生短，").ok_or("其一缺长生短总诀")?;
    let 应路: Vec<_> = (0..12)
        .map(|i| format!("{}生{}", 律[i * 7 % 12], 律[(i + 1) * 7 % 12]))
        .collect();
    if 路 != 应路.join("，") {
        return Err("其一生律次序有差".into());
    }
    let (短, 法) = 法.split_once("乘之；短生長，").ok_or("缺短生长乘数")?;
    let (长, 除) = 法.split_once("乘之。皆以").ok_or("缺总诀除数")?;
    Ok(总诀 {
        长生短: 亿数(短)?,
        短生长: 亿数(长)?,
        除数: 亿数(除.strip_suffix("除之。").ok_or("总诀尾句有差")?)?,
    })
}

#[derive(Debug, PartialEq, Eq)]
pub(crate) enum 验况 {
    合,
    区间无交,
    全商在外,
}
// 横尺的 1/81 纤作共同单位。横、斜、纵各一刊纤分别占 81、90、100 个单位。
pub(crate) fn 核一律(
    三刊: [i128; 3], 商分子: i128, 商分母: i128, 还元: bool
) -> 验况 {
    let [横, 斜, 纵] = 三刊;
    let (横下, 斜下, 纵下) = (81 * 横, 90 * 斜, 100 * 纵);
    let 下 = 横下.max(斜下).max(纵下);
    let 商 = 商分子 * 81;
    if 还元 {
        if 横下 != 斜下 || 斜下 != 纵下 {
            return 验况::区间无交;
        }
        return if 商 == 下 * 商分母 {
            验况::合
        } else {
            验况::全商在外
        };
    }
    let 上 = (横下 + 81).min(斜下 + 90).min(纵下 + 100);
    if 下 >= 上 {
        验况::区间无交
    } else if 商 < 下 * 商分母 || 商 >= 上 * 商分母 {
        验况::全商在外
    } else {
        验况::合
    }
}

struct 律步 {
    起: usize,
    至: usize,
    三刊: [i128; 3],
    商分子: i128,
    商分母: i128,
}

fn 读十二步(正文: &str) -> 结果<[律步; 12]> {
    let 文: String = 正文.lines().collect();
    let 率 = 正率(&文)?;
    let 诀段 = 切段(&文, "○不拘隔八相生第四", "其二：")?;
    let 诀 = 读诀(诀段.split_once("其一：").ok_or("缺其一总诀")?.1)?;
    let 横题 = "橫黍百分律，依新法算。黃鍾長十寸";
    let 斜题="以上橫黍百分之律，依新密率四法算竟。斜黍九十分律，依新法算。黃鍾長九寸【每寸十分，餘律做此。】";
    let 纵题 = "縱黍八十一分律，依新法算。黃鍾長八寸一分";
    let 横 = 十二刊(切段(&文, 横题, 斜题)?, 48)?;
    let 斜 = 十二刊(切段(&文, 斜题, 纵题)?, 12)?;
    let 纵 = 十二刊(
        切段(&文, 纵题, "以上斜黍九十分律，及縱黍八十一分律，各具四法。")?,
        12,
    )?;
    Ok(std::array::from_fn(|i| {
        let 起 = i * 7 % 12;
        let 至 = (i + 1) * 7 % 12;
        let 乘 = if 起 < 至 {
            诀.长生短
        } else {
            诀.短生长
        };
        律步 {
            起,
            至,
            三刊: [横[i], 斜[i], 纵[i]],
            商分子: 率[起] * 乘,
            商分母: 诀.除数 * 10,
        }
    }))
}

pub fn 核书(正文: &str) -> 结果<(String, bool)> {
    let mut 回单 = String::new();
    let mut 合 = 0;
    for 步 in 读十二步(正文)? {
        let 判 = 核一律(步.三刊, 步.商分子, 步.商分母, 步.至 == 0);
        let 讯 = match 判 {
            验况::合 => {
                合 += 1;
                "合"
            }
            验况::区间无交 => "三种刊长无共同取值",
            验况::全商在外 => "刊长有共同取值，依总诀所得全商在外",
        };
        writeln!(回单, "{}生{}　{讯}", 律[步.起], 律[步.至]).unwrap();
    }
    writeln!(
        回单,
        "其一反推三种刊长的共同区间并核全商 {合}/12（还元须精确相等）"
    )
    .unwrap();
    Ok((回单, 合 == 12))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    use 验况::*;

    fn 底稿() -> String {
        let 目录 = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
        std::fs::read_to_string(目录.join("../文本底稿/乐律全书·律吕精义.md")).unwrap()
    }

    #[test]
    fn 原刊与跨行() {
        let 原 = 底稿();
        let (单, 通过) = 核书(&原).unwrap();
        assert!(通过 && 单.contains("核全商 12/12"));
        let 拆 = 原.replace("六寸六分七厘四毫", "六寸六分\r\n七厘四毫");
        assert_ne!(原, 拆);
        assert_eq!(核书(&拆).unwrap().0, 单);
    }

    #[test]
    fn 三把尺各增减一纤() {
        let 步列 = 读十二步(&底稿()).unwrap();
        let (mut 无交, mut 在外) = (0, 0);
        for 步 in &步列[..11] {
            for 尺 in 0..3 {
                for 差 in [-1, 1] {
                    let mut 刊 = 步.三刊;
                    刊[尺] += 差;
                    match 核一律(刊, 步.商分子, 步.商分母, false) {
                        合 => panic!("{}第{}尺改{}纤仍合", 律[步.至], 尺 + 1, 差),
                        区间无交 => 无交 += 1,
                        全商在外 => 在外 += 1,
                    }
                }
            }
        }
        assert_eq!((无交, 在外), (45, 21));
    }

    #[test]
    fn 南吕两处恰好碰界() {
        let 步列 = 读十二步(&底稿()).unwrap();
        let 步 = &步列[2];
        assert_eq!(律[步.至], "南呂");
        for 尺 in [1, 2] {
            let [横, mut 斜, mut 纵] = 步.三刊;
            if 尺 == 1 {
                斜 -= 1;
            } else {
                纵 -= 1;
            }
            let 下 = (81 * 横).max(90 * 斜).max(100 * 纵);
            let 上 = (81 * (横 + 1)).min(90 * (斜 + 1)).min(100 * (纵 + 1));
            assert_eq!((下, 上), (4_816_288_800, 4_816_288_800));
            assert_eq!(核一律([横, 斜, 纵], 步.商分子, 步.商分母, false), 区间无交);
        }
    }

    #[test]
    fn 黄钟严格还元和非终步上界() {
        let 刊 = [100, 90, 81];
        assert_eq!(核一律(刊, 100, 1, true), 合);
        assert_eq!(核一律(刊, 201, 2, true), 全商在外);
        assert_eq!(核一律([100, 90, 80], 100, 1, true), 区间无交);
        assert_eq!(核一律(刊, 201, 2, false), 合);
        assert_eq!(核一律(刊, 101, 1, false), 全商在外);
    }

    #[test]
    fn 试本分别定位林钟两种差() {
        let 原 = 底稿();
        for (字, 讯) in [
            ("一", "三种刊长无共同取值"),
            ("三", "刊长有共同取值，依总诀所得全商在外"),
        ] {
            let 卷 = 原.replacen(
                "六寸六分七厘四毫一絲九忽九微二纖",
                &format!("六寸六分七厘四毫一絲九忽九微{字}纖"),
                1,
            );
            let (单, 通过) = 核书(&卷).unwrap();
            assert!(!通过 && 单.contains(&format!("黃鍾生林鍾　{讯}")) && 单.contains("11/12"));
        }
    }

    #[test]
    fn 缺圈错位错名皆拒读() {
        let 原 = 底稿();
        for (旧, 新) in [
            ("之率七億○七百一十萬", "之率七億七百一十萬"),
            ("生林鍾，林鍾生太蔟", "生林鍾，林鍾生大呂"),
            ("林鍾長六寸六分七厘四毫", "林鍾長六寸六分七毫四厘"),
            ("十寸（還元）", "十寸"),
        ] {
            let 试 = 原.replacen(旧, 新, 1);
            assert_ne!(原, 试);
            assert!(核书(&试).is_err(), "{旧}");
        }
    }
}
