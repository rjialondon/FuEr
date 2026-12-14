use crate::{
    刊数::{算例数, 连文},
    度数::{共值, 刊界, 每分, 比界, 读度数},
    面幂::{卷三, 积题, 读面幂, 面位, 面题},
};
use std::fmt::Write;
type 结果<T> = Result<T, String>;
#[derive(Clone, Copy)]
enum 量 {
    度,
    幂,
}
use 量::{幂, 度};
impl 量 {
    fn 读(self, 字: &str) -> 结果<刊界> {
        match self {
            度 => 读度数(字),
            幂 => 读面幂(字),
        }
    }
    fn 单位(self) -> u128 {
        match self {
            度 => 每分,
            幂 => 面位,
        }
    }
}
struct 新法 {
    名: &'static str,
    起名: &'static str,
    起量: 量,
    尾: &'static str,
    步: &'static [(&'static str, 量, bool)],
}
const 四新: [新法; 4] = [
    新法 {
        名: "周求冪術",
        起名: "內周",
        起量: 度,
        尾: "麵冪。就置所得為實，依後項乘除之。",
        步: &[
            ("九因得", 度, false),
            ("以四十除之，得", 度, false),
            ("自乘得", 度, false),
            ("加倍得", 幂, false),
            ("自乘得", 幂, false),
            ("以一百乘之，得", 幂, false),
            ("以一百六十二除之，得", 幂, true),
            ("開平方法除之，得", 幂, false),
        ],
    },
    新法 {
        名: "冪求周術",
        起名: "麵冪",
        起量: 幂,
        尾: "內周，即還原法。",
        步: &[
            ("自乘得", 幂, false),
            ("以一百六十二乘之，得", 幂, false),
            ("以一百除之，得", 幂, true),
            ("開平方法除之，得", 幂, false),
            ("折半得", 度, true),
            ("開平方法除之，得", 度, false),
            ("以四十乘之，得", 度, false),
            ("九歸得", 度, false),
        ],
    },
    新法 {
        名: "徑求冪術",
        起名: "內徑",
        起量: 度,
        尾: "麵冪。",
        步: &[
            ("自乘得", 幂, false),
            ("又自乘得", 幂, false),
            ("以一百乘之，得", 幂, false),
            ("以一百六十二除之，得", 幂, true),
            ("開平方法除之，得", 幂, false),
        ],
    },
    新法 {
        名: "冪求徑術",
        起名: "麵冪",
        起量: 幂,
        尾: "內徑，即還原法。以上新法",
        步: &[
            ("自乘得", 幂, false),
            ("以一百六十二乘之，得", 幂, false),
            ("以一百除之，得", 幂, true),
            ("開平方法除之，得", 幂, true),
            ("開平方法除之，得", 度, false),
        ],
    },
];
fn 取至<'a>(余: &mut &'a str, 尾: &str) -> 结果<&'a str> {
    let (前, 后) = 余.split_once(尾).ok_or_else(|| format!("幂术缺「{尾}」"))?;
    *余 = 后;
    Ok(前)
}
fn 末字<'a>(余: &'a str, 尾: &str) -> 结果<&'a str> {
    余.strip_suffix(尾)
        .ok_or_else(|| format!("幂术末句应有「{尾}」"))
}
fn 读新(文: &str, 行: usize, 法: &新法, 单: &mut String) -> 结果<(bool, 比界, usize)> {
    let 名 = 法.名;
    let mut 余 = 文
        .strip_prefix(&format!("{名}：置黃鍾倍律{}", 法.起名))
        .ok_or_else(|| format!("L{行} {名}缺起句"))?;
    余 = 末字(余, &format!("，是為{}", 法.尾))?;
    let 起 = 法.起量.读(取至(&mut 余, "，")?)?;
    let mut 各界 = vec![起.换(4, &[], &[法.起量.单位(); 4])];
    let (mut 子, mut 母) = (Vec::new(), Vec::new());
    let mut 次 = 4usize;
    let mut 合 = true;
    for (i, &(动, 量, 实)) in 法.步.iter().enumerate() {
        余 = 余
            .strip_prefix(动)
            .ok_or_else(|| format!("L{行} {名}第{}步应见「{动}」", i + 1))?;
        let 词 = if i + 1 < 法.步.len() {
            取至(&mut 余, "，")?
        } else {
            余
        };
        if 词.ends_with("為實") != 实 {
            return Err(format!("L{行} {名}第{}步「為實」待核", i + 1));
        }
        let 字 = 词.strip_suffix("為實").unwrap_or(词);
        let 书 = 量.读(字)?;
        match 动 {
            "自乘得" | "又自乘得" => 次 /= 2,
            "開平方法除之，得" => 次 *= 2,
            _ => {
                let (乘, 除) = match 动 {
                    "九因得" => (9, 1),
                    "以四十除之，得" => (1, 40),
                    "加倍得" => (2, 1),
                    "以一百乘之，得" => (100, 1),
                    "以一百六十二除之，得" => (1, 162),
                    "以一百六十二乘之，得" => (162, 1),
                    "以一百除之，得" => (1, 100),
                    "折半得" => (1, 2),
                    "以四十乘之，得" => (40, 1),
                    "九歸得" => (1, 9),
                    _ => unreachable!(),
                };
                子.push(u128::pow(乘, 次 as u32));
                母.push(u128::pow(除, 次 as u32));
            }
        }
        // 当前数的次方 / 累积倍数 = 起数的四次方。
        let mut 分母 = 子.clone();
        分母.extend(std::iter::repeat_n(量.单位(), 次));
        各界.push(书.换(次, &母, &分母));
        if 合 && !共值(&各界) {
            writeln!(单, "L{行} {名} 首差「{动}{字}」 与此前书值无共同起数").unwrap();
            合 = false;
        }
    }
    if 合 {
        writeln!(单, "L{行} {名} {}步共解", 法.步.len()).unwrap();
    }
    母.extend([法.起量.单位(); 4]);
    Ok((合, 起.换(4, &子, &母), 次))
}
const 两旧: [&str; 2] = ["周、徑相乘，四歸得冪術", "半周半徑相乘得冪術"];
fn 读旧(文: &str, 行: usize, i: usize, 单: &mut String) -> 结果<bool> {
    let 名 = ["周徑四歸", "半周半徑"][i];
    let mut 余 = 文
        .strip_prefix(&format!("{}：置黃鍾倍律內周", 两旧[i]))
        .ok_or("旧术缺起句")?;
    let (周, 径, 积, 半周, 半径, 刊幂) = if i == 0 {
        let 周 = 读度数(取至(&mut 余, "為實，以黃鍾倍律內徑")?)?;
        let 径 = 读度数(取至(&mut 余, "乘之，得")?)?;
        let 积 = 读面幂(取至(&mut 余, "，四歸得")?)?;
        (
            周,
            径,
            Some(积),
            None,
            None,
            读面幂(末字(余, "，是為麵冪。")?)?,
        )
    } else {
        let 周 = 读度数(取至(&mut 余, "，折半得")?)?;
        let 半周 = 读度数(取至(&mut 余, "為實，以黃鍾倍律內徑")?)?;
        let 径 = 读度数(取至(&mut 余, "折半得")?)?;
        let 半径 = 读度数(取至(&mut 余, "乘之，得")?)?;
        (
            周,
            径,
            None,
            Some(半周),
            Some(半径),
            读面幂(末字(余, "，是為麵冪。（以上舊法）")?)?,
        )
    };
    if 径.下 == 0 || 径.下 != 径.上 {
        return Err(format!("L{行} {名}须从正的定径起算"));
    }
    let mut 各界 = vec![
        周.换(1, &[], &[每分]),
        刊幂.换(1, &[4, 每分], &[面位, 径.下]),
    ];
    if let Some(积) = 积 {
        各界.push(积.换(1, &[每分], &[面位, 径.下]));
    }
    if let Some(半) = 半周 {
        各界.push(半.换(1, &[2], &[每分]));
    }
    let 合 = 共值(&各界) && 半径.is_none_or(|半| 半.下 == 半.上 && 半.下 * 2 == 径.下);
    writeln!(
        单,
        "L{行} {名} {}",
        if 合 { "逐句共解" } else { "旧术有差" }
    )
    .unwrap();
    Ok(合)
}
pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 行尾) = 连文(正文);
    let (首, 卷) = 卷三(&文)?;
    let 起 = 卷.find(面题).ok_or("卷三缺面幂题")? + 面题.len();
    let (段, _) = 卷[起..]
        .split_once("大呂倍律以下三十五律")
        .ok_or("卷三缺六术末句")?;
    let mut 位列 = Vec::new();
    let mut 位 = 0;
    for 名 in 四新.iter().map(|法| 法.名).chain(两旧) {
        位 += 段[位..]
            .find(&format!("{名}："))
            .ok_or_else(|| format!("卷三缺{名}"))?;
        位列.push(位);
        位 += 名.len();
    }
    位列.push(段.len());
    if 位列[0] != 0 {
        return Err("卷三新旧六术顺序待核".into());
    }
    let 行号 = |位: usize| 行尾.partition_point(|&末| 末 <= 首 + 位) + 1;
    let mut 单 = String::new();
    let mut 合 = true;
    let mut 径算 = None;
    for (i, 界) in 位列.windows(2).enumerate() {
        let 句 = &段[界[0]..界[1]];
        let 行 = 行号(起 + 界[0]);
        if i < 4 {
            let (术合, 预测, 次) = 读新(句, 行, &四新[i], &mut 单)?;
            合 &= 术合;
            if i == 2 {
                径算 = Some((预测, 次));
            }
        } else {
            合 &= 读旧(句, 行, i - 4, &mut 单)?;
        }
    }
    let 积首 = 起 + 段.len();
    let 积首 = 积首 + 卷[积首..].find(积题).ok_or("卷三缺实积题")? + 积题.len();
    let mut 余 = 卷[积首..]
        .strip_prefix("先置黃鍾倍律麵冪全數")
        .ok_or("缺面幂全数")?;
    let 整 = 算例数(取至(&mut 余, "分")?)? as u128;
    let 尾 = 取至(&mut 余, "為實，")?;
    if 尾.is_empty() {
        return Err("面幂全数缺尾数".into());
    }
    let (径算, 次) = 径算.ok_or("缺径求幂")?;
    let 验 = 共值(&[径算, 比界::十进(整, 尾, true, 次)?]);
    writeln!(
        单,
        "L{} 麵冪全數与内径独验{}",
        行号(积首),
        if 验 { "相容" } else { "有差" }
    )
    .unwrap();
    Ok((单, 合 && 验))
}
#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 两处逆算各自首差() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合);
        assert_eq!(
            单.matches("首差「以一百六十二乘之，得六萬二千五百分」")
                .count(),
            2
        );
        let (单, 合) = 核书(&原.replacen("六十九絲○一忽", "六十九絲一十三忽", 1)).unwrap();
        assert!(!合 && 单.contains("冪求周術 8步共解") && 单.contains("冪求徑術 首差"));
        assert!(
            核书(&原.replace("六十九絲○一忽", "六十九絲一十三忽"))
                .unwrap()
                .1
        );
    }
    #[test]
    fn 全数末位独验与旧术原句() {
        let 书 = 原.replace("六十九絲○一忽", "六十九絲一十三忽");
        let (单, 合) = 核书(&书.replace(
            "二九五九六五為實，以黃鍾倍律通長",
            "二九五九六六為實，以黃鍾倍律通長",
        ))
        .unwrap();
        assert!(!合 && 单.contains("麵冪全數与内径独验有差"));
        let (单, 合) = 核书(&书.replace("五分折半得二分半乘之", "五分折半得三分半乘之")).unwrap();
        assert!(!合 && 单.contains("半周半徑 旧术有差"));
    }
}
