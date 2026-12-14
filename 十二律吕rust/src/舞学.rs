use crate::{
    二南::判,
    刊数::歌字,
    刊数::{一位, 数字, 算例数, 连文},
    旋宫::{片, 选},
    生钟分::{卷段, 结果},
};
use std::{collections::BTreeSet, fmt::Write};
const 等第: [&str; 4] = ["天子", "諸侯", "大夫", "士"];
fn 乘句(句: &str) -> 结果<(i128, i128, i128)> {
    let mut 字 = 句.chars();
    let mut 取位 = || {
        字.next()
            .and_then(数字)
            .filter(|&数| 数 > 0)
            .ok_or("舞佾乘句缺行列")
    };
    let 行 = 取位()?;
    let 列 = 取位()?;
    let 数 = 字.as_str().strip_prefix("如").unwrap_or(字.as_str());
    if 数.is_empty() {
        return Err("舞佾乘句缺人数".into());
    }
    let 人 = 算例数(数)?;
    if 人 > 999 {
        return Err("率超出本段量程".into());
    }
    Ok((行, 列, 人))
}
pub(crate) fn 舞佾(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let mut 段 = 片(
        卷段::全(&文, &尾),
        "《春秋左傳》曰：「九月，考仲子之宮",
        "△舞表",
    )?;
    let mut 佾注 = Vec::new();
    for (i, 名) in 等第.iter().enumerate() {
        段.至("『")?;
        段.须(名)?;
        if i < 2 {
            段.须("用")?;
        }
        let 佾 = 一位(段.至("。』」注曰：「")?).ok_or("引文佾数待核")?;
        佾注.push((佾, 乘句(段.至("人。」")?)?));
    }
    let mut 单 = String::new();
    let mut 合 = true;
    段.至("則必")?;
    for (i, &(佾, 注)) in 佾注.iter().enumerate() {
        let 名 = 等第[i];
        段.须(名)?;
        段.须("用")?;
        let (行, 列, 人) = 乘句(段.至("，")?)?;
        let 对 = 佾 == [8, 6, 4, 2][i] && 注 == (佾, 佾, 佾 * 佾) && 注 == (行, 列, 人);
        writeln!(
            单,
            "舞佾 {名} {行}×{列}，按语载 {人} 人，引注与按语{}",
            判(对)
        )
        .unwrap();
        合 &= 对;
    }
    段.至("用之鄉人，故名鄉樂。")?;
    for i in (1..4).rev() {
        let 名 = 等第[i];
        let 行 = 一位(段.至("佾，佾")?).ok_or("乡乐行数待核")?;
        let 列 = 一位(段.至("人，共")?).ok_or("乡乐列数待核")?;
        let 人 = 段.数("人，")?;
        段.须(名)?;
        段.须("製也，")?;
        段.至("宜舞之。")?;
        let 对 = 行 == 列 && 列 == 佾注[i].0 && 人 == 行 * 列;
        writeln!(单, "乡乐分列 {名} {行}×{列}，共 {人} 人{}", 判(对)).unwrap();
        合 &= 对;
    }
    Ok((单, 合))
}
const 十议: [&str; 10] = [
    "舞學", "舞人", "舞名", "舞器", "舞佾", "舞表", "舞聲", "舞容", "舞衣", "舞譜",
];
fn 篇次(全: 卷段, 单: &mut String) -> 结果<bool> {
    let 首 = "△舞學十議目錄";
    let mut 段 = 片(全, 首, "此四勢象四端")?;
    段.须(首)?;
    let mut 目录 = Vec::new();
    let mut 次合 = true;
    for i in 0..10 {
        let 序 = 段.数("、")?;
        let 名 = 选(&mut 段, &十议)?;
        次合 &= 序 == i as i128 + 1 && i == 名;
        目录.push(名);
    }
    段.须("【此一條見下卷。】")?;
    let 本卷 = 段.至("## 律吕精义·外篇卷十")?;
    let 诸议: Vec<_> = 本卷
        .split('△')
        .skip(1)
        .filter(|题| !题.starts_with("擬《"))
        .map(|题| {
            十议
                .iter()
                .position(|名| 题.starts_with(名))
                .ok_or("舞议正文小题待核")
        })
        .collect::<Result<_, _>>()?;
    段.至("△人舞")?;
    let 本合 = 诸议 == 目录[..9];
    let 下合 = 段.余.starts_with(十议[目录[9]]);
    writeln!(
        单,
        "舞学十议：目录序名{}，卷九正文 {} 议{}，卷十承末议{}",
        判(次合),
        诸议.len(),
        判(本合),
        判(下合)
    )
    .unwrap();
    Ok(次合 && 本合 && 下合)
}
fn 势名<'a>(段: &mut 卷段<'a>, 序: &mut Vec<i128>) -> 结果<&'a str> {
    序.push(段.数("曰")?);
    段.至("勢，")
}
fn 象势<'a>(
    段: &mut 卷段<'a>,
    序: &mut Vec<i128>,
    数: usize,
) -> 结果<(Vec<&'a str>, BTreeSet<&'a str>)> {
    let mut 名 = Vec::new();
    let mut 辞 = BTreeSet::new();
    for _ in 0..数 {
        名.push(势名(段, 序)?);
        段.须("象")?;
        辞.insert(段.至("。")?);
    }
    Ok((名, 辞))
}
pub(crate) fn 人舞(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let 全 = 卷段::全(&文, &尾);
    let mut 单 = String::new();
    let 篇合 = 篇次(全, &mut 单)?;
    let 首 = "△人舞舞譜";
    let mut 段 = 片(全, 首, "大袖斂手舞")?;
    段.须(首)?;
    let mut 序 = Vec::new();
    let 纲额 = 段.数("勢為綱，象")?;
    let 端额 = 段.数("端也。")?;
    let (纲名, 端辞) = 象势(&mut 段, &mut 序, 4)?;
    段.须("此")?;
    let 复纲 = 段.数("勢象")?;
    let 复端 = 段.数("端，舞譜謂之")?;
    let 手势 = 段.至("。")?;
    if 手势.is_empty() || !手势.chars().all(歌字) {
        return Err("舞谱手势题字待核".into());
    }
    let mut 指合 = true;
    let mut 释字 = BTreeSet::new();
    for (i, 名) in 纲名.iter().enumerate() {
        指合 &= 段.至("若")? == *名;
        let 释 = 段.至(if i == 3 { "之勢。" } else { "之勢，" })?;
        释字.insert(
            释.chars()
                .next()
                .filter(|&字| 歌字(字))
                .ok_or("舞谱四纲缺释字")?,
        );
    }
    let 目额 = 段.数("勢為目，象")?;
    let 常额 = 段.数("常")?;
    let 伦额 = 段.数("綱也。")?;
    let (mut 目名, 常辞) = 象势(&mut 段, &mut 序, 5)?;
    段.须("此")?;
    let 前段 = 段.数("勢象")?;
    let 复常 = 段.数("常。")?;
    段.至("轉之一言，眾妙之門也。")?;
    let mut 伦势 = Vec::new();
    for _ in 0..3 {
        let 名 = 势名(&mut 段, &mut 序)?;
        目名.push(名);
        段.须("表")?;
        伦势.push((名, 段.至("於")?, 段.至("。")?));
    }
    段.须("此")?;
    let 后段 = 段.数("勢象")?;
    let 复伦 = 段.数("綱。")?;
    let (mut 回合, mut 伦合) = (0, 0);
    for (i, 前) in 伦势.into_iter().enumerate() {
        let 名 = 段.至("勢表")?;
        let 辞 = 段.至("，")?;
        let 亲 = 段.至("為")?;
        let 属 = 段.至(if i == 2 {
            "綱之象。"
        } else {
            "綱之象；"
        })?;
        回合 += usize::from(前 == (名, 辞, 亲) && ![名, 辞, 亲].contains(&""));
        伦合 += usize::from((亲, 属) == [("君", "臣"), ("父", "子"), ("夫", "妻")][i]);
    }
    let 总常 = 段.数("常")?;
    let 总伦 = 段.数("綱共為之目，總以")?;
    let 总端 = 段.数("端為之綱也。")?;
    let 单名 =
        |列: &[&str]| !列.contains(&"") && 列.iter().collect::<BTreeSet<_>>().len() == 列.len();
    let 纲合 = [纲额, 端额, 复纲, 复端, 总端] == [4; 5]
        && 单名(&纲名)
        && 指合
        && 手势.chars().count() == 4
        && 释字.len() == 4
        && 手势.chars().collect::<BTreeSet<_>>() == 释字;
    let 目合 = 目额 == 8
        && 单名(&目名)
        && [常额, 前段, 复常, 总常] == [5; 4]
        && [伦额, 后段, 复伦, 总伦] == [3; 4];
    let 序合 = 序 == [1, 2, 3, 4, 1, 2, 3, 4, 5, 6, 7, 8];
    let 共辞 = 端辞.intersection(&常辞).filter(|辞| !辞.is_empty()).count();
    // 藏经阁《孟子》L376、《白虎通义》L1720–1721、L1772。
    let 端合 = 端辞 == BTreeSet::from(["惻隱之仁", "羞惡之義", "辭讓之禮", "是非之智"]);
    let 常德 = 常辞
        .iter()
        .map(|辞| {
            辞.split_once('之')
                .map(|(_, 德)| 德)
                .ok_or("五常象辞缺字句 之")
        })
        .collect::<Result<BTreeSet<_>, _>>()?;
    let 常合 = 常德 == BTreeSet::from(["仁", "義", "禮", "智", "信"]);
    writeln!(单,"人舞四纲与释名{}，八目分 {常额}+{伦额}，目数{}，列号{}，四端与五常共辞 {共辞}/4，三纲回指 {回合}/3",判(纲合),判(目合),判(序合)).unwrap();
    writeln!(
        单,
        "孟子四端{}，白虎通五常{}，三纲两端 {伦合}/3",
        判(端合),
        判(常合)
    )
    .unwrap();
    Ok((
        单,
        篇合 && 纲合
            && 目合
            && 序合
            && 端合
            && 常合
            && 共辞 == 4
            && 回合 == 3
            && 伦合 == 3
            && 段.余.is_empty(),
    ))
}

#[cfg(test)]
mod 验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 行列与引注要同人() {
        assert!(舞佾(原).unwrap().1);
        let (单, 合) = 舞佾(&原.replace("士用二二如四", "士用二三如四")).unwrap();
        assert!(!合 && 单.contains("士 2×3，按语载 4 人，引注与按语待核"));
    }
    #[test]
    fn 两处同改也要回看孟子() {
        assert!(人舞(原).unwrap().1);
        let (单, 合) = 人舞(&原.replace("惻隱之仁", "惻隱之勇")).unwrap();
        assert!(
            !合 && 单.contains("四端与五常共辞 4/4") && 单.contains("孟子四端待核，白虎通五常待核")
        );
    }
}
