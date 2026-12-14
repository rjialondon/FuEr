// 卷二长度最细到尘，末尾还可有半。统一记作半尘，一分合两千万半尘。
use crate::{刊数::数字, 长数::长数};
pub(crate) const 每分: u128 = 20_000_000;
#[derive(Copy, Clone, PartialEq, Eq, Debug)]
pub(crate) struct 刊界 {
    pub(crate) 下: u128,
    pub(crate) 上: u128,
}
pub(crate) fn 读度数(文: &str) -> Result<刊界, String> {
    let mut 列 = 文.chars().peekable();
    let mut 前 = None;
    let mut 值 = 0;
    let mut 宽 = 0;
    while 列.peek().is_some() {
        let 字 = 列.peek().and_then(|&字| 数字(字));
        if 字.is_some() {
            列.next();
        }
        let mut 数 = 字.unwrap_or(1) as u128;
        if 列.next_if_eq(&'十').is_some() {
            if 数 == 0 {
                return Err(format!("度数缺字或十位有差「{文}」"));
            }
            let 个 = 列.peek().and_then(|&字| 数字(字));
            if 个.is_some() {
                列.next();
            }
            数 = 10 * 数 + 个.unwrap_or(0) as u128;
        } else if 字.is_none() {
            return Err(format!("度数缺字或十位有差「{文}」"));
        }
        let 阶 = if let Some(i) = 列
            .peek()
            .and_then(|&字| "尺寸分厘毫絲忽微纖塵".chars().position(|名| 名 == 字))
        {
            列.next();
            i
        } else if 数 == 0 && 前.is_some() {
            前.unwrap_or(0) + 1
        } else {
            return Err(format!("度数位名有差「{文}」"));
        };
        if 阶 > 9 || 前.is_some_and(|旧| 阶 != 旧 + 1 || 数 >= 10) {
            return Err(format!("度数位序待核「{文}」"));
        }
        宽 = 2 * 10_u128.pow(9 - 阶 as u32);
        值 += 数 * 宽;
        前 = Some(阶);
        if 列.peek() == Some(&'半') {
            列.next();
            if 列.peek().is_some() {
                return Err(format!("半位之后有余字「{文}」"));
            }
            值 += 宽 / 2;
            return Ok(刊界 { 下: 值, 上: 值 });
        }
    }
    let 阶 = 前.ok_or("缺度数")?;
    Ok(刊界 {
        下: 值,
        上: 值 + if 阶 >= 8 { 宽 } else { 0 },
    })
}

// 两端相等表示单一确数，否则下端含、上端不含。共值须同时落在每一界。
#[derive(Clone)]
pub(crate) struct 比界 {
    下: 长数,
    上: 长数,
    母: 长数,
    点: bool,
}
impl 刊界 {
    pub(crate) fn 换(self, 次: usize, 子: &[u128], 母: &[u128]) -> 比界 {
        let 倍 = |n: u128| 子.iter().fold(长数::从(n).自乘幂(次), |积, &因| 积.乘(因));
        比界 {
            下: 倍(self.下),
            上: 倍(self.上),
            母: 母.iter().fold(长数::从(1), |积, &因| 积.乘(因)),
            点: self.下 == self.上,
        }
    }
}
impl 比界 {
    // 两个非负区间相乘；任一因子恰为零时，积也为确数。
    pub(crate) fn 乘(&self, 乙: &Self) -> Self {
        let 下 = self.下.乘长(&乙.下);
        let 上 = self.上.乘长(&乙.上);
        Self {
            点: 下.比(&上).is_eq(),
            下,
            上,
            母: self.母.乘长(&乙.母),
        }
    }
    // 刊码 n 的二十四次方乘 2^衰步，不得超过 (首方 × 格尺²)^12。
    pub(crate) fn 立成整码(&self, 衰步: usize, 格尺: u128) -> Result<u128, String> {
        if !self.点 {
            return Err("立成独算须从定数起".into());
        }
        let 目标 = self.下.乘(格尺).乘(格尺).自乘幂(12);
        let 母 = self.母.自乘幂(12).乘(1u128 << 衰步);
        let 合 = |n| !长数::从(n).自乘幂(24).乘长(&母).比(&目标).is_gt();
        let mut 上 = 格尺;
        while 合(上) {
            上 = 上.checked_mul(2).ok_or("立成独算超出整码范围")?;
        }
        Ok(crate::长数::最大合数(上, 合))
    }
    pub(crate) fn 是点(&self) -> bool {
        self.点
    }
    pub(crate) fn 下比(&self, 乙: &Self) -> std::cmp::Ordering {
        self.下.乘长(&乙.母).比(&乙.下.乘长(&self.母))
    }
    pub(crate) fn 上比(&self, 乙: &Self) -> std::cmp::Ordering {
        self.上.乘长(&乙.母).比(&乙.上.乘长(&self.母))
    }
    pub(crate) fn 十进(整: u128, 尾: &str, 留余: bool, 次: usize) -> Result<Self, String> {
        let mut 码 = 长数::从(整);
        let mut 母 = 长数::从(1);
        for 字 in 尾.chars() {
            let n = 数字(字).ok_or_else(|| format!("十进长数待核「{字}」"))?;
            码 = 码.乘(10).加小(n as u32);
            母 = 母.乘(10);
        }
        let 上 = if 留余 { 码.加小(1) } else { 码.clone() };
        Ok(Self {
            下: 码.自乘幂(次),
            上: 上.自乘幂(次),
            母: 母.自乘幂(次),
            点: !留余 || 次 == 0,
        })
    }
}
// 返回收紧下、上界的两条书据。上端同值时，开端比闭端限制更紧。
pub(crate) fn 交界(界: &[比界]) -> Option<(usize, usize, Option<比界>)> {
    let (mut 下, mut 上) = (0, 0);
    界.first()?;
    for (i, 项) in 界.iter().enumerate().skip(1) {
        if 项.下比(&界[下]).is_gt() {
            下 = i;
        }
        if 项.上比(&界[上]).then(项.点.cmp(&界[上].点)).is_lt() {
            上 = i;
        }
    }
    let (甲, 乙) = (&界[下], &界[上]);
    let 起 = 甲.下.乘长(&乙.母);
    let 末 = 乙.上.乘长(&甲.母);
    let 比 = 起.比(&末);
    let 交 = (比.is_lt() || (比.is_eq() && 乙.点)).then(|| 比界 {
        下: 起,
        上: 末,
        母: 甲.母.乘长(&乙.母),
        点: 比.is_eq(),
    });
    Some((下, 上, 交))
}
pub(crate) fn 共值(界: &[比界]) -> bool {
    let Some(候) = 界.iter().max_by(|甲, 乙| 甲.下比(乙)) else {
        return false;
    };
    界.iter().all(|乙| {
        let 比 = 候.下.乘长(&乙.母).比(&乙.上.乘长(&候.母));
        比.is_lt() || (比.is_eq() && 乙.点)
    })
}
pub(crate) fn 约数(子: u128, 母: u128) -> String {
    let (mut a, mut b) = (子, 母);
    while b != 0 {
        (a, b) = (b, a % b);
    }
    if 母 == a {
        (子 / a).to_string()
    } else {
        format!("{}/{}", 子 / a, 母 / a)
    }
}
#[cfg(test)]
mod 复验 {
    use super::*;
    #[test]
    fn 半尘与缺位() {
        for (字, 下, 宽) in [
            ("二十八分", 28 * 每分, 0),
            ("一十二分半", 每分 * 25 / 2, 0),
            ("一纖", 20, 20),
            ("一塵", 2, 2),
            ("一塵半", 3, 0),
            ("一厘○○○○○", 每分 / 10, 20),
        ] {
            let 界 = 读度数(字).unwrap();
            assert_eq!((界.下, 界.上 - 界.下), (下, 宽), "{字}");
        }
        for 字 in [
            "",
            "○十寸",
            "三分五毫",
            "一絲五線",
            "十塵○",
            "五分半半",
            "五分二十厘",
        ] {
            assert!(读度数(字).is_err(), "{字}");
        }
    }
    #[test]
    fn 点可落下界而不可落上界() {
        let 区 = 刊界 { 下: 20, 上: 40 };
        let 点 = |n| 刊界 { 下: n, 上: n }.换(1, &[], &[]);
        assert!(共值(&[区.换(1, &[2], &[4]), 点(10)]));
        assert!(!共值(&[区.换(1, &[2], &[4]), 点(20)]));
        assert!(!共值(&[点(1), 点(2)]));
    }
}
