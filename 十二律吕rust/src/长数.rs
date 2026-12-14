// 每字三十二位，低位在前。乘积保留全长，比较前不取整。
use std::cmp::Ordering;
#[derive(Clone)]
pub(crate) struct 长数(Vec<u32>);

impl 长数 {
    pub(crate) fn 从(mut 数: u128) -> Self {
        let mut 字列 = vec![数 as u32];
        数 >>= 32;
        while 数 > 0 {
            字列.push(数 as u32);
            数 >>= 32;
        }
        Self(字列)
    }
    pub(crate) fn 乘(&self, 数: u128) -> Self {
        if 数 > (u128::MAX >> 32) {
            return self.乘长(&Self::从(数));
        }
        if 数 == 0 {
            return Self(vec![0]);
        }
        let mut 进 = 0;
        let mut 位列 = Vec::with_capacity(self.0.len() + 3);
        for &位 in &self.0 {
            let 积 = u128::from(位) * 数 + 进;
            位列.push(积 as u32);
            进 = 积 >> 32;
        }
        while 进 > 0 {
            位列.push(进 as u32);
            进 >>= 32;
        }
        Self(位列)
    }
    pub(crate) fn 加小(&self, 数: u32) -> Self {
        let mut 和 = self.0.clone();
        let mut 进 = u64::from(数);
        for 字 in &mut 和 {
            if 进 == 0 {
                break;
            }
            let 值 = u64::from(*字) + 进;
            *字 = 值 as u32;
            进 = 值 >> 32;
        }
        if 进 > 0 {
            和.push(进 as u32);
        }
        Self(和)
    }

    // 给取近下界用，零的下界仍取零。
    pub(crate) fn 减一(&self) -> Self {
        if self.0 == [0] {
            return Self::从(0);
        }
        let mut 字列 = self.0.clone();
        for 字 in &mut 字列 {
            let (值, 借) = 字.overflowing_sub(1);
            *字 = 值;
            if !借 {
                break;
            }
        }
        Self::去高零(字列)
    }

    fn 去高零(mut 字列: Vec<u32>) -> Self {
        while 字列.len() > 1 && 字列.last() == Some(&0) {
            字列.pop();
        }
        Self(字列)
    }

    pub(crate) fn 乘长(&self, 乙: &Self) -> Self {
        let mut 积 = vec![0_u32; self.0.len() + 乙.0.len()];
        for (i, &甲字) in self.0.iter().enumerate() {
            let mut 进 = 0_u64;
            for (j, &乙字) in 乙.0.iter().enumerate() {
                let 值 = u64::from(甲字) * u64::from(乙字) + u64::from(积[i + j]) + 进;
                积[i + j] = 值 as u32;
                进 = 值 >> 32;
            }
            积[i + 乙.0.len()] = 进 as u32;
        }
        Self::去高零(积)
    }
    pub(crate) fn 自乘幂(&self, 次: usize) -> Self {
        (0..次).fold(Self::从(1), |积, _| 积.乘长(self))
    }
    pub(crate) fn 进十位(&self, 位: usize) -> Self {
        let mut 值 = self.clone();
        for _ in 0..位 / 24 {
            值 = 值.乘(10_u128.pow(24));
        }
        值.乘(10_u128.pow((位 % 24) as u32))
    }
    pub(crate) fn 比(&self, 乙: &Self) -> Ordering {
        self.0
            .len()
            .cmp(&乙.0.len())
            .then_with(|| self.0.iter().rev().cmp(乙.0.iter().rev()))
    }
}

// 调用处给出不成立的上界；0 成立。求最大的成立整数。
pub(crate) fn 最大合数(mut 上: u128, 合: impl Fn(u128) -> bool) -> u128 {
    let mut 下 = 0;
    while 上 - 下 > 1 {
        let 中 = 下 + (上 - 下) / 2;
        if 合(中) {
            下 = 中;
        } else {
            上 = 中;
        }
    }
    下
}

fn 十二次幂(数: u128, 步: usize) -> 长数 {
    (0..12).fold(长数::从(1 << 步), |积, _| 积.乘(数))
}
pub(crate) fn 独算(基: u128) -> [u128; 12] {
    let 目标 = 十二次幂(基, 0);
    std::array::from_fn(|步| 最大合数(基 + 1, |中| !十二次幂(中, 步).比(&目标).is_gt()))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    #[test]
    fn 十二次根舍尾两边() {
        for 基 in [1_u128, 2, 16, 80, 1000] {
            for (步, 数) in 独算(基).into_iter().enumerate() {
                assert!((数.pow(12) << 步) <= 基.pow(12));
                assert!(((数 + 1).pow(12) << 步) > 基.pow(12));
            }
        }
    }
    #[test]
    fn 连乘进位与零值() {
        let x = 10_u128.pow(24);
        let a = 长数::从(1 << 32).乘(x);
        let b = 长数::从(x).乘(1 << 32);
        assert_eq!(a.比(&b), Ordering::Equal);
        assert_eq!(a.乘(0).比(&长数::从(0)), Ordering::Equal);
        assert_eq!(a.乘(x).比(&b.乘(x - 1)), Ordering::Greater);
    }
}

#[cfg(test)]
mod 复验长乘 {
    use super::*;
    #[test]
    fn 全字进位与连借() {
        let 满 = 长数::从(u128::MAX >> 32);
        let 一 = 长数::从(1);
        let 满四字 = 长数::从(u128::MAX);
        let 两字界 = 1_u128 << 64;
        assert!(一.乘(两字界).乘(两字界).减一().比(&满四字).is_eq());
        assert!(一.乘(u128::MAX).比(&满四字).is_eq());
        let 幂 = 一.乘(1_u128 << 64).乘(1_u128 << 32);
        assert!(满.加小(1).比(&幂).is_eq());
        assert!(幂.减一().比(&满).is_eq());
        assert!(满.乘长(&满).比(&满.乘(u128::MAX >> 32)).is_eq());
        assert!(满.乘长(&长数::从(0)).比(&长数::从(0)).is_eq());
        assert!(一.进十位(100).比(&一.进十位(25).自乘幂(4)).is_eq());
    }
}
