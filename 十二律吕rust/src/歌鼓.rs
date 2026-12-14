use crate::{
    三调::判,
    刊数::歌字,
    刊数::{整数, 连文},
    四始::限数,
    旋宫::片,
    生钟分::{卷段, 结果},
};
use std::fmt::Write;
#[path = "歌鼓引文.rs"]
mod 引文;
fn 数(段: &mut 卷段, 尾: &str) -> 结果<i128> {
    限数(段, 尾, 1000)
}
fn 射节(段: &mut 卷段, 引: &str, 单: &mut String) -> 结果<bool> {
    段.至("《周禮》《射人》言之頗詳，所謂「")?;
    let mut 书题 = Vec::new();
    let mut 题节 = [0; 4];
    for (i, 节) in 题节.iter_mut().enumerate() {
        段.须("《")?;
        书题.push(段.至("》")?);
        if i < 2 {
            *节 = 数(段, "節，")?;
        }
    }
    段.须("皆")?;
    题节[2] = 数(段, "節」。")?;
    题节[3] = 题节[2];
    段.须("尊卑之節，多少雖異，")?;
    let 共用 = 数(段, "節以盡乘矢則同。如《")?;
    let 例题 = 段.至("》")?;
    let 总 = 数(段, "節，則先歌")?;
    let 听 = 数(段, "節以聽，餘")?;
    let 余 = 数(段, "節則發")?;
    let 矢 = 数(段, "矢也。")?;
    let mut 三例 = vec![(总, 听)];
    for 尾 in ["節先以聽；", "節先以聽也。"] {
        三例.push((数(段, "節者，")?, 数(段, 尾)?));
    }
    let 周例: Vec<_> = 引
        .split("樂以《")
        .skip(1)
        .map(|例| {
            let (名, 后) = 例.split_once("》，").ok_or("射人曲名待核")?;
            let (数, _) = 后.split_once('節').ok_or("射人节数待核")?;
            Ok((名, 整数(数)?))
        })
        .collect::<结果<_>>()?;
    if 周例.len() != 4 {
        return Err("射人曲名与节数应有四例".into());
    }
    let 对周 = (0..4)
        .filter(|&i| {
            书题[i] == ["騮虞", "狸首", "采蘋", "采繁"][i]
                && 周例[i] == (["騶虞", "貍首", "采蘋", "采蘩"][i], 题节[i])
        })
        .count();
    let mut 对听 = 0;
    for (i, (总, 听)) in 三例.into_iter().enumerate() {
        let 剩 = 总 - 听;
        let 合 = 总 == 题节[i] && 剩 == 共用;
        对听 += usize::from(合);
        writeln!(
            单,
            "射乐 {总} 节先听 {听} 节，余 {剩} 节，对共用节数{}",
            判(合)
        )
        .unwrap();
    }
    writeln!(
        单,
        "四曲题名异字及节数对射人 {对周}/4；先听后发三例 {对听}/3，首例余 {余} 节发 {矢} 矢"
    )
    .unwrap();
    Ok(对周 == 4 && 对听 == 3 && 例题 == 周例[0].0 && (共用, 余, 矢) == (4, 4, 4))
}
fn 鼓序(文: &str, 有结: bool) -> 结果<(i128, i128)> {
    if 文.is_empty() || !文.chars().all(歌字) {
        return Err("元谱舞令含未识字".into());
    }
    let mut 列 = 0;
    for (位, 字) in 文.match_indices(['鼓', '鼔']) {
        let 前 = &文[..位];
        let 数字 = 前.trim_end_matches(|c| "○一二三四五六七八九十".contains(c));
        let 数 = &前[数字.len()..];
        if 数.is_empty() {
            return Err("元谱鼓前缺序数".into());
        }
        let 号 = 整数(数)?;
        if 有结 && 位 + 字.len() == 文.len() {
            return Ok((列, 号));
        }
        if 号 != 列 + 1 {
            return Err(format!("元谱舞令鼓次不连续，应为第{}鼓", 列 + 1));
        }
        列 += 1;
    }
    if 有结 {
        return Err("元谱前奏缺鼓数小结".into());
    }
    Ok((列, 0))
}
#[derive(Clone, Copy)]
struct 舞段 {
    始: i128,
    前: i128,
    结: i128,
    钟: i128,
    鼓: i128,
    后: i128,
    终: i128,
}
fn 读舞段(舞: &str, 首段: bool) -> 结果<(舞段, bool, bool)> {
    let (始, 余) = 舞.split_once(['鼓', '鼔']).ok_or("元谱缺始鼓")?;
    let 注 = "(一聲鐘一聲鼓凡三作後倣此)";
    if 余.starts_with(注) != 首段 {
        return Err("元谱首段夹注位置待核".into());
    }
    let (前, 后) = 余
        .strip_prefix(注)
        .unwrap_or(余)
        .split_once('畢')
        .ok_or("元谱缺前奏小结")?;
    let (余, 异) = 后
        .strip_prefix("間聲作")
        .map(|s| (s, false))
        .or_else(|| 后.strip_prefix("問聲作").map(|s| (s, true)))
        .ok_or("元谱缺间声作")?;
    let (钟, 鼓, 余, 明注) = if let Some(后) = 余.strip_prefix('(') {
        let (钟, 后) = 后.split_once("聲鐘").ok_or("间声缺钟数")?;
        let (鼓, 余) = 后.split_once("聲鼓)").ok_or("间声缺鼓数")?;
        (整数(钟)?, 整数(鼓)?, 余, true)
    } else {
        (0, 0, 余, false)
    };
    let (后, 终) = 余.split_once("受終聽").ok_or("元谱缺终听")?;
    let 终 = 终.strip_suffix(['鼓', '鼔']).ok_or("元谱缺终鼓")?;
    let (前, 结) = 鼓序(前, true)?;
    Ok((
        舞段 {
            始: 整数(始)?,
            前,
            结,
            钟,
            鼓,
            后: 鼓序(后, false)?.0,
            终: 整数(终)?,
        },
        异,
        明注,
    ))
}
struct 元谱 {
    首: 舞段,
    题: Vec<String>,
    成: i128,
    合: bool,
}
fn 数元谱(文: &str, 朱始: i128, 朱列: i128, 单: &mut String) -> 结果<元谱> {
    let 文 = 文.lines().collect::<String>();
    let 全 = 文.strip_suffix("(止)").ok_or("元谱缺止句")?;
    let 场题 = [
        "郊祀樂舞",
        "宗廟樂舞世祖至元三年八室",
        "泰定十室樂舞",
        "天歷三年新製樂舞",
    ];
    let 场名 = ["郊祀", "至元八室", "泰定十室", "天历新制"];
    let (mut 场, mut 武) = (None, false);
    let (mut 总, mut 段数, mut 武数) = (0, [0; 4], [0; 4]);
    let (mut 始合, mut 前合, mut 后合, mut 终合, mut 明注, mut 异读) = (0, 0, 0, 0, 0, 0);
    let mut 首 = None;
    let mut 乾宁题 = Vec::new();
    let mut 成 = 0;
    for (i, 正文) in 全.split("(止)").enumerate() {
        let (题, 舞) = 正文
            .split_once("始聽")
            .ok_or_else(|| format!("元谱第{}段缺始听", i + 1))?;
        if let Some(序) = 场题.iter().position(|标| 题.starts_with(标)) {
            if 序 != 场.map_or(0, |前: usize| 前 + 1) {
                return Err("元谱场次有差".into());
            }
            场 = Some(序);
            武 = false;
        }
        let 位 = 场.ok_or("元谱缺场题")?;
        if 题.contains("文舞") || 题.contains("武舞") {
            武 = 题.contains("武舞");
        }
        总 += 1;
        段数[位] += 1;
        武数[位] += usize::from(武);
        if i == 0 {
            let (字, 调) = 题
                .split_once("乾寧之曲")
                .and_then(|(_, 题)| 题.split_once('成'))
                .ok_or("元谱乾宁总题缺成数")?;
            成 = 整数(字)?;
            乾宁题.push(调.to_owned());
        } else if i < 4 {
            乾宁题.push(题.to_owned());
        }
        let 名 = 场名[位];
        let (此, 异, 注) = 读舞段(舞, i == 0).map_err(|错| format!("{名}「{题}」{错}"))?;
        if 异 {
            if 位 != 1 || 题 != "大吕角二成" {
                return Err("元谱問字位置与底稿有差".into());
            }
            writeln!(单, "{名}「{题}」底稿作「問聲作」").unwrap();
        }
        异读 += usize::from(异);
        明注 += usize::from(注);
        if i == 0 {
            首 = Some(此);
        }
        let 对 = [
            此.始 == 朱始,
            此.前 == 此.结 && 此.前 == 此.始,
            此.后 == 朱列,
            此.终 == 3,
        ];
        for (计, 是) in [&mut 始合, &mut 前合, &mut 后合, &mut 终合]
            .into_iter()
            .zip(对)
        {
            *计 += usize::from(是);
        }
        if 对.contains(&false) {
            writeln!(
                单,
                "{名}「{题}」始听 {}，前令 {}，后令 {}，终听 {}",
                此.始, 此.前, 此.后, 此.终
            )
            .unwrap();
        }
    }
    for (i, 名) in 场名.iter().enumerate() {
        writeln!(
            单,
            "{名}舞谱 {} 段，文 {}、武 {}",
            段数[i],
            段数[i] - 武数[i],
            武数[i]
        )
        .unwrap();
    }
    writeln!(单,"全卷 {总} 段：始听对朱文 {始合}，前令对始听及小结 {前合}，间声后逐号对书载击数 {后合}，终听三鼓 {终合}；间声明注 {明注} 处，問字 {异读} 处").unwrap();
    let 合 = 段数 == [9, 14, 16, 1]
        && 武数 == [2, 2, 2, 1]
        && [始合, 前合, 后合, 终合] == [总; 4]
        && 明注 == 1
        && 异读 == 1;
    Ok(元谱 {
        首: 首.ok_or("元谱缺首段")?,
        题: 乾宁题,
        成,
        合,
    })
}
fn 乾宁(文: &str, 舞: &元谱, 算字: i128, 载字: i128, 单: &mut String) -> 结果<bool> {
    let 行: Vec<_> = 文.lines().collect();
    if 行.len() != 7
        || 行[2..4]
            .iter()
            .any(|行| 行.is_empty() || !行.chars().all(歌字))
    {
        return Err("乾宁乐章应有两行歌词、四项调题".into());
    }
    let 成 = 整数(
        行[0]
            .strip_prefix("降神奏乾寧之曲")
            .and_then(|s| s.strip_suffix('成'))
            .ok_or("乾宁乐章总题待核")?,
    )?;
    let mut 题 = vec![行[1]];
    for 行 in &行[4..] {
        题.push(行.strip_suffix("(詞同前)").ok_or("乾宁缺同词注")?);
    }
    let 调合 = 题
        .iter()
        .zip(&舞.题)
        .filter(|(甲, 乙)| **甲 == 乙.as_str())
        .count();
    let mut 总成 = 0;
    for (调, 音) in 题.iter().zip("宫角徵羽".chars()) {
        let (律, 数) = 调
            .strip_suffix('成')
            .and_then(|s| s.split_once(音))
            .ok_or("乾宁调题成数待核")?;
        if 律.is_empty() {
            return Err("乾宁调题缺律".into());
        }
        总成 += 整数(数)?;
    }
    let 成合 = 总成 == 舞.成 && 总成 == 成;
    let 字数 = (行[2].chars().count() + 行[3].chars().count()) as i128;
    let 字合 = 字数 == 算字 && 字数 == 载字;
    writeln!(单,"乾宁之曲两卷调题 {调合}/4，逐调合 {总成} 成，对两卷总题{}；原词实数 {字数} 字，另三调明记同前，对朱文字数{}",判(成合),判(字合)).unwrap();
    Ok(调合 == 4 && 成合 && 字合)
}
pub(crate) fn 核书(原: &str) -> 结果<(String, bool)> {
    let (文, 尾) = 连文(原);
    let 全 = 卷段::全(&文, &尾);
    let mut 段 = 片(全, "第三，鼓不可缺。", "第四，鍾不可缺。")?;
    let mut 单 = String::new();
    let 射合 = 射节(&mut 段, 引文::射人, &mut 单)?;
    段.至("文舞武舞皆始聽")?;
    let mut 取 = |尾: &str| 数(&mut 段, 尾);
    let 始 = 取("鼓畢，以後每歌")?;
    let 每字 = 取("字擊鼓")?;
    let 每鼓 = 取("聲。歌用")?;
    let 言 = 取("言")?;
    let 句 = 取("句，共計")?;
    let 载字 = 取("字，凡擊鼓")?;
    let 载鼓 = 取("聲。誌所謂「")?;
    let 复始 = 取("鼓畢，間聲作」，下有小注雲「")?;
    let 钟 = 取("聲鍾、")?;
    let 鼓 = 取("聲鼓」是也。")?;
    段.须("惟我國朝太常雅樂，每歌")?;
    let 明句 = 数(&mut 段, "句畢，乃擊鼓")?;
    let 明鼓 = 数(&mut 段, "聲而間之以搏拊，此與宋元之制不同。")?;
    let 舞 = 数元谱(引文::元舞谱, 始, 载鼓, &mut 单)?;
    let 字数 = 言 * 句;
    let 词合 = 乾宁(引文::乾宁词, &舞, 字数, 载字, &mut 单)?;
    let 首 = 舞.首;
    let 引合 = 始 == 复始 && 始 == 首.始 && 钟 == 首.钟 && 鼓 == 首.鼓 && 载鼓 == 首.后;
    let 击数 = 字数 / 每字 * 每鼓;
    writeln!(单,"元谱始听 {} 鼓，间声 {} 钟 {} 鼓，舞令从一数至 {} 鼓，受终另听 {} 鼓；朱引起鼓、小注及所载击数对谱{}",首.始,首.钟,首.鼓,首.后,首.终,判(引合)).unwrap();
    writeln!(单,"歌 {言} 言 {句} 句得 {字数} 字（书 {载字}）；每 {每字} 字计 {每鼓} 鼓，整组得 {击数} 声，余 {} 字，书载 {载鼓} 声，相差 {}；字与舞令逐项对应待考",字数%每字,击数-载鼓).unwrap();
    writeln!(
        单,
        "明太常每 {明句} 句 {明鼓} 鼓，若同取 {句} 句折 {} 声，余 {} 句（推算）",
        句 / 明句 * 明鼓,
        句 % 明句
    )
    .unwrap();
    Ok((
        单,
        射合 && 舞.合
            && 词合
            && 引合
            && 字数 == 载字
            && (言, 句, 每字, 每鼓, 明句, 明鼓) == (4, 8, 2, 1, 1, 3),
    ))
}

#[cfg(test)]
mod 验 {
    use super::*;
    #[test]
    fn 元史夹注与前后鼓列分读() {
        for (旧, 新, 准) in [
            ("相顧蹲三鼓畢", "相顧蹲四鼓畢", "前令对始听及小结 39"),
            ("躬身受終聽三鼓(止)", "躬身受終聽二鼓(止)", "终听三鼓 39"),
            (
                "十五鼓躬身受終聽",
                "十五鼓躬身十六鼓復位受終聽",
                "间声后逐号对书载击数 39",
            ),
        ] {
            let mut 单 = String::new();
            let 文 = 引文::元舞谱.replacen(旧, 新, 1);
            assert!(!数元谱(&文, 3, 15, &mut 单).unwrap().合);
            assert!(单.contains(准));
        }
        let 文 = 引文::元舞谱.replacen("三叩頭", "四叩頭", 1);
        assert_ne!(文, 引文::元舞谱);
        assert!(数元谱(&文, 3, 15, &mut String::new()).unwrap().合);
        for (新, 讯) in [("立三鼓合手", "应为第2鼓"), ("立鼓合手", "鼓前缺序数")]
        {
            let 文 = 引文::元舞谱.replacen("立二鼓合手", 新, 1);
            assert!(数元谱(&文, 3, 15, &mut String::new())
                .err()
                .unwrap()
                .contains(讯));
        }
    }
    #[test]
    fn 乾宁词调分开验() {
        let 舞 = 数元谱(引文::元舞谱, 3, 15, &mut String::new()).unwrap();
        for (旧, 新, 准) in [
            ("惟皇上帝", "皇上帝", "31 字"),
            ("太蔟徵一成", "黃鐘徵一成", "3/4"),
            ("乾寧之曲六成", "乾寧之曲七成", "总题有差"),
        ] {
            let mut 单 = String::new();
            assert!(!乾宁(&引文::乾宁词.replacen(旧, 新, 1), &舞, 32, 32, &mut 单).unwrap());
            assert!(单.contains(准));
        }
        assert!(乾宁(
            &引文::乾宁词.replacen("(詞同前)", "(同前)", 1),
            &舞,
            32,
            32,
            &mut String::new()
        )
        .is_err());
    }
}
