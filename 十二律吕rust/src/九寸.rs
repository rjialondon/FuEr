use crate::{
    三黍::书长,
    刊数::{切段, 律, 数字, 算例数, 连文},
    密率::正率,
};
use std::fmt::Write;
type 结果<T> = Result<T, String>;
const 亿: i128 = 100_000_000;
const 十亿: i128 = 10 * 亿;
const 十尺: i128 = 81_000_000;
const 九尺: i128 = 9_i128.pow(8);
const 八位: [char; 8] = ['寸', '分', '厘', '毫', '絲', '忽', '微', '纖'];
pub(crate) const 纵首: &str = "縱黍八十一分律，依新法算。黃鍾長八寸一分";
pub(crate) const 收题: &str =
    "以上斜黍九十分律，及縱黍八十一分律，各具四法。今載其一，餘三法皆仿此，故不悉載。";
struct 读卷<'a> {
    余: &'a str,
    末: usize,
    行尾: &'a [usize],
}
impl<'a> 读卷<'a> {
    fn 行(&self) -> usize {
        self.行尾
            .partition_point(|&末| 末 <= self.末 - self.余.len())
            + 1
    }
    fn 须(&mut self, 字: &str) -> 结果<()> {
        self.余 = self
            .余
            .strip_prefix(字)
            .ok_or_else(|| format!("L{} 九寸原句应有「{字}」", self.行()))?;
        Ok(())
    }
    fn 至(&mut self, 字: &str) -> 结果<&'a str> {
        let (前, 余) = self
            .余
            .split_once(字)
            .ok_or_else(|| format!("L{} 九寸缺「{字}」", self.行()))?;
        self.余 = 余;
        Ok(前)
    }
    fn 单位(&mut self, 名: char, 省零: bool) -> 结果<i128> {
        let mut 列 = self.余.chars();
        let 位 = 列
            .next()
            .and_then(数字)
            .filter(|&n| n < 9)
            .ok_or_else(|| format!("L{} 九进位数字须为○至八", self.行()))?;
        self.余 = 列.as_str();
        if let Some(后) = self.余.strip_prefix(名) {
            self.余 = 后;
        } else if 位 != 0 || !省零 {
            return Err(format!("L{} 九进位缺{名}位", self.行()));
        }
        Ok(位)
    }
    fn 八位(&mut self, 省零: bool) -> 结果<[i128; 8]> {
        let mut 列 = [0; 8];
        for (位, 名) in 列.iter_mut().zip(八位) {
            self.余 = self.余.trim_start_matches(' ');
            *位 = self.单位(名, 省零)?;
        }
        Ok(列)
    }
}

// 每回只把上回余数乘九，商占当前一位；整黄钟的九寸另以整量计算。
fn 九因(mut 余: i128) -> ([i128; 8], i128) {
    let 列 = std::array::from_fn(|_| {
        let 积 = 余 * 9;
        余 = 积 % 十亿;
        积 / 十亿
    });
    (列, 余)
}
fn 合位(列: &[i128; 8], 底: i128) -> i128 {
    列.iter().fold(0, |和, 字| 和 * 底 + 字)
}
// 八位总句只给出舍尾区间。求能落入本格的最小、最大整数置率。
fn 置率两界(九纤: i128) -> (i128, i128) {
    (
        (九纤 * 十亿 + 九尺 - 1) / 九尺,
        ((九纤 + 1) * 十亿 - 1) / 九尺,
    )
}
fn 两尺相容(十纤: i128, 九纤: i128) -> bool {
    十纤 * 九尺 < (九纤 + 1) * 十尺 && 九纤 * 十尺 < (十纤 + 1) * 九尺
}
fn 余字(分子: i128) -> String {
    let (mut a, mut b) = (分子, 十亿);
    while b != 0 {
        (a, b) = (b, a % b);
    }
    if a == 十亿 {
        (分子 / a).to_string()
    } else {
        format!("{}/{}", 分子 / a, 十亿 / a)
    }
}
fn 判(合: bool) -> &'static str {
    if 合 {
        "合"
    } else {
        "有差"
    }
}

pub(crate) struct 十进表 {
    pub(crate) 刊: [i128; 12],
    pub(crate) 合: usize,
}
pub(crate) fn 纵黍退位(
    文: &str,
    行尾: &[usize],
    表: &[i128; 12],
    单: &mut String,
) -> 结果<十进表> {
    let 段 = 切段(文, 纵首, 收题)?;
    let 首 = 文.find(纵首).unwrap() + 纵首.len();
    let mut 位 = 首;
    let mut 表刊 = 十进表 {
        刊: [0; 12], 合: 0
    };
    let mut 折半数 = 0;
    let 例: Vec<_> = 段
        .strip_prefix("新法置")
        .ok_or("纵黍缺新法置")?
        .split("新法置")
        .collect();
    if 例.len() != 12 {
        return Err(format!("纵黍十进应有十二例，读得{}", 例.len()));
    }
    for (i, 句) in 例.into_iter().enumerate() {
        let 行 = 行尾.partition_point(|&末| 末 <= 位) + 1;
        位 += 句.len() + "新法置".len();
        let (起, 至) = (i * 7 % 12, (i + 1) * 7 % 12);
        let 读 = || -> 结果<_> {
            let (起名, 句) = 句.split_once("之率").ok_or("缺起律")?;
            let (置, 句) = 句.split_once("，以").ok_or("缺置率")?;
            let (乘, 句) = 句.split_once("乘之，").ok_or("缺乘数")?;
            let (半, 句) = 句.strip_prefix("折半").map_or((false, 句), |余| (true, 余));
            let 句 = 句.strip_prefix("退位為實，").ok_or("缺退位为实")?;
            let (除, 句) = 句.split_once("除之，所得億約為寸，得").ok_or("缺除数")?;
            let (得, 题) = 句.split_once('。').ok_or("缺所得律")?;
            let (名, 长) = 题.split_once('長').ok_or("缺刊长")?;
            Ok((
                起名,
                算例数(置)?,
                算例数(乘)?,
                半,
                算例数(除)?,
                得,
                名,
                书长(长, 至 == 0)?,
            ))
        };
        let (起名, 置, 乘, 半, 除, 得, 名, 长) = 读().map_err(|错| format!("L{行} 纵黍：{错}"))?;
        let 须半 = 起 < 至;
        let 分母 = 100 * 除 * if 半 { 2 } else { 1 };
        let 积 = 置 * 乘;
        let 长合 = 积 / 分母 == 长 && (至 != 0 || 积 % 分母 == 0);
        表刊.刊[至] = 长;
        折半数 += usize::from(半);
        if 起名 == 律[起]
            && 得 == 律[至]
            && 名 == 律[至]
            && 置 == 表[起]
            && 乘 == 81 * 亿
            && 半 == 须半
            && 除 == 表[5]
            && 长合
        {
            表刊.合 += 1;
        } else {
            writeln!(
                单,
                "L{行} 纵黍 {}生{} 本句置率、乘除、律名或书长有差",
                律[起], 律[至]
            )
            .unwrap();
        }
    }
    writeln!(
        单,
        "纵黍其一原文逐句核置率、折半退位、乘除与刊长 {}/12",
        表刊.合
    )
    .unwrap();
    writeln!(单, "纵黍八十一分：{}/12 合，折半退位 {折半数} 次", 表刊.合).unwrap();
    Ok(表刊)
}
fn 读例曰(卷: &mut 读卷) -> 结果<()> {
    卷.须("例曰：此法每寸九分，每分九厘，每厘九毫，每毫九絲，每絲九忽，每忽九微，每微九纖。皆以九為法，故與十不同。")?;
    卷.须("算盤首位為寸位，第二位為分位，第三位為厘位，第四位為毫位，第五位為絲位，第六位為忽位，第七位微位，第八位為纖位。")?;
    for (i, 名) in 八位.iter().enumerate() {
        let 起 = if i == 0 { "初" } else { "，又" };
        卷.须(&format!("{起}九因至{名}位住"))?;
    }
    卷.须("。雲至分位者，不許至寸位，雲至厘位者，不許至分位。餘仿此。")
}

pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 行尾) = 连文(正文);
    let 表 = 正率(&文)?;
    let mut 单 = String::new();
    let 十表 = 纵黍退位(&文, &行尾, &表, &mut 单)?;
    let 首 = format!("{收题}縱黍八十一分作九寸律，依新法算。");
    let 段 = 切段(&文, &首, "謹按：約十為九主意")?;
    let mut 卷 = 读卷 {
        余: 段,
        末: 文.find(&首).unwrap() + 首.len() + 段.len(),
        行尾: &行尾,
    };
    读例曰(&mut 卷)?;
    卷.须("黃鍾長九寸新法置黃鍾之率")?;
    let 黄率 = 算例数(卷.至("為實，九因至寸位住，得")?)?;
    let 寸 = 算例数(卷.至("寸，為黃鍾。")?)?;
    let 黄合 = 黄率 == 表[0] && 黄率 * 9 == 寸 * 十亿 && 寸 == 9;
    let mut 两尺合 = usize::from(黄合 && 十表.刊[0] == 十尺);
    let mut 还率合 = 0;
    let (mut 步合, mut 题合, mut 总合, mut 率合, mut 名合) = (0, 0, 0, 0, 0);
    for (i, &律名) in 律.iter().enumerate().skip(1) {
        let 题行 = 卷.行();
        let 题名 = 卷.至("長")?;
        if 题名 == 律名 {
            名合 += 1;
        } else {
            writeln!(单, "L{题行} 题名「{题名}」，算句所列「{律名}」").unwrap();
        }
        let 题长 = 卷.八位(true)?;
        let 行 = 卷.行();
        卷.须(&format!("新法置{律名}之率"))?;
        let 置 = 算例数(卷.至("為實，")?)?;
        率合 += usize::from(置 == 表[i]);
        let (列, 余) = 九因(置);
        for (j, 名) in 八位.into_iter().enumerate() {
            if j > 0 {
                if 卷.余.starts_with('；') {
                    卷.须("；")?;
                } else {
                    卷.须("，")?;
                }
            }
            let 起 = if j == 0 { "初" } else { "又" };
            卷.须(&format!("{起}九因至{名}位住，得"))?;
            let 载 = 卷.单位(名, false)?;
            if 载 == 列[j] {
                步合 += 1;
            } else {
                writeln!(单, "L{行} {律名} 九因至{名}算 {}，书 {载}", 列[j]).unwrap();
            }
        }
        卷.须("。凡九因八遍，共得")?;
        let 总长 = 卷.八位(false)?;
        卷.须(&format!("，為{律名}。"))?;
        题合 += usize::from(列 == 题长);
        总合 += usize::from(列 == 总长);
        if 列 != 题长 || 列 != 总长 || 置 != 表[i] {
            writeln!(单, "L{行} {律名} 九因题长、总句或置率待核").unwrap();
        }
        let 书纤 = 合位(&总长, 9);
        if 两尺相容(十表.刊[i], 书纤) {
            两尺合 += 1;
        } else {
            writeln!(单, "L{行} {律名} 两种书长同归黄钟，末位区间无交").unwrap();
        }
        writeln!(单, "L{行} {律名} 纤以下余 {} 纤", 余字(余)).unwrap();
        let (下, 上) = 置率两界(书纤);
        let 同表 = 书纤 * 十亿 + 余 == 表[i] * 九尺;
        还率合 += usize::from(同表);
        writeln!(
            单,
            "L{行} {律名} 八位总句可容整数置率 [{下},{上}]，加本句所算余数还正率表{}",
            判(同表)
        )
        .unwrap();
    }
    卷.须("黃鍾半律長")?;
    let 半题 = 卷.八位(true)?;
    卷.须("。新法置黃鍾半率")?;
    let 半率 = 算例数(卷.至("為實，八因九歸，億約為寸，得")?)?;
    let 半载 = 卷.八位(false)?;
    卷.须("，為黃鍾半律。")?;
    if !卷.余.is_empty() {
        return Err(format!("L{} 半律总句后有余字", 卷.行()));
    }
    let (半位, 余) = 九因(半率);
    let 半合 = 半率 * 2 == 表[0]
        && 半题 == 半位
        && 半载 == 半位
        && 合位(&半载, 10) == 半率 * 8 * 10_000_000 / (9 * 亿);
    let 已列 = 合位(&半位, 9);
    let 还元 = 2 * (已列 * 十亿 + 余) == 九尺 * 十亿;
    writeln!(单,"纵黍九寸：黄钟整寸{}，逐位九因 {步合}/88，题长 {题合}/11，总句 {总合}/11，置率对表 {率合}/11，题名 {名合}/11",判(黄合)).unwrap();
    writeln!(
        单,
        "黄钟半律：九进八位对题长、总句与八因九归字位{}，九因至纤余 {余}/{十亿} 纤",
        判(半合)
    )
    .unwrap();
    writeln!(
        单,
        "黄钟半律：已列 {已列} 纤，加余 {} 纤；倍之还整黄钟{}",
        余字(余),
        判(还元)
    )
    .unwrap();
    writeln!(单, "两种书长同归黄钟：整量或末位区间相容 {两尺合}/12").unwrap();
    writeln!(单, "八位总句加本句余数反核正率表 {还率合}/11").unwrap();
    Ok((
        单,
        还率合 == 11
            && 黄合
            && 半合
            && 还元
            && 两尺合 == 12
            && 十表.合 == 12
            && 步合 == 88
            && 题合 == 11
            && 总合 == 11
            && 率合 == 11
            && 名合 == 11,
    ))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    fn 校名() -> String {
        原.replacen("南昌長五寸三分一厘四毫", "南呂長五寸三分一厘四毫", 1)
    }
    #[test]
    fn 原刊与只换题名() {
        let (单, 合) = 核书(原).unwrap();
        assert!(!合 && 单.contains("L338 题名「南昌」") && 单.contains("题名 10/11"));
        assert!(
            单.contains("逐位九因 88/88，题长 11/11，总句 11/11，置率对表 11/11")
                && 单.contains("纤，加余 1/2 纤")
        );
        assert!(核书(&校名()).unwrap().1);
    }
    #[test]
    fn 位作九进与半纤还元() {
        let (列, 余) = 九因(十亿 / 2);
        assert_eq!(列, [4; 8]);
        assert_eq!(余, 十亿 / 2);
        assert_eq!(合位(&列, 10), 44_444_444);
        assert_eq!(2 * 合位(&列, 9) + 1, 九尺);
        assert!(两尺相容(十尺, 九尺));
        // 两端刚碰到的两格没有交集。
        assert!(!两尺相容(十尺 - 1, 九尺));
        assert!(!两尺相容(十尺, 九尺 - 1));
    }
    #[test]
    fn 十一律逐试两界内外() {
        let (文, _) = 连文(原);
        let 表 = 正率(&文).unwrap();
        for n in &表[1..] {
            let (数, 余) = 九因(*n);
            let (下, 上) = 置率两界(合位(&数, 9));
            assert!((下..=上).contains(n));
            assert_eq!(九因(下).0, 数);
            assert_eq!(九因(上).0, 数);
            assert_ne!(九因(下 - 1).0, 数);
            assert_ne!(九因(上 + 1).0, 数);
            assert_eq!(合位(&数, 9) * 十亿 + 余, n * 九尺);
        }
    }
    #[test]
    fn 八位未动余数已动() {
        let 原句 = "之率九億四千三百八十七萬四千三百一十二為實，初九因";
        let (单, 合) = 核书(&校名().replace(原句, &原句.replace("十二為實", "十三為實"))).unwrap();
        assert!(!合 && 单.contains("逐位九因 88/88，题长 11/11，总句 11/11，置率对表 10/11"));
        assert!(单.contains("八位总句加本句余数反核正率表 10/11"));
    }
    #[test]
    fn 逐位改字与分隔() {
        let 原句 = "得八寸；又九因至分位住，得四分";
        let (单, 合) = 核书(&校名().replacen(原句, &原句.replace("得四分", "得三分"), 1)).unwrap();
        assert!(!合 && 单.contains("九因至分算 4，书 3") && 单.contains("逐位九因 87/88"));
        for 后 in [
            "得九寸；又九因至分位住，得四分",
            "得八寸又九因至分位住，得四分",
        ] {
            assert!(核书(&校名().replacen(原句, 后, 1)).is_err());
        }
        assert!(
            核书(&校名().replacen(原句, &原句.replace("至分", "至\r\n分"), 1))
                .unwrap()
                .1
        );
    }
    #[test]
    fn 十进例另查乘数与折半() {
        let 句 = "之率十億，以八十一億乘之，折半退位";
        for 后 in [句.replace("八十一", "八十"), 句.replace("折半", "")] {
            let (单, 合) = 核书(&校名().replace(句, &后)).unwrap();
            assert!(
                !合 && 单.contains("纵黍八十一分：11/12")
                    && 单.contains("逐位九因 88/88")
                    && 单.contains("末位区间相容 12/12")
            );
        }
    }
    #[test]
    fn 算例亿万可读与乱位拒读() {
        for (文, 值) in [
            ("八十一億", 81 * 亿),
            ("十億", 十亿),
            ("○二", 2),
            ("八億九千○八十九萬八千七百一十八", 890898718),
        ] {
            assert_eq!(算例数(文).unwrap(), 值);
        }
        for 文 in [
            "",
            "萬",
            "○",
            "九億億",
            "二萬四億",
            "一百二千",
            "七萵",
            "一二",
            "九○百",
        ] {
            assert!(算例数(文).is_err(), "{文}");
        }
    }
}
