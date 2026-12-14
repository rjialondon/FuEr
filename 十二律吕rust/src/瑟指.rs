// 四字手法和三字谱逐位核原字。「〓」的位置另记。
use crate::{
    六十调::外八,
    刊数::连文,
    操缦::{内七, 分句},
    旋宫::{收, 片},
    生钟分::{卷段, 结果},
};
use std::{collections::BTreeMap, fmt::Write};
const 四字: [char; 4] = ['正', '應', '和', '同'];
const 手位: [&str; 4] = ["右手中指鼓", "左手中指彈", "右手大指擘", "兩手聲一般"];
pub(crate) fn 验况(单: &mut String, 题: &str, 合: bool) -> bool {
    writeln!(单, "{题} {}", if 合 { "合" } else { "待核" }).unwrap();
    合
}
pub(crate) fn 读指名(段: &mut 卷段) -> 结果<(i128, i128)> {
    段.须("△瑟譜四字指法【")?;
    let 短 = 段.数("字操縵用正、應、和、同四字。")?;
    let 长 = 段.数("字操縵惟用正、應、和三字。】")?;
    Ok((短, 长))
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let mut 单 = String::new();
    let mut 七 = 片(内七(&文, &尾)?, "△瑟譜四字指法", "關雎五章，章四句")?;
    let (短, 长) = 读指名(&mut 七)?;
    for (字, 手) in 四字.iter().zip(手位) {
        七.至(&format!("{字}者"))?;
        if !七.至("。")?.contains(手) {
            return Err("瑟指手位待核".into());
        }
    }
    七.至("△正應和三字譜")?;
    let mut 谱 = Vec::new();
    let mut 隔 = Vec::new();
    let mut 手序 = Vec::new();
    for 字 in 七.余.chars() {
        if 字 == '〓' {
            隔.push(谱.len());
            手序.push("[〓]")
        } else {
            let 位 = 四字[..3]
                .iter()
                .position(|&名| 名 == 字)
                .ok_or("三字谱遇未列指字")?;
            谱.push(字);
            手序.push(手位[位]);
        }
    }
    writeln!(
        单,
        "瑟指三字谱（按刊序） {}；实指{}，重号{}，题{长}字；四字谱题{短}字",
        手序.join(" "),
        谱.len(),
        隔.len()
    )
    .unwrap();
    let 刊组 = ["正應正和正應", "正和正應", "正應正和正應"];
    // 哈佛本第六册第25页，另一栏的圈方与律字独立映回三指。
    let 印 = "圓黃 方黃 圓黃 方林 圓黃 方黃 圓黃 方林 圓黃 方黃 圓黃 方黃 圓黃 方林 圓黃 方黃";
    let 印字 = 印
        .split_whitespace()
        .map(|印| match 印 {
            "圓黃" => Ok('正'),
            "方黃" => Ok('應'),
            "方林" => Ok('和'),
            _ => Err("瑟指影栏圈方待核".into()),
        })
        .collect::<结果<Vec<_>>>()?;
    let 谱合 =
        谱 == 印字 && 谱.iter().copied().eq(刊组.iter().flat_map(|句| 句.chars())) && 隔 == [6, 10];
    验况(
        &mut 单,
        "十六指对原刊两栏，底稿两号在第6、10指后，影页留距",
        谱合,
    );
    let mut 外 = 片(外八(&文, &尾)?, "別傅譜雲『", "風清二聲為同")?;
    外.须("別傅譜雲『")?;
    let 词 = 分句(外.至("』")?)?;
    let mut 义 = BTreeMap::new();
    let mut 字数合 = 0;
    for 名 in 四字 {
        外.至(&format!("{名}者"))?;
        外.至("『")?;
        let 字列 = 外.至("』")?;
        let 称 = 外.至("是也。")?;
        let 宣数 = match 称 {
            "二字" => 2,
            "一字" | "字" => 1,
            _ => return Err("操缦四义释字待核".into()),
        };
        if 字列.is_empty() || 字列.contains(['『', '』']) {
            return Err("操缦四义释字待核".into());
        }
        字数合 += usize::from(字列.chars().count() == 宣数);
        for 字 in 字列.chars() {
            if 义.insert(字, 名).is_some() {
                return Err("操缦一字两义".into());
            }
        }
    }
    收(外)?;
    let mut 配 = Vec::new();
    for 句 in 词 {
        配.push(
            句.chars()
                .map(|字| {
                    义.get(&字)
                        .copied()
                        .ok_or_else(|| "操缦别传有字无义".to_owned())
                })
                .collect::<结果<String>>()?,
        )
    }
    let 序 = 配.concat();
    let 数 = 序.chars().count();
    let 间列 = 序
        .chars()
        .map(|字| 字.to_string())
        .collect::<Vec<_>>()
        .join(" ");
    writeln!(单, "外八别传词依四义配内七手法 {间列} 共{数}字（跨卷推读）").unwrap();
    let 义合 = 验况(
        &mut 单,
        &format!("十三字别传三句逐位：{}", 配.join("，")),
        配 == ["正應正和同", "正和同", "正應正和同"],
    );
    writeln!(单, "附算 四义所引字数各对释句 {字数合}/4。").unwrap();
    let 合 = 验况(
        &mut 单,
        "瑟指明字逐位；重号另存",
        义合 && 谱合 && 谱.len() as i128 == 长 && 数 as i128 == 短 && 字数合 == 4,
    );
    Ok((单, 合))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");
    #[test]
    fn 释字不改另验所称字数() {
        assert!(核书(原).unwrap().1);
        let (单, 合) = 核书(&原.replace("『風月』二字是也", "『風月』一字是也")).unwrap();
        assert!(!合 && 单.contains("四义所引字数各对释句 3/4"));
        assert!(单.contains("正應正和同，正和同，正應正和同 合"));
    }
    #[test]
    fn 字序与空格各有刊位() {
        let (单, 合) =
            核书(&原.replace("正應正和正應〓正和正應〓", "正應正和正〓應正和正應〓")).unwrap();
        assert!(!合 && 单.contains("实指16，重号2") && 单.contains("影页留距 待核"));
        assert!(核书(&原.replace("本律實音，『清』字是也", "本律實音，『月』字是也")).is_err());
    }
}
