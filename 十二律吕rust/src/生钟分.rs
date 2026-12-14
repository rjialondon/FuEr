use crate::{
    三黍::逐位长,
    刊数::{律, 数字, 算例数, 连文},
    密率::两表刊数,
    起度::比,
};
use std::fmt::Write;
pub(crate) type 结果<T> = Result<T, String>;
const 辰: [char; 12] = [
    '子', '醜', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥',
];
pub(crate) fn 生序(i: usize) -> &'static str {
    律[7 * i % 12]
}

#[derive(Clone, Copy)]
pub(crate) struct 卷段<'a> {
    pub(crate) 余: &'a str,
    末: usize,
    行尾: &'a [usize],
}
impl<'a> 卷段<'a> {
    pub(crate) fn 全(文: &'a str, 行尾: &'a [usize]) -> Self {
        Self {
            余: 文,
            末: 文.len(),
            行尾,
        }
    }
    pub(crate) fn 新(文: &'a str, 行尾: &'a [usize], 首: &str, 尾: &str) -> 结果<Self> {
        let 起 = 文.find(首).ok_or_else(|| format!("缺卷首「{首}」"))? + 首.len();
        let (余, _) = 文[起..]
            .split_once(尾)
            .ok_or_else(|| format!("缺卷尾「{尾}」"))?;
        Ok(Self {
            余,
            末: 起 + 余.len(),
            行尾,
        })
    }
    pub(crate) fn 四(文: &'a str, 行尾: &'a [usize]) -> 结果<Self> {
        Self::新(文, 行尾, "## 律吕精义·内篇卷四", "## 律吕精义·内篇卷五")
    }
    pub(crate) fn 行(&self) -> usize {
        self.行尾
            .partition_point(|&界| 界 <= self.末 - self.余.len())
            + 1
    }
    pub(crate) fn 须(&mut self, 字: &str) -> 结果<()> {
        self.余 = self
            .余
            .strip_prefix(字)
            .ok_or_else(|| format!("L{} 原句应见「{字}」", self.行()))?;
        Ok(())
    }
    pub(crate) fn 寻(&mut self, 字: &str) -> 结果<()> {
        let 位 = self
            .余
            .find(字)
            .ok_or_else(|| format!("L{} 缺「{字}」", self.行()))?;
        self.余 = &self.余[位..];
        Ok(())
    }
    pub(crate) fn 至(&mut self, 字: &str) -> 结果<&'a str> {
        let (前, 余) = self
            .余
            .split_once(字)
            .ok_or_else(|| format!("L{} 缺「{字}」", self.行()))?;
        self.余 = 余;
        Ok(前)
    }
    pub(crate) fn 截至(mut self, 界: &str) -> 结果<Self> {
        let 前 = self
            .余
            .split_once(界)
            .ok_or_else(|| format!("L{} 缺「{界}」", self.行()))?
            .0;
        self.末 -= self.余.len() - 前.len();
        self.余 = 前;
        Ok(self)
    }
    pub(crate) fn 数字串(&mut self) -> 结果<&'a str> {
        let 末 = self
            .余
            .find(|字: char| 数字(字).is_none() && !"十百千萬".contains(字))
            .unwrap_or(self.余.len());
        if 末 == 0 {
            return Err(format!("L{} 缺数词", self.行()));
        }
        let (词, 余) = self.余.split_at(末);
        self.余 = 余;
        Ok(词)
    }
    pub(crate) fn 数(&mut self, 尾: &str) -> 结果<i128> {
        let 词 = self.数字串()?;
        self.须(尾)?;
        if 词 == "百" {
            Ok(100)
        } else {
            算例数(词)
        }
    }
}

// 每条起题必须在本卷各出现一次。卷四也有许多别的「橫黍」「縱黍」。
fn 分段起数(卷: 卷段, 黍: &str, 接: &str, 尾: &str) -> 结果<(i128, i128)> {
    let mut 所得 = None;
    for (i, _) in 卷.余.match_indices(黍) {
        let mut 读 = 卷;
        读.余 = &卷.余[i + 黍.len()..];
        let Ok(字) = 读.数字串() else { continue };
        if !读.余.starts_with(接) {
            continue;
        }
        读.须(接)?;
        if 黍 == "橫黍" {
            let mut 列 = 读.余.chars();
            列.next().ok_or("横黍缺法名")?;
            读.余 = 列.as_str();
            读.须("法算黃鍾長")?;
        }
        let 对 = (if 字 == "百" { 100 } else { 算例数(字)? }, 读.数(尾)?);
        if 所得.replace(对).is_some() {
            return Err(format!("L{} {黍}起题重出", 读.行()));
        }
    }
    所得.ok_or_else(|| format!("{黍}缺「{接}」起题"))
}
fn 核四法(卷: 卷段, 单: &mut String) -> 结果<(i128, bool)> {
    let mut 读 = 卷;
    读.寻("古人算律有四種法：")?;
    let 行 = 读.行();
    读.须("古人算律有四種法：")?;
    let mut 三数 = |首, 尾| -> 结果<[i128; 3]> {
        读.须(首)?;
        Ok([读.数("寸，每寸")?, 读.数("分，共計")?, 读.数(尾)?])
    };
    let [横寸, 横分, 横总] = 三数("其一以黃鍾為", "分；")?;
    let [斜寸, 斜分, 斜总] = 三数("其二以黃鍾為", "分；")?;
    读.须("其三以黃鍾為")?;
    let (纵寸, 纵余, 不作) = (读.数("寸")?, 读.数("分，不作")?, 读.数("寸；")?);
    读.须("其四以黃鍾為")?;
    let (命寸, 命分, 命总) = (读.数("寸，每寸")?, 读.数("分，共計")?, 读.数("分。")?);
    读.须("其一出太史公")?;
    let 横 = 分段起数(读, "橫黍", "分律依", "寸")?;
    let 斜 = 分段起数(读, "斜黍", "分律依舊法算黃鍾長", "寸")?;
    let 纵 = 分段起数(读, "縱黍", "分律依舊法算【不作", "寸】")?;
    let 命 = 分段起数(读, "縱黍", "分律依舊法算【命作", "寸】")?;
    let 题 = "但載乘除所得之數。黃鍾長";
    if 读.余.matches(题).count() != 1 {
        return Err("纵黍首长缺句或重出".into());
    }
    读.至(题)?;
    let 实长 = (读.数("寸")?, 读.数("分舊法置黃鍾為實")?);
    let 各 = [
        横 == (横总, 横寸) && 横 == (100, 10) && 横寸 * 横分 == 横总,
        斜 == (斜总, 斜寸) && 斜 == (90, 9) && 斜寸 * 斜分 == 斜总,
        实长 == (纵寸, 纵余) && 纵 == (10 * 纵寸 + 纵余, 不作) && 纵 == (81, 9),
        命 == (命总, 命寸) && 命 == (81, 9) && 命寸 * 命分 == 命总,
    ];
    for (合, 名) in 各
        .iter()
        .zip(["横黍十寸", "斜黍九寸", "纵黍八寸一分", "纵黍命九寸"])
    {
        if !合 {
            writeln!(单, "L{行} {名} 总题与分段起数有差").unwrap();
        }
    }
    let 数 = 各.iter().filter(|&&合| 合).count();
    writeln!(单, "L{行} 四法尺制对卷四分段起数 {数}/4").unwrap();
    Ok((横寸, 数 == 4))
}

#[derive(Clone, Copy)]
struct 分题<'a> {
    母字: &'a str,
    子字: &'a str,
    母: i128,
    子: i128,
    行: usize,
}
fn 读分题<'a>(读: &mut 卷段<'a>, i: usize) -> 结果<分题<'a>> {
    let 行 = 读.行();
    读.须(&辰[i].to_string())?;
    let 母字 = 读.数字串()?;
    读.须("分")?;
    let 子字 = if i == 0 { "一" } else { 读.数字串()? };
    Ok(分题 {
        母字,
        子字,
        母: 算例数(母字)?,
        子: 算例数(子字)?,
        行,
    })
}
pub(crate) struct 生钟<'a> {
    各分: Vec<分题<'a>>,
    pub(crate) 正寸: Vec<比>,
    pub(crate) 合: bool,
}
pub(crate) fn 本卷<'a>(卷: 卷段<'a>, 单: &mut String) -> 结果<生钟<'a>> {
    let (尺寸, mut 合) = 核四法(卷, 单)?;
    let mut 读 = 卷;
    读.至("其一出太史公《律書》《生鍾分》。")?;
    读.寻("子一分【分字去聲。")?;
    let 首 = 读分题(&mut 读, 0)?;
    if 首.母字 != "一" {
        return Err("卷四黄钟须为子一分".into());
    }
    读.须(
        "【分字去聲。每條大經分字皆同。】子，即黃鍾也。一分者，總為一段也，即是夏尺之一尺也。",
    )?;
    读.至("此皆古人命黃鍾為一尺之明證也。")?;
    let mut 各分 = vec![首];
    let mut 正寸 = vec![尺寸.into()];
    let (mut 母, mut 子, mut 分合, mut 长合, mut 半数) = (1, 1, 1, 0, 0);
    let mut 附 = String::new();
    for (i, &辰字) in 辰.iter().enumerate().skip(1) {
        let 名 = 生序(i);
        let 题 = 读分题(&mut 读, i)?;
        let 行 = 题.行;
        读.须(&format!(
            "{辰字}{}{名}",
            if i % 2 == 1 { "指" } else { "即" }
        ))?;
        if i <= 2 {
            读.须("，其長乃一尺中")?;
            let 重 = [
                读.数("分之")?,
                读.数("。算法：置一尺為實，以")?,
                读.数("乘之，以")?,
                读.数("除之，得")?,
            ];
            if 重 != [题.母, 题.子, 题.子, 题.母] {
                writeln!(单, "L{行} {名} 分题、重述与乘除句有差").unwrap();
                合 = false;
            }
        } else {
            读.须("，依法乘除，得")?;
        }
        读.须(名)?;
        let 半 = 读.余.starts_with("半律");
        读.须(if 半 { "半律，長" } else { "正律，長" })?;
        let 刊 = 逐位长(读.至("。")?, "寸分厘毫絲忽微纖")?;
        if 半 != 读.余.starts_with("求正律則倍之。") {
            return Err(format!("L{行} {名}倍长句待核"));
        }
        if 半 {
            读.须("求正律則倍之。")?;
        }
        母 *= 3;
        子 *= if i % 2 == 1 { 2 } else { 4 };
        let 题合 = 题.子 == 子 && 题.母 == 母;
        let 初寸 = 比::新(尺寸 * 题.子, 题.母);
        let 纤子 = 初寸.0 * 10_000_000;
        let 值合 = 纤子 / 初寸.1 == 刊;
        let 位合 = 半 == matches!(辰字, '未' | '酉' | '亥');
        分合 += usize::from(题合);
        长合 += usize::from(值合);
        半数 += usize::from(半);
        if !(题合 && 值合 && 位合) {
            writeln!(
                单,
                "L{行} {辰字} {名} 刊分 {}/{} 对递推 {子}/{母}，书长{}，正半位{}",
                题.子,
                题.母,
                判(值合),
                判(位合)
            )
            .unwrap();
            合 = false;
        }
        if 半 {
            let 余纤 = 比::新(纤子 % 初寸.1, 初寸.1);
            writeln!(
                附,
                "附算 {辰字} {名} 半律纤下余 {余纤}，全商倍正后舍纤减刊长倍正 {} 纤",
                2 * 纤子 / 初寸.1 - 2 * 刊
            )
            .unwrap();
        }
        正寸.push(初寸.倍(if 半 { 2 } else { 1 }));
        各分.push(题);
        if i == 2 {
            读.须("下文仿此，故不細解。")?;
        }
    }
    读.须("陽律即本位，故曰即某；陰呂指其衝，故曰指某未、酉、亥三位，所得加一倍。")?;
    writeln!(
        单,
        "生钟分：含黄钟起数，十二辰分数 {分合}/12，算例书长 {长合}/11，半律倍为正律 {半数} 处"
    )
    .unwrap();
    单.push_str(&附);
    Ok(生钟 {
        各分, 正寸, 合
    })
}
fn 判(合: bool) -> &'static str {
    if 合 {
        "合"
    } else {
        "有差"
    }
}
fn 核横表(mut 读: 卷段, 正寸: &[比], 正率: [u64; 12], 单: &mut String) -> 结果<bool> {
    读.至("參校同異云耳。舊法黃鍾長")?;
    let mut 计 = [0; 2];
    for (i, 数) in 计.iter_mut().enumerate() {
        if i == 1 {
            读.须("其二出京房律準及《後漢志》。新法")?;
        }
        读.须("十寸【整一百分】")?;
        *数 = usize::from(if i == 0 {
            正寸[0] == 10.into()
        } else {
            正率[0] == 1_000_000_000
        });
        for (j, 长) in 正寸.iter().enumerate().skip(1) {
            let (行, 名) = (读.行(), 生序(j));
            if i == 0 {
                读.须(&format!("{名}長"))?;
            }
            let 刊 = 逐位长(读.至("【有奇】")?, "寸分厘毫")?;
            let 算 = if i == 0 {
                *长
            } else {
                比::新(正率[7 * j % 12].into(), 100_000_000)
            };
            let 余 = 算.0 * 1000 - 刊 * 算.1;
            if 余 > 0 && 余 < 算.1 {
                *数 += 1;
            } else {
                writeln!(
                    单,
                    "L{行} {}表 {名} 载 {刊} 毫，算 {算} 寸",
                    if i == 0 { "旧" } else { "新" }
                )
                .unwrap();
            }
        }
    }
    读.须("舊法黃鍾長九寸")?;
    writeln!(单, "十寸横黍至毫：旧表 {}/12，新表 {}/12", 计[0], 计[1]).unwrap();
    Ok(计 == [12, 12])
}
fn 核引分(文: &str, 行尾: &[usize], 表: &生钟, 单: &mut String) -> 结果<bool> {
    let mut 读 = 卷段::新(文, 行尾, "## 律吕精义·内篇卷十", "## 律吕精义·外篇卷一")?;
    读.至("有以黃鍾之長均作十寸而寸皆十分者")?;
    读.至("一黍之橫廣命為一分，")?;
    let 寸分 = 读.数("分為一寸，")?;
    let 尺寸 = 读.数("寸共計")?;
    let 计分 = 读.数("分，是為一尺。《史記》《律書》《生鍾分》曰：「")?;
    let 尺合 = 尺寸 == 10 && 寸分 == 10 && 计分 == 尺寸 * 寸分;
    let (mut 原合, mut 商合, mut 寸合, mut 异写) = (0, 0, 0, 0);
    for (i, 原) in 表.各分.iter().enumerate() {
        let 辰字 = 辰[i];
        let 引 = 读分题(&mut 读, i)?;
        if i == 0 && 引.母字 != "一" {
            return Err("卷十引文须从子一分起".into());
        }
        读.须(if i == 11 { "。」" } else { "，" })?;
        let 同数 = (原.母, 原.子) == (引.母, 引.子);
        let 同商 = 比::新(原.子, 原.母) == 比::新(引.子, 引.母);
        let 寸 = 比::新(引.子 * 尺寸, 引.母).倍(if matches!(辰字, '未' | '酉' | '亥') {
            2
        } else {
            1
        });
        let 正 = 表.正寸[i];
        let 同寸 = 寸 == 正;
        原合 += usize::from(同数);
        商合 += usize::from(同商);
        寸合 += usize::from(同寸);
        if !(同数 && 同商 && 同寸) {
            writeln!(
                单,
                "L{} 卷十{辰字} {}/{} 对卷四 L{} {}/{}，分值{}，折正律 {寸} 对 {正} 寸{}",
                引.行,
                引.子,
                引.母,
                原.行,
                原.子,
                原.母,
                判(同商),
                判(同寸)
            )
            .unwrap();
        } else if (引.母字, 引.子字) != (原.母字, 原.子字) {
            异写 += 1;
            writeln!(
                单,
                "{辰字} 同数异写，卷四「{}分{}」，卷十「{}分{}」",
                原.母字, 原.子字, 引.母字, 引.子字
            )
            .unwrap();
        }
    }
    writeln!(单,"审度横黍 {尺寸} 寸，每寸 {寸分} 分，书计 {计分} 分{}。生钟分两卷原分子母 {原合}/12，分值 {商合}/12，折卷四正律 {寸合}/12，同数异写 {异写} 项",判(尺合)).unwrap();
    Ok(尺合 && [原合, 商合, 寸合] == [12; 3])
}
pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 行尾) = 连文(正文);
    let 卷 = 卷段::四(&文, &行尾)?;
    let mut 单 = String::new();
    let 表 = 本卷(卷, &mut 单)?;
    let (_, 正率) = 两表刊数(&文)?;
    let 横合 = 核横表(卷, &表.正寸, 正率, &mut 单)?;
    let 引合 = 核引分(&文, &行尾, &表, &mut 单)?;
    Ok((单, 表.合 && 横合 && 引合))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");

    #[test]
    fn 半律倍正的舍尾顺序() {
        let (单, 合) = 核书(原).unwrap();
        assert!(合 && 单.contains("同数异写 5 项"));
        assert_eq!(单.matches("减刊长倍正 1 纤").count(), 3);
        let (单, 合) = 核书(&原.replacen(
            "四寸六分八厘二毫二絲一忽三微○。",
            "四寸六分八厘二毫二絲一忽三微一纖。",
            1,
        ))
        .unwrap();
        assert!(!合 && 单.contains("减刊长倍正 -1 纤") && 单.contains("算例书长 10/11"));
    }

    #[test]
    fn 等值分数仍核原分子母() {
        let (单, 合) = 核书(&原.replacen("子一分，醜三分二", "子一分，醜六分四", 1)).unwrap();
        assert!(!合 && 单.contains("原分子母 11/12，分值 12/12，折卷四正律 12/12"));
        assert!(核书(&原.replacen("求正律則倍之。申", "申", 1)).is_err());
    }
}
