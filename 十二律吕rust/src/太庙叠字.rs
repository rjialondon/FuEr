use super::*;
use crate::平衡::量数;
use std::collections::BTreeSet;
// 哈佛本第八册影页 52，沿用俯耳已录十二句。潢的高音字形在原序中保留。
const 页谱: [(&str, &str); 12] = [
    ("追遠其先", "潢林南林"),
    ("其氣昭明", "南林姑太"),
    ("如見其形", "林姑潢林"),
    ("如聞其聲", "夾潢南林"),
    ("欲報其德", "姑林南林"),
    ("神其燕娭", "林太南黃"),
    ("安其所適", "姑太南黃"),
    ("其靈在天", "潢南姑林"),
    ("其主在室", "姑黃太姑"),
    ("來格來從", "林姑潢林"),
    ("顯兮幽兮", "林南姑黃"),
    ("子子孫孫", "姑林姑黃"),
];
fn 分句(词: &str, 须整: bool) -> 结果<Vec<&str>> {
    if !词.chars().all(歌字) {
        return Err("太庙摘词遇标点或非汉字".into());
    }
    let mut 句 = Vec::new();
    let mut 余 = 词;
    while !余.is_empty() {
        match 余.char_indices().nth(4) {
            Some((末, _)) => {
                句.push(&余[..末]);
                余 = &余[末..];
            }
            None => {
                if 余.chars().count() == 4 {
                    句.push(余)
                } else if 须整 {
                    return Err("太庙摘词末句不足四字".into());
                }
                break;
            }
        }
    }
    Ok(句)
}
fn 核圈字(
    歌词: &[&str], 所协: &[usize], 两兮: [usize; 2], 单: &mut String
) -> 结果<bool> {
    let mut 其序 = String::new();
    let mut 其律 = BTreeSet::new();
    let mut 兮律 = Vec::new();
    let mut 合句 = 0;
    for (i, (原句, 圈)) in 页谱.iter().enumerate() {
        if 原句.chars().count() != 4 || 圈.chars().count() != 4 {
            return Err("冷谱影录句长待核".into());
        }
        if *原句 == 歌词[i] {
            合句 += 1
        } else {
            writeln!(单, "冷谱句{} 影「{原句}」 底「{}」", i + 1, 歌词[i]).unwrap();
        }
        for (字, 圈字) in 原句.chars().zip(圈.chars()) {
            let 名 = if 圈字 == '潢' {
                0
            } else {
                律.iter()
                    .position(|n| n.starts_with(圈字))
                    .ok_or("冷谱影录律名待核")?
            };
            if 字 == '其' {
                其序.push(圈字);
                其律.insert(名);
            } else if 字 == '兮' {
                兮律.push(名);
            }
        }
    }
    let 影合 = 其律 == 所协.iter().copied().collect() && 兮律 == 两兮;
    writeln!(
        单,
        "冷氏影谱十二句逐字同词 {合句}/12；九其圈字 {其序}；四律集合与两兮次序对外五{}",
        判(影合)
    )
    .unwrap();
    Ok(影合 && 合句 == 12)
}
pub(super) fn 核叠字(
    全: 卷段,
    首曲: &str,
    次曲: &str,
    次曲用律: [bool; 12],
    单: &mut String,
) -> 结果<bool> {
    let 首 = "冷氏所撰樂譜之得【錄其大略，不必全載。】";
    let mut 摘 = 片(全, 首, "不依喉牙齒舌唇，其譜故無弊")?;
    摘.须(首)?;
    let 词 = 摘.至("以上")?;
    let 九句 = 分句(词, true)?;
    if 九句.len() != 9 {
        return Err("太庙九句摘词数待核".into());
    }
    let mut 数合 = true;
    for 应 in ["其", "如", "在"] {
        let 载 = 量数(摘.至("個「")?)?;
        let 字 = 摘.至("」字")?;
        let 数 = 词.matches(字).count() as i128;
        数合 &= 字 == 应 && 数 == 载;
        writeln!(单, "卷三摘词「{字}」实数 {数} 字，书载 {载} 字").unwrap();
        if 应 != "在" {
            摘.须("、")?;
        }
    }
    摘.须("，譜皆不同。")?;
    let 三句 = 分句(摘.至("以上")?, true)?;
    let 书句 = 量数(摘.至("句，字重而譜不同。")?)?;
    收(摘)?;
    if 三句.len() != 3 {
        return Err("太庙三句摘词数待核".into());
    }
    let mut 引 = 片(全, "深歎造譜者不泥於世儒之陋說也", "嗚呼！若此人者")?;
    引.至("蓋自「")?;
    let 引首 = 引.至("」")?;
    while 若(&mut 引, " ") {}
    引.须("至「")?;
    let 引尾 = 引.至("」，共計")?;
    let 五数 = 量数(引.至("個")?)?;
    let 五字 = 引.至("字，")?;
    let mut 所协 = Vec::new();
    引.须("有協")?;
    loop {
        let 位 = 选(&mut 引, &律)?;
        if 所协.contains(&位) {
            return Err("太庙其字所协律名重出".into());
        }
        所协.push(位);
        引.须("者，")?;
        if !若(&mut 引, "有協") {
            break;
        }
    }
    let 实数 = 词.matches(五字).count() as i128;
    writeln!(
        单,
        "卷五「{五字}」书载 {五数} 字，卷三实数 {实数} 字；卷五列 {}",
        所协.iter().map(|&i| 律[i]).collect::<Vec<_>>().join(" ")
    )
    .unwrap();
    引.须("文字同而音律不同。又如「")?;
    let 兮句 = 引.至("」一句內")?;
    let 兮数 = 量数(引.至("個")?)?;
    let 兮字 = 引.至("字，一個是")?;
    let 兮一 = 选(&mut 引, &律)?;
    引.须("，一個是")?;
    let 兮二 = 选(&mut 引, &律)?;
    引.须("。「")?;
    let 子句 = 引.至("」一句內重疊")?;
    let 叠数 = 量数(引.至("字，而用律皆不同。")?)?;
    收(引)?;
    let 一 = 分句(首曲, false)?;
    let 二 = 分句(次曲, false)?;
    let 叠合 = 三句
        .iter()
        .zip([&一, &二, &二])
        .filter(|(句, 曲)| 曲.contains(句))
        .count();
    let 接合 = 二.windows(3).any(|窗| 窗 == &九句[6..]);
    let 引合 = 引首 == 九句[0] && 引尾 == 九句[8];
    let mut 重 = BTreeMap::new();
    for 字 in 子句.chars() {
        *重.entry(字).or_insert(0) += 1
    }
    let 成对 = 重.values().filter(|&&n| n == 2).count() as i128;
    let 律可用 = 兮一 != 兮二 && 次曲用律[兮一] && 次曲用律[兮二];
    writeln!(
        单,
        "卷二对卷三，末三句连读{}，三条叠字原句 {叠合}/3",
        判(接合)
    )
    .unwrap();
    writeln!(
        单,
        "卷五引首「{引首}」、引尾「{引尾}」；卷三首「{}」、末「{}」，首尾逐字{}",
        九句[0],
        九句[8],
        判(引合)
    )
    .unwrap();
    writeln!(
        单,
        "卷五「{兮句}」举 {}、{}；「{子句}」成对重字 {成对} 种，书载 {叠数} 种。",
        律[兮一], 律[兮二]
    )
    .unwrap();
    writeln!(单, "两兮所举律名不同且俱见于卷二次曲用律：{}", 判(律可用)).unwrap();
    let 影合 = 核圈字(&[九句, 三句.clone()].concat(), &所协, [兮一, 兮二], 单)?;
    Ok(影合
        && 数合
        && 五字 == "其"
        && 五数 == 实数
        && 书句 == 3
        && 接合
        && 叠合 == 3
        && 引合
        && 律可用
        && 兮句 == 三句[1]
        && 兮字 == "兮"
        && 兮句.matches(兮字).count() as i128 == 兮数
        && 子句 == 三句[2]
        && 成对 == 叠数)
}
