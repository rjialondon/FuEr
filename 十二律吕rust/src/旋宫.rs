use crate::{
    刊数::律,
    刊数::连文,
    生钟分::{卷段, 结果},
};
use std::{collections::BTreeSet, fmt::Write};
pub(crate) const 弦字: [&str; 7] = ["一", "二", "三", "四", "五", "六", "七"];
pub(crate) const 声: [&str; 5] = ["宮", "商", "角", "徵", "羽"];
pub(crate) const 距: [usize; 5] = [0, 2, 4, 7, 9];
pub(crate) type 琴 = [usize; 7];
pub(crate) type 调表 = [琴; 12];
pub(crate) const 音区: [i32; 7] = [0, 2, 5, 7, 9, 12, 14];

pub(crate) fn 片<'a>(mut 卷: 卷段<'a>, 首: &str, 尾: &str) -> 结果<卷段<'a>> {
    卷.寻(首)?;
    卷.截至(尾)
}
pub(crate) fn 收(段: 卷段) -> 结果<()> {
    if 段.余.is_empty() {
        Ok(())
    } else {
        Err(format!("L{} 收句后仍有余字", 段.行()))
    }
}
pub(crate) fn 选(段: &mut 卷段, 词: &[&str]) -> 结果<usize> {
    let i = 词
        .iter()
        .position(|字| 段.余.starts_with(字))
        .ok_or_else(|| format!("L{} 应见{}", 段.行(), 词.join("、")))?;
    段.须(词[i])?;
    Ok(i)
}
pub(crate) fn 若(段: &mut 卷段, 词: &str) -> bool {
    if let Some(余) = 段.余.strip_prefix(词) {
        段.余 = 余;
        true
    } else {
        false
    }
}
pub(crate) fn 读平调(卷: 卷段) -> 结果<琴> {
    let mut 段 = 片(卷, "先論五音為均", "此五聲為均之琴也")?;
    段.须("先論五音為均，明六十調也；次論七音為均，明八十四聲也。凡各弦散聲，即本律之正音。第十徽實音為散聲之母，能生本律也。第九徽實音為散聲之子，本律所生也。惟此兩徽，雅樂尚之；不尚餘徽者，惡其亂雅也。解弦更張，")?;
    let mut 琴 = [0; 7];
    for (i, 工尺) in "合四上尺工".chars().enumerate() {
        段.须(&format!("{}吹{工尺}", if i == 0 { "先" } else { "次" }))?;
        if !(i == 4 && 若(&mut 段, "寧")) {
            段.须("字")?;
        }
        段.须(&format!(
            "，上第{}弦，按第十徽彈之，令與笙音相同，是為",
            弦字[i]
        ))?;
        琴[i] = (选(&mut 段, &律)? + 7) % 12;
        段.须("。")?;
    }
    段.须("其第六弦、第七弦散聲，與第一弦、第二弦散聲相應。")?;
    收(段)?;
    琴[5] = 琴[0];
    琴[6] = 琴[1];
    Ok(琴)
}
fn 移弦(mut 琴: 琴, 动: &[usize], 步: i32) -> 结果<琴> {
    let mut 已 = [false; 7];
    for &弦 in 动 {
        if 已[弦] {
            return Err("同一步重复调弦".into());
        }
        已[弦] = true;
        琴[弦] = (琴[弦] as i32 + 步).rem_euclid(12) as usize;
    }
    Ok(琴)
}
fn 连弦(段: &mut 卷段, 点分: bool) -> 结果<Vec<usize>> {
    let mut 动 = vec![选(段, &弦字)?];
    while if 点分 {
        若(段, "、")
    } else {
        弦字.iter().any(|字| 段.余.starts_with(字))
    } {
        动.push(选(段, &弦字)?);
    }
    Ok(动)
}
fn 记均(
    表: &mut [Option<琴>; 12],
    均: usize,
    琴: 琴,
    行: usize,
    单: &mut String,
) -> 结果<bool> {
    if 表[均].replace(琴).is_some() {
        return Err(format!("L{行} 调路重出同一均"));
    }
    let 候 = (0..12).find(|起| {
        距.iter().all(|d| 琴.contains(&((起 + d) % 12)))
            && 琴.iter().all(|x| 距.contains(&((x + 12 - 起) % 12)))
    });
    if 候 == Some(均) {
        Ok(true)
    } else {
        let 结 = 候.map_or_else(|| "未得五音均".into(), |位| format!("得{}均", 律[位]));
        writeln!(单, "L{行} 书称{}均，依七弦散声{结}", 律[均]).unwrap();
        Ok(false)
    }
}
fn 长路(卷: 卷段, 平: 琴, 单: &mut String) -> 结果<(调表, bool)> {
    let 首 = "是故平調為古黃鍾調，此調";
    let mut 段 = 片(卷, 首, "總而言之，則黃鍾")?;
    段.须(首)?;
    let mut 表 = [None; 12];
    let mut 当前 = 平;
    let mut 合 = usize::from(记均(&mut 表, 0, 平, 段.行(), 单)?);
    for i in 0..11 {
        match i {
            0 => (),
            5 => {
                段.须("。卻從古")?;
                let 从 = 选(&mut 段, &律)?;
                段.须("調")?;
                当前 = 表[从].ok_or("调路起均未到")?;
            }
            7 => {
                段.须("。以上七調，先自平調，漸次而緊者也。卻從平調")?;
                当前 = 平;
            }
            _ => 段.须("，復")?,
        }
        let 行 = 段.行();
        段.须(if i < 7 { "緊" } else { "縵" })?;
        let 动 = 连弦(&mut 段, false)?;
        段.须("即古")?;
        let 目标 = 选(&mut 段, &律)?;
        段.须("調")?;
        当前 = 移弦(当前, &动, if i < 7 { 1 } else { -1 })?;
        合 += usize::from(记均(&mut 表, 目标, 当前, 行, 单)?);
    }
    段.须("。以上四調，先自平調，漸次而縵者也。")?;
    收(段)?;
    writeln!(单, "平调一、渐紧七、渐缦四：七弦推宫 {合}/12").unwrap();
    Ok((表.map(|x| x.expect("十二次记入且已经排除重名")), 合 == 12))
}
fn 均组(段: &mut 卷段) -> 结果<Vec<usize>> {
    let mut 组 = Vec::new();
    while 律.iter().any(|字| 段.余.starts_with(字)) {
        let i = 选(段, &律)?;
        if 组.contains(&i) {
            return Err("均组中重律".into());
        }
        组.push(i);
    }
    if 组.len() != 选(段, &["二", "三"])? + 2 {
        return Err("均组律数不合".into());
    }
    Ok(组)
}
fn 第几弦(段: &mut 卷段) -> 结果<usize> {
    段.须("第")?;
    let i = 选(段, &弦字)?;
    段.须("弦")?;
    Ok(i)
}
fn 弦列(段: &mut 卷段) -> 结果<Vec<usize>> {
    let mut 列 = vec![第几弦(段)?];
    while 段.余.starts_with('第') {
        列.push(第几弦(段)?);
    }
    Ok(列)
}
fn 徽距(段: &mut 卷段) -> 结果<i32> {
    Ok([4, 5, 7][选(段, &["十一徽", "十徽", "九徽"])?])
}

struct 短账 {
    已到: BTreeSet<usize>,
    整: usize,
    弦合: usize,
    例: usize,
}
impl 短账 {
    fn 记(
        &mut self,
        组: &[usize],
        从至: (usize, usize),
        弦: 琴,
        表: &调表,
        行: usize,
        单: &mut String,
    ) {
        let (起, 至) = 从至;
        let 新 = self.已到.insert(至);
        if !新 {
            writeln!(单, "L{行} 短句重复定到{}。", 律[至]).unwrap();
        }
        if !组.contains(&至) {
            writeln!(单, "L{行} 短句目标{}不在本组。", 律[至]).unwrap();
        }
        let mut 合 = 新 && 组.contains(&至);
        for (i, (得, 长)) in 弦.into_iter().zip(表[至]).enumerate() {
            if 得 == 长 {
                self.弦合 += 1;
            } else {
                合 = false;
                writeln!(
                    单,
                    "L{行} 短句 {} 至 {} 第{}弦推 {}，长调路 {}。",
                    律[起],
                    律[至],
                    i + 1,
                    律[得],
                    律[长]
                )
                .unwrap();
            }
        }
        self.整 += usize::from(合);
        self.例 += 1;
    }
}
const 全弦: [usize; 7] = [0, 1, 2, 3, 4, 5, 6];
fn 短句<'a>(卷: 卷段<'a>, 表: &调表, 单: &mut String) -> 结果<([&'a str; 12], bool)> {
    let 判 = 片(卷, "是故察其何弦散音", "；又察何弦散音")?;
    if 判.余 != "是故察其何弦散音而與何弦按十一徽實音相應，則知散者其弦為角，按者其弦為宮"
    {
        return Err("十一徽辨宫角原句待核".into());
    }
    let mut 段 = 片(卷, "黃鍾大呂二均弦音不同", "六十調新說：")?;
    let mut 名表 = [""; 12];
    let mut 指合 = 0;
    let mut 复名合 = 0;
    let mut 账 = 短账 {
        已到: BTreeSet::new(),
        整: 0,
        弦合: 0,
        例: 0,
    };
    for i in 0..5 {
        let 行 = 段.行();
        let 组 = 均组(&mut 段)?;
        段.须("均弦音不同而指法同，俗呼")?;
        若(&mut 段, "為");
        let 名 = 段.至("。按十一徽彈")?;
        if !名.ends_with('調') || 名.contains('。') {
            return Err("指法调名待核".into());
        }
        let 按 = 弦列(&mut 段)?;
        段.须("，與")?;
        let 散 = 弦列(&mut 段)?;
        段.须("散聲相應是也。")?;
        for &均 in &组 {
            if !名表[均].is_empty() {
                return Err("十一徽组内律名重出".into());
            }
            名表[均] = 名;
            let 诸弦 = |位: usize| 全弦.into_iter().filter(move |&k| 表[均][k] == 位);
            if 诸弦(均).eq(按.iter().copied()) && 诸弦((均 + 4) % 12).eq(散.iter().copied())
            {
                指合 += 1;
            } else {
                writeln!(单, "L{行} {}{名} 十一徽所按宫弦或相应角弦有差", 律[均]).unwrap();
            }
        }
        let 行 = 段.行();
        if i == 0 {
            段.须("取琴二張，一張按")?;
            let 左 = 徽距(&mut 段)?;
            段.须("，一張按")?;
            let 右 = 徽距(&mut 段)?;
            段.须("，每弦依前法吹笙定就。下者即")?;
            let 起 = 选(&mut 段, &律)?;
            段.须("調，高者即")?;
            let 至 = 选(&mut 段, &律)?;
            段.须("調，")?;
            if 左 <= 右 || !组.contains(&起) {
                return Err("两琴高下或起调归组待核".into());
            }
            账.已到.insert(起);
            账.记(&组, (起, 至), 移弦(表[起], &全弦, 左 - 右)?, 表, 行, 单);
        } else {
            loop {
                let 行 = 段.行();
                let 起 = 选(&mut 段, &律)?;
                段.须("調")?;
                let 步 = [1, -1][选(&mut 段, &["緊", "縵"])?];
                let 动 = 连弦(&mut 段, true)?;
                若(&mut 段, "弦");
                段.须("，即")?;
                let 至 = 选(&mut 段, &律)?;
                段.须("調")?;
                账.记(&组, (起, 至), 移弦(表[起], &动, 步)?, 表, 行, 单);
                if 若(&mut 段, "。") {
                    break;
                }
                段.须("；")?;
            }
            if i == 3 {
                let 行 = 段.行();
                段.须("別定一琴，每弦")?;
                let 新 = 徽距(&mut 段)?;
                段.须("實音與")?;
                let 起 = 选(&mut 段, &律)?;
                段.须("調")?;
                let 旧 = 徽距(&mut 段)?;
                段.须("實音相同，即")?;
                let 至 = 选(&mut 段, &律)?;
                段.须("調。")?;
                账.记(&组, (起, 至), 移弦(表[起], &全弦, 旧 - 新)?, 表, 行, 单);
            }
        }
        if 若(&mut 段, "俗謂") {
            段.至("。")?;
        }
        段.须("同名")?;
        let 同 = 段.至("，高下不同。")?;
        if 同.is_empty() || 同.contains(['，', '。']) {
            return Err("同名异高收句待核".into());
        }
        if 名 == 同 || 名.strip_suffix('調') == Some(同) {
            复名合 += 1;
        } else {
            writeln!(单, "附算 L{行} 段首「{名}」，段末重述「同名{同}」，名有差").unwrap();
        }
    }
    收(段)?;
    if 名表.contains(&"") {
        return Err("十一徽组未满十二均".into());
    }
    writeln!(单, "十一徽辨宫角：五套指法逐均对七弦 {指合}/12").unwrap();
    writeln!(
        单,
        "调琴短句对长调路：整例 {}/{}，逐弦 {}/{}。",
        账.整,
        账.例,
        账.弦合,
        账.例 * 7
    )
    .unwrap();
    writeln!(单, "短句定到十二均（含起琴） {}/12。", 账.已到.len()).unwrap();
    writeln!(单, "附算 五段「同名」收句对本段所称调名 {复名合}/5").unwrap();
    Ok((
        名表,
        复名合 == 5 && 指合 == 12 && 账.已到.len() == 12 && 账.整 == 11 && 账.例 == 11,
    ))
}

// 哈佛本第五册第 7–9 页七弦签，沿用附耳前两版影录。
const 影图: [&str; 12] = [
    "林鍾徵 南呂羽 黃鍾宮 太蔟商 姑洗角 林鍾徵 南呂羽",
    "夷則徵 無射羽 大呂宮 夾鍾商 仲呂角 夷則徵 無射羽",
    "蕤賓角 南呂徵 應鍾羽 太蔟宮 姑洗商 蕤賓角 南呂徵",
    "林鍾角 無射徵 黃鍾羽 夾鍾宮 仲呂商 林鍾角 無射徵",
    "蕤賓商 夷則角 應鍾徵 大呂羽 姑洗宮 蕤賓商 夷則角",
    "林鍾商 南呂角 黃鍾徵 太蔟羽 仲呂宮 林鍾商 南呂角",
    "夷則商 無射角 大呂徵 夾鍾羽 蕤賓宮 夷則商 無射角",
    "林鍾宮 南呂商 應鍾角 太蔟徵 姑洗羽 林鍾宮 南呂商",
    "夷則宮 無射商 黃鍾角 夾鍾徵 仲呂羽 夷則宮 無射商",
    "蕤賓羽 南呂宮 應鍾商 大呂角 姑洗徵 蕤賓羽 南呂宮",
    "林鍾羽 無射宮 黃鍾商 太蔟角 仲呂徵 林鍾羽 無射宮",
    "夷則羽 應鍾宮 大呂商 夾鍾角 蕤賓徵 夷則羽 應鍾宮",
];
fn 核琴图(表: &调表, 单: &mut String) -> 结果<bool> {
    let (mut 律合, mut 声合) = (0, 0);
    for (均, 图) in 影图.iter().enumerate() {
        for (i, 签) in 图.split_whitespace().enumerate() {
            let 声位 = 声
                .iter()
                .position(|s| 签.ends_with(s))
                .ok_or("影图弦签音名待核")?;
            let 名 = 签.trim_end_matches(声[声位]);
            let 图律 = 律.iter().position(|&s| s == 名).ok_or("弦签律名待核")?;
            let 依声 = (均 + 距[声位]) % 12;
            let 得 = 表[均][i];
            律合 += usize::from(图律 == 得);
            声合 += usize::from(图律 == 依声);
            if 图律 != 得 || 图律 != 依声 {
                let 月 = "子丑寅卯辰巳午未申酉戌亥".chars().nth(均).unwrap();
                writeln!(
                    单,
                    "PDF {} 第{}张 建{月}月{}均第{}弦：图录{名}為{}，调弦得{}，按图题五音得{}。",
                    7 + 均 / 4,
                    均 + 1,
                    律[均],
                    i + 1,
                    声[声位],
                    律[得],
                    律[依声]
                )
                .unwrap();
            }
        }
    }
    writeln!(
        单,
        "十二均五音琴图：弦签律名对调弦 {律合}/84，图题五音对弦签律名 {声合}/84。"
    )
    .unwrap();
    Ok(律合 == 84 && 声合 == 84)
}
fn 均主(卷: 卷段, 表: &调表, 单: &mut String) -> 结果<bool> {
    let mut 段 = 片(卷, "黃鍾大呂二均，其宮在", "宮所在處，名為均主")?;
    let (mut 位置, mut 五音) = (0, 0);
    let mut 已 = BTreeSet::new();
    while !段.余.is_empty() {
        let 组 = 均组(&mut 段)?;
        段.须("均，其宮在")?;
        let 弦 = 第几弦(&mut 段)?;
        段.须("之散聲。")?;
        for 均 in 组 {
            if !已.insert(均) {
                return Err("均主表重律".into());
            }
            let 合 = 弦 >= 2 && 表[均][弦] == 均;
            位置 += usize::from(合);
            let 各 = 距.map(|d| {
                let 位 = (均 + d) % 12;
                let 有 = 表[均][2..].contains(&位);
                五音 += usize::from(有);
                format!("{}{}", 律[位], if 有 { "" } else { "(缺)" })
            });
            writeln!(
                单,
                "{}均，书载第{}弦为宫，{}；宫商角徵羽的散声 {}",
                律[均],
                弦 + 1,
                if 合 { "合" } else { "有差" },
                各.join(" ")
            )
            .unwrap();
        }
    }
    if 已.len() != 12 {
        return Err("均主表不足十二律".into());
    }
    writeln!(单, "第三至七弦：均主位置 {位置}/12，逐均五音 {五音}/60").unwrap();
    Ok(位置 == 12 && 五音 == 60)
}
pub(crate) fn 可比音区(琴: 琴) -> bool {
    琴.iter()
        .zip(音区)
        .all(|(音, 高)| (音 + 12 - 琴[0]) % 12 == 高 as usize % 12)
}
fn 读音(段: &mut 卷段) -> 结果<(bool, usize)> {
    Ok((若(段, "少"), 选(段, &声)?))
}
fn 实音(卷: 卷段, 表: &调表, 单: &mut String) -> 结果<bool> {
    let mut 段 = 片(卷, "是上琴大略也。", "黃鍾大呂二均弦音不同")?;
    段.须("是上琴大略也。")?;
    let (mut 实合, mut 少合) = (0, 0);
    let mut 按高 = [0; 7];
    let mut 实名 = [(false, 0); 7];
    for (i, 字) in 弦字.iter().enumerate() {
        let 行 = 段.行();
        段.须(&format!("{字}弦"))?;
        let 徽 = 徽距(&mut 段)?;
        段.须("實音為")?;
        let (少, 名) = 读音(&mut 段)?;
        实名[i] = (少, 名);
        let 得 = (表[0][i] + 徽 as usize) % 12;
        if 得 == 距[名] {
            实合 += 1;
        } else {
            writeln!(
                单,
                "L{行} 第{}弦按徽得{}，书载{}，有差。",
                i + 1,
                律[得],
                声[名]
            )
            .unwrap();
        }
        少合 += usize::from(少 == (i >= 5));
        按高[i] = 音区[i] + 徽;
        段.须(if i < 6 { "；" } else { "。" })?;
    }
    if 可比音区(表[0]) {
        let 合 = 按高
            .iter()
            .zip(实名)
            .filter(|(高, (少, 名))| **高 - 按高[0] == 距[*名] as i32 + 12 * i32::from(*少))
            .count();
        writeln!(
            单,
            "现代定弦旁证：按徽音区对七题 {合}/7，一至六差 {}、二至七差 {} 个律位。",
            按高[5] - 按高[0],
            按高[6] - 按高[1]
        )
        .unwrap();
    } else {
        writeln!(单, "现代定弦旁证：平调散声间距有异，略去音区比较。").unwrap();
    }
    段.须("此古所謂正調也。俗謂正調")?;
    let mut 引 = 片(卷, "世俗琴家謂琴", "世俗儒家謂")?;
    引.须("世俗琴家謂琴")?;
    let mut 俗名 = [(false, 0); 7];
    let (mut 重, mut 同) = (0, 0);
    for (i, 字) in 弦字.iter().enumerate() {
        段.须(&format!("{字}弦散聲為"))?;
        引.须(&format!("第{字}弦為"))?;
        俗名[i] = 读音(&mut 段)?;
        重 += usize::from(读音(&mut 引)? == 俗名[i]);
        同 += usize::from(实名[i] == 俗名[i]);
        段.须("，")?;
        引.须("，")?;
    }
    段.须("非也。")?;
    引.须("其說非也。")?;
    收(段)?;
    收(引)?;
    writeln!(单,"正调七弦：按徽实音 {实合}/7，少字位置 {少合}/7，同列实散音名 {同}/7，俗说两处复引 {重}/7。").unwrap();
    let mut 总 = 片(卷, "總而言之，則黃鍾", "旋相為宮，此之謂也")?;
    总.须("總而言之，則")?;
    let mut 已 = BTreeSet::new();
    let (mut 平, mut 整, mut 宫, mut 首) = (0, 0, 0, 0);
    while !总.余.is_empty() {
        let 组 = 均组(&mut 总)?;
        总.须("調之宮音皆在")?;
        let mut 列 = BTreeSet::from([第几弦(&mut 总)?]);
        while 若(&mut 总, "與") {
            if !列.insert(第几弦(&mut 总)?) {
                return Err("宫弦总说重弦".into());
            }
        }
        for 均 in 组 {
            if !已.insert(均) {
                return Err("宫弦总说重均".into());
            }
            let 合数 = 表[均]
                .iter()
                .zip(俗名)
                .filter(|(得, (_, 名))| **得 == (均 + 距[*名]) % 12)
                .count();
            for (i, &音) in 表[均].iter().enumerate() {
                if (音 == 均) == 列.contains(&i) {
                    宫 += 1;
                } else {
                    writeln!(单, "{}均第{}弦，宫弦总说与定弦有差。", 律[均], i + 1).unwrap();
                }
            }
            首 += usize::from((合数 == 7) == 列.contains(&0));
            if 均 == 0 {
                平 = 合数;
            }
            if 合数 == 7 {
                整 += 1;
                writeln!(单, "{}均散声七弦与所引俗序同律。", 律[均]).unwrap();
            }
        }
        总.须(if 已.len() == 12 { "。" } else { "，" })?;
    }
    if 已.len() != 12 {
        return Err("宫弦总说不足十二均".into());
    }
    writeln!(单, "俗序对平调散声 {平}/7，在十二均中七弦同律 {整}/12。").unwrap();
    writeln!(
        单,
        "宫弦总说对七弦 {宫}/84，首弦为宫对七弦俱合俗序 {首}/12。"
    )
    .unwrap();
    Ok([实合, 少合, 重, 同] == [7; 4] && 平 == 0 && 宫 == 84 && 首 == 12)
}
fn 黄钟五调(卷: 卷段, 表: &调表, 名表: [&str; 12], 单: &mut String) -> 结果<bool> {
    let mut 段 = 片(
        卷,
        "俗名縵角調者，古之黃鍾角也",
        "以上五調，皆以第三弦黃鍾為主",
    )?;
    let (mut 声合, mut 弦合, mut 名合) = (0, 0, 0);
    let mut 已 = BTreeSet::new();
    for _ in 0..5 {
        let 行 = 段.行();
        段.须("俗名")?;
        let 名 = 段.至("者，古之黃鍾")?;
        let 黄声 = 选(&mut 段, &声)?;
        if !名.ends_with('調') || !已.insert(黄声) {
            return Err("黄钟五调调名或重音待核".into());
        }
        段.须("也，此調以")?;
        let 宫 = (12 - 距[黄声]) % 12;
        名合 += usize::from(名表[宫] == 名);
        let mut 见 = BTreeSet::from([黄声]);
        for _ in 0..4 {
            let 音 = 选(&mut 段, &律)?;
            段.须("為")?;
            let s = 选(&mut 段, &声)?;
            段.须("，")?;
            if !见.insert(s) {
                return Err("黄钟五调句中重音".into());
            }
            let 推 = (宫 + 距[s]) % 12;
            if 推 == 音 {
                声合 += 1;
            } else {
                writeln!(单, "L{行} {名}{}书为{}，推为{}", 声[s], 律[音], 律[推]).unwrap();
            }
        }
        段.须("故其宮音在")?;
        let 弦 = 第几弦(&mut 段)?;
        段.须("之散聲。")?;
        弦合 += usize::from(表[宫][弦] == 宫 && 表[宫][2] == 0);
    }
    收(段)?;
    writeln!(
        单,
        "黄钟分别居五音：原书另列四音 {声合}/20，宫弦及第三弦黄钟 {弦合}/5，俗名对指法 {名合}/5"
    )
    .unwrap();
    Ok(声合 == 20 && 弦合 == 5 && 名合 == 5)
}
fn 间勾(卷: 卷段, 表: &调表, 单: &mut String) -> 结果<bool> {
    let mut 段 = 片(卷, "凡察五音為均，", "其按弦而調之也")?;
    段.须("凡察五音為均，當依琴家調弦之法：下生者撮")?;
    fn 撮隔(段: &mut 卷段, 名: &str) -> 结果<(usize, usize)> {
        let 撮 = 段.数("，中間隔")?;
        let 隔 = if 若(段, "兩") {
            2
        } else {
            crate::刊数::算例数(段.数字串()?)?
        };
        段.须(&format!("弦，謂之{名}間勾"))?;
        if !(2..=7).contains(&撮) || 隔 > 5 {
            return Err("间勾弦数超出七弦".into());
        }
        Ok((撮 as usize, 隔 as usize))
    }
    let (大, 大隔) = 撮隔(&mut 段, "大")?;
    段.须("；上生者撮")?;
    let (小, 小隔) = 撮隔(&mut 段, "小")?;
    段.须("。五音，")?;
    let mut 对 = Vec::new();
    let (mut 生合, mut 重合) = (0, 0);
    for i in 0..5 {
        let 甲 = 选(&mut 段, &声)?;
        let 乙 = 选(&mut 段, &声)?;
        let 接 = 对.last().is_none_or(|&(_, 前)| 前 == 甲) && 对.iter().all(|&(起, _)| 起 != 甲);
        对.push((甲, 乙));
        段.须(if i < 4 {
            "相生，"
        } else {
            "則不相生。"
        })?;
        生合 += usize::from(
            接 && ((距[乙] + 12 - 距[甲]) % 12 == 7) == (i < 4) && (i < 4 || 乙 == 对[0].0),
        );
    }
    段.须("其相生者，大、小間勾皆合，不相生者則不合也。夫")?;
    for (i, 各) in 对.into_iter().enumerate() {
        let 甲 = 选(&mut 段, &声)?;
        段.须("與")?;
        let 乙 = 选(&mut 段, &声)?;
        重合 += usize::from((甲, 乙) == 各);
        段.须(match i {
            3 => "合，而",
            4 => "獨不合者，",
            _ => "合，",
        })?;
    }
    段.须(
        "蓋音數之窮歟！其散彈而調之也，除宮角不合外，餘音皆合；因其不合處而宮角二音昭然可辨矣。",
    )?;
    let 行 = 段.行();
    段.须("是故大間勾中有不合者，則小弦為")?;
    let 大尾 = 选(&mut 段, &声)?;
    段.须("，大弦為")?;
    let 大首 = 选(&mut 段, &声)?;
    段.须("；小間勾中有不合者，則大弦為")?;
    let 小首 = 选(&mut 段, &声)?;
    段.须("，小弦為")?;
    let 小尾 = 选(&mut 段, &声)?;
    段.须("。")?;
    收(段)?;
    let 隔合 = (大, 大隔, 小, 小隔) == (4, 2, 3, 1);
    writeln!(
        单,
        "撮数对间隔{}，五音相生次序 {生合}/5，两句逐对 {重合}/5。",
        if 隔合 { "合" } else { "有差" }
    )
    .unwrap();
    let (mut 相符, mut 总, mut 例外, mut 辨出) = (0, 0, 0, 0);
    for (均, 弦) in 表.iter().enumerate() {
        let mut 可辨 = false;
        for (名, 撮, 律距, 首音, 尾音) in [("大", 大, 7, 大首, 大尾), ("小", 小, 5, 小首, 小尾)]
        {
            for (i, 窗) in 弦.windows(撮).enumerate() {
                let (甲, 乙) = (窗[0], 窗[撮 - 1]);
                let 异 = (乙 + 12 - 甲) % 12 != 律距;
                let 诀中 = 甲 == (均 + 距[首音]) % 12 && 乙 == (均 + 距[尾音]) % 12;
                可辨 |= 异 && 诀中;
                例外 += usize::from(异);
                总 += 1;
                if 异 == 诀中 {
                    相符 += 1;
                } else {
                    writeln!(
                        单,
                        "L{行} {}均{名}间勾第{}、{}弦 {}、{}，辨音诀有差。",
                        律[均],
                        i + 1,
                        i + 撮,
                        律[甲],
                        律[乙]
                    )
                    .unwrap();
                }
            }
        }
        辨出 += usize::from(可辨);
    }
    writeln!(
        单,
        "散弦间勾：律距对辨音诀 {相符}/{总}，不相生 {例外} 对，各均可从不合处辨音 {辨出}/12。"
    )
    .unwrap();
    Ok(隔合 && 生合 == 5 && 重合 == 5 && 相符 == 总 && 辨出 == 12)
}

pub(crate) fn 内六<'a>(文: &'a str, 行尾: &'a [usize]) -> 结果<卷段<'a>> {
    卷段::新(文, 行尾, "## 律吕精义·内篇卷六", "## 律吕精义·内篇卷七")
}
pub(crate) fn 定调<'a>(
    卷: 卷段<'a>, 单: &mut String
) -> 结果<(调表, [&'a str; 12], bool)> {
    let (表, 长合) = 长路(卷, 读平调(卷)?, 单)?;
    let (名, 短合) = 短句(卷, &表, 单)?;
    Ok((表, 名, 长合 && 短合))
}
// 固定所看弦号，只比较十二律的律名。忽略八度；从每琴第一弦减起则得到移调不变的间距。
fn 辨均(表: &调表, 名: [&str; 12], 单: &mut String) {
    let 相对 = 表.map(|琴| 琴.map(|音| (音 + 12 - 琴[0]) % 12));
    let 类 = 相对.iter().collect::<BTreeSet<_>>().len();
    let 组合同 = (0..12).all(|i| (0..i).all(|j| (相对[i] == 相对[j]) == (名[i] == 名[j])));
    writeln!(
        单,
        "附算 忽略整体移调，七弦间距共 {类} 类，与五套指法逐对{}",
        if 组合同 { "同组" } else { "分组有差" }
    )
    .unwrap();
    for 弦数 in 1..=7 {
        let mut 可用 = Vec::new();
        for 掩 in 1u8..128 {
            if 掩.count_ones() != 弦数 {
                continue;
            }
            let 可辨 = (0..12).all(|i| {
                (0..i).all(|j| {
                    全弦
                        .iter()
                        .any(|&k| 掩 & (1 << k) != 0 && 表[i][k] != 表[j][k])
                })
            });
            if 可辨 {
                可用.push(
                    全弦
                        .iter()
                        .filter(|&&k| 掩 & (1 << k) != 0)
                        .map(|&k| 弦字[k])
                        .collect::<String>(),
                );
            }
        }
        if !可用.is_empty() {
            writeln!(
                单,
                "附算 固定弦号、按散声律名分辨十二均，最少 {弦数} 弦，共 {} 组：{}",
                可用.len(),
                可用.join("、")
            )
            .unwrap();
            return;
        }
    }
    writeln!(单, "附算 七弦散声律名仍有重表").unwrap();
}

pub(crate) fn 核书(正文: &str) -> 结果<(String, bool)> {
    let (文, 行尾) = 连文(正文);
    let 卷 = 内六(&文, &行尾)?;
    let mut 单 = String::new();
    let (表, 名, mut 合) = 定调(卷, &mut 单)?;
    合 &= 核琴图(&表, &mut 单)?;
    合 &= 均主(卷, &表, &mut 单)?;
    合 &= 实音(卷, &表, &mut 单)?;
    合 &= 黄钟五调(卷, &表, 名, &mut 单)?;
    合 &= 间勾(卷, &表, &mut 单)?;
    辨均(&表, 名, &mut 单);
    Ok((单, 合))
}

#[cfg(test)]
mod 复验 {
    use super::*;
    const 原: &str = include_str!("../../文本底稿/乐律全书·律吕精义.md");

    #[test]
    fn 原刊长短两路与琴图() {
        let (单, 合) = 核书(原).unwrap();
        assert!(合);
        for 句 in [
            "逐弦 77/77",
            "弦签律名对调弦 84/84",
            "律距对辨音诀 108/108",
            "所称调名 5/5",
        ] {
            assert!(单.contains(句), "{句}");
        }
    }
    #[test]
    fn 五段同名收句各自对段首() {
        for (旧, 新) in [
            ("正調", "清商"),
            ("縵角", "縵宮"),
            ("縵宮", "縵角"),
            ("緊羽", "清商"),
            ("清商", "緊羽"),
        ] {
            let 针 = format!("同名{旧}，高下不同");
            assert_eq!(原.matches(&针).count(), 1);
            let (单, 合) = 核书(&原.replace(&针, &format!("同名{新}，高下不同"))).unwrap();
            assert!(!合 && 单.contains("所称调名 4/5") && 单.contains("逐弦 77/77"));
        }
    }
    #[test]
    fn 逐弦全合仍须覆盖十二均() {
        let 试 = 原.replace("大呂調縵三弦，即夷則調", "黃鍾調縵三弦，即林鍾調");
        let (单, 合) = 核书(&试).unwrap();
        assert!(!合 && 单.contains("逐弦 77/77") && 单.contains("含起琴） 11/12"));
        let 重 = 原.replace("復縵一六即古太蔟調", "復縵一一即古太蔟調");
        assert!(核书(&重).unwrap_err().contains("重复调弦"));
    }
    #[test]
    fn 固定弦识均有四种最小选法() {
        let (单, _) = 核书(原).unwrap();
        assert!(单.contains("共 5 类，与五套指法逐对同组"));
        assert!(单.contains("最少 5 弦，共 4 组：一二三四五、二三四五六、一三四五七、三四五六七"));
        let mut 同琴 = String::new();
        辨均(&[[0; 7]; 12], ["同"; 12], &mut 同琴);
        assert!(同琴.contains("七弦散声律名仍有重表"));
    }
}
