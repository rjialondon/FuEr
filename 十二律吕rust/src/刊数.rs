type 结果<T> = Result<T, String>;
const 数字表: &str = "○一二三四五六七八九";
pub(crate) fn 切段<'a>(文: &'a str, 首: &str, 尾: &str) -> 结果<&'a str> {
    let (_, 后) = 文.split_once(首).ok_or_else(|| format!("缺段首「{首}」"))?;
    后.split_once(尾)
        .map(|(段, _)| 段)
        .ok_or_else(|| format!("缺段尾「{尾}」"))
}
pub(crate) fn 数字(c: char) -> Option<i128> {
    数字表.chars().position(|位| 位 == c).map(|位| 位 as i128)
}
pub(crate) fn 一位(s: &str) -> Option<i128> {
    let mut 字列 = s.chars();
    let 数 = 数字(字列.next()?)?;
    字列.next().is_none().then_some(数)
}

pub(crate) fn 刊位组(头: i128, 尾: &str, 组名: &[Option<char>]) -> 结果<i128> {
    let 位列: Vec<_> = 尾
        .chars()
        .filter_map(|字| 数字(字).map(|数| (字, 数)))
        .collect();
    let (四位组, 余位) = 位列.as_chunks::<4>();
    if !余位.is_empty() || 四位组.len() != 组名.len() {
        return Err(format!("刊位应有{}位「{尾}」", 4 * 组名.len()));
    }
    let mut 原形 = String::new();
    let mut 数 = 头;
    for (组, &级名) in 四位组.iter().zip(组名) {
        let mut 四字 = String::new();
        for (&(字, 位), 名) in 组.iter().zip(["千", "百", "十", ""]) {
            四字.push(字);
            if 位 != 0 {
                四字.push_str(名);
            }
            数 = 数 * 10 + 位;
        }
        if let Some(级) = 级名 {
            let 界 = if 组.iter().all(|&(_, 位)| 位 == 0) {
                四字.len()
            } else {
                四字.trim_end_matches('○').len()
            };
            四字.insert(界, 级);
        }
        原形.push_str(&四字);
    }
    if 原形 != 尾 {
        return Err(format!("圈或位名有差「{尾}」"));
    }
    Ok(数)
}

pub(crate) const 律: [&str; 12] = [
    "黃鍾", "大呂", "太蔟", "夾鍾", "姑洗", "仲呂", "蕤賓", "林鍾", "夷則", "南呂", "無射", "應鍾",
];
pub(crate) fn 亿数(s: &str) -> 结果<i128> {
    let (首, 尾) = s
        .split_once('億')
        .ok_or_else(|| format!("亿数缺億位「{s}」"))?;
    let 头 = if 首 == "十" {
        10
    } else {
        一位(首)
            .filter(|数| *数 > 0)
            .ok_or_else(|| format!("亿位待核「{首}」"))?
    };
    if 尾.is_empty() {
        return Ok(头 * 100_000_000);
    }
    刊位组(头, 尾, &[Some('萬'), None])
}
pub(crate) fn 兆数(文: &str) -> 结果<i128> {
    let (首, 尾) = 文.split_once('兆').ok_or("缺倍律兆位")?;
    let 个 = 首.strip_prefix('十').ok_or("倍律兆首须在十至十九")?;
    let (头, 尾) = if 个.is_empty() {
        (10, 尾.strip_prefix('○').ok_or("十兆后缺个位圈")?)
    } else {
        (
            10 + 一位(个).filter(|位| *位 > 0).ok_or("兆首个位待核")?,
            尾,
        )
    };
    刊位组(头, 尾, &[Some('萬'), Some('億'), Some('萬'), None])
}

pub(crate) fn 连文(正文: &str) -> (String, Vec<usize>) {
    let mut 全文 = String::new();
    let mut 行尾 = Vec::new();
    for 行 in 正文.lines() {
        全文.push_str(行);
        行尾.push(全文.len());
    }
    (全文, 行尾)
}

pub(crate) fn 命名尺位(文: &str) -> 结果<(i128, &str)> {
    let mut 列 = 文.chars();
    let mut 数 = 0;
    for 位名 in "尺寸分厘毫絲忽微纖".chars() {
        let 位 = 列
            .next()
            .and_then(数字)
            .ok_or_else(|| format!("弦长缺{位名}位"))?;
        if 列.as_str().starts_with(位名) {
            列.next();
        } else if 位 != 0 || 位名 == '尺' {
            return Err(format!("弦长缺位名「{位名}」"));
        }
        数 = 数 * 10 + 位;
    }
    Ok((数, 列.as_str()))
}
// 卷一句股的弦幂记作整平方寸。此段用千、百、十及个位。
pub(crate) fn 整数(文: &str) -> 结果<i128> {
    let mut 总 = 0;
    let mut 前阶 = 10000;
    let mut 余 = 文;
    while !余.is_empty() {
        let 字 = 余.chars().next().unwrap();
        let 位 = if let Some(n) = 数字(字).filter(|n| *n > 0) {
            余 = &余[字.len_utf8()..];
            n
        } else if 前阶 == 10000 && "十百千".contains(字) {
            1
        } else {
            return Err(format!("弦幂数词待核「{文}」"));
        };
        let 阶 = match 余.chars().next() {
            Some('千') => 1000,
            Some('百') => 100,
            Some('十') => 10,
            _ => 1,
        };
        if 阶 >= 前阶 {
            return Err(format!("弦幂位序待核「{文}」"));
        }
        if 阶 > 1 {
            余 = &余['十'.len_utf8()..];
        }
        总 += 位 * 阶;
        前阶 = 阶;
    }
    if 总 == 0 {
        return Err("弦幂缺正数".into());
    }
    Ok(总)
}

// 算例以億、萬逐组记整数，可只写整亿，也可省去空位。
// 表格所定的占位圈宽度另由亿数、兆数核对。
pub(crate) fn 算例数(文: &str) -> 结果<i128> {
    let (mut 总, mut 组) = (0, 0);
    let mut 个 = None;
    let (mut 前大, mut 前小) = (1_000_000_000_000, 10000);
    for 字 in 文.chars() {
        if let Some(n) = 数字(字) {
            if 个.is_some_and(|旧| 旧 != 0) {
                return Err(format!("算例数词待核「{文}」"));
            }
            个 = Some(n);
            continue;
        }
        let 阶 = match 字 {
            '十' => 10,
            '百' => 100,
            '千' => 1000,
            '萬' => 10000,
            '億' => 100_000_000,
            _ => return Err(format!("算例数词待核「{文}」")),
        };
        if 阶 < 10000 {
            if 阶 >= 前小 || 个 == Some(0) || (个.is_none() && (阶 != 10 || 组 != 0)) {
                return Err(format!("算例小位待核「{文}」"));
            }
            组 += 个.take().unwrap_or(1) * 阶;
            前小 = 阶;
        } else {
            let 组值 = 组 + 个.take().unwrap_or(0);
            if 阶 >= 前大 || 组值 == 0 {
                return Err(format!("算例大位待核「{文}」"));
            }
            总 += 组值 * 阶;
            组 = 0;
            前大 = 阶;
            前小 = 10000;
        }
    }
    let 值 = 总 + 组 + 个.unwrap_or(0);
    if 值 == 0 {
        return Err(format!("算例须为正数「{文}」"));
    }
    Ok(值)
}

pub(crate) fn 歌字(c: char) -> bool {
    matches!(c as u32,0x3400..=0x9fff|0x20000..=0x323af)
}
