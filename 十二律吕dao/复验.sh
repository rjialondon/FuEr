#!/bin/sh
# 只在临时副本换字，核实退出码和各孔回单。
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
original="$here/../文本底稿/乐律全书·律吕精义.md"
work=$(mktemp -d "${TMPDIR:-/tmp}/fuer-test.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 2' HUP INT TERM
mode=
chart_sample=
page_sample=
extra_guan=
check() {
    label=$1; book=$2; want=$3
    shift 3
    got=0
    "$here/复跑.sh" ${mode:+"$mode"} "$book" ${chart_sample:+"$chart_sample"} ${page_sample:+"$page_sample"} ${extra_guan:+"$extra_guan"} > "$work/回单" 2>&1 || got=$?
    if [ "$got" != "$want" ]; then cat "$work/回单" >&2; echo "$label 应退 ${want}，实退 $got" >&2; exit 1; fi
    for line do
        grep -F -e "$line" "$work/回单" >/dev/null || { cat "$work/回单" >&2; echo "$label 缺 $line" >&2; exit 1; }
    done
    echo "$label 通过（退 ${got}）"
}
change() {
    OLD="$1" NEW="$2" perl -0777 -pe 'BEGIN {$a=$ENV{OLD};$b=$ENV{NEW}} $n=s/\Q$a\E/$b/g; die "expected exactly one edit" unless $n==1' "$original" > "$work/试本"
}
zeyu_book() {
    sed -n '740p;818,892p' "$original" >"$work/积"
    sed 's/五百二十一忽/五百二十二忽/g' "$work/积" >"$work/增"
    sed 's/五百二十一忽/五百二十忽○/g' "$work/积" >"$work/减"
    test "$(grep -c '五百二十一忽' "$work/积")" = 2
}
check_zeyu() (
    mode=--实积择余
    zeyu_book
    check 只取径求幂与实积 "$work/积" 0 '断第10格倍律無射' '径起 位13 合动作21945524224/68719476736 异码路233220' '径起 位14 合动作68719476736/68719476736 异码路945773' '纸起 位14 合动作0'
    cmp "$work/回单" "$here/验例/实积择余回单.txt"
    check 夷则置得同增一忽 "$work/增" 0 '径起 位13 合动作1513086976/68719476736 异码路60556' '径起 位14 合动作0' '断第32格半律夷則'
    sed 's/五百二十忽○/五百二十忽/g' "$work/减" >"$work/漏圈"
    check 减一忽又漏圈 "$work/漏圈" 2 '立方分三位组或位后占圈缺读' '缺读'
    check 夷则置得同减一忽 "$work/减" 1 '径起首通0 首次任取均通0' '断第32格半律夷則'
    sed 's/七千二百九十八除之/七千二百九十九除之/g' "$work/积" >"$work/异"
    check 三十五除数同增末一 "$work/异" 1 '同法35/35' '刊率不合六步取位'
)
check_huanfa() (
    mode=--实积换法
    zeyu_book
    check 一换七十路 "$work/积" 0 '舍转弃 合10/35 换法首格 22 23 24 25 26 27 28 29 30 31' '不换合0/2 一换合10/70 异码路6' '格35 半律應鍾'
    cmp "$work/回单" "$here/验例/实积换法回单.txt"
    check 增一忽后恒舍也能通 "$work/增" 0 '不换合1/2 一换合13/70' '弃转舍 合9/35'
    check 减一忽后无路 "$work/减" 1 '不换合0/2 一换合0/70'
    sed 's/內徑五分/內徑六分/' "$work/积" >"$work/异"
    check 起径增一分 "$work/异" 1 '径起在首格上'
)
check_liuwei() (
    mode=--实积留尾
    zeyu_book
    check 三百六十尾逆查 "$work/积" 0 '合动作21945524224 异码路233220' '分别补零必断23 贯通路本可带零7 逐格两法皆有见证36/36'
    cmp "$work/回单" "$here/验例/实积留尾回单.txt"
    check 增一忽倒接 "$work/增" 0 '合动作1513086976 异码路60556'
    check 减一忽倒接 "$work/减" 1 '合动作0 异码路0' '径起无尾能续'
    sed 's/五百二十一忽為實/五百二十二忽為實/' "$work/积" >"$work/异"
    check 只改夷则所置 "$work/异" 1 '前得97435941693521 今置97435941693522 相离'
)
check_shuangbiao() (
    mode=--实积双表
    # 取术行按行首切，保留卷一长率上方空行。
    sed -n '71,72p;740p;818,1012p' "$original" >"$work/双"
    check 双表与两率 "$work/双" 0 '立成截两位与逐句印码同36/36' '长率 十四位强制前码 双法俱离2/35' '长率 位15 短表弃36舍36 立成弃25舍36' '长率固定法首通15 两端全通17'
    cmp "$work/回单" "$here/验例/实积双表回单.txt"
    sed 's/二四二五四五太蔟/二四二五四六太蔟/' "$work/双" >"$work/异"
    check 大吕只增长表最末一位 "$work/异" 1 '立成截两位与逐句印码同36/36' '长率固定法首通0 两端全通0'
    sed 's/黃鍾○二四五五二三一八/黃鍾二四五五二三一八/' "$work/双" >"$work/异"
    check 半黄钟少首圈 "$work/异" 2 '旁通缺读「半律實積：（百十分）」' '缺读'
)
# 取首方仍要卷二周径相求与卷三径求幂。其余只用短表，删去立成数和乘除。
check_chuan_true() (
    mode=--七栏连推
    check 原读连传 "$original" 2 '通长定数折半2/2 置243 得244 缺项2 异项1 两侧同合242/245' '置蕤賓正律內周 第19步 置92432930宽10刊低'
    cmp "$work/回单" "$here/验例/七栏连推回单.txt"
    seven_hide
    sed -n '356,367p' "$original" >"$work/引"
    cat "$work/引" "$work/蒙影" >"$work/影续"
    check 六处影读去率 "$work/影续" 0 '通长定数折半2/2 置245 得245 缺项0 异项0 两侧同合245/245'
    cmp "$work/回单" "$here/验例/七栏连推影读回单.txt"
    sed 's/二十八分○六毫一絲五忽五微一纖/二十八分○六毫一絲五忽五微○纖/g' "$work/影续" >"$work/减纤"
    check 无射前后同减一纤 "$work/减纤" 1 '置南呂半律通長 第34步' '得280615500宽10刊低' '置無射半律通長 第35步 置280615500宽10刊低' '置244 得244 缺项0 异项2 两侧同合243/245'
    sed 's/置黃鍾正律通長一尺/置黃鍾正律通長九寸/' "$work/影续" >"$work/短寸"
    check 正律起长少一寸 "$work/短寸" 1 '折半0/2' '置244 得245 缺项0 异项1 两侧同合244/245'
)
check_chuan_chain() (
    mode=--实积续商
    check 实积全本 "$original" 0 '逐句48 接续5 纸面点0 径起3 首刊率接续1 径起1'
    cmp "$work/回单" "$here/验例/实积续商回单.txt"
    sed -n '740p;818,892p' "$original" >"$work/积"
    check 只留首方首乘与实积 "$work/积" 0 '同法35/35'
    cmp "$work/回单" "$here/验例/实积续商回单.txt"
    sed 's/七千二百九十八除之/七千二百九十七除之/g' "$work/积" >"$work/异"
    check 同减末一 "$work/异" 1 '首除112246204830937297 同法35/35' '逐句48 接续5 纸面点0 径起3 首刊率接续1 径起0'
    sed 's/七千二百九十八除之/七千二百九十九除之/g' "$work/积" >"$work/异"
    check 同增末一 "$work/异" 0 '首除112246204830937299 同法35/35' '逐句48 接续5 纸面点0 径起3 首刊率接续1 径起1'
    change_row 824 '四百二十五忽為實' '四百二十六忽為實'
    check 只换大吕所置 "$work/试本" 1 '置大呂倍律實積 前得3499780694152425 今置3499780694152426 相离'
)
check_chuan_digits() (
    mode=--实积传位
    check 传商从十二至二十位 "$original" 0 '弃界-1,1 舍界-1,1 弃合1 舍合1' '径舍 位13 合35/36' '径弃 位14 合36/36' '径舍 位14 合36/36' '径起全通14/18 首通弃14舍14 纸面点全通0/18'
    cmp "$work/回单" "$here/验例/实积传位回单.txt"
    sed -n '740p;818,892p' "$original" >"$work/积"
    sed 's/七千二百九十八除之/七千二百九十九除之/g' "$work/积" >"$work/异"
    check 径起也通却非原根取位 "$work/异" 1 '首除112246204830937299 同法35/35' '弃合0 舍合0'
    change_row 824 '七千二百九十八除之' '七千二百九十九除之'
    check 中途换率 "$work/试本" 1 '同法34/35' '本试要求整表同一刊率'
    change_row 740 '內徑五分' '內徑六分'
    check 试把起径增一分 "$work/试本" 1 '径起在首格上'
)

# 七栏反率全程不送乘除词。裁本保留首尾题，六处试读只在临时目录发生。
seven_hide() {
    sed -n '368,892p' "$original" >"$work/裁"
    sed '61s/二寸八分○六毫一線/二十八分○六毫一絲/;63s/二寸八分○六毫一絲/二十八分○六毫一絲/;201s/九線/九絲/;331s/九分二厘四毫/九分三厘四毫/;349s/十億承之/十億乘之/;421s/十憶/十億/' "$work/裁" >"$work/影"
    for t in 裁 影; do
        perl -pe 'BEGIN {$n=0} $n+=s/為實，以(?:(?!。).)*?除之，得/為實，蒙，得/g; END{die "遮数非245" unless $n==245}' "$work/$t" >"$work/蒙$t"
    done
}
check_seven_hidden() (
    mode=--七栏反率
    seven_hide
    check 七栏原读 "$original" 2 '余243句' '单撤唯一 置蕤賓正律內周'
    cmp "$work/回单" "$here/验例/七栏反率回单.txt"
    check 遮去全部乘除及立成 "$work/蒙裁" 2 '单撤唯一 置蕤賓正律內周'
    cmp "$work/回单" "$here/验例/七栏反率回单.txt"
    check 六处试读再遮 "$work/蒙影" 0 '余245句' '各句可同率，无需撤句'
    cmp "$work/回单" "$here/验例/七栏反率影读回单.txt"
    change_row 436 得二寸一分 得二寸二分
    check 两处错数 "$work/试本" 2 '单撤无解'
    sed '5s/，為大呂。/，為太蔟。/' "$work/蒙影" >"$work/试本"
    check 律序乱 "$work/试本" 2 '旁通缺读「置黃鍾倍律通長」'
)
check_seven_digit() (
    mode=--七栏辨位
    seven_hide
    check 单字全试 "$original" 2 '置试62 容1' '得试62 容0' '共试124 容1' '位权1000000 原2 候3'
    cmp "$work/回单" "$here/验例/七栏辨位回单.txt"
    sed '69s/得二寸一分/得二寸二分/' "$work/蒙影" >"$work/试本"
    check 另造外周得误 "$work/试本" 1 '单撤唯一 置黃鍾倍律外周' '位权10000000 原2 候1' '容得' '置试71 容0' '得试71 容1'
)
check_seven_grid() (
    mode=--七栏求商
    seven_hide
    check 反率后求商 "$original" 2 '余242句' '公比六次方为二 下容1 上容1' '共48 端验0110' '共23 端验0110' '共11 端验0110'
    cmp "$work/回单" "$here/验例/七栏求商回单.txt"
    sed -n '/^公比六次方为二 /,$p' "$work/回单" | sed '$d' >"$work/余句"
    check 七栏试读再遮 "$work/蒙影" 0 '余245句' '弃1029302236 舍1029302237' '弃1059463094 舍1059463094'
    cmp "$work/回单" "$here/验例/七栏求商影读回单.txt"
    sed -n '/^公比六次方为二 /,$p' "$work/回单" | sed '$d' | cmp - "$work/余句"
    "$here/复跑.sh" --七栏验端 >"$work/验端" 2>&1 || { cat "$work/验端" >&2; exit 1; }
    cmp "$work/验端" "$here/验例/七栏验端回单.txt"
    echo '七栏验端七判 通过（退 0）'
)

# 每项先核原单，再只在临时本改一处。两端共改用于查算式能否随着上游变化。
check_fan_sections() (
    q_start 范议分器 1 '两组轻重语所在 内九磬 宋史鐘 通考鐘'
    chart_sample="$here/验例/范议史录.txt"
    page_sample="$here/验例/范议考录.txt"
    extra_guan="$work/影"
    sed '2s/黃鐘之磬/黃鐘之鐘/' "$here/验例/范议影录.txt" >"$extra_guan"
    check 只换哈佛 "$original" 1 '全引对哈佛0 国图1'
    change_row 2194 黃鍾之磬最 黃鍾之鐘最
    check 底稿换器 "$work/试本" 1 '全引对哈佛1 国图0' '内九鐘 宋史鐘 通考鐘'
    sed 's/黃鐘之磬/黃鐘之鐘/g' "$here/验例/范议影录.txt" >"$extra_guan"
    check 试同器名 "$work/试本" 0 '全引对哈佛1 国图1' '内九鐘 宋史鐘 通考鐘'
    extra_guan=
    sed '2s/今之十二磬/最薄而轻今之十二磬/' "$here/验例/范议考录.txt" >"$work/考"
    page_sample="$work/考"
    check 重出两段 "$original" 2 '两段未能分定'
    sed '2s/此出於自然/此出於别处/' "$here/验例/范议考录.txt" >"$work/考"
    check 有石无自然 "$original" 2 '磬段石、律、自然 1、1、0'
    page_sample=
    sed 's/論$/述/' "$here/验例/范议史录.txt" >"$work/史"
    chart_sample="$work/史"
    check 史失磬题 "$original" 2 '論磬曰'
)
song_both() {
    chart_sample="$work/史"
    page_sample="$work/考"
    base="$here/../影本旁证/宋磬旁读"
    for pair in "宋史两段 史" "通考一段 考"; do
        set -- $pair
        sed "s/$from/$to/" "$base/$1.txt" >"$work/$2"
    done
    change_row 2194 "$from" "$to"
}
check_song_weight() (
    q_start 宋磬轻重 0 '同面逐重286，两等首尾最4，两等逐重0'
    change_row 2194 漸厚而重 漸厚而輕
    check 引句反向 "$work/试本" 1 '不合并试重'
    change_row 2194 三寸五分 三寸六分
    check 独改尾数 "$work/试本" 1 '不合并试重'
    from=三寸五分; to=三寸七分
    song_both
    check 三处同增二分 "$work/试本" 0 '整分共3003种' '整分能逐重1'
    from=三寸五分; to=三寸五分一厘
    song_both
    check 尾有厘 "$work/试本" 2 '尾非整分'
)
check_song_lattice() (
    q_start 宋磬试格 0 '跨档增19228 平0'
    grep -F '大吕243格 太簇300格 后接450978066种' "$work/回单" >/dev/null
    from=三寸五分; to=三寸二分
    song_both
    check 整分仅一排 "$work/试本" 0 '整分 厚序1 首尾最0 跨档增0 平0 减1' '三格双向核算3/3'
    from=三寸五分; to=三寸一分
    song_both
    check 整分无位 "$work/试本" 2 '整分不能列十二厚'
    chart_sample="$work/史"
    page_sample=
    sed 's/九分寸之六/九分寸之五/' "$base/宋史两段.txt" >"$chart_sample"
    check 鼓博变分子 "$original" 1 '鼓博（分）史 590/9→60 考 200/3→60' '不合并试重'
)
check_song_bounds() (
    q_start 宋磬还界 0 '格距须严格小于735/829分'
    grep -F '重比严格小于4293/4300。排除逐件重1' "$work/回单" >/dev/null
    grep -F '舍余 21 22 31 31 32 32 33 33 34 34 35 35 邻同5处' "$work/回单" >/dev/null
    from=三寸五分; to=三寸六分
    song_both
    check 尾增一分 "$work/试本" 0 '严格小于816/829分' '每分1格 最大重比2187/2200 能逐重0' '排除逐件重0'
    from=三寸五分; to=三寸七分
    song_both
    check 尾增二分 "$work/试本" 0 '严格小于897/829分' '每分1格 最大重比567/550 能逐重1'
    from=三寸五分; to=三寸九分
    song_both
    check 试格上限 "$work/试本" 0 '严格小于1059/829分' '变重11次'
    sed 's/股长尺八寸/股长尺九寸/' "$base/通考一段.txt" > "$page_sample"
    chart_sample="$base/宋史两段.txt"
    check 一书反例 "$original" 1 '史 200→180 考 200→190' '不合并试重'
)

q_start() {
    mode=--"$1"
    check "$1原单" "$original" "$2" "$3"
    cmp "$work/回单" "$here/验例/${1}回单.txt"
}
check_q_tang() (
    q_start 唐志三积 1 '三积回列 内十3/3 唐志3/3'
    change_row 2390 一黍之廣 一黍之重
    check 广误重 "$work/试本" 1 '三积回列 内十2/3 唐志3/3' '所列四处之外仍有异文'
    chart_sample="$work/唐"
    sed 's/亦可以制律/亦可以製律/;s/法數而制之/法數而製之/;s/其法具存/其法俱存/;s/焉此君子/焉此古之君子/' "$here/验例/唐志三积原引.txt" > "$chart_sample"
    check 试同四处 "$original" 0 '三积回列 内十3/3 唐志3/3' '余文逐字同'
    sed 's/分寸龠合銖兩/分寸銖兩龠合/' "$here/验例/唐志三积原引.txt" > "$chart_sample"
    check 唐换回列 "$original" 1 '内十3/3 唐志1/3'
    change_row 2390 是三物者 是四物者
    check 缺三物 "$work/试本" 2 '缺读'
)
check_q_four() (
    q_start 四器存亡 1 '两字具可对其何'
    change_row 2392 度具長 度長
    check 脱具 "$work/试本" 2 '度与长之间'
    change_row 2392 三者雖亡 二者雖亡
    check 亡数异 "$work/试本" 1 '器4 亡2 存1 推3' '内十1/2 通考2/2'
    sed '2392s/度具長/度其長/;2392s/從可推/從何推/' "$original" > "$work/二字"
    check 试同二字 "$work/二字" 0 '两字其何对其何'
    chart_sample="$work/通"
    sed 's/多少则谓之量/多少则谓之度/' "$here/验例/通考四器原引.txt" > "$chart_sample"
    check 通考改量 "$work/二字" 1 '内十2/2 通考1/2'
    sed 's/从何推/从推/' "$here/验例/通考四器原引.txt" > "$chart_sample"
    check 脱何 "$original" 2 '从与推之间'
)
check_q_all() (
    q_start 法马全配 0 '0至1326铢可配1327/1327 互补同数1327/1327'
    change_row 2386 三十二龠 三十一龠
    check 斤少一龠 "$work/试本" 1 '单档古铢对粒20/21 对时秤21/21' '配法峰2752种'
    change_row 2376 二分半 二分
    check 一铢少半分 "$work/试本" 1 '单档古铢对粒21/21 对时秤20/21'
    change_row 2376 三銖： 二銖：
    check 三铢重题 "$work/试本" 1 '名序异，不按原档合配'
    change_row 2386 三十二龠 三十二
    check 失龠 "$work/试本" 2 '缺读'
)
check_q_missing() (
    q_start 法马缺档 0 '逐缺一件，余量无内缺19/21，接段300次'
    change_row 2382 四龠黍 五龠黍
    check 二两黍异 "$work/试本" 1 '单档古铢对粒20/21' '去第1档1铢，余1325铢，自零连至0铢，内部缺1、1324' '去第21档384铢，余942铢，自零连至942铢，内部缺无'
    change_row 2386 半斤： 一斤：
    check 缺半斤 "$work/试本" 1 '名序异，不按原档合配'
    change_row 2376 一百黍之重 一百黍
    check 一铢缺重 "$work/试本" 2 '缺读'
)
check_q_back() (
    q_start 法马倒验 0 '逐重合1327/1327'
    change_row 2386 半斤： 一斤：
    check 半斤异题 "$work/试本" 1 '名序异，不按原档合配'
    change_row 2386 十六龠 十六
    check 半斤漏龠 "$work/试本" 2 '缺读'
)

check_q_pages() (
    q_start 两引对影 1 '底稿对哈佛2/6 对国图2/6 两影互同6/6'
    change_row 2392 度具長 度其長
    check 试同其 "$work/试本" 1 '底稿对哈佛3/6 对国图3/6 两影互同6/6'
    sed '2390s/亦可以製律/亦可以制律/;2390s/法數而製之/法數而制之/;2390s/其法俱存/其法具存/;2392s/度具長/度其長/' "$original" > "$work/试同四"
    check 试同四组 "$work/试同四" 0 '底稿对哈佛6/6 对国图6/6 两影互同6/6'
    chart_sample="$work/影"
    sed '2s/從可推/從何推/' "$here/../影本旁证/卷十两引/两引影录.txt" > "$chart_sample"
    check 国图试何 "$work/试同四" 1 '底稿对哈佛6/6 对国图5/6 两影互同5/6'
    sed '1s/度其長 //' "$here/../影本旁证/卷十两引/两引影录.txt" > "$chart_sample"
    check 少一组 "$original" 2 '缺读'
)

si_start() {
    mode=--"$1"
    check "$1原单" "$original" "$2" "$3"
    cmp "$work/回单" "$here/验例/${1}回单.txt"
    chart_sample="$here/验例/四钟周礼.txt"
    page_sample="$here/验例/四钟注疏.txt"
}
check_si_positions() (
    si_start 四钟定位 0 '四辰同名4/4'
    change_row 2120 圜鍾在卯 圜鍾在寅
    check 圜移寅 "$work/试本" 1 '四辰同名3/4'
    change_row 2120 一律三呂 二律二呂
    check 阴阳异 "$work/试本" 1 '内九刊2律2吕'
    sed 's/圜鍾夾鍾/圜鍾林鍾/' "$page_sample" > "$work/疏"
    page_sample="$work/疏"
    check 疏别名异 "$original" 1 '圜鍾在卯 本名林鍾'
    page_sample="$here/验例/四钟注疏.txt"
    sed 's/應鐘、南呂/大呂、南呂/' "$chart_sample" > "$work/经"
    chart_sample="$work/经"
    check 大师失应 "$original" 1 '见0处'
    change_row 2120 圜鍾在卯 圜鍾卯
    check 钟缺在 "$work/试本" 2 '缺读'
)
check_si_steps() (
    si_start 三祭生声 0 '对内五步合16/16'
    sed -n '1,/未读周礼经句/p' "$work/回单" > "$work/先"
    sed 's/圜鐘為宮/函鐘為宮/;s/南呂為羽/大呂為羽/;s/大呂為角/南呂為角/' "$chart_sample" > "$work/经"
    chart_sample="$work/经"
    check 经改三位 "$original" 1 '揭经律名同9/12'
    sed -n '1,/未读周礼经句/p' "$work/回单" | cmp "$work/先" -
    echo '换经不改先算 通过'
    chart_sample="$here/验例/四钟周礼.txt"
    change_row 2733 某律為角 某律為商
    check 朱引改角 "$work/试本" 1 '揭经律名同12/12'
    sed 's/無射上生中呂/無射下生中呂/' "$page_sample" > "$work/疏"
    page_sample="$work/疏"
    check 天逆生 "$original" 1 '对内五步合15/16'
    sed 's/無射上生中呂/無射生中呂/' "$here/验例/四钟注疏.txt" > "$work/疏"
    check 缺生向 "$original" 2 '缺读'
)
check_si_length() (
    si_start 三祭还分 1 '单步同15/16 连推同11/16'
    change_row 1254 七千一百五十三 七千一百五十二
    check 原差减一 "$work/试本" 1 '差7153忽' '明言少7152/59049寸。回黄对题4/5'
    change_row 1254 長八寸五萬九千○四十九 長八寸五萬九千四十九
    check 省百位圈 "$work/试本" 1 '原题母「五萬九千四十九」差母「五萬九千○四十九」' '回黄对题5/5'
    change_row 1254 長八寸五萬九千○四十九 長八寸五萬九千一百四十九
    check 百位填一 "$work/试本" 1 '内四题长8又51896/59149寸' '回黄对题4/5'
    change_row 1552 四線六忽 四絲六忽
    check 试丝仍差 "$work/试本" 1 '单位字合12/12' '回黄比524288/531441 差7153忽' '单步同15/16 连推同11/16'
    change_row 1548 南呂長五寸三分 南呂長五寸四分
    check 南移一分 "$work/试本" 1 '点笙环同10/12' '单步同9/16 连推同9/16'
    change_row 1552 四線六忽 四線五忽
    check 仲移一忽 "$work/试本" 1 '天仲呂上生黃鍾 单步商524286忽余2' '差7153忽'
    change_row 1548 南呂長五寸三分 南呂長五寸九分
    check 九进越位 "$work/试本" 2 '蔡表寸下满九'
    change_row 1564 黃鍾生林鍾 黃鍾生夾鍾
    check 点笙断步 "$work/试本" 2 '点笙环不全'
)
check_si_bamboo() (
    si_start 三竹配宫 1 '相宜二名逐字同1/2'
    change_row 1920 園鍾 圜鍾
    check 试圜 "$work/试本" 0 '相宜二名逐字同2/2' '天大于地3/3'
    change_row 1916 孤竹之管，倍律 孤竹之管，半律
    check 孤换半 "$work/试本" 1 '试孤竹配半律夾鍾'
    change_row 1832 夾鍾長一尺六寸八分一厘七毫 夾鍾長一尺六寸八分一厘六毫
    check 移管一毫 "$work/试本" 1 '共合107/108' '试孤竹配倍律夾鍾 长16816'
    sed 's/雷鼗，孤竹/雷鼗，孫竹/' "$chart_sample" > "$work/经"
    chart_sample="$work/经"
    change_row 1920 園鍾 圜鍾
    check 换经竹 "$work/试本" 1 '天经圜鍾孫竹' '相宜二名逐字同2/2'
    chart_sample="$here/验例/四钟周礼.txt"
    sed 's/山北者雲和/山南者雲和/' "$page_sample" > "$work/疏"
    page_sample="$work/疏"
    check 改疏竹 "$work/试本" 1 '隂竹生於山南者'
    change_row 1916 竊疑孤竹 孤竹
    check 缺窃疑 "$work/试本" 2 '缺读'
)
check_si_compare() (
    si_start 三竹对影 1 '国图349 先先□函□函 对稿同3/6 对经同2/4 留辨2'
    images="$here/../影本旁证/三竹两本/三竹影录.txt"
    page_sample="$images"
    change_row 1916 無儒舊解 先儒舊解
    check 单试先 "$work/试本" 1 '哈佛七13 先先圜函圜函 对稿同5/6'
    sed '1920s/園鍾/圜鍾/' "$work/试本" > "$work/试两字"
    check 两字仍缺辨 "$work/试两字" 2 '哈佛七13 先先圜函圜函 对稿同6/6' '留辨2'
    sed 's/□鐘/圜鐘/g' "$images" > "$work/两影"
    page_sample="$work/两影"
    check 试填二格 "$work/试两字" 0 '国图349 先先圜函圜函 对稿同6/6 对经同4/4 留辨0'
    sed '1s/故與函鐘/故與圜鐘/' "$images" > "$work/两影"
    check 换地名 "$work/试两字" 1 '对稿同5/6 对经同3/4'
    sed '2s/孤竹管先儒/孤竹管儒/' "$images" > "$work/两影"
    check 影失一字 "$original" 2 '孤位非一字'
)
du_start() {
    mode=--"$1"
    side="$here/../影本旁证/舂牍两本"
    raw="$here/验例/国图简带逐点.txt"
    note="$side/图下注.txt"
    check "$1原单" "$original" 0 "$2"
    cmp "$work/回单" "$here/验例/$1回单.txt"
    chart_sample="$note"
    page_sample="$raw"
}
check_du_marks() (
    du_start 舂牍寻带 '次差至少10 收2/11隙 9 10'
    page_sample="$work/试样"
    sed '1s/^446/445/' "$raw" >"$page_sample"
    check 横移 "$original" 2 '446 204 '
    sed '1s/.$//' "$raw" >"$page_sample"
    check 缺一点 "$original" 2 '国图窗长'
    sed '1s/204 .../204 256/' "$raw" >"$page_sample"
    check 越界 "$original" 2 '国图绿值越界'
    sed '1s/204 .../204 1x1/' "$raw" >"$page_sample"
    check 非数 "$original" 2 '国图绿值非数'
    cat "$raw" "$raw" >"$page_sample"
    check 余列 "$original" 2 '国图余窗'
    perl -pe 's/(\d+ \d+ )\d+/$1.("255"x117)/e if /^647 237 /' "$raw" >"$page_sample"
    check 遮一隙 "$original" 0 '次差至少10 收1/11隙 10' '次差至少15 收0/11隙'
    perl -pe 's/(\d+ \d+ )\d+/$1.("255"x117)/e if /^(647|671) 237 /' "$raw" >"$page_sample"
    check 遮两隙 "$original" 2 '国图无足辨简隙'
    # 只在第九隙试造两条清楚的墨线。位置随手改，图注与另外十隙不动。
    perl -pe 's/(\d+ \d+ )\d+/$1.("240"x45).("020"x9).("240"x27).("020"x9).("240"x27)/e if /^647 237 /' "$raw" >"$page_sample"
    check 两边同下移 "$original" 1 '国图隙9 横647 左209至406 右209至406 带242至246' '次差至少10 收2/11隙 9 10。国图标位1 整段0'
    perl -pe 's/(\d+ \d+ )\d+/$1.("240"x36).("020"x9).("240"x36).("020"x9).("240"x27)/e if /^647 237 /' "$raw" >"$page_sample"
    check 只放下边 "$original" 0 '国图隙9 横647 左209至406 右209至406 带241至246' '次差至少10 收2/11隙 9 10。国图标位2 整段1，两页同隙均夹标位2 均容整段1'
    page_sample="$raw"
    extra_guan="$work/哈佛"
    sed '1s/637 .../637 256/' "$side/简带逐点.txt" >"$extra_guan"
    check 哈佛失值 "$original" 2 '绿值越界'
    extra_guan=
    chart_sample="$work/图注"
    sed '2s/上端二寸/上端一寸/' "$note" >"$chart_sample"
    check 国图注异 "$original" 1 '图注同0'
    sed 's/上端二寸/上端三寸/' "$note" >"$chart_sample"
    check 两注改距 "$original" 1 '哈佛原取线 标位0/11' '国图标位0'
)
check_du_inverse() (
    du_start 舂牍反尺 '按正文简长120分，夹线整分候选 20 21，共2个'
    chart_sample="$work/图注"
    sed 's/上端二寸/上端二寸一分/' "$note" >"$chart_sample"
    check 另一个候选 "$original" 0 '夹线整分候选 20 21，共2个' '回查图注21分，是否在共同区间1'
    sed 's/上端二寸/上端二寸二分/' "$note" >"$chart_sample"
    check 越过上限 "$original" 1 '夹线整分候选 20 21，共2个' '回查图注22分，是否在共同区间0'
    sed 's/上端二寸/上端一寸九分/' "$note" >"$chart_sample"
    check 未及下限 "$original" 1 '夹线整分候选 20 21，共2个' '回查图注19分，是否在共同区间0'
    sed 's/孔長二分/孔長三分/' "$note" >"$chart_sample"
    check 只改下延 "$original" 1 '半像素偏0 夹线下限12780/643 上限4320/197分，整数 20 21。若下延3分，起点上限3729/197分，无交'
    chart_sample="$note"
    change_row 2270 '長一尺二寸，二六編聯' '長一尺，二六編聯'
    check 正文换尺 "$work/试本" 1 '按正文简长100分，夹线整分候选 17 18，共2个'
    change_row 2270 '二六編聯' '二五編聯'
    check 只改编数 "$work/试本" 1 '夹线整分候选 20 21，共2个'
    page_sample="$work/试样"
    sed '$d' "$raw" >"$page_sample"
    check 末简失尾 "$original" 2 '缺读'
)
check_du_precision() (
    du_start 舂牍择位 '哈佛 四格若据舍余判，偏离恰比3格'
    grep -F '国图 四格若据舍余判，偏离恰比1格' "$work/回单" >/dev/null
    grep -F '最小格号199 最大格号199 解数1' "$work/回单" >/dev/null
    chart_sample="$work/图注"
    sed 's/孔長二分/孔長一分/' "$note" >"$chart_sample"
    check 改短一分 "$original" 1 '与21分相比超过' '所试四格首次有解位0' '哈佛 四格若据舍余判，偏离恰比0格'
    sed 's/孔長二分/孔長三分/' "$note" >"$chart_sample"
    check 两边不容 "$original" 1 '与23分相比不足' '所试四格首次有解位-1' '国图 四格若据舍余判，偏离恰比0格'
    sed 's/上端二寸/上端二寸一分/' "$note" >"$chart_sample"
    check 另一标位量余 "$original" 0 '与23分相比不足' '所试四格首次有解位1' '位3 一分1000格 最小格号19876 最大格号19928 解数53'
    chart_sample="$note"
    page_sample="$work/试样"
    sed '1s/204 .../204 300/' "$raw" >"$page_sample"
    check 拒坏绿值 "$original" 2 '国图绿值越界'
)
check_du_pixels() (
    mode=--舂牍取点
    side="$here/../影本旁证"
    ncl="$side/舂牍两本/国图420原嵌.jpg"
    chart_sample="$side/哈佛本第七册/083原嵌.jpg"
    raw="$here/验例/国图简带逐点.txt"
    hr="$side/舂牍两本/简带逐点.txt"
    check 两页原样 "$ncl" 0 '绿值同3231/3231' '绿值同998/998'
    cmp "$work/回单" "$here/验例/舂牍取点回单.txt"
    page_sample="$work/试样"
    sed '1s/204 200/204 201/' "$raw" >"$page_sample"
    check 国图改一点 "$ncl" 1 '横442 行204 原绿200 录201' '绿值同3230/3231' '绿值同998/998'
    page_sample="$raw"
    extra_guan="$work/试样"
    sed '1s/637 224/637 221/' "$hr" >"$extra_guan"
    check 哈佛改一点 "$ncl" 1 '横1345 行637 原绿224 录221' '绿值同997/998'
    sed '$d' "$hr" >"$extra_guan"
    check 哈佛缺末针 "$ncl" 2 '缺读'
    extra_guan="$hr"
    check 错用哈佛页 "$chart_sample" 2 '原页头或尺寸'
    page_sample="$work/试样"
    sed '1s/204 200/204 300/' "$raw" >"$page_sample"
    check 录值越界 "$ncl" 2 '逐点越界'
)

gu_start() {
    mode=--"$1"
    dir="$here/../影本旁证/六鼓四金"
    check "$1原稿" "$original" "$2" "$3"
    cmp "$work/回单" "$here/验例/$1回单.txt"
    chart_sample="$dir/周礼三职.txt"
    page_sample="$dir/注疏三职.txt"
}
check_gu_ten() (
    gu_start 六鼓四金 1 '按事同器8/10 次序同10/10'
    change '以鞀鼓鼓軍事' '以鼖鼓鼓軍事'
    check 仅易军鼓 "$work/试本" 1 '按事同器9/10' '和鼓 见鐸'
    sed 's/以金鐸和鼓/以金錞和鼓/' "$work/试本" >"$work/正"
    check 两字同影 "$work/正" 0 '底稿 鼓雷靈路鼖鼛晉 6/6 金錞鐲鐃鐸 4/4 按事同器10/10 次序同10/10 合'
    sed 's/以雷鼓鼓神祀，以靈鼓鼓社祭/以靈鼓鼓社祭，以雷鼓鼓神祀/' "$work/正" >"$work/倒"
    check 调序器用不失 "$work/倒" 1 '按事同器10/10 次序同8/10'
    sed 's/以金錞和鼓/以金錞通鼓/' "$work/正" >"$work/重"
    check 职重 "$work/重" 1 '和鼓 所见0处' '通鼓 所见2处'
    sed 's/掌教六鼓、四金/掌教六鼓、五金/' "$work/正" >"$work/数"
    check 金数异 "$work/数" 1 '金錞鐲鐃鐸 4/5'
    sed '2s/以金錞和鼓/以金鐸和鼓/' "$dir/鼓金影录.txt" >"$work/影"
    extra_guan="$work/影"
    check 国图独动 "$work/正" 1 '国图 和鼓 见鐸'
    head -1 "$dir/鼓金影录.txt" >"$work/影"
    check 缺国图 "$work/正" 2 '缺读'
)
check_gu_four() (
    gu_start 四金补位 1 '四名齐2式，同题序1式，同周礼逐位器用0式'
    sed '/^△論學雅樂不用/s/鐓鐲鐃鐸/錞鐲鐃鐸/; /^按《地官》《大司徒》/s/鐓鐲鐃鐸/錞鐲鐃鐸/' "$original" >"$work/题"
    check 只换题尾 "$work/题" 1 '四名齐2式，同题序1式，同周礼逐位器用1式'
    sed 's/以金鐸和鼓/以金錞和鼓/' "$work/题" >"$work/正"
    check 全贴影录 "$work/正" 0 '原同4/4' '四名齐0式'
    sed 's/不載錞鐲鐃鐸/不載鐓鐲鐃鐸/' "$work/正" >"$work/尾"
    check 尾独异 "$work/尾" 1 '底稿錞鐲鐃鐸/錞鐲鐃鐸/鐓鐲鐃鐸'
    sed 's/以金錞和鼓/以金錞通鼓/' "$work/正" >"$work/职"
    check 名齐职错 "$work/职" 1 '原同3/4'
    change '△論學雅樂不用鐓鐲鐃鐸' '△論學雅樂不用鐸鐲鐃鐸'
    check 题重 "$work/试本" 2 '题有重名'
)
check_gu_shi() (
    gu_start 小师和鼓 1 '底稿部注和为鐓於'
    change '條下部注「和為鐓於」' '條下鄭注「和為錞于」'
    check 署名注字同影 "$work/试本" 0 '底稿鄭注和为錞于'
    sed 's/條下鄭注/條下部注/' "$work/试本" >"$work/署"
    check 署独异 "$work/署" 1 '底稿部注和为錞于'
    sed 's/和為錞于/和為錞於/' "$work/试本" >"$work/于"
    check 注尾独异 "$work/于" 1 '底稿鄭注和为錞於'
    sed 's/惟載鍾鎛二者/惟載鍾鼓二者/' "$work/试本" >"$work/尾"
    check 所载独异 "$work/尾" 1 '篇末所载 鍾鼓/鍾鎛/鍾鎛'
    sed 's/者見鼔人云金錞/者見鼔人云金鐸/' "$dir/注疏三职.txt" >"$work/疏"
    page_sample="$work/疏"
    check 疏引异 "$work/试本" 1 '引鼓人金鐸'
    change '《春》《官》《小師》條下部注' '《春》《官》《小師》部注'
    check 缺条下 "$work/试本" 2 '缺读'
)
check_gu_roles() (
    gu_start 鼓人三事 1 '役事 底稿鼛 周礼鼛 注疏经句鼛 疏列鼗'
    change '以鞀鼓鼓軍事' '以鼖鼓鼓軍事'
    check 仅齐军事 "$work/试本" 1 '軍事 底稿鼖 周礼鼖 注疏经句鼖 疏列鼖' '疏列鼗'
    sed 's/以鼗鼓鼓役事/以鼛鼓鼓役事/' "$dir/注疏三职.txt" >"$work/疏"
    page_sample="$work/疏"
    check 双处同经 "$work/试本" 0 '役事 底稿鼛 周礼鼛 注疏经句鼛 疏列鼛'
    sed 's/以上三言，明其所掌/以上四言，明其所掌/' "$work/试本" >"$work/数"
    check 三言异 "$work/数" 1 '朱引4言'
    sed 's/蓋即所謂「以節聲樂/蓋即所謂「以和聲樂/' "$work/试本" >"$work/重"
    check 重引异 "$work/重" 1 '重引以和聲樂'
    sed 's/以鼗鼓鼓役事/以鼖鼓鼓役事/' "$dir/注疏三职.txt" >"$work/疏"
    check 疏鼓重名 "$work/试本" 1 '共5种'
    change '以上三言，明其所掌' '以上，明其所掌'
    check 缺三言 "$work/试本" 2 '缺读'
)
check_gu_ji() (
    gu_start 三祭四声 0 '合朱引声序12/12'
    change '某律為角，某律為徵，某律為羽，獨不言商' '某律為商，某律為徵，某律為羽，獨不言商'
    check 引掺商 "$work/试本" 1 '朱引宮商徵羽' '合朱引声序9/12'
    change '自三表至南表為六成，則天神' '自三表至南表為五成，則天神'
    check 天神异 "$work/试本" 1 '舞表成5'
    change '地隻皆出。若九變' '地隻皆出。若八變'
    check 人鬼变异 "$work/试本" 1 '舞表变8/成9'
    change '自二表至三表為八成，則地隻' '自二表至三表為七成，則地隻'
    check 地示成异 "$work/试本" 1 '舞表变8/成7'
    change '以路鼓鼓鬼享，以鞀鼓鼓軍事' '以雷鼓鼓鬼享，以鞀鼓鼓軍事'
    check 鬼享易鼓 "$work/试本" 1 '内九鬼享雷 周礼鬼享路'
    sed 's/函鐘為宮/黃鐘為宮/' "$dir/周礼三职.txt" >"$work/经"
    chart_sample="$work/经"
    check 一律异 "$original" 1 '合朱引声序11/12'
    chart_sample="$dir/周礼三职.txt"
    sed 's/大呂為角/大呂為商/' "$dir/注疏三职.txt" >"$work/注"
    page_sample="$work/注"
    check 疏夹商 "$original" 1 '宮商徵羽' '合朱引声序11/12'
    sed 's/路鼓路鼗/路鼓雷鼗/' "$dir/注疏三职.txt" >"$work/注"
    check 鼗独异 "$original" 1 '路鼓雷鼗' '合朱引声序12/12'
    sed 's/凡樂函鍾/函鍾/' "$dir/注疏三职.txt" >"$work/注"
    check 缺一祭 "$original" 2 '缺读'
)
check_gu_si() (
    gu_start 两司查金 1 '大司乐见0名，大司马见3名'
    extra_guan="$work/两司"
    sed 's/^大役，/大役，錞，/' "$dir/周礼两司.txt" >"$work/正"
    cp "$work/正" "$extra_guan"
    check 只添一明字 "$original" 0 '錞 和鼓 大司乐0处 大司马1处' '大司马见4名'
    sed 's/^大司樂：/大司樂：錞/' "$work/正" >"$extra_guan"
    check 乐多一字 "$original" 1 '大司乐见1名，大司马见4名'
    sed 's/公司馬執鐲/公司馬執鐃/' "$work/正" >"$extra_guan"
    check 持者互误 "$original" 1 '公司馬鐃' '所执所鸣有差'
    sed 's/鼓行，鳴鐲/鼓行，鳴鐃/' "$work/正" >"$extra_guan"
    check 冬令异 "$original" 1 '冬行鸣鐃' '所执所鸣有差'
    sed 's/大役，錞/大役，鐓/' "$work/正" >"$extra_guan"
    check 题字不混 "$original" 1 '题首鐓另查 大司乐0处 大司马1处' '大司马见3名'
    cp "$work/正" "$extra_guan"
    change '以上四物，《大司樂》無之' '以上三物，《大司樂》無之'
    check 朱引数异 "$work/试本" 1 '朱引3物'
    sed '/^小司馬之職/d' "$work/正" >"$extra_guan"
    check 缺职界 "$original" 2 '缺读'
)

check_tiao_limit() (
    mode=--隋志盈朒
    check 隋志盈朒 "$original" 1 '隋志盈21415927朒31415926 相减-9999999' '音义盈31415927朒31415926 相减1' '31415929余23 舍31415929'
    cmp "$work/回单" "$here/验例/隋志盈朒回单.txt"
    chart_sample="$work/试隋"
    sed 's/圓周盈數二丈/圓周盈數三丈/' "$here/验例/隋志圆率录.txt" >"$chart_sample"
    check 盈数试作三丈 "$original" 0 '隋志盈31415927朒31415926 相减1'
    change '圓則周三徑一等率' '圓則周四徑一等率'
    check 内一改古率 "$work/试本" 1 '内一古率4/1 音义古率3/1'
    page_sample="$work/试音"
    src="$here/验例/音义圆率录.txt"
    sed 's/三百五十五約率/三百五十四約率/' "$src" >"$page_sample"
    check 密率周减一 "$original" 1 '音义密率 周径354/113'
    sed 's/十忽爲秒/九忽爲秒/' "$src" >"$page_sample"
    check 忽进法变九 "$original" 2 '忽进秒非十' '缺读'
    sed 's/圓周盈數三丈/圓周盈數/' "$src" >"$page_sample"
    check 撤盈首位 "$original" 2 '丈' '缺读'
)
check_tiao_hu() (
    mode=--古斛庣旁
    check 古斛庣旁 "$original" 1 '径在 (143619219,143619223)/100 忽' '单旁开区间 (2197862,2197867)/20000 毫' '隋志合0 音义合1'
    cmp "$work/回单" "$here/验例/古斛庣旁回单.txt"
    chart_sample="$work/试隋"
    sed 's/三忽庣旁一分/二忽庣旁一分/' "$here/验例/隋志圆率录.txt" >"$chart_sample"
    check 隋径末试二忽 "$original" 0 '隋志合1 音义合1'
    sed 's/九氂五毫羃/九氂六毫羃/' "$chart_sample" >"$work/试铭"
    chart_sample="$work/试铭"
    check 铭旁增毫 "$original" 1 '减铭96毫，差下整13毫' '旁与少两处有奇有差'
    change '效尤《漢志》庣旁' '效尤《漢志》旁'
    check 撤朱氏庣字 "$work/试本" 2 '庣旁' '缺读'
    sed 's/三忽庣旁一分/二忽庣旁一分/' "$here/验例/隋志圆率录.txt" >"$chart_sample"
    page_sample="$work/试音"
    sed 's/二忽庣旁一分/三忽庣旁一分/' "$here/验例/音义圆率录.txt" >"$page_sample"
    check 互换两本末忽 "$original" 1 '隋志合1 音义合0'
    sed 's/圓周盈數三丈/圓周盈數二丈/' "$here/验例/音义圆率录.txt" >"$page_sample"
    check 两录盈朒都倒置 "$original" 2 '音义无相邻盈朒' '缺读'
)
check_yue_shapes() (
    mode=--方圆两籥
    check 方圆两籥 "$original" 0 '方积 8100/10 弃810余0 舍810' '史径9深10分'
    cmp "$work/回单" "$here/验例/方圆两籥回单.txt"
    change '深八分一厘；範鎮' '深八分二厘；範鎮'
    check 胡深加厘 "$work/试本" 1 '史方1寸深8分1厘' '方积 8200/10'
    change '範鎮以為圓徑九分' '範鎮以為圓徑八分'
    check 范径减分 "$work/试本" 1 '圆龠径幂乘深640 史积810'
    change '胡瑗以為籥方' '胡瑗以為籥'
    check 胡方缺字 "$work/试本" 2 '胡瑗以為籥方' '缺读'
    chart_sample="$work/试史"
    tr -d '\n' <"$here/验例/宋史律龠录.txt" | sed 's/龠徑九分深一寸/龠徑九分深二寸/' >"$chart_sample"
    check 前议龠深倍之 "$original" 1 '前议径9深折20分'
    tr -d '\n' <"$here/验例/宋史律龠录.txt" | sed 's/深八分一釐容千二百/深八分一釐容千三百/' >"$chart_sample"
    check 宋志方龠增黍 "$original" 1 '史方1寸深8分1厘容1300黍'
)
check_yue_capacity() (
    mode=--龠律同容
    check 龠律同容 "$original" 0 '积下整636 取近636' '积下整19641 取近19642' '积下整982 取近982'
    cmp "$work/回单" "$here/验例/龠律同容回单.txt"
    change '積六百三十六分，聲比古黃鍾低二律' '積六百三十七分，聲比古黃鍾低二律'
    check 旧管增一 "$work/试本" 1 '取近636 对刊637 有差'
    change '其耳容二十龠，是為一升，積實一萬九千六百四十一分有奇' '其耳容二十龠，是為一升，積實一萬九千六百四十二分有奇'
    check 耳容改刊近数 "$work/试本" 1 '积下整19641 取近19642 对刊19642 有差'
    change '其於度量衡也，通長二尺，容黍二合' '其於度量衡也，通長二尺，容黍三合'
    check 夏籥非整龠 "$work/试本" 1 '5000/6龠 得833余2'
    change '假如方面九寸，則圓周四十寸，故以九與四十' '假如方面九寸，則圓周四十寸，故以九與四十一'
    check 仅改乘率 "$work/试本" 1 '方面9周40，率41/9'
    change '其耳容二十龠，是為一升' '其耳容二十，是為一升'
    check 撤耳量名 "$work/试本" 2 '龠，是為一升' '缺读'
)
check_yue_perimeter() (
    mode=--范律围差
    check 范律围差 "$original" 1 '围毫1038、1038、1028' '三见末处减增算-10毫'
    cmp "$work/回单" "$here/验例/范律围差回单.txt"
    chart_sample="$work/试史"
    # 试造同文只用来验证判词会变，存件仍依原本。
    sed 's/圍十分二釐/圍十分三釐/' "$here/验例/宋史律龠录.txt" >"$chart_sample"
    check 试同三处 "$original" 0 '围毫1038、1038、1038' '三见末处减增算0毫'
    change '乃是屬十分三厘八毫' '乃是屬十分二厘八毫'
    check 外一围数再变 "$work/试本" 1 '外一引文径346围1028毫'
    sed 's/外大其一分三釐/外大其一分二釐/' "$chart_sample" >"$work/改增"
    chart_sample="$work/改增"
    check 仅改增算 "$original" 1 '围1038余0/3毫' '加128毫得1028毫'
    sed 's/外大其一分/外大一分/' "$here/验例/宋史律龠录.txt" >"$chart_sample"
    check 撤后说增字 "$original" 2 '分外大其' '缺读'
)
check_yue_measure() (
    mode=--鬴斛两算
    check 鬴斛两算 "$original" 0 '乘810得1036800' '方尺深162分得1620000' '两说相差16升'
    cmp "$work/回单" "$here/验例/鬴斛两算回单.txt"
    change '之意，誤以六斗四升' '之意，誤以六斗五升'
    check 所驳增升 "$work/试本" 1 '朱氏所驳方8深10寸 6斗5升'
    change '一鬴乃二十豆，以二十豆為法' '一鬴乃十六豆，以二十豆為法'
    check 朱氏十六豆 "$work/试本" 1 '内十 16豆各4升得64升' '8斗折80升'
    chart_sample="$work/试史"
    sed 's/一百三萬六千八百/一百三萬六千九百/' "$here/验例/宋史律龠录.txt" >"$chart_sample"
    check 宋鬴增百 "$original" 1 '宋志记1280龠积1036900'
    sed 's/一百三萬/一百三十萬/' "$here/验例/宋史律龠录.txt" >"$chart_sample"
    check 万上补十 "$original" 1 '据龠积倒求 103万余6800' '刊「一百三十萬六千八百」释1306800'
    sed 's/百六十二寸深尺/百六十三寸深尺/' "$here/验例/宋史律龠录.txt" >"$chart_sample"
    check 斛幕增一 "$original" 1 '幕163平方寸深一尺得1630000' '方尺深162分得1620000'
    chart_sample="$here/验例/宋史律龠录.txt"
    page_sample="$work/试汉"
    sed 's/十升為斗/九升為斗/' "$here/验例/汉志度量录.txt" >"$page_sample"
    check 改汉志斗法 "$original" 1 '9升一斗' '6斗4升折58升'
    sed 's/十升為斗/十升成斗/' "$here/验例/汉志度量录.txt" >"$page_sample"
    check 撤汉志斗法 "$original" 2 '升為斗' '缺读'
)
check_yue_graph() (
    mode=--通考围字
    check 通考围字 "$original" 1 '私用码U+E459' '宋志后说10|2|8 通考10|3|8 外一10|3|8'
    cmp "$work/回单" "$here/验例/通考围字回单.txt"
    chart_sample="$work/后说"
    sed 's/圍十分二釐/圍十分三釐/' "$here/验例/宋史律龠录.txt" >"$chart_sample"
    check 同位数试合 "$original" 0 '宋志后说10|3|8 通考10|3|8'
    page_sample="$work/通考"
    sed 's/围十分三八毫/围十分二八毫/' "$here/验例/通考范镇录.txt" >"$page_sample"
    check 通考改一位 "$original" 1 '通考10|2|8 外一10|3|8'
    sed 's/围十分三八毫/围十分三厘八毫/' "$here/验例/通考范镇录.txt" >"$page_sample"
    check 私码与明字混用 "$original" 2 '通考径围异格' '缺读'
    sed 's//釐/g' "$here/验例/通考范镇录.txt" >"$page_sample"
    check 同格试填明字 "$original" 0 '三处同格 明字'
    sed 's//甲/g' "$here/验例/通考范镇录.txt" >"$page_sample"
    check 同格未知单位 "$original" 2 '通考单位未识' '缺读'
)
check_yue_fraction() (
    mode=--鬴差分升
    check 鬴差分升 "$original" 0 '折59/81升' '不足368/162升 弃2余44 舍2' '李籍音义2又22/81'
    cmp "$work/回单" "$here/验例/鬴差分升回单.txt"
    change '之意，誤以六斗四升' '之意，誤以六斗五升'
    check 目标多一升 "$work/试本" 1 '还原少3又22/81升'
    chart_sample="$work/疏"
    src="$here/验例/注疏鬴录.txt"
    sed 's/九百七十二寸/九百七十三寸/' "$src" >"$chart_sample"
    check 疏六斗积多寸 "$original" 1 '用972余28'
    sed 's/分當五十九/分當五十八/' "$src" >"$chart_sample"
    check 余分少一 "$original" 1 '折59/81升'
    sed 's/升之二十二其數/升之二十一其數/' "$src" >"$chart_sample"
    check 注少一格 "$original" 1 '注2又21/81，李籍音义2又22/81'
    chart_sample="$src"
    page_sample="$work/音义"
    sed 's/升之二十二/升之二十三/' "$here/验例/音义嘉量录.txt" >"$page_sample"
    check 音义多一格 "$original" 1 '注2又22/81，李籍音义2又23/81'
    sed 's/比九/列九/' "$here/验例/音义嘉量录.txt" >"$page_sample"
    check 音义撤界 "$original" 2 '寸比九章粟米法少' '缺读'
)
check_nanshi() (
    mode=--南事不生
    check 南事不生 "$original" 0 '内四·少 刊1211366纤 算1211366余49066/59049纤 舍1211367 合1' '舍45，对按语所记44分，界下' '上34下25' '界内，与黄钟比较-1'
    cmp "$work/回单" "$here/验例/南事不生回单.txt"
    change '一分二厘一毫一絲三忽六微六纖有奇。' '一分二厘一毫一絲三忽六微七纖有奇。'
    check 少数试进一纤 "$work/试本" 1 '内四·少 刊1211367纤 算1211366余49066/59049纤 舍1211367 合0'
    change '至於南事，為六十律，竟復不合' '至於分烏，為六十律，竟復不合'
    check 改序终点 "$work/试本" 2 '序中南事'
    chart_sample="$work/汉"
    sed 's/色育十七萬六千七百七十六/色育十七萬六千七百七十七/' "$here/验例/京房六十录.txt" >"$chart_sample"
    check 色育表实增一 "$original" 1 '色育实不等于依行上生'
    chart_sample="$here/验例/京房六十录.txt"
    page_sample="$work/算"
    sed 's/林鍾林鍾上生太蔟/林鍾林鍾下生太蔟/' "$here/验例/五经算术六十录.txt" >"$page_sample"
    check 林钟换生向 "$original" 1 '交叉比-1' '上33下26'
    page_sample="$here/验例/五经算术六十录.txt"
    extra_guan="$work/按"
    sed 's/得上生八寸四分/得上生八寸五分/' "$here/验例/甄鸾按南事.txt" >"$extra_guan"
    check 续生试增一分 "$original" 1 '对按语所记85分，界内，回黄钟否'
    sed 's/生不得減四寸五分/生不得減四寸四分/' "$here/验例/甄鸾按南事.txt" >"$extra_guan"
    check 正清不半 "$original" 2 '黄钟半长'
)
check_jing_wang() (
    mode=--京王分刻
    check 京王分刻 "$original" 1 '京准对实12/12。王柱等足数3，同弃3，同舍3，同进6，在相邻整数内6/12。' '王柱713 王减京37179/19683 邻格外'
    cmp "$work/回单" "$here/验例/京王分刻回单.txt"
    change '第五弦七尺一寸三分設柱為姑洗' '第五弦七尺一寸二分設柱為姑洗'
    check 姑洗试减一 "$work/试本" 1 '王柱712 王减京17496/19683 邻格内' '同进7，在相邻整数内7/12'
    change '第十三弦四尺五寸設柱為黃鍾之清聲' '第十三弦四尺五寸設柱為黃鍾'
    check 末柱撤清 "$work/试本" 2 '清声别' '缺读'
)
check_jing_sixty() (
    mode=--京房六十
    src="$here/验例/京房六十录.txt"
    check 京房六十 "$original" 1 '实递降58/59，准刻连余往返53/60' '同向且差不足一小分57/60' '所记日数合366'
    cmp "$work/回单" "$here/验例/京房六十回单.txt"
    change '如京房之六十律，雖亦用此十七萬七千一百四十七' '如京房之六十律，雖亦用此十七萬七千一百四十八'
    check 正文首实增一 "$work/试本" 1 '实177148' '起法相合0'
    chart_sample="$work/试录"
    sed 's/解形十一萬九千一百三/解形十萬九千一百三/;s/離宫十二萬一千八百一十九/離宫十二萬一千八十九/' "$src" >"$chart_sample"
    check 两处仅换实 "$original" 1 '实递降59/59，准刻连余往返55/60' '同向且差不足一小分59/60'
    # 人造相合本只作验器正例，勿入原文。
    sed 's/南授十三萬九千六百七十$/南授十三萬九千六百七十四/;s/南事十二萬四千一百五十四/南事十二萬四千一百五十六/;s/白吕十萬四千七百五十六/白吕十萬四千七百五十七/;s/未卯十萬七百九十四/未卯十萬七百九十二/;s/分烏九萬三千一百一十七/分烏九萬三千一百一十六/;s/七寸三分小分九微弱/七寸三分小分九微強/' "$chart_sample" >"$work/造合"
    chart_sample="$work/造合"
    check 人造八处相合 "$original" 0 '准刻连余往返60/60' '同向且差不足一小分60/60'
    sed 's/萬五千九百七十三/萬五千九百七十四/' "$chart_sample" >"$work/试录"
    chart_sample="$work/试录"
    check 准尾增一 "$original" 1 '回实176776余1/10 准差' '准刻连余往返59/60'
    sed 's/黃鍾十七萬七千一百四十七/黃鍾十七萬七千百百四十七/' "$src" >"$chart_sample"
    check 实数重位 "$original" 2 '缺读'
    sed 's/色育十七萬/黃鍾十七萬/' "$src" >"$chart_sample"
    check 同名两行 "$original" 2 '律名重出'
    sed '/^遲時八萬/,/^凖四尺五寸萬二百一十五/d' "$src" >"$chart_sample"
    check 末行撤去 "$original" 2 '缺读'
)
check_jing_chain() (
    mode=--京房相生
    src="$here/验例/京房六十录.txt"
    check 京房相生 "$original" 1 '至南事 次律对徵58/58、隔律对商58/58' '物應質末无此行' '刊实48/59，准还50/59' '未卯生形始 乘4除三 刊实邻1 准还邻0'
    cmp "$work/回单" "$here/验例/京房相生回单.txt"
    chart_sample="$work/试录"
    sed 's/解形十一萬九千一百三/解形十萬九千一百三/;s/離宫十二萬一千八百一十九/離宫十二萬一千八十九/' "$src" >"$chart_sample"
    check 两处换实前后四段 "$original" 1 '刊实52/59，准还50/59'
    sed 's/黃鍾為宫太蔟商林鍾徵/黃鍾為宫林鍾商太蔟徵/' "$src" >"$chart_sample"
    check 商徵互换 "$original" 1 '次律对徵57/58、隔律对商57/58'
    sed "s/質未/質末/g" "$src" >"$chart_sample"
    check 行名实有質末 "$original" 1 "49 質末 刊实167800" "次律对徵58/58、隔律对商58/58"
    if grep -F "仅试接" "$work/回单" >/dev/null; then exit 1; fi
    sed 's/^下生林鍾黃鍾/下生黃鍾黃鍾/' "$src" >"$chart_sample"
    check 首律自返 "$original" 2 '重访律名'
    sed 's/以上生下皆三生二/以上生下皆三生五/' "$src" >"$chart_sample"
    check 乘数改写 "$original" 2 '下生倍'
    sed 's/^下生南事窮無商徵不為宫/下生南事/' "$src" >"$chart_sample"
    check 撤去止语 "$original" 2 '南事止语'
)
check_jing_twelve() (
    mode=--京房十二
    check 京房十二 "$original" 1 '夾鍾 内五749微強 对汉志夾鍾 749強' '小分数同12/12，注字同11/12，汉志准还实12/12'
    cmp "$work/回单" "$here/验例/京房十二回单.txt"
    src="$here/验例/京房六十录.txt"
    chart_sample="$work/试录"
    sed 's/六日律七寸四分小分九強/六日律七寸四分小分九微強/' "$src" >"$chart_sample"
    check 夹钟补微 "$original" 0 '小分数同12/12，注字同12/12'
    sed 's/六日律七寸四分小分九強/六日律七寸四分小分八微強/' "$src" >"$chart_sample"
    check 夹钟只合注字 "$original" 1 '小分数同11/12，注字同12/12'
    sed 's/^夾鍾十四萬/夾鐘十四萬/' "$src" >"$chart_sample"
    check 失正律名 "$original" 2 '缺读'
)
check_five_lu() (
    mode=--五经对律
    chart_sample="$here/验例/京房六十录.txt"
    src="$here/验例/五经算术六十录.txt"
    check 五经对律 "$original" 1 '名同59、实同55、管数同59、注同36' '自验管数及方向57，后列与前列相生同59' '试还121089 对准121089余0/10，算减管3855/19683 合向邻1' '解形 汉119103 算109103 准还109103'
    cmp "$work/回单" "$here/验例/五经对律回单.txt"
    page_sample="$work/五经"
    sed 's/^上形晉(案/生形晉(案/' "$src" >"$page_sample"
    check 否与试读上生 "$original" 1 '后列与前列相生同60'
    sed 's/原本訛作一千八十九/原本訛作一千八十八/' "$src" >"$page_sample"
    check 离宫按语减一 "$original" 1 '试还121088 对准121089余0/10'
    sed 's/解形實十萬九千一百三/解形實十一萬九千一百三/' "$src" >"$page_sample"
    check 解形试随汉实 "$original" 1 '实同56' '五经实合汉准53，自验管数及方向56'
    sed 's/事南事不生/事南事下生/' "$src" >"$page_sample"
    check 五经改末律 "$original" 2 '南事不生'
    sed 's/卯夾鍾實/酉夾鍾實/' "$src" >"$page_sample"
    check 夹钟错支 "$original" 2 '支名'
)
check_seven_tails() (
    mode=--七等尾数
    chart_sample="$here/验例/京房六十录.txt"
    src="$here/验例/五经算术六十录.txt"
    check 七等尾数 "$original" 1 '算尾94 对九三差' '去滅 汉管592弱 算管594微弱 案592微弱' '分積六路入界0/6' '尾数两字且有余合18/19'
    cmp "$work/回单" "$here/验例/七等尾数回单.txt"
    page_sample="$work/五经"
    sed 's/九強尾數九三有竒/九強尾數九四有竒/' "$src" >"$page_sample"
    check 分积试九四 "$original" 1 '分積六路入界6/6' '尾数两字且有余合19/19' '按语小分及注同算表19/20'
    sed 's/去滅實十一萬六千五百八律五寸九分(小分四微弱)/去滅實十一萬六千五百八律五寸九分(小分二微弱)/' "$page_sample" >"$work/试合"
    page_sample="$work/试合"
    check 分积去灭双换 "$original" 0 '尾数两字且有余合19/19' '按语小分及注同算表20/20'
    page_sample="$work/五经"
    sed 's/八微強尾數八一有竒/八微強尾數八二有竒/' "$src" >"$page_sample"
    check 两名共注一起动 "$original" 1 '尾数两字且有余合16/19'
    sed 's/七等約言之/六等約言之/' "$src" >"$page_sample"
    check 失七等题 "$original" 2 '缺读'
)
check_wen_steps() (
    mode=--文利逐舍
    check 五生逐舍 "$original" 1 '太蔟前有3种长，共11路' '姑洗198种，14641路' '下邻18000丝共391路' '上邻19333丝共18路' '两种末取共29282路，命中0路'
    cmp "$work/回单" "$here/验例/文利逐舍回单.txt"
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸九分三厘三毫三絲'
    chart_sample="$work/影"
    sed 's/一寸八分四釐八毫八絲/一寸九分三釐三毫三絲/' "$here/验例/文利三页.txt" >"$chart_sample"
    check 两本试上邻 "$work/试本" 0 '底影1' '未取已等0路，取后命中18路，例全弃分弃分弃分' '两种末取共29282路，命中36路'
    chart_sample=
    check 只改本不改影 "$work/试本" 1 '底影0' '命中36路'
    change '若以三寸九分為黃鍾，如呂氏' '若以三寸八分為黃鍾，如呂氏'
    check 三十八分 "$work/试本" 1 '起38000丝' '姑洗223种' '上邻19333丝共616路'
    change '三分所生，益之一分以上生。三分所生，去其一分以下生。黃鍾、大呂' '三分所生，益之二分以上生。三分所生，去其一分以下生。黃鍾、大呂'
    check 益二分 "$work/试本" 1 '上5/3' '下邻-1丝共0路' '上邻20000丝共359路'
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸八分四厘八絲'
    check 去毫位 "$work/试本" 2 '缺读'
)
check_wen_scales() (
    mode=--文利过尺
    check 同管三尺 "$original" 1 '100转90 弃18488余8/9丝，舍18489' '90转81 弃18488余8/9丝，舍18489' '100转81 弃16640余0丝，舍16640。按刊纤弃丝[16639,16640]' '题同1 三表纤合3/3，按纤容商9/9，定弃丝8/9，对外二弃中2格、舍中0格'
    cmp "$work/回单" "$here/验例/文利过尺回单.txt"
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸八分四厘八毫九絲'
    check 末改一丝 "$work/试本" 1 '底影0' '对外二弃中0格、舍中2格'
    change '應鍾長四寸二分六厘六毫六絲六忽六微六纖有奇舊法置應鍾為實' '應鍾長四寸二分六厘六毫六絲六忽六微五纖有奇舊法置應鍾為實'
    check 纵少一纤 "$work/试本" 1 '对刊42666665纤有奇' '三表纤合2/3，按纤容商8/9' '100转81 弃16640余0丝，舍16640。按刊纤弃丝[16639,16639]'
    change '以斜黍言之，則為九十分，前、後' '以斜黍言之，則為八十九分，前、後'
    check 斜少一分 "$work/试本" 1 '分数100、89、81' '题同0 三表纤合2/3' '对外二弃中0格'
    change '縱黍八十一分律依舊法算【不作九寸】' '縱黍八十一分律依舊法算【命作九寸】'
    check 不作改命作 "$work/试本" 2 '缺读'
)
check_wen_back() (
    mode=--文利返校
    check 五生反推 "$original" 1 '乘1/1 于第1生取位前，末弃0，末舍0' '第1生取位前，末弃1029，末舍0' '第2生取位前，末弃1323，末舍0' '第3生取位前，末弃738，末舍36' '第4生取位前，末弃468，末舍279' '第5生取位前，末弃225，末舍342' '末弃中3783，末舍中657'
    cmp "$work/回单" "$here/验例/文利返校回单.txt"
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸九分三厘三毫三絲'
    chart_sample="$work/影"
    sed 's/一寸八分四釐八毫八絲/一寸九分三釐三毫三絲/' "$here/验例/文利三页.txt" >"$chart_sample"
    check 逆对正推上邻 "$work/试本" 0 '底影1' '乘1/1 于第1生取位前，末弃18，末舍18' '末弃中0，末舍中0'
    chart_sample=
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸八分四厘八毫九絲'
    check 反推增一丝 "$work/试本" 1 '底影0' '第1生取位前，末弃0，末舍1029' '第5生取位前，末弃81，末舍144' '末弃中117，末舍中3423'
    change '三分所生，益之一分以上生。三分所生，去其一分以下生。黃鍾、大呂' '三分所生，益之一分以上生。三分所生，去其三分以下生。黃鍾、大呂'
    check 损尽不反除 "$work/试本" 2 '损尽' '缺读'
)
check_wen_remain() (
    mode=--文利存余
    check 姑洗三路 "$original" 0 '姑洗 商30814余22/27丝' '过尺商18488余8/9丝，过半。末弃18488合1，末舍18489合0' '过尺商18488余2/5丝，未半。末弃18488合1，末舍18488合1' '过尺商18489余0丝'
    cmp "$work/回单" "$here/验例/文利存余回单.txt"
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸八分四厘八毫九絲'
    chart_sample="$work/影"
    sed 's/一寸八分四釐八毫八絲/一寸八分四釐八毫九絲/' "$here/验例/文利三页.txt" >"$chart_sample"
    check 两本换末丝 "$work/试本" 1 '底影1' '过半。末弃18488合0，末舍18489合1' '未半。末弃18488合0，末舍18488合0'
    chart_sample=
    change '以縱黍言之，則為八十一分【平聲】' '以縱黍言之，則為八十分【平聲】'
    check 过尺非九成 "$work/试本" 1 '取丝前斜转纵，乘8/9' '姑洗 商30814余22/27丝'
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸八分四厘八毫'
    check 未列丝 "$work/试本" 2 '缺读'
)
check_wen_half() (
    mode=--文利半格
    check 反界四十点 "$original" 0 '乘1/2 取近0 反得[36976,36978)' '乘1/2 取近1 反得[36975,36977)' '反界正查40/40，恰半检查4次'
    cmp "$work/回单" "$here/验例/文利半格回单.txt"
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸八分四厘八毫九絲'
    chart_sample="$work/影"
    sed 's/一寸八分四釐八毫八絲/一寸八分四釐八毫九絲/' "$here/验例/文利三页.txt" >"$chart_sample"
    check 奇数无整倍 "$work/试本" 0 '底影1' '乘2/1 取近0 反得[9245,9245)' '乘2/1 取近1 反得[9245,9245)' '反界正查40/40'
    chart_sample="$work/双"
    cat "$here/验例/文利三页.txt" "$here/验例/文利三页.txt" >"$chart_sample"
    check 重影不判 "$original" 2 '影录重签' '缺读'
)
check_zhong_fen() (
    mode=--钟律取分
    check 钟律原读 "$original" 0 '根比左界1、右界-1、半界-1。入格1' '因归128/27寸，别法128/27寸，带分128/27寸' '取至厘弃余新476、旧474' '若每寸9分，内九末字为43分，弃余合0/2，舍余合2/2'
    cmp "$work/回单" "$here/验例/钟律取分回单.txt"
    change '至應鍾四寸七分，用以合陰陽' '至應鍾四寸八分，用以合陰陽'
    check 末字改八 "$work/试本" 1 '末为48分' '弃余合0/2，舍余合1/2' '内九末字为44分'
    change '至應鍾四寸七分，用以合陰陽' '至應鍾四寸九分，用以合陰陽'
    check 满九勿进 "$work/试本" 2 '末分越位'
    change '至應鍾四寸七分，用以合陰陽' '至應鍾四寸七十厘，用以合陰陽'
    check 厘不代分 "$work/试本" 2 '缺读'
    change '自黃鍾九寸等而下之' '自黃鍾八寸等而下之'
    check 首字改八 "$work/试本" 1 '黄钟8寸'
    change '應鍾長四寸七分六厘七毫五絲八忽三微九纖' '應鍾長四寸七分六厘七毫五絲八忽四微○'
    check 新纤加一 "$work/试本" 1 '47675840纤，根比左界-1' '入格0' '弃余合2/2'
    change '七億九千三百七十萬○○五百二十五折半為實，九億乘之' '七億九千三百七十萬○○五百二十五折半為實，八億乘之'
    check 新术改乘 "$work/试本" 1 '乘8亿' '入格1' '弃余合1/2'
    change '四寸七分四厘○七絲四忽○七纖有奇舊法置應鍾' '四寸七分四厘○七絲四忽○八纖有奇舊法置應鍾'
    check 旧纤改一 "$work/试本" 1 '刊47407408纤' '旧法纤 商47407407'
    change '四寸七分四厘○七絲四忽○七纖有奇舊法置應鍾' '四寸七分四厘七絲四忽○七纖有奇舊法置應鍾'
    check 去毫位圈 "$work/试本" 2 '缺读'
    change '應鍾長四寸二十七分寸之二十' '應鍾長四寸二十七分寸之十九'
    check 旧法带分异 "$work/试本" 1 '带分127/27寸'
    change '應鍾長四寸六分六厘蕤賓長六寸二分八厘' '應鍾長四寸六分七厘蕤賓長六寸二分八厘'
    check 蔡表多一厘 "$work/试本" 1 '折385/81寸' '舍余合2/2'
    change '應鍾長四寸六分六厘蕤賓長六寸二分八厘' '應鍾長四寸六分九厘蕤賓長六寸二分八厘'
    check 蔡表满九 "$work/试本" 2 '厘已满分'
)
check_zhong_double() (
    mode=--倍半量钟
    check 倍半原字 "$original" 1 '总字「二只二寸半」' '倍加半22500对22500，再加本则31500。合'
    cmp "$work/回单" "$here/验例/倍半量钟回单.txt"
    change '黃鍾律、倍、半，枚極修大' '黃鍾律、半、倍，枚極修大'
    check 本引倒字 "$work/试本" 1 '内九「半、倍」'
    p="$here/../影本旁证/八音三序/注疏倍半.txt"
    chart_sample="$work/疏"
    sed 's/二只二寸半/二尺二寸半/' "$p" > "$work/尺"
    cp "$work/尺" "$chart_sample"
    check 上疏试尺 "$original" 0 '总字「二尺二寸半」' '口径与上下「十上下十六」为假设'
    sed 's/又九寸得四寸半/又九寸得四寸/' "$work/尺" > "$chart_sample"
    check 上疏少半 "$original" 1 '半4500余0对4000'
    sed 's/通二尺二寸半/通三尺一寸半/' "$work/尺" > "$chart_sample"
    check 下疏多本 "$original" 1 '倍加半22500对31500'
    sed 's/又取半得/又取得/' "$p" > "$chart_sample"
    check 下疏缺半 "$original" 2 '缺读'
)
check_bayin_order() (
    mode=--八音造次
    check 八音原序 "$original" 0 '学乐先絲，造乐先竹' '跨层逆序11对' '跨层逆序17对' '跨层逆序4对' '跨层逆序0对'
    cmp "$work/回单" "$here/验例/八音造次回单.txt"
    change '宜以竹音為先，而匏土次之' '宜以竹音為先，而土匏次之'
    check 同层换位 "$work/试本" 1 '竹／土匏／絲' '跨层逆序0对'
    change '#### △竹音之屬總序' '#### △土音之屬總序'
    check 篇题重音 "$work/试本" 2 '一音再见'
    change '三曰皮，四曰竹，五曰絲' '三曰革，四曰竹，五曰絲'
    check 皮改革 "$work/试本" 1 '引汉「土匏革竹絲石金木」' '跨层逆序4对'
    change '三曰皮，四曰竹，五曰絲' '三曰皮，五曰竹，五曰絲'
    check 序号跳字 "$work/试本" 2 '八音序号不续'
    change '此三者係口吹，餘五者則非也' '此四者係口吹，餘四者則非也'
    check 口吹余数 "$work/试本" 1 '共4，余4'
    p="$here/../影本旁证/八音三序"
    chart_sample="$work/周"
    sed 's/金、石、土、革/石、金、土、革/' "$p/周礼两条.txt" > "$chart_sample"
    check 周礼倒金石 "$original" 1 '周礼「石金土革絲木匏竹」'
    chart_sample="$p/周礼两条.txt"
    page_sample="$work/汉"
    sed 's/皮曰鼓/皮曰笙/' "$p/汉志八音.txt" > "$page_sample"
    check 汉志换器 "$original" 1 '器「塤笙笙管絃磬鐘柷」'
)
check_diantong() (
    mode=--典同数度
    check 典同原读 "$original" 0 '周礼大师 6律6同，计12' '数度12，齐量12' '凡声另数12条'
    cmp "$work/回单" "$here/验例/典同数度回单.txt"
    change '典同掌六律六同之和，以為樂器' '典同掌五律七同之和，以為樂器'
    check 同和异拆 "$work/试本" 1 '内八引典同 5律7同，计12'
    change '以十二聲為之齊量，凡和樂亦如之' '以十一聲為之齊量，凡和樂亦如之'
    check 齐量少一 "$work/试本" 1 '数度12，齐量11'
    p="$here/../影本旁证/八音三序/周礼两条.txt"
    chart_sample="$work/周"
    sed 's/十有二律為/十有三律為/' "$p" > "$chart_sample"
    check 周律多一 "$original" 1 '数度13，齐量12'
    sed 's/大呂、應鐘/大呂、大呂/' "$p" > "$chart_sample"
    check 六阴同数重名 "$original" 1 '阴大呂大呂'
    sed 's/微聲韽，//' "$p" > "$chart_sample"
    check 凡声抽微 "$original" 1 '凡声另数11条' '数度12，齐量12'
    sed 's/薄聲甄/薄甄/' "$p" > "$chart_sample"
    check 凡声缺界 "$original" 2 '缺读'
)
check_bayin_terms() (
    mode=--卦候八音
    check 卦候原读 "$original" 0 '内八「八卦八風，蓋係穿鑿附會」' '坤 土 立秋／立秋' '两处同候8/8'
    cmp "$work/回单" "$here/验例/卦候八音回单.txt"
    change '陳陽《樂書》配八卦八風，蓋係穿鑿附會' '陳陽《樂書》配八卦八風，未必穿鑿附會'
    check 改朱评 "$work/试本" 1 '未必穿鑿附會' '两处同候8/8'
    p="$here/../影本旁证/八音三序"
    chart_sample="$work/乐"
    sed '2s/清越春分/清越秋分/' "$p/乐书三条.txt" > "$chart_sample"
    check 一处换候 "$original" 1 '震 竹 春分／秋分' '两处同候7/8'
    sed 's/清越春分/清越秋分/g' "$p/乐书三条.txt" > "$chart_sample"
    check 两处同换 "$original" 1 '震 竹 秋分／秋分' '两处同候8/8'
    sed 's/故坤音瓦/故坤音土/' "$p/乐书三条.txt" > "$chart_sample"
    check 瓦改土 "$original" 1 '音革匏竹木金石土絲' '两处同候8/8'
    sed 's/故其音石/故其音木/' "$p/乐书三条.txt" > "$chart_sample"
    check 乾音移木 "$original" 1 '乾 木 立夏／立夏'
    sed '2s/金聲舂容/木聲舂容/' "$p/乐书三条.txt" > "$chart_sample"
    check 一音重出 "$original" 2 '一音两候'
    chart_sample="$p/乐书三条.txt"
    page_sample="$work/易"
    sed '1s/帝出乎震，齐乎巽/帝出乎巽，齐乎震/' "$p/说卦一节.txt" > "$page_sample"
    check 震巽易位 "$original" 1 '依说卦巽震离坤兑乾坎艮查得木竹絲土金石革匏'
)
check_song_shapes() (
    mode=--宋磬两等
    ss="$here/../影本旁证/宋磬旁读/宋史两段.txt"
    tk="$here/../影本旁证/宋磬旁读/通考一段.txt"
    check 两等对读 "$original" 0 '九成同读5/5' '商6666余6/9 弃余6666 舍余6667' '商1428余4/7 弃余1428 舍余1429'
    cmp "$work/回单" "$here/验例/宋磬两等回单.txt"
    chart_sample="$work/史"
    sed 's/九分寸之六/九分寸之五/' "$ss" >"$chart_sample"
    check 仅史改寸外分 "$original" 1 '史 590/9→60 考 200/3→60' '九成同读4/5'
    page_sample="$work/考"
    sed 's/九分寸之六/九分寸之五/' "$tk" >"$page_sample"
    check 同改仍验磬铭 "$original" 1 '史 590/9→60 考 590/9→60' '逆得200/3分，正算590/9分 合0'
    sed 's/九分寸之六/九分寸之九/' "$ss" >"$chart_sample"
    check 寸外分满寸 "$original" 2 '寸外分已满寸'
    sed 's/九分寸之六/九分六/' "$ss" >"$chart_sample"
    check 失分数标志 "$original" 2 '分寸之'
    chart_sample="$ss"
    sed 's/七分半/七分/' "$tk" >"$page_sample"
    check 通考落半 "$original" 1 '史 375→675/2 考 375→337'
    sed 's/股长尺八寸/股长尺九寸/' "$tk" >"$page_sample"
    check 省一尺改寸 "$original" 1 '史 200→180 考 200→190'
    page_sample=
    change '特磬十二，黃鍾厚二寸一分' '特磬十二，黃鍾厚二寸二分'
    check 正文改首 "$work/试本" 1 '黄钟22分至应钟35分，三处对读有差'
    change '股博三分去一，以為鼓博' '股博六分去二，以為鼓博'
    check 铭文同率异法 "$work/试本" 1 '磬铭大鼓博 6分去2' '合1'
    change '三分去一為鼓博【其率六寸六分六厘六毫】' '三分去一為鼓博【其率六寸六分六厘七毫】'
    check 改刊为舍 "$work/试本" 1 '弃余6666 舍余6667 刊对弃余差'
    sed 's/参分其鼓博，以其一为之厚/参分其鼓博，以其二为之厚/' "$tk" >"$work/考"
    page_sample="$work/考"
    check 礼式取二 "$original" 1 '按引礼鼓博3取2，大400/9分、小40分'
    sed 's/参分其鼓博，以其一为之厚/参分其鼓博为之厚/' "$tk" >"$work/考"
    check 礼式失取数 "$original" 2 '分其鼓博，以其'
)
check_fan_shapes() (
    mode=--范磬损益
    ss="$here/../影本旁证/宋磬旁读/宋史两段.txt"
    tk="$here/../影本旁证/宋磬旁读/通考一段.txt"
    zs="$here/../影本旁证/石音两本/周禮注疏磬句.txt"
    check 范议原读 "$original" 1 '宋史「服之博」' '通考「股之博」' '对通考5/5' '史考六数同6/6' '弦/鼓长 1' '单位字11/12，编特两路144/144' '距起律7153/59049寸'
    cmp "$work/回单" "$here/验例/范磬损益回单.txt"
    change '仲呂長六寸五分八厘三毫四線六忽' '仲呂長六寸五分八厘三毫四絲六忽'
    check 只试絲 "$work/试本" 1 '宋史「服之博」' '单位字12/12，编特两路144/144'
    chart_sample="$work/试史"
    sed 's/黃鐘服之博/黃鐘股之博/' "$ss" >"$chart_sample"
    check 只试股 "$original" 1 '宋史「股之博」' '单位字11/12，编特两路144/144'
    check 股絲同试 "$work/试本" 0 '宋史「股之博」' '单位字12/12，编特两路144/144'
    cmp "$work/回单" "$here/验例/范磬损益试读回单.txt"
    sed 's/四寸五分股/四寸六分股/' "$ss" >"$chart_sample"
    check 史首博改一分 "$original" 1 '史考六数同5/6' '不外推'
    chart_sample="$ss"
    page_sample="$work/试考"
    sed 's/其弦一尺三寸五分/其弦一尺三寸六分/' "$tk" >"$page_sample"
    check 范弦改一分 "$original" 1 '史考六数同5/6' '弦/鼓长 136/135' '不外推'
    sed 's/特磬则四倍/特磬则三倍/' "$tk" >"$page_sample"
    sed 's/特磬則四倍/特磬則三倍/' "$ss" >"$work/三倍"
    chart_sample="$work/三倍"
    check 两本俱改倍率 "$original" 1 '特磬3倍' '不外推'
    sed 's/三分损益之/损益之/' "$tk" >"$page_sample"
    chart_sample="$ss"
    check 缺三分 "$original" 2 '三分损益之'
    page_sample="$tk"
    extra_guan="$work/试疏"
    sed 's/股廣四寸半/股廣四寸/' "$zs" >"$extra_guan"
    check 疏例失半 "$original" 1 '对通考4/5' '不外推'
    extra_guan=
    change '南呂長五寸三分姑洗長' '南呂長五寸四分姑洗長'
    check 九进改一分 "$work/试本" 1 '南呂 相生比16/27 蔡比49/81' '生比对蔡表11/12' '编特两路132/144'
    change '黃鍾生林鍾，此二律相協' '黃鍾生夷則，此二律相協'
    check 生序错一律 "$work/试本" 1 '接序11/12，生比对蔡表12/12'
    change '範鎮議曰：「磬之用石者，天成之物也。各以其律' '範鎮議曰：「磬之用石者，天成之物也。各以其音'
    check 缺原书主句 "$work/试本" 2 '范议主句'
)
check_yue_positions() (
    mode=--乐悬左右
    check 乐悬原读 "$original" 0 '反向相望2/2' '器左東，反看左西，实在器左' '器左北，反看左南，实在器左' '对总论2/2'
    cmp "$work/回单" "$here/验例/乐悬左右回单.txt"
    change '笙磬西面，其南笙鍾' '笙磬東面，其南笙鍾'
    check 磬位不动转面 "$work/试本" 1 '反向相望1/2'
    change '南鼓，應鼙在其東，南鼓。' '南鼓，應鼙在其西，南鼓。'
    check 应鼙对面 "$work/试本" 1 '实在器右' '应0、朔1'
    change '東鼓；朔鞞在其北。' '東鼓；朔鞞在其南。'
    check 朔鞞对面 "$work/试本" 1 '实在器右' '应1、朔0'
    change '南鼓；應鼙在其東；一建鼓' '南鼓；應鼙在其西；一建鼓'
    check 疏单处换向 "$work/试本" 1 '疏南/西' '相合1/2'
    change '朔鼙亦東鼓，而居其北' '朔鼙亦南鼓，而居其北'
    check 小鼓独转 "$work/试本" 1 '相合1/2' '应1、朔0'
    change '而鼙常在其左矣' '而鼙常在其右矣'
    check 以观者之左代之 "$work/试本" 1 '判「右」应0、朔0'
    change '朔鼙在西，應鼙在東' '朔鼙在東，應鼙在西'
    check 总论互换 "$work/试本" 1 '对总论0/2' '应1、朔1'
    change '則凡樂之奏常先西矣' '則凡樂之奏常先東矣'
    check 改全场先后 "$work/试本" 1 '礼书先東'
    change '東鼓；朔鞞在其北。' '東鼓；朔鞞在其□。'
    check 方位缺读 "$work/试本" 2 '□'
)
check_first_response() (
    mode=--朔应八声
    check 朔应原读 "$original" 1 '以朔为首35排' '「朔應大」余10排' '余1排「朔應大應大應大應」' '「箱、鞞共」8声' '逐对排与枚举同1。兔罝合，羔羊有差'
    cmp "$work/回单" "$here/验例/朔应八声回单.txt"
    change '箱、鞞共八聲' '鼓、鞞共八聲'
    check 羔羊试鼓 "$work/试本" 0 '兔罝合，羔羊合' '共96声'
    cmp "$work/回单" "$here/验例/朔应八声试读回单.txt"
    change '先擊朔鼙，次擊應鼙，乃擊大鼓' '先擊應鼙，次擊朔鼙，乃擊大鼓'
    check 反疏前二 "$work/试本" 1 '「應朔大」余0排' '逐对排与枚举同0'
    change '大射有朔鼙應鼙，詩又以應配朄，則朔鼙乃朄鼓也' '大射有朔鼙應鼙，詩又以應配朄，則朔鼙乃應鼓也'
    check 朔名移应 "$work/试本" 1 '器名或明数有差'
    change '每一句畢，朄鼓一聲，應鞞一聲' '每一句畢，朄鼓一聲，應鞞二聲'
    check 合乐应数加一 "$work/试本" 1 '合乐朄1应2大3' '止于排前'
    change '鼓、鞞共八聲。】△擬《召南》' '鼓、鞞共七聲。】△擬《召南》'
    check 兔罝改总数 "$work/试本" 1 '「鼓、鞞共」7声' '兔罝有差'
    change '《兔罝》三章，章四句。【每句畢' '《兔罝》二章，章四句。【每句畢'
    check 兔罝少章 "$work/试本" 1 '共64声' '兔罝有差'
    change '每一句畢，朄鼓一聲，應鞞一聲' '每一句畢，朄鼓一聲，應鞞□聲'
    check 应数不明 "$work/试本" 2 '缺读'
)
check_qiliang_power() (
    mode=--七量整幂
    check 底稿整幂 "$original" 1 '正律黃鍾內周 码011111111111111121 借0 约后2次 刊高' '半律黃鍾外周 码011111111111111121 借1 约后2次 刊高' '实印204格 弃203 舍110 恰整5，含借栏252格 弃250 舍131 恰整6'
    cmp "$work/回单" "$here/验例/七量整幂回单.txt"
    sed -n '356p;362,370p;730p;740p;892,1012p' "$original" >"$work/裁"
    check 遮卷一和七栏短句 "$work/裁" 1 '含借栏252格 弃250'
    cmp "$work/回单" "$here/验例/七量整幂回单.txt"
    original="$work/裁"
    change '二一【與半律外周同】' '一一【與半律外周同】'
    check 仅换一格 "$work/试本" 0 '实印204格 弃204 舍111 恰整5，含借栏252格 弃252 舍133 恰整6'
    cmp "$work/回单" "$here/验例/七量整幂试读回单.txt"
    cp "$work/试本" "$work/试读"
    original="$work/试读"
    change '九○二八二五五太蔟○一七' '九○二八二五六太蔟○一七'
    check 大吕面幂多一末位 "$work/试本" 1 '倍律大呂麵冪 码018539442419028256' '实印204格 弃203' '含借栏252格 弃251'
    change '徑求冪術：置黃鍾倍律內徑五分' '徑求冪術：置黃鍾倍律內徑六分'
    check 起法异数 "$work/试本" 1 '内径异于五分'
    change '【與半律外周同】' '【與正律外周同】'
    check 错借栏 "$work/试本" 2 '缺读'
    mode=--七量验格
    check 整幂十三边界 "$original" 0 '十三格中13格如期'
    cmp "$work/回单" "$here/验例/七量验格回单.txt"
)
check_area_switch() (
    mode=--幂差四读
    check 逐句原读 "$original" 2 '逐句入格 短短22 长短22 短长21 长长35，短率缺1 异于应钟截九位0' '正律夷則至正律南呂' '缺缺入入' '换应钟后两置同入3'
    cmp "$work/回单" "$here/验例/幂差四读回单.txt"
    sed -n '74p;748,818p;968,988p' "$original" >"$work/裁"
    original="$work/裁"
    change '十憶' '十億'
    check 三段试读 "$work/试本" 1 '逐句入格 短短23 长短22 短长21 长长35，短率缺0 异于应钟截九位0' '只换置救9失10，只换法救3失5' '相抵倍律仲呂至倍律蕤賓' '相抵倍律南呂至倍律無射' '相抵正律南呂至正律無射'
    cmp "$work/回单" "$here/验例/幂差四读试读回单.txt"
    change '○一九六四一八五五○三二九五九六五三' '○一九六四一八五五○四二九五九六五三'
    check 长置越过短格 "$work/试本" 1 '长表在短格上'
)
check_area_limits() (
    mode=--幂差四读
    sed -n '74p;748,818p;968,988p' "$original" | sed 's/十憶/十億/' >"$work/裁"
    original="$work/裁"
    change '一○五九四六三○九四三五九二九五二六四五六一八二五' '一○五九四六三○九四三一八五九○四八六二四一六七○'
    check 姑洗最小可入 "$work/试本" 1 '短置短法越顶3，换应钟后两置同入3' '计入长置须加318590486241670　两置同容[1059463094318590486241670,1059463094973111154347954] 应钟入1'
    change '一○五九四六三○九四三五九二九五二六四五六一八二五' '一○五九四六三○九四三一八五九○四八六二四一六六九'
    check 姑洗少一个末位 "$work/试本" 1 '短置短法越顶3，换应钟后两置同入2' '计入长置须加318590486241670　两置同容[1059463094318590486241670,1059463094973111154347954] 应钟入0'
    change '一○五九四六三○九四三五九二九五二六四五六一八二五' '一五九四六三○九四三五九二九五二六四五六一八二五'
    check 应钟少圈 "$work/试本" 2 '旁通缺读「应钟码须一又二十四位」'
)
check_mi_short_common() (
    mode=--短幂同法
    check 短幂原读 "$original" 0 '同法同起　可用除率[1059463094356078694821654,1059463094376601087344231] 共20522392522578个'
    cmp "$work/回单" "$here/验例/短幂同法回单.txt"
    sed -n '748,818p' "$original" | sed -E 's/為實，以[^，]*，以[^，]*，得/為實，□，得/g' > "$work/去率"
    test "$(grep -o '□' "$work/去率" | awk 'END{print NR}')" = 35
    if grep -E '乘之|除之|億|憶' "$work/去率" >/dev/null; then exit 1;fi
    check 短表撤尽乘除 "$work/去率" 0 '共20522392522578个'
    cmp "$work/回单" "$here/验例/短幂同法回单.txt"
    change_row 750 '四十一忽' '四十二忽'
    check 大吕只改前得 "$work/试本" 1 '置大呂倍律麵冪前得后置不等'
    cp "$work/试本" "$work/改得"
    original="$work/改得"
    change_row 752 '四十一忽' '四十二忽'
    check 大吕前后同增一忽 "$work/试本" 0 '同法同起　可用除率[1059463094363002021060765,1059463094379073644850335] 共16071623789571个'
)
check_mi_long_common() (
    mode=--长幂同法
    check 长幂原读 "$original" 0 '同法同起　可用除率[1059463094359295264220385,1059463094359295266346065] 共2125681个'
    cmp "$work/回单" "$here/验例/长幂同法回单.txt"
    sed -n '968,988p' "$original" > "$work/仅长"
    check 仅给长幂三组 "$work/仅长" 0 '共2125681个'
    cmp "$work/回单" "$here/验例/长幂同法回单.txt"
    change_row 970 '九○二八二五五' '九○二八二五六'
    check 长表大吕末位增一 "$work/试本" 1 '断前 法1059463094359295266346065' '断后 法1059463094359295266346066' '相邻法一小一大，二十四位无解'
    change_row 970 '黃鍾○一九' '黃鍾一九'
    check 长表去首圈 "$work/试本" 2 '旁通缺读「长幂须十八字并以圈起」'
)
check_mi_integer_power() (
    mode=--幂法验端
    check 整幂复核 "$original" 0 '四端四邻确验8/8，逐格共288次'
    cmp "$work/回单" "$here/验例/幂法验端回单.txt"
    original_short="$here/验例/短幂同法回单.txt"
    sed 's/1059463094356078694821654/1059463094356078694821655/g' "$original_short" >"$work/移界"
    chart_sample="$work/移界"
    check 左外邻移进交内 "$original" 1 '左外邻 法1059463094356078694821654　整幂有交' '四端四邻确验'
    sed 's/1964185503198492767936748372120287/1964185503198492767936748372120000/' "$original_short" >"$work/移界"
    check 见证下端越界 "$original" 1 '内收首幂全段在交内0' '四端四邻确验7/8'
    sed 's/1059463094356078694821654/105946309435607869482165/g' "$original_short" >"$work/移界"
    check 法码缺位 "$original" 2 '旁通缺读「验端数字格式」'
)
check_mi_reveal() (
    mode=--幂法揭书
    check 原书揭率 "$original" 0 '首有整数法11位，应钟原率弃余首合12位，舍余首合11位' '首有整数法18位，应钟原率弃余首合19位，舍余首合18位' '首幂16位　确点[196418550329596534,196418550329596535]' '全数作点0，留一格有交1，整格全含0'
    cmp "$work/回单" "$here/验例/幂法揭书回单.txt"
    change_row 820 '六四一八五五○三二九五九六五' '六四一八五五○三二九五九六六'
    check 全数末位加一 "$work/试本" 1 '面幂8位　固定应钟原率，首幂确点最少9位。卷三的十四位全数作点1，留一格有交1，整格全含1' '面幂15位　固定应钟原率，首幂确点最少16位。卷三的十四位全数作点0，留一格有交0，整格全含0'
    change_row 74 '一○五九四六三○九四三五九二九五二六四五六一八二五' '一○五九四六三○九四三五○○○○○○○○○○○○○'
    check 应钟截十一位补圈 "$work/试本" 1 '首有整数法11位，应钟原率弃余首合-1位，舍余首合-1位' '应钟原率不在本表同起域'
    change_row 74 '一○五九四六三○九四三五九二九五二六四五六一八二五' '一五九四六三○九四三五九二九五二六四五六一八二五'
    check 应钟缺圈 "$work/试本" 2 '旁通缺读「验端数字格式」'
)
check_mi_diameter() (
    mode=--径幂合表
    check 径幂同根 "$original" 0 '中实亿格商38580246913余94，四步相合1' '短表弃12舍11，长表弃19舍18' '应钟原率与同一正根，短长两表各三十六格全合'
    cmp "$work/回单" "$here/验例/径幂合表回单.txt"
    sed -n '74p;740p;748,818p;968,988p' "$original" | sed -E 's/為實，以[^，]*，以[^，]*，得/為實，□，得/g' > "$work/四段"
    test "$(grep -o '□' "$work/四段" | awk 'END{print NR}')" = 35
    check 四段去率去全数 "$work/四段" 0 '短表弃12舍11，长表弃19舍18'
    cmp "$work/回单" "$here/验例/径幂合表回单.txt"
    change_row 740 '六百二十五分' '六百二十六分'
    check 再方改一 "$work/试本" 1 '四步相合0' '径求幂中间数不合'
    change_row 970 '九○二八二五五' '九○二八二五六'
    check 仅长表失合 "$work/试本" 1 '率24位　弃1059463094359295264561825 短1长0' '短表弃12舍11，长表弃-1舍-1'
    change_row 740 '為實，開平方法除之' '為實，開方法除之'
    check 缺开方字 "$work/试本" 2 '缺读'
)
check_ratio_long() (
    mode=--立成还率
    check 七量还率原读 "$original" 1 '外周三十五邻无共同真比' '內周三十五邻无共同真比' '實積各邻　弃余唯一定值1/35，舍余唯一定值2/35' '弃[112246204830937298,112246204830937298] 舍[112246204830937298,112246204830937298]'
    cmp "$work/回单" "$here/验例/立成还率回单.txt"
    sed -n '892,1012p' "$original" > "$work/仅立成"
    check 撤去卷一和所有短句 "$work/仅立成" 1 '外周三十五邻无共同真比'
    cmp "$work/回单" "$here/验例/立成还率回单.txt"
    change_row 928 '二一【與半律外周同】' '一一【與半律外周同】'
    check 两周同源试读 "$work/试本" 0 '外周三十五邻交集投至9位' '內周三十五邻交集投至9位'
    cmp "$work/回单" "$here/验例/立成还率试读回单.txt"
    change_row 928 '【與半律外周同】' '【與正律外周同】'
    check 借错组必停 "$work/试本" 2 '旁通缺读「【與半律外周同】」'
    change_row 892 '黃鍾二○○' '黃鍾二○'
    check 缺圈不补 "$work/试本" 2 '旁通缺读「倍律通長'
    mode=--还率端点
    check 端点四取及交乘 "$original" 0 '3/2 取0位 上开1 商1 余1 弃1 舍1' '3/2 取0位 上开0 商1 余1 弃1 舍2'
    cmp "$work/回单" "$here/验例/还率端点回单.txt"
)
check_ratio_short() (
    mode=--七栏逐句
    check 七栏逐句原读 "$original" 2 '对立成980项　缺4 异1。除率只容弃140，只容舍0，两可104，皆离0' '原句短算245步　合237 离4 缺4'
    cmp "$work/回单" "$here/验例/七栏逐句回单.txt"
    change_row 436 '二千二百三十六除之' '二千二百三十七除之'
    check 外周首句只改末字 "$work/试本" 2 '只容舍　弃[1029302236,1029302236] 舍[1029302237,1029302237]' '除率只容弃139，只容舍1，两可104，皆离0'
    change_row 436 '二千二百三十六除之' '二千二百三十八除之'
    check 除率两法都不容 "$work/试本" 2 '对立成980项　缺4 异2。除率只容弃139，只容舍0，两可104，皆离1'
    change_row 372 '，為大呂。' '，為太蔟。'
    check 去律错位 "$work/试本" 2 '旁通缺读「置黃鍾倍律通長」'
    change_row 428 '二寸八分○六毫一線' '二十八分○六毫一絲'
    for n in 430 568 698 716 788; do
        cp "$work/试本" "$work/上次"
        original="$work/上次"
        case "$n" in
            430) change_row 430 '二寸八分○六毫一絲' '二十八分○六毫一絲' ;;
            568) change_row 568 '九線' '九絲' ;;
            698) change_row 698 '九分二厘四毫' '九分三厘四毫' ;;
            716) change_row 716 '十億承之' '十億乘之' ;;
            788) change_row 788 '十憶' '十億' ;;
        esac
    done
    check 六处依影短算仍离 "$work/试本" 1 '对立成980项　缺0 异0。除率只容弃140，只容舍0，两可105，皆离0' '原句短算245步　合242 离3 缺0' '麵冪三十五句　置合35 得合35 乘合35 除入35　弃容35 舍容35　短算合32 离3 缺0'
    cmp "$work/回单" "$here/验例/七栏逐句试读回单.txt"
    test "$(grep -c '短算离$' "$work/回单")" = 3
)
check_ratio_cell() (
    mode=--立成寻格
    check 两周同格 "$original" 1 '外周撤半律黃鍾　可还[011111111111111110,011111111111111111]' '內周撤正律黃鍾　可还[011111111111111110,011111111111111111]' '外周半律黃鍾候选011111111111111110　三组平方有交0' '內周正律黃鍾候选011111111111111110　三组平方有交1'
    cmp "$work/回单" "$here/验例/立成寻格回单.txt"
    sed -n '892,1012p' "$original" > "$work/仅立成"
    check 只给实刊和四条夹注 "$work/仅立成" 1 '內周单格可解1处'
    cmp "$work/回单" "$here/验例/立成寻格回单.txt"
    change_row 928 '二一【與半律外周同】' '一○【與半律外周同】'
    check 邻格可通同律未通 "$work/试本" 1 '外周邻界有交' '外周原刊另验同律三组平方有交11/12' '內周原刊另验同律三组平方有交12/12'
    cmp "$work/回单" "$here/验例/立成寻格邻值回单.txt"
    change_row 928 '二一【與半律外周同】' '一一【與半律外周同】'
    check 试读一一两路皆容 "$work/试本" 0 '外周原刊另验同律三组平方有交12/12' '內周原刊另验同律三组平方有交12/12'
    cmp "$work/回单" "$here/验例/立成寻格试读回单.txt"
    cp "$work/试本" "$work/试读"
    original="$work/试读"
    change_row 892 '黃鍾二○○' '黃鍾二○一'
    check 单改通长首格 "$work/试本" 1 '通長撤倍律黃鍾　可还[199999999999999999,200000000000000001]' '通長单格可解1处'
    change_row 1010 '六四三' '六四八'
    check 单改实积末格 "$work/试本" 1 '實積撤半律應鍾　可还[006889761510278643,006889761510278644]' '實積单格可解1处'
)
check_heng() (
    mode=--横黍
    check 横黍原刊 "$original" 2 \
        '夷則置率缺读「六億二千九百九十六萵○五百二十四」' '得名 太蔟，长名 太族，总诀 太蔟' \
        '第3法第6步　本句乘 500000000 除 529731047，与书长 70710678 纤有差' \
        '第1法　置率 11/12，律名 12/12，句中乘除 12/12，本句书长 11/11，按正表与总诀 12/12' \
        '第2法　置率 12/12，律名 11/12，句中乘除 12/12，本句书长 12/12，按正表与总诀 12/12' \
        '第3法　置率 12/12，律名 12/12，句中乘除 11/12，本句书长 11/12，按正表与总诀 12/12' \
        '第4法　置率 12/12，律名 12/12，句中乘除 12/12，本句书长 12/12，按正表与总诀 12/12' \
        '第1法　连续十二生：留全商 10/12，逐步舍至亿位 11/12，逐步舍至纤 1/12' \
        '第2法　连续十二生：留全商 11/12，逐步舍至亿位 9/12，逐步舍至纤 1/12' \
        '第3法　连续十二生：留全商 11/12，逐步舍至亿位 11/12，逐步舍至纤 2/12' \
        '第4法　连续十二生：留全商 6/12，逐步舍至亿位 12/12，逐步舍至纤 1/12' \
        '第4法第5步　林鍾首次亿码分歧，连算 667419926，刊 667419927' \
        '第1法　全商末步偏长，差量取整为 702' '第2法　全商末步偏长，差量取整为 152' \
        '第3法　全商末步偏长，差量取整为 203' '第4法　全商末步偏长，差量取整为 866'
    change '九十六萵○五百二十四' '九十六萬○五百二十四'
    check 只补置率 "$work/试本" 1 '第1法　置率 12/12' '长名 太族' '除 529731047'
    cp "$work/试本" "$work/试读一"
    original="$work/试读一"
    change '得太蔟。太族長' '得太蔟。太蔟長'
    cp "$work/试本" "$work/试读二"
    original="$work/试读二"
    change '五億二千九百七十三萬一千四十七除之' '五億二千九百七十三萬一千五百四十七除之'
    cp "$work/试本" "$work/影本试读"
    original="$work/影本试读"
    check 三处依影试读 "$original" 0 '第2法　置率 12/12，律名 12/12' '第3法　置率 12/12，律名 12/12，句中乘除 12/12，本句书长 12/12' '第4法　连续十二生：留全商 6/12'
    change '黃鍾半律長五寸' '黃鍾半律長六寸'
    check 半黄钟跨行书长 "$work/试本" 1 '第3法第12步' '第3法　置率 12/12，律名 12/12，句中乘除 12/12，本句书长 11/12，按正表与总诀 11/12'
    change '新法置黃鍾半率五億為實，十億乘之' '新法置黃鍾半率五億為實，五億乘之'
    check 第四法只改句乘 "$work/试本" 1 '第4法第1步' '第4法　置率 12/12，律名 12/12，句中乘除 11/12，本句书长 11/12，按正表与总诀 12/12'
    change '其一：黃鍾生林鍾，林鍾生太蔟' '其一：黃鍾生林鍾，林鍾生大呂'
    check 首诀错律 "$work/试本" 2 '横黍句首应见「林鍾生太蔟，」'
    change '皆以六億六千七百四十一萬九千九百二十七除之。' '皆以六億六千七百四十萬九千九百二十七除之。'
    check 除率与正表不同 "$work/试本" 2 '横黍总诀乘除与正率表待核'
    change '黃鍾半率五億為實，十億乘之，九億四千三百八十七萬四千三百一十二除之，所得億約為寸，得應鍾。應鍾長五寸二分九厘七毫三絲一忽五微四纖' ''
    check 少去半黄起句 "$work/试本" 2 '横黍句首应见「黃鍾半率」'
)
check_san() (
    mode=--三黍
    check 三黍原刊 "$original" 0 \
        '斜黍黃鍾生林鍾　本句 60067793 纤，余 708396732/1498307076 纤' \
        '纵黍仲呂生黃鍾　本句 81000000 纤，余 0/' \
        '其一明载　斜句乘除与律名 12/12，本句算长 12/12；纵句乘除与律名 12/12，本句算长 12/12' \
        '其一同一全商入三种刊长区间 12/12；先取刊纤再换尺：横转斜 2/12，斜转纵 10/12，横转纵 7/12' \
        '第2法对其一同律刊长　斜 12/12，纵 12/12' '第3法仿算黃鍾半律　斜 45000000 纤，纵 40500000 纤' '第4法对其一同律刊长　斜 12/12，纵 12/12'
    change '九寸【每寸十分，餘律做此。】' '九寸【每寸九分，餘律做此。】'
    check 换尺起题的进制改动 "$work/试本" 2 '香炉未交出完整回单'
    change '十億折半為實，九億乘之' '十億為實，九億乘之'
    check 斜黍漏折半 "$work/试本" 1 '斜黍句式有差：置 1000000000，乘 9 亿，折因 1' '斜句乘除与律名 11/12，本句算长 11/12' '同一全商入三种刊长区间 12/12'
    change '六億六千七百四十一萬九千九百二十七為實，九億乘之' '六億六千七百四十一萬九千九百二十七折半為實，十八億乘之'
    check 句中乘率与折半抵消 "$work/试本" 1 '斜句乘除与律名 11/12，本句算长 12/12' '同一全商入三种刊长区间 12/12'
    change '十億，以八十一億乘之，折半退位為實' '十億，以八十一億乘之，折半為實'
    check 纵黍漏退位 "$work/试本" 1 '纵黍句式有差：置 1000000000，乘 81 亿，折因 2，退因 1' '纵句乘除与律名 11/12，本句算长 11/12'
    change '林鍾長六寸○○六毫七絲七忽九微三纖' '林鍾長六寸○○六毫七絲七忽九微二纖'
    check 斜黍首行少一纤 "$work/试本" 1 '同一全商入三种刊长区间 11/12' '第2法对其一同律刊长　斜 11/12，纵 12/12' '第4法对其一同律刊长　斜 11/12，纵 12/12'
    change '林鍾長五寸四分○六毫一絲○一微四纖' '林鍾長五寸四分○六毫一絲○一微三纖'
    check 纵黍首行少一纤 "$work/试本" 1 '同一全商入三种刊长区间 11/12' '第2法对其一同律刊长　斜 12/12，纵 11/12'
    change '黃鍾長八寸一分【還元】' '黃鍾長八寸二分【還元】'
    check 纵黍还元刊长多一分 "$work/试本" 1 '书 82000000 纤' '纵句乘除与律名 12/12，本句算长 11/12' '第3法对其一同律刊长　斜 12/12，纵 11/12'
    change '今載其一，餘三法皆仿此，故不悉載。' '今載其二，餘三法皆仿此，故不悉載。'
    check 其一与仿算的界语改变 "$work/试本" 2 '香炉未交出完整回单'
)
check_jiu() (
    mode=--九因
    check 九因底稿 "$original" 1 '题名「南昌」，算句律名「南呂」' \
        '大呂至毫　算 0，书 0，余 759361032/1000000000' '大呂至絲　算 6，书 6，余 834249288/1000000000' \
        '九因　黄钟整寸合 1，逐位 88/88，题长 11/11，总句 11/11，置率 11/11，题名 10/11' \
        '半律　题 44444444，总 44444444，八因九归字位 44444444；九因至纤余 500000000/1000000000 纤' \
        '纵黍十进十二句 12/12，两尺整量或末位区间相容 12/12，半律合 1'
    change '南昌長五寸三分一厘四毫' '南呂長五寸三分一厘四毫'
    cp "$work/试本" "$work/南吕影读"
    original="$work/南吕影读"
    check 九因影本题名 "$original" 0 '逐位 88/88，题长 11/11，总句 11/11，置率 11/11，题名 11/11'
    change '此法每寸九分，每分九厘' '此法每寸九分，每分十厘'
    check 九进混入十进位法 "$work/试本" 2 '每分九厘'
    change '得五纖。凡九因八遍，共得八寸四分' '得四纖。凡九因八遍，共得八寸四分'
    check 九因只改本步 "$work/试本" 1 '大呂至纖　算 5，书 4' '逐位 87/88，题长 11/11，总句 11/11'
    change '得五纖。凡九因八遍，共得八寸四分' '得九纖。凡九因八遍，共得八寸四分'
    check 九进末位误入九 "$work/试本" 2 '九进位只收○至八'
    change '大呂長八寸四分四厘○六絲七忽四微五纖' '大呂長八寸四分四厘○六絲七忽四微四纖'
    check 九因只改题长 "$work/试本" 1 '大呂　题 84406744，总 84406745' '逐位 88/88，题长 10/11，总句 11/11'
    change '共得八寸四分四厘○毫六絲七忽四微五纖，為大呂' '共得八寸四分四厘○毫六絲七忽四微一纖，為大呂'
    check 九因只改总句 "$work/试本" 1 '大呂　题 84406745，总 84406741，两尺区间合 0' '逐位 88/88，题长 11/11，总句 10/11' '区间相容 11/12'
    change '黃鍾長八寸一分【還元】' '黃鍾長八寸二分【還元】'
    check 九因另查十进整量 "$work/试本" 1 '逐位 88/88' '纵黍十进十二句 11/12，两尺整量或末位区间相容 11/12'
    change '四微四纖，為黃鍾半律。' '四微五纖，為黃鍾半律。'
    check 半律八因九归末位 "$work/试本" 1 '半律　题 44444444，总 44444445，八因九归字位 44444444' '半律合 0'
    change '八寸四分四厘○毫六絲七忽四微五纖，為大呂' '八寸四分四厘○六絲七忽四微五纖，為大呂'
    check 总句省零单位 "$work/试本" 2 '九进位应有毫'
)
check_qidu() (
    mode=--起度
    check 卷首起度 "$original" 0 '先置　1 寸乘 3 得 3 寸，再乘 4 得 12 寸；还平方 81 分，合 1' '断节　120 分减 39 分余 81 分；每寸 10 分，断段折 39 分，余段折 81 分；洛书自乘 81，合 1' '黄钟　纵黍 9 寸 × 9 = 81 分，横黍 10 寸 × 10 = 100 分；卷四另载 81、100 分，合 1' '大泉径　汉尺 10 分，占黄钟 10/90；黄帝、宋尺 9 分，占黄钟 9/81，合 1'
    change '三之為三寸，又四之為十二寸也' '三之為三寸，又五之為十二寸也'
    check 只改再乘之数 "$work/试本" 1 '再乘 5 得 15 寸；还平方 81 分，合 0'
    change '律呂之全數也，除去三十九' '律呂之全數也，除去三十八'
    check 断分少一 "$work/试本" 1 '120 分减 38 分余 82 分' '余段折 81 分；洛书自乘 81，合 0'
    change '全數之內，斷去三寸九分' '全數之內，斷去三寸八分'
    check 断段改读 "$work/试本" 1 '断段折 38 分，余段折 81 分；洛书自乘 81，合 0'
    change '其長以橫黍言之，則為一百分' '其長以橫黍言之，則為一百○一分'
    check 横黍异卷另数 "$work/试本" 1 '卷四另载 81、101 分，合 0'
    change '黃帝尺、宋尺皆以大泉之徑為九分' '黃帝尺、宋尺皆以大泉之徑為八分'
    check 钱径改一尺 "$work/试本" 1 '黄帝、宋尺 8 分，占黄钟 8/81，合 0'
    change '黍之長，古尺以為分，而莽歆之尺' '黍之廣，古尺以為分，而莽歆之尺'
    check 卷首误换黍向 "$work/试本" 1 '黄帝、宋尺 9 分，占黄钟 9/81，合 0'
    change '百二十者，律呂之全數也' '百數十者，律呂之全數也'
    check 全数不能读 "$work/试本" 2 '尺数缺读'
)
check_fendu() (
    mode=--分度
    check 两尺原刊 "$original" 0 '横黍　全尺 100000000 纤，折半商 50000000 余 0；卷一题长 50000000 纤，距半尺 0/2 纤；逐级 7/7，尺文合 1，半律合 1' '纵黍　全尺 43046721 纤，折半商 21523360 余 1；卷一题长 21523360 纤，距半尺 1/2 纤；逐级 7/7，尺文合 1，半律合 1'
    change '黃鍾半律長五寸' '黃鍾半律長六寸'
    check 横尺半律只增一寸 "$work/试本" 1 '卷一题长 60000000 纤，距半尺 -20000000/2 纤' '卷一题长 21523360 纤，距半尺 1/2 纤'
    change '黃鍾半律長四寸四分四厘四毫四絲四忽四微四纖。' '黃鍾半律長四寸四分四厘四毫四絲四忽四微五纖。'
    check 纵尺半律只增一纤 "$work/试本" 1 '卷一题长 21523361 纤，距半尺 -1/2 纤；逐级 7/7，尺文合 1，半律合 0'
    change '每微九纖，所謂以九為法者也' '每微八纖，所謂以九為法者也'
    check 纵尺末级单独换法 "$work/试本" 1 '纵黍　每微载 8 纖，总法 9' '全尺 38263752 纤' '题长 19131876 纤，距半尺 0/2 纤；逐级 6/7'
    change '黃鍾之長十寸，凡百分者，取象河圖之十自相乘' '黃鍾之長十寸，凡九十九分者，取象河圖之十自相乘'
    check 横尺复述与格数分验 "$work/试本" 1 '距半尺 0/2 纤；逐级 7/7，尺文合 0，半律合 1'
    change '每微十纖，所謂以十為法者也' '每微數纖，所謂以十為法者也'
    check 尺的倍率缺字 "$work/试本" 2 '尺的相邻单位倍率缺读'
    change '黃鍾半律長五寸' '黃鍾半律長五寸半'
    check 横尺题末余字 "$work/试本" 2 '半律题长末有余字'
    change '每微十纖，所謂以十為法者也' '每微十纖，每纖十沙，所謂以十為法者也'
    check 七级不可旁添 "$work/试本" 2 '七级分度之后有余字'
)
check_pipes() (
    mode=--管长
    check 两尺三十二管 "$original" 0 '纵黍正律大呂　商 6192 毫，余 759361032/1000000000 毫，刊 6192 毫' '纵黍半律太蔟　商 2922 毫，余 1186488798/2000000000 毫，刊 2922 毫' '横黍正律姑洗　商 7937 毫，余 5250000/1000000000 毫，刊 7937 毫' '纵黍　全尺 6561 毫，正律 12/12，半律 4/4' '横黍　全尺 10000 毫，正律 12/12，半律 4/4' '纵黍　同一原比取至毫，弃余合刊 16/16，舍余合刊 10/16' '横黍　同一原比取至毫，弃余合刊 16/16，舍余合刊 11/16'
    change '太蔟長四寸○○六毫夾鍾長三寸七分○四毫' '太蔟長四寸○○七毫夾鍾長三寸七分○四毫'
    check 纵尺半律多一毫 "$work/试本" 1 '余 1186488798/2000000000 毫，刊 2923 毫' '正律 12/12，半律 3/4' '横黍　全尺 10000 毫，正律 12/12，半律 4/4' '纵黍　同一原比取至毫，弃余合刊 15/16，舍余合刊 11/16'
    change '姑洗長七寸九分三厘七毫三分三厘七毫' '姑洗長七寸九分三厘八毫三分三厘七毫'
    check 横尺正律只改通长 "$work/试本" 1 '余 5250000/1000000000 毫，刊 7938 毫' '横黍　全尺 10000 毫，正律 11/12，半律 4/4'
    change '姑洗長七寸九分三厘七毫三分三厘七毫' '姑洗長七寸九分三厘七毫三分三厘八毫'
    check 相邻径数不混入通长 "$work/试本" 0 '横黍正律姑洗　商 7937 毫，余 5250000/1000000000 毫，刊 7937 毫' '横黍　全尺 10000 毫，正律 12/12，半律 4/4'
    change '太蔟長四寸○○六毫夾鍾長三寸七分○四毫' '太蔟長四寸○○九毫夾鍾長三寸七分○四毫'
    check 纵尺毫位不能作九 "$work/试本" 2 '刊长字位超出本尺进位'
    change '二分六厘二毫夾鍾長七寸五分一厘○' '二分六厘二毫姑洗長七寸五分一厘○'
    check 夹栏后律名错序 "$work/试本" 2 '纵黍正律应见夾鍾，实见姑洗'
    change '黃鍾之率十億【本是十寸，命作十億。】大呂之率九億四千三百八十七萬四千三百一十二' '黃鍾之率十億【本是十寸，命作十億。】大呂之率八億四千三百八十七萬四千三百一十二'
    check 卷一改率两尺同验 "$work/试本" 1 '纵黍　全尺 6561 毫，正律 11/12，半律 3/4' '横黍　全尺 10000 毫，正律 11/12，半律 3/4'
    change '此尺每寸九分，每分九厘，每厘九毫' '此尺每寸九分，每分九厘，每厘八毫'
    check 卷十改毫尺入管 "$work/试本" 1 '纵黍　全尺 5832 毫' '横黍　全尺 10000 毫，正律 12/12，半律 4/4'
)
check_six() (
    mode=--六尺
    check 六尺全读底稿 "$original" 2 '斜黍正律夷則　商 5669 毫，余 644716000/1000000000 毫，刊缺读「五寸六分六嫠九毫」' '周尺　黄钟 12500 毫，正律 12/12，半律 4/4' '六尺通长　合刊 95/96，可读有差 0，缺读 1'
    change '夷則長五寸六分六嫠九毫' '夷則長五寸六分六釐九毫'
    cp "$work/试本" "$work/斜黍影读"
    original="$work/斜黍影读"
    check 六尺依影试读 "$original" 0 '斜黍正律夷則　商 5669 毫，余 644716000/1000000000 毫，刊 5669 毫' '商尺　黄钟 8000 毫，正律 12/12，半律 4/4' '六尺通长　合刊 96/96，可读有差 0，缺读 0'
    change '夷則長五寸六分六釐九毫' '夷則長五寸六分六厘八毫'
    check 厘位可读而末毫有差 "$work/试本" 1 '斜黍正律夷則　商 5669 毫，余 644716000/1000000000 毫，刊 5668 毫' '六尺通长　合刊 95/96，可读有差 1，缺读 0'
    change '夾鍾長一尺○五分一厘一毫' '夾鍾長一尺一寸五分一厘一毫'
    check 周尺跨尺误增一寸 "$work/试本" 1 '刊 11511 毫' '周尺　黄钟 12500 毫，正律 11/12，半律 4/4' '六尺通长　合刊 95/96，可读有差 1，缺读 0'
    change '成湯以夏尺之十二寸有半寸為尺，則黃鍾之長乃商尺之八寸' '成湯以夏尺之十二寸有半寸為尺，則黃鍾之長乃商尺之九寸'
    check 卷一换尺牵动商尺十六管 "$work/试本" 1 '商尺　黄钟 9000 毫，正律 0/12，半律 0/4' '六尺通长　合刊 80/96，可读有差 16，缺读 0'
)
check_diameters() (
    mode=
    check 临界长积与整根 --验径界 0 '近界下方 -1，近界上方 1，整根相等 0'
    mode=--六尺径
    check 原书径栏 "$original" 0 '六尺通长　合刊 95/96，可读有差 0，缺读 1' '纵九正律黃鍾外径　刊 328 毫，算 328 毫' '斜黍正律夷則外径　刊 357 毫，算 357 毫' '斜黍正律夷則内径　刊 252 毫，算 252 毫' '周尺半律夾鍾内径　刊 286 毫，算 286 毫' '六尺径栏　外径 96/96，内径 96/96'
    change '姑洗長七寸九分三厘七毫三分三厘七毫' '姑洗長七寸九分三厘七毫三分三厘八毫'
    check 径数跨尺续回斜黍 "$work/试本" 1 '斜黍正律無射外径　刊 338 毫，算 337 毫' '六尺径栏　外径 95/96，内径 96/96'
    change '△內徑二分八厘六毫二分七厘八毫' '△內徑二分八厘五毫二分七厘八毫'
    check 纵十内径只差一毫 "$work/试本" 1 '纵十正律黃鍾内径　刊 285 毫，算 286 毫' '六尺径栏　外径 96/96，内径 95/96'
    change '△外徑四分○四毫三分八厘三毫' '△內徑四分○四毫三分八厘三毫'
    check 夹栏径题翻转 "$work/试本" 2 '底稿径题与影页版序不合'
    change '△外徑四分○四毫三分八厘三毫' '△外徑四分○四毫'
    check 少一管不能借下栏 "$work/试本" 2 '径栏缺分数或少了一管'
)
check_paotu_refs() (
    mode=--匏土旁证
    chart_sample="$here/../影本旁证/匏土引文.txt"
    check 匏土四书 "$original" 0 '本书引竽与巢笙皆19 对元史19' '本引550×350，尔雅音义550×350，文献通考550×150' '元史550×340 相差10' '通考上1前3后2合6，元史上1前2后3合6'
    cmp "$work/回单" "$here/验例/匏土旁证回单.txt"
    change '長三寸半作一寸半' '長三寸半作三寸半'
    check 异文不并入正文 "$work/试本" 1 '本书所记异读350' '匏合 土有差'
    change '塤，燒土為之，大如鴆卵' '塤，燒土為之，大如鴈卵'
    check 卵喻不改底稿 "$work/试本" 1 '卵喻 本书鴈 疏鴈 周注鴈'
    mainbook=$original
    original=$chart_sample
    chart_sample="$work/试本"
    change '竽十竹為之與巢笙皆十九簧' '竽十竹為之與巢笙皆十八簧'
    check 元竽簧数 "$mainbook" 1 '本书引竽与巢笙皆19 对元史18' '匏有差 土合'
    change '次曰和笙管皆十九簧' '次曰和笙管皆十三簧'
    check 和笙同名异数 "$mainbook" 1 '元史另一处巢笙和笙皆13' '匏有差 土合'
    change '《风俗通》谓围五寸半，长一寸半' '《风俗通》谓围五寸半，长三寸半'
    check 单改通考 "$mainbook" 1 '文献通考550×350，本书所记异读150' '匏合 土有差'
    change '長三寸四分形如稱錘' '長三寸五分形如稱錘'
    check 元史埙长 "$mainbook" 1 '元史550×350 相差0' '匏合 土有差'
    change '六孔上一前二後三' '六孔上一前三後二'
    check 元史前后六孔不变 "$mainbook" 1 '元史上1前3后2合6' '匏合 土有差'
    change '塤六空' '塤五空'
    check 郑注独改 "$mainbook" 1 '疏引郑6 周礼注郑5空' '匏合 土有差'
    change '分定清濁增改如今制' '分定清濁'
    check 竹簧后改不可脱 "$mainbook" 2 '分定清濁增改如今制'
)
check_xuntu() (
    mode=--埙图试比
    chart_sample="$here/../影本旁证/笙竽埙影录.txt"
    check 埙图两格 "$original" 0 '截取238 近取239 图径240，截合0 近合0' '截取230 近取240 图径240，截合0 近合1' '截取175 近取175 图径175，截合1 近合1' '截取170 近取180 图径175，截合0 近合0' '弃余17 舍余18 图载按孔径17' '弃余15 舍余15 图载按孔径15'
    cmp "$work/回单" "$here/验例/埙图试比回单.txt"
    change '周求徑者，置周全數，九因，四十除之' '周求徑者，置周全數，八因，四十除之'
    check 卷二换因 "$work/试本" 1 '四栏周法与周求径之因不同'
    mainbook=$original
    original=$chart_sample
    chart_sample="$work/试本"
    change '按孔徑一分七釐' '按孔徑一分八釐'
    check 大埙换舍余 "$mainbook" 1 '弃余17 舍余18 图载按孔径18'
    change '大塤高三寸五分圍七寸五分' '大塤高三寸五分圍七寸四分'
    check 试换图围 "$mainbook" 1 '大埙 图围740釐' '小埙 图围550釐'
    change '底徑一寸七分五釐' '底徑一寸七分'
    check 小埙粗格截取 "$mainbook" 1 '截取170 近取180 图径170，截合1 近合0'
)
check_neisi() (
    mode=--内四合读
    check 内四原刊 "$original" 1 '【内四】旧法三黍 有差' '内四合读 按术篇计 合9 有差1'
    cmp "$work/回单" "$here/验例/内四合读原刊回单.txt"
    change_row 1110 '橫黍百分律依售法算黃鍾長十寸' '橫黍百分律依舊法算黃鍾長十寸'
    check 内四依旧试读 "$work/试本" 0 '【内四】旧法三黍 合' '内四合读 按术篇计 合10 有差0'
    cmp "$work/回单" "$here/验例/内四合读依旧试读回单.txt"
)
check_caiwei() (
    check 蔡围底稿 "$original" 1 '分作9重 每寸10分 若依寸试合 重义待校' '精义两积合 容黍合 周径四归有差' '新书每分乘因 2730对1200 差1530 有差' '精义面差对新书初余折圆 213/10000对213/10000 差0 合' '分重试除有差 初径合 再径有差 从刊平方续算合 两差合'
    change_row 2408 '空圍九分' '空圍八分'
    check 首空围 "$work/试本" 1 '空围8分 因10 铢12 首载留样有差' '长乘方分 810对810 差0 合'
    change_row 2408 '積八百一十分' '積八百二十分'
    check 首积独改 "$work/试本" 1 '班志积对首积 810对820 差-10 有差' '圆积对精义 810对820'
    change_row 2410 '黃鍾八百一十分' '黃鍾八百二十分'
    check 班积独改 "$work/试本" 1 '班志积对首积 820对810 差10 有差'
    change_row 2410 '因之以十，' '因之以九，'
    check 自乘改因 "$work/试本" 1 '729对810 差-81 有差' '长乘方分 810对810 差0 合'
    change_row 2410 '為十二銖' '為十銖'
    check 黍称改铢 "$work/试本" 1 '精义每分40/3黍 乘90 每铢120黍' '首载留样有差'
    change_row 2410 '千二百黍為十二銖' '一千三百黍為十二銖'
    check 黍称改数 "$work/试本" 1 '称黍对实龠 1300对1200 差100 有差'
    change_row 2410 '度之九十分' '度之八十分'
    check 受黍改长 "$work/试本" 1 '长乘方分 720对810' '累黍对长 90对80' '管长对精义 90对80'
    change_row 2410 '十三黍又三分黍之一' '十三黍又四分黍之一'
    check 精义分母 "$work/试本" 1 '精义每分53/4黍' '精义每分乘因 2385/2对1200 差-15/2 有差'
    change_row 2410 '三分黍之一' '三分黍之三'
    check 精义余满 "$work/试本" 2 '每分容黍余满一' '缺读'
    change_row 2410 '每一分容十三黍' '每一分容三十黍'
    check 精义三十 "$work/试本" 1 '精义每分乘因 2730对1200 差1530 有差' '新书每分对精义 91/3对91/3 差0 合' '新书每分乘因 2730对1200'
    change_row 2410 '則一千二百也' '則一千一百也'
    check 精义末数 "$work/试本" 1 '末黍对实龠 1100对1200' '精义每分乘因 1200对1100'
    change_row 2410 '乃是屬' '乃是圍'
    check 精义改围字 "$work/试本" 1 '本字「圍」按围试读' '差-213/10000 有差' '两差合'
    change_row 2410 '屬十分三厘八毫' '屬十分三厘九毫'
    check 精义改围长 "$work/试本" 1 '新书围对精义 519/50对1039/100' '两差有差'
    change_row 2410 '三分四厘六毫' '三分四釐六毫'
    check 精义移厘字 "$work/试本" 1 '新书径对精义 173/50对173/50 差0 合' '两差合'
    change_row 2410 '徑三分四厘六毫' '徑三分四厘三毫'
    check 精义改管径 "$work/试本" 1 '开方初径对精义 173/50对343/100' '两差有差'
    change_row 2410 '徑三分四厘六毫' '徑三分四厘六毫一絲'
    check 精义多一丝 "$work/试本" 2 '缺读'
    change_row 2410 '當有九方分' '當有八方分'
    check 精义改方面 "$work/试本" 1 '长乘方分 720对810' '每重对精义方分 9对8' '两差有差'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 2 '内實十三黍' '内實三十黍'
    check 胡氏每分 "$mainbook" 1 '胡氏每分对精义 91/3对40/3 差17 有差' '邻段有差'
    change_row 2 '圍中容九方分' '圍中容八方分'
    check 胡氏方面 "$mainbook" 1 '胡氏方分对精义 8对9 差-1 有差'
    change_row 3 '毎一分容三十黍' '毎一分容十三黍'
    check 新书十三 "$mainbook" 1 '新书每分乘因 1200对1200 差0 合' '新书容黍合' '再径有差'
    change_row 3 '三分黍之一以九十因之' '三分黍之一以八十因之'
    check 新书乘数 "$mainbook" 1 '新书因对长 80对90' '新书每分乘因 7280/3对1200'
    change_row 3 '乃是圍十分三釐八毫' '乃是圍十分三釐七毫'
    check 新书围数 "$mainbook" 1 '新书围对精义 1037/100对519/50' '两差合'
    change_row 3 '徑三分四釐六毫也毎' '徑三分四釐五毫也毎'
    check 新书复述径 "$mainbook" 1 '新书径对精义 69/20对173/50' '开方初径对精义 173/50对173/50'
    change_row 1 '分作九重毎重得' '分作九十重毎重得'
    check 九重改九十 "$mainbook" 1 '起积同单位试除每重 9对9 差0 合' '分重试除合 初径合'
    change_row 1 '毎重得九分圓田術' '毎重得十分圓田術'
    check 每重误十 "$mainbook" 1 '每重对精义方分 10对9' '每重分益 40/3对12'
    change_row 1 '毎重得九分圓田術三分益一得' '毎重得九分圓田術三分益二得'
    check 圆田益数 "$mainbook" 1 '每重分益 15对12 差3 有差'
    change_row 1 '六毫强為實徑' '七毫强為實徑'
    check 强字越上 "$mainbook" 1 '下120409 实120000 上121104 有差' '初径有差'
    change_row 1 '六毫强為實徑' '五毫强為實徑'
    check 强字越下 "$mainbook" 1 '下119025 实120000 上119716 有差' '初径有差'
    change_row 1 '不盡二毫八絲四忽今求' '不盡二毫八絲五忽今求'
    check 初余差忽 "$mainbook" 1 '实减初径自乘对不尽 71/2500对57/2000' '再余对初余 71/2500对57/2000' '两差有差'
    change_row 1 '三分四釐三毫自相乗' '三分四釐六毫自相乗'
    check 后径改同 "$mainbook" 1 '再径自乘对刊平方 29929/2500对29929/2500 差0 合' '初径合 再径合 从刊平方续算合'
    change_row 1 '自相乗得十一分九釐七毫一絲六忽' '自相乗得十一分七釐六毫四絲九忽'
    check 改刊平方 "$mainbook" 1 '再径自乘对刊平方 117649/10000对117649/10000 差0 合' '刊平方补余 117933/10000对12' '从刊平方续算有差'
    change_row 1 '二毫八絲四忽得一十二分' '二毫八絲三忽得一十二分'
    check 再余差忽 "$mainbook" 1 '再余对初余 283/10000对71/2500' '刊平方补余 119999/10000对12' '从刊平方续算有差 两差合'
    change_row 1 '得一千八十分為方積' '得一千○八十分為方積'
    check 方积明圈 "$mainbook" 1 '方积「一千○八十」常读 得1080' '补余乘长 1080对1080 差0 合'
    change_row 1 '得一千八十分為方積' '得一千九十分為方積'
    check 方积九十 "$mainbook" 1 '方积「一千九十」千十明书 百位空 得1090' '补余乘长 1080对1090 差-10 有差'
    change_row 1 '得一千八十分為方積' '得一千八分為方積'
    check 方积少十 "$mainbook" 2 '一千八' '缺读'
    change_row 1 '四分取三分為圓積' '四分取二分為圓積'
    check 圆田取半 "$mainbook" 1 '方积取圆 540对810 差-270 有差' '两差有差'
    change_row 1 '為圓積得八百一十分朱子曰' '為圓積得八百二十分朱子曰'
    check 圆积末数 "$mainbook" 1 '方积取圆 810对820 差-10 有差' '圆积对起积 820对810'
    change_row 1 '以管長九十分乘之' '以管長九十一分乘之'
    check 管长差分 "$mainbook" 1 '管长对精义 91对90 差1 有差' '补余乘长 1092对1080'
    change_row 1 '此章凡言分者皆十分寸之一' '此章凡言分者皆九分寸之一'
    check 新书分寸 "$mainbook" 1 '若每重长一寸对管长 81对90 差-9 有差' '分作9重 每寸9分 若依寸试有差'
    # 只在旁书副本移三处，分别检验同单位分重、复述径、每分黍。并非校定原文。
    change_row 1 '分作九重毎重得' '分作九十重毎重得'
    cp "$work/试本" "$work/只换重"
    original="$work/只换重"
    change_row 1 '三分四釐三毫自相乗' '三分四釐六毫自相乗'
    cp "$work/试本" "$work/重与径"
    original="$work/重与径"
    check 只余黍差 "$mainbook" 1 '分重试除合 初径合 再径合 从刊平方续算合 两差合' '新书容黍有差'
    change_row 3 '毎一分容三十黍' '毎一分容十三黍'
    cp "$work/试本" "$work/三处试读"
    original="$work/三处试读"
    check 旁书三处试读 "$mainbook" 0 '新书容黍合' '四归加不尽折圆对方分 9对9 差0 合' '分重试除合 初径合 再径合 从刊平方续算合 两差合' '若依寸试有差 重义待校'
    change_row 1 '二毫八絲四忽今求' '二毫八絲三忽今求'
    check 试读不尽失一忽 "$mainbook" 1 '初径有差' '两差有差' '四归加不尽折圆对方分 359997/40000对9 差-3/40000 有差'
)
check_lvlan() (
    mode=--吕览旁证
    check 吕览底稿 "$original" 1 '外二题適音，阁本句在古乐，篇题有差。外二39分 阁本39分' '音律二曰 相生11/11 三分口诀合 上下分列合'
    cmp "$work/回单" "$here/验例/吕览原刊回单.txt"
    change_row 2470 '《仲夏》《適音篇》' '《仲夏》《古樂篇》'
    check 暂合篇题 "$work/试本" 0 '篇题合' '相生11/11'
    cp "$work/试本" "$work/同篇"
    change_row 2470 '夷則生夾鍾' '夷則生太蔟'
    check 外引独换 "$work/试本" 1 '相生异句 外二夷則生太蔟 阁本夷則生夾鍾' '相生10/11'
    original="$here/../影本旁证/吕览原句.txt"
    chart_sample="$work/试本"
    change '其长三寸九分' '其长三寸八分'
    check 阁本独换长 "$work/同篇" 1 '篇题合。外二39分 阁本38分'
    change '太蔟生南吕' '太蔟生林钟'
    check 阁本独换律 "$work/同篇" 1 '相生异句 外二太蔟生南呂 阁本太蔟生林鍾' '相生10/11'
    change '益之一分以上生' '益之二分以上生'
    check 阁本独换益 "$work/同篇" 1 '相生11/11 三分口诀有差 上下分列合'
    change '林钟、夷则、南吕' '林钟、南吕、夷则'
    check 阁本独换次 "$work/同篇" 1 '三分口诀合 上下分列有差'
    change '适音四曰：' '适音四曰：断两节间'
    check 两段同有断节 "$work/同篇" 2 '适音亦见断两节间'
    change '姑洗生应钟' '姑洗生應鍾'
    check 应钟异体 "$work/同篇" 0 '相生11/11 三分口诀合 上下分列合'
)
check_wenli() (
    check 文利底稿 "$original" 1 '五生应钟 1664/81分 刊2311/125分 算减刊20809/10125分 全数有差' '弃20543 余17/81丝 舍20543' '逐步至丝 弃20542 舍20543' '候选351厘 为引长的9/10 回代弃18488 余8/9丝 舍18489' '分数互核合 五生有差 进退合'
    change_row 2470 '斷兩節間，其長三寸九分' '斷兩節間，其長四寸'
    check 起长改四寸 "$work/试本" 1 '折40分与39分' '为引长的351/400' '分数互核有差 五生有差 进退有差'
    change_row 2470 '若以三寸九分為黃鍾' '若以三寸八分為黃鍾'
    check 复起独改 "$work/试本" 1 '折39分与38分' '分数互核有差 五生有差 进退合'
    change_row 2470 '若以三寸九分為黃鍾' '若以三十九分為黃鍾'
    check 举例作三十九分 "$work/试本" 1 '复起三十九分 折39分与39分' '分数互核合'
    change_row 2470 '止長一寸八分四厘八毫八絲' '止長一寸八分四厘八毫七絲'
    check 刊少一丝 "$work/试本" 1 '刊18487丝' '弃余[351,351)有0个'
    change_row 2470 '止長一寸八分四厘八毫八絲' '止長一寸八分四厘八毫九絲'
    check 刊多一丝 "$work/试本" 1 '刊18489丝' '弃余[352,352)有0个 舍余[351,352)有1个'
    change_row 2470 '止長一寸八分四厘八毫八絲' '止長二寸○分五厘四毫三絲'
    check 刊换直算近值 "$work/试本" 1 '余17/81丝' '刊20543丝' '候选390厘 为引长的1 回代弃20543' '全数有差'
    change_row 2470 '止長一寸八分四厘八毫八絲' '止長二寸○五厘四毫二絲'
    check 刊换逐弃值 "$work/试本" 1 '刊20542丝' '逐步至丝 弃20542 舍20543'
    change_row 2470 '止長一寸八分四厘八毫八絲' '止長一寸八分四厘八毫'
    check 止毫缺丝 "$work/试本" 2 '应钟刊字末位非丝'
    change_row 2470 '無射生仲呂' '無射生姑洗'
    check 末次异律 "$work/试本" 1 '相生对序10/11' '五生应钟 1664/81分'
    change_row 2470 '蕤賓生大呂' '蕤賓生林鍾'
    check 六七连上 "$work/试本" 1 '第7生 蕤賓到林鍾 下乘2/3' '相生对序10/11'
    change_row 2470 '姑洗生應鍾' '姑洗生無射'
    check 应钟失位 "$work/试本" 2 '第五生非应钟'
    change_row 2470 '黃鍾、大呂、太蔟、夾鍾' '黃鍾、太蔟、大呂、夾鍾'
    check 上列换次 "$work/试本" 2 '上七次序'
    change_row 2470 '益之一分以上生' '益之二分以上生'
    check 益二 "$work/试本" 1 '第2生 林鍾到太蔟 上乘5/3' '相生对序11/11'
    change_row 2470 '去其一分以下生' '去其二分以下生'
    check 损二 "$work/试本" 1 '第1生 黃鍾到林鍾 下乘1/3 得13分' '相生对序11/11'
    change_row 2470 '去其一分以下生' '去其三分以下生'
    check 损尽 "$work/试本" 2 '损尽'
    change_row 2470 '故止進六分' '故止進五分'
    check 进首五分 "$work/试本" 1 '进5加5次9 得蕤宾89' '还38' '复句5/6 有差'
    change_row 2470 '陰降而退九分' '陰降而退八分'
    check 退九改八 "$work/试本" 1 '退6加5次8 还44' '复句5/6 有差'
    change_row 2470 '五陽辰皆以陽升' '四陽辰皆以陽升'
    check 阳减一辰 "$work/试本" 1 '进6加4次9 得蕤宾81' '复句5/6 有差'
    change_row 2470 '五陰辰皆以陰降' '六陰辰皆以陰降'
    check 阴增一辰 "$work/试本" 1 '退6加6次9 还30' '复句5/6 有差'
    change_row 2470 '陽之始進以六分' '陽之始進以七分'
    check 复进首改七 "$work/试本" 1 '还39' '复句5/6 有差'
    change_row 2470 '而後則五辰皆退' '而後則四辰皆退'
    check 复退次改四 "$work/试本" 1 '还39' '复句5/6 有差'
    change_row 2470 '五辰皆進九分' '五辰皆進八分'
    check 复进量改八 "$work/试本" 1 '复句5/6 有差'
    change_row 2470 '以次而至於九寸之蕤賓' '以次而至於八寸之蕤賓'
    check 蕤宾另载八寸 "$work/试本" 1 '得蕤宾90' '另载黄钟39蕤宾80，复句6/6 有差'
    change_row 36 '全數之內，斷去三寸九分' '全數之內，斷去三寸八分'
    check 内一断句改八 "$work/试本" 1 '断段折 38 分' '内一断去38分。分数互核有差'
    change_row 36 '餘為八寸一分' '餘為八寸二分'
    check 内一所余改二 "$work/试本" 1 '余段折 82 分' '分数互核有差'
    sourcebook=$original
    change_row 2470 '故止進六分' '故止進五分'
    cp "$work/试本" "$work/进五"
    original="$work/进五"
    change_row 2470 '故止退六分' '故止退五分'
    check 两端同改仍回原处 "$work/试本" 1 '得蕤宾89' '还39' '复句4/6 有差'
    original="$sourcebook"
    change_row 2470 '斷兩節間，其長三寸九分' '斷兩節間，其長二尺四寸三分'
    cp "$work/试本" "$work/起整"
    original="$work/起整"
    change_row 2470 '止長一寸八分四厘八毫八絲' '止長一尺二寸八分○厘○毫○絲'
    check 人造五生整合 "$work/试本" 1 '五生应钟 128分 刊128分 算减刊0分 全数合' '分数互核有差 五生合 进退有差'
)
check_liangchi() (
    check 两尺底稿 "$original" 0 '外一两表 足分12/12 单位12/12 整厘3/12 强弱12/12 半厘内12/12 弃余9/12 舍余12/12' '两尺 制度合 蔡李合 京房三载合' '余54015/59049 舍余666 李照666厘弱'
    change_row 2430 '止用九寸' '止用八寸'
    check 尺背少留 "$work/试本" 1 '留8寸' '改刻合0' '两尺 制度有差'
    change_row 2430 '背麵除去一寸' '背麵除去二寸'
    check 去二仍九 "$work/试本" 1 '背面去2寸' '改刻合0'
    change_row 2430 '荀勖律尺，每寸十分' '荀勖律尺，每寸九分'
    check 歆进误九 "$work/试本" 1 '歆面81分' '两尺 制度有差'
    change_row 2430 '元定律尺，每寸九分' '元定律尺，每寸十分'
    check 蔡进误十 "$work/试本" 1 '改刻合0'
    change_row 2430 '每分九厘' '每分八厘'
    check 蔡尺厘法 "$work/试本" 1 '每分8厘，改刻合0'
    change_row 2430 '以十為法是也' '以九為法是也'
    check 内径错进 "$work/试本" 1 '外一刊9进' '两尺 制度有差'
    change_row 2430 '徑三分四厘六毫' '徑三分四厘七毫'
    check 胡蔡径改 "$work/试本" 1 '胡蔡347毫' '内五夹注300、346毫' '两尺 制度有差'
    change_row 1540 '或經三分四厘六毫' '或經三分四厘五毫'
    check 卷五夹径 "$work/试本" 2 '内五夹注300、345毫' '横黍句首应见'
    change_row 2452 '九寸乃八十一分也' '九寸乃八十分也'
    check 古九寸漏一分 "$work/试本" 1 '得81分，载80分，合0'
    change_row 2452 '九寸乃九十分也' '九寸乃八十九分也'
    check 李九寸漏一分 "$work/试本" 1 '得90分，载89分，合0'
    change_row 2420 '南呂長五寸三分' '南呂長五寸九分'
    check 寸下满九 "$work/试本" 2 '蔡表寸下满九' '缺读'
    change_row 2424 '四絲六忽' '四絲五忽'
    check 微变足数 "$work/试本" 1 '仲呂 蔡六寸五分八厘三毫四絲五忽 足分0' '足分11/12' '舍余12/12'
    change_row 2420 '姑洗長七寸一分' '姑洗長七寸一分○厘'
    check 姑洗等值补圈 "$work/试本" 0 '姑洗 蔡七寸一分○厘 足分1' '舍余12/12'
    change_row 2420 '六分六厘' '六分六釐'
    check 釐同厘 "$work/试本" 0 '應鍾 蔡四寸六分六釐 足分1' '足分12/12'
    change_row 2424 '四絲六忽' '四線六忽'
    check 线非丝 "$work/试本" 1 '足分12/12 单位11/12' '舍余12/12'
    change_row 2450 '小分六弱' '小分六強'
    check 李照弱反强 "$work/试本" 1 '强弱11/12 半厘内12/12' '对外一11/12' '京房三载有差'
    change_row 2446 '小分一微強' '小分一強'
    check 李照去微 "$work/试本" 1 '强弱12/12' '对外一11/12' '两尺 制度合 蔡李合 京房三载有差'
    change_row 2450 '小分六弱' '小分五強'
    check 李照退一厘 "$work/试本" 1 '仲呂 蔡六寸五分八厘三毫四絲六忽 足分1' '舍余666 李照665厘強' '半厘内11/12' '舍余11/12'
    change_row 1540 '小分三強' '小分三弱'
    check 卷五独反 "$work/试本" 1 '对内五11/12、对外一12/12' '两尺 制度合 蔡李合 京房三载有差'
    change_row 2424 '亥：仲呂' '戌：仲呂'
    check 十二辰失次 "$work/试本" 2 '缺读'
)
check_taichang() (
    check 太常底稿 "$original" 1 '曲3 暂去影注第11条 35右2第2字彼 中徵低宮 余序同' '曲3 单缺候选1' '太常四曲 谱数4/4 影句36 歌字直同142/144 三圈144/144 高低注底47影48 注序3/4 首词对外三1' '38页图2/2' '正12清4 用7 两均五调5/5' '33右2第4字 底跡 影录迹' '34右2第4字 底敄 影录斁'
    change_row 2476 '至於姑仲' '至於姑蕤'
    check 半律末界 "$work/试本" 1 '中声顺逆0 清黃大太夾 界外姑蕤' '38页图1/2'
    change_row 2476 '倍律應無南夷' '倍律應南無夷'
    check 倍律首四 "$work/试本" 1 '中声顺逆0' '38页图0/2'
    change_row 2476 '黃大太夾姑仲' '大黃太夾姑仲'
    check 正律互倒 "$work/试本" 1 '中声顺逆0'
    change_row 2478 '世德惟崇' '世德維崇'
    check 起前歌字 "$work/试本" 1 '31右1第3字 底維 影录惟' '首词对外三0'
    change_row 2480 '起調清聲之宮，聲高於羽' '起調清聲之宮，聲低於羽'
    check 首曲高低颠倒 "$work/试本" 1 '第1注 清宮低羽 高低有差' '高低7/8 注序合0'
    change_row 2480 '黃鍾起調' '林鍾起調'
    check 起调改律 "$work/试本" 1 '起毕合0 载12句'
    change_row 2488 '太蔟畢曲' '林鍾畢曲'
    check 毕曲改律 "$work/试本" 1 '起毕合0 载8句'
    change_row 2482 '右樂譜十二句' '右樂譜十一句'
    check 首曲句数 "$work/试本" 1 '载11句48字 实48字'
    change_row 2482 '中聲之商者二字，用中聲之角者九字' '中聲之商者三字，用中聲之角者八字'
    check 商角移数总数不动 "$work/试本" 1 '曲2 中商 影2载3' '曲2 中角 影9载8' '对小结5/7' '实32字 各声共32字'
    change_row 2482 '濁聲之羽者三字' '清聲之羽者三字'
    check 濁羽换区 "$work/试本" 1 '曲1 清羽 影0载3' '夹注未超0'
    change_row 2482 '中聲之商者二字' '中聲之角者二字'
    check 小结重复 "$work/试本" 2 '小结声区重出'
    change_row 2484 '中聲之羽，聲低於宮金罍' '中聲之羽，聲低宮金罍'
    check 夹注失字 "$work/试本" 2 '缺读'
    change_row 2486 '中聲之宮，，聲高於羽' '中聲之宮，聲高於羽'
    check 重逗单读 "$work/试本" 1 '高低18/18 注序合1 重逗0'
    change_row 2484 '中聲之徵，聲低於宮中聲之羽，聲低於宮' '中聲之羽，聲低於宮中聲之徵，聲低於宮'
    check 夹注缺一再换序 "$work/试本" 1 '暂去影注第9条 35右1第4字止 中徵低宮 余序同' '曲3 单缺候选1'
    change_row 2490 '共計三十二字' '共計三十一字'
    check 末曲计数 "$work/试本" 1 '载8句31字 实32字'
    change_row 2492 '太蔟為商' '大呂為商'
    check 黄均商位 "$work/试本" 2 '黃鍾均商 推太 载大' '瑟谱缺读「大」'
    change_row 2494 '太蔟為羽' '大呂為羽'
    check 仲均羽位 "$work/试本" 1 '仲呂均羽 推太 载大' '两均五调4/5'
    change_row 2496 '高六即是黃鍾半律' '高六即是黃鍾正律'
    check 高六失半 "$work/试本" 1 '对律黃太姑仲林南黃南 符0'
    change_row 2504 '十二正律而為十六' '十二正律而為十五'
    check 设数错一 "$work/试本" 1 '设15 正12清4' '对律黃太姑仲林南黃南 符0'
    change_row 2504 '林鍾徵、仲呂宮' '林鍾角、仲呂宮'
    check 祭调换声 "$work/试本" 1 '两均五调4/5'
    change_row 2504 '黃鍾清之六' '黃鍾之六'
    check 清声漏记 "$work/试本" 2 '缺读'
    change_row 2504 '仲呂之上' '仲呂之尺'
    check 七字失次 "$work/试本" 2 '太常七字次序'
    change_row 2506 '大尺為林鍾倍律' '大尺為南呂倍律'
    check 下行换倍律 "$work/试本" 1 '大尺南倍-3 符2/3'
    change_row 2506 '小五為太蔟半律' '小五為太蔟正律'
    check 上行失半 "$work/试本" 1 '小五太正2 符8/9'
    change_row 2506 '以合字為黃鍾正律' '以合字為大呂正律'
    check 合字另起 "$work/试本" 1 '合字大呂正1' '对律黃太姑仲林南黃南 符0'
    change_row 2506 '小尺之上有小工' '大尺之上有小工'
    check 笙字断接 "$work/试本" 2 '小尺之上有'
    change_row 2554 '親廟在東' '親廟在西'
    check 首词外三异字 "$work/试本" 1 '首词对外三0'
    change_row 2484 '中聲之徵，聲低於宮中聲之羽' '中聲之徵，聲低於商中聲之羽'
    check 单缺不能解释 "$work/试本" 1 '曲3 单缺候选0'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 1 '30左1' '30右1'
    check 影页串组 "$mainbook" 2 '影句页栏失序'
    change_row 1 '慶源發祥' '慶源發詳'
    check 影词异字 "$mainbook" 1 '30左1第4字 底祥 影录詳' '歌字直同141/144'
    change_row 1 '合四一尺' '合四一工'
    check 影谱换字 "$mainbook" 1 '30左1第4字祥 谱工应南 律林' '三圈143/144'
    change_row 1 '黃太姑林' '黃姑太林'
    check 影律互换 "$mainbook" 1 '三圈142/144'
    change_row 1 '宮商角徵' '宮商商徵'
    check 影声换角 "$mainbook" 1 '曲1 中商 影9载8' '曲1 中角 影7载8'
    change_row 1 '起 ○' '○ ○'
    check 影起失栏 "$mainbook" 1 '起毕合0 载12句'
    change_row 4 '尺四工低合' '尺四工合'
    check 低工失低 "$mainbook" 1 '中羽6 濁羽2' '三圈143/144'
    change_row 4 '尺四工低合' '尺四低合'
    check 影低孤字 "$mainbook" 2 '低字缺工'
    change_row 2 '清宮高羽' '清宮低羽'
    check 清宫注反 "$mainbook" 1 '夹注底8影8 注序合0' '三圈143/144'
    change_row 25 '中徵低宮' '○'
    check 暂去彼注 "$mainbook" 1 '夹注底17影17 注序合1' '高低注底47影47 注序4/4'
    change_row 25 '酌彼金罍' '酌彼金罍酒'
    check 多列一字 "$mainbook" 2 '影句过四'
    change_row 38 '●●夾' '●姑夾'
    check 左图开一黑圈 "$mainbook" 1 '38页图1/2'
    change_row 37 '應無南夷林蕤仲' '無應南夷林蕤仲'
    check 右图互换 "$mainbook" 1 '38页图1/2'
    chart_sample=$sample
    original=$mainbook
    change_row 2482 '神運無跡' '神運無迹'
    cp "$work/试本" "$work/对字一"
    original="$work/对字一"
    change_row 2482 '孝思無敄' '孝思無斁'
    cp "$work/试本" "$work/对字二"
    original="$work/对字二"
    check 仅对两歌字 "$original" 1 '歌字直同144/144' '高低注底47影48 注序3/4'
    change_row 2484 '金罍惟清' '中聲之徵，聲低於宮金罍惟清'
    check 再补彼注 "$work/试本" 0 '曲3 夹注底18影18 注序合1' '谱数4/4 影句36 歌字直同144/144 三圈144/144 高低注底48影48 注序4/4 首词对外三1'
    cp "$work/试本" "$work/全同"
    original="$work/全同"
    change_row 2482 '中聲之商者二字，用中聲之角者九字' '中聲之商者三字，用中聲之角者八字'
    check 全同后等量移数 "$work/试本" 1 '曲2 中商 影2载3' '曲2 中角 影9载8' '谱数3/4' '注序4/4'
)
check_wuyin() (
    check 五音谱底稿 "$original" 1 '李谱题次与律12/12 异宫12 歌字60' '李谱底影题12/12 歌词全同1 影律声60/60 连续隔八59/59' '冷氏载4乐新3谱 逆推3/3 同词4/4 对外二4/4 调律4/4' '五音谱类 底推300/300 影推300/300 底影300/300' '栏徵 底题微 影题徵' '五调题字4/5 起毕韵脚相生 底5/5 影5/5 底注末右括4'
    change_row 2612 '係微調者' '係徵調者'
    cp "$work/试本" "$work/对题"
    original="$work/对题"
    check 仅对徵题 "$original" 0 '栏徵 底题徵 影题徵' '五调题字5/5 起毕韵脚相生 底5/5 影5/5'
    change_row 2522 '第一章第二句' '第二章第二句'
    check 改章题 "$work/试本" 1 '载2章2句應' '李谱底影题11/12'
    change_row 2524 '第三章第三句' '第三章第二句'
    check 换句题 "$work/试本" 1 '李谱应3章3句太 载3章2句太'
    change_row 2522 '第四句南呂為宮' '第四句林鍾為宮'
    check 重复一宫 "$work/试本" 1 '题次与律11/12 异宫11' '影律声60/60 连续隔八59/59'
    change_row 2522 '中興禮與樂' '中興與樂'
    check 李谱跨页脱字 "$work/试本" 1 '歌字59' '歌词全同0'
    change_row 2526 '每篇各為一宮' '每篇各為二宮'
    check 朱按移作两宫 "$work/试本" 1 '朱按每篇2宫非每句1宫'
    change_row 2526 '非每句各為' '每句各為'
    check 朱按少否 "$work/试本" 2 '缺读'
    change_row 2552 '自是四樂' '自是五樂'
    check 改引文乐数 "$work/试本" 1 '冷氏载5乐新3谱'
    change_row 2552 '推衍三譜' '推衍二譜'
    check 改推衍数 "$work/试本" 1 '冷氏载4乐新2谱'
    change_row 2552 '則南呂為宮' '則林鍾為宮'
    check 角逆求宫异 "$work/试本" 1 '引大呂角 逆求南 载大呂角宫林鍾 符0' '逆推2/3'
    change_row 2552 '大呂為角，太蔟為徵' '太蔟為角，太蔟為徵'
    check 降神引律异 "$work/试本" 1 '逆推2/3' '调律3/4'
    change_row 2558 '皇靈顯融' '皇靈顯容'
    check 第二词同长换字 "$work/试本" 1 '同词3/4 对外二3/4 调律4/4'
    change_row 2478 '慶源發祥' '慶原發祥'
    check 外二独异 "$work/试本" 1 '同词4/4 对外二0/4 调律4/4'
    change_row 2560 '角調曲也' '商調曲也'
    check 调名独异 "$work/试本" 1 '调律3/4'
    change_row 2564 '林鍾之宮' '黃鍾之宮'
    check 新宫独异 "$work/试本" 1 '逆推3/3' '调律3/4'
    change_row 2568 '故以應鍾' '故以林鍾'
    check 起毕独异 "$work/试本" 1 '曲4 48字 太蔟宫羽调 林鍾起毕 调律合0'
    change_row 2570 '合四一合合四合尺' '合四尺合合四合尺'
    check 首栏错候选 "$work/试本" 1 '54左01 宮栏 底合四尺合 影合四一合 推合四一合' '底推299/300 影推300/300 底影299/300'
    change_row 2570 '合四一四合四合工' '合四合四合四合工'
    check 同尾时重首 "$work/试本" 1 '54左01 商栏 底合四合四 影合四一四 推合四一四'
    change_row 2610 '工尺工一係宮' '工尺工尺係宮'
    check 末格尾错 "$work/试本" 1 '56左12 角栏' '角栏一尾 底推59/60'
    change_row 2570 '合四一合合四合尺' '合四一合四合尺'
    check 刊表少字 "$work/试本" 2 '刊谱非一千二百字'
    change_row 2570 '商調韻腳羽調韻腳' '羽調韻腳商調韻腳'
    check 换列次 "$work/试本" 2 '缺读'
    change_row 2612 '起調畢曲皆商' '起調畢曲皆徵'
    check 底端异 "$work/试本" 1 '五调题字5/5 起毕韵脚相生 底4/5 影5/5'
    change_row 2612 '或羽或商或角' '或羽或商'
    check 底韵失邻 "$work/试本" 1 '羽角相生 底律0 影律1'
    change_row 2612 '或徵或宮或商' '或徵或商或商'
    check 底韵重邻 "$work/试本" 1 '徵商相生 底律0 影律1'
    change_row 2614 '角羽相生' '羽角相生'
    check 末调相生反置 "$work/试本" 1 '角羽相生 底律0 影律1'
    change_row 2614 '角羽相生）' '角羽相生'
    check 注末去一括 "$work/试本" 0 '底5/5 影5/5 底注末右括3'
    change_row 2614 '角羽相生）' '角羽相生甲'
    check 注末异尾 "$work/试本" 2 '相生注异尾'
    change_row 2504 '林鍾之尺' '林鍾之六'
    check 外二七字改名 "$work/试本" 2 '太常七字次序'
    change_row 2504 '太蔟羽之五調' '太蔟角之五調'
    check 外二五调异 "$work/试本" 1 '两均五调4/5' '底推300/300'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 2 '46右06' '46右05'
    check 句首串栏 "$mainbook" 2 '李谱页栏'
    change_row 2 '應鍾' '無射'
    check 影独改题宫 "$mainbook" 1 '底影题11/12' '影律声55/60 连续隔八59/59'
    change_row 7 '勉勉帝王學' '勉勉帝王樂'
    check 影独改歌词 "$mainbook" 1 '歌词全同0 影律声60/60'
    change_row 2 '應蕤大夷夾' '無蕤大夷夾'
    check 句界律名异 "$mainbook" 1 '第6音無 隔八断' '第7音蕤 隔八断' '影律声59/60 连续隔八57/59'
    change_row 12 '大夷夾無仲' '大夷夾無林'
    check 末字换律 "$mainbook" 1 '第60音林 隔八断' '影律声59/60 连续隔八58/59'
    change_row 3 '宮徵商羽角' '宮徵羽商角'
    check 律同声异 "$mainbook" 1 '影律声58/60 连续隔八59/59'
    change_row 3 '中興禮與樂' '中興與樂'
    check 影五言缺字 "$mainbook" 2 '李谱影词五言'
    change_row 26 '55右01' '54右01'
    check 影谱移页 "$mainbook" 2 '影页次序'
    change_row 14 '合四一合' '合四尺合'
    check 影首栏错候选 "$mainbook" 1 '54左01 宮栏 底合四一合 影合四尺合 推合四一合' '底推300/300 影推299/300 底影299/300'
    change_row 73 '工尺工一' '工尺工合'
    check 影末栏换尾 "$mainbook" 1 '56左12 角栏' '角栏一尾 底推60/60 影推59/60 底影59/60'
    change_row 14 '合四合尺' '合四尺'
    check 影栏少字 "$mainbook" 2 '四字谱宽'
    change_row 75 '係徵調者' '係微調者'
    check 影徵同微 "$mainbook" 1 '底题徵 影题微' '五调题字4/5'
    change_row 74 '或宮或徵' '或宮或徵或商'
    check 影韵添邻 "$mainbook" 1 '宮徵相生 底律1 影律0' '底5/5 影4/5'
    change_row 78 '角羽相生' '角商相生'
    check 影末调转邻 "$mainbook" 1 '角羽相生 底律1 影律0'
    original=$mainbook
    change_row 2570 '合四一合合四合尺' '合四尺合合四合尺'
    cp "$work/试本" "$work/底同错"
    original=$sample
    change_row 14 '合四一合' '合四尺合'
    check 两载同错 "$work/底同错" 1 '54左01 宮栏 底合四尺合 影合四尺合 推合四一合' '底推299/300 影推299/300 底影300/300'
)
check_yuzhi() (
    check 御制底稿 "$original" 1 '御制七章 275字 言7/7 整句7/7 起7/7 毕7/7 兮位7/7' '影题同6/7 影圈275 首尾7/7 歌字同266 待认1' '底54字 9言 商6余0 兮6 首位5 齐1' '三聖按语列仲黃太 今仲黃太 元姑太南' '王 载4字 今仲林太南异4 元蕤大蕤夷异3 今对按1' '释奠 题对按底8/10影9/10 两载题9/10按10/10注8/10 今元同圈2异38 今谱对按3/3' '总题 底嘗宗肅皇帝御製樂章譜 影世宗肅皇帝御製樂章譜 按世宗肅皇帝御製樂章譜'
    change_row 2616 '五言、六言' '六言、五言'
    check 四至九次序 "$work/试本" 2 '前言四至九'
    change_row 2618 '嘗宗' '世宗'
    check 总题照影 "$work/试本" 1 '总题 底世宗肅皇帝御製樂章譜 影世宗肅皇帝御製樂章譜'
    change_row 2638 '世宗肅皇帝御製' '嘗宗肅皇帝御製'
    check 后引独改 "$work/试本" 1 '按嘗宗肅皇帝御製'
    change_row 2620 '降福穰穰' '降福穰'
    check 第一章末脱字 "$work/试本" 1 '底31字 4言 商7余3' '御制七章 274字 言7/7 整句6/7'
    change_row 2636 '享壽無疆' '享壽無疆疆'
    check 末章续行多字 "$work/试本" 1 '底55字 9言 商6余1' '276字 言7/7 整句6/7'
    change_row 2634 '九言龍輿' '六言龍輿'
    check 九言改六仍除尽 "$work/试本" 1 '底54字 6言 商9余0' '言6/7 整句7/7'
    change_row 2620 '黃鍾之徵' '仲呂之徵'
    check 首调换宫 "$work/试本" 1 '推黃 起合0 毕合0' '起6/7 毕6/7' '首尾6/7'
    change_row 2622 '用太蔟起調' '用林鍾起調'
    check 只换起 "$work/试本" 1 '起6/7 毕7/7' '首尾7/7'
    change_row 2624 '黃鍾畢曲' '林鍾畢曲'
    check 只换毕 "$work/试本" 1 '起7/7 毕6/7'
    change_row 2628 '仲呂之羽' '黃鍾之宮'
    check 两送神各自取调 "$work/试本" 1 '敷祥之曲 黃鍾宮 太蔟 太蔟 7 推黃 起合0 毕合0' '敷祥之曲 黃鍾宮 黃鍾 黃鍾 9 推黃 起合1 毕合1'
    change_row 2626 '瞻龍禦兮' '瞻龍兮禦'
    check 移兮数不变 "$work/试本" 1 '商6余0 兮6 首位3 齐0' '兮位6/7'
    change_row 2630 '騰九光' '騰九霄'
    check 歌字换韵兮位不变 "$work/试本" 1 '商7余0 兮7 首位4 齐1' '歌字同265 待认1'
    change_row 2632 '肆陳耀七襄兮' '肆兮耀七襄陳'
    check 两兮落一句 "$work/试本" 1 '兮4 首位4 齐0'
    change_row 2628 '七言' '十言'
    check 七言改十 "$work/试本" 2 '多于九言'
    change_row 2640 '度越剛聖' '度越前聖'
    check 题异归前 "$work/试本" 1 '题对按底9/10影9/10 两载题10/10'
    change_row 2642 '頒行諧' '頒行譜'
    check 改单注 "$work/试本" 1 '注9/10'
    change_row 2646 '此三聖字' '此四聖字'
    check 圣字计数 "$work/试本" 1 '聖 载4字' '今谱对按2/3'
    change_row 2646 '或為仲呂，或為黃鍾' '或為黃鍾，或為仲呂'
    check 圣字律序 "$work/试本" 1 '三聖按语列黃仲太 今仲黃太' '今谱对按2/3'
    change_row 2646 '此三神字' '此二神字'
    check 神字不足 "$work/试本" 1 '神 载2字' '今谱对按2/3'
    change_row 2644 '大哉聖王' '大王聖王'
    check 王字重位 "$work/试本" 2 '同句重位'
    change_row 2646 '惟持王化' '惟王持化'
    check 王字错位 "$work/试本" 2 '重字与按语错位'
    change_row 2646 '字律皆異焉' '字律皆同焉'
    check 王字注论变 "$work/试本" 2 '字律皆異焉'
    change_row 2640 '度越剛聖' '度越聖'
    check 少一题字 "$work/试本" 2 '释奠四言'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 2 '57右' '57左'
    check 影图移半页 "$mainbook" 2 '乐章页号'
    change_row 29 '沖玄' '衝玄'
    check 影题同冲 "$mainbook" 1 '影题同7/7'
    change_row 3 '林南姑黃' '黃南姑黃'
    check 影首换黄 "$mainbook" 1 '起黃毕林 对推0' '首尾6/7'
    change_row 21 '黃太姑南林' '潢太姑南林'
    check 首换高黄 "$mainbook" 1 '起潢毕黃 对推0' '首尾6/7'
    change_row 55 '姑黃太黃' '姑黃太太'
    check 末圈异 "$mainbook" 1 '起黃毕太 对推0' '首尾6/7'
    change_row 4 '潢林南林' '潢南林'
    check 影中律漏一 "$mainbook" 2 '谱栏不足'
    change_row 10 '姑林潢林' '姑林皇林'
    check 夹非律字 "$mainbook" 2 '缺读'
    change_row 56 '太南林仲 元朝頒行譜 黃南林姑' '黃南林姑 元朝頒行譜 太南林仲'
    check 影新旧易位 "$mainbook" 1 '三聖按语列仲黃太 今姑黃太 元仲太南' '今谱对按2/3'
    change_row 60 '林仲太黃' '黃仲太黃'
    check 今神律重复 "$mainbook" 1 '今黃黃仲异2' '今谱对按2/3'
    change_row 64 '南應姑蕤' '南應姑林'
    check 元王异四 "$mainbook" 1 '元蕤大林夷异4 今对按1' '今谱对按3/3'
    change_row 65 '仲南林仲' '仲太林仲'
    check 今王改末位 "$mainbook" 1 '今仲林太太异3' '今谱对按2/3'
    change_row 56 '黃南林姑' '太南林姑'
    check 非重字同圈 "$mainbook" 1 '今元同圈3异37' '今谱对按3/3'
    change_row 59 '59左04' '59左03'
    check 影题脱序 "$mainbook" 2 '释奠页序'
    change_row 66 '惟持王化' '維持王化'
    check 影按改维 "$mainbook" 1 '题对按底8/10影10/10 两载题9/10按9/10'
    change_row 66 '於昭聖容' '於聖昭容'
    check 影按错位 "$mainbook" 2 '重字与影按错位'
    # 仅用临时副本造一组字面全同对照，不能据此订正任一来源。
    original=$mainbook
    change_row 2618 '嘗宗' '世宗'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2622 '原垂洪眷鋆我' '願垂洪眷鑒我'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2624 '治辰' '涓辰'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2626 '衝玄' '沖玄'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2626 '瞻龍禦' '瞻龍御'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2630 '卷八方' '睠八方'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2630 '錫筒' '錫簡'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2634 '譎宮' '瑤宮'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2636 '金藤' '金籙'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2640 '度越剛聖' '度越前聖'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2642 '頒行諧' '頒行譜'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2644 '頌行譜' '頒行譜'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    change_row 2646 '惟持王化' '維持王化'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    original=$sample
    change_row 4 '□獻真香' '葵獻真香'
    cp "$work/试本" "$work/齐影"
    original="$work/齐影"
    change_row 66 '惟持王化' '維持王化'
    cp "$work/试本" "$work/齐影"
    check 试本字面全同 "$work/齐正文" 0 '歌字同275 待认0' '题对按底10/10影10/10' '含字面 七章1 释奠1'
    change_row 64 '太仲黃太' '太仲黃林'
    check 全同后今王重音 "$work/齐正文" 1 '今仲林林南异3' '含字面 七章1 释奠0'
    chart_sample="$work/齐影"
    original="$work/齐正文"
    change_row 2636 '享壽無疆' '享壽無'
    check 全同后末句少字 "$work/试本" 1 '底53字 9言 商5余8' '含字面 七章0 释奠1'
)
check_hengdi() (
    check 横笛底稿 "$original" 0 '第八册061至064对录10/10' '闭1加渐开6得7' '推84刊84' '载黃 七始黃林太南姑應蕤 五终大夷夾無仲' '载大 七始大夷夾無仲黃林 五终太南姑應蕤' '书列两均22/22步' '书谓惟黃鍾，逐均全合「黃」' '开6 指法合1 声變徵 低勾蕤賓正6 推6 笙位6 高未列，留空' '民间笛低吹7/7，谱字对笙7/7，高吹同孔升十二律位6/6' '端点2/2' '一百有八读108' '外四刊64 推64余0/81' '徵羽加倍其余如本5/5'
    change_row 2658 '合八十四調' '合八十五調'
    check 调总数差一 "$work/试本" 1 '推84刊85' '影异【061左】'
    change_row 2658 '以為十二律' '以為十一律'
    check 律数少一 "$work/试本" 1 '11律每律7调，推77刊84'
    change_row 2658 '音立一調' '音立二調'
    check 每音双调 "$work/试本" 1 '每律14调，推168刊84'
    change_row 2660 '皆閉為一音' '皆閉為二音'
    check 闭孔两声 "$work/试本" 1 '闭2加渐开6得8，刊7'
    change_row 2660 '從尾漸開為六音' '從尾漸開為五音'
    check 开孔少声 "$work/试本" 1 '闭1加渐开5得6，刊7'
    change_row 2660 '必六指' '必五指'
    check 指孔不等 "$work/试本" 1 '6孔5指'
    change_row 2662 '蕤賓為夏' '仲呂為夏'
    check 四时换律 "$work/试本" 1 '逐均全合「仲」'
    change_row 2662 '姑洗為春，蕤賓為夏' '蕤賓為春，姑洗為夏'
    check 春夏互倒 "$work/试本" 1 '三始四时黃林太蕤姑南應' '逐均全合「黃」'
    change_row 2662 '太蔟為人始' '林鍾為人始'
    check 人始重复 "$work/试本" 1 '逐均全合「」'
    change_row 2666 '惟黃鍾一調' '惟大呂一調'
    check 朱按误指他均 "$work/试本" 1 '书谓惟大呂，逐均全合「黃」'
    change_row 2666 '則黃生林' '則黃生南'
    check 首步误终 "$work/试本" 1 '黃鍾第1步 刊黃生南 推黃生林' '书列两均21/22步'
    change_row 2666 '七始也。蕤生大' '七始也。應生大'
    check 黄均七始交界 "$work/试本" 1 '黃鍾第7步 刊應生大 推蕤生大'
    change_row 2666 '仲生黃，黃生林' '仲生黃，林生林'
    check 大均生者脱节 "$work/试本" 1 '大呂第6步 刊林生林 推黃生林'
    change_row 2666 '應生蕤，此所謂五終' '應生仲，此所謂五終'
    check 大均末生差 "$work/试本" 1 '大呂第11步 刊應生仲 推應生蕤'
    change_row 2668 '無仲呂，有蕤賓' '無蕤賓，有仲呂'
    check 黄均去用倒 "$work/试本" 1 '黄均去蕤賓用仲呂'
    change_row 1694 '蕤賓為變徵' '仲呂為變徵'
    check 内七变徵差 "$work/试本" 2 '瑟谱缺读「蕤」'
    change_row 2668 '放開一孔低吹' '放開二孔低吹'
    check 首孔错指 "$work/试本" 1 '开1 指法合0' '民间笛低吹6/7'
    change_row 2668 '低吹為工' '低吹為尺'
    check 低谱错字 "$work/试本" 1 '谱字对笙6/7' '低尺南呂倍-3'
    change_row 2668 '林鍾倍律聲也' '林鍾正律聲也'
    check 低声错层 "$work/试本" 1 '低尺林鍾正7 推-5 笙位7 高林鍾正7 差0' '高吹同孔升十二律位5/6'
    change_row 2668 '即應鍾倍律聲' '即無射倍律聲'
    check 低吹变宫错律 "$work/试本" 1 '低凡無射倍-2 推-1' '民间笛低吹6/7'
    change_row 2668 '低吹為勾' '低吹為上'
    check 误全开笛字 "$work/试本" 1 '低上蕤賓正6' '谱字对笙6/7'
    change_row 2668 '南呂、應鍾正律' '南呂、無射正律'
    check 高吹换一律 "$work/试本" 1 '高無射正10 差11' '高吹同孔升十二律位5/6'
    change_row 2668 '姑洗半律之聲' '姑洗正律之聲'
    check 高吹三律同错层 "$work/试本" 1 '高吹同孔升十二律位3/6'
    change_row 2668 '姑洗半律之聲' '姑洗、蕤賓半律之聲'
    check 高吹擅增一律 "$work/试本" 2 '高吹三名'
    change_row 2668 '及黃鍾、太蔟、姑洗半律' '及黃鍾、太蔟半律'
    check 高吹少一律 "$work/试本" 2 '谱栏不足'
    change_row 2668 '今太常笛六孔全閉為合' '今太常笛六孔全閉為尺'
    check 太常拿民间闭字 "$work/试本" 1 '全闭「尺」黃鍾正0' '端点1/2'
    change_row 2668 '擬應鍾之正律' '擬無射之正律'
    check 太常全开错律 "$work/试本" 1 '全开「凡」無射正10 端点1/2'
    change_row 3043 '第八弦及第二十弦' '第八弦及第二十一弦'
    check 外八弦位不协 "$work/试本" 1 '次吹两弦6/7' '谱字对笙7/7'
    change_row 3043 '第二十弦，為林鍾' '第二十弦，為夷則'
    check 外八笙律差 "$work/试本" 1 '次吹两弦6/7' '谱字对笙6/7'
    change_row 2668 '徵數一百八' '徵數一百八十'
    check 误读一百八十 "$work/试本" 1 '外四刊180 推108余0/3' '徵羽加倍其余如本4/5'
    change_row 2668 '徵數一百八' '徵數五十四'
    check 误取半徵 "$work/试本" 1 '音数依次递减且声序相合0' '外四刊54 推108余0/3'
    change_row 2668 '宮數八十一' '宮數八十二'
    check 宫差一不弃余 "$work/试本" 1 '外四刊108 推109余1/3' '外四刊72 推72余8/9' '外四刊96 推97余5/27' '外四刊64 推64余64/81' '外四起宫及四生1/5'
    change_row 2668 '徵數一百八，羽數九十六' '羽數九十六，徵數一百八'
    check 五声倒列 "$work/试本" 1 '管仲刊序羽徵宮商角' '外四起宫及四生5/5'
    change_row 2668 '角數六十四' '羽數六十四'
    check 羽角重列 "$work/试本" 2 '五声重字'
    change_row 2668 '角數六十四' '角數六圓四'
    check 管仲坏数 "$work/试本" 2 '瑟谱缺读「六圓四」'
    change_row 1640 '徵數一百有八' '徵數一百有九'
    check 内六百有误读 "$work/试本" 1 '一百有九读109' '互证3/4'
    change_row 1640 '其五十四即一百八' '其五十三即一百八'
    check 内六折半误 "$work/试本" 1 '折半回53，互证3/4'
    change_row 1204 '三分宮去一生徵' '三分宮益一生徵'
    check 内四去作益 "$work/试本" 1 '内四三分1/5' '外四起宫及四生1/5'
    change_row 1204 '商數七十二' '商數七十三'
    check 内四商数差 "$work/试本" 1 '内四三分4/5' '外四起宫及四生5/5' '徵羽加倍其余如本4/5'
    change_row 1204 '三分羽益一生角' '三分徵益一生角'
    check 内四相生串声 "$work/试本" 2 '相生起声'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 1 '八十四調' '八十三調'
    check 影调差 "$mainbook" 1 '影异【061左】' '推84刊84'
    change_row 2 '六指' '五指'
    check 影孔差 "$mainbook" 1 '影异【062右】' '6孔6指'
    change_row 3 '為春' '為夏'
    check 影季差 "$mainbook" 1 '影异【062右左】'
    change_row 4 '惟黃鍾' '惟大呂'
    check 影按差 "$mainbook" 1 '影异【062左】'
    change_row 5 '則黃生林' '則黃生太'
    check 影生差 "$mainbook" 1 '影异【063右】' '22/22步'
    change_row 6 '為尺' '為合'
    check 影低差 "$mainbook" 1 '影异【063左】' '低吹7/7'
    change_row 7 '姑洗半律' '姑洗蕤賓半律'
    check 影高添律 "$mainbook" 1 '影异【063左高】' '高未列，留空'
    change_row 8 '徵數一百八' '徵數一百八十'
    check 影徵添十 "$mainbook" 1 '影异【064右】' '外四刊108'
    change_row 9 '為合' '為凡'
    check 影常差 "$mainbook" 1 '影异【064右笛】' '端点2/2'
    change_row 10 '有蕤賓' '有林鍾'
    check 影均差 "$mainbook" 1 '影异【064右均】'
    change_row 11 '【止】' '【余】'
    check 影无尾 "$mainbook" 2 '笛影尾'
    # 反例同时改底稿和节录，验证相生与商余能独立识别同错。
    original=$mainbook
    change_row 2668 '徵數一百八' '徵數一百八十'
    cp "$work/试本" "$work/同错"
    original=$sample
    change_row 8 '徵數一百八' '徵數一百八十'
    check 两载同误徵 "$work/同错" 1 '对录10/10' '外四刊180 推108余0/3'
    original=$mainbook
    change_row 2666 '則黃生林' '則黃生太'
    cp "$work/试本" "$work/同错"
    original=$sample
    change_row 5 '則黃生林' '則黃生太'
    check 两载同误生 "$work/同错" 1 '对录10/10' '书列两均21/22步'
)
check_hetu() (
    check 河图底稿 "$original" 1 '五行水火木金土 得羽徵角商宮 逆读宮商角徵羽' '五方生成5/5 音寸5/5 影句5/5 图题5/5' '全等1/5 弃余1/5 舍余5/5 有余即进5/5 商余还原及两法5/5' '左旋2 底南至西 影南至西 方推徵生商 操缦徵生商 列底微生商影徵生商 路底微生商影徵生商' '行向4/4 方推对诀4/4 诀对两影4/4 列对影3/4 路对影3/4' '五方与整寸比较1，左旋含刊字0'
    change_row 1672 '宮生徵，微生商' '宮生徵，徵生商'
    check 试读相生列 "$work/试本" 1 '列对影4/4 路对影3/4'
    change_row 1672 '由南而西，故微生商' '由南而西，故徵生商'
    check 试读左旋句 "$work/试本" 1 '列对影3/4 路对影4/4'
    change_row 1672 '宮生徵，微生商' '宮生羽，微生商'
    check 首步错声 "$work/试本" 1 '列对影2/4'
    change_row 1672 '由南而西' '由北而西'
    check 次步错向 "$work/试本" 1 '底北至西 影南至西 方推羽生商' '行向3/4 方推对诀3/4'
    change_row 1656 '宮生徵，徵生商' '宮生徵，微生商'
    check 操缦异字 "$work/试本" 1 '方推对诀3/4 诀对两影3/4'
    change_row 1672 '故微生商' '故徽生商'
    check 左旋未识 "$work/试本" 2 '瑟谱缺读「徽」'
    change_row 1672 '地二生火' '天二生火'
    check 错分天地 "$work/试本" 1 '五方生成4/5 音寸5/5 影句4/5'
    change_row 1672 '天三生木' '天四生木'
    check 生数多一 "$work/试本" 1 '推成9 刊成8' '五方生成4/5'
    change_row 1672 '其數九。故黃鍾之商' '其數八。故黃鍾之商'
    check 成数少一 "$work/试本" 1 '五方生成4/5 音寸4/5'
    change_row 1672 '其律長十寸。宮為君' '其律長九寸。宮為君'
    check 声数两异 "$work/试本" 1 '五方生成5/5 音寸4/5' '全等0/5 弃余0/5 舍余4/5'
    change_row 1672 '其律長八寸。角為民' '其律長八寸。角為臣'
    check 职名差 "$work/试本" 1 '五方生成4/5 音寸5/5'
    change_row 1672 '其律長八寸。角為民' '其律長八寸。商為民'
    check 复言错声 "$work/试本" 1 '五方生成5/5 音寸4/5'
    change_row 1672 '故黃鍾之羽' '故黃鍾之角'
    check 宫下错声 "$work/试本" 1 '五方生成5/5 音寸4/5'
    change_row 1672 '為角，居東方' '為羽，居東方'
    check 东声换羽 "$work/试本" 1 '图题4/5' '方推对诀3/4' '逆读宮商羽徵羽'
    change_row 1672 '五聲以宮商角徵羽' '五聲以宮商角羽徵'
    check 乐记换序 "$work/试本" 1 '逆读宮商角徵羽 乐记宮商角羽徵' '五方与整寸比较0'
    change_row 1672 '五行以水火木金土' '五行以火水木金土'
    check 洪范换序 "$work/试本" 1 '五行火水木金土' '五方与整寸比较0'
    change_row 1672 '居東方，其數八' '居北方，其數八'
    check 方位重出 "$work/试本" 2 '方位重出'
    change_row 1672 '故次之以民。' '故次之以臣。'
    check 下文缺接 "$work/试本" 2 '故次之以民。'
    change_row 102 '姑洗之率七億九千三百七十萬○○五百二十五' '姑洗之率七億九千三百七十萬○五百二十五'
    check 正率漏圈 "$work/试本" 2 '横黍所用正律表缺读'
    change_row 104 '五億九千四百六十萬○三千五百五十七' '五億九千四百六十○萬三千五百五十七'
    check 正率圈错位 "$work/试本" 2 '横黍所用正律表缺读'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 1 '徵生商' '微生商'
    check 影列随底写微 "$mainbook" 1 '诀对两影3/4 列对影4/4 路对影3/4'
    change_row 2 '居北方' '居西方'
    check 影北差 "$mainbook" 1 '影句4/5'
    change_row 3 '七寸' '六寸'
    check 影火差 "$mainbook" 1 '影句4/5'
    change_row 4 '天三' '地三'
    check 影木差 "$mainbook" 1 '影句4/5'
    change_row 5 '商為臣' '商為君'
    check 影商差 "$mainbook" 1 '影句4/5'
    change_row 6 '居中央' '居北方'
    check 影中差 "$mainbook" 1 '影句4/5'
    change_row 7 '由北而東' '由北而南'
    check 影止向差 "$mainbook" 1 '行向3/4 方推对诀4/4'
    change_row 7 '徵生商' '微生商'
    check 影路随底写微 "$mainbook" 1 '诀对两影3/4 列对影3/4 路对影4/4'
    change_row 8 '南呂為羽' '林鍾為羽'
    check 五题换律 "$mainbook" 1 '黄均羽推南呂 图题林鍾為羽' '图题4/5'
    change_row 8 '太蔟為商' '太蔟為角'
    check 五题换声 "$mainbook" 1 '图题4/5'
    change_row 8 '黃鍾為宮' '黃鍾為宮商'
    check 五题赘字 "$mainbook" 2 '黄钟影题余字'
    change_row 9 '【止】' '【无】'
    check 影录无尾 "$mainbook" 2 '瑟谱缺读「【止】」'
    # 下列都从两微依影试读为徵的临时本再出题，不让已有的两处字差掩去新差。
    original=$mainbook
    chart_sample=$sample
    change_row 1672 '宮生徵，微生商' '宮生徵，徵生商'
    cp "$work/试本" "$work/齐列"
    original="$work/齐列"
    change_row 1672 '由南而西，故微生商' '由南而西，故徵生商'
    cp "$work/试本" "$work/齐正文"
    original="$work/齐正文"
    check 两处依影试读 "$original" 0 '诀对两影4/4 列对影4/4 路对影4/4' '左旋含刊字1'
    change_row 104 '五億九千四百六十萬○三千五百五十七' '五億四千九百九十九萬九千九百九十九'
    check 半下差一 "$work/试本" 1 '商5余49999999/100000000 弃余5 舍余5 有余即进6' '舍余4/5 有余即进5/5'
    change_row 104 '五億九千四百六十萬○三千五百五十七' '五億五千萬○○○○○○○'
    check 恰半 "$work/试本" 0 '商5余50000000/100000000 弃余5 舍余6 有余即进6' '舍余5/5 有余即进5/5'
    change_row 104 '五億九千四百六十萬○三千五百五十七' '五億五千萬○○○○○○一'
    check 半上多一 "$work/试本" 0 '商5余50000001/100000000 弃余5 舍余6 有余即进6'
    change_row 104 '五億九千四百六十萬○三千五百五十七' '六億○○○○萬○○○○'
    check 无余不进 "$work/试本" 0 '商6余0/100000000 弃余6 舍余6 有余即进6' '全等2/5 弃余2/5'
    change_row 1672 '其律長九寸。商為臣' '其律長八寸。商為臣'
    cp "$work/试本" "$work/双误"
    original=$sample
    change_row 5 '其律長九寸。商為臣' '其律長八寸。商為臣'
    chart_sample="$work/试本"
    check 两载同错商寸 "$work/双误" 1 '音寸4/5 影句5/5' '舍余4/5' '五方与整寸比较0，左旋含刊字1'
)
check_nanfeng() (
    check 南风底稿 "$original" 0 '十二琴图弦名与声84/84 去重可奏60/60' '对贯首南呂為羽 合1' '南风两句各十三字对外八1' '贯珠组序12/12 题与琴60/60 端南呂為羽至應鍾為宮合2/2 逐字1560/1560' '循环黃 五变动字 5 5 5 5 6' '循环應 五变动字 5 5 5 5 6' '循环组与起毕12/12 题与琴60/60 端黃鍾之宮至林鍾之角合2/2 底注60/60' '连推对本栏顺排60/60 连推对影1560/1560 两格同均同音对影1560/1560' '末变回黄钟26/26 逐字走十二步26/26'
    change_row 1674 '凡六十調' '凡五十九調'
    check 贯珠调数少一 "$work/试本" 1 '书列59调60曲'
    change_row 1674 '凡六十曲' '凡六十一曲'
    check 循环曲数多一 "$work/试本" 1 '书列60调61曲'
    change_row 1674 '南呂為羽' '林鍾為羽'
    check 贯珠错首 "$work/试本" 1 '对贯首林鍾為羽 合0' '端林鍾為羽至應鍾為宮合1/2'
    change_row 1674 '應鍾為宮' '黃鍾為宮'
    check 贯珠错尾 "$work/试本" 1 '端南呂為羽至黃鍾為宮合1/2'
    change_row 1674 '黃鍾之宮' '黃鍾之商'
    check 循环错首 "$work/试本" 1 '端黃鍾之商至林鍾之角合1/2'
    change_row 1674 '林鍾之角' '林鍾之徵'
    check 循环错尾 "$work/试本" 1 '端黃鍾之宮至林鍾之徵合1/2'
    change_row 3091 '南呂起調' '黃鍾起調'
    check 康衢错起毕 "$work/试本" 1 '起毕黃鍾，对贯首南呂為羽 合0'
    change_row 3091 '黃鍾之羽' '黃鍾之徵'
    check 康衢改声 "$work/试本" 1 '康衢首题黃鍾之徵' '对贯首南呂為羽 合0'
    change_row 3099 '吾民之慍' '吾民之愠'
    check 歌词换字 "$work/试本" 1 '南风两句各十三字对外八0'
    change_row 3099 '可以阜' '可阜'
    check 歌词漏字 "$work/试本" 1 '南风两句各十三字对外八0'
    change_row 1674 '南呂為羽' '南呂之羽'
    check 题辞错作之 "$work/试本" 2 '瑟谱缺读「為」'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 1 '南風之薰兮' '南風之薰'
    check 首句失字 "$mainbook" 2 '上句十三字'
    change_row 3 '姑洗角' '太蔟角'
    check 黄琴独弦改律 "$mainbook" 1 '弦名与声83/84 去重可奏59/60' '贯珠组序12/12 题与琴59/60' '循环组与起毕12/12 题与琴59/60'
    change_row 3 '林鍾徵 南呂羽 黃鍾宮' '太蔟徵 南呂羽 黃鍾宮'
    check 黄琴重弦改律 "$mainbook" 1 '弦名与声83/84 去重可奏60/60'
    change_row 4 '仲呂角 夷則徵' '仲呂角 大呂宮 夷則徵'
    check 琴图增弦 "$mainbook" 2 '琴图多弦'
    change_row 14 '9页12张' '9页11张'
    check 琴图错张 "$mainbook" 2 '瑟谱缺读「9页12张'
    change_row 16 '91右' '91左'
    check 贯珠倒半页 "$mainbook" 2 '瑟谱缺读「91右'
    change_row 16 '黃鍾五調' '太蔟五調'
    check 贯珠误均 "$mainbook" 1 '贯珠组序11/12 题与琴55/60'
    change_row 16 '林鍾為徵' '林鍾為商'
    check 贯珠错白题 "$mainbook" 1 '组题林鍾為商与谱题林鍾為徵有差' '贯珠组序12/12 题与琴59/60'
    change_row 17 '南呂為羽' '南呂為商'
    check 贯珠谱题错 "$mainbook" 1 '组题南呂為羽与谱题南呂為商有差'
    change_row 17 '為羽 南林' '為羽 太林'
    check 贯珠第一字 "$mainbook" 1 '贯珠南呂為羽 第1字「南」 左南右太' '逐字1559/1560' '两格同均同音对影1559/1560'
    change_row 47 '／林仲' '／姑仲'
    check 贯珠下句首 "$mainbook" 1 '贯珠太蔟為羽 第14字「南」 左林右姑' '贯珠仲 五音太黃南林仲 影谱129/130'
    change_row 87 '／夾大應夷蕤夾大應夷蕤夾大應' '／夾大應夷蕤夾大應夷蕤夾大林'
    check 贯珠最后字 "$mainbook" 1 '贯珠應鍾為宮 第26字「兮」 左應右林' '逐字1559/1560'
    change_row 17 '林姑／太黃' '林／姑太黃'
    check 贯珠上下移字 "$mainbook" 2 '上谱应有十三字'
    change_row 17 '／太黃' '／黃'
    check 贯珠漏下字 "$mainbook" 2 '下谱应有十三字'
    change_row 17 '為羽 南林' '為羽 南圓'
    check 贯珠异律字 "$mainbook" 2 '瑟谱缺读「圓」'
    change_row 89 '皆以黃鍾' '皆以大呂'
    check 循环起毕误 "$mainbook" 1 '循环组与起毕11/12 题与琴55/60'
    change_row 89 '仲呂之徵' '黃鍾之宮'
    check 循环疑重复 "$mainbook" 1 '组题黃鍾之宮与谱题仲呂之徵有差' '循环组与起毕12/12 题与琴59/60' '连推对本栏顺排59/60'
    change_row 91 '仲呂之徵' '仲呂之角'
    check 循环错栏题 "$mainbook" 1 '组题仲呂之徵与谱题仲呂之角有差'
    change_row 90 '之宮 黃南' '之宮 林南'
    check 循环首曲改一字 "$mainbook" 1 '连推黃鍾之宮 第1字「南」 左黃右林' '连推对影1559/1560' '末变回黄钟26/26'
    change_row 126 '／無夷' '／黃夷'
    check 循环过组错字 "$mainbook" 1 '连推蕤賓之宮 第14字「南」 左無右黃' '连推对影1559/1560'
    change_row 160 '姑太應 五變' '姑太大 五變'
    check 循环末曲改字 "$mainbook" 1 '连推林鍾之角 第26字「兮」 左應右大' '循环應 五变动字 5 5 5 5 6 影谱129/130'
    change_row 90 '一變姑洗' '二變姑洗'
    check 变次错而律仍同 "$mainbook" 1 '推第1变姑至仲' '底注59/60' '连推对影1560/1560' '末变回黄钟26/26'
    change_row 159 '而為林鍾' '而為姑洗'
    check 倒数第二变换错 "$mainbook" 1 '底注59/60' '连推对本栏顺排59/60 连推对影1555/1560' '末变回黄钟21/26 逐字走十二步26/26'
    change_row 160 '而為黃鍾' '而為大呂'
    check 末变错终点 "$mainbook" 1 '底注59/60' '连推对影1560/1560' '末变回黄钟20/26 逐字走十二步26/26'
    change_row 160 '五變應鍾' '五變蕤賓'
    check 末变找不到旧律 "$mainbook" 1 '循环應 五变动字 5 5 5 5 0' '连推对影1560/1560' '末变回黄钟20/26 逐字走十二步20/26'
    change_row 161 '【止】' '【止】再添'
    check 影录末越界 "$mainbook" 2 '南风影尾'
    # 同均同音两格同时改同一个字，互比仍合，算法须各自报差。
    original=$sample
    change_row 21 '為宮 黃南' '為宮 林南'
    cp "$work/试本" "$work/同错"
    original="$work/同错"
    change_row 90 '之宮 黃南' '之宮 林南'
    check 两格同错 "$mainbook" 1 '逐字1559/1560' '连推对影1559/1560 两格同均同音对影1560/1560'
)
check_shizhu() (
    check 试竹底稿 "$original" 0 '试竹对读12/12' '共合7/7' '卷二互核5/5' '差35533纤' '弃353舍354' '对跋5/5'
    change_row 362 '制黃鍾之律一樣二枚' '制黃鍾之律一樣三枚'
    check 黄多取 "$work/试本" 1 '原3截1 余全管2' '条件合0'
    change_row 362 '徑與黃鍾同，截其一枚' '徑與黃鍾同，截其二枚'
    check 大截两枚 "$work/试本" 1 '大呂 原2截2 余全管0 短段4'
    change_row 362 '分作兩段；全律半律，各令一人吹之，聲' '分作三段；全律半律，各令一人吹之，聲'
    check 分三段 "$work/试本" 1 '短段3'
    change_row 362 '各令一人吹之，則亦' '各令二人吹之，則亦'
    check 吹者多 "$work/试本" 1 '各2人'
    change_row 362 '聲必不相合矣' '聲必相合矣'
    check 全半误同 "$work/试本" 1 '聲必相合矣 条件合0'
    change_row 362 '略差不遠' '一毫不差'
    check 跨律称尽合 "$work/试本" 1 '一毫不差 合0'
    change_row 362 '皆下全律一律矣' '皆下全律二律矣'
    check 律序改二 "$work/试本" 1 '谱序相隔1 书下2律'
    change_row 584 '四十除之' '三十除之'
    check 倍径除数 "$work/试本" 1 '商6666666余20' '卷二互核4/5'
    change_row 584 '通長二尺' '通長一尺'
    check 倍起误尺 "$work/试本" 1 '商2500000余0'
    change_row 584 '得五分' '得四分'
    check 倍刊径误 "$work/试本" 1 '卷二互核4/5'
    change_row 608 '三微三纖，為黃鍾' '三微四纖，為黃鍾'
    check 前一步失接 "$work/试本" 1 '接黄钟表首2/3' '卷二互核5/5'
    change_row 610 '五忽三微三纖為實' '五忽三微四纖為實'
    check 正内多纤 "$work/试本" 1 '接黄钟表首2/3' '卷二互核4/5' '差35534纤'
    change_row 610 '三毫五絲五忽三微三纖' '三毫五絲'
    check 正内毫半界 "$work/试本" 1 '商353余5000纤 弃353舍354'
    change_row 610 '三毫五絲五忽三微三纖' '三毫四絲九忽九微九纖'
    check 正内毫半前 "$work/试本" 1 '商353余4999纤 弃353舍353'
    change_row 610 '三毫五絲五忽三微三纖' '五毫'
    check 正内厘进 "$work/试本" 1 '商35余50000纤 弃35舍36' '两法折回同假如1/2'
    change_row 536 '外徑五分' '外徑六分'
    check 正外误径 "$work/试本" 1 '接黄钟表首2/3' '卷二互核3/5'
    change_row 632 '得二分五厘' '得二分六厘'
    check 半律误接 "$work/试本" 1 '接黄钟表首2/3'
    change_row 634 '內徑二分五厘' '內徑二分六厘'
    check 半律误径 "$work/试本" 1 '接黄钟表首2/3' '卷二互核4/5'
    change_row 370 '各有十二' '各有十一'
    check 三组短一 "$work/试本" 1 '每组11 三组算33' '次序及等数合0'
    change_row 370 '三十六律' '三十五律'
    check 书总误数 "$work/试本" 1 '书列35'
    change_row 1328 '試驗之法有二' '試驗之法有三'
    check 试法多一 "$work/试本" 1 '试法3路' '共合5/7'
    change_row 1328 '彈之試驗' '吹之試驗'
    check 弹吹互易 "$work/试本" 1 '共合6/7'
    change_row 1330 '惟用小竹長節' '惟用小竹短節'
    check 竹节改短 "$work/试本" 1 '共合6/7'
    change_row 1332 '擇厚竹' '擇薄竹'
    check 厚改薄 "$work/试本" 1 '共合6/7'
    change_row 1334 '假如黃鍾外徑五分' '假如黃鍾外徑四分'
    check 假如外径 "$work/试本" 1 '修治方向合0' '卷二互核4/5'
    change_row 1334 '內徑三分五厘，竹' '內徑三分六厘，竹'
    check 假如内径 "$work/试本" 1 '差-64467纤' '两法折回同假如0/2'
    change_row 1334 '五分強' '五分弱'
    check 外强改弱 "$work/试本" 1 '修治方向合0'
    change_row 1334 '三分五厘弱' '三分五厘強'
    check 内弱改强 "$work/试本" 1 '修治方向合0'
    change_row 1334 '斯不可修治也' '斯可以修治也'
    check 不足误断 "$work/试本" 1 '修治方向合0'
    change_row 1334 '五分以下' '五分以上'
    check 薄例翻向 "$work/试本" 1 '修治方向合0'
    change_row 1334 '待極乾乃造' '待極濕乃造'
    check 湿作 "$work/试本" 1 '共合6/7'
    change_row 1336 '外用方錯，內用圓錯' '外用圓錯，內用方錯'
    check 锉内外倒 "$work/试本" 1 '共合6/7'
    change_row 1338 '圓徑五分' '圓徑六分'
    check 锉径误倍 "$work/试本" 1 '卷二互核3/5'
    change_row 1338 '圓徑二分五厘' '圓徑二分四厘'
    check 锉径误半 "$work/试本" 1 '卷二互核3/5'
    change_row 1338 '三十六等' '三十五等'
    check 锉等少一 "$work/试本" 1 '卷五锉35等 次序及等数合0'
    change_row 1338 '先小後大' '先大後小'
    check 锉序倒置 "$work/试本" 1 '次序及等数合0'
    change_row 1338 '令內外徑' '令外徑'
    check 终量去内 "$work/试本" 1 '共合6/7'
    change_row 1574 '此其正說' '此其謬說'
    check 正谬倒 "$work/试本" 1 '正谬核字1/2'
    change_row 1578 '然乎？曰：非也' '然乎？曰：是也'
    check 王说 "$work/试本" 1 '王廷相' '对跋4/5'
    change_row 1580 '《樂經》不缺' '《樂經》缺'
    check 刘说 "$work/试本" 1 '劉濂' '对跋4/5'
    change_row 1586 '可以往而不返' '可以往而返'
    check 季说 "$work/试本" 1 '季本' '对跋4/5'
    change_row 1588 '猶存於俗樂之制作' '猶存於古樂之制作'
    check 何说 "$work/试本" 1 '何瑭' '对跋4/5'
    change_row 1594 '律呂，樂之筌蹄' '律呂，樂之本'
    check 李说 "$work/试本" 1 '李文察' '对跋4/5'
    change_row 1598 '非謂律自能吹灰也' '謂律自能吹灰也'
    check 人吹改自吹 "$work/试本" 1 '辨疑与结语1/2'
    change_row 1598 '存而不論可也' '必從之可也'
    check 存疑改定论 "$work/试本" 1 '辨疑与结语1/2'
    change_row 1600 '何瑭引俗樂' '季本引俗樂'
    check 错归何说 "$work/试本" 1 '何瑭' '对跋4/5'
    change_row 362 '周、徑與黃鍾同' '周、徑與黃鍾異'
    check 同径条件缺 "$work/试本" 2 '缺读'
    change_row 582 '內徑真數' '外徑真數'
    check 内径表缺 "$work/试本" 2 '缺读'
    change_row 610 '三毫五絲' '三絲五毫'
    check 内径错位 "$work/试本" 2 '缺读'
    change_row 1334 '三分五厘弱' '三分五厘許'
    check 薄厚未定 "$work/试本" 2 '缺读'
    change_row 1592 '李文察曰' '李某曰'
    check 错人名 "$work/试本" 2 '缺读'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 1 '必不相合' '必相合'
    check 影错合声 "$mainbook" 1 '对读11/12' '条件合1'
    change_row 3 '略差不遠' ''
    check 影漏略差 "$mainbook" 1 '对读11/12' '略差不遠 合1'
    change_row 9 '二分五釐' '二分六釐'
    check 影错锉径 "$mainbook" 1 '对读11/12' '卷二互核5/5'
    change_row 7 '已上' '以上'
    check 影录擅改 "$mainbook" 1 '对读11/12'
    change_row 10 '作樂致物' '作樂至物'
    check 影错正说 "$mainbook" 1 '对读11/12' '正谬核字2/2'
    change_row 13 '【止】' '【止】字'
    check 影尾混入 "$mainbook" 2 '缺读'
    # 同时改正文和影录，对读仍合，另一路应能拒绝。
    original=$mainbook
    change_row 1338 '圓徑二分五厘' '圓徑三分五厘'
    cp "$work/试本" "$work/同错"
    original=$sample
    change_row 9 '圓徑二分五釐' '圓徑三分五釐'
    check 两载同误半锉 "$work/同错" 1 '对读12/12' '卷二互核3/5'
    original=$mainbook
    change_row 1334 '五分強' '五分弱'
    cp "$work/试本" "$work/同误"
    original=$sample
    change_row 6 '五分強' '五分弱'
    check 两载同误外弱 "$work/同误" 1 '对读12/12' '修治方向合0'
)
check_cuobi() (
    chart="$here/../影本旁证/十八首逐字影录.txt"
    mainbook=$original
    t="$work/试本"
    pair() {
        label=$1; want=$2; book=$3; marks=$4; shift 4
        got=0
        "$here/复跑.sh" --撮比 "$book" "$marks" > "$work/回单" 2>&1 || got=$?
        if [ "$got" != "$want" ]; then tail -8 "$work/回单" >&2; echo "$label 应退 $want，实退 $got" >&2; exit 1; fi
        for line do
            grep -F -e "$line" "$work/回单" >/dev/null || { tail -8 "$work/回单" >&2; echo "$label 缺 $line" >&2; exit 1; }
        done
        echo "$label 通过（退 ${got}）"
    }
    pair 原书与五页 1 "$original" "$chart" '短纸上234格，见双54，见单179，整格待辨1' '双比全 54/234，乘10得540，除234商2余72' '双比单 54/180，乘10得540，除180商3余0' '短共试2种计数，双比全恰等0种，双比单恰等1种'
    cmp "$work/回单" "$here/验例/撮比回单.txt"
    change_row 3061 '齊撮居其三' '齊撮居其四'
    pair 改三为四 1 "$t" "$chart" '10分居4' '交乘540对720，恰等0' '双比单恰等0种'
    change_row 3061 '以十分言之' '以十三分言之'
    pair 短格恰合也分栏 1 "$t" "$chart" '13分居3' '双比全 54/234，乘13得702，除234商3余0' '長共试2种计数，双比全恰等0种' '短共试2种计数，双比全恰等1种'
    change_row 3061 '以十分言之' '以二分言之'
    pair 所居过分 2 "$t" "$chart" '所居过分'
    change_row 3061 '齊撮居其三' '齊撮居其某'
    pair 居数不可读 2 "$t" "$chart" '某'
    change_row 1656 '同者，齊撮兩弦' '同者，齊撮三弦'
    pair 先验四义 1 "$t" "$chart" '四义未合，止比'
    original=$chart
    change_row 34 '日三一 艹凵三 艹勹一' '艹凵三 日三一 艹勹一'
    pair 撮位移一格 1 "$mainbook" "$t" '题1短5' '题1短6' '同位相异2格' '见双54'
    change_row 34 '日三一 艹凵三 艹勹一' '日一三 艹凵三 艹勹一'
    pair 只颠倒两弦 1 "$mainbook" "$t" '题1短5 录日一三' '同位相异1格' '见双54'
    change_row 34 '日三一 艹凵三 艹勹一' '艹凵三 艹凵三 艹勹一'
    pair 少见一撮 1 "$mainbook" "$t" '见双53，见单180，整格待辨1' '同位相异1格'
    change_row 34 '日三一 艹凵三 艹勹一' '日三疑 艹凵三 艹勹一'
    pair 两格皆疑 1 "$mainbook" "$t" '见双53，见单179，整格待辨2' '短共试3种计数，双比全恰等0种，双比单恰等1种'
    change_row 35 '疑凵四' '日四二'
    pair 长栏见撮 1 "$mainbook" "$t" '题2長1 录日四二' '長纸上288格，见双1，见单287，整格待辨0'
    change_row 52 '艹勹疑' '艹勹四'
    pair 只试短疑为单 1 "$mainbook" "$t" '见双54，见单180，整格待辨0' '短共试1种计数，双比全恰等0种，双比单恰等1种'
    change_row 52 '艹勹疑' '日四七'
    pair 只试短疑为双 1 "$mainbook" "$t" '见双55，见单179，整格待辨0' '短共试1种计数，双比全恰等0种，双比单恰等0种'
    change_row 34 '日三一 艹凵三 艹勹一' '口三一 艹凵三 艹勹一'
    pair 失谱框 2 "$mainbook" "$t" '口三一'
    change_row 10 '十徽按二散四' '十徽按一散三'
    pair 重题 2 "$mainbook" "$t" '重题'
    change_row 32 '四十六頁' '四十七頁'
    pair 影页错序 2 "$mainbook" "$t" '影页错序'
    sed '72s/ [^ ]*$//' "$chart" > "$t"
    pair 末页断栏 2 "$mainbook" "$t" '缺读'
)
check_biansheng() (
    mode=--辨声
    mainbook=$original
    chart_sample="$here/../影本旁证/合乐辨声影录.txt"
    page_sample="$here/../影本旁证/十八首逐字影录.txt"
    t="$work/试本"
    check 两载原字 "$original" 1 '节数及吹琴数合1，钟字同0，琴弹次序同0' '琴同2弦如1声，瑟同「兩手聲一般」' '長题16，单16、齐撮0。一口一段16声格/16弦次，一字2段32声格/32弦次' '短题13，单10、齐撮3。一口一段13声格/16弦次，一字2段26声格/32弦次' '短试比内九吹1声对琴32。每声作一口，格合0、弦次合0。每声作一歌字，格合0、弦次合1' '合520 待辨2 实差0'
    cmp "$work/回单" "$here/验例/合乐辨声回单.txt"
    change_row 2286 '彈琴' '琴彈'
    check 单换词序 "$t" 1 '钟字同0，琴弹次序同1'
    cp "$t" "$work/换词"
    original="$work/换词"
    change_row 2286 '擊鍾' '擊鐘'
    check 试齐引文 "$t" 1 '两引比底稿1，五页逐格有差'
    cp "$t" "$work/齐引"
    original=$mainbook
    change_row 2286 '三十二聲' '二十六聲'
    check 试改二十六 "$t" 1 '节数及吹琴数合0' '短试比内九吹1声对琴26。每声作一口，格合0、弦次合0。每声作一歌字，格合1、弦次合0'
    change_row 2286 '每吹一聲' '每吹二聲'
    check 改吹数 "$t" 1 '节数及吹琴数合0' '短试比内九吹2声对琴32。每声作一口，格合0、弦次合1。每声作一歌字，格合0、弦次合0'
    change_row 1656 '齊撮兩弦' '齊撮一弦'
    check 误撮一弦 "$t" 1 '琴同1弦如1声' '书义未合，停比'
    change_row 1790 '兩手聲一般' '兩弦聲一般'
    check 瑟误琴义 "$t" 1 '瑟同「兩弦聲一般」' '书义未合，停比'
    change_row 3053 '亦彈操縵一段' '亦彈操縵二段'
    check 一吸两段 "$t" 1 '口段与随琴之戒合0' '书义未合，停比'
    change_row 3001 '歌彼一字，弦此二段' '歌彼一字，弦此三段'
    check 歌改三段 "$t" 1 '复引与同收之戒合0' '书义未合，停比'
    original=$chart_sample
    keep=$chart_sample
    chart_sample="$t"
    change_row 2 '三十二聲' '三十一聲'
    check 影数异 "$mainbook" 1 '节数及吹琴数合0' '琴彈31声'
    change_row 4 '吸入一口' '吸入二口'
    check 影口异 "$mainbook" 1 '吸2口1段' '与外八合0'
    change_row 7 '十三字者' '十二字者'
    check 影题异 "$mainbook" 1 '列16与12' '与外八合0'
    change_row 8 '兩段譜同' '兩段譜異'
    check 失图说 "$mainbook" 2 '兩段譜同'
    change_row 2 '三十二聲' '某聲'
    check 失琴数 "$mainbook" 2 '缺读「某」'
    chart_sample=$keep
    original=$page_sample
    page_sample="$t"
    change_row 34 '艹勹一 日三一 艹凵三 艹勹一 日三一 艹凵三 中' '艹勹一 艹凵三 艹凵三 艹勹一 日三一 艹凵三 中'
    check 少一齐撮 "$mainbook" 1 '实差1' '同合53/54'
    change_row 35 '疑凵四' '艹凵四'
    check 试第一疑 "$work/齐引" 1 '合521 待辨1 实差0'
    cp "$t" "$work/试第一疑"
    original="$work/试第一疑"
    change_row 52 '艹勹疑' '艹勹四'
    check 四处同试 "$work/齐引" 0 '合522 待辨0 实差0' '两引比底稿1，五页逐格合' '均待校'
    change_row 52 '艹勹疑' '艹勹五'
    check 第二疑误弦 "$work/齐引" 1 '合521 待辨0 实差1'
)
# 只在临时底稿套用旧横黍已经登记的三处影读。
heng_photo() {
    change_row 140 '九十六萵○五百二十四' '九十六萬○五百二十四'
    cp "$work/试本" "$work/读置"
    original="$work/读置"
    change_row 166 '得太蔟。太族長' '得太蔟。太蔟長'
    cp "$work/试本" "$work/读名"
    original="$work/读名"
    change_row 182 '五億二千九百七十三萬一千四十七除之' '五億二千九百七十三萬一千五百四十七除之'
    cp "$work/试本" "$work/照影"
    original="$work/照影"
}
five_shadow() {
    change_row 428 '二寸八分○六毫一線五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微一纖，為無射'
    cp "$work/试本" "$work/影得"
    original="$work/影得"
    change_row 430 '置無射半律通長二寸八分' '置無射半律通長二十八分'
    cp "$work/试本" "$work/影置"
    original="$work/影置"
    change_row 568 '姑洗半律外徑三分一厘四毫九線' '姑洗半律外徑三分一厘四毫九絲'
    cp "$work/试本" "$work/影径"
    original="$work/影径"
    change_row 698 '蕤賓正律內周九分二厘四毫三絲' '蕤賓正律內周九分三厘四毫三絲'
    cp "$work/试本" "$work/影周"
    original="$work/影周"
    change_row 716 '以十億承之' '以十億乘之'
    cp "$work/试本" "$work/影五"
    original="$work/影五"
}
check_shuoyu_bianfa() (
    mode=--朔余辨法单验
    check 日法积实统法 "$original" 0 '内十日法81 改为810 汉志日法81 闰法19 统法1539 日同1 实同1 统同1' \
        '另推36乘3得108 同1' '刊53刻有奇 母81 许子43至43 共1种' '刊53刻有奇 母940 许子499至507 共9种' \
        '刊53刻有奇 母810 许子430至437 共8种' '保持43/81日 换母810需子430余0/81 折53刻余70/810'
    cmp "$work/回单" "$here/验例/朔余辨法回单.txt"
    change_row 1320 '九百四十分之四百九十九' '九百四十分之五百'
    check 同刊五十三仍异值 "$work/试本" 1 '经月29又499/940合0' '古53余180/940' '反问5余250/810 合有奇3/3'
    change_row 2304 '劉歆改為八百一十分' '劉歆改為八十一分'
    check 内十改数 "$work/试本" 1 '内十日法81 改为81' '实同0'
    change_row 2408 '空圍九分' '空圍八分'
    check 围数改八 "$work/试本" 1 '实同0'
    chart_sample="$work/旁"
    src="$here/验例/朔余三书.txt"
    sed 's/統法千五百三十九/統法千五百三十八/' "$src" > "$chart_sample"
    check 只改统法 "$original" 1 '日同1 实同1 统同0'
    sed 's/一百八刻/一百○八刻/' "$src" > "$chart_sample"
    check 一百八明圈 "$original" 0 '再题一百○八刻 另推36乘3得108 同1'
    sed 's/三十六頃/三十五頃/' "$src" > "$chart_sample"
    check 只改旁句 "$original" 1 '另推35乘3得105 同0'
    sed 's/一百八刻/一百□刻/' "$src" > "$chart_sample"
    check 残刻缺读 "$original" 2 '一百□'
)
check_shuoyu_jiyue() (
    mode=--朔余积月
    src="$here/验例/朔余三书.txt"
    check 积月两路 "$original" 0 '一蔀27759日余0/4' '得940月 每月29日余499/940 两路同1' '揭卷四29又499/940 合1' '周髀五条同5/5'
    cmp "$work/回单" "$here/验例/朔余积月回单.txt"
    head -3 "$work/回单" > "$work/两路"
    change_row 1320 '九百四十分之四百九十九' '九百四十分之五百'
    check 改主书不能改推数 "$work/试本" 1 '揭卷四29又500/940 合0' '周髀五条同5/5'
    head -3 "$work/回单" | cmp - "$work/两路"
    chart_sample="$work/旁"
    sed 's/九百四十分日之四百九十九/九百四十分日之五百/g' "$src" > "$chart_sample"
    check 三处刊数同步漂移 "$work/试本" 1 '经月 推29又499/940 载29又500/940 合0' '揭卷四29又500/940 合0' '周髀五条同3/5'
    head -3 "$work/回单" | cmp - "$work/两路"
    chart_sample=
    mode=--朔余遮月
    sed -n -e '/^術曰：置章月/s/除之，加日行.*/除之，加日行/p' -e '/^【周髀章蔀】/,/^四章為一蔀/p' -e '/^于是三百六十五日/s/.*故知之/故知之/; /^故知之/s/。故知一歲.*/。故知一歲/p' -e '/^于是日行天/p' "$src" > "$work/遮月"
    if grep -E '九百四十|四百九十九|二十九日|五十三刻' "$work/遮月"; then exit 1; fi
    check 只给章蔀与两周 "$work/遮月" 0 '两路同1'
    cmp "$work/回单" "$here/验例/朔余遮月回单.txt"
    head -3 "$work/回单" | cmp - "$work/两路"
    sed 's/千一十六周/千一十七周/' "$work/遮月" > "$work/改"
    check 月周进一 "$work/改" 1 '得941月 每月29日余470/941' '得940月 每月29日余499/940 两路同0'
    sed 's/三百六十六日者一/三百六十七日者一/' "$work/遮月" > "$work/改"
    check 改积日两路同变 "$work/改" 0 '一蔀27778日' '得940月 每月29日余518/940 两路同1'
    sed 's/二百三十五/二百□十五/' "$work/遮月" > "$work/改"
    check 章月残字 "$work/改" 2 '二百□十五'
)
check_shuoyu_zhuyue() (
    mode=--朔余逐月
    check 同起逐月 "$original" 0 '闰余界刊12推12 76年中28年加月 累得940月 对逐年直除76/76' \
        '月81末 古2391又939/940 汉2392又0/81 汉大余52' '逐步对直除940/940 大月判940/940 首判差无 古大月499 汉大月499' \
        '汉大而古小11 其中次月古大而汉小11' '月长异22 整日异11 首异月末81 末古27759又0/940 汉27759又1/81' \
        '两余首度同归零 76140月 古积2248479日余0 闳积2248480日余0' '一章235月差1/324日 一蔀940月差1/81日'
    cmp "$work/回单" "$here/验例/朔余逐月回单.txt"
    test "$(grep -c '^月[0-9]*末 ' "$work/回单")" -eq 11
    src="$here/验例/朔余三书.txt"
    chart_sample="$work/旁"
    sed 's/小餘三十八以上/小餘三十九以上/' "$src" > "$chart_sample"
    check 大月界增一 "$original" 1 '逐步对直除940/940 大月判929/940 首判差81'
    sed 's/小餘三十八以上/小餘三十七以上/' "$src" > "$chart_sample"
    check 大月界减一 "$original" 1 '大月判928/940 首判差32'
    sed 's/閏餘十二以上/閏餘十三以上/' "$src" > "$chart_sample"
    check 闰界增一 "$original" 1 '76年中24年加月 累得936月 对逐年直除72/76 首差19'
    sed 's/加大餘二十九，小餘四十三/加大餘二十九，小餘四十二/' "$src" > "$chart_sample"
    check 步余减一 "$original" 1 '次月加29日余42/81' '逐步对直除0/940'
    sed 's/二千三百九十二。推大衍/二千三百九十三。推大衍/' "$src" > "$chart_sample"
    check 只改月法 "$original" 1 '月法2393除日法81商29余44合0' '逐步对直除0/940 大月判940/940'
    sed 's/小餘三十八以上/小餘三十□以上/' "$src" > "$chart_sample"
    check 大月界缺字 "$original" 2 '三十□'
)
check_dayan_zhulv() (
    mode=--大衍诸率
    src="$here/验例/朔余三书.txt"
    yi="$here/验例/大衍本句.txt"
    check 推象全表 "$original" 0 '推象同1 四分月法余0 统母诸率同21/21 对卷四闳法29又43/81合1' \
        '元月 五萬七千一百五 读57105 推57105 合1 末作十位57150合0' '元中 五萬五千四百四 读55404 推55404 合1 末作十位55440合0' \
        '统月由会月得19035 另由章月乘日法得19035 同1'
    cmp "$work/回单" "$here/验例/大衍诸率回单.txt"
    head -4 "$work/回单" > "$work/推象"
    mode=--大衍遮数
    if grep -E '八十一|二千三百九十二|四十三|二十九日' "$yi"; then exit 1; fi
    check 只给系辞本义及汉志推象 "$yi" 0 '连乘2、3、4得1176 加19加1得1196 再两之得2392' '日法81 月法2392 一月29日余43/81'
    cmp "$work/回单" "$here/验例/大衍遮数回单.txt"
    head -4 "$work/回单" | cmp - "$work/推象"
    sed 's/歸奇象閏十九/歸奇象閏十八/' "$yi" > "$work/换"
    check 闰数少一 "$work/换" 1 '再两之得2390 同0' '一月29日余41/81'
    sed 's/二十五分之六/二十五分之五/' "$yi" > "$work/换"
    check 日法旁式少一 "$work/换" 1 '置3又5/25 共25置得80余0/25 天末自乘81 同0'
    sed 's/其用四十有九/其用四十有八/' "$yi" > "$work/换"
    check 易用数减一 "$work/换" 1 '大衍50用48 同0' '据1余49'
    sed 's/又以象四四之，//' "$yi" > "$work/换"
    check 缺四乘 "$work/换" 2 '以象四四之'
    mode=--大衍诸率
    chart_sample="$yi"
    page_sample="$work/表"
    sed 's/二千三百九十二。推大衍/二千三百九十三。推大衍/' "$src" > "$page_sample"
    check 刊月法增一 "$original" 1 '月法 二千三百九十三 读2393 推2392 合0' '统母诸率同20/21' '周天 五十六萬二千一百二十 读562120 推562120 合1'
    head -4 "$work/回单" | cmp - "$work/推象"
    sed 's/五萬七千一百五。/五萬七千一百○五。/;s/五萬五千四百四。/五萬五千四百○四。/' "$src" > "$page_sample"
    check 两末补圈 "$original" 0 '元月 五萬七千一百○五 读57105 推57105 合1' '元中 五萬五千四百○四 读55404 推55404 合1'
    sed 's/五萬七千一百五。/五萬七千一百五十。/' "$src" > "$page_sample"
    check 元月作五十 "$original" 1 '元月 五萬七千一百五十 读57150 推57105 合0' '统母诸率同20/21'
    page_sample=
    chart_sample=
    change_row 1320 '八十一分之四十三為朔餘' '八十一分之四十二為朔餘'
    check 卷四改一独显 "$work/试本" 1 '统母诸率同21/21 对卷四闳法29又42/81合0'
)

check_sechi_ke() (
    mode=--瑟尺刻律
    check 两法逐律 "$original" 0 '蔡率对损益12/12 倍表对正表弃舍同格12/12 恰整厘旧7新1 弃改舍移格旧3新2 新旧同格弃2舍1' \
        '林鍾 旧6寸0分0厘 486厘余0/177147 舍486 新6寸0分0厘 486厘余109825368995504844/200000000000000000 舍487'
    cmp "$work/回单" "$here/验例/瑟尺刻律回单.txt"
    change_row 1270 '十萬○四千九百七十六' '十萬四千九百七十六'
    check 整十万明千 "$work/试本" 0 '南呂 旧5寸3分0厘 432厘余0/177147'
    cmp "$work/回单" "$here/验例/瑟尺刻律回单.txt"
    change_row 1296 '十一萬○五百九十二' '十一萬五百九十二'
    check 跨千缺圈 "$work/试本" 2 '瑟谱缺读「十一萬五百九十二」'
    change_row 1262 '十一萬八千○九十八' '十一萬八千○九十九'
    check 林钟旧率错一 "$work/试本" 1 '林鍾三分损益推118098 蔡刊118099'
    change_row 1260 '一萬九千六百八十三' '一萬九千六百八十二'
    check 寸法少一 "$work/试本" 1 '黃鍾寸法19682 乘9得177138'
    change_row 80 '八千六百九十九' '八千六百九十八'
    check 倍率末字未动整厘 "$work/试本" 1 '异十二乘方下界'
    change_row 104 '六千七百四十一萬九千九百二十七' '六千七百四十一萬九千九百二十八'
    check 只改正率 "$work/试本" 1 '林鍾倍表折正667419927' '正刊667419928'
    change_row 2684 '均作九段' '均作八段'
    check 八段仍命九寸 "$work/试本" 1 '外四8段 命9寸'
    change_row 2684 '依新法或舊法各律之長' '依新法各律之長'
    check 去旧法 "$work/试本" 2 '依新法或舊法'
)
check_sechi_xian() (
    mode=--瑟尺对弦
    check 两列二十四 "$original" 0 '内七纸条51字对题51 通考同24弦 除中弦余24弦 两组交集23弦 旧超尺12 新超尺12' \
        '1黃中 超尺 旧1458余0/177147' '13黃清 基准 旧729余0/177147' '25小黃清 续说 旧364余177147/354294 舍365'
    cmp "$work/回单" "$here/验例/瑟尺对弦回单.txt"
    change_row 2684 '內外二十四弦' '內外二十五弦'
    check 中弦混入旁弦 "$work/试本" 1 '旁25弦'
    change_row 3039 '第二十四弦應鍾清' '第二十四弦無射清'
    check 引文末律错位 "$work/试本" 1 '外八引两列错1'
    change_row 3039 '其第二十五弦' '其第二十四弦'
    check 续说错号 "$work/试本" 1 '中弦13 续第24弦'
    change_row 3039 '小者，半律也' '小者，倍律也'
    check 失半律 "$work/试本" 2 '小者，半律也'
    change_row 3043 '定第十三弦，即是中間黃弦' '定第十二弦，即是中間黃弦'
    check 笙错中弦 "$work/试本" 1 '两吹合字定1与12'
    change_row 1764 '小黃清第二十五弦' '黃清第二十五弦'
    check 末签少小 "$work/试本" 1 '内七第25条读黃清25弦小黃鍾清 应小黃清小黃鍾清'
    change_row 1746 '白文五十一字' '白文五十字'
    check 纸条误计 "$work/试本" 1 '内七纸条51字对题50'
    change_row 1262 '十一萬八千○九十八' '十一萬八千○九十九'
    check 对弦先核蔡率 "$work/试本" 1 '林鍾三分损益推118098 蔡刊118099'
)
check_sechi_ge() (
    mode=--瑟尺辨格
    check 逐级盲读 "$original" 0 '寸格取2律 遍查66组 可分四法0组' '寸格取3律 遍查220组 可分四法3组' \
        '分格取2律 遍查66组 可分四法3组' '厘格取2律 遍查66组 可分四法6组' '仅合一法6 多解2 无解0'
    cmp "$work/回单" "$here/验例/瑟尺辨格回单.txt"
    chart_sample="$work/试尺"
    printf '%s\n' '厘：林鍾487，大呂688。' '分：應鍾42，夾鍾67。' '厘：夾鍾606，姑洗576。' > "$chart_sample"
    check 反序与换律 "$original" 0 '候1 新舍' '候1 旧弃' '仅合一法3 多解0 无解0'
    printf '%s\n' '厘：林鍾486。' '厘：黃鍾729。' > "$chart_sample"
    check 不足不猜 "$original" 0 '候3 旧弃 旧舍 新弃' '候4 旧弃 旧舍 新弃 新舍' '多解2 无解0'
    printf '%s\n' '厘：大呂683，林鍾487。' '厘：大呂682，林鍾486。' > "$chart_sample"
    check 混尺不硬合 "$original" 1 '大呂683，林鍾487 候0' '仅合一法1 多解0 无解1'
    printf '%s\n' '厘：大呂683，大呂683。' > "$chart_sample"
    check 同律重读 "$original" 2 '同尺重律'
    printf '%s\n' '分：林鍾486。' > "$chart_sample"
    check 厘误记分 "$original" 2 '超出本级'
    printf '%s\n' '厘：大呂□。' > "$chart_sample"
    check 缺格 "$original" 2 '瑟谱缺读「□」'
    printf '%s\n' '厘：黃鍾729。' > "$chart_sample"
    change_row 80 '八千六百九十九' '八千六百九十八'
    check 盲读仍查未列倍率 "$work/试本" 1 '异十二乘方下界'
)
check_sechi_hao() (
    mode=--瑟尺毫界
    check 两表有奇 "$original" 0 '旧林鍾 6666毫有奇 乘729在(4859514,4860243)/10000 弃485至486 舍486至486 原率弃486舍486' \
        '新南呂 5946毫有奇' '新蕤賓 7071毫有奇' '新夾鍾 8408毫有奇' '仅据短表未定 旧弃6 旧舍0 新弃1 新舍2'
    cmp "$work/回单" "$here/验例/瑟尺毫界回单.txt"
    change_row 1062 '林鍾長六寸六分六厘六毫' '林鍾長六寸六分六厘七毫'
    check 旧林钟进毫 "$work/试本" 1 '旧林鍾刊6667毫有奇 原率得6666余'
    change_row 1070 '五寸九分四厘六毫' '五寸九分四厘五毫'
    check 新南吕少一 "$work/试本" 1 '新南呂刊5945毫有奇 原率得5946余'
    change_row 1072 '八寸四分○八毫' '八寸四分一厘八毫'
    check 夹钟零位被填 "$work/试本" 1 '新夾鍾刊8418毫有奇 原率得8408余'
    change_row 1068 '新法十寸' '新法九寸'
    check 新尺改九寸 "$work/试本" 1 '横表非十寸'
    change_row 1102 '毫下細數但曰有奇' '毫下細數但曰無奇'
    check 失有奇释义 "$work/试本" 2 '毫下細數但曰有奇'
    change_row 1074 '七寸四分九厘一毫【有奇】' '七寸四分九厘一毫'
    check 新表末列无记 "$work/试本" 2 '瑟谱缺读「【有奇】」'
)

check_taichang_qizi() (
    mode=--太常七字
    check 七字八位 "$original" 0 '合计36句144字 分声小结26项逐项合' '曲1第15字建 工低南倍羽' '曲2第15字所 工低南倍羽' \
        '四谱去倍半同名得6律黃太姑仲林南 季本七项见7共140字 另计工低后8音位'
    cmp "$work/回单" "$here/验例/太常七字回单.txt"
    change_row 2482 '用濁聲之羽者三字' '用濁聲之羽者二字'
    check 浊羽少计 "$work/试本" 1 '曲1 濁羽 影3 载2'
    change_row 2496 '低工即是南呂倍律' '低工即是南呂正律'
    check 去倍 "$work/试本" 1 '对律黃太姑仲林南黃南 符0'
    change_row 2504 '止於前之七聲' '止於前之八聲'
    check 不改季说 "$work/试本" 1 '季本所用声数有差'
    change_row 2476 '俗呼高六是也' '俗呼高五是也'
    check 高六失据 "$work/试本" 2 '俗呼高六是也'
    chart_sample="$work/影"
    src="$here/../影本旁证/太常四谱.txt"
    sed 's/開基建功 尺四工低合/開基建功 尺四工合/' "$src" > "$chart_sample"
    check 同律失低 "$original" 1 '曲1 中羽 影6 载5'
    sed 's/開基建功 尺四工低合/開基建功 尺四低合/' "$src" > "$chart_sample"
    check 孤低 "$original" 2 '孤低'
    sed 's/合四一尺 黃太姑林/合四一尺 黃太姑仲/' "$src" > "$chart_sample"
    check 只改律栏 "$original" 1 '曲1第4字祥' '谱林正 律仲 声徵推林'
    sed 's/開基建功 尺四工低合/開基建功 尺四工低六/' "$src" > "$chart_sample"
    check 同名异区 "$original" 1 '曲1 中宮 影7 载8'
)
check_shenyue_sheng() (
    mode=--神乐观笙
    check 三表去二 "$original" 0 '四谱144字按音位查表 和笙140 大笙144 神乐观所列144' '大笙对神乐观 同音位12/13 缺「太半」' \
        '保季本七项 去二仍全66/171' '保四谱实用 去二仍全55/171' '保神乐观全列 去二仍全0/171' '只保与神乐观同位者 去二仍全21/171'
    cmp "$work/回单" "$here/验例/神乐观笙回单.txt"
    change_row 2042 '故去二簧' '故去三簧'
    check 减簧数异 "$work/试本" 1 '去3簧 今17簧'
    change_row 2046 '其一簧為黃鍾之半聲' '其一簧為太蔟之半聲'
    check 和笙调半 "$work/试本" 1 '小笙13 正12 半1 半声题太蔟'
    change_row 2038 '仲正生黃半' '仲正生太半'
    check 强补小五坏相生 "$work/试本" 1 '大笙第18生仲正至太半'
    change_row 2032 '林倍生太正' '林正生太正'
    check 前止错 "$work/试本" 1 '大笙第3生林正至太正 前止林倍'
    change_row 2506 '小五為太蔟半律' '小五為太蔟正律'
    check 小五混正 "$work/试本" 1 '符8/9'
    change_row 2506 '小六之上有小五' '小凡之上有小五'
    check 上行断接 "$work/试本" 2 '小六之上有'
    change_row 2044 '有正無倍' '有正有倍'
    check 小笙标题失据 "$work/试本" 2 '有正無倍'
)
mask_wudiao() {
    sed -n -e '2496s/^.*\(使知高六即是.*。倍半之律\)則未嘗無.*$/\1/p' \
      -e '2504s/^.*\(今太常樂亦仍十六聲之舊，而所用者止.*其餘則皆設而不用\).*$/\1/p' "$original" > "$work/音键"
    awk 'NR<=36 {
        printf "%s □□□□ %s □□□□ □□□□", $1,$3
        for(i=6;i<=9;i++) printf " %s", ($i=="起" || $i=="畢") ? $i : "○"
        printf "\n"
    }
    NR==37 {print "38右 □"}
    NR==38 {print "38左 □"}' "$here/../影本旁证/太常四谱.txt" > "$work/遮栏"
}
check_wudiao_fan() (
    mode=--五调反求
    check 揭题反查 "$original" 0 '反求与起毕题4/4' '四曲占4/5 未见「黃均姑洗角」'
    cmp "$work/回单" "$here/验例/五调反求回单.txt"
    change_row 2480 '黃鍾之宮，黃鍾起調' '黃鍾之商，太蔟起調'
    check 题端不一 "$work/试本" 1 '起调毕曲异题'
    change_row 2504 '姑洗角、林鍾徵' '姑洗宮、林鍾徵'
    check 祭祀错均 "$work/试本" 1 '姑洗宮反推姑均 超出黄仲二均'
    change_row 2504 '按每均七聲' '按每均六聲'
    check 五正二变 "$work/试本" 1 '季本每均6'
    change_row 2504 '又二變不以諧聲' '又二變亦以諧聲'
    check 五声前提已失 "$work/试本" 2 '二變不以諧聲'
    mask_wudiao
    mode=--五调遮题
    chart_sample="$work/遮栏"
    check 仅谱字与两段读法 "$work/音键" 0 '曲1第3字起唯一' '曲2第4字起唯一' '曲3第2字起唯一' '曲4第4字起唯一' '黃宮黃黃徵林仲宮仲仲羽太'
    cmp "$work/回单" "$here/验例/五调遮题回单.txt"
    chart_sample="$work/改栏"
    sed '1,12s/ □□□□ [^ ]* □□□□ □□□□ / □□□□ 合合合合 □□□□ □□□□ /' "$work/遮栏" > "$chart_sample"
    check 只留合字 "$work/音键" 1 '终候5' '五正声下无唯一均'
    sed '1s/合四一尺/合四一上/' "$work/遮栏" > "$chart_sample"
    check 唯一后仍查余字 "$work/音键" 1 '第3字姑余1 第4字仲余0' '终候0'
    sed '1s/合四一尺/六四一尺/' "$work/遮栏" > "$chart_sample"
    check 起毕同律异区 "$work/音键" 1 '曲1首黃半尾黃正'
    sed '1s/起/○/' "$work/遮栏" > "$chart_sample"
    check 起界失 "$work/音键" 2 '未见起'
    # 人造对照，只挪首曲起毕，由合改一。改谱不改题，揭题应报异。
    sed '1s/合四一尺/一四一尺/;12s/一四工低合/一四工低一/' "$work/遮栏" > "$chart_sample"
    check 试谱首尾换姑 "$work/音键" 0 '曲1第6字起唯一 共48字 黃均角调 起毕姑正' '黃角姑黃徵林仲宮仲仲羽太'
    cmp "$work/回单" "$here/验例/姑洗角试谱回单.txt"
    mode=--五调反求
    check 试谱揭题报异 "$original" 1 '曲1 推黃角姑 题黃宮黃'
)
check_wusheng_ding() (
    mode=--五声无定
    check 律声互证 "$original" 0 '据两均 同律换声4/5 未列姑洗 五声换次5/5' \
        '姑洗在林鍾均为羽 第5弦' '内六均主334455566777 头两弦同宫另见5处 弦序与相生双合84/84' \
        '十二律各历五声 去重60/60 其中姑洗得5/5'
    cmp "$work/回单" "$here/验例/五声无定回单.txt"
    change_row 2496 '姑洗非一定為角' '姑洗非一定為商'
    check 误置姑洗 "$work/试本" 1 '第3条 读姑洗非一定为商'
    change_row 2496 '羽非一定最清' '羽非一定最濁'
    check 清浊颠倒 "$work/试本" 1 '羽非一定最濁'
    change_row 2494 '黃鍾為徵' '姑洗為徵'
    check 两均失据 "$work/试本" 1 '仲呂均徵 推黃 载姑'
    change_row 1634 '林鍾夷則二均，其宮在第六弦' '林鍾夷則二均，其宮在第一弦'
    check 同宫不取 "$work/试本" 1 '头两弦不取为均主'
    change_row 1634 '太蔟夾鍾二均，其宮在第四弦' '太蔟夾鍾二均，其宮在第五弦'
    check 主移一弦 "$work/试本" 1 '太蔟均第1弦 图蕤賓角 依均主推商'
    chart_sample="$work/改图"
    src="$here/../影本旁证/哈佛本第五册/十二均琴图弦签.txt"
    sed '3s/姑洗商/姑洗角/' "$src" > "$chart_sample"
    check 图声错 "$original" 1 '太蔟均第5弦 图姑洗角 依均主推商 依图声推蕤'
    sed '1s/姑洗角/太蔟商/' "$src" > "$chart_sample"
    check 同均换成别弦 "$original" 1 '黃鍾均第5弦 图太蔟商 依均主推角 依图声推太'
    sed '5s/姑洗宮/夾鍾宮/' "$src" > "$chart_sample"
    check 声合律异 "$original" 1 '姑洗均第5弦 图夾鍾宮 依均主推宮 依图声推姑'
    sed '12d' "$src" > "$chart_sample"
    check 图缺一均 "$original" 2 '缺读'
    sed '12p' "$src" > "$chart_sample"
    check 图多一均 "$original" 2 '琴图多行'
)
check_zizhong_yousheng() (
    mode=--字中有声
    check 原刊按字存异 "$original" 1 '暂悬曲2第8字 底跡影迹' '暂悬曲2第32字 底敄影斁' \
        '连字曲2第25至26字 子子 姑正角至林正徵' '连字曲2第27至28字 孫孫 姑正角至黃正宮' \
        '连字曲3第11至12字 洋洋 林正商至仲正宮' '重字神 曲2黃半宮 曲3林正商 曲4黃半徵 同位换声1' \
        '单见84字 重见23字共58处 换音位21 换乐声20 至少一对同位换声4' \
        '同字直读142 暂悬2 曲内连字3对 换音位3对'
    cmp "$work/回单" "$here/验例/字中有声回单.txt"
    change_row 2500 '則能轉宮為商歌之' '則能轉宮為角歌之'
    check 沈氏前后不符 "$work/试本" 1 '例与转声不合'
    change_row 2502 '樂則以清濁高下' '樂則以喉舌牙唇齒'
    check 混用字乐 "$work/试本" 2 '乐据'
    change_row 2498 '若但以一聲葉一字' '若但以一聲葉二字'
    check 疑句不可换 "$work/试本" 2 '朱氏疑句'
    chart_sample="$work/对读"
    src="$here/../影本旁证/太常四谱.txt"
    sed 's/神運無迹/神運無跡/;s/孝思無斁/孝思無敄/' "$src" > "$chart_sample"
    check 仅在试本同形 "$original" 0 '同字直读144 暂悬0 曲内连字3对' '单见86字 重见23字共58处'
    sed 's/顯兮幽兮/顯兮間兮/' "$src" > "$chart_sample"
    check 暂悬不连两兮 "$original" 1 '暂悬曲2第3字 底幽影間' '同字直读141 暂悬3 曲内连字3对'
    sed 's/子子孫孫/子王孫孫/' "$src" > "$chart_sample"
    check 异字拆连 "$original" 1 '暂悬曲2第26字 底子影王' '同字直读141 暂悬3 曲内连字2对'
    sed 's/子子孫孫 一尺一合/子子孫孫 一四一合/' "$src" > "$chart_sample"
    check 重字先核律 "$original" 1 '曲2第26字子 四 谱太正 律林'
)

check_leng_tui() (
    mode=--冷氏遮圈
    check 旧曲推四调 "$original" 0 '可歌 正律十二 下應無南夷 上黃大太夾 音位-4至15' \
        '曲2 南均角调 大呂起毕 七位應大姑蕤南應大' '曲3 林均徵调 太蔟起毕 七位應太姑林南應太' \
        '起律试倍正半 -3至11合 9至23越 21至35越' '曲4 太均羽调 應鍾起毕 七位南應太姑蕤南應 倍倍正正正正正'
    cmp "$work/回单" "$here/验例/冷氏遮圈回单.txt"
    sed -n '2476p;2496p;2504p;2552p' "$original" > "$work/只留四句"
    src="$here/../影本旁证/太常四谱.txt"
    chart_sample="$work/一谱"
    head -12 "$src" > "$chart_sample"
    check 只给旧曲四句 "$work/只留四句" 0 '未读外三圈录'
    cmp "$work/回单" "$here/验例/冷氏遮圈回单.txt"
    change_row 2476 '半律黃大太夾，雖清可歌。至於姑仲' '半律黃大，雖清可歌。至於太夾姑仲'
    check 缩清界 "$work/试本" 1 '音位-4至13' '-1至14越' '全曲无唯一可歌音区'
    change_row 2476 '繼以倍律應無南夷' '繼以倍律應南無夷'
    check 浊序颠倒 "$work/试本" 1 '清浊两列未与正律相接'
    change_row 2552 '自是四樂' '自是三樂'
    check 四乐失读 "$work/试本" 2 '自是四樂'
    sed '1s/合四一尺/合四一工/' "$src" > "$chart_sample"
    check 旧谱声律断开 "$work/只留四句" 1 '旧曲第4字 工对南正 律林声徵'
    head -11 "$src" > "$chart_sample"
    check 旧谱缺尾 "$work/只留四句" 2 '缺读'
)
check_leng_quan() (
    mode=--冷氏圈音
    check 三栏与旁注 "$original" 0 '冷氏载4乐新3谱 逆推3/3 同词4/4 对外二4/4 调律4/4' \
        '曲2 明注倍3正0半5 依首音平移1合13/48' '曲4 明注倍11正5半0 依首音平移-1合24/48' \
        '词192/192 律192/192 区192/192 其中明注40/40 逐曲平移125/192 转阶双合192/192'
    cmp "$work/回单" "$here/验例/冷氏圈音回单.txt"
    sed '/^上为遮圈推谱/,$d' "$work/回单" >"$work/先推"
    sed '$d' "$here/验例/冷氏遮圈回单.txt" | sed '$d' >"$work/遮本"
    cmp "$work/先推" "$work/遮本"
    chart_sample="$here/../影本旁证/太常四谱.txt"
    src="$here/验例/冷氏圈录.txt"
    page_sample="$work/改圈"
    sed '13s/大姑蕤南/太姑蕤南/' "$src" > "$page_sample"
    check 大太一画 "$original" 1 '53左1 曲2第1字 旧慶推大正 影慶圈太注○' '词192/192 律191/192 区192/192'
    sed '/^上为遮圈推谱/,$d' "$work/回单" >"$work/先推"
    cmp "$work/先推" "$work/遮本"
    sed '37s/倍○○○/正○○○/' "$src" > "$page_sample"
    check 应钟同名换区 "$original" 1 '54右3 曲4第1字 旧慶推應倍 影慶圈應注正' '律192/192 区191/192 其中明注39/40'
    sed '38s/○正○○/○○○○/' "$src" > "$page_sample"
    check 正字省注仍同位 "$original" 0 '曲4 明注倍11正4半0' '其中明注39/39'
    sed '34s/呼吸相通/呼吸相同/' "$src" > "$page_sample"
    check 换词留圈 "$original" 1 '53左22 曲3第40字 旧通' '词191/192 律192/192 区192/192'
    sed '35s/^54右1 /53左23 /' "$src" > "$page_sample"
    check 徵调跨页 "$original" 2 '54右1'
)
check_leng_fan() (
    mode=--冷氏遮题
    src="$here/验例/冷氏圈录.txt"
    trial="$work/试圈"
    check 单据圈音 "$src" 0 '反求黃宮黃南角大林徵太太羽應 四路同阶48/48' '曲4 五律太姑蕤南應 反求均调律太羽應 起應倍'
    cmp "$work/回单" "$here/验例/冷氏遮题回单.txt"
    awk '{print $1,"□□□□",$3,$4}' "$src" >"$trial"
    check 隐去歌字 "$trial" 0 '四路同阶48/48'
    cmp "$work/回单" "$here/验例/冷氏遮题回单.txt"
    sed '14s/應大應南/應大蕤南/' "$src" >"$trial"
    check 仍在本均 "$trial" 1 '第7字各曲相对位羽角羽羽' '四路同阶47/48'
    sed '14s/應大應南/應大夾南/' "$src" >"$trial"
    check 混入第六律 "$trial" 1 '圈律不成唯一五正声列'
    sed '12s/姑太南黃/姑太南太/' "$src" >"$trial"
    check 毕曲错用商 "$trial" 1 '起毕不同位'
    sed '2s/○半○○/○○○○/' "$src" >"$trial"
    check 高宫还原宫 "$trial" 1 '第6字各曲相对位宮高高高'
    sed '1s/○○○○/○○半○/' "$src" >"$trial"
    check 同律越阶 "$trial" 1 '曲1第3字 姑半不在七位'
    sed '34s/半○○○/半○○/' "$src" >"$trial"
    if cmp -s "$src" "$trial"; then echo '未删去旁栏一字' >&2; exit 1; fi
    check 旁栏缺字 "$trial" 2 '53左22'
    sed '48d' "$src" >"$trial"
    check 末句缺失 "$trial" 2 '缺读'
    sed '35s/南林太南/南林某南/' "$src" >"$trial"
    check 圈字疑读 "$trial" 2 '某'
    mode=--冷氏还旧
    tail -n +13 "$src" >"$trial"
    check 只给三谱 "$trial" 0 '仅后三谱同阶48/48' '据曲4还黄钟宫谱 合四一尺工六工尺尺一合四尺四工低合'
    cmp "$work/回单" "$here/验例/冷氏还旧回单.txt"
    check 不许带入首曲 "$src" 2 '53左1'
    sed '2s/應大應南/應大蕤南/' "$trial" >"$work/错一"
    check 三谱一处异 "$work/错一" 1 '第7字各曲相对位角羽羽' '仅后三谱同阶47/48'
)
check_leng_hu() (
    mode=--冷氏互求
    src="$here/验例/冷氏圈录.txt"
    check 揭旧逐字 "$original" 0 '三曲同阶48/48 对四乐后三题3/3 歌词144/144 还旧144/144'
    cmp "$work/回单" "$here/验例/冷氏互求回单.txt"
    sed '/^上取后三谱/,$d' "$work/回单" > "$work/先还"
    sed '$d' "$here/验例/冷氏还旧回单.txt" > "$work/仅还"
    cmp "$work/先还" "$work/仅还"
    chart_sample="$work/一谱"
    head -12 "$here/../影本旁证/太常四谱.txt" > "$chart_sample"
    page_sample="$work/新三谱"
    tail -n +13 "$src" > "$page_sample"
    sed -n '2552p' "$original" > "$work/四乐"
    check 一段一旧三新 "$work/四乐" 0 '还旧144/144'
    cmp "$work/回单" "$here/验例/冷氏互求回单.txt"
    sed '14s/應大應南/應大蕤南/;26s/應太應南/應太林南/;38s/南應南蕤/南應姑蕤/' "$src" > "$page_sample"
    check 三谱同错 "$work/四乐" 1 '曲2第7字惟 还一 旧工' '曲3第7字惟 还一 旧工' '曲4第7字惟 还一 旧工' \
        '三曲同阶48/48 对四乐后三题3/3 歌词144/144 还旧141/144'
    sed '48s/皇靈顯融/皇靈顯明/' "$src" > "$page_sample"
    check 字与音分判 "$work/四乐" 1 '曲4第48字词异 外三明外二融' '歌词143/144 还旧144/144'
    tail -n +13 "$src" > "$page_sample"
    change_row 2552 '大呂為角，太蔟為徵' '大呂為商，太蔟為徵'
    check 错引不改谱 "$work/试本" 1 '圈推南角大 引求應商大' '后三题2/3' '还旧144/144'
    sed '4s/尺四工低合/尺四工合/' "$here/../影本旁证/太常四谱.txt" > "$chart_sample"
    check 低工混正工 "$work/四乐" 1 '曲2第15字建 还工低 旧工' '还旧141/144'
    sed '12d' "$page_sample" > "$work/缺行"
    page_sample="$work/缺行"
    check 少一句不得补 "$work/四乐" 2 '53左12'
)

check_shi_sheng() (
    mode=--四始辨声
    check 逐均辨声 "$original" 0 '445字5340圈，七声内5340，去商六声外0，与子行异0行' \
        '936/0/1380/1296/1056/336/336' '七声可列84，圈内实见72' '若把题数读成谱中每声皆用，判有差'
    cmp "$work/回单" "$here/验例/四始辨声回单.txt"
    change_row 2961 '四十八曲，八十四聲' '四十八曲，七十二聲'
    check 底题改实见 "$work/试本" 1 '底称48曲72声，影称48曲84声'
    change_row 2903 '故周一代之樂通不用商音' '故周一代之樂通不用角音'
    check 新说换禁声 "$work/试本" 2 '新说去商'
    chart_sample="$here/../影本旁证/外五对读.txt"
    src="$here/../影本旁证/四始续谱.txt"
    page_sample="$work/续"
    sed '164s/應黃大太夾/應黃太太夾/' "$src" > "$page_sample"
    check 其酉另读 "$original" 1 '第119字其 酉行原太还仲 子姑 去商六声内0' '七声内5339，去商六声外1，与子行异1行'
    sed '5s/姑仲蕤林夷南無應黃大太夾/太夾姑仲蕤林夷南無應黃大/' "$src" > "$page_sample"
    check 整列换商仍轮转 "$original" 1 '七声内5340，去商六声外12，与子行异0行' '七声可列84，圈内实见84' '若把题数读成谱中每声皆用，判合'
    sed '5s/仲蕤/太蕤/' "$src" > "$page_sample"
    check 律外只改丑行 "$original" 1 '第2字王 丑行原太还大 子姑' '与子行异1行'
    sed '5s/姑仲/甲仲/' "$src" > "$page_sample"
    check 圈字缺读 "$original" 2 '四始律字'
    sed '5s/姑仲/仲/' "$src" > "$page_sample"
    check 续页缺圈 "$original" 2 '缺读'
)
check_shi_jiao() (
    mode=--四始落脚
    check 四始句读 "$original" 0 '宮角羽徵 推黃姑南林，二章首「亹亹文王」十二均整句同12/12' \
        '子行逗脚54/54，句脚54/54。十二行逗脚648/648，句脚648/648。去各章末字后1104/1104'
    cmp "$work/回单" "$here/验例/四始落脚回单.txt"
    change_row 2903 '其第二字當用角' '其第二字當用徵'
    check 只改四音中一音 "$work/试本" 1 '宮徵羽徵 推黃林南林' '十二均整句同0/12' '去各章末字后1104/1104'
    change_row 2735 '或宮或徵' '或宮或角'
    check 改题记所协 "$work/试本" 1 '题脚本黃协姑，题记合0' '文王·1》第1句文王在上， 子行原林还林，题脚黃姑之外'
    src="$here/../影本旁证/外五对读.txt"
    chart_sample="$work/旁"
    sed '105s/在上，/在，上/' "$src" > "$chart_sample"
    check 字同逗移 "$original" 1 '第1句文王在， 子行原南还南' '子行逗脚53/54，句脚54/54' '去各章末字后1092/1104'
    sed '105s/文王在上/文王在下/' "$src" > "$chart_sample"
    check 诗影异字 "$original" 2 '停借标点' '诗影不齐'
    sed '105s/，/。/' "$src" > "$chart_sample"
    check 句逗错接 "$original" 2 '缺读'
    chart_sample="$src"
    page_sample="$work/续"
    sed '7s/夾姑仲/夾仲仲/' "$here/../影本旁证/四始续谱.txt" > "$page_sample"
    check 只动酉行逗脚 "$original" 1 '酉行原仲还夷' '十二行逗脚647/648' '去各章末字后1103/1104'
    sed '233s/林夷$/林南/' "$src" > "$work/末"
    chart_sample="$work/末"
    page_sample=
    check 末章亥行换尾 "$original" 1 '清廟·1》第8句無射於人斯。 亥行' '句脚647/648' '去各章末字后1104/1104'
)
check_sanlan() (
    mode=--三栏还律
    check 三栏还率 "$original" 2 '夷則 据17格 [4133/6561,63/100)' '南呂 据18格 [2973/5000,120409/202500) 下夏尺/9/长 上斜黍/9/外' '三栏还律　读287/288，正半合界12/12，卷一入界12/12'
    cmp "$work/回单" "$here/验例/三栏还律回单.txt"
    change_row 1410 '六嫠九毫' '六釐九毫'
    check 补读一字 "$work/试本" 0 '夷則 据18格' '三栏还律　读288/288，正半合界12/12，卷一入界12/12'
    change_row 100 '四千三百一十二' '四千九百九十九'
    check 上界前一码 "$work/试本" 2 '十亿候选943840000至943874999 共35000 卷一943874999 入界1'
    change_row 100 '四千三百一十二' '五千'
    check 少三圈不补值 "$work/试本" 2 '横黍所用正律表缺读'
    change_row 100 '四千三百一十二' '五千○○○'
    check 恰触开界 "$work/试本" 1 '十亿候选943840000至943874999 共35000 卷一943875000 入界0' '正半合界12/12，卷一入界11/12'
    change '△內徑二分八厘六毫二分七厘八毫' '△內徑二分八厘五毫二分七厘八毫'
    check 内径减毫 "$work/试本" 1 '上纵十/0/内 相容0' '正半合界11/12，卷一入界11/12'
)

check_bianyu() (
    mode=--六尺辨余
    check 三栏八法 "$original" 2 '长外内弃弃弃 据287格 相容12/12' '长外内舍弃弃 据287格 相容9/12' '舍弃弃 黃鍾 相离 下纵十/0/外=65610000/65610000 上纵九/12/长=13122/13122' '长外内舍舍舍 据287格 相容0/12' '六尺辨余　八法通行1，全弃通行1'
    cmp "$work/回单" "$here/验例/六尺辨余回单.txt"
    change_row 1410 '六嫠九毫' '六釐九毫'
    check 补读后辨余 "$work/试本" 0 '长外内弃弃弃 据288格 相容12/12' '六尺辨余　八法通行1，全弃通行1'
    change_row 1386 '四寸四分四厘四毫' '四寸四分四厘五毫'
    check 九进半毫进一 "$work/试本" 1 '纵黍半律黃鍾　商 3280 毫，余 1000000000/2000000000 毫，刊 3281 毫' '长外内弃弃弃 据287格 相容11/12' '六尺辨余　八法通行0，全弃通行0'
    change_row 1386 '四寸四分四厘四毫' '四寸四分四厘九毫'
    check 九进不得刻九 "$work/试本" 2 '刊长字位超出本尺进位'
)

check_gelan() (
    mode=--隔栏还管
    check 三栏轮遮 "$original" 2 '遮长 夷則 据12格' '斜黍正律夷則长 候选5668至5673毫 刊缺读' '遮长 唯一0 多值95 缺读1 越界0 无交0' '斜黍正律南呂外 候选346至347毫 刊346' '遮外 唯一95 多值1 缺读0 越界0 无交0' '遮内 唯一96 多值0 缺读0 越界0 无交0' '隔栏还管　遮288格 唯一191 多值96 缺读1 越界0 无交0'
    cmp "$work/回单" "$here/验例/隔栏还管回单.txt"
    change_row 1410 '六嫠九毫' '六釐九毫'
    check 补读仍留六值 "$work/试本" 0 '斜黍正律夷則长 候选5668至5673毫 刊5669' '隔栏还管　遮288格 唯一191 多值97 缺读0 越界0 无交0'
    change '姑洗長七寸九分三厘七毫三分三厘七毫' '姑洗長七寸九分三厘七毫三分三厘八毫'
    check 隔外栏验跨尺续数 "$work/试本" 1 '遮外 無射 据12格' '斜黍正律無射外 候选337至337毫 刊338越界' '遮外 唯一94 多值1 缺读0 越界1 无交0'
    change '△內徑二分八厘六毫二分七厘八毫' '△內徑二分八厘五毫二分七厘八毫'
    check 遮内不借内 "$work/试本" 1 '遮内 黃鍾 据24格' '纵十正律黃鍾内 候选286至286毫 刊285越界' '遮内 唯一95 多值0 缺读0 越界1 无交0'
)

check_zhengchi() (
    mode=--整尺还管
    check 整尺轮遮 "$original" 2 '遮斜黍 夷則 据15格 下纵九/8/长=4133/6561 上纵十/8/长=5103/8100 相容1' '斜黍正律夷則长 候选5669至5669毫 刊缺读' '周尺正律黃鍾长 候选12500至12501毫 刊12500' '整尺还管　遮288格 唯一263 多值24 缺读1 越界0 无交0'
    cmp "$work/回单" "$here/验例/整尺还管回单.txt"
    change_row 1410 '六嫠九毫' '六釐九毫'
    check 补字只增一独值 "$work/试本" 0 '斜黍正律夷則长 候选5669至5669毫 刊5669' '整尺还管　遮288格 唯一264 多值24 缺读0 越界0 无交0'
    change_row 1410 '六嫠九毫' '六厘八毫'
    check 减毫仍从五尺定界 "$work/试本" 1 '遮斜黍 夷則 据15格 下纵九/8/长=4133/6561 上纵十/8/长=5103/8100 相容1' '斜黍正律夷則长 候选5669至5669毫 刊5668越界'
    change_row 1410 '六嫠九毫' '七厘'
    check 加毫恰逢开端 "$work/试本" 1 '遮斜黍 夷則 据15格 下纵九/8/长=4133/6561 上纵十/8/长=5103/8100 相容1' '斜黍正律夷則长 候选5669至5669毫 刊5670越界' '夏尺正律夷則长 据栏相离'
)

check_quwei() (
    mode=--六尺取位
    check 逐位比较 "$original" 2 '取4位 分母10000 有候选5/12 弃入5/12 舍入5/12' '取5位 分母100000 有候选12/12 弃入12/12 舍入10/12' '5位 太蔟 分歧 夏尺通长刊8908毫 弃8908余90000/100000 舍8909余0/100000' '5位 夾鍾 分歧 夏尺通长刊8408毫 弃8408余90000/100000 舍8409余0/100000' '取6位 分母1000000 有候选12/12 弃入12/12 舍入12/12' '首次十二律齐入 候选5位 弃5位 舍6位'
    cmp "$work/回单" "$here/验例/六尺取位回单.txt"
    change_row 1410 '六嫠九毫' '六釐九毫'
    check 补读后位数 "$work/试本" 0 '原格缺读0' '首次十二律齐入 候选5位 弃5位 舍6位'
    change_row 102 '八千七百一十八' '四千九百九十九'
    check 余差半前一码 "$work/试本" 2 '5位 太蔟 候选89089至89089 商89089余499900000/1000000000 弃89089入1 舍89089入1' '取5位 分母100000 有候选12/12 弃入12/12 舍入11/12'
    change_row 102 '八千七百一十八' '五千○○○'
    check 恰半进一 "$work/试本" 2 '5位 太蔟 候选89089至89089 商89089余500000000/1000000000 弃89089入1 舍89090入0'
    change_row 100 '四千三百一十二' '五千○○○'
    check 五位可容九位失合 "$work/试本" 1 '取5位 分母100000 有候选12/12 弃入12/12' '9位 大呂 候选943840000至943874999 商943875000余0/1000000000 弃943875000入0 舍943875000入0' '取9位 分母1000000000 有候选12/12 弃入11/12 舍入11/12'
)

check_fama() (
    mode=--法马还准
    check 前十二配后九 "$original" 0 '档1配13 每龠古1200余0/4 今1200余0/100 时重600余0/2半厘' '档12配21 每龠古1200余0/768 今1200余0/19200 时重600余0/32半厘' '整且同首 古108/108 今108/108 重108/108' '两秤分数同108/108 三商无余108/108'
    cmp "$work/回单" "$here/验例/法马还准回单.txt"
    change_row 2376 '三百黍' '四百黍'
    check 同错不同首 "$work/试本" 1 '档3配13 每龠古1600余0/12 今1600余0/300' '整且同首 古99/108 今99/108 重108/108' '两秤分数同108/108 三商无余108/108'
    change_row 2376 '七分半' '一錢'
    check 单改时秤 "$work/试本" 1 '档3配13 每龠古1200余0/12 今900余0/400' '两秤分数同99/108 三商无余108/108'
    change_row 2386 '三十二龠' '三十一龠'
    check 末龠数损一 "$work/试本" 1 '时重619余11/31半厘' '整且同首 古96/108 今96/108 重96/108' '两秤分数同108/108 三商无余96/108'
    change_row 2340 '千二百粒' '千三百粒'
    check 移准不改推数 "$work/试本" 1 '首配还龠 古1200粒 今1200粒 重600半厘' '一龠1300粒 选1200 重取1200'
    change_row 2382 '千二百黍' '千百黍'
    check 空百位 "$work/试本" 2 '缺读'
)

check_jinliang() (
    mode=--斤两通铢
    check 通分全程 "$original" 0 '1斤1两1铢 通409铢 配档40900粒 时20450半厘 古求今20450余0/240 今求古409余0/12000 合5/5' '1斤15两23铢 通767铢 配档76700粒 时38350半厘' '斤两铢俱有345例 题768 粒768 古求今768 今求古768 黍准768 首差-1'
    cmp "$work/回单" "$here/验例/斤两通铢回单.txt"
    change_row 2376 '一百黍之重，為今之二分半' '一百黍之重，為今之三分'
    check 一铢错带六十四档 "$work/试本" 1 '0斤0两1铢 通1铢 配档100粒 时60半厘 古求今50余0/240 今求古1余2400/12000' '题768 粒768 古求今704 今求古704 黍准704 首差1'
    change_row 2386 '半斤：十六龠' '半斤：十五龠'
    check 半斤缺一龠 "$work/试本" 1 '题768 粒384 古求今768 今求古768 黍准384 首差192'
    change_row 2368 '置古求今，六乘十除' '置古求今，三乘五除'
    check 同值异术 "$work/试本" 1 '今求古10乘6除 古求今3乘5除 对一古两1200半厘 有差' '题768 粒768 古求今768 今求古768 黍准768 首差-1'
    change_row 2368 '兩下帶銖' '兩下帶累'
    check 通分异文 "$work/试本" 2 '斤下帶兩，兩下帶銖' '缺读'
)

check_zeshu() (
    mode=--择黍入式
    check 定样筛选 "$original" 0 '除秠1稃2粒 定样1黍1孔 纵长1/81尺 横广1/100尺 长广比100/81' '试 孔鬆 管适满 重600半厘 首判孔小' '试 孔緊 管有餘 重600半厘 首判管大' '试 孔緊 管适满 重599半厘 首判轻待核' '试 孔緊 管适满 重600半厘 首判合式' '试 孔緊 管适满 重601半厘 首判重待核' '试列27 孔止18 管止6 复称待核2 合式1 未称实黍'
    cmp "$work/回单" "$here/验例/择黍入式回单.txt"
    change_row 2324 '一稃二粒' '一稃三粒'
    check 秠除错数 "$work/试本" 1 '除秠1稃3粒' '式有差，暂不试选'
    change_row 2324 '九分為寸，九寸為尺' '十分為寸，九寸為尺'
    check 纵黍九十 "$work/试本" 1 '纵 每寸10分 每尺9寸 共90分 对黄钟9寸81分 有差'
    change_row 2360 '長依縱黍尺之一分' '長依縱黍尺之二分'
    check 两尺不可错取 "$work/试本" 1 '纵长2/81尺 横广1/100尺 长广比200/81'
    change_row 2360 '不足者名為小，有餘者名為大' '不足者名為大，有餘者名為小'
    check 满欠倒置 "$work/试本" 1 '管不足大 有余小' '式有差，暂不试选'
    change_row 2360 '定須以重三錢為準' '定須以重四錢為準'
    check 再准不可覆盖初称 "$work/试本" 1 '初600半厘 准800半厘'
    change_row 2360 '觀其鬆緊。緊者合格式，可用也。' '觀其鬆緊。'
    check 缺孔试 "$work/试本" 2 '緊者合格式' '缺读'
)

check_youqi() (
    mode=--有奇还龠
    check 遮一据三 "$original" 0 '一龠下界鬴的1571348/1600 上界鬴的1571349/1600 两开有交1' '候选1571340至1571359 刊1571348 入1' '共625000000 得982092751647982 置982092751647982 入2/2' '只取整龠1571200 少148立方分' '有奇互推 含刊4/4 唯一3/4 卷三独定4/4'
    cmp "$work/回单" "$here/验例/有奇还龠回单.txt"
    change_row 2340 '一百五十七萬一千三百四十八' '一百五十七萬一千三百四十九'
    check 四容相合卷三排出 "$work/试本" 1 '两开有交1' '入0/2' '含刊4/4 唯一3/4 卷三独定3/4'
    change_row 2340 '七萬八千五百六十七' '七萬八千五百六十八'
    check 豆鬴无交 "$work/试本" 1 '两开有交0' '遮升 余三器无交'
    change_row 844 '九百八十二忽' '九百八十三忽'
    check 同在界内两载不合 "$work/试本" 1 '得982092751647983 置982092751647982 入2/2' '卷三独定4/4'
    change_row 844 '○九十二厘' '九十二厘'
    check 圈位不可吞 "$work/试本" 2 '立方分三位组或位后占圈缺读'
    change_row 2340 '二十龠' '十九龠'
    check 升龠率移 "$work/试本" 1 '两开有交0' '下界鬴的1571348/1520' '候选1033至1033 刊982 入0' '卷三独定1/4'
)

check_siqi() (
    mode=--四器相参
    check 卷末相参 "$original" 0 '相参之说 器4 亡3 存1 推3' '正积平方乘1036800' '量取四容交界 积界1571348/1600至1571349/1600' '另取一升19641分有奇 除20 整部所得982余1 对龠刊982' '正长横黍整分 律100 度100 量100 衡借量100 纵另计81' '截码982092751647982 近码982092751647983' '推982092751647982 得982092751647982合 置982092751647982合'
    cmp "$work/回单" "$here/验例/四器相参回单.txt"
    change_row 844 '九百八十二忽' '九百八十三忽'
    check 整分同末忽异 "$work/试本" 1 '律100 度100 量100 衡借量100' '得982092751647983有差 置982092751647982合'
    change_row 2340 '一百五十七萬一千三百四十八' '一百五十七萬一千三百四十九'
    check 增鬴一分无整长 "$work/试本" 1 '量取四容交界 积界1571349/1600至1571350/1600' '无整分解' '下列零表示未能定长' '律100 度100 量0 衡借量100'
    change_row 2360 '定須以重三錢' '定須以重四錢'
    check 不借重定容 "$work/试本" 1 '初600准800半厘' '称量条件未齐，衡不借量' '律100 度100 量100 衡借量0'
    change_row 2348 '九百八十二分有奇' '九百八十三分有奇'
    check 升下还龠有差 "$work/试本" 1 '整部所得982余1 对龠刊983' '升龠相违，衡不借量'
    change_row 740 '一百六十二除之' '一百六十三除之'
    check 径求幂异率 "$work/试本" 1 '幂乘100除163' '书率相违，止于取法'
    change_row 2392 '苟其一存' '苟其二存'
    check 改存数 "$work/试本" 1 '相参之说 器4 亡3 存2 推3' '律100 度100 量100 衡借量100'
    change_row 2394 '古法由律累黍以生尺' '古法由律累黍'
    check 缺按语 "$work/试本" 2 '古法由律累黍以生尺' '缺读'
)

check_jiushi() (
    mode=--九十黍辨
    check 三尺同读 "$original" 0 '内五 纵8寸1分按十得81 纵9寸按9得81 斜9寸' '内一 斜9寸每寸10分 得90 对题90 对内五9寸' '每分40/3 乘90 得1200余0/3' '纵 全81分 试90分 比10/9 过长 每分均400/27黍 与蔡率同0' '横 全100分 试90分 比9/10 过短 每分均12黍 与蔡率同0' '斜 全90分 试90分 比1 合长 每分均40/3黍 与蔡率同1'
    cmp "$work/回单" "$here/验例/九十黍辨回单.txt"
    change_row 2324 '昔人誤謂九寸乃九十分' '昔人誤謂九寸乃八十一分'
    check 换作纵数 "$work/试本" 1 '纵 全81分 试81分 比1 合长' '斜 全90分 试81分 比9/10 过短'
    change_row 2324 '昔人誤謂九寸乃九十分' '昔人誤謂九寸乃一百分'
    check 换作横数 "$work/试本" 1 '横 全100分 试100分 比1 合长' '斜 全90分 试100分 比10/9 过长'
    change_row 1366 '△正律黃鍾長九寸' '△正律黃鍾長八寸'
    check 次纵失一寸 "$work/试本" 1 '纵8寸1分按十得81 纵8寸按9得72 斜9寸'
    change_row 2410 '十三黍又三分黍之一' '十三黍又七分黍之一'
    check 有余仍留 "$work/试本" 1 '每分92/7 乘90 得1182余6/7 载1200' '比1 合长 每分均40/3黍 与蔡率同0'
    change_row 1406 '用斜黍尺' '用縱黍尺'
    check 三题不得混读 "$work/试本" 2 '用斜黍尺' '缺读'
)

check_daqian() (
    mode=--大泉异尺
    check 两处交读 "$original" 0 '汉10/90得1/9 宋9/81得1/9' '丁引一分对汉分5/6 货泉一径对黄钟5/54' '丁引108余0/10分' '丁引一分对黄钟1/108 同黄帝宋或汉分0/2'
    cmp "$work/回单" "$here/验例/大泉异尺回单.txt"
    change_row 2404 '重十二銖，徑一寸二分' '重十二銖，徑一寸'
    check 强同两径 "$work/试本" 1 '径比1' '丁引90余0/10分' '同黄帝宋或汉分1/2'
    change_row 2314 '漢尺以大泉之徑為十分' '漢尺以大泉之徑為十一分'
    check 非整还尺 "$work/试本" 1 '汉11/90得11/90 宋9/81得1/9' '丁引98余2/11分'
    change_row 2404 '貨泉，重五銖' '貨泉，重六銖'
    check 重移径仍同 "$work/试本" 1 '货泉6铢径10分 径比6/5' '货泉一径对黄钟5/54'
    change_row 2404 '貨泉，重五銖，徑一寸' '貨泉，重五銖，徑'
    check 缺货泉径 "$work/试本" 2 '缺读'
)

check_cailichi() (
    mode=--蔡李还尺
    check 两尺试接 "$original" 0 '去1寸留9寸 两面同段 歆90分 蔡81分' '蔡寸5/54 李寸10/81 蔡黄5/6 李黄10/9 蔡李寸比3/4 管比3/4' '蔡4寸占古黄10/27 李3寸占古黄10/27' '蔡李长比误作27/40'
    cmp "$work/回单" "$here/验例/蔡李还尺回单.txt"
    change_row 2404 '重十二銖，徑一寸二分' '重十二銖，徑一寸'
    check 丁引尺混汉尺 "$work/试本" 1 '蔡寸1/9 李寸10/81 蔡黄1 李黄10/9 蔡李寸比9/10 管比9/10'
    change_row 2430 '止用九寸' '止用八寸'
    check 改背面留段 "$work/试本" 1 '歆80分 蔡72分' '蔡李寸比3/4 管比3/4'
    change_row 2444 '黃鍾長九寸' '黃鍾長八寸'
    check 李表不等长 "$work/试本" 1 '李表10进8寸 内五李9寸' '蔡李寸比3/4 管比27/32'
    change_row 2418 '度用貨泉尺' '度用太府尺'
    check 不得互换尺名 "$work/试本" 2 '度用貨泉尺' '缺读'
)

check_cailige() (
    mode=--蔡李隔律
    check 五律首差 "$original" 1 '揭吹验 差5律 黃鍾至仲呂差5 夾鍾至夷則差5' '蔡黃鍾对李仲呂 乘1归本表 弃675余0/4 舍675 李666弱 差36/4厘 半厘与注合0' '蔡夾鍾对李夷則 乘1归本表 弃561余22716/26244 舍562 李562弱 差-3528/26244厘 半厘与注合1' '上移5 跨周5 弃合9/12 舍合11/12 半厘与注合11/12 首差黃鍾'
    cmp "$work/回单" "$here/验例/蔡李隔律回单.txt"
    change_row 2448 '夷則長五寸六分小分二弱' '夷則長五寸六分小分二強'
    check 只转强弱 "$work/试本" 1 '舍562 李562強 差-3528/26244厘 半厘与注合0' '舍合11/12 半厘与注合10/12'
    change_row 2452 '果差五律' '果差四律'
    check 换差数 "$work/试本" 1 '差4律 黃鍾至仲呂差5 夾鍾至夷則差5' '上移4 跨周4'
    change_row 2314 '漢尺以大泉之徑為十分' '漢尺以大泉之徑為九分'
    check 断试接 "$work/试本" 1 '两尺试接有差，未移表'
    change_row 2450 '仲呂長六寸六分小分六弱' '仲呂長六寸六分小分六'
    check 不吞强弱 "$work/试本" 2 '强弱字缺读'
)

check_gefan() (
    mode=--隔律反求
    check 十二移位 "$original" 0 '移0 三点得1比 过点最多12/12 并1 首比1 首差无' '移5 三点得1比 过点最多11/12 并1 首比3/4 首差黃鍾' '移7 三点得2比 过点最多11/12 并1 首比2/3 首差仲呂' '非零移位过点最多11/12 同高2路 未过点至多9' '按吹验移5 过点首比3/4 并1 合11/12 首差黃鍾'
    cmp "$work/回单" "$here/验例/隔律反求回单.txt"
    change_row 2404 '重十二銖，徑一寸二分' '重十二銖，徑一寸'
    check 不借钱径 "$work/试本" 0 '按吹验移5 过点首比3/4'
    cmp "$work/回单" "$here/验例/隔律反求回单.txt"
    change_row 2452 '果差五律' '果差七律'
    check 同高未必合引 "$work/试本" 1 '揭吹验 差7律 黃鍾至仲呂差5 夾鍾至夷則差5' '按吹验移7 过点首比2/3 并1 合11/12 首差仲呂'
    change_row 2444 '太蔟長八寸' '太蔟長七寸'
    check 动一无注点 "$work/试本" 1 '移0 三点得2比 过点最多11/12' '移5 三点得2比'
    change_row 2452 '蔡之夾鍾，李之夷則也' '蔡之夾鍾，李之夷則'
    check 缺吹验句 "$work/试本" 2 '未看吹验' '缺读'
)

check_zhonglv() (
    mode=--仲吕余差
    check 两路还黄 "$original" 0 '卷四黃鍾 刊率177147 寸法19683' '卷四仲呂 刊率131072 寸法19683 连生131072/177147 合1' '表内相生11/11 末步试续 共下5上7 连乘524288/531441 以仲吕上生还黄524288/531441 离一尚欠7153/531441' '弃665余18005/19683 舍666 李666弱 足数减刊-1678/19683厘' '逆上生675厘 减仲吕足数178825/19683厘 与十二步所欠交乘相等1'
    cmp "$work/回单" "$here/验例/仲吕余差回单.txt"
    change_row 1314 '十三萬一千○七十二' '十三萬一千○七十三'
    check 末率多一 "$work/试本" 1 '刊率131073' '表内相生10/11' '与十二步所欠交乘相等0'
    change_row 2450 '小分六弱' '小分六強'
    check 强弱反转 "$work/试本" 1 '舍666 李666強 足数减刊-1678/19683厘' '与十二步所欠交乘相等1'
    change_row 1108 '故用四因三歸' '故用五因三歸'
    check 逆率异文 "$work/试本" 1 '古法 下2/3 上5/3' '上下生原数有差'
    change_row 1296 '十一萬○五百九十二' '十一萬五百九十二'
    check 缺千位圈 "$work/试本" 2 '缺读'
)

check_zhubiao() (
    mode=--朱表旁校
    check 三路近位 "$original" 0 '蔡黄对古 长比5/6 近夾鍾 位3' '李黄对古 长比10/9 近無射倍 位-2' '蔡黄对李 长比3/4 近仲呂 位5 表减试-3385848/4000000000' '内五蔡3名3 李-2名-2 外一相差5 近位相减5 直接比长近位5'
    cmp "$work/回单" "$here/验例/朱表旁校回单.txt"
    change_row 102 '八億四千○八十九萬六千四百一十五' '八億八千○八十九萬六千四百一十五'
    check 最近律随率移动 "$work/试本" 1 '蔡黄对古 长比5/6 近姑洗 位4' '内五蔡3名3 李-2名-2 外一相差5 近位相减6 直接比长近位5'
    change_row 102 '七億四千九百一十五萬三千五百三十八' '七億四千九百一十五萬三千五百三十九'
    check 一末位只动差值 "$work/试本" 0 '长比3/4 近仲呂 位5 表减试-3385844/4000000000'
    change_row 1556 '聲比古黃鍾低二律' '聲比古黃鍾低一律'
    check 不随载数走 "$work/试本" 1 '李黄对古 长比10/9 近無射倍 位-2' '李-1名-2'
    change_row 1554 '依此尺法造律吹之' '依此尺法造律'
    check 缺吹律引 "$work/试本" 2 '长比3/4 近仲呂 位5' '缺读'
)

check_wuli_zhu() (
    mode=--舞礼引注
    check 引注互还 "$original" 0 '取1/5 推6寸 注6寸 逆得3尺' '正逆交乘30对30 同1 原数字合1'
    cmp "$work/回单" "$here/验例/舞礼引注回单.txt"
    change_row 2276 '《注》云：「首六寸' '《注》云：「首七寸'
    check 只改注 "$work/试本" 1 '推6寸 注7寸 逆得7/2尺' '正逆交乘30对35 同0'
    change_row 2276 '五分其長，以其一' '五十一分其長，以其十'
    check 舍同仍差 "$work/试本" 1 '推100/17寸' '弃5余45/51 舍6 正逆交乘300对306 同0'
    change_row 2276 '五分其長，以其一' '十分其長，以其二'
    check 等比异字 "$work/试本" 1 '取2/10 推6寸' '同1 原数字合0'
    change_row 2276 '《注》云：「首六寸' '《注》云：「首寸'
    check 无注数 "$work/试本" 2 '缺读'
)
check_wuli_fen() (
    mode=--舞礼分数
    check 两次分数 "$original" 0 '得90/7 次去2/5 存3/5 得54/7' '后弃7余50/70 舍8 试先舍再乘39/5 后舍8' '和45 还全1 原数字合1 两广无刊数'
    cmp "$work/回单" "$here/验例/舞礼分数回单.txt"
    change_row 2276 '五分上廣，去其二' '五分上廣，去其三'
    check 去非取 "$work/试本" 1 '存2/5 得36/7' '还全1 原数字合0'
    change_row 2276 '二在上，三在下' '三在上，二在下'
    check 倒序仍还全 "$work/试本" 1 '和45 还全1 原数字合0'
    change_row 2276 '二在上，三在下' '二在上，二在下'
    check 两份不尽 "$work/试本" 1 '和36 还全0'
    change_row 2276 '《注》云：「首六寸' '《注》云：「首寸'
    check 不取前注 "$work/试本" 0 '得54/7'
    cmp "$work/回单" "$here/验例/舞礼分数回单.txt"
    change_row 2276 '柯有半，是謂磬折' '柯，是謂磬折'
    check 不补半字 "$work/试本" 2 '缺读'
)
check_zhaiyu() (
    mode=--翟羽两说
    check 两说分存 "$original" 0 '序合9/9' '翟在7 四方载4' '龙口3尺3茎 龙项5尺5层' '引舞另列4种'
    cmp "$work/回单" "$here/验例/翟羽两说回单.txt"
    change_row 2280 '七曰山雉' '六曰山雉'
    check 同名重号 "$work/试本" 1 '序合8/9' '翟在6'
    change_row 2280 '東方曰鵑，北方曰鵗' '東方曰鵗，北方曰鵑'
    check 对换方名 "$work/试本" 1 '東鵗北鵑'
    change_row 2280 '下垂雉羽五層' '下垂雉羽三層'
    check 端数各读 "$work/试本" 1 '龙口3尺3茎 龙项5尺3层'
    change_row 2280 '或用彩羽之旌，' ''
    check 少一引舞 "$work/试本" 1 '引舞另列3种'
    change_row 2280 '中植翟尾三莖' '中植翟尾三層'
    check 不混茎层 "$work/试本" 2 '莖，是一說也' '缺读'
)
check_yueyin() (
    mode=--羽籥三引
    check 三引同位 "$original" 0 '三引左右合3/3 原字合3/3' '勺13与十有三得13' '大夏三载20、20、20 始仕40'
    cmp "$work/回单" "$here/验例/羽籥三引回单.txt"
    change_row 3167 '左手執龠，右手秉翟' '左手執籥，右手秉翟'
    check 字同反丢原载 "$work/试本" 1 '三引左右合3/3 原字合2/3'
    change_row 2280 '左手執籥，右手秉翟' '右手執籥，左手秉翟'
    check 颠倒一引 "$work/试本" 1 '内九「右手執籥，左手秉翟」 同义位0' '三引左右合2/3'
    change_row 3167 '皆左手龠，右手翟' '皆右手龠，左手翟'
    check 引文不代按语 "$work/试本" 1 '三引左右合3/3 原字合3/3 朱按「右手龠，左手翟」'
    change_row 3173 '十有三年學樂' '十有四年學樂'
    check 十有四 "$work/试本" 1 '勺13与十有四得14'
    change_row 1966 '二十歲舞《大夏》' '十九歲舞《大夏》'
    check 大夏独改 "$work/试本" 1 '大夏三载19、20、20'
    change_row 3173 '十有三年學樂' '十有年學樂'
    check 不补个位 "$work/试本" 2 '十有几' '缺读'
)
check_yuexuan() (
    mode=--乐悬舞佾
    check 内外四等 "$original" 0 '注64人 开方8余0' '四等县悬4/4 逆开佾数4/4 外九正推1'
    cmp "$work/回单" "$here/验例/乐悬舞佾回单.txt"
    change_row 2284 '大夫判，士特' '大夫特，士判'
    check 孤改内县 "$work/试本" 1 '大夫 縣特 懸判' '四等县悬2/4 逆开佾数4/4 外九正推1'
    change_row 2284 '諸侯六，大夫四' '諸侯四，大夫四'
    check 内佾独异 "$work/试本" 1 '内4外6引6 注36人 开方6余0 佾同0' '逆开佾数3/4 外九正推1'
    change_row 3171 '八八六十四人' '八八六十五人'
    check 开方有余 "$work/试本" 1 '注65人 开方8余1 佾同0' '逆开佾数3/4 外九正推0'
    change_row 3171 '六六三十六人' '六五三十六人'
    check 乘数有差 "$work/试本" 1 '引注諸侯用6，6×5得30，载36人，合0' '逆开佾数4/4 外九正推0'
    change_row 3173 '語樂懸之等' '語樂縣之等'
    check 保留原题 "$work/试本" 2 '語樂懸之等' '缺读'
)
check_bayin() (
    mode=--八音递增
    check 八音四等 "$original" 0 '内八题竹匏土 内九题絲金石革木' '两列去重合题8/8' '庶人 各1 舞1人' '士 各2 舞2佾' '逐等合4/4'
    cmp "$work/回单" "$here/验例/八音递增回单.txt"
    change_row 2284 '舞用一人，庶人' '舞用一佾，庶人'
    check 人佾不可换 "$work/试本" 1 '庶人 各1 舞1佾' '逐等合3/4'
    change_row 2284 '絲竹匏土諸器各一' '絲竹匏木諸器各一'
    check 两处重木 "$work/试本" 1 '递增絲竹匏木得4 两列去重合题7/8'
    change_row 2256 '木音之屬總序' '金音之屬總序'
    check 只动总序 "$work/试本" 1 '内九题絲金石革金' '两列去重合题7/8'
    change_row 2284 '諸器各六，舞用六佾' '諸器各五，舞用六佾'
    check 递增独异 "$work/试本" 1 '諸侯 各5 舞6佾' '4类共20件' '逐等合3/4'
    change_row 3173 '共十六人，大夫製' '共十五人，大夫製'
    check 乡乐独异 "$work/试本" 1 '大夫 各4 舞4佾 对乡乐大夫 4列各4人 载15人 合0'
    change_row 2284 '四音不增外' '四音外'
    check 不增不可遗 "$work/试本" 2 '音不增外' '缺读'
)

check_yize() (
    mode=--夷则四数
    check 遮率后揭表 "$original" 0 '两夷全弃7个 加两夹全弃6个' '全舍7个' '四句各选弃舍 共11个' '两法都容2个|629960523|629960524|' '揭正表629960524 斜置629960524 在全弃1 全舍1 任取1' '斜夷截毫 5669余6447/10000 舍5670 正表直折 5669余644716/1000000 舍5670' '隐一单位得5669'
    cmp "$work/回单" "$here/验例/夷则四数回单.txt"
    change_row 140 '九十六萵○五百二十四' '九十六萬○五百二十五'
    check 横置明改不泄题 "$work/试本" 0 '两法都容2个|629960523|629960524|' '六萬○五百二十五」未读'
    change_row 1410 '六嫠九毫' '六釐九毫'
    check 换单位仍保数位 "$work/试本" 0 '六釐九毫」隐一单位得5669'
    change_row 1410 '六嫠九毫' '六嫠八毫'
    check 换末数仍查得 "$work/试本" 1 '隐一单位得5668'
    change_row 104 '九十六萬○五百二十四' '九十六萬○五百二十五'
    check 表改不改候选 "$work/试本" 1 '两法都容2个|629960523|629960524|' '揭正表629960525 斜置629960524 在全弃1 全舍0'
    change_row 242 '九十六萬○五百二十四' '九十六萬○五百二十三'
    check 两个可容也要对读 "$work/试本" 1 '两法都容2个|629960523|629960524|' '揭正表629960524 斜置629960523'
    change_row 242 '七微七纖' '八微七纖'
    check 夹钟无解 "$work/试本" 1 '两夷全弃7个 加两夹全弃0个' '四句各选弃舍 共0个'
    change_row 138 '六絲○五微二纖' '六絲五微二纖'
    check 漏圈不补位 "$work/试本" 2 '缺读'
)

check_yilai() (
    mode=--夷则四来
    check 四路独算 "$original" 0 '倍夷折正629960524余189487316/200000000 舍629960525' '刊62996052纤 弃62996052 舍62996053 核句1' '原629960525余42817825/529731547' '句与表4/4 逐句弃至刊纤4/4 比正表亿码 原弃3/4 原舍0/4 换起0/4 换除4/4 双换4/4'
    cmp "$work/回单" "$here/验例/夷则四来回单.txt"
    change_row 186 '五微二纖' '五微三纖'
    check 舍合仍查弃 "$work/试本" 1 '刊62996053纤 弃62996052 舍62996053 核句1' '逐句弃至刊纤3/4'
    change_row 186 '一千五百四十七除之' '一千五百四十八除之'
    check 换除末字 "$work/试本" 1 '除應鍾529731548' '句与表3/4'
    change_row 100 '三千○九十四億' '三千○九十六億'
    check 换倍除不动本句 "$work/试本" 1 '句与表3/4 逐句弃至刊纤4/4'
    change_row 104 '九十六萬○五百二十四' '九十六萬○五百二十五'
    check 正表改作取近 "$work/试本" 1 '舍629960525 正表629960525' '原弃1/4 原舍4/4 换起4/4 换除0/4 双换0/4'
    change_row 92 '七百萬○○三千' '七百萬○三千'
    check 倍表少一圈 "$work/试本" 2 '缺读'
)

check_huanlv() (
    mode=--四法换率
    check 横黍四十八步 "$original" 2 '四十八步 对亿30 37 24 48 对纤48 44 44 48' '句异1.9' '句异2.10' '句异3.6' '总诀重算合纤48/48 句异3 其中缺读1 另计折表异次0' '末除各余0 87668149000000000 62162558687668149 0' '缺读'
    cmp "$work/回单" "$here/验例/四法换率回单.txt"
    test "$(grep -c '合1111$' "$work/回单")" = 44
    test "$(grep -c '合1001$' "$work/回单")" = 4
    test "$(grep -c '^末除各余0 [1-9][0-9]* [1-9][0-9]* 0$' "$work/回单")" = 4
    change_row 140 '九十六萵○五百二十四' '九十六萬○五百二十四'
    check 只试一处 "$work/试本" 1 '句异2 其中缺读0' '句异2.10' '句异3.6'
    cp "$work/试本" "$work/一"
    original="$work/一"
    change_row 166 '得太蔟。太族長' '得太蔟。太蔟長'
    cp "$work/试本" "$work/二"
    original="$work/二"
    change_row 182 '五億二千九百七十三萬一千四十七除之' '五億二千九百七十三萬一千五百四十七除之'
    cp "$work/试本" "$work/三"
    original="$work/三"
    check 三处依影 "$original" 0 '四十八步 对亿30 37 24 48 对纤48 44 44 48' '总诀重算合纤48/48 句异0 其中缺读0 另计折表异次0'
    change_row 138 '六絲○五微二纖' '六絲○五微三纖'
    check 四路都查刊纤 "$work/试本" 1 '刊62996053纤 合0000' '对纤47 43 43 47' '总诀重算合纤47/48 句异0'
    change_row 100 '三千○九十四億' '三千○九十六億'
    check 长表偏一不改短表 "$work/试本" 1 '折表有差 應鍾 长折529731548 正表529731547' '总诀重算合纤48/48 句异0 其中缺读0 另计折表异次5'
    change '黃鍾半律長五寸' '黃鍾半律長六寸'
    check 半律另行读 "$work/试本" 1 '刊60000000纤 合0000' '对纤47 44 44 47'
    change_row 92 '七百萬○○三千' '七百萬○三千'
    check 倍表失圈 "$work/试本" 2 '缺读'
)

check_zhukuan() (
    mode=--四法逐宽
    check 九宽两取 "$original" 2 '多留0位 折母200000000 对亿弃30舍34 对纤弃48舍48' '多留1位 折母20000000 对亿弃44舍47 对纤弃48舍48' '弃差在 1.4 3.4 4.4 4.8' '对正表四十八步皆同的加位 弃[2][3][4][5][6][7][8] 舍[2][3][4][5][6][7][8]' '总诀合纤48 句异3 其中缺读1 折表异次0'
    cmp "$work/回单" "$here/验例/四法逐宽回单.txt"
    test "$(grep -c '对纤弃48舍48 四末两路尽除8/8$' "$work/回单")" = 9
    grep -Fx '舍差在 1.4' "$work/回单" >/dev/null
    change_row 140 '九十六萵○五百二十四' '九十六萬○五百二十四'
    cp "$work/试本" "$work/一"
    original="$work/一"
    change_row 166 '得太蔟。太族長' '得太蔟。太蔟長'
    cp "$work/试本" "$work/二"
    original="$work/二"
    change_row 182 '五億二千九百七十三萬一千四十七除之' '五億二千九百七十三萬一千五百四十七除之'
    cp "$work/试本" "$work/三"
    original="$work/三"
    check 依影合句 "$original" 0 '总诀合纤48 句异0 其中缺读0 折表异次0'
    grep -E '^(多留|弃差在|舍差在|对正表)' "$here/验例/四法逐宽回单.txt" > "$work/九宽原"
    grep -E '^(多留|弃差在|舍差在|对正表)' "$work/回单" > "$work/九宽影"
    cmp "$work/九宽原" "$work/九宽影"
    change_row 138 '六絲○五微二纖' '六絲○五微三纖'
    check 改纤不改亿 "$work/试本" 1 '多留1位 折母20000000 对亿弃44舍47 对纤弃47舍47' '对正表四十八步皆同的加位 弃[2][3][4][5][6][7][8] 舍[2][3][4][5][6][7][8]' '总诀合纤47 句异0 其中缺读0'
    test "$(grep -c '对纤弃47舍47 四末两路尽除8/8$' "$work/回单")" = 9
    change_row 92 '七百萬○○三千' '七百萬○三千'
    check 少圈须止 "$work/试本" 2 '缺读'
    if grep -q '^多留' "$work/回单";then exit 1;fi
)

check_guxi() (
    mode=--姑洗一位
    check 一步三宽 "$original" 0 '正表793700525 长折793700525余196819947/200000000' '原句 起594603557 除749153538 商793700525余583792550' '商793700526余171588016' '商793700525余74250132425' '原句合纤1 折表合句1 另试三宽两法合纤6/6'
    cmp "$work/回单" "$here/验例/姑洗一位回单.txt"
    test "$(grep -c '商793700526余171588016' "$work/回单")" = 2
    change_row 130 '七毫○○五微二纖' '七毫○○五微三纖'
    check 只改刊纤 "$work/试本" 1 '原句合纤0 折表合句1 另试三宽两法合纤0/6'
    change_row 102 '七十萬○○五百二十五' '七十萬○○五百二十六'
    check 只改正表 "$work/试本" 1 '正表793700526 长折793700525' '整商减表-1' '另试三宽两法合纤6/6'
    change_row 130 '一十五萬三千五百三十八' '一十五萬三千五百三十九'
    check 只改句法 "$work/试本" 1 '句与表0' '除749153539' '折表合句0'
    change_row 130 '七毫○○五微二纖' '七毫○五微二纖'
    check 少一圈不移位 "$work/试本" 2 '缺读'
)

check_xushang() (
    mode=--四法续商
    ref="$here/验例/四法续商回单.txt"
    check 原底连传 "$original" 2 '格1 逐步回乘1728/1728' '其3 恰还「」' '按总诀重取合纤48/48 句异3 其中缺读1 长率折合4/4'
    cmp "$ref" "$work/回单"
    test "$(grep -c '^加' "$ref")" = 144
    test "$(grep -c ' 还1合刊1$' "$ref")" = 9
    test "$(grep -c ' 亿11纤11 .* 还1合刊1$' "$ref")" = 6
    change_row 140 '九十六萵○五百二十四' '九十六萬○五百二十四'
    cp "$work/试本" "$work/一"
    original="$work/一"
    change_row 166 '得太蔟。太族長' '得太蔟。太蔟長'
    cp "$work/试本" "$work/二"
    original="$work/二"
    change_row 182 '五億二千九百七十三萬一千四十七除之' '五億二千九百七十三萬一千五百四十七除之'
    cp "$work/试本" "$work/三"
    original="$work/三"
    check 三处依影试读 "$original" 0 '按总诀重取合纤48/48 句异0 其中缺读0 长率折合4/4'
    grep '^加' "$ref" > "$work/各路"
    grep '^加' "$work/回单" > "$work/影读"
    cmp "$work/各路" "$work/影读"
    change_row 138 '六絲○五微二纖' '六絲○五微三纖'
    check 改刊长 "$work/试本" 1 '按总诀重取合纤47/48 句异0 其中缺读0' '有差'
    test "$(grep -c ' 还1合刊1$' "$work/回单")" = 9
    test "$(grep -c ' 亿11纤11 .* 还1合刊1$' "$work/回单")" = 2
    change_row 102 '七十萬○○五百二十五' '七十萬○○五百二十六'
    check 只改姑洗正表 "$work/试本" 1 '句异4 其中缺读0 长率折合4/4' '有差'
    grep '^加' "$work/回单" > "$work/改表"
    if cmp -s "$work/各路" "$work/改表";then exit 1;fi
    cut -d ' ' -f1-3,6- "$work/各路" > "$work/前"
    cut -d ' ' -f1-3,6- "$work/改表" > "$work/后"
    cmp "$work/前" "$work/后"
    change_row 92 '七百萬○○三千' '七百萬○三千'
    check 林钟少圈止于第二法 "$work/试本" 2 '林鍾' '缺读'
    # 第一法只用仲吕倍表，仍应交齐先前 36 路。第二法读不出林钟，不能交全书结论。
    head -n 36 "$work/各路" > "$work/首法"
    grep '^加' "$work/回单" > "$work/少圈"
    cmp "$work/首法" "$work/少圈"
    if grep -Eq '^(其2 恰还|格1 逐步回乘|按总诀)' "$work/回单"; then exit 1; fi
)
check_bange() (
    mode=--四法半格
    ref="$here/验例/四法半格回单.txt"
    check 半格连传 "$original" 2 '格2 逐步回乘1728/1728' '其3 恰还「 0弃弃 0舍弃」' '加2 舍舍 除52973154718 亿11纤11 首异0与0 进9 十一差1 末差0余50000000000 还0合刊0' '按总诀重取合纤48/48 句异3 其中缺读1 长率折合4/4'
    cmp "$ref" "$work/回单"
    test "$(grep -c '^加' "$ref")" = 144
    test "$(grep -c ' 还1合刊1$' "$ref")" = 9
    test "$(grep -c ' 亿11纤11 .* 还1合刊1$' "$ref")" = 7
    test "$(grep -c ' 末差0余[1-9].* 还0合刊0$' "$ref")" = 3
    change_row 100 '三千五百九十二萬九千五百二十六' '三千五百九十二萬九千五百二十七'
    check 应钟倍率添一 "$work/试本" 2 '加8 弃弃 除52973154717964763' '加8 舍弃 除52973154717964764' '格2 逐步回乘1728/1728' '按总诀重取合纤48/48 句异3 其中缺读1 长率折合4/4'
    grep '^加' "$ref" | grep -v '^加8 舍. 除52973154717964763 ' > "$work/原"
    grep '^加' "$work/回单" | grep -v '^加8 舍. 除52973154717964764 ' > "$work/改"
    test "$(wc -l < "$work/原")" -eq 142
    cmp "$work/原" "$work/改"
    change_row 114 '黃鍾生林鍾' '黃鍾生仲呂'
    check 首生异名 "$work/试本" 2 '缺读'
    if grep -q '^加' "$work/回单";then exit 1;fi
)
check_liangyu() (
    mode=--半律两余
    check 八字同文 "$original" 0 '题44444444 九进码21523360 句44444444 十进码44444444' '遮率八字 九因[499999989,500000011] 八因九归[499999995,500000006] 交集12数' '弃余字 九44444444 十44444444 舍余字 九44444445 十44444444' '试推九字 九因[499999999,500000001] 八因九归[500000000,500000000] 交集1数'
    cmp "$work/回单" "$here/验例/半律两余回单.txt"
    test "$(grep -c '九因4余500000000/1000000000 八因九归4余400000000/900000000$' "$work/回单")" = 8
    change_row 352 '黃鍾半率五億為實' '黃鍾半率五億○○○○萬○○○一為實'
    check 多一仍同字 "$work/试本" 1 '交集12数' '揭率500000001 两倍1000000002 对黄钟1000000000' '弃余字 九44444444 十44444444' '有差'
    change_row 350 '四微四纖' '四微五纖'
    check 题改舍余 "$work/试本" 1 '题44444445 九进码21523361 句44444444 十进码44444444' '交集0数' '有差'
    change_row 352 '四微四纖' '四微三纖'
    check 独改算句 "$work/试本" 1 '题44444444 九进码21523360 句44444443 十进码44444443' '有差'
    change_row 350 '四微四纖' '四微九纖'
    check 九进禁九 "$work/试本" 2 '九进位只收○至八' '缺读'
    change_row 352 '八因九歸' '八因八歸'
    check 归法改字 "$work/试本" 2 '缺读'
    change_row 300 '每分九厘' '每分十厘'
    check 层级改十 "$work/试本" 2 '缺读'
)
check_zhichuan() (
    mode=--倍表直传
    ref="$here/验例/倍表直传回单.txt"
    check 倍率直取 "$original" 2 '倍表直传逐步回乘864/864' '按总诀重取合纤48/48 句异3 其中缺读1 长率折合4/4' '加3 弃 除1059463094359 奇1 亿11纤11 十一差0 末商1000000000000余0 还1合刊1' '加1 弃 除18877486253 奇1 亿11纤11 十一差0 末商20000000000余0 还1合刊1'
    cmp "$ref" "$work/回单"
    test "$(grep -c '^加' "$ref")" = 72
    test "$(grep -c ' 还1合刊1$' "$ref")" = 9
    test "$(grep -c ' 亿11纤11 .* 还1合刊1$' "$ref")" = 7
    # 旧法只给方向，独立反求除率。本法从倍律表正推。只比共同的 9 至 17 位与格 2。
    sed -nE 's/^法([1-4]) 格2 位(9|1[0-7]) .* 解([0-9]+) 返([0-9]+)$/\1 \2 \3 \4/p' "$here/验例/四法求率回单.txt" | LC_ALL=C sort > "$work/反"
    awk '/^其[1-4] 用/{i++} /^加.* 还1合刊1$/{sub(/^加/,"",$1);sub(/^除/,"",$3);sub(/^末商/,"",$7);sub(/余0$/,"",$7);print i,$1+9,$3,$7}' "$ref" | LC_ALL=C sort -u > "$work/正"
    test "$(wc -l < "$work/反")" -eq 5
    cmp "$work/正" "$work/反"
    change_row 100 '三千五百九十二萬九千五百二十六' '三千五百八十二萬九千五百二十六'
    check 应钟减十万 "$work/试本" 2 '加3 弃 除1059463094358 奇0' '其3 直取倍率逐步弃余恰还「 0弃 0舍」' '倍表直传逐步回乘864/864' '按总诀重取合纤48/48 句异3 其中缺读1 长率折合4/4'
    test "$(grep -c ' 还1合刊1$' "$work/回单")" = 7
    change_row 88 '三十萬○七千○七十六' '三十萬七千○七十六'
    check 仲吕首率少圈 "$work/试本" 2 '仲呂' '缺读'
    if grep -q '^加' "$work/回单"; then exit 1; fi
)

check_linlv() (
    mode=--旁通邻率
    check 逐邻原读 "$original" 1 '弃 法1059463094359295264561825 同邻9/11 见 1 2 3 4 5 8 9 10 11' '弃 法1059463094359295264560926 同邻1/11 见 6' '弃 法1059463094359295264562724 同邻1/11 见 7' '舍 回乘22/22 异法4 最多同邻5/11 十一对共用0法'
    cmp "$work/回单" "$here/验例/旁通邻率回单.txt"
    sed -n '50,78p' "$original" > "$work/只留图"
    check 图外全遮 "$work/只留图" 1 '弃 回乘22/22 异法3 最多同邻9/11'
    cmp "$work/回单" "$here/验例/旁通邻率回单.txt"
    change_row 64 '○四八八○二八八九' '○四八八○一六八九'
    check 蕤宾影读 "$work/试本" 0 '弃 回乘22/22 异法1 最多同邻11/11 十一对共用1法' '舍 回乘22/22 异法2 最多同邻6/11 十一对共用0法'
    cmp "$work/回单" "$here/验例/旁通邻率影读回单.txt"
    change_row 64 '○四八八○二八八九' '○四八八二八八九'
    check 蕤宾少圈 "$work/试本" 2 '旁通缺读「蕤賓」'
    change_row 66 '得林鍾。】' '得無射。】'
    check 林钟换名 "$work/试本" 2 '旁通缺读'
    change_row 76 '得黃鍾。】' '得黃鍾。】一'
    check 末句擅增数 "$work/试本" 2 '回黄钟句外有字'
    change_row 52 '進作二百寸' '進作一百寸'
    check 起句进位改字 "$work/试本" 2 '旁通缺读'
)
check_huitui() (
    mode=--旁通回推
    check 隐去卷首 "$original" 1 '弃 试3法 五行内1法 其中恰还1法 最少差1行1法' '蕤賓应1414213562373095048801689差-1200' '舍 试4法 五行内0法 其中恰还0法 最少差未定'
    cmp "$work/回单" "$here/验例/旁通回推回单.txt"
    test "$(grep -c '回乘12/12' "$work/回单")" = 7
    test "$(grep -c '还1$' "$work/回单")" = 1
    sed -n '50,78p' "$original" > "$work/只留图"
    check 只凭图首与十一数 "$work/只留图" 1 '异1行「 蕤賓」'
    cmp "$work/回单" "$here/验例/旁通回推回单.txt"
    change_row 64 '○四八八○二八八九' '○四八八○一六八九'
    check 影读逐步复算 "$work/试本" 0 '弃 试1法 五行内1法 其中恰还1法 最少差0行1法' '舍 试2法 五行内0法'
    cmp "$work/回单" "$here/验例/旁通回推影读回单.txt"
    cp "$work/试本" "$work/依影"
    original="$work/依影"
    change_row 74 '四五六一八二五' '四五六一八二六'
    check 改应钟末位 "$work/试本" 1 '應鍾应1059463094359295264561825差-1' '最少差1行1法'
    # 五处各高一格，首十对都不再能由原率推出，余下一对仍在。
    sed '54s/三八二六$/三八二七/;58s/二五一$/二五二/;62s/二八一$/二八二/;66s/○八三二$/○八三三/;70s/七五○○$/七五○一/' "$original" > "$work/五变"
    check 隔行五改 "$work/五变" 1 '异5行「 大呂 夾鍾 仲呂 林鍾 南呂」' '五行内1法 其中恰还1法 最少差5行1法'
    test "$(grep -c '差-1' "$work/回单")" = 1
    original="$work/五变"
    change_row 74 '四五六一八二五' '四五六一八二六'
    check 隔行六改 "$work/试本" 1 '五行内0法 其中恰还0法 最少差未定'
    test "$(grep -c '最少差未定$' "$work/回单")" = 2
    change_row 74 '四五六一八二五' '四五六一八二□'
    check 数位未识 "$work/试本" 2 '旁通缺读「應鍾」'
)
check_shoutui() (
    mode=--旁通首推
    check 首对独推 "$original" 1 '首推蕤賓 1414213562373095048801689' '南吕卷首尺下22位，首推另两位00' '卷首三开及末法4/4 排除首对后图同9/10'
    cmp "$work/回单" "$here/验例/旁通首推回单.txt"
    head -13 "$work/回单" > "$work/先推"
    sed -n '50,54p' "$original" > "$work/二数"
    check 只留图首 "$work/二数" 2 '十一商回乘11/11 末商能否恰归一尺1' '旁通缺读'
    head -13 "$work/回单" > "$work/盲推"
    cmp "$work/先推" "$work/盲推"
    change_row 64 '○四八八○二八八九' '○四八八○一六八九'
    check 首推依影 "$work/试本" 0 '卷首三开及末法4/4 排除首对后图同10/10'
    cp "$work/试本" "$work/影"
    original="$work/影"
    change_row 48 '七一七五，即南呂倍律' '七一七六，即南呂倍律'
    check 南吕末尾改字 "$work/试本" 1 '揭南呂 11892071150027210667176 同0' '卷首三开及末法3/4 排除首对后图同10/10'
    change_row 48 '七一七五，即南呂倍律' '七一七五○○，即南呂倍律'
    check 南吕擅添两圈 "$work/试本" 2 '旁通缺读「开方刊位」'
    change_row 54 '三八二六' '三八二七'
    check 大吕高一 "$work/试本" 1 '首邻未得唯一整数法'
    if grep -q '^首推' "$work/回单"; then exit 1;fi
)
check_shoutable() (
    mode=--首推立成
    check 七量揭表 "$original" 1 '异正律黃鍾內周 刊011111111111111121 推011111111111111111 借栏0' '异半律黃鍾外周 刊011111111111111121 推011111111111111111 借栏1' '揭實積 同36/36' '七量展开同250/252 扣借栏实刊同203/204'
    cmp "$work/回单" "$here/验例/首推立成回单.txt"
    sed -n '1,/^先推三十六律七量完/p' "$work/回单" >"$work/全推"
    test "$(grep -c '^推' "$work/全推")" = 36
    sed -n '50,54p;356p;362,370p;730p;740p' "$original" >"$work/给题"
    check 去表仍算 "$work/给题" 2 '先推三十六律七量完 共252格 六量平方逐格交乘216次' '旁通缺读「新法倍、正、半律'
    sed -n '1,/^先推三十六律七量完/p' "$work/回单" >"$work/先推"
    cmp "$work/全推" "$work/先推"
    change_row 928 '二一【與半律外周同】' '一一【與半律外周同】'
    cp "$work/给题" "$work/影表"
    sed -n '892,1012p' "$work/试本" >>"$work/影表"
    check 只还影表 "$work/影表" 0 '七量展开同252/252 扣借栏实刊同204/204'
    sed -n '1,/^先推三十六律七量完/p' "$work/回单" >"$work/影推"
    cmp "$work/全推" "$work/影推"
    test "$(grep -c '^揭.* 同36/36$' "$work/回单")" = 7
    change_row 54 '三八二六' '三八二七'
    check 首对无解 "$work/试本" 1 '首邻未得唯一整数法'
    if grep -q '^推' "$work/回单"; then exit 1; fi
    change_row 740 '內徑五分' '內徑六分'
    check 起径与方因不合 "$work/试本" 1 '倍律内径与周法不合'
    if grep -q '^推' "$work/回单"; then exit 1; fi
    change_row 740 '以一百六十二除之' '以一百六十三除之'
    check 两卷幂法相异 "$work/试本" 1 '径求幂与径求积除数不同'
    change_row 928 '【與半律外周同】' '【與正律外周同】'
    check 错借外周 "$work/试本" 2 '旁通缺读「【與半律外周同】」'
    change_row 1004 '九九五六六大呂' '九九五六七大呂'
    check 实积一格改字 "$work/试本" 1 '异半律黃鍾實積 刊024552318791199567 推024552318791199566 借栏0' '七量展开同249/252 扣借栏实刊同202/204'
    sed -n '1,/^先推三十六律七量完/p' "$work/回单" >"$work/改推"
    cmp "$work/全推" "$work/改推"
)

check_shousheng() (
    mode=--首推省位
    check 逐商省位 "$original" 0 '尺下16 同72/252' '尺下17 同183/252' '尺下18 同246/252 通長34 外周36 外徑36 內徑36 內周36 麵冪36 實積32' '尺下19 同252/252' '固定原法，逐商弃余，七量全同二十四位参照最少尺下19位'
    cmp "$work/回单" "$here/验例/首推省位回单.txt"
    test "$(grep -c '^推' "$work/回单")" = 324
    test "$(grep -c ' 同252/252 ' "$work/回单")" = 5
    test "$(grep -c ' 恰还0$' "$work/回单")" = 8
    test "$(grep -c ' 余0 商少0 恰还1$' "$work/回单")" = 1
    sed -n '16,51p' "$here/验例/首推立成回单.txt" >"$work/立成"
    sed -n '17,52p' "$work/回单" >"$work/参照"
    cmp "$work/立成" "$work/参照"
    sed -n '50,54p;356p;362,370p;730p;740p' "$original" >"$work/题"
    check 遮去立成 "$work/题" 0 '尺下18 通長首差倍律無射' '尺下18 實積首差倍律姑洗' '尺下24 复得图首所推十一数'
    cmp "$work/回单" "$here/验例/首推省位回单.txt"
    change_row 54 '三八二六' '三八二七'
    check 省位起数不合 "$work/试本" 1 '首邻未得唯一整数法'
    change_row 740 '徑求冪術：' '□求冪術：'
    check 省位失术 "$work/试本" 2 '徑求冪術：置黃鍾倍律內徑' '缺读'
    if grep -q '最少尺下' "$work/回单"; then exit 1;fi
)

check_fanchi() (
    mode=--立成返尺
    check 返尺底稿 "$original" 1 '不入倍律通长格 正律黃鍾內周 刊011111111111111121 借栏0' '不入倍律通长格 半律黃鍾外周 刊011111111111111121 借栏1' '返尺黃鍾 无交' '所核252格 与倍律通长无交2格 实刊无交1格 七栏共容11/12律'
    cmp "$work/回单" "$here/验例/立成返尺回单.txt"
    change_row 928 '二一【與半律外周同】' '一一【與半律外周同】'
    sed -n '356p;362,370p;730p;740p;892,1012p' "$work/试本" >"$work/影独题"
    check 无卷一依影 "$work/影独题" 0 '返尺大呂 1887748625363386991210761至1887748625363386993907713 容2696953' '所核252格 与倍律通长无交0格 实刊无交0格 七栏共容12/12律'
    cmp "$work/回单" "$here/验例/立成返尺影读回单.txt"
    change_row 1004 '九九五六六大呂' '九九五六八大呂'
    check 只改半律实积 "$work/试本" 1 '不入倍律通长格 半律黃鍾實積 刊024552318791199568 借栏0' '与倍律通长无交3格 实刊无交2格'
    change_row 928 '【與半律外周同】' '【與正律外周同】'
    check 返尺错借 "$work/试本" 2 '旁通缺读「【與半律外周同】」'
)
check_dinglv() (
    mode=--立成定率
    check 定率底稿 "$original" 1 '黄钟七栏未容二尺，以下只断其余十一律' '传24弃 不高始1059463094359295264514738 不低止1059463094359295264693585 共178848法' '十一律同入表14/14路 兼恰还1路 十四路端点及邻数回乘616步'
    cmp "$work/回单" "$here/验例/立成定率回单.txt"
    sed -n '/^大吕下界高于/,/^十一律同入表/p' "$work/回单" > "$work/十一"
    test "$(grep -c '^还元夹验 ' "$work/十一")" = 14
    test "$(grep -c ' 恰还无$' "$work/十一")" = 13
    change_row 928 '二一【與半律外周同】' '一一【與半律外周同】'
    sed -n '356p;362,370p;730p;740p;892,1012p' "$work/试本" >"$work/题"
    check 遮去卷一定率 "$work/题" 0 '黄钟七栏容二尺' '还元夹验 1059463094359295264561824差+11 1059463094359295264561825差0' '恰还1059463094359295264561825' '还元夹验 1059463094359295264561825差+3 1059463094359295264561826差-8'
    cmp "$work/回单" "$here/验例/立成定率影读回单.txt"
    sed -n '/^大吕下界高于/,/^十一律同入表/p' "$work/回单" > "$work/影十一"
    cmp "$work/十一" "$work/影十一"
    change_row 894 '三三八六九九太蔟' '三三八六九八太蔟'
    check 大吕通长低一 "$work/试本" 1 '大呂七栏无交，不立同法'
    if grep -q '^传[0-9]' "$work/回单"; then exit 1;fi
)
check_chuanze() (
    mode=--传商择余
    check 本法传商 "$original" 0 '卷一末法1059463094359295264561825' '传18弃 同246/252 恰还0' '传18舍 同252/252 恰还0' '传24弃 同252/252 恰还1' '同参照13/16路 其中恰还1路 守位与余数互核176步'
    cmp "$work/回单" "$here/验例/传商择余回单.txt"
    test "$(grep -c '^推' "$work/回单")" = 576
    test "$(grep -c '^十一守位' "$work/回单")" = 16
    test "$(grep -c '^异18弃 ' "$work/回单")" = 6
    sed -n '16,51p' "$here/验例/首推立成回单.txt" >"$work/原"
    sed -n '/^开传24弃$/,/^传24弃 /p' "$work/回单" |grep '^推' > "$work/复"
    cmp "$work/原" "$work/复"
    sed -n '/^开传18舍$/,/^传18舍 /p' "$work/回单" |grep '^推' > "$work/舍"
    cmp "$work/原" "$work/舍"
    sed -n '48p;356p;362,370p;730p;740p' "$original" > "$work/题"
    check 只留本法与术 "$work/题" 0 '守位与余数互核176步'
    cmp "$work/回单" "$here/验例/传商择余回单.txt"
    change_row 48 '四五六一八二五為法除之' '四五六一八二六為法除之'
    check 末法高一 "$work/试本" 1 '卷一末法1059463094359295264561826' '传24弃 同252/252 恰还0' '其中恰还0路'
    sed -n '/^开传24弃$/,/^传24弃 /p' "$work/回单" |grep '^推' > "$work/法高"
    cmp "$work/原" "$work/法高"
    change_row 48 '四五六一八二五為法除之' '四五六一八二為法除之'
    check 末法缺一位 "$work/试本" 2 '旁通缺读「卷一末法位数」'
    if grep -q '^开传' "$work/回单"; then exit 1;fi
)
check_yanduan() (
    mode=--立成验端
    sample="$here/验例/立成定率影读回单.txt"
    check 逐端正推 "$original" 0 '整表复推56/56 比14112格 两端同表 左外必高 右外必低'
    cmp "$work/回单" "$here/验例/立成验端回单.txt"
    test "$(grep -c '^推' "$work/回单")" = 2052
    test "$(grep -c '^端验.*端 高0 低0 首差无$' "$work/回单")" = 28
    test "$(grep -c '^端验.*左外 高[1-9][0-9]* 低0 ' "$work/回单")" = 14
    test "$(grep -c '^端验.*右外 高0 低[1-9][0-9]* ' "$work/回单")" = 14
    sed -n '16,51p' "$here/验例/首推立成回单.txt" >"$work/原"
    sed -n '4,39p' "$work/回单" >"$work/参照"
    cmp "$work/原" "$work/参照"
    chart_sample="$work/内移"
    sed 's/不高始1059463094359295264159887 /不高始1059463094359295264159888 /' "$sample" > "$chart_sample"
    check 左界内移一格 "$original" 1 '端验传18弃左外 高0 低0 首差无' '定率端点不符 传18弃左外'
    chart_sample="$work/缺位"
    sed 's/不高始1059463094359295264159887 /不高始105946309435929526415988 /' "$sample" > "$chart_sample"
    check 左界缺位 "$original" 2 '旁通缺读「验端法须二十五字」'
)

check_haoxi() (
    mode=--三毫寻席
    check 寻席底稿 "$original" 0 '夷则注后夹栏 第22笔 刊6742毫 候1 斜仲呂 依序斜仲呂' '33笔各试33席 唯一候33/33 异席33/33 序合33/33'
    cmp "$work/回单" "$here/验例/三毫寻席回单.txt"
    sed -n '1060,1102p' "$original" >"$work/三表"
    check 仅给卷四三表 "$work/三表" 0 '唯一候33/33 异席33/33 序合33/33'
    cmp "$work/回单" "$here/验例/三毫寻席回单.txt"
    change_row 1092 '六寸七分四厘二毫' '六寸○六厘八毫'
    check 夹栏重占纵席 "$work/试本" 1 '刊6068毫 候1 纵仲呂 依序斜仲呂' '重席纵仲呂' '唯一候33/33 异席32/33 序合32/33'
    change_row 1068 '六寸六分七厘四毫【有奇】八寸九分○八毫' '八寸九分○八毫【有奇】六寸六分七厘四毫'
    check 换次不换值 "$work/试本" 1 '第1笔 刊8908毫 候1 横太蔟 依序横林鍾' '唯一候33/33 异席33/33 序合31/33'
    change_row 1092 '六寸七分四厘二毫' '六寸七分四厘三毫'
    check 夹栏多毫 "$work/试本" 1 '刊6743毫 候0' '唯一候32/33 异席32/33 序合32/33'
    change_row 1080 '六寸○○六毫' '六寸○六毫'
    check 连圈失一 "$work/试本" 2 '三毫缺读「厘」'
    change_row 1096 '四寸二分九厘○' '四寸二分九厘'
    check 末圈失位 "$work/试本" 2 '三毫缺读「寸分厘毫」'
    change_row 1102 '得毫而止' '得分而止'
    check 止位改分 "$work/试本" 2 '三毫缺读「是故此條得毫而止，毫下細數但曰有奇」'
)
check_haotui() (
    mode=--三毫互推
    check 互推底稿 "$original" 0 '遮斜仲呂 两尺开界(606800,606852) 独得6742 刊6742 入' '遮横 独定3 兼容多值8 刊入11/11' '遮斜 独定4 兼容多值7 刊入11/11' '遮纵 独定5 兼容多值6 刊入11/11' '通母810000 独定12 多值21 无交0 刊入33/33'
    cmp "$work/回单" "$here/验例/三毫互推回单.txt"
    sed -n '1060,1102p' "$original" >"$work/三表"
    check 互推隔卷 "$work/三表" 0 '遮纵仲呂 两尺开界(606780,606852) 可取6067至6068 刊6068 入'
    cmp "$work/回单" "$here/验例/三毫互推回单.txt"
    change_row 1092 '六寸七分四厘二毫' '六寸七分四厘三毫'
    check 夹栏改值仍推原数 "$work/试本" 1 '遮斜仲呂 两尺开界(606800,606852) 独得6742 刊6743 不入' '刊入30/33'
    change_row 1100 '六寸○六厘八毫' '六寸○六厘七毫'
    check 改在兼容之内 "$work/试本" 0 '遮纵仲呂 两尺开界(606780,606852) 可取6067至6068 刊6067 入' '刊入33/33'
    check_compat=$mode
    mode=--三毫寻席
    check 同值按密率失席 "$work/试本" 1 '刊6067毫 候0' '唯一候32/33'
    mode=$check_compat
    change_row 1084 '五寸六分六厘九毫' '五寸六分七厘○'
    check 右端相接仍不入 "$work/试本" 1 '遮斜夷則 两尺开界(510219,510300) 独得5669 刊5670 不入' '无交' '刊入30/33'
    change_row 1094 '八寸一分【整八十一分】' '八寸二分【整八十一分】'
    check 尺首不齐 "$work/试本" 2 '三毫缺读「新法八寸一分【整八十一分】」'
)
check_haoshe() (
    mode=--三毫取舍
    check 取舍底稿 "$original" 0 '旧横林鍾 刊6666 商6666余2/3 弃6666 舍6667' '旧横 有奇11/11 弃合11/11 舍合6/11' '新横仲呂 刊7491 商7491毫又5丝有奇 弃7491 舍7492' '新三尺 弃合33/33 舍合18/33 零丝仍有奇6 五丝仍有奇3'
    cmp "$work/回单" "$here/验例/三毫取舍回单.txt"
    sed -n '1060,1102p;1110,1128p' "$original" >"$work/三表"
    check 仅短表和旧生 "$work/三表" 0 '新斜無射 刊5051 商5051毫又0丝有奇 弃5051 舍5051'
    cmp "$work/回单" "$here/验例/三毫取舍回单.txt"
    change_row 1062 '六寸六分六厘六毫' '六寸六分六厘七毫'
    check 旧表改从舍余 "$work/试本" 1 '旧横林鍾 刊6667 商6666余2/3 弃6666 舍6667' '旧横 有奇11/11 弃合10/11 舍合7/11'
    change_row 1074 '七寸四分九厘一毫' '七寸四分九厘二毫'
    check 新表改从舍余 "$work/试本" 1 '新横仲呂 刊7492 商7491毫又5丝有奇 弃7491 舍7492' '新三尺 弃合32/33 舍合19/33'
    change_row 1112 '下生者二因三歸' '下生者四因三歸'
    check 损益错因 "$work/试本" 2 '三毫缺读「上生下生」'
    change_row 1120 '舊法置蕤賓為實，上生者' '舊法置蕤賓為實，下生者'
    check 上下与乘数不配 "$work/试本" 2 '三毫缺读「上生下生」'
)
check_haobian() (
    mode=--三毫辨法
    check 辨法底稿 "$original" 0 '横斜纵舍舍舍 共容10/11 不容 姑洗(1285713,1285700)' '八法共容1 弃弃弃' '只余一法 单律0/11 律对0/55 三律组4/165' '最小组 林鍾·太蔟·姑洗 林鍾·姑洗·夾鍾 太蔟·姑洗·蕤賓 姑洗·蕤賓·夾鍾'
    cmp "$work/回单" "$here/验例/三毫辨法回单.txt"
    sed -n '1060,1102p' "$original" >"$work/三表"
    check 辨法不借长表 "$work/三表" 0 '八法共容1 弃弃弃'
    cmp "$work/回单" "$here/验例/三毫辨法回单.txt"
    change_row 1096 '六寸四分二厘八毫' '六寸四分二厘九毫'
    check 姑洗改一字两法共容 "$work/试本" 1 '八法共容2 弃弃弃 舍舍舍' '不能独定取法'
    # 照三毫取舍回单把横表五笔换成舍余数。斜纵两表照旧。
    sed -e '1068s/八寸九分○八毫/八寸九分○九毫/' -e '1072s/九寸四分三厘八毫/九寸四分三厘九毫/' -e '1072s/六寸二分九厘九毫/六寸三分○○/' -e '1072s/八寸四分○八毫/八寸四分○九毫/' -e '1074s/七寸四分九厘一毫/七寸四分九厘二毫/' "$original" >"$work/试本"
    check 单换横尺取法 "$work/试本" 1 '横斜纵舍弃弃 共容11/11' '八法共容1 舍弃弃'
    change_row 1092 '六寸七分四厘二毫' '六寸七分四厘三毫'
    check 夹栏增毫八法不通 "$work/试本" 1 '八法共容0'
    change_row 1092 '六寸七分四厘二毫【有奇】' '六寸七分四厘二毫'
    check 缺有奇不补 "$work/试本" 2 '三毫缺读「【有奇】」'
)
check_haoxian() (
    mode=--三毫追纤
    check 追纤底稿 "$original" 1 '两据同纤33/33' '横2得太蔟 题太族 短8908 长8908毫余9871纤 对根同 对率同' '六路非首律 同短毫且有余66/66 同整根纤66/66 同亿率纤66/66 得名题名同65/66'
    cmp "$work/回单" "$here/验例/三毫追纤回单.txt"
    change_row 166 '太族長' '太蔟長'
    sed -n '100,108p;122,298p;1060,1102p' "$work/试本" >"$work/三表"
    check 追纤单改题名 "$work/三表" 0 '横2得太蔟 题太蔟' '同短毫且有余66/66 同整根纤66/66 同亿率纤66/66 得名题名同66/66'
    change_row 246 '三絲八忽一微八纖' '三絲八忽一微九纖'
    check 斜仲吕多一纤 "$work/试本" 1 '斜1得仲呂 题仲呂 短6742 长6742毫余3819纤 对根纤 对率纤' '同短毫且有余66/66 同整根纤65/66 同亿率纤65/66'
    change_row 128 '○三忽五微五纖' '○○○○'
    check 零丝后全抹 "$work/试本" 1 '横1得南呂 题南呂 短5946 长5946毫余0纤 对根忽 对率忽' '同短毫且有余65/66'
    change_row 100 '四千三百一十二' '四千三百二十二'
    check 只动大吕亿率 "$work/试本" 1 '两据同纤31/33' '横1得大呂 题大呂 短9438 长9438毫余7431纤 对根同 对率纤' '纵1得大呂 题大呂 短7645 长7645毫余3819纤 对根同 对率微' '同短毫且有余66/66 同整根纤66/66 同亿率纤61/66'
    change_row 1092 '六寸七分四厘二毫' '六寸七分四厘三毫'
    check 只动夹栏 "$work/试本" 1 '斜1得仲呂 题仲呂 短6743 长6742毫余3818纤 对根同 对率同' '同短毫且有余65/66 同整根纤66/66 同亿率纤66/66'
    change_row 250 '縱黍八十一分律' '縱黍八十分律'
    check 纵尺起题缺字 "$work/试本" 2 '三毫缺读「。黃鍾長九寸【還元】縱黍八十一分律，依新法算。黃鍾長八寸一分」'
)

check_cai_mu() (
    mode=--九因寻母
    check 寻母底稿 "$original" 0 '林鍾 刊66666666 首倍3 候2/3' '仲呂 刊73990527 首倍3 候131072/177147' '最小共母177147 界内至16666666 共94个正倍 弃合12/12 舍合4/12'
    cmp "$work/回单" "$here/验例/九因寻母回单.txt"
    sed -n '1258,1316s/.*\(別法置.*為實\)，九因.*/\1/p' "$original" >"$work/只置"
    cmp "$work/只置" "$here/验例/九因十二置.txt"
    check 只给十二置 "$work/只置" 0 '無射 刊55492895 首倍3 候32768/59049'
    cmp "$work/回单" "$here/验例/九因寻母回单.txt"
    change_row 1262 '六微六纖' '六微七纖'
    check 林钟加一仍容原率 "$work/试本" 1 '最小共母177147' '弃合11/12 舍合5/12'
    change_row 1262 '六微六纖' '六微八纖'
    check 林钟加二不妄断 "$work/试本" 1 '林鍾在母1之后未能定倍 试至64'
    sed '2s/六寸六分六厘六毫六絲六忽六微六纖/五寸○○○○○○○/' "$work/只置" >"$work/半"
    check 另给半尺自求新母 "$work/半" 0 '林鍾 刊50000000 首倍2 候1/2' '太蔟 刊88888888 首倍9 候16/18' '最小共母354294'
    change_row 1316 '九毫○五忽' '九毫五忽'
    check 仲吕失丝圈 "$work/试本" 2 '九因缺读「絲」'
    sed -n '1,11p' "$work/只置" >"$work/少"
    check 缺末置 "$work/少" 2 '九因缺读「別法置」'
    cat "$work/只置" "$work/只置" >"$work/重"
    check 多给一套 "$work/重" 2 '九因缺读「别法重栏」'
)
check_cai_huan() (
    mode=--九因还率
    check 还率底稿 "$original" 0 '十进刊置最小母177147 九进37位最小母177147 外一大数177147 寸法19683' '仲呂 九位合数393216/531441 十返131072 九返131072 旧率131072 寸法19683' '两返同12/12 十返合旧12/12 九返合旧12/12 寸法合12/12 句合12/12 刊置弃合12/12'
    cmp "$work/回单" "$here/验例/九因还率回单.txt"
    sed -n '1258,1318p;2414p' "$original" >"$work/摘"
    check 两段摘读 "$work/摘" 0 '两返同12/12'
    cmp "$work/回单" "$here/验例/九因还率回单.txt"
    change_row 1314 '十三萬一千○七十二' '十三萬一千○七十三'
    check 只动旧率 "$work/试本" 1 '十返131072 九返131072 旧率131073' '两返同12/12 十返合旧11/12 九返合旧11/12'
    change_row 1262 '九因一遍，命作六寸' '九因一遍，命作五寸'
    check 只动九进位商 "$work/试本" 1 '林鍾 九位合数5/9 十返118098 九返98415 旧率118098' '两返同11/12 十返合旧12/12 九返合旧11/12'
    change_row 1316 '共得六寸五分八厘三毫四絲六忽' '共得六寸五分八厘三毫四絲七忽'
    check 只动共得 "$work/试本" 1 '仲呂逐位与共得有差' '两返同12/12 十返合旧12/12 九返合旧12/12 寸法合12/12 句合11/12'
    change_row 1262 '六微六纖' '六微七纖'
    check 只动刊置 "$work/试本" 1 '两返同12/12 十返合旧12/12 九返合旧12/12 寸法合12/12 句合12/12 刊置弃合11/12'
    change_row 2414 '置一而十一三之』' '置一而十三之』'
    check 外一少乘一次 "$work/试本" 1 '外一大数59049 寸法19683' '寸法合0/12'
    change_row 1316 '至忽位住，得六忽' '至忽位住，得九忽'
    check 九进越位 "$work/试本" 2 '九因缺读「九进商越位」'
)
check_cai_sheng() (
    mode=--九因省位
    check 省位底稿 "$original" 0 '取5位 可另用小母100000 小于九进最小母177147' '取5位 末弃1/12 末舍10/12 全格取近同书10/12 舍异「無射仲呂」' '区间取近393213至393219 书393216' '取6位 十进截格反求最小母177147 证至333333' '首个全合档 反求分数6位 刊末舍余6位 全格取近6位'
    cmp "$work/回单" "$here/验例/九因省位回单.txt"
    sed -n '1258,1316s/.*\(別法置.*\)。.*/\1。/p' "$original" >"$work/别法"
    check 去旧率题长 "$work/别法" 0 '取6位 反求分数同逐商12/12'
    cmp "$work/回单" "$here/验例/九因省位回单.txt"
    change_row 1316 '二微七纖' '二微八纖'
    check 仲吕末纤增一 "$work/试本" 1 '取6位 反求分数同逐商12/12' '取8位 末弃2/12 末舍12/12' '取8位 本法未定最小母'
    change_row 1316 '至忽位住，得六忽' '至忽位住，得七忽'
    check 仲吕末商增一 "$work/试本" 1 '仲呂逐位与共得有差' '取8位 末弃1/12 末舍11/12 全格取近同书11/12 舍异「仲呂」'
    change_row 1316 '至忽位住' '至微位住'
    check 九因忽位错名 "$work/试本" 2 '九因缺读「；又九因一遍至忽位住，得」'
)
check_cai_jin() (
    mode=--九因进位
    check 进位底稿 "$original" 0 '林鍾寸末 书6 足6余0/177147 刊商5余99999994/100000000 舍6' '應鍾寸中 书4 足4余131220/177147 刊商4余74074073/100000000 舍5' '共37位 足数合37 全弃合26 全舍合21 仅末舍合37 按位名固定可行0/64 足余恰止1'
    cmp "$work/回单" "$here/验例/九因进位回单.txt"
    sed -n '1258,1316s/.*\(別法置.*\)。.*/\1。/p' "$original" >"$work/别法"
    check 进位仅别法 "$work/别法" 0 '絲位3次 只弃1 只舍2 均可0 均不可0 固定可选0'
    cmp "$work/回单" "$here/验例/九因进位回单.txt"
    change_row 1316 '；又九因一遍至忽位住，得六忽；共得六寸五分八厘三毫四絲六忽' '；共得六寸五分八厘三毫四絲'
    check 仲吕早停且改总句 "$work/试本" 1 '仲呂絲末 书43690 足43690余118098/177147' '共36位 足数合36' '仅末舍合35' '足余恰止0'
    change_row 1262 '命作六寸' '命作五寸'
    check 林钟照弃 "$work/试本" 1 '林鍾寸末 书5 足6余0/177147' '共37位 足数合36 全弃合27 全舍合20 仅末舍合36'
    change_row 1280 '至寸位住，得四寸' '至寸位住，得五寸'
    check 应钟过早进位 "$work/试本" 1 '應鍾逐位与共得有差' '應鍾寸中 书5 足4余131220/177147' '仅末舍合34'
    change_row 1260 '九因一遍退位，命作' '九因一遍，命作'
    check 缺黄钟退位 "$work/试本" 2 '九因缺读「退位，命作」'
)
check_cai_zhi() (
    mode=--九因定止
    check 无末位底稿 "$original" 0 '从置数定止12/12 共得37位'
    cmp "$work/回单" "$here/验例/九因定止回单.txt"
    sed -n '1258,1316s/.*\(別法置.*\)。.*/\1。/p' "$original" >"$work/原句"
    cmp "$work/原句" "$here/验例/九因别法原句.txt"
    check 只置再造 "$here/验例/九因十二置.txt" 0 '九因一遍退位，命作九寸。' '又九因一遍至忽位住，得六忽'
    sed -n '1,12p' "$work/回单" >"$work/重造"
    cmp "$work/原句" "$work/重造"
    cmp "$work/回单" "$here/验例/九因定止回单.txt"
    change_row 1316 '；又九因一遍至忽位住，得六忽；共得六寸五分八厘三毫四絲六忽' '；共得六寸五分八厘三毫四絲'
    check 遮提前停句仍造足 "$work/试本" 0 '从置数定止12/12 共得37位'
    cmp "$work/回单" "$here/验例/九因定止回单.txt"
    change_row 1262 '六微六纖' '六微七纖'
    check 林钟加纤无止 "$work/试本" 1 '林鍾 至第8位有0候 不造句' '从置数定止11/12 共得36位'
    change_row 1316 '七寸三分九厘九毫○五忽二微七纖' '六寸六分六厘六毫六絲六忽六微六纖'
    check 换仲吕为林钟长 "$work/试本" 0 '別法置仲呂長六寸六分六厘六毫六絲六忽六微六纖為實，九因一遍，命作六寸。' '从置数定止12/12 共得32位'
    change_row 1304 '四微三纖' '四微'
    check 少一纤位 "$work/试本" 2 '九因缺读「刊置未足八位」'
)
check_cai_dui() (
    mode=--九因对句
    check 九因对句底稿 "$original" 0 '取5位仲呂 初止第6级 格531441 候5 首数393214 句异' '取6位仲呂 初止第6级 格531441 候1 首数393216 句合' '不借停止位置 逐句全同最早6位'
    cmp "$work/回单" "$here/验例/九因对句回单.txt"
    check 对句仅原句 "$here/验例/九因别法原句.txt" 0 '取8位 独定12 多候0 未得0 逐句同12/12'
    cmp "$work/回单" "$here/验例/九因对句回单.txt"
    change_row 1316 '；又九因一遍至忽位住，得六忽；共得六寸五分八厘三毫四絲六忽' '；共得六寸五分八厘三毫四絲'
    check 短总句与早停同改 "$work/试本" 1 '取8位仲呂 初止第6级 格531441 候1 首数393216 句异' '逐句同11/12' '八档均未全同'
    change_row 1262 '六微六纖' '六微七纖'
    check 取舍使末档失合 "$work/试本" 1 '取8位林鍾 至第8级未得候数' '取8位 独定11 多候0 未得1 逐句同11/12' '逐句全同最早6位'
    change_row 1304 '四微三纖為實，九因' '四微三纖為實、九因'
    check 夹钟只换标点 "$work/试本" 1 '取8位夾鍾 初止第5级 格59049 候1 首数49152 句异' '八档均未全同'
    change_row 1260 '退位，命作九寸' '，命作九寸'
    check 退位脱字 "$work/试本" 1 '取8位黃鍾 初止第1级 格9 候1 首数9 句异' '逐句同11/12'
    change_row 1274 '七寸九分○一毫' '七寸九分一毫'
    check 姑洗脱圈 "$work/试本" 2 '九因缺读「厘」'
)

check_jiushi() (
    mode=--九十验余
    check 九十原书 "$original" 0 '南呂 5寸余1/3 母三之1次 九乘1次尽 十乘返期1' '仲呂 6寸余12974/19683 母三之9次 九乘5次尽 十乘返期2187' '整寸3 有余循环9 最长2187 九乘止位合12/12 十乘舍余合京厘12/12'
    cmp "$work/回单" "$here/验例/九十验余回单.txt"
    sed -n '1074,1086p;1258,1316s/.*\(別法置.*\)。.*/\1。/p;2414p' "$original" >"$work/摘"
    check 京表别句外一 "$work/摘" 0 '無射 4寸余6524/6561 母三之8次 九乘4次尽 十乘返期729'
    cmp "$work/回单" "$here/验例/九十验余回单.txt"
    change_row 1316 '至忽位住，得六忽' '至忽位住，得七忽'
    check 仲吕改忽延长返期 "$work/试本" 1 '余38923/59049' '九乘5次尽 十乘返期6561'
    change_row 1076 '小分三強' '小分二強'
    check 南吕京厘少一 "$work/试本" 1 '舍533 京532強' '十乘舍余合京厘11/12'
    change_row 2414 '苟不盈分者十之' '苟不盈分者九之'
    check 外一改因 "$work/试本" 2 '九因缺读「苟不盈分者十之，則其奇零無時而能盡」'
)
check_wei_jie() (
    mode=--京房微界
    check 微界底稿 "$original" 1 '尺数与强弱方向合12/12 京冷注字同11/12' '京表厘差同界 微最大夾鍾337/2187 非微最小仲呂1678/19683 无交' '京表相对同界 微最大夾鍾337/1638400 非微最小仲呂1678/13107200 无交' '冷图厘差同界 微最大夾鍾337/2187 非微最小夷則98/729 无交' '冷图相对同界 微最大夾鍾337/1638400 非微最小大呂49/204800 可容'
    cmp "$work/回单" "$here/验例/京房微界回单.txt"
    change_row 1086 '仲呂長六寸六分小分六弱' '仲呂長六寸六分小分六微弱'
    check 仲吕照图加微 "$work/试本" 0 '京冷注字同12/12' '京表相对同界 微最大夾鍾337/1638400 非微最小大呂49/204800 可容' '京表厘差同界 微最大夾鍾337/2187 非微最小夷則98/729 无交'
    change_row 1078 '夾鍾長七寸四分小分九微強' '夾鍾長七寸四分小分九強'
    check 夹钟去微 "$work/试本" 1 '京冷注字同10/12' '京表厘差同界 微最大姑洗1/9' '冷图相对同界 微最大夾鍾337/1638400'
    change_row 1076 '小分三強' '小分三弱'
    check 南吕强弱倒置 "$work/试本" 1 '尺数与强弱方向合11/12'
    if grep -F '同界' "$work/回单"; then exit 1; fi
    change_row 1076 '小分三強' '小分三'
    check 注字失读 "$work/试本" 2 '强弱字缺读'
)

check_chime_figure() (
    mode=--两磬图孔
    side="$here/../影本旁证/石音两本"
    check 两磬原文原图 "$original" 0 '笙磬孔 恰50/7分，至厘商71余3/7，弃71 舍71' '颂磬孔 恰200/21分，至厘商95余5/21，弃95 舍95' '笙图6/6，原段5/5' '颂图6/6，原段5/5' '厚 恰100/7分，至厘商142余6/7，弃142 舍143'
    cmp "$work/回单" "$here/验例/两磬图孔回单.txt"
    change_row 2182 '一寸四分二厘八毫' '一寸四分二厘九毫'
    check 正文按舍余 "$work/试本" 1 '正文1429毫，弃1428 舍1429 差' '颂图6/6，原段4/5'
    chart_sample="$side/磬式图说.txt"
    page_sample="$work/数"
    sed 's/七分一釐/七分二釐/' "$side/磬图十二数.txt" > "$page_sample"
    check 只动笙孔 "$original" 1 '图「七分二釐」差' '笙图5/6，原段5/5'
    sed 's/六寸六分六釐/六寸六分七釐/' "$side/磬图十二数.txt" > "$page_sample"
    check 图数按舍余 "$original" 1 '弃666 舍667，图「六寸六分七釐」差'
    sed 's/九分五釐/九分五釐 一寸/' "$side/磬图十二数.txt" > "$page_sample"
    check 末行多一数 "$original" 2 '图数多录'
    page_sample=
    chart_sample="$work/说"
    sed '4s/孔徑鼓博/孔徑股博/' "$side/磬式图说.txt" > "$chart_sample"
    check 一页错据 "$original" 1 '图下注同1/2'
    sed 's/孔徑鼓博/孔徑股博/' "$side/磬式图说.txt" > "$chart_sample"
    check 两页同错据 "$original" 1 '图下注同2/2' '厚孔所据合0'
    sed 's/十四分律/十三分律/' "$side/磬式图说.txt" > "$chart_sample"
    check 两页同错母 "$original" 1 '笙磬孔 恰100/13分' '笙图5/6'
    sed '3s/国图399/国图398/' "$side/磬式图说.txt" > "$chart_sample"
    check 错页 "$original" 2 '磬页错位'
)
check_chime_scale() (
    mode=--特编取尺
    side="$here/../影本旁证/石音两本"
    check 特编原刊 "$original" 1 '特12正律，编12半律，清4半律之半，共28种取尺' '早截 特大呂笙鼓长' '早弃21235 末弃21237 少2' '卷一推卷二正半24/24，前得今置异文1' '不同58项'
    cmp "$work/回单" "$here/验例/特编取尺回单.txt"
    awk '/^早截 /{n++;if ($NF=="少1")a++;if ($NF=="少2")b++}END{exit !(n==58&&a==46&&b==12)}' "$work/回单"
    change_row 428 '一線五忽五微一纖' '一絲五忽五微一纖'
    check 无射依置 "$work/试本" 0 '卷一推卷二正半24/24，前得今置异文0' '不同58项'
    cmp "$work/回单" "$here/验例/特编依置回单.txt"
    change_row 428 '二寸八分○六毫一線' '二十八分○六毫一絲'
    cp "$work/试本" "$work/前得"
    check 前得独随影 "$work/前得" 1 '前得「二十八分' '今置「二寸八分' '前得今置异文1'
    original="$work/前得"
    change_row 430 '二寸八分○六毫一絲' '二十八分○六毫一絲'
    cp "$work/试本" "$work/依影"
    original="$work/依影"
    check 得置同随影 "$original" 0 '以十分一寸读「二寸八分' '前得今置异文0' '不同58项'
    cmp "$work/回单" "$here/验例/特编依影回单.txt"
    change_row 430 '一絲五忽五微一纖' '一絲五忽五微二纖'
    check 只动置尾纤 "$work/试本" 1 '卷一推卷二正半23/24，前得今置异文1'
    change_row 430 '二十八分○六毫' '二十八分六毫'
    check 置中少圈 "$work/试本" 2 '缺读'
    change_row 2198 '則減黃鍾、大呂' '則減大呂、黃鍾'
    check 清声错序 "$work/试本" 1 '清声次序应见黃鍾，实见大呂'
    chart_sample="$work/说"
    sed 's/十四分律/十三分律/' "$side/磬式图说.txt" > "$chart_sample"
    check 同错不推 "$original" 1 '图文未合，不展开取尺'
    chart_sample="$side/磬式图说.txt"
    page_sample="$work/小样"
    sed 's/每寸均為十分/每寸均為九分/' "$side/特编图说.txt" > "$page_sample"
    check 每寸改九分 "$original" 1 '每寸9分' '图说或尺制不合，未展开'
    sed '2s/四清聲磬/三清聲磬/' "$side/特编图说.txt" > "$page_sample"
    check 国图独改清数 "$original" 1 '哈佛63与国图400同0' '图说或尺制不合，未展开'
)
check_chime_text() (
    mode=--磬氏辨字
    side="$here/../影本旁证/石音两本"
    check 磬氏三读 "$original" 1 '假令 股博45 股长90 鼓长135 鼓博30 厚10分' '经从鼓博30分，3分去1，得鼓博20分' '疏从股博45分，3分去1，得鼓博30分' '铭从股博45分' '假令只为易计'
    cmp "$work/回单" "$here/验例/磬氏辨字回单.txt"
    chart_sample="$work/礼"
    sed 's/叄分其鼓博，去/叄分其股博，去/' "$side/周礼磬句.txt" > "$chart_sample"
    check 经从疏试读 "$original" 0 '经从股博45分，3分去1，得鼓博30分，对例30分 合1'
    cmp "$work/回单" "$here/验例/磬氏依疏回单.txt"
    change_row 2186 '股博三分去一' '股博三分去二'
    check 铭独改去数 "$work/试本" 1 '铭从股博45分，3分去2，得鼓博15分'
    change_row 2186 '鼓長三分去一' '鼓長三分去二'
    check 铭改长 "$work/试本" 1 '铭中股长与鼓博分厚合0'
    change_row 2186 '股博三分去一' '股博三分去三'
    check 铭去尽 "$work/试本" 2 '磬去数'
    page_sample="$work/疏"
    sed 's/股長九寸/股長八寸/' "$side/周禮注疏磬句.txt" > "$page_sample"
    check 例改股长 "$original" 1 '股长80' '铭中股长与鼓博分厚合0'
    sed 's/半厚一寸/半厚二寸/' "$side/周禮注疏磬句.txt" > "$page_sample"
    check 例改厚 "$original" 1 '厚20分' '铭中股长与鼓博分厚合0'
    sed 's/非實灋/實灋/' "$side/周禮注疏磬句.txt" > "$page_sample"
    check 丢易计限定 "$original" 2 '假令范围'
)
check_chime_sound() (
    mode=--磬声去厚长
    side="$here/../影本旁证/石音两本"
    check 磬声两向 "$original" 0 '声协即使清也止，不协未判待听' '不协而清，疏摩其旁使薄，图去其厚。不协而濁，疏摩其耑使短，图去其長' '实声未验'
    cmp "$work/回单" "$here/验例/磬声去厚长回单.txt"
    change_row 2182 '厚者擊之宜重' '厚者擊之宜輕'
    check 改厚磬击法 "$work/试本" 1 '厚者擊之宜輕'
    change_row 2182 '笙磬在阼階東' '笙磬在阼階西'
    check 改笙位 "$work/试本" 1 '笙在阼階西'
    chart_sample="$work/图"
    sed 's/清則去其厚/清則去其長/' "$side/磬声图说.txt" > "$chart_sample"
    check 两录同误 "$original" 1 '疏摩其旁使薄，图去其長'
    sed '2s/濁則去其長/濁則去其厚/' "$side/磬声图说.txt" > "$chart_sample"
    check 一录独误 "$original" 1 '哈佛63与国图400同0'
    sed 's/若或不協//' "$side/磬声图说.txt" > "$chart_sample"
    check 丢不协前提 "$original" 2 '缺读'
    chart_sample="$side/磬声图说.txt"
    page_sample="$work/注"
    sed 's/大上聲清也/大上聲濁也/' "$side/周禮注疏磬句.txt" > "$page_sample"
    check 上声误浊 "$original" 1 '不协而濁，疏摩其旁使薄'
    sed 's/故摩使短短/故摩使薄短/' "$side/周禮注疏磬句.txt" > "$page_sample"
    check 下效误薄 "$original" 1 '疏摩其耑使薄'
)
check_chime_ends() (
    mode=--宋磬递厚
    side="$here/../影本旁证/石音两本"
    check 宋磬两端 "$original" 0 '两本四句同4/4' '大小约50分至300分' '黄钟21分至应钟35分，11间，内缺10数' '每步14/11分' '13选10共286种' '22分220种 23分55种 24分10种 25分1种，还286种' '中间各磬厚数留空'
    cmp "$work/回单" "$here/验例/宋磬递厚回单.txt"
    change_row 2194 '應鍾厚三寸五分' '應鍾厚三寸二分'
    check 恰够逐分递加 "$work/试本" 1 '两本四句同2/4' '每步1分' '10选10共1种'
    change_row 2194 '應鍾厚三寸五分' '應鍾厚三寸一分'
    check 不够逐分递加 "$work/试本" 1 '每步10/11分' '9选10共0种'
    change_row 2194 '黃鍾厚二寸一分' '黃鍾厚二寸一分五厘'
    check 首端带厘 "$work/试本" 1 '黄钟43/2分' '端数非整分，整分试排略'
    change_row 2194 '應鍾厚三寸五分' '應鍾厚二寸一分'
    check 首尾同厚 "$work/试本" 1 '两端不递增'
    change_row 2194 '小者僅五寸許' '小者僅四寸許'
    check 墓尺不串厚 "$work/试本" 1 '大小约40分至300分' '13选10共286种'
    change_row 2194 '特磬十二' '特磬十一'
    check 少一件重数间距 "$work/试本" 1 '10间，内缺9数' '每步7/5分' '13选9共715种'
    chart_sample="$work/宋"
    sed '3s/二寸一分/二寸二分/' "$side/宋磬两端.txt" > "$chart_sample"
    check 只改一页 "$original" 1 '两本四句同3/4' '13选10共286种'
    sed '4d' "$side/宋磬两端.txt" > "$chart_sample"
    check 缺末页 "$original" 2 '缺读'
)
check_wood_place() (
    mode=--木音辨位
    side="$here/../影本旁证/木音两本"
    check 木音原名 "$original" 1 '震東北 柷起，艮西北 敔止' '先天震东北艮西北' '说卦正文震为龙艮为狗，注引荀九家艮为虎' '敔取履（上乾下兑）' '方位与引据合' '共合0/5'
    cmp "$work/回单" "$here/验例/木音辨位回单.txt"
    sed '2258s/則敔在東南/則柷敔在東南/;2258s/設在東北/設柷在東北/;2258s/設在西北/設敔在西北/;2258s/卦，則為豫而為履/卦，則柷為豫而敔為履/' "$original" > "$work/五名"
    original="$work/五名"
    check 五名依影 "$original" 0 '方位与引据合' '共合5/5'
    cmp "$work/回单" "$here/验例/木音辨位依影回单.txt"
    change_row 2258 '則柷為豫而敔為履' '則敔為豫而柷為履'
    check 对调两卦所配 "$work/试本" 1 '豫「敔」 履「柷」 共合3/5'
    chart_sample="$work/句"
    sed '2s/設柷在東北/設柷在東南/' "$side/木音方位.txt" > "$chart_sample"
    check 一处错向 "$original" 1 '哈佛80与国图417同0'
    sed 's/設柷在東北/設柷在東南/' "$side/木音方位.txt" > "$chart_sample"
    check 两页同错向 "$original" 1 '哈佛80与国图417同1' '方位与引据有差' '共合5/5'
    chart_sample="$side/木音方位.txt"
    page_sample="$work/易"
    sed 's/《艮》居西北/《艮》居东北/' "$side/本义八方.txt" > "$page_sample"
    check 艮方错换后天 "$original" 1 '先天震东北艮东北' '方位与引据有差'
    sed 's/艮为狗，兑为羊/艮为虎，兑为羊/' "$side/本义八方.txt" > "$page_sample"
    check 误用补注代正文 "$original" 1 '说卦正文震为龙艮为虎'
    sed 's/上乾下兑/上艮下兑/' "$side/本义八方.txt" > "$page_sample"
    check 履上错艮 "$original" 1 '敔取履（上艮下兑）' '方位与引据有差'
    sed '/《荀九家》/d' "$side/本义八方.txt" > "$page_sample"
    check 缺虎出处 "$original" 2 '缺读'
)
check_wood_start() (
    mode=--柷式读尺
    side="$here/../影本旁证/木音两本"
    check 柷原读 "$original" 1 '鼓「柷」谓之「止」，底稿器名「」' '板厚5，口方240，底方180，深随底180' '口底比4/3，口底差60' '底窍未给径' '旁孔等于口底差 合'
    cmp "$work/回单" "$here/验例/柷式读尺回单.txt"
    change_row 2262 '所以鼓謂之止' '所以鼓柷謂之止'
    cp "$work/试本" "$work/柷"
    original="$work/柷"
    check 柷补名 "$original" 0 '底稿器名「柷」 合1'
    cmp "$work/回单" "$here/验例/柷式读尺依影回单.txt"
    change_row 2262 '《注》云：「如漆桶，方二尺四寸' '《注》云：「如漆桶，方二尺三寸'
    check 只改一引 "$work/试本" 1 '底稿两引230、180和240、180'
    chart_sample="$work/图"
    sed '2s/板厚五分/板厚六分/' "$side/柷小样.txt" > "$chart_sample"
    check 旁本板厚 "$original" 1 '摘句同0'
    sed 's/底方一尺八寸/底方一尺九寸/' "$side/柷小样.txt" > "$chart_sample"
    check 底变深随 "$original" 1 '底方190，深随底190' '口底比24/19，口底差50'
    sed 's/圓徑六寸/圓徑五寸/' "$side/柷小样.txt" > "$chart_sample"
    check 旁孔未合 "$original" 1 '旁孔径50' '旁孔等于口底差 有差'
    sed 's/板厚五分/板厚五厘/' "$side/柷小样.txt" > "$chart_sample"
    check 板厚少一位 "$original" 2 '细于图说分位'
    chart_sample="$side/柷小样.txt"
    page_sample="$work/雅"
    sed 's/如漆桶方二尺四寸/如漆桶方二尺五寸/' "$side/尔雅鼓句.txt" > "$page_sample"
    check 雅注改宽 "$original" 1 '注疏250、180' '旁孔等于口底差 有差'
)
check_wood_stop() (
    mode=--敔式读尺
    side="$here/../影本旁证/木音两本"
    check 敔原读 "$original" 1 '鼓「敔」谓之「籈」，底稿器名「」' '座长360 广180 高100 趺高广20分' '图说27齿，注疏27，底稿两引27、27' '长100 广10 厚1分' '析12茎，竹木长比12/5'
    cmp "$work/回单" "$here/验例/敔式读尺回单.txt"
    change_row 2262 '所以鼓謂之籈' '所以鼓敔謂之籈'
    cp "$work/试本" "$work/敔"
    original="$work/敔"
    check 敔补名 "$original" 0 '底稿器名「敔」 合1'
    cmp "$work/回单" "$here/验例/敔式读尺依影回单.txt"
    change_row 2262 '二十七鉏錯刻' '二十八鉏錯刻'
    check 独改一齿 "$work/试本" 1 '底稿两引28、27'
    change_row 2262 '析為十二莖' '析為十一莖'
    check 少一茎 "$work/试本" 1 '析11茎，竹木长比12/5'
    chart_sample="$work/图"
    sed 's/三尺六寸/三尺五寸/' "$side/敔小样.txt" > "$chart_sample"
    check 座长改而宽不改 "$original" 1 '长广比35/18'
    sed 's/長尺廣寸厚分/長一尺廣一寸厚一分/' "$side/敔小样.txt" > "$chart_sample"
    check 补三个一 "$original" 0 '长100 广10 厚1分'
    sed 's/廣寸厚分/廣寸厚二分/' "$side/敔小样.txt" > "$chart_sample"
    check 厚加倍 "$original" 1 '广厚比5'
    sed 's/廣寸厚分/廣寸厚/' "$side/敔小样.txt" > "$chart_sample"
    check 尺度省单位 "$original" 2 '空尺度'
    chart_sample="$side/敔小样.txt"
    page_sample="$work/注"
    sed 's/^尺櫟之/二尺櫟之/' "$side/尔雅鼓句.txt" > "$page_sample"
    check 注改木长 "$original" 1 '注疏木长200，底稿木长100'
)
check_wood_teeth() (
    mode=--敔背数齿
    side="$here/../影本旁证/木音两本"
    check 原图独数 "$original" 0 '断距4 最长连续0档' '绿低于110 峰27 谷27 顺次相间0' '绿低于150 峰27 谷28 顺次相间27' '断距8 最长连续6档' '哈佛原图读27齿，图说27，底稿两引27、27'
    cmp "$work/回单" "$here/验例/敔背数齿回单.txt"
    change_row 2262 '二十七齟齬' '二十六齟齬'
    check 书少一齿 "$work/试本" 1 '哈佛原图读27齿，图说27，底稿两引27、26'
    chart_sample="$side/敔背逐点.txt"
    page_sample="$work/齿"
    sed 's/二十七齒/二十八齒/' "$side/敔小样.txt" > "$page_sample"
    check 两图说同误 "$original" 1 '哈佛原图读27齿，图说28'
    page_sample=
    chart_sample="$work/点"
    # 临时遮去 x=885 起的末齿与收笔；另只遮齿尖，不动谷。
    perl -pe 'substr($_,4+3*(885-351),3*(920-885))="255"x35' "$side/敔背逐点.txt" > "$chart_sample"
    check 末齿整组遮去 "$original" 1 '哈佛原图读26齿，图说27'
    perl -pe 'if ($.<=4) {substr($_,4+3*(885-351),3*(920-885))="255"x35}' "$side/敔背逐点.txt" > "$chart_sample"
    check 只遮末峰 "$original" 2 '敔齿未定'
    sed '2s/^677 /678 /' "$side/敔背逐点.txt" > "$chart_sample"
    check 重录一行 "$original" 2 '缺读'
    sed '1s/^676 .../676 256/' "$side/敔背逐点.txt" > "$chart_sample"
    check 绿值越界 "$original" 2 '敔背绿值越界'
    sed '1s/.$//' "$side/敔背逐点.txt" > "$chart_sample"
    check 少一位 "$original" 2 '敔背行宽'
)
check_wood_hall() (
    mode=--堂上六器
    side="$here/../影本旁证/木音两本"
    check 六器原读 "$original" 1 '戛即敔，击即柷，合止柷敔。篇首柷 篇终敔' '折6（搏拊只记一器）' '竹2 匏1 土0 絲2 金1 石1 革3 木2' '列数与分属合' '合0/6'
    cmp "$work/回单" "$here/验例/堂上六器回单.txt"
    sed '2266s/戛即敵，擊即，/戛即敔，擊即柷，/;2266s/合止敔」，不思敔二器/合止柷敔」，不思柷敔二器/' "$original" >"$work/四名"
    check 只校释义 "$work/四名" 1 '篇首「祝」 篇终「」 合4/6'
    sed '2286s/擊祝三聲/擊柷三聲/;2286s/至一篇終，然後擽。/至一篇終，然後擽敔。/' "$work/四名" > "$work/六名"
    original="$work/六名"
    check 首尾依影 "$original" 0 '合6/6'
    cmp "$work/回单" "$here/验例/堂上六器依影回单.txt"
    change_row 2284 '簫管笙鏞鞉鼓' '塤管笙鏞鞉鼓'
    check 换箫为埙 "$work/试本" 1 '得6，共12' '竹1 匏1 土1' '具8类，缺「」' '列数与分属有差'
    change_row 2284 '簫管笙鏞鞉鼓' '管簫笙鏞鞉鼓'
    check 同属易序 "$work/试本" 1 '底稿下句管簫' '具7类，缺「土」' '列数与分属有差'
    change_row 2284 '止此十有二器' '止此十有三器'
    check 总数多一 "$work/试本" 1 '底稿载6、13' '列数与分属有差'
    change_row 2266 '六器皆堂上之樂' '五器皆堂上之樂'
    check 堂上少一 "$work/试本" 1 '底稿载5、12' '列数与分属有差'
    chart_sample="$work/上"
    sed 's/戛即敔擊即柷/戛即柷擊即敔/g' "$side/堂上两读.txt" > "$chart_sample"
    check 戛击对调 "$original" 1 '戛即柷，击即敔' '列数与分属有差'
    chart_sample="$side/堂上两读.txt"
    page_sample="$work/总"
    sed '4s/擊柷/擊祝/' "$side/十二器.txt" > "$page_sample"
    check 一处祝字 "$original" 1 '首尾同0'
    sed '3d' "$side/十二器.txt" > "$page_sample"
    check 缺篇首尾一页 "$original" 2 '哈佛90 '
)
check_slip_fold() (
    mode=--舂牍收合
    side="$here/../影本旁证/舂牍两本"
    src="$side/收合录.txt"
    check 收合可辨 "$original" 0 '可读11/12，试24向，候选1' '可读9/12，试24向，候选1' '逆读得第1简' '格3推以 格4推酒 格6推飽'
    cmp "$work/回单" "$here/验例/舂牍收合回单.txt"
    chart_sample="$work/收合"
    sed '1s/年萬子君德以飽既酒□醉既/既醉□酒既飽以德君子萬年/' "$src" > "$chart_sample"
    check 倒抄一页 "$original" 1 '顺读得第1简'
    sed '1s/萬子/萬父/' "$src" > "$chart_sample"
    check 一字错 "$original" 1 '哈佛83 可读11/12，试24向，候选0'
    sed '1s/年萬子君德以飽既酒□醉既/□□□□□□□□□□□既/' "$src" > "$chart_sample"
    check 仅留既字 "$original" 1 '哈佛83 可读1/12，试24向，候选2'
    sed '1s/年萬子君德以飽既酒□醉既/□□□□□□□□□□□□/' "$src" > "$chart_sample"
    check 遮遍一简 "$original" 2 '收合无字可读'
    sed '2s/年萬/萬/' "$src" > "$chart_sample"
    check 少一格 "$original" 2 '收合格数'
    chart_sample="$src"
    page_sample="$work/展开"
    sed '2s/以酒/甲酒/' "$side/../舂牍末简影录.txt" > "$page_sample"
    check 遮挡处只推 "$original" 0 '格3推甲'
    sed '2s/既醉/未醉/' "$side/../舂牍末简影录.txt" > "$page_sample"
    check 展开换明字 "$original" 1 '候选0'
    sed '3s/介爾景福○既醉以酒爾殽既/既醉以酒既飽以德君子萬年/' "$side/../舂牍末简影录.txt" > "$page_sample"
    check 两简同文 "$original" 1 '试24向，候选2'
    page_sample=
    change_row 2270 '二六編聯' '二五編聯'
    check 编数有异 "$work/试本" 1 '编联10 图说12 展开12简'
)
check_slip_band() (
    mode=--舂牍带位
    side="$here/../影本旁证/舂牍两本"
    src="$side/图下注.txt"
    raw="$side/简带逐点.txt"
    check 墨线原点 "$original" 0 '下21余1287，母1293' '夹住20分线 11/11' '仍全在带内 10/11' '收一像素 标位9 整段0，放一像素 标位11 整段11'
    cmp "$work/回单" "$here/验例/舂牍带位回单.txt"
    chart_sample="$work/图注"
    sed '2s/上端二寸/上端三寸/' "$src" > "$chart_sample"
    check 一页异数 "$original" 1 '图注同0' '夹住20分线 11/11'
    sed 's/上端二寸/上端三寸/' "$src" > "$chart_sample"
    check 两页同异数 "$original" 1 '图注同1' '夹住30分线 0/11'
    sed 's/孔長二分/孔長三分/' "$src" > "$chart_sample"
    check 孔长异数 "$original" 1 '仍全在带内 0/11'
    sed 's/各有一孔/各有二孔/' "$src" > "$chart_sample"
    check 两旁各二 "$original" 1 '推48孔'
    chart_sample="$src"
    page_sample="$work/逐点"
    sed '3s/171137222/171222137/' "$raw" > "$page_sample"
    check 下缘移一点 "$original" 0 '仍全在带内 11/11'
    sed '3s/125188/222222/' "$raw" > "$page_sample"
    check 上缘失墨 "$original" 2 '无清楚墨线'
    sed '2s/1345/1346/' "$raw" > "$page_sample"
    check 首尾错列 "$original" 2 '简首尾不对列'
    sed '3s/1385/1320/' "$raw" > "$page_sample"
    check 简隙逆次 "$original" 2 '横位失序'
    sed '1s/224/999/' "$raw" > "$page_sample"
    check 像素越界 "$original" 2 '绿值越界'
    sed '33,35d' "$raw" > "$page_sample"
    check 缺末简 "$original" 2 '简隙数与枚数不配'
)
check_slip_hand() (
    mode=--舂牍掌地
    side="$here/../影本旁证/舂牍两本"
    check 掌地分列 "$original" 1 '右手握上端，以下端撻於左手掌中' '以兩手築地' '音义空音孔下同1' '图与旧说分读合' '对考证1/3'
    cmp "$work/回单" "$here/验例/舂牍掌地回单.txt"
    change_row 2270 '械樂' '祴樂'
    check 单试乐名 "$work/试本" 1 '「春牘」' '对考证2/3'
    sed '2270s/春牘/舂牘/' "$work/试本" > "$work/依影"
    original="$work/依影"
    check 两字依影 "$original" 0 '对考证3/3'
    cmp "$work/回单" "$here/验例/舂牍掌地依影回单.txt"
    chart_sample="$work/图"
    sed 's/右手摠握/左手摠握/;s/左手掌/右手掌/' "$side/图下注.txt" > "$chart_sample"
    check 左右反执 "$original" 1 '图注同1，左手握上端，以下端撻於右手掌中'
    sed 's/摠握上端/摠握下端/;s/以下端/以上端/' "$side/图下注.txt" > "$chart_sample"
    check 上下反执 "$original" 1 '右手握下端，以上端'
    sed 's/非舂築/舂築/' "$side/图下注.txt" > "$chart_sample"
    check 漏非字 "$original" 1 '图说「舂築於地也」'
    chart_sample="$side/图下注.txt"
    page_sample="$work/周礼"
    sed 's/空音孔下同/空音空下同/' "$side/笙师经注疏.txt" > "$page_sample"
    check 音义换字 "$original" 1 '音义空音孔下同0'
    sed 's/以兩手築地/以兩手擊掌/g' "$side/笙师经注疏.txt" > "$page_sample"
    check 不许同改旧说 "$original" 1 '两空「以兩手擊掌」' '图与旧说分读有差'
    sed '1s/祴樂/械樂/' "$side/笙师经注疏.txt" > "$page_sample"
    check 单经变乐名 "$original" 1 '经「舂牘應雅以教械樂」'
    page_sample="$side/笙师经注疏.txt"
    extra_guan="$work/考证"
    sed '2s/祴樂/械樂/' "$side/考证录.txt" > "$extra_guan"
    check 只改国图考证 "$original" 1 '考证同0' '对考证3/3'
    sed '1d' "$side/考证录.txt" > "$extra_guan"
    check 缺考证一页 "$original" 2 '哈佛84'
)
check_slip_length() (
    mode=--舂牍两尺
    side="$here/../影本旁证/舂牍两本"
    check 两尺原句 "$original" 0 '大五六寸若分读为50或60分' '差580分，比35/6，商5余100分' '高出前数20分，低于后数80分'
    cmp "$work/回单" "$here/验例/舂牍两尺回单.txt"
    change_row 2270 '廣五六寸' '廣六五寸'
    check 旧广倒置 "$work/试本" 1 '底稿旧说广六五寸'
    change_row 2270 '一尺二寸，二六' '一尺三寸，二六'
    check 拟长增寸 "$work/试本" 1 '拟长130分 差570分，比70/13，商5余50分'
    chart_sample="$work/考证"
    sed '2s/七尺/八尺/' "$side/考证录.txt" > "$chart_sample"
    check 考证异长 "$original" 1 '考证同0'
    chart_sample="$side/考证录.txt"
    page_sample="$work/经"
    sed 's/短者一二尺/短者一三尺/g' "$side/笙师经注疏.txt" > "$page_sample"
    check 短者上界换字 "$original" 1 '低于后数180分'
    sed 's/短者一二尺/短者一尺二寸/g' "$side/笙师经注疏.txt" > "$page_sample"
    check 拒混短式 "$original" 2 '缺读'
    sed 's/五六寸/五十六寸/g' "$side/笙师经注疏.txt" > "$page_sample"
    check 拒读五十六 "$original" 2 '缺读'
    sed 's/長七尺短者/長六尺短者/g' "$side/笙师经注疏.txt" > "$page_sample"
    check 旧长整除 "$original" 1 '比5，商5余0分'
    sed '$s/長七尺短者/長六尺短者/' "$side/笙师经注疏.txt" > "$page_sample"
    check 只改疏句 "$original" 1 '疏「大五六寸長六尺短者一二尺」' '比35/6'
)
check_question_holdout() (
    mode=--或问撤窗
    ink="$here/../影本旁证/或问两本/字点.txt"
    check 撤窗原列 "$ink" 1 '撤鏞乙 十问鞉 九月篴' '撤篴甲 十问鏞 九月篪' '另撤第90页两处暂读鏞的字窗 十问鞉 九月篴' '十问13/14 九月13/14。有同字可比的样窗互认5/5'
    cmp "$work/回单" "$here/验例/或问撤窗回单.txt"
    head -16 "$ink" >"$work/原列"
    check 不用偏移窗 "$work/原列" 1 '样窗互认5/5'
    cmp "$work/回单" "$here/验例/或问撤窗回单.txt"
    awk 'NR==1{a=$2;next} NR==2{print "十问",$2; $2=a} {print}' "$work/原列" >"$work/交换"
    check 只换疑字 "$work/交换" 1 '全列 十问篴 九月鏞' '撤鏞乙 十问篴 九月鞉' '撤篴甲 十问篪 九月鏞'
    awk 'NR==4{m=$2} NR==6{$2=m} {print}' "$work/原列" >"$work/并列"
    check 重影拒猜 "$work/并列" 1 '全列 十问□ 九月篴' '同原候 十问0/14'
    sed '13d' "$work/原列" >"$work/少窗"
    check 漏对照窗 "$work/少窗" 2 '字窗次序'
)
check_question_ink() (
    mode=--或问辨名
    side="$here/../影本旁证/或问两本"
    ink="$side/字点.txt"
    old="$side/../舂牍末简影录.txt"
    check 两窗原录 "$original" 1 '十问 最小差首见鏞乙，同差1窗' '九月 最小差首见篴甲，同差1窗' '移窗0,1 十问鏞 九月篪' '十问9/9 九月6/9' '十问旧录□，图候鏞' '九月旧录□，图候篴'
    cmp "$work/回单" "$here/验例/或问辨名回单.txt"
    chart_sample="$ink"
    page_sample="$work/补字"
    sed 's/十問管籥竽□/十問管籥竽鏞/;s/九月學籥□/九月學籥篴/' "$old" > "$page_sample"
    check 两个候字试填 "$original" 0 '十问旧录鏞，图候鏞' '九月旧录篴，图候篴'
    cmp "$work/回单" "$here/验例/或问辨名试读回单.txt"
    change_row 2284 '簫管笙鏞鞉鼓' '簫管笙鍾鞉鼓'
    check 同卷引名独改 "$work/试本" 1 '图候鏞，内九笙后鍾'
    sed 's/十問管籥竽□/十問管籥竽篴/;s/九月學籥□/九月學籥鏞/' "$old" > "$page_sample"
    check 两字误换 "$original" 1 '十问旧录篴，图候鏞' '九月旧录鏞，图候篴'
    page_sample="$old"
    chart_sample="$work/墨"
    awk 'NR==4{m=$2} NR==6{$2=m} {print}' "$ink" > "$chart_sample"
    check 并列不猜 "$original" 1 '十问 最小差首见鏞乙，同差2窗' '十问旧录□，图候□'
    awk 'NR==1{a=$2;next} NR==2{print "十问",$2; $2=a} {print}' "$ink" > "$chart_sample"
    check 只换两处墨迹 "$original" 1 '十问旧录□，图候篴' '九月旧录□，图候鏞'
    sed '1s/ [0-9][0-9][0-9]/ 256/' "$ink" > "$chart_sample"
    check 绿值溢界 "$original" 2 '绿值越界'
    sed '1s/ [0-9][0-9][0-9]/ /' "$ink" > "$chart_sample"
    check 缺一点 "$original" 2 '字窗点数'
    sed '1s/[0-9]/2/g' "$ink" > "$chart_sample"
    check 空白窗 "$original" 2 '字窗无墨'
    sed '17d' "$ink" > "$chart_sample"
    check 缺偏移窗 "$original" 2 '字窗次序'
)
check_question_size() (
    mode=--六经策长
    side="$here/../影本旁证/或问两本"
    rite="$side/仪礼策句.txt"
    check 两母原句 "$original" 1 '第五答 240 120 240，左疏 240 120 240' '孝经120分反推240分，论语80分反推240分' '仪疏120分，半之60余0，3分居1得40余0' '第五答240分，半之120余0，3分居1得80余0'
    cmp "$work/回单" "$here/验例/六经策长回单.txt"
    chart_sample="$side/第五答.txt"
    page_sample="$work/仪"
    sed 's/春秋策皆尺二寸/春秋策皆二尺四寸/' "$rite" > "$page_sample"
    check 六经同母试读 "$original" 0 '仪疏240分，半之120余0，3分居1得80余0'
    cmp "$work/回单" "$here/验例/六经策长试读回单.txt"
    change_row 2270 '策長二尺四寸' '策長二尺三寸'
    check 底稿异尺 "$work/试本" 1 '底稿策230牍120分'
    extra_guan="$work/左"
    sed 's/皆稱長二尺四寸/皆稱長二尺三寸/' "$side/左传策句.txt" > "$extra_guan"
    check 只改左疏 "$original" 1 '左疏 240 120 230'
    extra_guan=
    chart_sample="$work/图"
    sed '2s/孝經一尺二寸/孝經一尺三寸/' "$side/第五答.txt" > "$chart_sample"
    check 只改国图 "$original" 1 '摘句同0'
    sed 's/孝經一尺二寸/孝經一尺三寸/' "$side/第五答.txt" > "$chart_sample"
    check 双页同改 "$original" 1 '摘句同1' '孝经130分反推260分，论语80分反推240分'
    chart_sample="$side/第五答.txt"
    sed 's/春秋策皆尺二寸/春秋策皆二尺四寸一分/' "$rite" > "$page_sample"
    check 两路商同余一 "$original" 1 '仪疏241分，半之120余1，3分居1得80余1，对孝经与论语0/2'
    sed 's/春秋策皆尺二寸/春秋策皆二尺四寸/;s/三分居一/三分居二/' "$rite" > "$page_sample"
    check 居二反求 "$original" 1 '论语80分反推120分' '3分居2得160余0'
    sed 's/春秋策皆尺二寸/春秋策皆二尺四寸/;s/三分居一/七分居三/' "$rite" > "$page_sample"
    check 反求留分 "$original" 1 '论语80分反推560/3分' '7分居3得102余6'
    sed 's/春秋策皆尺二寸/春秋策皆二尺一尺/' "$rite" > "$page_sample"
    check 拒重尺 "$original" 2 '二尺一尺'
)
check_question_page() (
    mode=--百名分书
    side="$here/../影本旁证/或问两本"
    fig="$side/第五答.txt"
    rite="$side/仪礼策句.txt"
    check 原界三引 "$original" 0 '99名方 100名策 101名策' '事有大小非言字有多少' '叠用上句则100名得「策方」'
    cmp "$work/回单" "$here/验例/百名分书回单.txt"
    chart_sample="$work/影"
    sed 's/不及百名書於方/不及九十九名書於方/' "$fig" > "$chart_sample"
    check 少一留空 "$original" 1 '重0 空1。 99名空 100名策'
    sed 's/百名以上書於策/九十九名以上書於策/' "$fig" > "$chart_sample"
    check 早一重收 "$original" 1 '重1 空0。 98名方 99名策方 100名策'
    sed 's/百名以上書於策/百名以上書於方/;s/不及百名書於方/不及百名書於策/' "$fig" > "$chart_sample"
    check 互换方策 "$original" 1 '99名策 100名方 101名方'
    sed '2s/不及百名/不及九十名/' "$fig" > "$chart_sample"
    check 影句异界 "$original" 1 '摘句同0' '重0 空0'
    chart_sample="$fig"
    page_sample="$work/礼"
    sed '1s/不及百名/不及九十名/' "$rite" > "$page_sample"
    check 仪礼异界 "$original" 1 '仪礼经 100以上书策 不及90书方。重0 空10'
    sed 's/以其百名以下/以其九十九名以下/' "$rite" > "$page_sample"
    check 疏句另验 "$original" 1 '仪疏另有「99名以下」' '叠用上句则100名得「策」'
    sed '1s/不及百名/百名以下/' "$rite" > "$page_sample"
    check 不许改不及 "$original" 2 '不及'
    page_sample="$rite"
    extra_guan="$work/左"
    sed 's/事有大小非言字有多少/事有大小即言字有多少/' "$side/左传策句.txt" > "$extra_guan"
    check 不按事大小算字 "$original" 1 '左疏「事有大小即言字有多少」'
)
check_question_lines() (
    mode=--一简容字
    side="$here/../影本旁证/或问两本"
    rite="$side/仪礼策句.txt"
    old="$side/../舂牍末简影录.txt"
    check 三种容字 "$original" 0 '129字加8圈及题7字得144格' '商4余9需5简，分章另起8简' '商16余1需17简，分章另起17简' '商10余9需11简，分章另起16简' '商12余0需12简'
    cmp "$work/回单" "$here/验例/一简容字回单.txt"
    change_row 2270 '二六編聯' '二五編聯'
    check 编联另计 "$work/试本" 1 '底稿编10，图说12枚'
    chart_sample="$work/图"
    sed 's/所容一行/所容二行/' "$side/第五答.txt" > "$chart_sample"
    check 误作两行 "$original" 1 '简容2行'
    chart_sample="$side/第五答.txt"
    page_sample="$work/礼"
    sed 's/三十字一簡/四十三字一簡/' "$rite" > "$page_sample"
    check 整尽不多开 "$original" 1 '每简43。诗字连排 商3余0需3简'
    sed 's/一簡八字/一簡九字/' "$rite" > "$page_sample"
    check 篆书多一字 "$original" 1 '每简9。诗字连排 商14余3需15简'
    page_sample="$rite"
    extra_guan="$work/末"
    sed 's/君子有孝子。/君子孝子。/' "$old" > "$extra_guan"
    if cmp -s "$old" "$extra_guan"; then echo "试本未删字" >&2; exit 1; fi
    check 经少一字 "$original" 1 '诗128字' '章长合7/8' '商16余0需16简'
    sed '2s/以酒/以水/' "$old" > "$extra_guan"
    check 等长异文不冒判 "$original" 0 '章长合8/8'
    sed '3s/福○既/福既○/' "$old" > "$extra_guan"
    check 同格移圈 "$original" 1 '章长合6/8'
    sed '2s/以酒/酒/' "$old" > "$extra_guan"
    check 简栏不齐 "$original" 2 '首简11格'
    sed '3s/福○既/福甲既/' "$old" > "$extra_guan"
    check 漏圈不补 "$original" 2 '缺读'
)
check_drum_ratios() (
    mode=--鼓腹两解
    side="$here/../影本旁证/鼓腹两解"
    check 鼓腹原录 "$original" 1 '底稿「鞀鼓」，周礼「鼖鼓」，注疏「鼖鼓」' '读400/3分，算400/3分，合' '两旁中径「六尺六寸三分寸之二」读2000/3分' '加围中径「五尺三寸三分寸之一」读1600/3分' '加围一旁「六寸三分寸之二」读200/3分' '五项分寸合5。两旁弃666余2/3分，舍667，刊666。加围弃533余1/3分，舍533，朱引533' '反求每版中广，两旁法100分，加围法80分。朱注中广100分' '尺度与分法合，鼓名有差'
    cmp "$work/回单" "$here/验例/鼓腹两解回单.txt"
    change '誤也】謂之鞀鼓' '誤也】謂之鼖鼓'
    cp "$work/试本" "$work/改名"
    check 只随经名 "$work/改名" 0 '尺度与分法合，鼓名合'
    cmp "$work/回单" "$here/验例/鼓腹依经回单.txt"
    change '中間廣一尺厚三寸' '中間廣八寸厚三寸'
    check 改中版宽 "$work/试本" 1 '朱注中广80分' '尺度与分法有差'
    change '共該徑六尺六寸六分' '共該徑六尺六寸七分'
    check 改刊为舍 "$work/试本" 1 '舍667，刊667' '尺度与分法有差'
    change '一周共二十版' '一周共十九版'
    check 版数不合 "$work/试本" 1 '19版端合1140分' '尺度与分法有差'
    chart_sample="$work/经"
    sed 's/中圍加三之一/中圍加四之一/' "$side/周礼鼓句.txt" > "$chart_sample"
    check 只改经分 "$work/改名" 1 '尺度与分法有差，鼓名合'
    chart_sample="$side/周礼鼓句.txt"
    page_sample="$work/疏"
    sed 's/徑五尺三寸三分寸之一/徑五尺三寸三分寸之二/' "$side/周禮注疏鼓句.txt" > "$page_sample"
    check 错一分子 "$work/改名" 1 '读1610/3分，算1600/3分，差' '五项分寸合4'
    sed 's/版穹六寸三分寸之二/版穹六寸三分寸之三/' "$side/周禮注疏鼓句.txt" > "$page_sample"
    check 尾满一寸 "$work/改名" 2 '分寸尾不小于一寸'
    sed 's/版穹一尺三寸三分寸之一/版穹一尺三寸三分/' "$side/周禮注疏鼓句.txt" > "$page_sample"
    check 丢分寸 "$work/改名" 2 '分寸之'
    sed 's/圍三徑一/圍四徑一/' "$side/周禮注疏鼓句.txt" > "$page_sample"
    check 疏围换率 "$work/改名" 1 '加围一旁「六寸三分寸之二」读200/3分，算0分，差' '疏围4径1' '尺度与分法有差'
    sed 's/則中圍十六尺/則中圍十五尺/' "$side/周禮注疏鼓句.txt" > "$page_sample"
    check 中围误尺 "$work/改名" 1 '五项分寸合5' '尺度与分法有差'
    sed 's/彼據一相/彼據兩相/' "$side/周禮注疏鼓句.txt" > "$page_sample"
    check 疏文错指 "$work/改名" 2 '疏分两说'
)
check_drum_figures() (
    mode=--三鼓图读
    side="$here/../影本旁证/鼓腹两解"
    check 两本三图 "$original" 0 '哈佛69右 腔800 端400 中666分' '国图406左 腔1200 端400 中666分' '国图408右 腔660 端400 中666分' '四处正文合4，六图长与端合6。中径合两旁6、合加围0。回推一寻800分'
    cmp "$work/回单" "$here/验例/三鼓图读回单.txt"
    change '兩面相距丈二。】鼓四尺' '兩面相距丈三。】鼓四尺'
    check 底稿换丈 "$work/试本" 1 '六图长与端合4' '回推一寻900分'
    change '長尋有四尺，【兩面相距丈二' '長尋有五尺，【兩面相距丈二'
    check 只动寻外 "$work/试本" 1 '六图长与端合6' '回推一寻700分'
    change '即上文六尺六寸六分是也' '即上文六尺六寸七分是也'
    check 复载不合 "$work/试本" 1 '四处正文合2' '中径合两旁6'
    chart_sample="$work/影"
    sed '1s/六尺六寸六分/五尺三寸三分/' "$side/三鼓图.txt" > "$chart_sample"
    check 单图换法 "$original" 1 '中径合两旁5、合加围1'
    sed 's/六尺六寸六分/五尺三寸三分/g' "$side/三鼓图.txt" > "$chart_sample"
    check 两本同换 "$original" 1 '中径合两旁0、合加围6'
    sed '5s/一丈二尺/二丈二尺/' "$side/三鼓图.txt" > "$chart_sample"
    check 丈位移一 "$original" 1 '国图406左 腔2200' '六图长与端合5'
    sed '6s/各徑四尺/各徑三尺/' "$side/三鼓图.txt" > "$chart_sample"
    check 晋图端径 "$original" 1 '国图408右 腔660 端300' '六图长与端合5'
    sed '1s/右/左/' "$side/三鼓图.txt" > "$chart_sample"
    check 图位重左 "$original" 2 '图页位置不合'
    cat "$side/三鼓图.txt" "$side/三鼓图.txt" > "$chart_sample"
    check 图多一遍 "$original" 2 '图中多录'
    chart_sample="$side/三鼓图.txt"
    page_sample="$work/句"
    sed '4s/五尺三寸三分/五尺三寸四分/' "$side/鼓径两载.txt" > "$page_sample"
    check 只换旧说 "$original" 1 '国图409 复载合0' '四处正文合3'
    head -3 "$side/鼓径两载.txt" > "$page_sample"
    check 少一载 "$original" 2 '缺读'
)
check_bell_studs() (
    mode=--钟枚分区
    side="$here/../影本旁证/钟制两本"
    check 枚数原录 "$original" 1 '前18 后18 共36 对刊36' '试排28种，上下同数4种，三宽同数1种' '2面各36 合72' '底稿「海面」存疑'
    cmp "$work/回单" "$here/验例/钟枚分区回单.txt"
    change '舊謂海面三十六枚' '舊謂每面三十六枚'
    cp "$work/试本" "$work/每"
    original="$work/每"
    check 每面依影 "$original" 0 '朱引「每面36枚」' '哈佛57' '国图394'
    cmp "$work/回单" "$here/验例/钟枚依影回单.txt"
    change '前左前右，後左後右，分作四區' '前左前右，後左後左，分作四區'
    check 有四名却重左 "$work/试本" 2 '重方位'
    change '分作四區，每區九枚' '分作五區，每區九枚'
    check 题区五 "$work/试本" 1 '见4区 刊5区'
    change '分作四區，每區九枚' '分作四區，每區八枚'
    check 每区八 "$work/试本" 1 '前16 后16 共32 对刊36' '均分商2余2'
    change '兩面，共計三十六枚' '兩面，共計七十二枚'
    check 把旧总给朱 "$work/试本" 1 '共36 对刊72'
    change '三寬兩窄，互相間隔' '三寬一窄，互相間隔'
    check 少一窄 "$work/试本" 1 '每区5层'
    change '寬處安乳，窄處無乳' '寬處無乳，窄處安乳'
    check 宽窄互换 "$work/试本" 2 '宽窄之用'
    chart_sample="$side/钟枚.txt"
    page_sample="$work/旧注"
    sed 's/面皆三十六/面皆十八/' "$side/周禮注疏摘句.txt" > "$page_sample"
    check 注疏不同 "$original" 1 '2面各18 合36'
    sed 's/每處有九/每處有七/' "$side/周禮注疏摘句.txt" > "$page_sample"
    check 每面有余 "$original" 1 '每面5处余1'
    page_sample=
    chart_sample="$work/影"
    sed '2s/每面/海面/' "$side/钟枚.txt" > "$chart_sample"
    check 只改国图 "$original" 1 '舊謂海面三十六枚其說非是' '与所验句差'
    head -1 "$side/钟枚.txt" > "$chart_sample"
    check 少一影 "$original" 2 '瑟谱缺读'
)
check_bell_depth() (
    mode=--钟遂辨厚
    side="$here/../影本旁证/钟制两本"
    check 遂深原录 "$original" 0 '纸量 21/21' '刊唇「三分厘」相容1 试读「三分二厘」' '大唇若据800毫，遂深4/3分' '大体若据400毫，遂深2/3分' '小唇若据320毫，遂深8/15分' '小体若据160毫，遂深4/15分，至毫商26余2/3毫，弃余26 舍余27'
    cmp "$work/回单" "$here/验例/钟遂辨厚回单.txt"
    change '小鍾唇厚三分厘，體厚一分六厘' '小鍾唇厚三分二釐，體厚一分六厘'
    check 唇厚依影 "$work/试本" 0 '刊唇「三分二釐」相容1'
    change '小鍾唇厚三分厘，體厚一分六厘' '小鍾唇厚三分三厘，體厚一分六厘'
    check 唇厚错一厘 "$work/试本" 1 '刊唇「三分三厘」相容0'
    change '小鍾唇厚三分厘，體厚一分六厘' '小鍾唇厚三分厘，體厚一分七厘'
    check 体厚不回 "$work/试本" 1 '刊体倍还340毫，刊唇「三分厘」相容0'
    change '折為十折，取其一折，裁作兩段' '折為九折，取其一折，裁作兩段'
    check 只改纸折 "$work/试本" 1 '大唇若据800毫'
    change '裁作兩段，各以一段' '裁作三段，各以一段'
    check 唇分三段 "$work/试本" 2 '瑟谱缺读'
    change '六分其厚，以其一為之深而圜之' '六分其厚，以其二為之深而圜之'
    check 一改二 "$work/试本" 1 '本句六分其厚，以其二' '小体若据160毫，遂深8/15分'
    change '六分其厚，以其一為之深而圜之' '十二分其厚，以其二為之深而圜之'
    check 比同法异 "$work/试本" 1 '本句十二分其厚，以其二' '小体若据160毫，遂深4/15分'
    chart_sample="$side/钟厚.txt"
    page_sample="$work/礼"
    sed 's/六分其厚/五分其厚/' "$side/周礼摘句.txt" > "$page_sample"
    check 周礼分五 "$original" 1 '周礼五分其厚'
    page_sample="$side/周礼摘句.txt"
    extra_guan="$work/注"
    sed 's/所擊之處/所懸之處/' "$side/周禮注疏摘句.txt" > "$extra_guan"
    check 所在移位 "$original" 1 '疏指所懸之處'
    extra_guan=
    chart_sample="$work/影"
    sed 's/三分二釐/三分三釐/g' "$side/钟厚.txt" > "$chart_sample"
    check 两影同异 "$original" 1 '相容1 试读「三分二厘」' '与所验句差'
    sed 's/国图396/国图397/' "$side/钟厚.txt" > "$chart_sample"
    check 反查错页 "$original" 2 '影页题'
)
check_bell_band() (
    mode=--设旋取位
    side="$here/../影本旁证/钟制两本"
    check 取位原录 "$original" 0 '整毫候选6个 7995 7996 7997 7998 7999 8000' '商888余8/9毫，弃余888 舍余889' '三刊合比柄短12毫' '先至厘 同弃相减890毫' '先至毫 同弃相减889毫' '同弃至「丝」，同舍至「丝」' '下节弃至毫得2666毫，束广舍至毫得1778毫' '能弃至两刊厘数121对，末弃合80 末舍合9' '每折整纤商26666666余2，合长10对，可配束广110组，末弃或舍合刊70组，不细于毫0组。最粗至丝' '上53333/10 + 广1778 + 距8887/10 = 8000毫'
    cmp "$work/回单" "$here/验例/设旋取位回单.txt"
    change '下距柄根八分八厘八毫' '下距柄根八分八厘九毫'
    check 下距改舍 "$work/试本" 1 '弃余888 舍余889，刊889' '同弃至「毫」'
    change '下距柄根八分八厘八毫' '下距柄根八分九厘'
    check 两刊直接减 "$work/试本" 1 '刊890' '同弃至「厘」'
    change '束子圍圓一尺二寸' '束子圍圓一尺一寸'
    check 束围失配 "$work/试本" 1 '整毫候选6个' '存0个'
    change '鍾柄長八寸者，其柄根下圍圓' '鍾柄長九寸者，其柄根下圍圓'
    check 藏数改九寸 "$work/试本" 1 '存1个，柄8000毫' '揭柄9000毫'
    change '廣九分柄之二' '廣九分柄之三'
    check 下节无余 "$work/试本" 2 '束广不小于下节'
    change '廣九分柄之二' '廣十八分柄之四'
    check 等值换率 "$work/试本" 1 '与所验句差' '下距恰值8000/9毫'
    change '上距柄稍五寸三分三厘' '上距柄稍五寸三分四厘'
    check 只动上距 "$work/试本" 1 '三刊合比柄短2毫'
    change '謂其二折五寸三分三厘為上節' '謂其二折五寸三分四厘為上節'
    check 只动上节 "$work/试本" 1 '下节弃至毫得2666毫，束广舍至毫得1778毫' '合长0对，可配束广0组，末弃或舍合刊0组'
    change '謂其一折二寸六分六厘為下節' '謂其一折二寸六分五厘為下節'
    check 一折两载不同 "$work/试本" 1 '整毫候选0个'
    change '高廣一寸七分七厘' '高廣一寸七分厘'
    check 刻字残 "$work/试本" 2 '瑟谱缺读'
    chart_sample="$work/影"
    sed '1s/八分八釐八毫/八分八釐九毫/' "$side/设旋.txt" > "$chart_sample"
    check 单改影距 "$original" 1 '与所验句差'
    cat "$side/设旋.txt" "$side/设旋.txt" > "$chart_sample"
    check 影页重抄 "$original" 2 '影页余行'
)
check_se_gap() (
    mode=--瑟谱辨距
    words="$here/../影本旁证/国图00740/两页指字.txt"
    light="$here/../影本旁证/国图00740/两页指字绿值.txt"
    chart_sample=$words
    page_sample=$light
    check 两页同量 "$original" 0 '十五段商54余12' '十五段商17余1' '分句合稿3/3，单用连白独分0/6' '哈佛独分3/124，国图独分0/108，同界同分0/93' '哈佛可分界 180 181 182'
    cmp "$work/回单" "$here/验例/瑟谱辨距回单.txt"
    change '正應正和正應〓正和正應〓正應正和正應' '正應正和〓正應正和正應〓正應正和正應'
    check 挪首界不改指 "$work/试本" 1 '分句合稿0/3' '同界同分0/93'
    change '滄浪之水清兮，之水清兮，可以濯我纓兮！' '滄浪之水清兮之水清兮可以濯我纓兮！'
    check 清词撤逗号 "$work/试本" 0 '分句合稿3/3'
    cmp "$work/回单" "$here/验例/瑟谱辨距回单.txt"
    change '滄浪之水清兮，之水清兮，可以濯我纓兮！' '滄浪之水清，之水清兮，可以濯我纓兮！'
    check 清词失一兮 "$work/试本" 2 '瑟谱缺读「兮」'
    chart_sample="$work/指字"
    sed '2s/正和/正正/' "$words" > "$chart_sample"
    check 仅改国图一和 "$original" 1 '分句合稿2/3'
    chart_sample=$words
    page_sample="$work/量"
    sed '1s/^.../256/' "$light" > "$page_sample"
    check 绿值越界 "$original" 2 '绿值越界'
    sed '1s/^.//' "$light" > "$page_sample"
    check 缺一位 "$original" 2 '绿值行宽'
    sed '1s/./Q/' "$light" > "$page_sample"
    check 混字 "$original" 2 '绿值非数'
    sed '1p' "$light" > "$page_sample"
    check 重一行 "$original" 2 '绿值行宽'
    sed '$p' "$light" > "$page_sample"
    check 末行有余 "$original" 2 '余量行'
    sed 's/[0-9]/0/g' "$light" > "$page_sample"
    check 一片墨 "$original" 2 '哈佛同形窗不足'
    # 人造两道宽白带。只改试量，原图不动。
    awk '(NR>=294&&NR<=313)||(NR>=513&&NR<=532)||(NR>=912&&NR<=922)||(NR>=980&&NR<=990){gsub(/[0-9][0-9][0-9]/,"255")}1' "$light" > "$page_sample"
    check 人造留白 "$original" 1 '分句合稿3/3，单用连白独分6/6'
)
check_qin_blind() (
    mode=--琴栏倒题
    glyph="$here/../影本旁证/十八首逐字影录.txt"
    sample="$here/验例/琴字去签.txt"
    awk '/^長 |^短 /{print}' "$glyph" | LC_ALL=C sort > "$work/散"
    cmp "$work/散" "$sample"
    chart_sample=$sample
    check 散栏反查 "$original" 0 '散栏1 短 首格12 前二1 全栏1 九徽按四散七' '前二独定36/36 全栏独定36/36 所见18题 长短齐18 重栏0 字疑栏2'
    cmp "$work/回单" "$here/验例/琴栏倒题回单.txt"
    cp "$work/回单" "$work/实单"
    chart_sample="$work/改"
    sed '1s/九/疑/g' "$sample" > "$chart_sample"
    check 徽号全隐 "$original" 1 '散栏1 短 首格12 前二2 全栏2 未定' '全栏独定35/36'
    sed '1s/日七四$/日四七/' "$sample" > "$chart_sample"
    check 末格独错 "$original" 1 '散栏1 短 首格12 前二1 全栏0 未定'
    sed '1d;2p' "$sample" > "$chart_sample"
    check 同栏替代 "$original" 1 '全栏独定36/36 所见18题 长短齐17 重栏1'
    sed -e '1s/四/五/g' -e '20s/四/五/g' "$sample" > "$chart_sample"
    check 同改两栏仍自洽 "$original" 0 '全栏1 九徽按五散七' '所见18题 长短齐18 重栏0'
    cp "$work/回单" "$work/替单"
    head -n 35 "$sample" > "$chart_sample"
    check 只收三十五栏 "$original" 2 '瑟谱缺读'
    mode=--琴栏揭题
    chart_sample=$sample
    page_sample="$work/实单"
    check 原签逐行 "$glyph" 0 '逐栏揭题36/36'
    cmp "$work/回单" "$here/验例/琴栏揭题回单.txt"
    page_sample="$work/替单"
    check 揭出两栏 "$glyph" 1 '反查九徽按五散七 原签九徽按四散七' '逐栏揭题34/36'
    sed -e '1s/四/五/g' -e '20s/四/五/g' "$sample" > "$work/改"
    chart_sample="$work/改"
    check 原录无替栏 "$glyph" 2 '原录无此栏'
    chart_sample=$sample
    page_sample="$work/实单"
    sed -e '9s/按一散三/按二散四/' -e '10s/按二散四/按一散三/' "$glyph" > "$work/移签"
    extra_guan="$work/国图签"
    sed '1s/三$/四/' "$here/../影本旁证/国图00740/操缦题签.txt" > "$extra_guan"
    check 国图短栏一签 "$glyph" 1 '逐栏揭题36/36，国图题签35/36'
    sed '1s/611/612/' "$here/../影本旁证/国图00740/操缦题签.txt" > "$extra_guan"
    check 国图错页 "$glyph" 2 '瑟谱缺读「611 」'
    extra_guan=
    check 两签互换 "$work/移签" 1 '逐栏揭题32/36'
    sed '1d;2p' "$sample" > "$work/改"
    chart_sample="$work/改"
    check 揭题重抄 "$glyph" 2 '揭题重栏'
)
check_qin_both() (
    mode=--琴谱两本
    glyph="$here/../影本旁证/十八首逐字影录.txt"
    mark="$here/../影本旁证/十八首旁点影录.txt"
    sample="$here/../影本旁证/国图00740/操缦四栏.txt"
    chart_sample=$glyph
    page_sample=$mark
    extra_guan=$sample
    check 四栏据书 "$original" 0 '十徽按一散三短2 應推中十勹一/空' '哈佛疑凵四/點〔疑〕 国图艹凵四/點〔合〕' '哈佛艹勹疑/點〔疑〕 国图艹勹四/點〔合〕' '九徽按一散四長12 應推中九勹一/空' '哈佛明合518 待辨4，国图4栏明合58/58，原疑获旁证4，另有差疑项0，书义合1'
    cmp "$work/回单" "$here/验例/琴谱两本回单.txt"
    extra_guan="$work/四栏"
    awk '{v[NR]=$0}END{for(i=NR;i>0;i--)print v[i]}' "$sample" > "$extra_guan"
    check 对调页栏 "$original" 0 '原疑获旁证4'
    sed '1s/點空/空點/' "$sample" > "$extra_guan"
    check 八点仍八点 "$original" 1 '十徽按一散三短1 正推艹凵三/點' '国图中十勹一/點〔差〕' '原疑获旁证3'
    sed '2s/艹凵四/疑凵四/' "$sample" > "$extra_guan"
    check 两本俱疑 "$original" 1 '国图疑凵四/點〔疑〕' '原疑获旁证3'
    sed '3s/日四七 艹勹四 大十/日四七 艹勹五 大十/' "$sample" > "$extra_guan"
    check 弦号改五 "$original" 1 '十徽按七散四短9' '国图艹勹五/點〔差〕' '原疑获旁证3'
    sed '4s/點空點空點空點空點空點空/點空點空點空點空點空點點/' "$sample" > "$extra_guan"
    check 十二添点 "$original" 1 '九徽按一散四長12' '国图中九勹一/點〔差〕'
    chart_sample="$work/字"
    sed '34s/日三一/日一三/' "$glyph" > "$chart_sample"
    sed '1s/日三一/日一三/' "$sample" > "$extra_guan"
    check 两本同倒撮弦 "$original" 1 '同推日三一/點 哈佛日一三/點〔差〕 国图日一三/點〔差〕'
    chart_sample=$glyph
    sed '1s/611/613/' "$sample" > "$extra_guan"
    check 四栏换页 "$original" 2 '两本错页'
    sed -n '1p;1p;3p;4p' "$sample" > "$extra_guan"
    check 国图复题 "$original" 2 '国图重栏'
    sed '2s/點空 /點空空 /' "$sample" > "$extra_guan"
    check 字旁多迹 "$original" 2 '国图余点'
    extra_guan=$sample
    page_sample="$work/点"
    sed '1s/按一/按二/' "$mark" > "$page_sample"
    check 两录错题 "$original" 2 '第46页 十徽按一散三'
    page_sample=$mark
    change '一章之間，細節有八，象八卦也' '一章之間，細節有七，象八卦也'
    check 章内改七 "$work/试本" 1 '另有差疑项36'
)
check_guanbiao() (
    mode=$1
    name=${mode#--}
    if [ "$mode" != --管表补圈 ]; then
        check "${name}底稿" "$original" 2 '缺读'
        cmp "$work/回单" "$here/验例/${name}回单.txt"
        sed '1410s/嫠/釐/' "$original" > "$work/依影"
        check "${name}依影" "$work/依影" 0 '合'
        cmp "$work/回单" "$here/验例/${name}依影回单.txt"
    fi
    case "$mode" in
    --管表辨进)
        sed -n '892,988p;1012p;1340,1538p' "$original" | sed 's/△正律黃鍾長[^】]*】/△正律黃鍾長□【□】/g' > "$work/隐题"
        cmp "$work/隐题" "$here/验例/六表隐题.txt"
        check 六题俱遮 "$work/隐题" 2 '表2 长可行1法 径可行2法 同取1解 9/9/9/弃/6561/' '表3 长可行1法 径可行2法 同取1解 10/10/10/弃/9000/'
        cmp "$work/回单" "$here/验例/管表辨进回单.txt"
        sed 's/嫠/釐/' "$work/隐题" > "$work/试本"
        check 隐题依影 "$work/试本" 0 '六表隐题 定6/6 共6解 所据缺格0'
        cmp "$work/回单" "$here/验例/管表辨进依影回单.txt"
        change '太蔟長四寸○○六毫夾鍾長三寸七分○四毫' '太蔟長四寸○○九毫夾鍾長三寸七分○四毫'
        check 九进越界 "$work/试本" 1 '表2 9/9/9弃 长0/14越位' '六表隐题 定5/6'
        change '姑洗長七寸九分三厘七毫三分三厘七毫' '姑洗長七寸九分三厘七毫三分三厘八毫'
        check 跨尺续径 "$work/试本" 1 '表3 长可行1法 径可行0法 同取0解' '表4 长可行1法 径可行2法 同取1解'
        sed '948s/與正律外徑同/與半律外徑同/' "$original" > "$work/试本"
        check 夹注借错 "$work/试本" 2 '横黍句首应见「【與正律外徑同】」'
        sed '900s/大呂○九/大呂九/' "$original" > "$work/试本"
        check 立成漏一圈 "$work/试本" 2 '立成十八位缺读'
        ;;
    --管表揭题)
        check 不给题长 "$here/验例/六表隐题.txt" 2 '尺题未揭'
        sed '1366s/黃鍾長九寸/黃鍾長八寸/' "$work/依影" > "$work/试本"
        check 题长独改 "$work/试本" 1 '题5832毫 反推6561毫 异' '揭题5/6 原格合287/288'
        sed '1366s/用縱黍尺/用斜黍尺/' "$work/依影" > "$work/试本"
        check 同长换名 "$work/试本" 1 '揭题5/6 原格合288/288'
        sed '1410s/六嫠九毫/六厘八毫/' "$original" > "$work/试本"
        check 明写少毫 "$work/试本" 1 '反尺有未定，止于揭题前'
        sed '1340,1536s/○//g' "$work/依影" > "$work/试本"
        check 有单位去圈 "$work/试本" 0 '表2半黃鍾通长 商3280余50000000000000000/100000000000000000 弃3280舍3281 刊3280'
        cmp "$work/回单" "$here/验例/管表揭题依影回单.txt"
        ;;
    --管表省位)
        sed '928s/二一【/一一【/' "$work/依影" > "$work/试本"
        cmp -s "$work/试本" "$work/依影" && exit 1
        check 不借内周 "$work/试本" 0 '分下4位 截287 近288 整段同毫286/288' '分下5位 截288 近288 整段同毫288/288'
        cmp "$work/回单" "$here/验例/管表省位依影回单.txt"
        sed '900s/黃鍾一○/黃鍾二○/' "$work/依影" > "$work/试本"
        check 百分起长变 "$work/试本" 1 '立成正律黄钟通长未足或过百分'
        ;;
    --管表辨圈)
        sed '1340,1536s/○//g' "$work/依影" > "$work/试本"
        check 圈已去尽 "$work/试本" 0 '卷五去圈0 同毫288 异0 同缺0'
        sed '1340s/七寸六分四厘五毫/七寸六分四厘六毫/' "$work/依影" > "$work/试本"
        check 单位不替错数 "$work/试本" 1 '正大呂通长 残94387431268169349 候0 含原0' '失原1'
        ;;
    --管表追圈)
        sed '950s/蕤賓○○四二○四四八二○七六二六八五七二/蕤賓○○四二○四四八二○七六二六八五七三/;952s/蕤賓○○四二○四四八二○七六二六八五七二/蕤賓○○四二○四四八二○七六二六八五七三/' "$work/依影" > "$work/试本"
        check 末位一差 "$work/试本" 1 '多候含原49 失原0' '唯一复原70 失原0' '唯一同原105/108'
        sed '536s/外徑五分為實/外徑六分為實/' "$work/依影" > "$work/试本"
        check 纤表与毫表冲突 "$work/试本" 1 '失原0 最多13候' '纤候0 开方 同0'
        ;;
    --管表补圈)
        q="$here/验例/管表补圈题.txt"
        { echo '取卷二、卷五。斜黍夷则依影读釐。'
          sed -n '386,416p;536,566p;610,640p;1410s/嫠/釐/;1340,1538p' "$original"
          echo '补圈题始'
          head -108 "$here/验例/管表辨圈依影回单.txt" | cut -d' ' -f1,2
        } > "$work/题"
        cmp "$work/题" "$q"
        check 无立成 "$q" 0 '不读卷三 毫定59 纤定70 密率定108/108 卷五缺0'
        cmp "$work/回单" "$here/验例/管表补圈回单.txt"
        head -108 "$work/回单" > "$work/所还"
        awk 'NR<=108 { print $1,$2,$3,$5,$6 }' "$here/验例/管表追圈依影回单.txt" | cmp - "$work/所还"
        sed '/补圈题始/q' "$q" > "$work/无题"
        { cat "$work/无题"; echo '正蕤賓外径 残00420448276268572'; } > "$work/单题"
        check 单题不借邻行 "$work/单题" 0 '候13 纤候9 开方004204482076268572' '密率定1/1'
        sed 's/00420448276268572/00420448276268573/' "$work/单题" > "$work/试本"
        check 非漏圈 "$work/试本" 1 '候13 纤候9 开方无解'
        sed 's/00420448276268572/0042044827626857/' "$work/单题" > "$work/试本"
        check 短两字 "$work/试本" 2 '十七位数字'
        sed 's/00420448276268572/0042044827626857x/' "$work/单题" > "$work/试本"
        check 数中有字 "$work/试本" 2 '补圈题中有非数字'
        check 空题单 "$work/无题" 2 '空题本'
        { sed -n '898p' "$original"; cat "$work/单题"; } > "$work/试本"
        check 另带立成 "$work/试本" 2 '题本带立成，停算'
        ;;
    esac
)
check_huan_xunlv() (
    mode=--环田寻率
    check 五表全卷 "$original" 0 '外周方比外径方 最小母解800/81' '内周方比内径方 最小母解800/81' '外周方比内周方 最小母解2/1' '外径方比内径方 最小母解2/1' '内周乘内径比面幂 最小母解4/1'
    cmp "$work/回单" "$here/验例/环田寻率回单.txt"
    sed -n '436,504p;512,580p;586,654p;662,728p;750,816p' "$original" | sed 's/為實，以[^，]*，以[^，]*除之，得/為實，以□，以□除之，得/g' > "$work/五表"
    check 去算语去递率 "$work/五表" 0 '最小母解800/81'
    cmp "$work/回单" "$here/验例/环田寻率回单.txt"
    change_row 696 '得九分三厘' '得九分二厘'
    check 蕤宾换成后置 "$work/试本" 1 '内周方比内径方 无交' '外周方比外径方 最小母解800/81'
    change_row 750 '五十五絲○三忽' '五十六絲○三忽'
    check 增百忽四归尚容 "$work/试本" 0 '内周乘内径比面幂 最小母解4/1'
    change_row 750 '五十五絲○三忽' '五十七絲○三忽'
    check 改面单伤四归 "$work/试本" 1 '内周乘内径比面幂 无交' '内周方比内径方 最小母解800/81'
    change_row 566 '，為姑洗。' '，為仲呂。'
    check 半律生名错 "$work/试本" 2 '环田缺读「置夾鍾半律外徑」'
)
check_huan_tongguan() (
    mode=--环田同管
    check 五栏同管 "$original" 0 '卷二 周方比径方800/81 径四次乘100除162得面幂方 周径乘积归4' '前得 周径四栏36/36 并面幂五栏36/36 定点3'
    cmp "$work/回单" "$here/验例/环田同管回单.txt"
    change_row 750 '五十五絲○三忽' '五十五絲○四忽'
    check 倍黄增一忽 "$work/试本" 1 '倍律黃鍾 四栏1 五栏0' '周径四栏36/36 并面幂五栏35/36'
    change_row 750 '五十五絲○三忽' '五十六絲○三忽'
    check 增百忽五栏无交 "$work/试本" 1 '倍律黃鍾 四栏1 五栏0 下取面幂 上取内径 无交' '周径四栏36/36 并面幂五栏35/36'
    change_row 366 '一百六十二除之' '一百六十三除之'
    check 径幂正逆失配 "$work/试本" 1 '面幂逆乘不合'
    change_row 368 '四歸得積' '三歸得積'
    check 改四归 "$work/试本" 1 '四归与径求幂不合'
    change_row 362 '形如環田' '形如方田'
    check 环田改方田 "$work/试本" 2 '环田缺读「律管兩端形如環田'
)
check_huan_buque() (
    mode=--环田补阙
    check 仅从幂算 "$original" 0 '正律蕤賓 外周13213412 外径4204482 内周9343293' '半律姑洗 外周9898874 外径3149802' '单值140/144 四栏全定32/36'
    cmp "$work/回单" "$here/验例/环田补阙回单.txt"
    sed -n '362p;366p;368p;750,816p' "$original" > "$work/无周径"
    check 去全套周径 "$work/无周径" 0 '外周18686586至18686587'
    cmp "$work/回单" "$here/验例/环田补阙回单.txt"
    change_row 760 '得一十三分八十八厘' '得一十三分八十七厘'
    check 改幂能动周径 "$work/试本" 0 '接字另记 倍律蕤賓麵冪'
    if grep -F '倍律蕤賓 外周18686586至18686587' "$work/回单"; then exit 1; fi
    change_row 750 '五十五絲○三忽' '五十五絲三忽'
    check 缺面积占位 "$work/试本" 2 '面积组位缺读'
)
check_huan_dingsi() (
    mode=--环田定四
    check 倍半勾股 "$original" 0 '倍律蕤賓外周 候18686586至18686587 取18686587纤' '面幂4/4 整纤16/16 另定4 合计144/144'
    cmp "$work/回单" "$here/验例/环田定四回单.txt"
    sed -n '48p;362p;366p;368p;370p;750,816p' "$original" > "$work/无周径"
    check 去周径留勾股 "$work/无周径" 0 '另定4 合计144/144'
    cmp "$work/回单" "$here/验例/环田定四回单.txt"
    change_row 48 '二百寸為弦冪' '二百一寸為弦冪'
    check 弦幂缺圈不擅读 "$work/试本" 2 '尺数缺读「二百一」'
    change_row 48 '二百寸為弦冪' '二百○一寸為弦冪'
    check 改弦幂 "$work/试本" 1 '句股弦方与倍长不合'
    change_row 760 '八十八絲八十八忽' '八十八絲八十九忽'
    check 倍蕤幂增一忽 "$work/试本" 1 '定点不在刊幂内' '面幂3/4'
)
check_huan_jiebiao() (
    mode=--环田揭表
    check 复原整表 "$original" 0 '揭表同纤144/144 四栏全同36/36'
    cmp "$work/回单" "$here/验例/环田揭表回单.txt"
    sed '/^揭卷二周径$/,$d' "$work/回单" > "$work/未揭"
    sed '$d' "$here/验例/环田定四回单.txt" | cmp - "$work/未揭"
    change_row 696 '得九分三厘' '得九分二厘'
    check 前得随误 "$work/试本" 1 '正律蕤賓内周 推9343293纤 书92432930尘' '揭表同纤143/144 四栏全同35/36'
    sed '/^揭卷二周径$/,$d' "$work/回单" | cmp - "$work/未揭"
    change_row 446 '五忽八微七纖' '五忽八微六纖'
    check 倍蕤落在另候 "$work/试本" 1 '倍律蕤賓外周 推18686587纤 书186865860尘' '同纤143/144'
    sed '/^揭卷二周径$/,$d' "$work/回单" | cmp - "$work/未揭"
)
check_huan_bianwei() (
    mode=--九分辨围
    check 九分两读 "$original" 1 '底稿 通长81分 外周9分 通长9寸 外周1寸 约1/9 数合1' '影录 通长81分 內周9分 通长9寸 內周1寸 约1/9 数合1' '周 倍内对正外12/12 正内对半外12/12' '径 倍内对正外12/12 正内对半外12/12' '底稿 以正律黄钟通长为准 分句0 寸句0 合0/2' '影录 以正律黄钟通长为准 分句1 寸句1 合2/2'
    cmp "$work/回单" "$here/验例/九分辨围回单.txt"
    change_row 362 '者，外周九分' '者，內周九分'
    check 只依影读分 "$work/试本" 1 '底稿 以正律黄钟通长为准 分句1 寸句0 合1/2'
    change_row 362 '其外周當云一寸' '其內周當云一寸'
    check 只依影读寸 "$work/试本" 1 '底稿 以正律黄钟通长为准 分句0 寸句1 合1/2'
    sed '362s/者，外周九分/者，內周九分/;362s/其外周當云一寸/其內周當云一寸/' "$original" > "$work/依影"
    check 两处均依影 "$work/依影" 0 '底稿 以正律黄钟通长为准 分句1 寸句1 合2/2'
    sed '1s/內周/外周/g' "$here/验例/环田第三十四页.txt" > "$work/影改"
    chart_sample="$work/影改"
    check 两读同外仍不合表 "$original" 1 '影录 以正律黄钟通长为准 分句0 寸句0 合0/2'
    chart_sample=
    sed '2324s/寸，空圍九分，皆取法/寸，空圍八分，皆取法/' "$work/依影" > "$work/试本"
    check 卷十换围 "$work/试本" 1 '空围8分 同度0'
    sed '684s/一忽一微一纖，為黃鍾/一忽一微二纖，為黃鍾/' "$work/依影" > "$work/试本"
    check 只动正黄内周 "$work/试本" 1 '周 倍内对正外12/12 正内对半外11/12' '影录 以正律黄钟通长为准 分句0 寸句0 合0/2'
    change_row 362 '者，外周九分' '者，外徑九分'
    check 径不充周 "$work/试本" 2 '环田缺读「外徑」'
)

check_tong_ge() (
    mode=--两谱通格
    check 两表九尾 "$original" 1 '尾合 共125 邻同61 两声交替4 一三12 一四12 二四12 四异24 收60' '尾工 共216 邻同91 两声交替5 一三20 一四20 二四20 四异60 收120' '外三 用合四一尺工 应300 底300 影300' '外五 用合一勾尺工凡 应480 底479 影480' '外五羽底 第120格表外|凡工凡工|' '外五羽底 未收|凡工尺工|'
    cmp "$work/回单" "$here/验例/两谱通格回单.txt"
    change '凡工凡工△起調畢曲新說' '凡工尺工△起調畢曲新說'
    check 仅改试本 "$work/试本" 0 '外五 用合一勾尺工凡 应480 底480 影480'
    src="$here/../影本旁证/五音谱类.txt"
    chart_sample="$work/五音"
    sed '14s/合四一合/合四尺合/;15s/合四尺合/合四一合/' "$src" > "$chart_sample"
    check 对调仍全收 "$work/试本" 0 '外三宮影 异格入列60/60 表外0 重见0 漏0'
    sed '14s/合四一合/合四尺合/' "$src" > "$chart_sample"
    check 重格漏格 "$work/试本" 1 '外三宮影 第2格重见|合四尺合|' '外三宮影 未收|合四一合|' '外三宮影 异格入列59/60 表外0 重见1 漏1'
    sed '14s/合四一合/合四一尺/' "$src" > "$chart_sample"
    check 合形错尾 "$work/试本" 1 '外三宮影 第1格表外|合四一尺|'
    chart_sample="$src"
    page_sample="$work/四调"
    tab="$here/../影本旁证/外五对读.txt"
    sed '2s/合一勾合/合合勾合/' "$tab" > "$page_sample"
    check 邻两字同 "$work/试本" 1 '外五宮影 第1格表外|合合勾合|'
    sed '2s/合一勾合/合四勾合/' "$tab" > "$page_sample"
    check 三声含商 "$work/试本" 1 '外五宮影 第1格表外|合四勾合|'
    sed '2s/合一勾合/合一勾/' "$tab" > "$page_sample"
    check 格残不补 "$original" 2 '谱表字数'
    change '故周一代之樂通不用商音' '故周一代之樂通不用角音'
    page_sample=
    check 避字异 "$work/试本" 2 '新说去商'
)
check_hu_qu() (
    mode=--两谱互取
    check 实表互取 "$original" 0 '外三去四 外五去勾凡 同用合一尺工' '底 商栏去商余0 四尾外三96 外五96 互见96 同序96' '影 商栏去商余0 四尾外三96 外五96 互见96 同序96'
    cmp "$work/回单" "$here/验例/两谱互取回单.txt"
    src="$here/../影本旁证/五音谱类.txt"
    tab="$here/../影本旁证/外五对读.txt"
    chart_sample="$work/五音"
    sed '18s/合一尺合/合一工合/;19s/合一工合/合一尺合/' "$src" > "$chart_sample"
    check 同集易序 "$original" 1 '影宮 外三留24重0 外五留24重0 互见24 同序22' '影宮 第1格 三|合一工合| 五|合一尺合|'
    page_sample="$work/四调"
    sed '3s/合一尺合/合一工合/;4s/合一工合/合一尺合/' "$tab" > "$page_sample"
    check 同换两影 "$original" 0 '影宮 外三留24重0 外五留24重0 互见24 同序24'
    sed '18s/合一尺合/合一工合/' "$src" > "$chart_sample"
    sed '3s/合一尺合/合一工合/' "$tab" > "$page_sample"
    check 同重仍拒 "$original" 1 '影宮 外三留24重1 外五留24重1 互见24 同序24'
    chart_sample="$src"
    sed '2s/合一勾合/合四勾合/' "$tab" > "$page_sample"
    check 变内见商 "$original" 1 '影宮 外三留24重0 外五留24重0 互见24 同序24 错尾0 四调见商1'
    page_sample=
    chart_sample="$work/五音"
    sed '14s/合四一四/合尺一合/' "$src" > "$chart_sample"
    check 商栏漏避 "$original" 1 '影 商栏去商余1'
    sed '14s/54左01/54左02/' "$src" > "$chart_sample"
    check 影号错位 "$original" 2 '影页次序'
)
check_shi_lian() (
    mode=--四始连格
    check 四始逐段 "$original" 0 '逐句445字 相连121处 四言99/99 长句末四9/9 长句前段12/13' '合形120 列外0 邻同0 交替0 尾外1 底收120 影收120 分歧0' '無射於人 勾一合凡 尾外 推0底0影0' '射於人斯 一合凡工 四异 推1底1影1'
    cmp "$work/回单" "$here/验例/四始连格回单.txt"
    tab="$here/../影本旁证/外五对读.txt"
    src="$here/../影本旁证/四始续谱.txt"
    chart_sample="$tab"
    page_sample="$work/续"
    sed '61s/侯 黃/侯 姑/' "$src" > "$page_sample"
    check 只移长句第一字 "$original" 0 '第1字起侯文王孫 一一合工 邻同 推0底0影0' '长句末四9/9 长句前段11/13'
    sed '5s/姑仲/黃仲/' "$src" > "$page_sample"
    check 整句邻同 "$original" 1 '文王在上 合合工尺 邻同 推0底0影0' '四言98/99'
    sed '5s/姑仲/太仲/' "$src" > "$page_sample"
    check 整句含商 "$original" 1 '文王在上 合外工尺 列外 推0底0影0' '列外1'
    sed '6s/南無/黃無/;7s/林夷/姑夷/' "$src" > "$page_sample"
    check 整句交替 "$original" 1 '文王在上 合一合一 交替 推0底0影0'
    page_sample=
    chart_sample="$work/旁"
    sed '26s/合一工尺/合一尺尺/' "$tab" > "$chart_sample"
    check 影表漏收 "$original" 1 '文王在上 合一工尺 四异 推1底1影0' '底收120 影收115 分歧5'
    sed '105s/文王在上/文王在下/' "$tab" > "$chart_sample"
    check 词异停借 "$original" 2 '停借标点'
)
check_yu_lian() (
    mode=--御制连格
    check 七章逐段 "$original" 0 '逐句275字 相连134处 四言16/16 长句末四28/31 长句前段74/87' '合形118 列外11 邻同0 交替5 尾外0 底收118 影收118 分歧0' '首雲陛下 合工合工 交替 推0底0影0' '萬聖兮回 外四尺合 列外 推0底0影0'
    cmp "$work/回单" "$here/验例/御制连格回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    tab="$here/../影本旁证/五音谱类.txt"
    chart_sample="$work/纵"
    sed '25s/南潢南/南太南/' "$src" > "$chart_sample"
    check 交替添一声 "$original" 0 '首雲陛下 合工四工 二四 推1底1影1' '长句末四29/31 长句前段74/87' '交替4'
    sed '25s/太黃/黃黃/' "$src" > "$chart_sample"
    check 长句邻同 "$original" 0 '稽首雲陛 合合工合 邻同 推0底0影0' '长句末四28/31 长句前段73/87'
    sed '23s/仲/姑/' "$src" > "$chart_sample"
    check 一圈入两段 "$original" 0 '合形120 列外9 邻同0 交替5' '长句末四29/31 长句前段75/87'
    sed '3s/林南姑黃/林南林南/' "$src" > "$chart_sample"
    check 整句交替 "$original" 1 '恭祈寶穡 尺工尺工 交替 推0底0影0' '四言15/16'
    chart_sample="$src"
    page_sample="$work/五音"
    sed 's/56左01 工合四合/56左01 工合四尺/' "$tab" > "$page_sample"
    check 换格牵三处 "$original" 1 '瀹以玄泉 工合四合 二四 推1底1影0' '底收118 影收115 分歧3'
    sed 's/56左01 工合四合/56左01 工合四/' "$tab" > "$page_sample"
    check 格残停查 "$original" 2 '四字谱宽'
)
check_tai_ge() (
    mode=--太常入格
    check 太常双表 "$original" 0 '合计36句144字 分声小结26项逐项合' '曲4句7神其來格 仲呂羽 原六工尺上直0 黃南林仲徵角商宮 折尺一四合' '太常四曲36句 原谱直查外三影8 折后外三36 外五11 见商句25 分歧0'
    cmp "$work/回单" "$here/验例/太常入格回单.txt"
    src="$here/../影本旁证/太常四谱.txt"
    tab="$here/../影本旁证/五音谱类.txt"
    chart_sample="$src"
    page_sample="$work/表"
    sed 's/56右07 尺一四合/56右07 尺一合合/' "$tab" > "$page_sample"
    check 太常三句失格 "$original" 1 '折尺一四合 四异 商1变宫0变徵0 三推1底1影0' '见商句25 分歧3'
    page_sample=
    chart_sample="$work/影"
    sed 's/開基建功 尺四工低合/開基建功 尺四工合/' "$src" > "$chart_sample"
    check 同律少低 "$original" 1 '曲1 中羽 影6 载5'
    sed 's/開基建功 尺四工低合/開基建功 尺四低合/' "$src" > "$chart_sample"
    check 低字孤立 "$original" 2 '孤低'
    sed 's/合四一尺 黃太姑林/合四一尺 黃太姑仲/' "$src" > "$chart_sample"
    check 太常律误 "$original" 1 '曲1第4字祥' '谱林正 律仲 声徵推林'
)
check_dian_ge() (
    mode=--释奠入格
    check 两栏各十 "$original" 0 '今谱 正40始40 外三10 外五2 两表皆收2 仅三8 仅五0 俱未收0' '元谱 正34始40 外三5 外五4 两表皆收1 仅三4 仅五3 俱未收2' '元亚献1百王宗師 据直 姑均姑夷無夷 折合一勾一' '元奠币4度越前聖 据直 南均蕤夷應南 折工凡四合'
    cmp "$work/回单" "$here/验例/释奠入格回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$src"
    page_sample="$here/../影本旁证/五音谱类.txt"
    extra_guan="$work/四调"
    sed 's/合一勾一 一合勾一/合一一一 一合勾一/' "$here/../影本旁证/外五对读.txt" > "$extra_guan"
    check 元栏少一格 "$original" 1 '折合一勾一 二四 商0变宫0变徵1 三推0底0影0 五推1底1影0'
    page_sample=
    extra_guan=
    chart_sample="$work/纵"
    sed 's/元朝頒行譜 黃南林姑/元朝頒行譜 大南林姑/' "$src" > "$chart_sample"
    check 元首句出七始 "$original" 1 '黃均大南林姑 折外工尺一' '元谱 正33始39'
    sed 's/元朝頒行譜 黃南林姑/元朝頒行譜 黃南黃南/' "$src" > "$chart_sample"
    check 圈在格外 "$original" 0 '黃均黃南黃南 折合工合工 交替' '元谱 正34始40 外三4 外五3 两表皆收0'
    sed 's/59左01 大哉宣聖 見今所用譜/59左01 大哉宣聖 見今所用字/' "$src" > "$chart_sample"
    check 今栏缺题 "$original" 2 '今栏题'
)

check_shi_ge() (
    mode=--四始入格
    check 逐句入表 "$original" 0 '文王在上 黃姑南林 合一工尺 徵尾 底1影1 篇表0' \
        '四言99，异形27。整格底99影99，按篇调查影表46，按尾归影表99' '非四言9，另试末四字底9影9'
    cmp "$work/回单" "$here/验例/四始入格回单.txt"
    change_row 2783 '合一工尺' '合一尺尺'
    check 只换底格 "$work/试本" 1 '整格底95影99' '两本命中相异4' '另试末四字底8影9'
    change_row 2901 '凡工凡工' '凡工尺工'
    check 羽末影读不改句数 "$work/试本" 0 '整格底99影99'
    cmp "$work/回单" "$here/验例/四始入格回单.txt"
    src="$here/../影本旁证/外五对读.txt"
    chart_sample="$work/旁"
    sed '26s/合一工尺/合一尺尺/' "$src" > "$chart_sample"
    check 只换影格 "$original" 1 '整格底99影95' '按尾归影表95' '两本命中相异4'
    sed '26s/合一工尺/合一工/' "$src" > "$chart_sample"
    check 缺格字 "$original" 2 '谱表字数'
    chart_sample="$src"
    page_sample="$work/续"
    sed '5s/姑仲/黃仲/' "$here/../影本旁证/四始续谱.txt" > "$page_sample"
    check 脚不动首两字同 "$original" 1 '合合工尺 徵尾 底0影0' '整格底98影98'
    sed '7s/林夷/應夷/' "$here/../影本旁证/四始续谱.txt" > "$page_sample"
    check 句尾变宫 "$original" 1 '合一工凡 界外尾 底0影0'
)
check_shi_jun() (
    mode=--四始寻均
    check 藏行求均 "$original" 0 '文王·7》子行 七[黃仲無] 六[黃] 起毕[黃宮]' \
        '逐章独行192，七声唯一108，去商唯一192，再限起毕四调唯一192，多解0，无解0。唯一合题192' \
        '去商仍能找到至少一均 192/192 行' '去變宮仍能找到至少一均 12/192 行'
    cmp "$work/回单" "$here/验例/四始寻均回单.txt"
    chart_sample="$here/../影本旁证/外五对读.txt"
    page_sample="$work/续"
    src="$here/../影本旁证/四始续谱.txt"
    sed '4,41s/ \(.\)\(.\)/ \2\1/' "$src" > "$page_sample"
    check 只换两行次序 "$original" 1 '文王·1》子行 七[大蕤] 六[大] 起毕[大宮] 题黃宮 在列0' '唯一合题190，含所题190'
    sed '4,41s/ [黃姑南林應]/ 黃/' "$src" > "$page_sample"
    check 单律成多解 "$original" 1 '多解1，无解0。唯一合题191，含所题192'
    sed '41s/ 黃大/ 姑大/' "$src" > "$page_sample"
    check 毕曲不同 "$original" 1 '文王·1》子行 七[黃仲] 六[黃] 起毕[]' '多解0，无解1'
    sed '4s/ 黃大/ 姑大/;41s/ 黃大/ 姑大/' "$src" > "$page_sample"
    check 起毕一起换 "$original" 1 '起毕[黃角] 题黃宮 在列0' '唯一合题191，含所题191'
    sed '164s/應黃大太夾/應黃太太夾/' "$src" > "$page_sample"
    check 酉行失解 "$original" 1 '文王·4》酉行' '多解0，无解1'
    sed 's/【续止】/【止】/' "$src" > "$page_sample"
    check 末记缺读 "$original" 2 '续止'
)
check_shi_shuo() (
    mode=--四始新说
    check 新说影底 "$original" 1 '引1 底「台台文王」影「亹亹文王」' '引2 底「疊甕文」影「亹亹文」' \
        '《文王·3》引「厥猷翼翼」谱「厥猶翼翼」子行應林南林' \
        '底影引字相同2/4，影引对谱同字2/3，文王四音同12/12。前三字皆羽0/12，翼翼句连三宫0/12，关雎首句四律各异12/12'
    cmp "$work/回单" "$here/验例/四始新说回单.txt"
    sed '2903s/台台文王/亹亹文王/;2903s/疊甕文/亹亹文/' "$original" > "$work/对照片"
    src="$here/../影本旁证/四始续谱.txt"
    note="$here/验例/四始新说录.txt"
    check 只补两引 "$work/对照片" 1 '底影引字相同4/4，影引对谱同字2/3'
    chart_sample="$work/续"
    sed '100s/猶/猷/' "$src" > "$chart_sample"
    check 人造字同 "$work/对照片" 0 '影引对谱同字3/3，文王四音同12/12'
    page_sample="$work/录"
    sed '1s/第二亹字當用角/第二亹字當用徵/' "$note" > "$page_sample"
    check 换影一音 "$work/对照片" 1 '四音底宮角羽徵影宮徵羽徵' '文王四音同0/12'
    sed '1s/第一亹字/第一甲字/' "$note" > "$page_sample"
    check 换影一字 "$work/对照片" 1 '分字甲亹文王' '文王四音同12/12'
    sed '2d' "$note" > "$page_sample"
    check 影录少引 "$work/对照片" 2 '缺读'
    page_sample=
    sed '100s/猶/猷/;50s/姑仲/姑蕤/' "$src" > "$chart_sample"
    check 丑行四音改一 "$work/对照片" 1 '文王四音同11/12'
    sed '100s/猶/猷/;459s/蕤林/姑林/' "$src" > "$chart_sample"
    check 二关同律 "$work/对照片" 1 '关雎首句四律各异11/12'
)

check_yu_heng() (
    mode=--御制横读
    check 影本横纵 "$original" 0 '横读按句一四七二五三六 逐圈同49/49' '章内同261/261，首末同14/14。纵录潢28'
    cmp "$work/回单" "$here/验例/御制横读回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$work/纵"
    sed '23s/仲/蕤/' "$src" > "$chart_sample"
    check 五言第三字改律 "$original" 1 '大祈穀初獻第3句第3字通 纵蕤横仲' '章内同260/261，首末同14/14'
    sed '4s/潢/黃/' "$src" > "$chart_sample"
    check 高黄误并 "$original" 1 '第2句第1字□ 纵黃横潢' '纵录潢27'
    sed '3s/林/太/' "$src" > "$chart_sample"
    check 首圈单列 "$original" 1 '章内同261/261，首末同13/14'
    sed '3s/林南姑黃/林南姑/' "$src" > "$chart_sample"
    check 影纵缺圈 "$original" 2 '每句圈数'
    chart_sample="$src"
    note="$here/验例/御制横录.txt"
    page_sample="$work/横"
    sed '2s/林太/太林/' "$note" > "$page_sample"
    check 同字数换横栏 "$original" 1 '第1句第1字恭 纵林横太' '第5句第1字氤 纵太横林' '章内同260/261，首末同13/14'
    sed '2s/林太 潢潢/林 太潢潢/' "$note" > "$page_sample"
    check 横组错位 "$original" 2 '缺读'
    sed '1s/57右左/57左/' "$note" > "$page_sample"
    check 首曲跨页 "$original" 2 '横录题序'
    page_sample=
    change_row 2624 '治辰修秘典' '治辰修秘'
    check 章字有余 "$work/试本" 2 '章字除言数有余'
)
check_yu_sheng() (
    mode=--御制逐声
    check 七章逐圈 "$original" 1 '第3句第3字通 圈仲 七始外 另读乙' '第3句第3字閽 圈蕤 七始乙 另读外' \
        '全275圈，五正271，七始274，潢28。首毕同律同区14/14，章内261圈，五正257，七始260' '黄均用蕤193/194，试以仲替蕤191/194。仲均七始内81'
    cmp "$work/回单" "$here/验例/御制逐声回单.txt"
    change_row 2666 '姑生應，應生蕤，此所謂七始也' '姑生應，應生仲，此所謂七始也'
    check 失生 "$work/试本" 2 '七始失生'
    change_row 2668 '黃鍾之均無仲呂，有蕤賓' '黃鍾之均無蕤賓，有仲呂'
    check 倒置去用 "$work/试本" 2 '变徵与第七始'
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$work/纵"
    sed '23s/仲/蕤/' "$src" > "$chart_sample"
    check 独换一仲 "$original" 0 '七始275' '章内261圈，五正257，七始261' '黄均用蕤194/194，试以仲替蕤190/194'
    sed '32s/蕤/仲/;47s/蕤/仲/;52s/蕤/仲/' "$src" > "$chart_sample"
    check 反换三蕤 "$original" 1 '章内261圈，五正257，七始257' '黄均用蕤190/194，试以仲替蕤194/194'
    sed '23s/仲/應/' "$src" > "$chart_sample"
    check 另用变宫 "$original" 0 '第3句第3字通 圈應 七始甲 另读甲' '七始275'
    sed '23s/仲/蕤/;28s/太黃$/太潢/' "$src" > "$chart_sample"
    check 高黄换尾 "$original" 1 '首毕同律同区13/14' '七始275'
    sed '23s/仲/五/' "$src" > "$chart_sample"
    check 非律字 "$original" 2 '七章圈字'
)
check_yu_jiao() (
    mode=--御制落脚
    check 七章落脚 "$original" 1 '第2句瀹以玄泉 末仲为宮，题脚羽商角之外' \
        '全47句落脚，合底39影39邻39。按章别奇偶，奇17/24 偶22/23。毕曲7/7'
    cmp "$work/回单" "$here/验例/御制落脚回单.txt"
    change_row 2610 '韻腳或宮或徵' '韻腳或宮或徵或羽'
    check 底脚多羽 "$work/试本" 1 '合底42影39邻39'
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$src"
    page_sample="$work/类"
    sed 's/韻腳或宮或徵 /韻腳或宮或徵或羽 /' "$here/../影本旁证/五音谱类.txt" > "$page_sample"
    check 影脚多羽 "$original" 1 '合底39影42邻39'
    sed '/57右04 係羽/d' "$here/../影本旁证/五音谱类.txt" > "$page_sample"
    check 影羽条遗失 "$original" 2 '缺读'
    page_sample=
    chart_sample="$work/纵"
    sed '13s/林仲$/林太/' "$src" > "$chart_sample"
    check 只换玄泉 "$original" 1 '合底40影40邻40' '偶23/23'
    sed '7s/太姑$/太林/;12s/林仲$/林太/;13s/林仲$/林太/;16s/林仲$/林太/;18s/林仲$/林太/;25s/潢南$/潢林/;32s/潢南$/潢林/;34s/潢南$/潢林/' "$src" > "$chart_sample"
    check 人造句句合 "$original" 0 '合底47影47邻47' '奇24/24 偶23/23'
    sed '23s/仲/蕤/' "$src" > "$chart_sample"
    check 句中换律不动脚 "$original" 1 '奇17/24 偶22/23'
    cmp "$work/回单" "$here/验例/御制落脚回单.txt"
)
check_yu_jun() (
    mode=--御制寻均
    check 去首毕寻均 "$original" 1 '求[黃仲]未定' '五正最多[黃仲]37/38 较次多0' '最多唯一6 对均6，揭首对均调6，首末原律各6和6'
    cmp "$work/回单" "$here/验例/御制寻均回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$work/纵"
    sed '3s/林/太/' "$src" > "$chart_sample"
    check 只换首 "$original" 1 '達馨之曲 书黃鍾徵 求[黃]商' '最多唯一6 对均6，揭首对均调5，首末原律各5和6'
    sed '10s/林$/太/' "$src" > "$chart_sample"
    check 只换毕 "$original" 1 '最多唯一6 对均6，揭首对均调6，首末原律各6和5'
    sed '3s/ .*/ 林黃黃黃/;4,9s/ .*/ 黃黃黃黃/;10s/ .*/ 黃黃黃林/' "$src" > "$chart_sample"
    check 内皆黄 "$original" 1 '達馨之曲 书黃鍾徵 求[黃夾仲夷無]未定' '最多唯一5'
    sed '23s/仲/蕤/' "$src" > "$chart_sample"
    check 一仲改蕤 "$original" 0 '五正最多[黃]37/38 较次多1' '五正最多合计257' '最多唯一7 对均7'
    sed '23s/仲/姑/' "$src" > "$chart_sample"
    check 一仲改姑 "$original" 0 '五正最多[黃]38/38 较次多2' '五正最多合计258'
    sed '23s/仲//g' "$src" > "$chart_sample"
    check 内缺一圈 "$original" 2 '缺读'
)
check_yu_ge() (
    mode=--御制入格
    check 逐句入格 "$original" 0 '四言16 底16 影16，长句末四31 底28 影28，落格位置异0' \
        '瀹以玄泉 整句太仲林仲 工合四合 底56左01宮 影56左01宮' '稽首雲陛下 末四黃南潢南 合工合工 底未见 影未见'
    cmp "$work/回单" "$here/验例/御制入格回单.txt"
    change_row 2602 '尺工一合尺工四尺' '尺工一一尺工四尺'
    check 底移首格 "$work/试本" 1 '四言16 底15 影16' '尺工一合 底未见 影56右11宮'
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$src"
    page_sample="$work/类"
    sed 's/56左01 工合四合/56左01 工合四尺/' "$here/../影本旁证/五音谱类.txt" > "$page_sample"
    check 影移泉格 "$original" 1 '四言16 底16 影15' '工合四合 底56左01宮 影未见'
    sed 's/56左01 工合四合/56左01 工合四/' "$here/../影本旁证/五音谱类.txt" > "$page_sample"
    check 影缺格字 "$original" 2 '四字谱宽'
    page_sample=
    chart_sample="$work/纵"
    sed '13s/太仲林仲/太太林仲/' "$src" > "$chart_sample"
    check 句首同字 "$original" 1 '四言16 底15 影15' '工工四合 底未见 影未见'
    sed '23s/仲/姑/' "$src" > "$chart_sample"
    check 只变末四 "$original" 0 '四言16 底16 影16，长句末四31 底29 影29'
    sed '23s/仲/大/' "$src" > "$chart_sample"
    check 非五正不硬配 "$original" 0 '黃大南林 合外工尺 底未见 影未见'
)
check_yu_zhe() (
    mode=--御制遮字
    check 轮遮四章 "$original" 1 '余三[蕤蕤蕤] 推第3句第3字 前太黃 律蕤。揭五正外1处 第3句第3字通 前太黃 律仲' \
        '能定位4，位置中4，位置及前二圈中4，位置及律字中3。其余3章纯五正3'
    cmp "$work/回单" "$here/验例/御制遮字回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$work/纵"
    sed '23s/仲/蕤/' "$src" > "$chart_sample"
    check 同为蕤 "$original" 0 '前二圈中4，位置及律字中4'
    sed '32s/蕤/仲/' "$src" > "$chart_sample"
    check 各半 "$original" 1 '前二圈中4，位置及律字中0'
    sed '23s/仲/姑/' "$src" > "$chart_sample"
    check 一章无别声 "$original" 1 '揭五正外0处 未定未定' '能定位1，位置中0' '推未定 前未定 律未定'
    sed '32s/太黃蕤太/太黃太蕤/' "$src" > "$chart_sample"
    check 一章异位 "$original" 1 '第3句第4字兮 前黃太 律蕤' '能定位1，位置中0'
    sed '23s/太黃/林黃/' "$src" > "$chart_sample"
    check 一章异前 "$original" 1 '位置中4，位置及前二圈中0，位置及律字中3'
    sed '23s/太黃仲/太蕤仲/' "$src" > "$chart_sample"
    check 一章两处 "$original" 1 '揭五正外2处 未定未定' '能定位1，位置中0'
    sed '32s/蕤/大/;47s/蕤/夾/' "$src" > "$chart_sample"
    check 各不同 "$original" 1 '余三[大夾蕤] 推第3句第3字 前太黃 律未定' '位置及律字中0'
    sed '3s/南/大/;23s/仲/蕤/' "$src" > "$chart_sample"
    check 旁章不入 "$original" 0 '位置及律字中4。其余3章纯五正2'
    chart_sample="$src"
    page_sample="$work/类"
    sed 's/係宮調者 起調畢曲皆宮/係宮調者 起調畢曲皆羽/' "$here/../影本旁证/五音谱类.txt" > "$page_sample"
    check 宫调题例误 "$original" 2 '宫调题例'
)

check_shi_fu() (
    mode=--释奠复见
    check 同句逐圈 "$original" 0 '题同9 悬1，外二复见6句24圈。整句同今6 同元0，逐圈同今24 同元2' '底度越剛聖影度越前聖 题异暂悬'
    cmp "$work/回单" "$here/验例/释奠复见回单.txt"
    chart_sample="$here/../影本旁证/太常四谱.txt"
    src="$here/../影本旁证/御制释奠.txt"
    page_sample="$work/释"
    sed 's/見今所用譜 太南林仲/見今所用譜 姑南林仲/' "$src" > "$page_sample"
    check 换今首圈 "$original" 1 '今姑南林仲同3' '整句同今5 同元0，逐圈同今23 同元2'
    sed 's/元朝頒行譜 黃南林姑/元朝頒行譜 太南林仲/' "$src" > "$page_sample"
    check 换元一谱 "$original" 0 '整句同今6 同元1，逐圈同今24 同元4'
    sed 's/59左02/59左03/' "$src" > "$page_sample"
    check 十题错位 "$original" 2 '十题页序'
    page_sample=
    chart_sample="$work/谱"
    sed 's/34左1 百王宗師/34左1 百王宗帥/' "$here/../影本旁证/太常四谱.txt" > "$chart_sample"
    check 外二影换词 "$original" 2 '所寻句只见底词'
)
check_shi_die() (
    mode=--释奠叠字
    check 叠字与相继 "$original" 1 '瞻之洋洋 叠洋洋 谱尺上 律林仲 声商宮 换律1' '叠雍雍 外二四谱未见' '句末不接8，引例太有9 姑有0 其余12'
    cmp "$work/回单" "$here/验例/释奠叠字回单.txt"
    change_row 2646 '或繼以姑洗' '或繼以林鍾'
    check 次例改林 "$work/试本" 1 '引例太有9 林有5 其余7' '二句得谱1，叠字换律1。所举两继均见1'
    sed '2646s/威儀雍雍/試試王化/;2646s/或繼以姑洗/或繼以林鍾/;2482s/百王宗師/試試王化/' "$original" > "$work/试本"
    chart_sample="$work/谱"
    sed 's/34左1 百王宗師/34左1 試試王化/' "$here/../影本旁证/太常四谱.txt" > "$chart_sample"
    check 两引俱见 "$work/试本" 0 '叠試試 谱上工 律仲南' '二句得谱2，叠字换律2。所举两继均见1'
    chart_sample=
    change_row 2646 '或繼以姑洗' '或繼以太蔟'
    check 两继复名 "$work/试本" 2 '两继同律'
)
check_shi_ji() (
    mode=--释奠继律
    check 分谱相继 "$original" 0 '元朝頒行譜 神馭還復 林黃姑太 第2圈黃后姑' '释奠今 句末另列1 后继[太太南太] 太有3 姑有0' '释奠元 句末另列1 后继[南南姑] 太有0 姑有1' '御制黃 句末另列14' '太有18 姑有0 其余10' '太有0 姑有0 其余28'
    cmp "$work/回单" "$here/验例/释奠继律回单.txt"
    change_row 2646 '或繼以姑洗' '或繼以林鍾'
    check 御制不得代释奠 "$work/试本" 1 '释奠元 句末另列1 后继[南南姑] 太有0 林有0'
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$work/释"
    sed 's/元朝頒行譜 林黃姑太/元朝頒行譜 林黃林太/' "$src" > "$chart_sample"
    check 去唯一姑 "$original" 1 '后继[南南林] 太有0 姑有0'
    sed 's/見今所用譜 仲太林仲 元朝頒行譜 林黃姑太/見今所用譜 林黃姑太 元朝頒行譜 仲太林仲/' "$src" > "$chart_sample"
    check 换到今谱 "$original" 0 '見今所用譜 神馭還復 林黃姑太' '后继[太太南姑太] 太有3 姑有1' '后继[南南] 太有0 姑有0'
    sed 's/元朝頒行譜 林黃姑太/元朝頒行譜 林太太黃/;s/元朝頒行譜 應南蕤姑/元朝頒行譜 姑南蕤姑/' "$src" > "$chart_sample"
    check 句末接下句不算 "$original" 1 '释奠元 句末另列2 后继[南南] 太有0 姑有0'
    sed 's/林黃姑太$/林黃姑/' "$src" > "$chart_sample"
    check 残缺元圈 "$original" 2 '缺读'
    sed '23s/仲/姑/' "$src" > "$chart_sample"
    check 御制黄姑旁列 "$original" 0 '太有18 姑有1 其余9' '释奠元 句末另列1 后继[南南姑] 太有0 姑有1'
)

check_shi_lu() (
    mode=--释奠四录
    check 四录整读 "$original" 0 '宫题黃南南姑南黃' '宋元36 宋明37 元明35 三史32 四录6' '瞻之洋洋 宋亚献3' '威儀雍雍 宋送神4' '见实录送神6'
    cmp "$work/回单" "$here/验例/释奠四录回单.txt"
    chart_sample="$here/../影本旁证/御制释奠.txt"
    src="$here/验例/释奠四录.txt"
    page_sample="$work/录"
    sed 's/恪恭祀事威仪雝雝/威仪雝雝恪恭祀事/' "$src" > "$page_sample"
    check 实录移位 "$original" 1 '实录同位恪恭祀事'
    sed 's/威仪雝雝歆兹惟馨神驭还复/威仪雝雝神驭还复歆兹惟馨/' "$src" > "$page_sample"
    check 第六移前 "$original" 1 '见实录送神5' '相隔1句位'
    sed 's/百王宗師生民物軌瞻之洋洋/百王宗師生民物軌瞻之洋/' "$src" > "$page_sample"
    check 四言失字 "$original" 2 '四言有余'
    sed 's/恪恭祀事威儀雍雍/威儀雍雍威儀雍雍/' "$src" > "$page_sample"
    check 重位拒取 "$original" 2 '一题多位'
    sed 's/舊曲元朝嘗擬譔易而未及用/舊曲元朝嘗擬譔易而已用/' "$src" > "$page_sample"
    check 另拟界失 "$original" 2 '元史旧曲与另拟之界'
    sed 's/威仪雝雝/威儀雍雍/' "$src" > "$page_sample"
    check 仅实录同形 "$original" 0 '三史32 四录7' '实录同位威儀雍雍'
    sed 's/亞終獻景和之曲/亞終獻景和之曲\
/' "$src" > "$page_sample"
    check 改行不改句 "$original" 0 '原字整句直同'
    cmp "$work/回单" "$here/验例/释奠四录回单.txt"
)
check_shi_xun() (
    mode=--释奠寻句
    check 十题入部 "$original" 1 '底同9。元史同位原字直合7 字形对读1 借旁录定位2' '送神6 宋飈馭旋復 元飈馭回復 明神馭旋復 实神驭还复 元旁' '底度越剛聖影度越前聖 奠币4'
    cmp "$work/回单" "$here/验例/释奠寻句回单.txt"
    chart_sample="$here/../影本旁证/御制释奠.txt"
    src="$here/验例/释奠四录.txt"
    page_sample="$work/录"
    sed 's/飈馭回復/神馭還復/;s/扵昭盛容/於昭聖容/;s/神其来格/神其來格/' "$src" > "$page_sample"
    check 只齐元录 "$original" 1 '底同9。元史同位原字直合10'
    change_row 2640 '度越剛聖' '度越前聖'
    check 试本三面直同 "$work/试本" 0 '原字直合10 字形对读0 借旁录定位0'
    sed 's/度越前聖惟王神明/惟王神明度越前聖/;s/誰底其盛惟王神明度越$/誰底其盛度越前聖惟王/;s/^前聖粢帛/神明粢帛/' "$src" > "$page_sample"
    check 明史两句倒次 "$original" 2 '各录句位相争'
    sed 's/神驭还复/神驭旋复/' "$src" > "$page_sample"
    check 失去唯一见证 "$original" 2 '四录无同题'
    page_sample=
    chart_sample="$work/影"
    sed 's/59左09 大哉聖王/59左09 大哉宣聖/' "$here/../影本旁证/御制释奠.txt" > "$chart_sample"
    check 两题一位 "$original" 2 '两题同位'
    sed 's/59左06 神馭還復/59左06 神馭旋復/' "$here/../影本旁证/御制释奠.txt" > "$chart_sample"
    check 只换影题 "$original" 1 '底神馭還復影神馭旋復 送神6' '底同8'
)
check_shi_fen() (
    mode=--释奠分均
    check 两谱各依其均 "$original" 0 '据[直]各28圈 今按仲 正28始28 元按题 正22始28 互换七始 今7元16' '据[直形旁]各40圈 今按仲 正40始40 元按题 正34始40 互换七始 今15元28'
    cmp "$work/回单" "$here/验例/释奠分均回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$work/圈"
    sed 's/今所用譜 太南林仲/今所用譜 大南林仲/' "$src" > "$chart_sample"
    check 今圈换大 "$original" 1 '今按仲 正39始39 元按题 正34始40'
    sed 's/元朝頒行譜 林黃姑太/元朝頒行譜 林黃仲太/' "$src" > "$chart_sample"
    check 元圈换仲 "$original" 1 '元按题 正33始39' '据[直]各28圈 今按仲 正28始28 元按题 正22始28'
    sed 's/元朝頒行譜 黃南林姑/元朝頒行譜 應南林姑/' "$src" > "$chart_sample"
    check 入始非正 "$original" 0 '各40圈 今按仲 正40始40 元按题 正33始40'
    sed 's/元朝頒行譜 黃南林姑/元朝頒行譜 黃南林/' "$src" > "$chart_sample"
    check 元栏缺圈 "$original" 2 '缺读'
    chart_sample="$src"
    page_sample="$work/录"
    sed 's/黃鐘宫三成/仲吕宫三成/' "$here/验例/释奠四录.txt" > "$page_sample"
    check 迎神易宫 "$original" 1 '迎神3維持王化 直 今南林仲太入仲 正4始4 元應南蕤姑入仲 正1始3'
    sed 's/黃鐘宫三成/異名宫三成/' "$here/验例/释奠四录.txt" > "$page_sample"
    check 宫名无据 "$original" 2 '缺读'
)
check_shi_fan() (
    mode=--释奠反求
    check 分部求均 "$original" 1 '十题合看 今五正全容[仲] 七始全容[夾仲無]' '元五正全容[] 七始全容[] 五正最多[太林]24/40' '初 元南應姑蕤 五正全容[太南] 七始全容[黃太林南]' '送 元林黃姑太 五正全容[黃] 七始全容[黃仲無]' '元七始含题5 唯一合题3'
    cmp "$work/回单" "$here/验例/释奠反求回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$src"
    page_sample="$work/录"
    sed 's/黃鐘宫三成/仲吕宫三成/' "$here/验例/释奠四录.txt" > "$page_sample"
    check 题改不动候列 "$original" 1 '七始全容[黃] 五正最多[黃]14/16 揭题仲' '元七始含题4 唯一合题2'
    page_sample=
    chart_sample="$work/影"
    sed 's/譜 南應姑蕤$/譜 南姑夾蕤/;s/譜 林黃姑太$/譜 黃南林蕤/' "$src" > "$chart_sample"
    check 试造五部独得 "$original" 0 '元七始含题5 唯一合题5' '今五正含仲5 独仲3'
    sed -E 's/(見今所用譜 )([^ ]+)( 元朝頒行譜 ).*/\1\2\3\2/' "$src" > "$chart_sample"
    check 元尽随今 "$original" 1 '元五正全容[仲] 七始全容[夾仲無]' '元七始含题0 唯一合题0'
    sed 's/59左06/59左00/' "$src" > "$chart_sample"
    check 题序有失 "$original" 2 '十题页序'
)
check_shi_zhuan() (
    mode=--释奠转谱
    check 逐句求差 "$original" 1 '40圈原位同2 依题移仲同4 整句0。共移[10]最多同9 逐句择移最多同24 整句0。句内30邻距同12' '差[ 1 1 9 9] 随题移1同2 最多移[1,9]同2'
    cmp "$work/回单" "$here/验例/释奠转谱回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$work/影"
    sed -E 's/(見今所用譜 )([^ ]+)( 元朝頒行譜 ).*/\1\2\3\2/' "$src" > "$chart_sample"
    check 试造今元同谱 "$original" 0 '40圈原位同40 依题移仲同0' '共移[0]最多同40 逐句择移最多同40 整句10。句内30邻距同30'
    sed -E 's/(見今所用譜 )([^ ]+)( 元朝頒行譜 ).*/\1大黃黃夷\3黃應應林/' "$src" > "$chart_sample"
    check 试造跨黄加一 "$original" 0 '共移[1]最多同40 逐句择移最多同40 整句10。句内30邻距同30'
    sed 's/見今所用譜 太南林仲/見今所用譜 林姑太南/' "$src" > "$chart_sample"
    check 不动元栏 "$original" 1 '元黃南林姑今林姑太南 差[ 7 7 7 5]'
    sed 's/見今所用譜 太南林仲/見今所用譜 仲太黃南/' "$src" > "$chart_sample"
    check 按题只合一整句 "$original" 1 '差[ 5 5 5 5] 随题移5同4' '依题移仲同8 整句1'
    sed 's/元朝頒行譜 林黃姑太/元朝頒行譜 林○姑太/' "$src" > "$chart_sample"
    check 圈不代律 "$original" 2 '缺读'
)
check_shi_pai() (
    mode=--释奠排宫
    check 隐序排宫 "$original" 0 '各部独取共12种' '去重共30排 全容1排[黃南南姑黃/] 揭题黃南南姑黃'
    cmp "$work/回单" "$here/验例/释奠排宫回单.txt"
    src="$here/../影本旁证/御制释奠.txt"
    chart_sample="$src"
    page_sample="$work/录"
    sed '34s/黃鐘宫/南吕宫/;55s/南吕宫/黃鐘宫/' "$here/验例/释奠四录.txt" > "$page_sample"
    check 互置题宫 "$original" 1 '全容1排[黃南南姑黃/] 揭题南黃南姑黃'
    sed '88s/南吕宫/仲吕宫/' "$here/验例/释奠四录.txt" > "$page_sample"
    check 彻无谱不占数 "$original" 0 '元史徹豆奏娛安之曲 题仲吕宫' '全容1排[黃南南姑黃/]'
    page_sample=
    chart_sample="$work/影"
    sed 's/元朝頒行譜 林黃姑太/元朝頒行譜 姑蕤南應/' "$src" > "$chart_sample"
    check 两排不擅选 "$original" 1 '去重共30排 全容2排' '黃南黃姑南/' '黃南南姑黃/'
    sed 's/元朝頒行譜 南應姑蕤/元朝頒行譜 林黃姑太/' "$src" > "$chart_sample"
    check 无排不补 "$original" 1 '去重共30排 全容0排[]'
)

check_wang_si() (
    mode=--律准四载
    check 四载原录 "$original" 1 '合2/4' '五代 13弦九寸折90分' '清标12 弦号9 同序同底长11 重[8/10/12/]缺[2/4/6/]' '本载半弦至全弦外[太蔟短/]' '600;300;534;713;'
    cmp "$work/回单" "$here/验例/律准四载回单.txt"
    src="$here/验例/册府律准.txt"
    chart_sample="$work/两载"
    sed 's/宣聲長九寸/宣聲長九尺/' "$here/../影本旁证/王朴律准两载.txt" > "$chart_sample"
    page_sample="$work/册"
    sed 's/第八絃八尺/第二絃八尺/;s/第十絃七尺/第四絃七尺/;s/十二絃六尺/六絃六尺/' "$src" > "$page_sample"
    check 只调弦号 "$original" 1 '合3/4' '弦号12 同序同底长11 重[]缺[] 本载半弦至全弦外[太蔟短/]'
    sed 's/第三絃三尺/第三絃八尺/' "$page_sample" > "$work/全"
    page_sample="$work/全"
    check 两处长度三处弦号同底 "$original" 0 '合4/4' '册府 13弦九尺折900分 律序12 清标12 弦号12 同序同底长12'
    sed 's/為太簇/為夾鐘/' "$work/全" > "$work/册"
    page_sample="$work/册"
    check 同号同长异律 "$original" 1 '律序11 清标12 弦号12 同序同底长12' '合3/4'
    sed 's/七尺一寸三分/七尺一分三寸/' "$src" > "$page_sample"
    check 尺分寸倒置 "$original" 2 '缺读'
)
check_wang_ni() (
    mode=--律准逆校
    check 原刊逐柱遮长 "$original" 1 '4姑洗 推712/1 商712余0' '原列不可及1处' '单换全通1种[姑洗713转712/]'
    cmp "$work/回单" "$here/验例/律准逆校回单.txt"
    change '七尺一寸三分設柱為姑洗' '七尺一寸二分設柱為姑洗'
    check 试本姑洗七一二 "$work/试本" 0 '原列不可及0处' '候[712,712] 刊712 可及1'
    change '第八弦六尺設柱如林鍾' '第八弦六尺一分設柱如林鍾'
    check 另加远处断点 "$work/试本" 1 '候[600,600] 刊601 可及0' '单换全通0种[]'
    change '七尺一寸三分設柱為姑洗' '七尺一寸九分設柱為姑洗'
    check 一值断两处 "$work/试本" 1 '原列不可及2处' '单换全通1种[姑洗719转712/]'
    change '第十三弦四尺五寸設柱為黃鍾之清聲' '第十三弦四尺五寸設柱為黃鍾'
    check 末弦失清 "$work/试本" 2 '清标有差' '缺读'
)
check_tong_qiang() (
    mode=--四通强弱
    check 四通三录原文 "$original" 1 '711強差1/9 711強差1/9 711強差1/9 丝142/214/142' '同长同标9/12 同丝9/12' '方向合11/12/11' '小于一分9/11/10'
    cmp "$work/回单" "$here/验例/四通强弱回单.txt"
    src="$here/验例/四通三录.txt"
    chart_sample="$work/三录"
    sed 's/六尺四寸四曰/六尺四曰/g' "$src" > "$chart_sample"
    check 两录林钟只留六尺 "$original" 0 '方向合12/12/12' '小于一分10/11/11' '491強差55349/6561'
    sed 's/長七尺一寸一分強。/長七尺一寸一分弱。/' "$src" > "$chart_sample"
    check 通典姑洗反向 "$original" 1 '711強差1/9 711弱差1/9 711強差1/9' '方向合11/11/11'
    sed 's/宣聲長九尺，/宣聲長九寸，/' "$src" > "$chart_sample"
    check 异尺不混算 "$original" 2 '宣声长度异' '缺读'
)
check_wang_chi() (
    mode=--律准辨尺
    check 分级整列 "$original" 1 '尺9寸 寸9分 全729' '自续19列 最少异9柱 达到最少2列' '自续87列 最少异1柱 达到最少1列 首例[姑洗713转712/]' '不可及[南呂刊481推480余0母3/]' '自续42列 最少异3柱 达到最少1列 首例[南呂481转480/姑洗642转640/應鍾428转427/]'
    cmp "$work/回单" "$here/验例/律准辨尺回单.txt"
    change '七尺一寸三分設柱為姑洗' '七尺一寸二分設柱為姑洗'
    check 只试七一二 "$work/试本" 0 '可及12/12' '自续87列 最少异0柱 达到最少1列 首例[]'
    change '五尺一分設柱為無射' '五尺一寸設柱為無射'
    check 一分改寸 "$work/试本" 1 '751/510/668/450/' '無射刊510推500余2母3/' '仲呂刊668推680余0母3/'
    change '以一租黍之橫廣為一分，十分為寸，十寸為尺' '以一租黍之橫廣為一分，九分為寸，十寸為尺'
    check 横分随文 "$work/试本" 1 '横黍 尺10寸 寸9分 全810' '试纵寸横分 尺9寸 寸9分 全729'
    change '以一租黍之橫廣為一分，十分為寸，十寸為尺' '以一租黍之橫廣為一分，幾分為寸，十寸為尺'
    check 分率失字 "$work/试本" 2 '分率缺读' '缺读'
    change '第十三弦四尺五寸設柱為黃鍾之清聲' '第十三弦四尺五寸一分設柱為黃鍾之清聲'
    check 末柱另折 "$work/试本" 1 '黃鍾刊451推450余0母2/' '最少异2柱 达到最少1列 首例[姑洗713转712/黃鍾451转450/]'
    change '第五弦七尺一寸三分設柱為姑洗' '第五弦七尺三分一寸設柱為姑洗'
    check 寸分逆序 "$work/试本" 2 '寸位缺读'
)

check_wen_chen() (
    mode=--文利辰位
    check 大象原文 "$original" 1 '底酉读南昌' '底辰律11/12' '影辰律12/12' '同6/6' '进至90 退至39 五对差[3/3/3/3/3/]'
    cmp "$work/回单" "$here/验例/文利辰位回单.txt"
    change '卯夾鍾、酉南昌為角' '卯夾鍾、酉南呂為角'
    cp "$work/试本" "$work/据影"
    original="$work/据影"
    check 据影试读 "$original" 0 '底辰律12/12' '大象1 进退1 复句1'
    change '亥應鍾為宮，寅太蔟' '亥應鍾為商，寅太蔟'
    check 只换声 "$work/试本" 1 '底辰律12/12 组声6/7'
    change '陰之始退以六分，而後則五辰' '陰之始退以五分，而後則五辰'
    check 退首少一 "$work/试本" 1 '同5/6' '退至40 五对差[4/4/4/4/4/]'
    change '醜大呂、亥應鍾為宮' '丑大呂、亥應鍾為宮'
    check 丑醜通读 "$work/试本" 0 '大象1'
    src="$here/验例/文利三页.txt"
    chart_sample="$work/影"
    sed 's/酉南呂/亥南呂/' "$src" > "$chart_sample"
    check 影辰错位 "$original" 1 '影南呂在亥 辰序应酉' '影辰律11/12'
    sed 's/【027左大象】/【027左大象】【027左大象】/' "$src" > "$chart_sample"
    check 影签重出 "$original" 2 '影录重签'
)
check_wen_sheng() (
    mode=--文利生数
    check 五声原句 "$original" 0 '底影4/4 相邻差[30/10/-20/-10/]合4/4 乘式5/5 乘数回对五声5/5' '试一律取成数合2/5 宫取生数余取成数合3/5 再试交换商角合5/5' '同正声数2/2'
    cmp "$work/回单" "$here/验例/文利生数回单.txt"
    change '或加三十，或加一十，或減二十' '或加三十，或減一十，或減二十'
    check 差号错 "$work/试本" 1 '底影3/4' '合3/4 乘式5/5'
    change '當河圖之八數，十乘之而為八十' '當河圖之八數，九乘之而為八十'
    check 乘数独改 "$work/试本" 1 '辨句8乘9得80 复算72' '乘式4/5 乘数回对五声5/5'
    change '宮聲五十，商聲八十，角聲九十' '宮聲五十，商聲九十，角聲八十'
    check 试换商角 "$work/试本" 1 '乘数回对五声3/5' '宫取生数余取成数合5/5' '相邻差[40/-10/-10/-10/]'
    change '又以變宮五十、變徵七十為二變' '又以變宮六十、變徵七十為二變'
    check 变宫换数 "$work/试本" 1 '变宫60变徵70 同正声数1/2'
    change '其數九。故黃鍾之商' '其數八。故黃鍾之商'
    check 内六成数另试 "$work/试本" 0 '内六生4成8' '宫取生数余取成数合4/5 再试交换商角合4/5'
    change '宮聲五十，商聲八十，角聲九十' '宮聲五十，商聲八十，角聲九某'
    check 缺一字 "$work/试本" 2 '缺读'
)
check_wen_ju() (
    mode=--文利举成
    check 举成两读 "$original" 0 '每级9 读512/81寸 到分商56余8 弃56舍57 即6寸3分 合刊1' '每级10 读628/100寸 到分商62余8 弃62舍63 即6寸3分 合刊1' '内四商同3/3 余数交接与法比4/4 末余0' '与率等长九进1十进0 外二底影1'
    cmp "$work/回单" "$here/验例/文利举成回单.txt"
    change '舊法黃鍾長九寸【每寸十分，餘律仿此。】林鍾' '舊法黃鍾長九寸【每寸八分，餘律仿此。】林鍾'
    check 前表另注 "$work/试本" 0 '与率等长九进1十进0'
    change '黃鍾長九寸【每寸九分，餘律仿此。】' '黃鍾長九寸【每寸十分，餘律仿此。】'
    check 本表错注 "$work/试本" 2 '内四九分注异'
    change '舊法置蕤賓之率十二萬四千四百一十六' '舊法置蕤賓之率十二萬四千四百一十七'
    check 率加一 "$work/试本" 1 '内四商同3/3 余数交接与法比2/4 末余1' '与率等长九进0十进0'
    change '但舉成數而曰六寸三分耳' '但舉成數而曰六寸二分耳'
    check 成数退一 "$work/试本" 1 '即6寸3分 合刊0' '外二底影0'
    change '而於蕤賓，則固曰管長六寸二分八厘' '而於蕤賓，則固曰管長六寸二分四厘'
    check 半下 "$work/试本" 1 '余4 弃56舍56' '余4 弃62舍62'
    change '而於蕤賓，則固曰管長六寸二分八厘' '而於蕤賓，則固曰管長六寸二分五厘'
    check 恰半 "$work/试本" 1 '余5 弃56舍57' '余5 弃62舍63' '与率等长九进0十进0'
    chart_sample="$work/影"
    sed 's/但舉成數而曰六寸三分耳/但舉成數而曰六寸四分耳/' "$here/验例/文利三页.txt" > "$chart_sample"
    check 影末异 "$original" 1 '合刊1' '外二底影0'
)
check_wen_bian() (
    mode=--文利辨位
    check 五生同率 "$original" 1 '底影1' '9/9/9/9 越1+0 起26244 刊12797 商13824余0/243' '10/9/10/10 越0+0 起35100 刊16688 商18488余216/243' '起39000 刊18488 商20543余51/243 舍20543 逐生界[20542,20544]' '同率16格 无越8 精确0 末弃0 末舍0 逐生取相邻整丝界内0' '额外命中3格'
    cmp "$work/回单" "$here/验例/文利辨位回单.txt"
    change '若以三寸九分為黃鍾，如呂氏' '若以三寸八分為黃鍾，如呂氏'
    check 起分退一 "$work/试本" 1 '底影0' '同率16格 无越16' '起38000 刊18488'
    change '若以三寸九分為黃鍾，如呂氏上下相生之法而損益之，至於應鍾止長一寸八分四厘八毫八絲' '若以三寸五分為黃鍾，如呂氏上下相生之法而損益之，至於應鍾止長一寸八分四厘三毫六絲'
    check 商中有余 "$work/试本" 1 '起35000 刊18436 商18436余52/243 舍18436' '10/10/10/9 越0+0 起31500 刊16593 商16592余144/243 舍16593' '精确0 末弃1 末舍2'
    change '三分所生，益之一分以上生。三分所生，去其一分以下生。黃鍾、大呂' '三分所生，益之二分以上生。三分所生，去其一分以下生。黃鍾、大呂'
    check 上生增一 "$work/试本" 1 '下2/3 上5/3' '起39000 刊18488 商32098'
    change '至於應鍾止長一寸八分四厘八毫八絲' '至於應鍾止長一寸八分四厘八絲'
    check 缺毫 "$work/试本" 2 '缺读'
    change '三分所生，益之一分以上生。三分所生，去其一分以下生。黃鍾、大呂' '二分所生，益之一分以上生。二分所生，去其一分以下生。黃鍾、大呂'
    cp "$work/试本" "$work/二分"
    original="$work/二分"
    change '若以三寸九分為黃鍾，如呂氏上下相生之法而損益之，至於應鍾止長一寸八分四厘八毫八絲' '若以四寸四分為黃鍾，如呂氏上下相生之法而損益之，至於應鍾止長一寸二分三厘七毫五絲'
    check 造例影异 "$work/试本" 1 '底影0' '起44000 刊12375 商12375余0/32'
    chart_sample="$work/影"
    sed 's/若以三寸九分/若以四寸四分/;s/一寸八分四釐八毫八絲/一寸二分三釐七毫五絲/' "$here/验例/文利三页.txt" > "$chart_sample"
    check 造例影合 "$work/试本" 0 '底影1' '下1/2 上3/2' '起44000 刊12375 商12375余0/32'
)
check_wen_ci() (
    mode=--文利雌雄
    check 两伍十二均 "$original" 0 '底影1 阳首句1 阴首句1 依黄钟移位阳合6/6 阴合6/6 跨界9/12' '对外四黄钟1 对外二仲吕1 对外四林钟1' '12律每律5调得60 图60 别载60调。每律7声得84 别载84声'
    cmp "$work/回单" "$here/验例/文利雌雄回单.txt"
    change '陽律三為宮商角，則陰呂二為徵羽' '陽律二為宮商角，則陰呂二為徵羽'
    check 阳数少一 "$work/试本" 1 '底影0 阳首句0 阴首句1'
    change '陰呂三為宮商角，則陽律二為徵羽' '陰呂三為宮角商，則陽律二為徵羽'
    check 阴声换序 "$work/试本" 1 '阳首句1 阴首句0'
    change '仲呂之均：仲呂為宮，林鍾為商' '仲呂之均：仲呂為宮，南呂為商'
    check 仲吕改商 "$work/试本" 1 '阳合6/6 阴合6/6' '对外四黄钟1 对外二仲吕0 对外四林钟1'
    change '是黃鍾一均之聲也。若林鍾為宮，則南呂為商' '是黃鍾一均之聲也。若林鍾為宮，則夷則為商'
    check 林钟改商 "$work/试本" 1 '对外四林钟0'
    change '黃鍾之均：黃鍾為宮，太蔟為商' '黃鍾之均：黃鍾為宮，大呂為商'
    check 本均改商 "$work/试本" 1 '阳合0/6 阴合0/6' '对外四黄钟0 对外二仲吕0 对外四林钟0'
    change '右手按之。黃鍾為首，居前面之中' '右手按之。黃鍾為首，居正面之中'
    check 界外改字 "$work/试本" 0 '底影1'
    change '但依陽律陰呂分別左右可也。黃鍾、太蔟' '但依陽律陰呂分別左右可也。大呂、太蔟'
    check 左列失黄 "$work/试本" 2 '阴阳缺律'
    change '此人聲所以統五聲、十二律、六十調、八十四聲' '此人聲所以統五聲、十二律、六十調、八十三聲'
    check 调同声异 "$work/试本" 1 '每律7声得84 别载83声'
)

check_bian_bu() (
    mode=--二变补位
    check 朱蔡间律 "$original" 0 '隔律实移7 内七相生7/7 五间空律[1/1/2/1/2] 对精义蔡引5/5' '黄钟推6應7蕤载6應7蕤 林钟推6蕤7大载6蕤7大' '新书短间末组[徵羽羽]'
    cmp "$work/回单" "$here/验例/二变补位回单.txt"
    change '然猶幸其隔八之序' '然猶幸其隔七之序'
    check 改隔 "$work/试本" 1 '隔律实移6 内七相生1/7'
    change '林鍾為宮，則第六變得蕤賓為變宮' '林鍾為宮，則第六變得姑洗為變宮'
    check 林均独误 "$work/试本" 1 '林钟推6蕤7大载6姑7大'
    change '至角與徵、羽與宮，相去乃二律' '至角與徵、羽與宮，相去乃一律'
    check 长间少一 "$work/试本" 1 '对精义蔡引3/5'
    change '應鍾為變宮，蕤賓為變徵。此聲氣之元' '應鍾為變宮，仲呂為變徵。此聲氣之元'
    check 中退一律 "$work/试本" 1 '内七相生6/7' '近徵位6对中5'
    change '第七變得大呂為變徵是也' '第七變得大為變徵是也'
    check 缺字 "$work/试本" 2 '缺读'
    chart_sample="$work/蔡"
    sed 's/角與徵羽與宫相去乃二律/角與徵羽與宫相去乃三律/' "$here/验例/蔡氏变声变律.txt" > "$chart_sample"
    check 蔡本少合 "$original" 1 '朱引1/2 蔡引1/2 新书1/3'
    sed 's/徵羽羽相去各/徵與羽相去各/' "$here/验例/蔡氏变声变律.txt" > "$chart_sample"
    check 末组三字试读 "$original" 0 '新书短间末组[徵與羽]'
)
check_bian_fen() (
    mode=--变声小分
    check 两步小分 "$original" 0 '乘9得576对576' '实384余0 归后42小分6 载42小分6' '实512余0对512 归后56小分8 载56小分8 再三分余2对2' '弃42续得56余0/3，舍43续得57余1/3'
    cmp "$work/回单" "$here/验例/变声小分回单.txt"
    change '三分角去一生變宮。三分變宮益一生變徵' '三分角去一生變宮。三分變宮益二生變徵'
    check 上益二 "$work/试本" 1 '实384余0' '实640余0对512'
    change '三分角去一生變宮。三分變宮益一生變徵' '三分角去三生變宮。三分變宮益一生變徵'
    check 损尽 "$work/试本" 2 '角尽'
    change '三分羽益一生角，角數六十四，姑洗長七寸九分寸之一，七九六十三又九分寸之一，為六十四也。三分角去一生變宮。' '三分羽益一生角，角數六十三，姑洗長七寸九分寸之一，七九六十三又九分寸之一，為六十四也。三分角去一生變宮。'
    check 换角 "$work/试本" 1 '内四角63 新书表64' '实378余0'
    src="$here/验例/蔡氏变声变律.txt"
    chart_sample="$work/蔡"
    sed 's/變宫聲四十二小分六/變宫聲四十二小分七/' "$src" > "$chart_sample"
    check 仅换宫余 "$original" 1 '归后42小分6 载42小分7'
    sed 's/二聲以九歸之/二聲以八歸之/' "$src" > "$chart_sample"
    check 仅换归法 "$original" 1 '原句得9 乘9 归8'
    sed 's/至變徵之數五百一十二/至變徵之數五百一十一/' "$src" > "$chart_sample"
    check 末积少一 "$original" 1 '实512余0对511'
    sed 's/角聲之實六十有四/角聲之實六十四/g' "$src" > "$chart_sample"
    check 省有 "$original" 0 '两述64/64'
)
check_bian_sheng() (
    mode=--六律再生
    check 六律原句 "$original" 0 '积95551488载95551488' '末实67108864' '对郑段524288/59049寸 合1。以郑段九寸作比524288/531441' '律序6/6 逐生无余6/6 整栏6/6 小分6/6 变正同率6/6'
    cmp "$work/回单" "$here/验例/六律再生回单.txt"
    change '舊法置應鍾之率九萬三千三百一十二' '舊法置應鍾之率九萬三千三百一十三'
    check 正律独移 "$work/试本" 1 '整栏6/6 小分6/6 变正同率5/6'
    change '上生者四因得五十二萬四千二百八十八寸為實' '上生者四因得五十二萬四千二百八十七寸為實'
    check 郑实退一 "$work/试本" 1 '对郑段524287/59049寸 合0'
    change '舊法置仲呂之率十三萬一千○七十二' '舊法置仲呂之率十三萬一千○七十三'
    check 起数进一 "$work/试本" 1 '内四仲吕131073' '整栏2/6 小分0/6 变正同率6/6' '对郑段524288/59049寸 合0'
    src="$here/验例/蔡氏变声变律.txt"
    chart_sample="$work/蔡"
    sed 's/小分四百八十六/小分四百八十五/' "$src" > "$chart_sample"
    check 小分退一 "$original" 1 '整栏6/6 小分5/6'
    sed 's/十□萬三千五百六十三/十一萬三千五百六十三/' "$src" > "$chart_sample"
    check 空处填一 "$original" 1 '试读113563小分45' '整栏5/6 小分6/6'
    sed 's/六千五百□□八小分/六千五百○八小分/' "$src" > "$chart_sample"
    check 两框试圈 "$original" 0 '载[十一萬六千五百○八]试读116508'
    sed 's/小分四百三十二/小分四百□三十二/' "$src" > "$chart_sample"
    check 未知缺文 "$original" 2 '缺读'
    sed 's/置一而六三之得/置一而五三之得/' "$src" > "$chart_sample"
    check 少三一次 "$original" 1 '置一5次乘三得243' '逐生无余5/6'
)
check_bian_ban() (
    mode=--变律全半
    check 全半原列 "$original" 1 '太蔟半 九进满位[分]' '由对栏推太蔟半[三寸八分四釐五毫六絲六忽八初]' '由对栏推南呂全[五寸二分三釐一毫六絲一初六秒]' '由对栏推姑洗全[七寸一釐二毫二絲二初二秒]' '足数7/12 弃9/12 舍8/12' '互合2/5 两路重推相同3处' '商22369621余1/3' '商11184810余2/3 舍11184811'
    cmp "$work/回单" "$here/验例/变律全半回单.txt"
    change '置一而九三之以為寸法』者，其術一也' '置一而八三之以為寸法』者，其術一也'
    check 外一改法 "$work/试本" 2 '外一寸法次数'
    src="$here/验例/蔡氏变声变律.txt"
    chart_sample="$work/蔡"
    sed 's/三寸九分四釐五毫/三寸八分四釐五毫/' "$src" > "$chart_sample"
    check 太蔟单试 "$original" 1 '互合3/5 两路重推相同2处'
    sed -e 's/五寸二分三釐一毫六忽一初/五寸二分三釐一毫六絲一初/' -e 's/七寸一釐一毫二絲一初二秒/七寸一釐二毫二絲二初二秒/' "$chart_sample" > "$work/试三"
    cp "$work/试三" "$chart_sample"
    check 三处合试 "$original" 0 '足数10/12 弃12/12 舍11/12 尾注方向12/12' '互合5/5'
    sed 's/六秒彊不用/七秒彊不用/' "$work/试三" > "$chart_sample"
    check 应半取近 "$original" 1 '弃11/12 舍12/12 尾注方向11/12'
    sed 's/四秒餘算/四秒/' "$work/试三" > "$chart_sample"
    check 仅去余注 "$original" 1 '弃12/12 舍11/12 尾注方向11/12'
    sed 's/三寸八分四釐五毫/三寸八分四釐五毫一毫/' "$work/试三" > "$chart_sample"
    check 重毫 "$original" 2 '缺读'
    sed 's/小分四百八十六/小分四百八十七/' "$work/试三" > "$chart_sample"
    check 黄律余加一 "$original" 1 '足数8/12' '互合4/4'
)
check_bian_wei() (
    mode=--七声分位
    check 两书分列 "$original" 0 '琴图按声对律84/84 蔡半声12/12 变律12/12 全半用否12/12' '半声39 变律21 二变24。变律兼半声15 二变兼半声17 二变兼变律11 三者兼8' '正63载63 变21载21' '五正60载60调 二变24载24' '大吕均和位同时属二变、变黄钟与半声1'
    cmp "$work/回单" "$here/验例/七声分位回单.txt"
    change '但有變宮變徵二音，變宮變徵二音亦正律也' '但有變宮變徵二音，變宮變徵二音亦變律也'
    check 偷换名义 "$work/试本" 1 '精义称84声正律[變宮變徵二音亦變律也]'
    src="$here/验例/蔡氏变声变律.txt"
    chart_sample="$work/蔡"
    sed 's/夷則南吕五半聲/夷則南吕四半聲/' "$src" > "$chart_sample"
    check 半声联题 "$original" 1 '蔡半声10/12 变律12/12'
    sed 's/仲吕六變律/仲吕五變律/' "$src" > "$chart_sample"
    check 仲均少变 "$original" 1 '蔡半声12/12 变律11/12'
    sed 's/八十四聲正律六十三變律二十一/八十四聲正律六十四變律二十/' "$src" > "$chart_sample"
    check 合数不改 "$original" 1 '正63载64 变21载20'
    sed 's/四絲四忽七初不用/四絲四忽七初/' "$src" > "$chart_sample"
    check 太蔟删注 "$original" 1 '未见变太蔟全 原注不用0' '全半用否11/12'
    sed 's/全五寸八分二釐四毫一絲一忽三初/全五寸八分二釐四毫一絲一忽三初不用/' "$src" > "$chart_sample"
    check 林钟添注 "$original" 1 '用到变林鍾全 原注不用' '全半用否11/12'
    sed 's/黄鐘十七萬四千七百六十二小分/林鐘十七萬四千七百六十二小分/' "$src" > "$chart_sample"
    check 重律 "$original" 2 '六律用否失序'
    sed 's/大吕為宫黄鐘為變宫時/大吕為宫黄鐘為變徵時/' "$src" > "$chart_sample"
    check 大吕异名 "$original" 1 '蔡例[大吕為宫黄鐘為變徵時'
    chart_sample="$src"
    page_sample="$work/琴"
    sed '2s/宮商角中徵羽和/宮商角和徵羽中/' "$here/../影本旁证/七音琴.txt" > "$page_sample"
    check 中和对换 "$original" 1 '黃均和推應图蕤' '黃均中推蕤图應' '琴图按声对律82/84'
    sed '2s/宮商角中徵羽和/宮商角中徵羽中/' "$here/../影本旁证/七音琴.txt" > "$page_sample"
    check 失和 "$original" 2 '七声名缺重'
)
check_bian_ying() (
    mode=--应钟反率
    check 四积藏首 "$original" 1 '反求同首率且无余4/4 依四刊除数整复声2/4 反率93312 内四应钟93312 首题93322 宫除93312' '依刊除数93311得54余54' '依刊除数93112得48余9600' '题首乘得7559082 反率乘得7558272' '内四十二率通式合60/60' '之字不作数字'
    cmp "$work/回单" "$here/验例/应钟反率回单.txt"
    change '舊法置應鍾之率九萬三千三百一十二' '舊法置應鍾之率九萬三千三百一十三'
    check 单改内四 "$work/试本" 1 '反率93312 内四应钟93313' '通式合60/60'
    src="$here/验例/蔡氏变声变律.txt"
    chart_sample="$work/蔡"
    sed 's/假令應鐘九萬三千三百二十二/假令應鐘九萬三千三百一十二/' "$src" > "$work/换首"
    cp "$work/换首" "$chart_sample"
    check 只换首 "$original" 1 '首题93312 宫除93312' '题首乘得7558272 反率乘得7558272'
    sed -e 's/為徵以九萬三千三百一十一約/為徵以九萬三千三百一十二約/' -e 's/為羽以九萬三千一百一十二約/為羽以九萬三千三百一十二約/' "$work/换首" > "$chart_sample"
    check 宫积留疑 "$original" 1 '依四刊除数整复声4/4' '之字不作数字'
    sed 's/七百五十五萬八千二百之十二/七百五十五萬八千二百七十二/' "$chart_sample" > "$work/四处"
    cp "$work/四处" "$chart_sample"
    check 四处同试 "$original" 0 '宫积试读7558272' '反求同首率且无余4/4 依四刊除数整复声4/4'
    sed 's/七百五十五萬八千二百七十二/七百五十五萬八千二百七十一/' "$work/四处" > "$chart_sample"
    check 宫积少一 "$original" 1 '宫积试读7558271'
    sed 's/六百七十一萬八千四百六十四/六百七十一萬八千四百六十五/' "$work/四处" > "$chart_sample"
    check 商积加一 "$original" 1 '除声72反得93312余1' '反求同首率且无余3/4'
    sed 's/五百□□三萬八千八百四十八/五百□三萬八千八百四十八/' "$src" > "$chart_sample"
    check 余框拒猜 "$original" 2 '缺读'
)

check_liu_qibi() (
    mode=--六十起毕
    check 起毕对谱 "$original" 0 '蔡表调题60/60 案语两端24/24 起毕同组12/12' '五調 对题60/60 起调60/60 毕曲60/60' '五曲 对题60/60 起调60/60 毕曲60/60'
    cmp "$work/回单" "$here/验例/六十起毕回单.txt"
    change '至於應鍾為宮，凡六十調' '至於應鍾為宮，凡五十九調'
    check 贯珠少调 "$work/试本" 1 '精义内六 贯珠59调 循环60曲'
    src="$here/验例/蔡氏六十调.txt"
    chart_sample="$work/蔡"
    sed 's/並用黄鍾起調黄鍾畢曲/並用黄鍾起調大吕畢曲/' "$src" > "$chart_sample"
    check 只改案毕 "$original" 1 '起毕同组11/12' '五調 对题60/60 起调60/60 毕曲55/60' '五曲 对题60/60 起调60/60 毕曲55/60'
    sed 's/至夾鍾羽並用/至夷則羽並用/' "$src" > "$chart_sample"
    check 组尾错题 "$original" 1 '案语两端23/24 起毕同组12/12'
    sed '3s/無射商/夷則商/' "$src" > "$chart_sample"
    check 调题错均 "$original" 1 '调题夷則商不在黃组商位' '蔡表调题59/60'
    sed '61d' "$src" > "$chart_sample"
    check 缺末题 "$original" 2 '缺读'
    chart_sample="$src"
    page_sample="$work/南"
    src="$here/../影本旁证/南风两格影录.txt"
    sed '17s/為羽 南/為羽 林/' "$src" > "$page_sample"
    check 贯珠改起 "$original" 1 '五調南呂為羽 起谱林案南' '五調 对题60/60 起调59/60 毕曲60/60' '五曲 对题60/60 起调60/60 毕曲60/60'
    sed '90s/黃 一變/太 一變/' "$src" > "$page_sample"
    check 循环改毕 "$original" 1 '五曲黃鍾之宮 毕谱太案黃' '五曲 对题60/60 起调60/60 毕曲59/60'
    sed '89s/皆以黃鍾/皆以大呂/' "$src" > "$page_sample"
    check 组注独异 "$original" 1 '五曲 对题55/60 起调60/60 毕曲60/60'
)
check_wu_nicha() (
    mode=--五声逆查
    check 典志原段 "$original" 1 '十二琴图弦名与声84/84 去重可奏60/60' '通典 本段未列姑洗自宫，五格不补' '通典 实见11律 逆查55/55 待识0 有差0 缺列5' '通志 姑洗为杜鍾之羽 律名待识，逆推林鍾，只列候读' '通志 实见12律 逆查59/60 待识1 有差0 缺列0'
    cmp "$work/回单" "$here/验例/五声逆查回单.txt"
    src="$here/验例/典志五声.txt"
    chart_sample="$work/典志"
    sed 's/杜鍾/林鍾/' "$src" > "$chart_sample"
    check 只试杜字 "$original" 1 '通志 实见12律 逆查60/60 待识0 有差0 缺列0' '逆查55/55 待识0 有差0 缺列5'
    sed '2s/。中呂之律/。姑洗之律自為其宮，為林鍾之羽，為南呂之徵，為黃鍾之角，為太蔟之商，此姑洗之五聲也。中呂之律/;s/杜鍾/林鍾/' "$src" > "$chart_sample"
    check 假设补行试字 "$original" 0 '通典 实见12律 逆查60/60' '通志 实见12律 逆查60/60'
    sed 's/杜鍾/黃鍾/' "$src" > "$chart_sample"
    check 有名而错 "$original" 1 '通志 实见12律 逆查59/60 待识0 有差1 缺列0'
    sed '2s/為南呂之商，為姑洗之徵/為姑洗之徵，為南呂之商/' "$src" > "$chart_sample"
    check 支序可换 "$original" 1 '通典應鍾 應鍾宮 太蔟羽 姑洗徵 南呂商 林鍾角' '通典 实见11律 逆查55/55'
    sed '2s/為南呂之商，為姑洗之徵/為南呂之徵，為姑洗之徵/' "$src" > "$chart_sample"
    check 重声 "$original" 2 '五声名重出'
    sed '4s/此姑洗之五聲/此南吕之五聲/' "$src" > "$chart_sample"
    check 句尾错主 "$original" 2 '同句本律首尾不同'
    chart_sample="$src"
    page_sample="$work/琴"
    sed '3s/黃鍾宮/太蔟宮/' "$here/../影本旁证/南风两格影录.txt" > "$page_sample"
    check 琴缺黄宫 "$original" 1 '去重可奏59/60' '通典 实见11律 逆查54/55' '通志 实见12律 逆查58/60'
)
trial_cai_cells() {
    # 行号从表头起。十二格仅在临时试本替读，检验推算约束能否相容。
    sed '2s/大正/太正/
13s/大正/太正/
40s/始正/姑正/
39s/大變半/太變半/
44s/太半/大半/
49s/應半/應變/
54s/太半/大半/
59s/大半大半/大半太半/
42s/夾變半/夾半/
9s/夾　/夾半/
14s/大變半/太變半/
8s/仲　/仲半/' "$here/验例/蔡氏六十调.txt" > "$1"
}
check_qi_zhengbian() (
    mode=--七栏正变
    check 原载七栏 "$original" 1 '隔八对琴84/84 蔡字对琴412/420 蔡字对推412/420' '蔡标对推416/420 明标有差2 空白2 字标同合408/420' '仲均角调中栏 载應半 推應變 琴應' '應均商调中栏 载仲缺 推仲半 琴仲'
    cmp "$work/回单" "$here/验例/七栏正变回单.txt"
    change '然猶幸其隔八之序' '然猶幸其隔七之序'
    check 失隔八 "$work/试本" 2 '隔八有变'
    src="$here/验例/蔡氏六十调.txt"
    chart_sample="$work/蔡"
    sed 's/夾　/夾半/;s/仲　/仲半/' "$src" > "$chart_sample"
    check 只补两空 "$original" 1 '蔡标对推418/420 明标有差2 空白0 字标同合410/420'
    sed '2s/大正/太半/' "$src" > "$chart_sample"
    check 字合标异 "$original" 1 '蔡字对推413/420' '蔡标对推415/420 明标有差3 空白2 字标同合408/420'
    sed '3s/黄變半/黄半變/' "$src" > "$chart_sample"
    check 变半失序 "$original" 2 '蔡表律字失位'
    sed '2s/$/太正/' "$src" > "$chart_sample"
    check 多一栏 "$original" 2 '蔡表七格余字'
    trial_cai_cells "$chart_sample"
    check 假设十二格 "$original" 0 '隔八对琴84/84 蔡字对琴420/420 蔡字对推420/420' '蔡标对推420/420 明标有差0 空白0 字标同合420/420'
    page_sample="$work/琴"
    sed '2s/宮商角中徵羽和/宮商角和徵羽中/' "$here/../影本旁证/七音琴.txt" > "$page_sample"
    check 另改琴图 "$original" 1 '隔八对琴82/84 蔡字对琴410/420 蔡字对推420/420' '字标同合420/420'
)
check_tong_wujian() (
    mode=--同均五见
    check 原表互证 "$original" 1 '黃均商栏字[大大太太太] 候太3见 遮一合0异2空0待3' '字分84栏 五同77 四同6 三同1 不定0' '字遮一420次 合409 异8 空0 待3' '标遮一420次 合416 异2 空2 待0'
    cmp "$work/回单" "$here/验例/同均五见回单.txt"
    src="$here/验例/蔡氏六十调.txt"
    chart_sample="$work/蔡"
    sed '2s/大正/夾正/;13s/大正/夾正/;24s/太正/大正/' "$src" > "$chart_sample"
    check 三字不定 "$original" 1 '黃均商栏字[夾夾大太太] 候未定0见 遮一合0异0空0待5' '字遮一420次 合409 异6 空0 待5'
    sed '2s/大正/太正/' "$src" > "$chart_sample"
    check 四处同字 "$original" 1 '字分84栏 五同77 四同7 三同0 不定0' '字遮一420次 合413 异7 空0 待0'
    sed 's/應鍾\(.\)應正大半夾半仲半/應鍾\1應正大半夾半仲　/' "$src" > "$chart_sample"
    check 五空不取 "$original" 1 '應均中栏标[缺缺缺缺缺] 候未定0见' '标遮一420次 合412 异2 空1 待5'
    sed '3s/無射商/無射羽/' "$src" > "$chart_sample"
    check 串调 "$original" 2 '蔡表调题失序'
    trial_cai_cells "$chart_sample"
    check 替读互证 "$original" 0 '字遮一420次 合420 异0 空0 待0' '标遮一420次 合420 异0 空0 待0'
    sed 's/黄鍾\(.\)黄正太正/黄鍾\1黄正大正/' "$chart_sample" > "$work/同讹"
    chart_sample="$work/同讹"
    check 同讹内校未见 "$original" 0 '字分84栏 五同84'
    mode=--七栏正变
    check 同讹外校查出 "$original" 1 '隔八对琴84/84 蔡字对琴415/420 蔡字对推415/420'
)
check_cai_paipu() (
    mode=--蔡表排谱
    check 原表排曲 "$original" 1 '五調 题60/60 整曲53/60 逐字1523/1560 起58/60 毕58/60' '五曲 题60/60 整曲53/60 逐字1523/1560 起58/60 毕58/60' '五調黃均商调 差6字 1大/太 6大/太 11大/太 16大/太 21大/太 26大/太'
    cmp "$work/回单" "$here/验例/蔡表排谱回单.txt"
    src="$here/验例/蔡氏六十调.txt"
    chart_sample="$work/蔡"
    sed '13s/大正/太正/' "$src" > "$chart_sample"
    check 只换商调 "$original" 1 '整曲54/60 逐字1529/1560 起59/60 毕59/60'
    sed '2s/大正/太正/' "$src" > "$chart_sample"
    check 只换宫调 "$original" 1 '整曲54/60 逐字1528/1560 起58/60 毕58/60'
    sed '39s/大變半/太變半/;42s/夾變半/夾半/' "$src" > "$chart_sample"
    check 只换二变律字和一标 "$original" 1 '整曲53/60 逐字1523/1560'
    cmp "$work/回单" "$here/验例/蔡表排谱回单.txt"
    sed '2s/大正/太正/;13s/大正/太正/;40s/始正/姑正/;44s/太半/大半/;54s/太半/大半/;59s/大半大半/大半太半/;14s/大變半/太變半/' "$src" > "$chart_sample"
    check 只试五声七字 "$original" 0 '五調 题60/60 整曲60/60 逐字1560/1560' '五曲 题60/60 整曲60/60 逐字1560/1560'
    mode=--七栏正变
    check 七字之外 "$original" 1 '蔡字对推419/420' '字标同合415/420'
    mode=--蔡表排谱
    page_sample="$work/南"
    sed '17s/南林姑/南太姑/' "$here/../影本旁证/南风两格影录.txt" > "$page_sample"
    check 只改贯珠第二字 "$original" 1 '五調黃均羽调 差1字 2林/太' '五調 题60/60 整曲59/60 逐字1559/1560 起60/60 毕60/60' '五曲 题60/60 整曲60/60 逐字1560/1560'
)
check_jun_zisheng() (
    mode=--十二均子声
    check 五七分列 "$original" 1 '黄钟均变宫應鍾距11 变徵蕤賓距6' '有半声11均 只计五声得9均 加二变得11均' '通典仲呂 推正3子2[徵羽] 明言用子2 尾正2子3 共5' '通志仲呂 推正3子2[徵羽] 明言用子2 尾正3子1 共4' '通典 半声推22尾23 全正3均 明言次数合11/12 正子尾数合11/12 相加为五12/12' '通志 半声推22尾20 全正3均 明言次数合12/12 正子尾数合10/12 相加为五11/12'
    cmp "$work/回单" "$here/验例/十二均子声回单.txt"
    change '如黃鍾為宮，則第六變得應鍾為變宮' '如黃鍾為宮，則第六變得無射為變宮'
    check 变宫低一律 "$work/试本" 1 '变宫無射距10' '有半声11均 只计五声得9均 加二变得10均'
    change '其餘十一律則有半聲' '其餘九律則有半聲'
    check 改总不动推 "$work/试本" 1 '有半声9均 只计五声得9均 加二变得11均'
    src="$here/验例/典志旋均.txt"
    chart_sample="$work/旋"
    sed 's/中呂之調正聲三子聲一/中呂之調正聲三子聲二/' "$src" > "$chart_sample"
    check 志补一声 "$original" 1 '通志 半声推22尾21 全正3均 明言次数合12/12 正子尾数合11/12 相加为五12/12'
    sed 's/中呂之調，正聲二，子聲三/中呂之調，正聲三，子聲二/;s/中呂之調正聲三子聲一/中呂之調正聲三子聲二/;s/㽔賔之調亦一子聲四正聲/㽔賔之調亦二子聲三正聲/' "$src" > "$chart_sample"
    check 只试段尾 "$original" 1 '通典 半声推22尾22 全正3均 明言次数合11/12 正子尾数合12/12' '通志 半声推22尾22 全正3均 明言次数合12/12 正子尾数合12/12'
    sed 's/以蕤賓為宮，蕤賓上生大呂為徵，/以蕤賓為宮，蕤賓上生大呂為徵，故用子聲為徵，/' "$chart_sample" > "$work/试句"
    chart_sample="$work/试句"
    check 再试明言 "$original" 0 '通典 半声推22尾22 全正3均 明言次数合12/12 正子尾数合12/12'
    sed 's/中呂之調正聲三子聲一/中呂之調正聲三正聲一/' "$src" > "$chart_sample"
    check 重正丢子 "$original" 2 '缺子声数'
)
check_sisheng_zhengcha() (
    mode=--四生正查
    check 两书四生 "$original" 1 '通典 所生律48/48 声名48/48 明载所从合47/48 省主1 名位方向47/48 四句止11/12 另见1' '通志 所生律48/48 声名47/48 明载所从合48/48 省主0 名位方向48/48 四句止12/12 另见0' '通志林鍾宮 太蔟徵 南呂商 姑洗羽 應鍾角' '通典林鍾宮 太蔟徵 南呂商 姑洗羽 應鍾角' '通典南呂 四句后又见蕤賓上生大呂為角'
    cmp "$work/回单" "$here/验例/四生正查回单.txt"
    change '無射生仲呂，仲呂生黃鍾，陽律配陰呂' '無射生仲呂，仲呂生大呂，陽律配陰呂'
    check 末生错律 "$work/试本" 2 '内六隔八有差'
    src="$here/验例/典志旋均.txt"
    chart_sample="$work/旋"
    sed '4s/大呂下生夷則為角夷則上生/大呂下生夷則為商夷則上生/' "$src" > "$chart_sample"
    check 志仅换声 "$original" 1 '通志 所生律48/48 声名48/48' '通典 所生律48/48 声名48/48 明载所从合47/48'
    sed '4s/大呂下生夷則為角/大呂下生夷則為商/' "$src" > "$chart_sample"
    check 误改前均 "$original" 1 '通志 所生律48/48 声名46/48'
    sed '4s/林鍾上生太蔟為徴/林鍾上生大呂為徴/' "$src" > "$chart_sample"
    check 只错目标律 "$original" 1 '通志 所生律47/48 声名47/48 明载所从合48/48'
    sed '4s/林鍾上生太蔟為徴/仲呂上生太蔟為徴/' "$src" > "$chart_sample"
    check 只错来源 "$original" 1 '通志 所生律48/48 声名47/48 明载所从合47/48'
    sed '2s/夾鍾上生無射為角/夾鍾下生無射為角/;2s/以南呂為宮，上生/以南呂為宮，南呂上生/;2s/蕤賓上生大呂為角。大呂正聲長/大呂正聲長/;4s/大呂下生夷則為角夷則上生/大呂下生夷則為商夷則上生/' "$src" > "$chart_sample"
    check 四处试读 "$original" 0 '通典 所生律48/48 声名48/48 明载所从合48/48 省主0 名位方向48/48 四句止12/12 另见0'
    sed '4s/夾鍾之均〔以夾鍾為宫/夾鍾之均〔以林鍾為宫/' "$src" > "$chart_sample"
    check 本均错主 "$original" 2 '缺读'
)

check_hui_lie() (
    mode=--律位排徽
    check 两端分列 "$original" 0 '十二方校正表325/325 倍表325/325 全弦1 十三徽外按位2 两徽之间20 恰落徽2' '外八13徽 载24律' '七徽左12 界1 右12' '含散弦步0至23正落1处 不含散弦步1至24正落2处'
    cmp "$work/回单" "$here/验例/律位排徽回单.txt"
    change '徽間復有二十四律之位' '徽間復有二十三律之位'
    check 改总位 "$work/试本" 1 '外八13徽 载23律' '十二方校正表325/325'
    change '七徽以右是為半律' '六徽以右是為半律'
    check 左右异界 "$work/试本" 1 '7徽以左是為正律，6徽以右是為半律'
    change '三千六百三十三萬八千六百九十九' '三千六百三十三萬八千六百九十八'
    check 兆尾改一 "$work/试本" 1 '大倍表异十二乘方下界'
    change '本是十寸，命作十億。】大呂之率九億四千三百八十七萬四千三百一十二' '本是十寸，命作十億。】大呂之率九億四千三百八十七萬四千三百一十三'
    check 亿尾改一 "$work/试本" 1 '大呂倍表折正943874312' '正刊943874313'
    chart_sample="$work/徽"
    src="$here/../影本旁证/七十页琴徽折算.txt"
    sed 's/一徽七因之卽/一徽六因之卽/' "$src" > "$chart_sample"
    check 只动算法 "$original" 1 '第13徽：折纸7/8，归法3/4' '定徽两法有差'
    sed 's/二徽五徽七徽九徽/二徽五徽九徽七徽/' "$src" > "$chart_sample"
    check 七徽异长 "$original" 2 '同一徽重见异长'
    sed 's/作為四折/作為九折/' "$src" > "$chart_sample"
    check 折数越界 "$original" 2 '多于六分'
)
check_hui_wuyin() (
    mode=--五音徽差
    check 五音对徽 "$original" 0 '商在外1 其余最近5/5 恰等1/5' '徵林鍾 九徽 2/3 近林 差-2259781/3000000000 弃余首异3[1110000000] 舍余首异4[1111000000]' '舍余首异1[1010000000] 1位舍余8对7 2位舍余75对75 3位舍余750对749'
    cmp "$work/回单" "$here/验例/五音徽差回单.txt"
    change '十徽居其四分之三，仲呂之正位也' '十徽居其八分之六，仲呂之正位也'
    check 原句等分 "$work/试本" 0 '最近5/5 恰等1/5'
    cmp "$work/回单" "$here/验例/五音徽差回单.txt"
    change '十徽居其四分之三，仲呂之正位也' '十徽居其四分之二，仲呂之正位也'
    check 只改分子 "$work/试本" 1 '10徽原句与折纸有差'
    change '角在十一徽，徵在九徽' '角在十徽，徵在九徽'
    check 换角徽 "$work/试本" 1 '角姑洗 十徽 3/4 近仲' '其余最近4/5'
    change '俗名正調者，古之黃鍾宮也，此調以太蔟為商' '俗名正調者，古之黃鍾宮也，此調以夾鍾為商'
    check 商入徽内 "$work/试本" 1 '商夾鍾 十三徽外 以7/8为外界 密率较长为1 得-1' '商在外0'
    change '角在十一徽，徵在九徽' '角在十四徽，徵在九徽'
    check 越出折图 "$work/试本" 2 '缺读'
)
check_hui_gongjiao() (
    mode=--宫角反按
    check 两案同入 "$original" 0 '折纸由4/5回1/2得5/8 边界3/5与2/3 严格入间1' '密率姑洗去4步793700525 返8步629960524 尺1000000000 严格入间1' '下差-2743849800 上差103472300 同母1000000000000000000 夹零1' '两倍连乘减一得39684192/5000000000'
    cmp "$work/回单" "$here/验例/宫角反按回单.txt"
    change '是故察其何弦散音而與何弦按十一徽' '是故察其何弦散音而與何弦按十徽'
    check 恰在右端 "$work/试本" 1 '折纸由3/4回1/2得4/6 边界3/5与2/3 严格入间0' '返8步629960524 尺1000000000 严格入间1'
    change '又察何弦散音而與何弦八九徽間' '又察何弦散音而與何弦九八徽間'
    check 倒置两界 "$work/试本" 1 '边界2/3与3/5 严格入间0' '尺1000000000 严格入间0'
    change '則知散者其弦為宮，按者其弦為角；如是' '則知散者其弦為角，按者其弦為宮；如是'
    check 回程误指 "$work/试本" 1 '反向散[角，按者其弦為宮]' '得5/8'
    change '俗名正調者，古之黃鍾宮也，此調以太蔟為商，姑洗為角' '俗名正調者，古之黃鍾宮也，此調以太蔟為商，仲呂為角'
    check 换角律 "$work/试本" 1 '密率仲呂去5步' '返7步667419927 尺1000000000 严格入间0'
    change '又察何弦散音而與何弦八九徽間' '又察何弦散音而與何弦八徽間'
    check 漏一界 "$work/试本" 2 '缺读'
)
check_guan_mask() (
    mode=--关雎遮均
    check 遮一均 "$original" 2 '十二均归一全同1214/1280 逐枚遮均 同15293 异33 疑34 无众0 最少同9' '62页5栏4格和 见疑 候姑 11同/明11/余11 疑' '62页6栏14格和 见疑 候姑 11同/明11/余11 疑'
    cmp "$work/回单" "$here/验例/关雎遮均回单.txt"
    change '正者中聲，右手中指鼓。【圓印朱書】' '正者中聲，右手中指鼓。【方印朱書】'
    check 指诀错形 "$work/试本" 2 '正印'
    glyphs="$here/../影本旁证/关雎逐印.txt"
    chart_sample="$work/瑟"
    sed '1s/圓姑/圓太/' "$glyphs" > "$chart_sample"
    check 遮后不自证 "$original" 2 '26页2栏1格正 见太 候姑 11同/明11/余11 异' '同15292 异34 疑34'
    sed '1s/圓姑/圓疑/' "$glyphs" > "$chart_sample"
    check 遮疑不降额 "$original" 2 '26页2栏1格正 见疑 候姑 11同/明11/余11 疑' '同15292 异33 疑35'
    sed '1s/圓姑/圓仲/;81s/圓仲/圓蕤/;161s/圓蕤/圓林/;241s/圓林/圓夷/;321s/圓夷/圓南/;401s/圓南/圓無/' "$glyphs" > "$chart_sample"
    check 六六相反 "$original" 2 '26页2栏1格正 见仲 候姑 6同/明11/余11 异' '66页8栏1格正 见無 候應 6同/明11/余11 异' '同15281 异45 疑34 无众0 最少同6'
    sed '1s/圓姑/圓疑/;81s/圓仲/圓疑/;161s/圓蕤/圓疑/;241s/圓林/圓疑/;321s/圓夷/圓疑/;401s/圓南/圓疑/' "$glyphs" > "$chart_sample"
    check 六明六疑 "$original" 2 '26页2栏1格正 见疑 候姑 6同/明6/余11 疑' '66页8栏1格正 见無 候疑 0同/明5/余11 无众' '同15281 异33 疑40 无众6'
    sed '1s/圓姑/方姑/' "$glyphs" > "$chart_sample"
    check 方圆易位 "$original" 1 '印形有差1栏'
    sed '81s/^32 11 /32 10 /' "$glyphs" > "$chart_sample"
    check 题栏错序 "$original" 2 '缺读'
    sed '960d' "$glyphs" > "$chart_sample"
    check 少末栏 "$original" 2 '缺读'
)
check_qin_yin() (
    mode=--琴声逐印
    check 逐格实对 "$original" 2 '逐格同律15287 异33 独琴疑6 独瑟疑34 俱疑0 散按异0 指疑而声可求1' '未同格旁证 候同琴66 候同瑟6 未决1' '69页6栏16格應 中十三得無 瑟黃 异 余均候黃11同' '84页7栏9格正 散弦疑得疑 瑟大 琴疑 余均候太11同'
    cmp "$work/回单" "$here/验例/琴声逐印回单.txt"
    chart_sample="$here/../影本旁证/关雎逐印.txt"
    qin="$here/../影本旁证/关雎琴格.txt"
    page_sample="$work/琴"
    sed '/^69 6 /s/中十三白$/中九三白/' "$qin" > "$page_sample"
    check 试末应九徽 "$original" 2 '同律15288 异32 独琴疑6'
    sed '/^84 7 /s/散弦疑點/散弦二點/' "$qin" > "$page_sample"
    check 试右字二弦 "$original" 2 '84页7栏9格正 散弦二得太 瑟大 异 余均候太11同' '同律15287 异34 独琴疑5' '未同格旁证 候同琴67 候同瑟6 未决0'
    sed '/^84 7 /s/散弦疑點/散弦一點/' "$qin" > "$page_sample"
    check 试右字一弦 "$original" 2 '84页7栏9格正 散弦一得黃 瑟大 异 余均候太11同' '未同格旁证 候同琴66 候同瑟6 未决1'
    sed '1s/散弦三點/散弦三白/' "$qin" > "$page_sample"
    check 点改声同 "$original" 2 '同律15287 异33'
    cmp "$work/回单" "$here/验例/琴声逐印回单.txt"
    sed '1s/散弦三點/大十七點/' "$qin" > "$page_sample"
    check 同律散按换 "$original" 2 '26页2栏1格正 大十七得姑 瑟姑 散按异' '散按异1'
    sed '1s/^26 2 /26 3 /' "$qin" > "$page_sample"
    check 琴栏串行 "$original" 2 '缺读'
    page_sample="$qin"
    extra_guan="$work/图"
    sed '2s/黃太姑蕤林南應$/黃太姑蕤林南黃/' "$here/../影本旁证/七音琴.txt" > "$extra_guan"
    check 七弦重律 "$original" 2 '图末重律'
)
check_qin_huan() (
    mode=--琴瑟还弦
    check 还弦后开图 "$original" 2 '实取15320 未用40 每弦最少0 单一律54 杂见18' '散能取72 按能取48 皆能且同48 两异0 合看对图同72 异0 无众12' '七声差集可推12 其中商12 另对图合12 不入实取' '夷均二弦 散太153/154 按还太50/50 并太203/204 见2律' '夷均由印还黃太夾仲林夷疑 余候無 图末黃太夾仲林夷無'
    cmp "$work/回单" "$here/验例/琴瑟还弦回单.txt"
    chart_sample="$here/../影本旁证/关雎逐印.txt"
    qin="$here/../影本旁证/关雎琴格.txt"
    page_sample="$qin"
    extra_guan="$work/图"
    tunings="$here/../影本旁证/七音琴.txt"
    sed '2s/黃太姑蕤林南應$/黃大姑蕤林南應/' "$tunings" > "$extra_guan"
    check 只改失弦图 "$original" 2 '黃均由印还黃疑姑蕤林南應 余候太 图末黃大姑蕤林南應' '合看对图同72 异0 无众12' '七声差集可推12 其中商12 另对图合11'
    sed '2s/黃太姑蕤林南應$/姑太黃蕤林南應/' "$tunings" > "$extra_guan"
    check 对调两弦 "$original" 2 '合看对图同70 异2 无众12' '七声差集可推12 其中商12 另对图合12'
    sed '/^【操缦/,$d' "$tunings" > "$extra_guan"
    printf '【操缦·\n' >> "$extra_guan"
    check 不借下半琴谱 "$original" 2 '合看对图同72'
    cmp "$work/回单" "$here/验例/琴瑟还弦回单.txt"
    extra_guan=
    page_sample="$work/琴"
    sed '1s/散弦三點/散弦二點/' "$qin" > "$page_sample"
    check 空弦孤证 "$original" 2 '黃均二弦 散姑1/1 按还疑0/0 并姑1/1 见1律' '合看对图同72 异1 无众11' '七声差集可推11 其中商11 另对图合11'
    sed '/^69 6 /s/中十三白$/中九三白/' "$qin" > "$page_sample"
    check 仅换末应 "$original" 2 '合看对图同72 异0 无众12'
    sed '1s/散弦三點/散弦疑點/' "$qin" > "$page_sample"
    check 弦号不可取 "$original" 2 '实取15319 未用41'
    sed '1s/散弦三點/散弦八點/' "$qin" > "$page_sample"
    check 多出第八弦 "$original" 2 '琴格十六式'
)
check_yin_gai() (
    mode=--逐印前后
    check 辨字逐项 "$original" 0 '辨字179 表字差0 全谱变122 表内变122 形变2 律变121 俱变1' '初合66 初差113 复合112 复疑34 前后候不同0 初差标记与遮均异0' '初差转合71 留异24 转疑18 初合转疑16 转异9'
    cmp "$work/回单" "$here/验例/逐印前后回单.txt"
    glyphs="$here/../影本旁证/关雎逐印.txt"
    early="$here/验例/关雎逐印初录.txt"
    samples="$here/验例/关雎逐印辨字.tsv"
    chart_sample="$work/新"
    sed '1s/圓姑/圓仲/' "$glyphs" > "$chart_sample"
    check 未登记变动 "$original" 1 '表字差0 全谱变123 表内变122'
    chart_sample="$glyphs"
    page_sample="$early"
    extra_guan="$work/辨"
    sed '2s/圓南/圓夾/' "$samples" > "$extra_guan"
    check 表内新字不合 "$original" 1 '表字差1 全谱变122 表内变122'
    sed '2s/圓夷/圓仲/' "$samples" > "$extra_guan"
    check 表内旧字不合 "$original" 1 '表字差1 全谱变122 表内变122'
    sed '3s/89/127/' "$samples" > "$extra_guan"
    check 混排重号 "$original" 2 '混排重号'
    awk 'BEGIN{FS=OFS="\t"} NR==3{$1=29;$2=3;$3=5} {print}' "$samples" > "$extra_guan"
    check 重用同格 "$original" 2 '辨字重格或倒序'
    awk 'BEGIN{FS=OFS="\t"} NR==2{$1=26;$2=1} {print}' "$samples" > "$extra_guan"
    check 误占题格 "$original" 2 '误入均题'
    sed '2s/初差/点画近界/' "$samples" > "$extra_guan"
    check 理由另核 "$original" 0 '前后候不同0 初差标记与遮均异1' '表字差0 全谱变122 表内变122'
)
check_shang_ge() (
    mode=--商声逐格
    check 原谱逐声 "$original" 2 '首末同角24/24 明见商弦0 明见商音琴0瑟0 同见商0 双方均可容商0' '琴疑6 其中可容商5 候内不含瑟明字1 瑟疑34' '84页7栏9格散弦疑 候黃太夾仲林夷無 容商1 瑟大可合0' '68页6栏10格疑疑三 候黃無 容商0 瑟黃可合1'
    cmp "$work/回单" "$here/验例/商声逐格回单.txt"
    change '故周一代之樂通不用商音，不止不用商調而已' '故周一代之樂通不用商調，不止不用商音而已'
    check 音调颠倒 "$work/试本" 2 '外五音调'
    chart_sample="$here/../影本旁证/关雎逐印.txt"
    qin="$here/../影本旁证/关雎琴格.txt"
    page_sample="$work/琴"
    sed '1s/大十七白/大十六白/' "$qin" > "$page_sample"
    check 他弦出商 "$original" 2 '26页2栏2格 本商太 琴太 瑟姑 余均候姑11同' '首末同角24/24 明见商弦0 明见商音琴1瑟0'
    sed '1s/大十七白/大十二白/' "$qin" > "$page_sample"
    check 商弦出他声 "$original" 2 '首末同角24/24 明见商弦1 明见商音琴0瑟0'
    glyphs=$chart_sample
    chart_sample="$work/瑟"
    sed '1s/圓姑/圓太/' "$glyphs" > "$chart_sample"
    sed '1s/散弦三點/散弦二點/' "$qin" > "$page_sample"
    check 商声齐见 "$original" 2 '首末同角23/24 明见商弦1 明见商音琴1瑟1 同见商1 双方均可容商1'
    sed '1s/散弦三點/散弦疑點/' "$qin" > "$page_sample"
    check 弦疑瑟见商 "$original" 2 '明见商弦0 明见商音琴0瑟1 同见商0 双方均可容商1'
    sed '1s/圓姑/圓疑/' "$glyphs" > "$chart_sample"
    check 两疑不排商 "$original" 2 '明见商音琴0瑟0 同见商0 双方均可容商1' '琴疑7 其中可容商6 候内不含瑟明字1 瑟疑35'
)
check_guan_trace() (
    mode=--关雎勘合
    check 四单逐签 "$original" 0 '旧录异33疑34 遮均列67 同签同见同候67 琴声与辨字同签同见同候67' '旧录待勘67 琴同候66 异候0 琴待辨1 琴声表另见6 初合转异9' '初合转异 82页6栏9格夷均寤 圓林至圓仲 推林 琴散弦五得林' '琴待辨 84页7栏9格夷均右 见大 推太 琴散弦疑'
    cmp "$work/回单" "$here/验例/关雎勘合回单.txt"
    old="$here/验例/逐印复读回单.txt"
    mask="$here/验例/关雎遮均回单.txt"
    sounds="$here/验例/琴声逐印回单.txt"
    chart_sample="$work/旧"
    sed '/^印差 33 7 7 /s/推圓大/推圓黃/' "$old" > "$chart_sample"
    check 异格同数改候 "$original" 1 '同签同见同候66' '琴同候65 异候1'
    sed '/^印差 33 7 7 /p' "$old" > "$chart_sample"
    check 旧表重签 "$original" 2 '原印重签'
    sed '/^印差 33 7 7 /s/大均窈/林均窈/' "$old" > "$chart_sample"
    check 均号错配 "$original" 2 '缺读'
    chart_sample=$old
    page_sample="$work/移"
    sed '/^86页11栏15格正 /s/见太/见姑/' "$mask" > "$page_sample"
    check 遮录换字 "$original" 1 '遮均列67 同签同见同候66'
    sed '/^86页11栏15格正 /p' "$mask" > "$page_sample"
    check 遮录重签 "$original" 2 '回单重签'
    page_sample=$mask
    extra_guan="$work/琴"
    sed '/^84页7栏9格正 /s/疑得疑/二得太/' "$sounds" > "$extra_guan"
    check 琴疑试明 "$original" 1 '琴同候67 异候0 琴待辨0'
    sed '/^69页6栏16格應 /d' "$sounds" > "$extra_guan"
    check 漏去另见 "$original" 1 '琴声表另见5'
    sed '/^69页6栏16格應 /s/^69页6栏16格/68页6栏10格/' "$sounds" > "$extra_guan"
    check 另见重格 "$original" 2 '琴声重格'
)

check_hui_shizhong() (
    mode=--两徽始终
    check 两卷相生 "$original" 0 '第11生 無射至仲呂 乘4除3 得131072/19683寸' '九徽林鍾 18/3寸 对首生1 十徽仲呂 27/4寸 对末步逆推1' '十徽减十一生仲吕 7153/78732寸 再乘4/3 得7153/59049寸 对九寸减十二生黄钟7153/59049寸 同1'
    cmp "$work/回单" "$here/验例/两徽始终回单.txt"
    change '五萬九千○四十九分寸之七千一百五十三。以上諸律出於' '五萬九千○四十九分寸之七千一百五十二。以上諸律出於'
    check 只变短数 "$work/试本" 1 '刊短7152/59049合0' '得7153/59049寸 对九寸减十二生黄钟7153/59049寸 同1'
    change '五萬九千○四十九分寸之七千一百五十三。以上諸律出於' '五萬九千四十九分寸之七千一百五十三。以上諸律出於'
    check 刊短缺圈 "$work/试本" 2 '缺读'
    change '仲呂長六寸一萬九千六百八十三分寸之一萬二千九百七十四' '仲呂長六寸一萬九千六百八十三分寸之一萬二千九百七十三'
    check 仲吕少一 "$work/试本" 1 '题长仲吕131071/19683合0 再生黄钟524288/59049合1 刊短7153/59049合1' '对九寸减十二生黄钟7153/59049寸 同0'
    change '上生者四因得五十二萬四千二百八十八寸為實' '上生者二因得五十二萬四千二百八十八寸為實'
    check 末因换二 "$work/试本" 1 '第12生 卷四仲呂上生黃鍾 乘2除3 卷六仲呂生黃鍾'
    change '無射生仲呂，仲呂生黃鍾，陽律配陰呂' '無射生仲呂，仲呂生大呂，陽律配陰呂'
    check 卷六错末律 "$work/试本" 1 '第12生 卷四仲呂上生黃鍾 乘4除3 卷六仲呂生大呂'
    change '九徽居其三分之二，林鍾之正位也' '九徽居其三分之二，南呂之正位也'
    check 九徽错名 "$work/试本" 1 '九徽南呂 18/3寸 对首生0'
    change '十徽居其四分之三，仲呂之正位也' '十徽居其四分之二，仲呂之正位也'
    check 十徽错长 "$work/试本" 1 '10徽原句与折纸有差'
    change '十徽居其四分之三，仲呂之正位也' '十徽居其八分之六，仲呂之正位也'
    check 十徽同长 "$work/试本" 0 '对末步逆推1'
    cmp "$work/回单" "$here/验例/两徽始终回单.txt"
)

check_hui_jie() (
    mode=--五节律距
    check 原句五节 "$original" 0 '第1节 10降9 频比9/8 下2上3 近2' '第2节 9降8 频比10/9 下1上2 近2' '第3节 8降7 频比6/5 下3上4 近3' '第4节 7降6 频比5/4 下3上4 近4' '第5节 6降5 频比6/5 下3上4 近3' '书题5节 接序5/5 逐节最近合14 连乘9/4 首末频比9/4 下14上15 近14'
    cmp "$work/回单" "$here/验例/五节律距回单.txt"
    change '自九降八為第二節，自八降七為第三節' '自八降七為第二節，自九降八為第三節'
    check 积同序错 "$work/试本" 1 '接序2/5 逐节最近合14 连乘9/4'
    change '自十降九為第一節' '自十降八為第一節'
    check 跳过一徽 "$work/试本" 1 '第1节 10降8 频比5/4' '连乘5/2 首末频比9/4'
    change '自十降九為第一節' '自九降十為第一節'
    check 反降 "$work/试本" 1 '原句所走方向并非律从浊渐清'
    change '自十降九為第一節' '自十降十為第一節'
    check 同徽原地 "$work/试本" 1 '第1节 10降10 频比1/1 下0上0 近0'
    change '琴從第十徽降至第五徽謂之五節' '琴從第十徽降至第五徽謂之六節'
    check 题数变 "$work/试本" 1 '书题6节 接序5/5'
    change '自十降九為第一節' '自十四降九為第一節'
    check 越徽号 "$work/试本" 2 '缺读'
)
check_cuo_fen() (
    mode=--齐撮计分
    check 全谱实计 "$original" 0 '书言3/10 章细节8 逐题合18/18 长撮0 短撮54 其中同点54 明点288 另疑2' '撮格占短栏 3/13 化10分 商2余4/13' '撮格占明点 3/8' '两弦计次占全弦次 6/16' '撮对其余单格 3/10'
    cmp "$work/回单" "$here/验例/齐撮计分回单.txt"
    change '琴曲之中以十分言之，齊撮居其三' '琴曲之中以十三分言之，齊撮居其三'
    check 试换分母 "$work/试本" 0 '撮格占短栏 3/13 化13分 商3余0/13 交乘39对39 同1' '撮对其余单格 3/10 化13分 商3余9/10 交乘39对30 同0'
    change '一章之間，細節有八，象八卦也' '一章之間，細節有七，象八卦也'
    check 细节少一 "$work/试本" 1 '章细节7 逐题合0/18'
    chart_sample="$work/逐字"
    glyphs="$here/../影本旁证/十八首逐字影录.txt"
    dots="$here/../影本旁证/十八首旁点影录.txt"
    sed '34s/日三一/艹凵三/' "$glyphs" > "$chart_sample"
    check 少撮 "$original" 1 '逐题合17/18 长撮0 短撮53 其中同点53'
    sed '33s/艹凵三/日三一/' "$glyphs" > "$chart_sample"
    check 长有撮 "$original" 1 '逐题合17/18 长撮1 短撮54'
    sed '32s/六/七/' "$glyphs" > "$chart_sample"
    check 错页 "$original" 2 '影页错序'
    chart_sample=$glyphs
    page_sample="$work/点"
    sed '1s/點疑點空點點/點疑點點空點/' "$dots" > "$page_sample"
    check 点总同位异 "$original" 1 '其中同点53 明点288 另疑2'
    sed '1s/按一/按二/' "$dots" > "$page_sample"
    check 异题旁点 "$original" 2 '缺读'
    sed '1s/點疑/點點/' "$dots" > "$page_sample"
    check 旁点加一 "$original" 1 '其中同点54 明点289 另疑1'
)
check_cuo_he() (
    mode=--长短合撮
    check 清浊两段 "$original" 0 '5+6→5日三一 9+10→8日三一 15+16→13日三一' '题2 长1至1推疑凵四 短1见艹凵四 疑' '题9 长11至11推艹勹四 短9见艹勹疑 疑' '清浊长短词合4/4 同位单格合178/180 合撮弦序合54/54 待辨2 实差0'
    cmp "$work/回单" "$here/验例/长短合撮回单.txt"
    change '滄浪之水清兮，之水清兮，可以濯我纓兮！' '滄浪之水兮清，之水清兮，可以濯我纓兮！'
    check 同字异位 "$work/试本" 1 '合撮候选 4 8 13' '清浊两段省兮位置不一'
    change '滄浪之水清兮，之水清兮，可以濯我纓兮！' '滄浪之水清兮，之水清兮，可以濯我纓！'
    check 缺一兮 "$work/试本" 2 '歌长'
    glyphs="$here/../影本旁证/十八首逐字影录.txt"
    chart_sample="$work/逐字"
    sed '34s/日三一/日一三/' "$glyphs" > "$chart_sample"
    check 弦序互换 "$original" 1 '题1 长5至6推日三一 短5见日一三 差' '合撮弦序合53/54 待辨2 实差1'
    sed '33s/艹凵三 中十勹一/艹凵三 中十勹二/2' "$glyphs" > "$chart_sample"
    check 长改后弦 "$original" 1 '题1 长5至6推日三二 短5见日三一 差'
    sed '35s/疑凵四/疑凵五/' "$glyphs" > "$chart_sample"
    check 疑下有差 "$original" 1 '推疑凵五 短1见艹凵四 差' '待辨1 实差1'
    sed '35s/疑凵四/艹凵四/;52s/艹勹疑/艹勹四/' "$glyphs" > "$chart_sample"
    check 试明两疑 "$original" 0 '同位单格合180/180 合撮弦序合54/54 待辨0 实差0'
    sed '9s/散三/散四/' "$glyphs" > "$chart_sample"
    check 同字异签 "$original" 1 '合撮弦序合51/54 待辨2 实差3'
    sed '34s/$/ 日三一/' "$glyphs" > "$chart_sample"
    check 添格 "$original" 2 '短有余字'
    sed '7s/撮/散/g' "$glyphs" > "$chart_sample"
    check 不借短栏标记 "$original" 0 '合撮弦序合54/54 待辨2 实差0'
    cmp "$work/回单" "$here/验例/长短合撮回单.txt"
)

check_huainan_yin() (
    mode=--淮南四引
    src="$here/验例/淮南四引.txt"
    check 四引九注 "$original" 1 '底稿應鍾 晋注41见42 宋注43见43' '夹注具名引数 底稿8/9 影录9/9' \
        '晋引对卷十11/12 试11生' '宋引对卷十9/11 试10生' '蔡引对卷十10/12 试11生' '淮引对卷十11/12 试11生' \
        '旁本月与所生36/36 明见数对卷十41/47'
    cmp "$work/回单" "$here/验例/淮南四引回单.txt"
    change_row 1090 '晉書》作一，誤' '晉書》作二，誤'
    cp "$work/试本" "$work/同引"
    check 改一字合九引 "$work/同引" 0 '夹注具名引数 底稿9/9 影录9/9' '明见数对卷十41/47'
    cmp "$work/回单" "$here/验例/淮南四引试注回单.txt"
    chart_sample="$work/旁"
    sed 's/蕤賓之數五十六主/蕤賓之數五十七主/' "$src" > "$chart_sample"
    check 蔡改七反失据 "$work/同引" 1 '蔡注56见57' '夹注具名引数 底稿8/9 影录8/9' '明见数对卷十42/47'
    sed 's/应钟之数四十二/应钟之数四十三/' "$src" > "$chart_sample"
    check 律数与具名分判 "$work/同引" 0 '淮引对卷十12/12 试11生 须大于86000/115据蕤賓 不过76000/101据夷則 容共法1' '明见数对卷十42/47'
    sed 's/主六月上生太蔟/主六月下生太蔟/' "$src" > "$chart_sample"
    check 宋引生向颠倒 "$work/同引" 1 '宋引月与所生11/12' '旁本月与所生35/36'
    sed 's/故黃鐘位子主/故黃鐘位子其數八十一主/' "$src" > "$chart_sample"
    check 宋引添首数 "$original" 2 '宋引首栏另有其数'
)
check_huangzhong_dashu() (
    mode=--黄钟大数
    src="$here/验例/淮南四引.txt"
    check 四处大数 "$original" 1 '三之11次得大数177147 三之9次得寸法19683' '淮引反除遇余 176147除3商58715余2' \
        '淮引载176147 差-1000 反除整0次止于176147 折8寸余18683/19683' '四处正反及折寸合3/4'
    cmp "$work/回单" "$here/验例/黄钟大数回单.txt"
    chart_sample="$work/旁"
    sed 's/十七万六千/十七万七千/' "$src" > "$chart_sample"
    check 淮引千位试七 "$original" 0 '淮引载177147 差0 反除整11次止于1 折9寸余0/19683' '四处正反及折寸合4/4'
    cmp "$work/回单" "$here/验例/黄钟大数试数回单.txt"
    change_row 1260 '一萬九千六百八十三除之' '一萬九千六百八十二除之'
    check 寸法改一 "$work/试本" 1 '内四寸法19682' '寸法同0'
    sed 's/故置一而十一，/故置一而十，/' "$src" > "$chart_sample"
    check 淮引少乘一遍 "$original" 1 '淮引三之10次自推59049' '两载大数次数同0'
    sed 's/十七萬七千/十七萬六千/' "$src" > "$chart_sample"
    check 两处同少千仍有差 "$original" 1 '宋引载176147 差-1000' '四处正反及折寸合2/4'
    sed 's/十七万六千/十七万□千/' "$src" > "$chart_sample"
    check 淮引残千 "$original" 2 '辰分数词缺读'
)

check_huainan_fa() (
    mode=--淮南反法单验
    check 淮南反法底稿 "$original" 0 '十一生下据蕤賓 86000/115开 上据夷則 76000/101闭 正率有交1' \
        '假接上生黄钟 所需上限120000/161 不高于十一生开下界1' '候法749 连取11/11 刊商11/11 整除0 恰半0 假接80余80取80' \
        '合刊商3种 另限步步有余2种 卷四核题12/12 明载法749 在合列1'
    cmp "$work/回单" "$here/验例/淮南反法回单.txt"
    sed '/^候法/,$d' "$work/回单" > "$work/反首"
    # 只留下两句的乘词、卷十十二数与主月生向，连除数字形也拿掉。
    perl -0777 -ne '/其二出《淮南子》書.*?(下生者以.*?乘之).*?(上生者以.*?乘之).*?舊法以為極不生者.*?(故黃鍾位子，其數.*?極不生。」)/s or die;print "其二出《淮南子》書$1$2舊法以為極不生者\n$3\n"' "$original" > "$work/遮本"
    mode=--淮南遮法
    check 仅两乘及卷十 "$work/遮本" 0 '遮法所得 整数748至752 下乘500 上乘1000'
    cmp "$work/回单" "$here/验例/淮南遮法回单.txt"
    sed '$d' "$work/回单" | cmp - "$work/反首"
    sed 's/上生者以一千/上生者以二千/;s/下生者以五百/下生者以一千/' "$work/遮本" > "$work/倍乘"
    check 两乘同倍 "$work/倍乘" 0 '遮法所得 整数1496至1504 下乘1000 上乘2000'
    sed 's/應鍾之數四十三/應鍾之數四十二/' "$work/遮本" > "$work/改数"
    check 取应钟为四十二 "$work/改数" 1 '正率有交0' '十一生无共同整数法'
    change_row 2300 '主十一月，下生林鍾' '主十一月，上生林鍾'
    check 首向颠倒 "$work/试本" 2 '卷十月序或生向失配'
    mode=--淮南反法单验
    change_row 1184 '七百四十九' '七百四十八'
    check 单句换法 "$work/试本" 1 '應鍾卷四置乘积法、收弃或题数有差' '卷四核题11/12'
    change_row 1184 '四十二分，餘數' '四十一分，餘數'
    check 刊商退一 "$work/试本" 1 '合刊商0种' '在合列0'
    sed '1176,1196s/七百四十九/七百四十八/g' "$original" > "$work/同换"
    check 十一句齐换邻法仍容 "$work/同换" 0 '卷四核题12/12 明载法748 在合列1'
)

check_huainan_shou() (
    mode=--淮南首末
    check 首末底稿 "$original" 0 '左界蕤賓先半得63 右外夷則先半得58' '應鍾43 蕤賓57 大呂76 夷則51 夾鍾68'
    cmp "$work/回单" "$here/验例/淮南首末回单.txt"
    # 保留首末、乘法次序。删除所有中间律名、题数、除数、商、收弃及前表。
    perl -0777 -ne '(/其二出《淮南子》書(.*?)舊法以為極不生者/s) or die; $s=$1; ($a)=$s=~/(黃鍾位子，其數.*?，主)/; ($b)=$s=~/(仲呂之數.*?，主四月，極不生。)/; @p=$s=~/((?:下生|上生)者以.*?乘之)/g; die unless $a && $b && @p==11; print "其二出《淮南子》書\n$a\n",join("\n",@p),"\n$b\n舊法以為極不生者\n"' "$original" > "$work/首末"
    check 十律尽遮 "$work/首末" 0 '两端内侧复走同列'
    cmp "$work/回单" "$here/验例/淮南首末回单.txt"
    original="$work/首末"
    change '仲呂之數六十' '仲呂之數六十三'
    check 左邻另成一列 "$work/试本" 0 '第2段 法(108000/145,86000/115] 末数63' '蕤賓58 大呂78'
    change '仲呂之數六十' '仲呂之數五十八'
    check 右邻有分数法无整数法 "$work/试本" 0 '第2段 法(76000/101,64000/85] 末数58' '夷則50 夾鍾66'
    change '仲呂之數六十' '仲呂之數五十九'
    check 末数五十九不可达 "$work/试本" 1 '右界跳过所求末数'
    change '仲呂之數六十' '仲呂之數六十一'
    check 末数六十一不可达 "$work/试本" 1 '左界跳过所求末数'
    sed '3s/下生者以五百/上生者以五百/' "$original" > "$work/反向"
    check 首末错向 "$work/反向" 2 '应见下生'
)

check_huainan_zhu() (
    mode=--淮南异读
    check 九注两载 "$original" 1 '底稿應鍾 大字43 注选43 另读41' '影录應鍾 大字43 注选43 另读42' \
        '底稿相容1/16 首合组0' '影录相容1/16 首合组0' '大字与选读合 夹注去标点逐字同7/9'
    cmp "$work/回单" "$here/验例/淮南异读回单.txt"
    change_row 1090 '晉書》作一，誤' '晉書》作二，誤'
    check 只换应钟引字 "$work/试本" 1 '大字与选读合 夹注去标点逐字同8/9'
    sed '1092s/晉書》「一」字/晉書》有「一」字/' "$work/试本" > "$work/试读"
    check 两处同影试读 "$work/试读" 0 '大字与选读合 夹注去标点逐字同9/9'
    cmp "$work/回单" "$here/验例/淮南异读试读回单.txt"
    change_row 1090 '應鍾之數四十三' '應鍾之數四十二'
    check 改大字为未收之商 "$work/试本" 1 '底稿應鍾书42 反求43' '底稿大字对首末盲推11/12' '底稿相容0/16'
    sed 's/晉書作二誤宋書作三是/晉書作三誤宋書作三是/' "$here/验例/淮南第86页上层.txt" > "$work/重读"
    chart_sample="$work/重读"
    check 影录异读重字 "$original" 2 '夹注两读不分'
)

check_huainan_yu() (
    mode=--淮南传余
    check 三法两路 "$original" 0 '三分 对淮南步取11/11 传余就近10/11 两路首异夾鍾' \
        '淮南 对淮南步取11/11 传余就近8/11 两路首异大呂' \
        '新法 对淮南步取11/11 传余就近10/11 两路首异仲呂' \
        '新法 正返所需法落在[749153538,749153539)内1' '新法 传余末数乘十亿 商81000000568 余' \
        '淮南核题12/12 刊商及取数11/11 三分精比-1 新法法数夹界1'
    cmp "$work/回单" "$here/验例/淮南传余回单.txt"
    change_row 114 '一十五萬三千五百三十八除之' '一十五萬三千五百三十九除之'
    check 新法增一反向 "$work/试本" 1 '两路首异仲呂 第十二步步取80 传余就近81 精比起数-1' '新法法数夹界0'
    change_row 114 '一十五萬三千五百三十八除之' '一十五萬三千五百三十七除之'
    check 新法减一仍长而失夹 "$work/试本" 1 '两路首异仲呂 第十二步步取80 传余就近81 精比起数1' '新法法数夹界0'
    sed '1176,1196s/七百四十九/七百四十八/g' "$original" > "$work/同换"
    check 换法仍合刊商而失夹 "$work/同换" 0 '淮南 正返所需法落在[748,749)内0' '刊商及取数11/11'
    change_row 1154 '別法以五十乘之' '別法以五十一乘之'
    check 别法失配 "$work/试本" 1 '旧别法与二因三归或四因三归不合'
    change_row 1184 '四十二分，餘數' '四十一分，餘數'
    check 只改应钟刊商 "$work/试本" 1 '刊商及取数10/11'
    change_row 114 '仲呂生黃鍾' '仲呂生林鍾'
    check 新法改末向 "$work/试本" 2 '仲呂生黃鍾'
    change_row 1198 '言不復上生黃鍾也' '言復上生黃鍾也'
    check 极不生改文 "$work/试本" 2 '言不復上生黃鍾也'
)

check_lichenghuan() (
    mode=--立成还幂单验
    check 立成还幂底稿 "$original" 0 '遮幂唯一 同律28/36 隔律34/36 两积36/36 隔律648对 两积342对' \
        '正律應鍾 同律5202455128044032至5202455128044033 隔律5202455128044032至5202455128044033 据积14/16 两积5202455128044032至5202455128044032 据积3/7' \
        '揭面幂 刊格相容36/36'
    cmp "$work/回单" "$here/验例/立成还幂回单.txt"
    sed '/^揭面幂 /d' "$work/回单" > "$work/遮"
    # 去掉所有律率、面幂、周径，只交出通长和实积两栏。保留外周栏名作为通长的终界。
    perl -0777 -ne 's/[\r\n]//g; /(新法倍、正、半律，通長、周、徑、冪、積，算率立成。倍律通長：.*?倍律外周：).*?(倍律實積：.*?立成圖者，校正算術所用)/ or die;print "## 律吕精义·内篇卷三\n$1$2\n## 律吕精义·内篇卷四\n"' "$original" > "$work/两栏"
    mode=--立成盲算
    check 立成只给两栏 "$work/两栏" 0 '两积36/36'
    cmp "$work/回单" "$work/遮"
    cmp "$work/回单" "$here/验例/立成盲算回单.txt"
    mode=--立成还幂单验
    change_row 982 '四○三二半律' '四○三三半律'
    check 正应钟改成隔律仍许的邻格 "$work/试本" 1 '正律應鍾刊幂5202455128044033 在反求5202455128044032至5202455128044032之外' '揭面幂 刊格相容35/36'
    sed -n '1,37p' "$work/回单" > "$work/揭前"
    sed -n '1,37p' "$work/遮" | cmp - "$work/揭前"
    change_row 894 '六九九太蔟' '七○九太蔟'
    check 倍大吕通长加十 "$work/试本" 1 '倍律大呂' '隔律商界无交'
    change_row 906 '）黃鍾○五' '）黃鍾五'
    check 半黄钟通长去首圈 "$work/试本" 2 '半律黃鍾通长未读足十八位'
    change_row 970 '（分）黃鍾○一九' '（分）黃鍾一九'
    check 揭表去幂首圈 "$work/试本" 2 '两积36/36' '倍律黃鍾面幂未读足十八位'
)

check_erchihuan() (
    mode=--二尺还幂
    check 二尺还幂底稿 "$original" 0 '实积独栏 首长20寸 首对唯一34/36 全对唯一36/36 共342对' \
        '正律應鍾 首对5202455128044032至5202455128044033 两积5202455128044032至5202455128044032 据积3/7' \
        '半律夾鍾 首对4129191371537225至4129191371537226 两积4129191371537225至4129191371537225 据积1/11' \
        '揭面幂 刊格相容36/36'
    cmp "$work/回单" "$here/验例/二尺还幂回单.txt"
    sed '/^揭面幂 /d' "$work/回单" > "$work/遮"
    # 仅卷二的黄钟通长一句与卷三的实积栏，未留面幂、长表或本表以外的率。
    perl -0777 -ne 's/[\r\n]//g; /(黃鍾倍律通長二尺，容黍).*?(倍律實積：.*?立成圖者，校正算術所用)/ or die;print "## 律吕精义·内篇卷二\n$1\n## 律吕精义·内篇卷三\n$2\n## 律吕精义·内篇卷四\n"' "$original" > "$work/一栏"
    mode=--二尺盲算
    check 只给二尺和实积 "$work/一栏" 0 '全对唯一36/36'
    cmp "$work/回单" "$work/遮"
    cmp "$work/回单" "$here/验例/二尺盲算回单.txt"
    # 两路只比同一律的最终首末，不要求各自的收紧过程相同。
    for t in 立成 二尺;do
        awk '/ 两积[0-9]+至/ {for(i=2;i<=NF;i++) if($i~/^两积[0-9]+至/) print $1,$i}' "$here/验例/${t}盲算回单.txt" > "$work/$t"
        test "$(wc -l < "$work/$t")" -eq 36
    done
    cmp "$work/立成" "$work/二尺"
    change_row 990 '三○六九大呂' '三○七九大呂'
    check 首积末码加十 "$work/试本" 1 '倍律太蔟两积无交 下据0 上据1'
    change_row 1004 '（百十分）黃鍾○二' '（百十分）黃鍾二'
    check 半黄钟实积缺圈 "$work/试本" 2 '半律黃鍾实积未读足十八位'
    change_row 370 '黃鍾倍律通長二尺' '黃鍾倍律通長二尺一分'
    check 首长缺寸占位 "$work/试本" 2 '二尺一分' '缺读'
    if grep -F '本法只接整寸首长' "$work/回单" >/dev/null; then exit 1; fi
    change_row 370 '黃鍾倍律通長二尺' '黃鍾倍律通長二尺○一分'
    check 首长不整寸 "$work/试本" 2 '本法只接整寸首长'
    # 人造常数列。方根上限恰在四十，除二十得二，下格只可为一。
    perl -0777 -pe '$n=s/(?:○|一|二|三|四|五|六|七|八|九){18}/○○○○○○○○○○○○○○○○三九/g; die unless $n==36' "$work/一栏" > "$work/三九"
    check 三十九上端不收 "$work/三九" 0 '两积1至1 据积0/0 平方[1521,1600) 整根除寸余19/19' '全对唯一36/36'
    mode=--二尺还幂
    change_row 370 '黃鍾倍律通長二尺' '黃鍾倍律通長一尺'
    check 首长改一尺 "$work/试本" 1 '首长10寸 首对唯一32/36 全对唯一35/36' '揭面幂 刊格相容0/36'
)

check_jilinge() (
    mode=--实积邻格
    check 实积邻格底稿 "$original" 0 '表内下据倍律黃鍾 上据倍律大呂' '倍律黃鍾 刊392837100659193069 末位减一本位加一 表内110 径长010' \
        '原格表内36/36 径长36/36 单改邻格表内可容1/72 径长可容0/72'
    cmp "$work/回单" "$here/验例/实积邻格回单.txt"
    change_row 990 '三○六九大呂' '三○六八大呂'
    check 首积退一表内仍容 "$work/试本" 1 '倍律黃鍾 刊392837100659193068 末位减一本位加一 表内011 径长001' \
        '原格表内36/36 径长35/36 单改邻格表内可容2/72 径长可容1/72'
    change_row 990 '三○六九大呂' '三○七○大呂'
    check 首积进一双方皆拒 "$work/试本" 1 '倍律黃鍾 刊392837100659193070 末位减一本位加一 表内100 径长100' \
        '原格表内0/36 径长35/36 单改邻格表内可容1/72 径长可容1/72'
)

check_michuan() (
    mode=--幂传位单验
    check 幂传位底稿 "$original" 2 '逐句相容 31/35，相离 3，待核 1' '重取置点 原率合22/35缺1 应钟长率合21/35' \
        '逐句刊率 十四位起1/36 缺15 首差倍律大呂' '同一应钟长率 八位起34/36 十四位起36/36' \
        '反求首幂 下据倍律太蔟 上据半律仲呂 十四位确点1964185503210420至1964185503371429 整格全含1964185503210420至1964185503371428'
    cmp "$work/回单" "$here/验例/幂传位回单.txt"
    change_row 788 '十憶' '十億'
    cp "$work/试本" "$work/幂影"
    original="$work/幂影"
    check 幂传位依影 "$original" 1 '逐句相容 32/35，相离 3，待核 0' '重取置点 原率合23/35缺0 应钟长率合21/35' \
        '逐句刊率 十四位起1/36 缺0' '书载全数1964185503295965 连同末格余宽皆合是' '分判 本句刊率有差 应钟长率定起合'
    cmp "$work/回单" "$here/验例/幂传位影读回单.txt"
    change_row 820 '二九五九六五為實' '二一○四一九為實'
    check 下端退一 "$work/试本" 1 '连推 倍律太蔟 得1749890347 短点欠 全点欠' '应钟长率定起有差'
    change_row 820 '二九五九六五為實' '二一○四二○為實'
    check 下端首格 "$work/试本" 1 '书载全数1964185503210420 连同末格余宽皆合是'
    change_row 820 '二九五九六五為實' '三七一四二八為實'
    check 上端整格 "$work/试本" 1 '书载全数1964185503371428 连同末格余宽皆合是'
    change_row 820 '二九五九六五為實' '三七一四二九為實'
    check 上端点合格不合 "$work/试本" 1 '十四位起36/36' '书载全数1964185503371429 连同末格余宽皆合否'
    change_row 820 '二九五九六五為實' '三七一四三○為實'
    check 上端再进一 "$work/试本" 1 '连推 半律仲呂 得367869129 短点合 全点过' '应钟长率定起有差'
    change_row 74 '四五六一八二五' '四五六一八二'
    check 缺应钟末字 "$work/试本" 2 '应钟长率须有整一位及小数二十四位'
)
check_mize() (
    mode=--幂择位
    check 幂择位底稿 "$original" 0 '每盘68719476736路 56盘有路19 全路合15 见证复走19 两端全通5/28' \
        '幂9 率12位码1059463094359 首失倍律太蔟 断无 合路4044816384' \
        '幂10 率11位码105946309435 首失倍律仲呂 断正律大呂 合路0' \
        '幂10 率11位码105946309436 首失无 断无 合路68719476736' '幂10 率12位 两端全路皆合'
    cmp "$work/回单" "$here/验例/幂择位回单.txt"
    change_row 74 '九四三五九二九' '九四二五九二九'
    check 应钟率第十位减一 "$work/试本" 1 '56盘有路0 全路合0 见证复走0 两端全通0/28'
    change_row 820 '二九五九六五為實' '二九五九六為實'
    check 首幂末位缺字 "$work/试本" 2 '首幂全数须有十四位小数'
    change_row 804 '一絲二十九忽，為仲呂' '一絲三十忽○，為仲呂'
    check 半仲吕只改前得 "$work/试本" 1 '前得后置不齐，不合并作一列'
    cp "$work/试本" "$work/仲吕"
    original="$work/仲吕"
    change_row 806 '一絲二十九忽為實' '一絲三十忽○為實'
    check 半仲吕得置同加一 "$work/试本" 1 '幂10 率12位码1059463094359 首失半律仲呂 断半律仲呂 合路0' \
        '幂9 率12位码1059463094359 首失倍律太蔟 断无 合路38404096' '56盘有路4 全路合0 见证复走4 两端全通0/28'
)
check_zhongshi() (
    mode=--中实还原
    check 中实还原底稿 "$original" 1 '幂求周 正除38580246913+94/162 刊38580246913 正逆同据1' \
        '幂求径 中实同解[38580246901+95363009/亿,38580246902+0/亿)格' \
        '幂求周 分后4位 刊点弃624999999 舍625000000 余7962/10000 同解还整弃无舍全' \
        '幂求径 分后5位 刊点弃6249999997 舍6249999998 余962/1000 同解还整弃无舍无' '恰还分判 幂求周有差 幂求径有差'
    cmp "$work/回单" "$here/验例/中实还原回单.txt"
    change_row 742 '六十九絲○一忽' '六十九絲一忽'
    check 去一占位圈 "$work/试本" 2 '面积组位缺读'
    change_row 738 '六十九絲○一忽' '六十九絲○○忽'
    check 中实退至自乘界外 "$work/试本" 1 '幂求周 自乘与所刊中实无交' '恰还分判 幂求周有差 幂求径有差'
    change_row 742 '以一百六十二乘之' '以一百六十一乘之'
    check 单改还径乘数 "$work/试本" 1 '幂求径 正除38580246913+94/162 刊38580246913 正逆同据0' '幂求径 刊点乘161'
    change_row 738 '六十九絲○一忽' '六十九絲一十三忽'
    check 周术试接正求中实 "$work/试本" 1 '幂求周 中实同解[38580246913+0/亿,38580246914+0/亿)格' '恰还分判 幂求周合 幂求径有差'
    cp "$work/试本" "$work/正周"
    original="$work/正周"
    change_row 742 '六十九絲○一忽' '六十九絲一十三忽'
    check 双术试接正求中实 "$work/试本" 0 '恰还分判 幂求周合 幂求径合' '同解还整弃部分舍部分'
)
check_mifan() (
    mode=--幂反求
    check 八位反求底稿 "$original" 1 '首断第5步 下据倍律姑洗至仲呂 上据倍律大呂至太蔟' \
        '下须大于1558975067/1471476520 据倍律姑洗至仲呂 上须不大于735738258/694444443 据半律仲呂至蕤賓' \
        '交乘 左1082621572053702681 右1082621571512702160 下比上1 接数同值34/34'
    cmp "$work/回单" "$here/验例/幂反求回单.txt"
    # 只保留卷三及表中律名、置数、得数。遮掉全部乘除句后回单应逐字不动。
    perl -ne 'if ($. >= 750 && $. <= 816) { $n += s/為實，.*?，得/為實，略，得/g; print } END { die unless $n==35 }' "$original" > "$work/数列"
    {
        echo '## 律吕精义·内篇卷三'
        echo '大呂倍律以下三十五律，周、徑、麵冪相求法皆仿此。'
        cat "$work/数列"
        echo '次求三十六律實積真數，'
        echo '## 律吕精义·内篇卷四'
    } > "$work/遮率"
    check 幂表只给三十五对 "$work/遮率" 1 '八位逐次取舍无共同正除率'
    cmp "$work/回单" "$here/验例/幂反求回单.txt"
    change_row 750 '為大呂。' '為太蔟。'
    check 首句律名错位 "$work/试本" 2 '幂表所得律名未按序'
    # 自制小数列，每格二忽。再将首置改成一忽，许可界只在开端相接。
    perl -pe '$n += s/麵冪.*?為實，略，得.*?，為/麵冪○分○○厘○○毫○○絲○二忽為實，略，得○分○○厘○○毫○○絲○二忽，為/g; END { die unless $n==35 }' "$work/遮率" > "$work/同格"
    check 三十五对同为二忽 "$work/同格" 0 '下须大于2/3' '上须不大于4/3' '下比上-1 接数同值34/34'
    original="$work/同格"
    change '置黃鍾倍律麵冪○分○○厘○○毫○○絲○二忽' '置黃鍾倍律麵冪○分○○厘○○毫○○絲○一忽'
    check 三分之二开端相触 "$work/试本" 1 '首断第2步' '下须大于2/3' '上须不大于2/3' '下比上0 接数同值34/34'
)

check_wubiao() (
    mode=--五表单验
    check 五表底稿 "$original" 2 '开方得179/180置178/180缺2 刊率得147/180置146/180缺16' \
        '定起 內周 正律蕤賓 得93432930+宽10 置92432930+宽10 开方合/过' \
        '定起 內周 半律仲呂 得68002970+宽10 置68002970+宽10 开方合/合 刊率缺/缺'
    cmp "$work/回单" "$here/验例/五表回单.txt"
    five_shadow
    check 五处依影 "$original" 0 '逐句全合5/5 开方得180/180置180/180缺0 刊率得155/180置155/180缺0' \
        '外徑定起 开方得36置36缺0 刊率得34置34缺0 得栏定点0/1 刊率前得首差正律黃鍾'
    cmp "$work/回单" "$here/验例/五表影读回单.txt"
    change_row 428 '二十八分○六毫一絲五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微○纖，為無射'
    check 前得降一纤 "$work/试本" 1 '定起 通長 半律無射 得280615500+宽10 置280615510+宽10 开方过/合'
    change_row 372 '十億○五千九百四十六萬三千○九十四' '十億○二千九百三十萬○二千二百三十六'
    check 首句错率 "$work/试本" 1 '开方得180/180置180/180缺0' '刊率前得首差倍律大呂' '通長定起 开方得36置36缺0 刊率得1置1缺0'
    change_row 362 '置黃鍾倍律九而一' '置黃鍾倍律八而一'
    check 周法失配 "$work/试本" 1 '四栏周法与周求径之因不同'
    change_row 370 '黃鍾倍律通長二尺' '黃鍾倍律通長三尺'
    check 倍黄钟起长改三尺 "$work/试本" 1 '倍律黄钟起长与二尺不合'
)
check_wubiao_rate() (
    mode=--五表择率
    check 择率底稿 "$original" 2 '并定点 连推9位 弃154/180 舍158/180 未读1' '并定点 折倍10位 弃178/180 舍179/180 未读1'
    cmp "$work/回单" "$here/验例/五表择率回单.txt"
    five_shadow
    check 择率依影 "$original" 0 '并定点 连推9位 弃155/180 舍159/180 未读0' '并定点 连推10位 弃175/180 舍176/180 未读0' \
        '并定点 折倍9位 弃178/180 舍177/180 未读0' '并定点 折倍10位 弃179/180 舍180/180 未读0' \
        '五表折倍11位 有宽174 弃合174 舍合174 两端同合174 定点6 弃合6 舍合6 缺0'
    cmp "$work/回单" "$here/验例/五表择率影读回单.txt"
    change_row 428 '二十八分○六毫一絲五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微○纖，為無射'
    cp "$work/试本" "$work/减得"
    original="$work/减得"
    change_row 430 '二十八分○六毫一絲五忽五微一纖為實' '二十八分○六毫一絲五忽五微○纖為實'
    mode=--五表单验
    check 无射两侧同降一纤 "$work/试本" 1 '逐句全合5/5 开方得179/180置179/180缺0' \
        '定起 通長 半律無射 得280615500+宽10 置280615500+宽10 开方过/过'
    mode=--五表择率
    check 逐句可通而折倍出格 "$work/试本" 1 '并定点 折倍10位 弃178/180 舍179/180 未读0' \
        '并定点 折倍11位 弃179/180 舍179/180 未读0' '择率 折倍通長半律無射 11位 得280615500+宽10 下率过 上率过 舍过'
)
check_yizexian() (
    mode=--夷则一纤
    check 夷则底稿 "$original" 0 '弃10位 除率码10594630943 商1259921050458987 商减上界458987 过' \
        '舍10位 除率码10594630944 商1259921049507622 商减上界-492378 合' '商减上界-105127 合'
    cmp "$work/回单" "$here/验例/夷则一纤回单.txt"
    test "$(grep -c '回乘合' "$work/回单")" -eq 7
    change_row 382 '一忽○四纖，為夷則' '一忽○五纖，為夷則'
    check 夷则升一纤 "$work/试本" 1 '商减上界-6686915 合' '商减上界-10105127 欠'
    change_row 382 '一忽○四纖，為夷則' '一忽○三纖，為夷則'
    check 夷则降一纤 "$work/试本" 1 '商减上界9894873 过'
    change_row 48 '六四五六一八二五為法除之' '六四五六一八二為法除之'
    check 应钟长率少一位 "$work/试本" 2 '应钟长率未足整一位及尺下二十四位'
    change_row 48 '十寸○五分九厘四毫六絲三忽○九纖四三五九二九' '十寸○五分九厘四毫六絲三忽○九纖四二五九二九'
    check 应钟第十位减一 "$work/试本" 1 '原率24位 除率码1059463094259295264561825' '舍10位 除率码10594630943 商1259921050458987 商减上界458987 过'
)

check_suanpan() (
    mode=--算盘单验
    check 算盘底稿 "$original" 1 '置11/11 逐88/88 题11/11 总11/11 名10/11' '右宽9 对全余盘 弃8/11 舍10/11' '两路皆全合的盘宽7/8'
    cmp "$work/回单" "$here/验例/算盘回单.txt"
    change_row 338 '南昌長' '南呂長'
    cp "$work/试本" "$work/盘影"
    original="$work/盘影"
    check 算盘题名依影 "$original" 0 '姑洗 原71254200 盘弃71254188' '夷則 原56021475 盘弃56021475 落6970221 盘舍56021476'
    cmp "$work/回单" "$here/验例/算盘影读回单.txt"
    change_row 304 '雲至分位者，不許至寸位' '雲至分位者，許至寸位'
    check 已定寸位不许重动 "$work/试本" 2 '不許至寸位'
    change_row 308 '得五纖。凡九因' '得四纖。凡九因'
    check 本步失一纤 "$work/试本" 1 '置11/11 逐87/88 题11/11 总11/11 名11/11'
    change_row 308 '四千三百一十二為實' '四千三百一十三為實'
    check 置率多一而八字未动 "$work/试本" 1 '置10/11 逐88/88 题11/11 总11/11 名11/11' '大呂 置943874313 八位84406745'
    change_row 318 '二忽○○' '二忽○'
    check 姑洗双圈少一 "$work/试本" 2 '缺读'
    change_row 348 '共得四寸六分八厘一毫五絲一忽○微五纖' '共得四寸六分八厘一毫五絲一忽○微四纖'
    check 只改总句 "$work/试本" 1 '置11/11 逐88/88 题11/11 总10/11 名11/11'
)
mask_rates() {
    # 只留卷一题签和 L110 起的四法段。遮 72 句置率、句内复写除数、11 句九因置率。
    perl -Mutf8 -CSD -pe '
        if ($. > 356) {$_=""}
        if ($. < 110 && !/^## 律吕精义·内篇卷一/) {$_=""}
        if ($. >= 124 && $. <= 294 && /^新法置/) {
            $h += s/^(新法置.*?率).*?(折半為實|為實|，以)/${1}□$2/;
            $d += s/(，)[^，]+?除之，所得/${1}□除之，所得/;
        }
        if ($. >= 308 && $. <= 348 && /^新法置/) {
            $n += s/^(新法置.*?率).*?為實/${1}□為實/;
        }
        END {die "遮数范围不合 $h $d $n" unless $h==72 && $d==72 && $n==11}
    ' "$original" > "$work/遮率"
}
four_rulers_photo() {
    change_row 166 '太族長' '太蔟長'
    cp "$work/试本" "$work/蔟"
    original="$work/蔟"
    change_row 338 '南昌長' '南呂長'
    cp "$work/试本" "$work/正名"
    original="$work/正名"
}
check_sichifan() (
    mode=--四尺反求
    check 四尺底稿 "$original" 1 '至法1 除749153538 共36句 余26078976组' '至法4 除943874312 共72句 余10752组' '附加同名折尺 余1728组。异读2处'
    cmp "$work/回单" "$here/验例/四尺反求回单.txt"
    mask_rates
    check 遮去两表与逐句率 "$work/遮率" 1 '只读九进总长 共994236269127576组' '附加同名折尺 余1728组'
    cmp "$work/回单" "$here/验例/四尺反求回单.txt"
    four_rulers_photo
    change_row 196 '黃鍾半律長五寸' '黃鍾半律長六寸'
    check 半律改长无解 "$work/试本" 1 '明载得数与四总诀 余0组。附加同名折尺 余0组。异读0处'
)
check_sichidui() (
    mode=--四尺对表
    check 四尺揭表 "$original" 1 '正表落界11/11 再交11/11。另用正表续推第九位余96组，第十位余1组。'
    cmp "$work/回单" "$here/验例/四尺对表回单.txt"
    sed '/^明载得数与四总诀/q' "$work/回单" > "$work/界"
    sed '$d' "$here/验例/四尺反求回单.txt" > "$work/盲"
    cmp "$work/界" "$work/盲"
    echo '揭表之前与反求逐行相合 通过（退 0）'
    four_rulers_photo
    check 两题名依影 "$original" 0 '附加同名折尺 余1728组。异读0处。' '正表落界11/11 再交11/11'
    change_row 100 '大呂之率九億四千三百八十七萬四千三百一十二' '大呂之率九億四千三百八十七萬四千三百一十三'
    check 大吕八字同而出界 "$work/试本" 1 '余10752组。附加同名折尺 余1728组。异读0处' '大呂 表943874313 入界0 入再交0' '正表落界10/11 再交10/11'
)
check_guijin() (
    mode=--归尽
    check 归尽底稿 "$original" 1 '歸除不蓋' '旧十二生 九进有尽12/12 十进有尽0/12。新表十一率 九进有尽0/11 十进有尽11/11。' '旧法再生黄钟8又51896/59049寸，短7153/59049寸。'
    cmp "$work/回单" "$here/验例/归尽回单.txt"
    change_row 354 '歸除不蓋' '歸除不盡'
    cp "$work/试本" "$work/盡"
    original="$work/盡"
    check 归尽按影试读 "$original" 0 '歸除不盡' '新法3 起2000000000 乘500000000 除529731547 十二生有余11次 末商1000000000余0' '新法4 起500000000 乘1000000000 除943874312 十二生有余11次 末商1000000000余0'
    cmp "$work/回单" "$here/验例/归尽影读回单.txt"
    sed '1d;$d' "$here/验例/归尽回单.txt" > "$work/原数"
    sed '1d;$d' "$work/回单" > "$work/影数"
    cmp "$work/原数" "$work/影数"
    change_row 1254 '七千一百五十三' '七千一百五十四'
    check 差数改一 "$work/试本" 1 '短7153/59049寸。书载短7154/59049寸。'
    change_row 1214 '下生者二因得' '下生者四因得'
    check 下生误乘 "$work/试本" 2 '上下生乘数'
    change_row 118 '一千五百四十七除之' '一千五百四十八除之'
    check 末步失还 "$work/试本" 1 '新法3 起2000000000 乘500000000 除529731548' '旧法再生黄钟8又51896/59049寸'
)
check_chuanwei() (
    mode=--传位单验
    check 四法传位底稿 "$original" 2 '句异1.9 置-1' '句异2.10 置594603557 乘1000000000 除667419927 名合0' '句异3.6 置749153538 乘500000000 除529731047' '正、倍两路商余反乘96次' '缺读'
    cmp "$work/回单" "$here/验例/传位回单.txt"
    grep -E '^[1-4]\.[0-9]+' "$work/回单" > "$work/四十八"
    unchanged_steps() {
        grep -E '^[1-4]\.[0-9]+' "$work/回单" > "$work/再取"
        cmp "$work/四十八" "$work/再取"
    }
    heng_photo
    check 四法传位依影 "$original" 0 '其3 十一亿码重4 正6 倍折8，十二书长重12 正11 倍12，末除恰还正0 倍1' '其4 十一亿码重7 正6 倍折2，十二书长重12 正12 倍9，末除恰还正1 倍0'
    cmp "$work/回单" "$here/验例/传位影读回单.txt"
    unchanged_steps
    # 第三法倍路第 k 生对还元九位回单第 k+1 行，另对末商。只抽已经由道码算出的数码。
    awk '$1 ~ /^3[.][0-9]+$/ {sub(/^倍/,"",$10); sub(/余.*/,"",$10); print $10}' "$work/回单" > "$work/倍列"
    awk '/^9位/ && $2 ~ /^倍[0-9]/ {if (++n>1) {sub(/^倍/,"",$2);print $2}}
        /^末商等法/ && !done {x=$0;sub(/^.*再除得/,"",x);sub(/，余.*/,"",x);done=1}
        END { if(n!=12 || !done)exit 1; print x }' "$here/验例/还元回单.txt" > "$work/还列"
    cmp "$work/倍列" "$work/还列"
    echo '第三法十二商对九位还元 通过（退 0）'
    check 单补置率 "$work/读置" 1 '句异2.10' '句异3.6'
    unchanged_steps
    check 再补律名 "$work/读名" 1 '句异3.6' '其2 十一亿码重6 正1 倍折6，十二书长重12 正9 倍11，末除恰还正0 倍0，句异0'
    unchanged_steps
    change_row 198 '黃鍾半率五億為實，十億乘之' '黃鍾半率五億為實，五億乘之'
    check 句乘独改 "$work/试本" 1 '句异4.1 置500000000 乘500000000' '末除恰还正1 倍0，句异1'
    unchanged_steps
    change_row 196 '黃鍾半律長五寸' '黃鍾半律長六寸'
    check 跨行刊纤改长 "$work/试本" 1 '3.12 應鍾生黃鍾半律 乘500000000 刊500000000 纤60000000' '十二书长重11 正11 倍11，末除恰还正0 倍1'
    change_row 172 '三微一纖' '三微二纖'
    check 大吕多一纤 "$work/试本" 1 '3.1 黃鍾生大呂 乘500000000 刊943874312 纤94387432' '十二书长重11 正10 倍11，末除恰还正0 倍1'
    change_row 118 '大呂生太蔟' '大呂生姑洗'
    check 律序断开 "$work/试本" 2 '缺读'
    change_row 118 '五億二千九百七十三萬一千五百四十七' '五億二千九百七十三萬一千五百四十八'
    check 总诀异率 "$work/试本" 2 '横黍总诀乘除与正率表待核' '缺读'
)
check_fenduan() (
    mode=--四法分段
    check 四法分段底稿 "$original" 2 '可行1148 最少1 共1案 [9]' '可行962 最少2 共2案 [5 12][7 12]' '逐步重查48/48，分段有解8/8，句异3 含缺1' '缺读'
    cmp "$work/回单" "$here/验例/四法分段回单.txt"
    grep '^法' "$work/回单" > "$work/底案"
    heng_photo
    check 四法分段依影 "$original" 0 '逐步重查48/48，分段有解8/8，句异0 含缺0'
    grep '^法' "$work/回单" > "$work/影案"
    cmp "$work/底案" "$work/影案"
    change_row 196 '黃鍾半律長五寸' '黃鍾半律長六寸'
    check 末步失合 "$work/试本" 1 '逐步重查47/48，分段有解6/8' '可行0 无解'
    change_row 172 '三微一纖' '三微二纖'
    check 首步失合 "$work/试本" 1 '逐步重查47/48，分段有解6/8' '法3 格1 连到0/' '法3 格2 连到0/'
    change_row 118 '大呂生太蔟' '大呂生姑洗'
    check 分段拒断序 "$work/试本" 2 '缺读'
)
check_qiulv() (
    mode=--四法求率
    check 四法求率底稿 "$original" 0 '试192组，恰返15组' '九位法3 格2 刊数同格1059463094 与反求相同1' '九位法4 格1 刊数同格943874312 与反求相同1'
    cmp "$work/回单" "$here/验例/四法求率回单.txt"
    awk '/^法3 格2 位/ && $6!="解无" { sub(/^解/,"",$6);print $6 }' "$work/回单" > "$work/新"
    awk '/^末商等法/ {sub(/^末商等法/,""); sub(/。再除得.*/,""); print}' "$here/验例/还元逐宽回单.txt" > "$work/旧"
    test "$(wc -l < "$work/新")" -eq 3
    cmp "$work/新" "$work/旧"
    echo '还元逐宽三解对新求率 通过（退 0）'
    change_row 114 '長生短，五億乘之' '長生短，六億乘之'
    check 求率拒异乘 "$work/试本" 2 '缺读'
    change_row 114 '黃鍾生林鍾' '黃鍾生太蔟'
    check 求率拒断序 "$work/试本" 2 '缺读'
)
check_qushe() (
    mode=--四法取舍
    check 四法取舍底稿 "$original" 2 '法1 格2 全弃10 全舍10 可行0 第11步尽断' '法3 格1 全弃11 全舍10 可行15 最少进1 共2案 [10][9]' '法4 格2 全弃9 全舍6 可行0 第7步尽断' '逐步重查48/48，传商可行共89案，句异3 含缺1' '缺读'
    cmp "$work/回单" "$here/验例/四法取舍回单.txt"
    grep '^法' "$work/回单" > "$work/原案"
    # 全弃一路，逐法对传位正、倍两列。
    awk '/^其[1-4] 十一亿码/ {sub(/^正/,"",$5); sub(/^倍/,"",$6);sub(/，.*/,"",$6);print $5;print $6}' "$here/验例/传位回单.txt" > "$work/传长"
    awk '/^法[1-4] 格[12] 全弃/ {sub(/^全弃/,"",$3); print $3}' "$work/回单" > "$work/弃长"
    test "$(wc -l < "$work/弃长")" -eq 8
    cmp "$work/传长" "$work/弃长"
    echo '全弃逐法对传位八路 通过（退 0）'
    heng_photo
    check 四法取舍依影 "$original" 0 '传商可行共89案，句异0 含缺0'
    grep '^法' "$work/回单" > "$work/影案"
    cmp "$work/原案" "$work/影案"
    change_row 196 '黃鍾半律長五寸' '黃鍾半律長六寸'
    check 取舍拒末步改长 "$work/试本" 1 '法3 格1 全弃11 全舍10 可行0 第12步尽断' '法3 格2 全弃11 全舍11 可行0 第12步尽断' '逐步重查47/48，传商可行共73案'
    change_row 114 '長生短，五億乘之' '長生短，六億乘之'
    check 取舍拒异乘 "$work/试本" 2 '缺读'
)
check_sankai() (
    mode=--三开单验
    check 句股原刊 "$original" 0 '蕤宾 开2次，实200下2位' '应钟合6/8，末法合6/8，逐处全合4/8' '守7 幂余6847536672734218002829231' '弃舍弃 弦0 平0 南1 立1 应1 法1 全0'
    cmp "$work/回单" "$here/验例/三开回单.txt"
    grep -F ' 幂余' "$work/回单" > "$work/七次根"
    # 改各处刊值，不动入数。七次独算的根、守位和余数应逐字不动。
    same_roots() {
        grep -F ' 幂余' "$work/回单" > "$work/另算"
        cmp "$work/七次根" "$work/另算"
    }
    change_row 48 '○一六八九為方之斜' '○一六八八為方之斜'
    check 弦根减一 "$work/试本" 1 '弃舍弃 弦1 平0 南1 立1 应1 法1 全0' '应钟合6/8，末法合6/8，逐处全合0/8'
    same_roots
    change_row 48 '○一六八九為實，開平方法除之' '○一六八八為實，開平方法除之'
    check 平积减一 "$work/试本" 1 '舍舍舍 弦1 平0 南1 立1 应1 法1 全0'
    same_roots
    change_row 48 '七一七五，即南呂' '七一七四，即南呂'
    check 南吕减一 "$work/试本" 1 '舍舍舍 弦1 平1 南0 立1 应1 法1 全0'
    same_roots
    change_row 48 '七一七五為實，開立' '七一七四為實，開立'
    check 立积减一 "$work/试本" 1 '舍舍舍 弦1 平1 南1 立0 应1 法1 全0'
    same_roots
    change_row 48 '六一八二五，即應鍾' '六一八二六，即應鍾'
    check 应钟增一 "$work/试本" 1 '应钟合0/8，末法合6/8，逐处全合0/8'
    same_roots
    change_row 48 '六一八二五為法除之' '六一八二六為法除之'
    check 末法增一 "$work/试本" 1 '应钟合6/8，末法合0/8，逐处全合0/8'
    same_roots
    change_row 48 '相並共得二百寸' '相並共得三百寸'
    check 题幂不入算 "$work/试本" 1 '并200平方寸' '刊幂100与100并300' '起数、所乘与刊幂合0'
    same_roots
    change_row 48 '東西十寸為句' '東西九寸為句'
    check 只改句边 "$work/试本" 1 '句9股10，自乘81与100，并181平方寸' '蕤宾 开2次，实181下2位' '逐处全合0/8'
    change_row 48 '蕤賓倍律之率。以句十寸' '蕤賓倍律之率。以句九寸'
    check 再乘改边 "$work/试本" 1 '再乘句9' '南吕·承舍 开2次，实12727922061357855439215201下25位' '逐处全合0/8'
    change_row 48 '又以股十寸' '又以股九寸'
    check 三乘改边 "$work/试本" 1 '三乘句10股9' '应钟·承舍舍 开3次，实1070286403502448960045750下24位' '逐处全合0/8'
    change_row 48 '○一六八九為方之斜' '一六八九為方之斜'
    check 弦缺一圈 "$work/试本" 2 '逐位开方缺读「弦根字位」'
    change_row 48 '七一七五為實，開立' '七一七五○為實，開立'
    check 立积多一圈 "$work/试本" 2 '逐位开方缺读「立方积字位」'
    change_row 48 '六一八二五為法除之' '六一八二□為法除之'
    check 除率残字 "$work/试本" 2 '逐位开方缺读「末法字位」'
    "$here/复跑.sh" --试开方 > "$work/回单"
    cmp "$work/回单" "$here/验例/试开方回单.txt"
    echo '十六组根界 通过（退 0）'
)
check_huanyuan() (
    mode=--还元
    check 还元原刊 "$original" 1 '9位起数自续，折正律亿表9/12' '12位起数自续，折正律亿表12/12' '24位起数自续，折正律亿表12/12' '另核长表10/11，倍律兆表12/12' '下法1059463094359295264561824 多11，上法1059463094359295264561826 少13'
    cmp "$work/回单" "$here/验例/还元回单.txt"
    head -6 "$work/回单" > "$work/原法"
    same_ratio() {
        head -6 "$work/回单" > "$work/试法"
        cmp "$work/原法" "$work/试法"
    }
    change_row 64 '○四八八○二八八九' '○四八八○一六八九'
    cp "$work/试本" "$work/影读"
    original="$work/影读"
    check 还元影读 "$original" 0 '另核长表11/11，倍律兆表12/12'
    cmp "$work/回单" "$here/验例/还元影读回单.txt"
    same_ratio
    change_row 48 '六一八二五為法除之' '六一八二六為法除之'
    check 法增一独求 "$work/试本" 1 '反求1059463094359295264561825 开立刊1059463094359295264561825 末法刊1059463094359295264561826' '另核长表11/11'
    same_ratio
    change_row 48 '六一八二五，即應鍾' '六一八二六，即應鍾'
    check 根增一独求 "$work/试本" 1 '反求1059463094359295264561825 开立刊1059463094359295264561826 末法刊1059463094359295264561825' '另核长表11/11'
    same_ratio
    change_row 54 '九三二八三八二六' '九三二八三八二七'
    check 首商改刊 "$work/试本" 1 '生大呂 商1887748625363386993283826' '对1887748625363386993283827' '另核长表10/11，倍律兆表12/12'
    same_ratio
    change_row 80 '八千六百九十九' '八千六百九十八'
    check 兆减一 "$work/试本" 1 '大呂折兆188774862536338699 刊兆188774862536338698' '另核长表11/11，倍律兆表11/12'
    same_ratio
    change_row 100 '四千三百一十二' '四千三百一十三'
    check 亿加一 "$work/试本" 1 '9位起数自续，折正律亿表10/12' '24位起数自续，折正律亿表11/12' '另核长表11/11，倍律兆表12/12'
    same_ratio
    change_row 54 '九三二八三八二六' '九三二八三八二'
    check 首商缺位 "$work/试本" 2 '还元缺读「长表字位」'
    change_row 52 '本是二尺' '本是三尺'
    check 二尺有异 "$work/试本" 2 '缺读'
    change_row 76 '得黃鍾。' '得大呂。'
    check 终律改名 "$work/试本" 2 '缺读'
    "$here/复跑.sh" --还元逐宽 > "$work/回单"
    cmp "$work/回单" "$here/验例/还元逐宽回单.txt"
    echo '一至二十四位另起 通过（退 0）'
)
check_sepang() (
    book=$original
    check 瑟旁复量 "$book" 1 '双窗疑211 异21。拆格275，与两窗已判相歧1。拆读后疑13 异22。回页35。' '瑟旁点7668 白7676 疑16，对试位合15341/15360 异3，整栏941/960'
    chart_sample="$here/../影本旁证/关雎瑟旁初量.txt"
    check 瑟旁初量 "$book" 1 '双窗疑647 异170。拆格760，与两窗已判相歧0。拆读后疑21 异187。回页21。' '瑟旁点7600 白7746 疑14，对试位合15159/15360 异187，整栏876/960'
    chart_sample=$sample
    change_row 1646 '細節暗藏者八' '細節暗藏者七'
    check 细节数变 "$work/试本" 1 '细节七，字旁點' '书义0' '对试位合15341/15360'
    original=$sample
    chart_sample="$work/试本"
    a=199407200515610937..
    b=199407750012900252..
    change_row 1 "$a $b" '199407200176402662.. 199407750058701209..'
    check 点白两界 "$book" 1 '26 2 1010101010101010 1010101010101010 1010101010101010' '双窗疑211 异21'
    change_row 1 "$a $b" '1994072001763026621. 1994077500588012090.'
    check 小窗退一 "$book" 1 '26 2 ??10101010101010 1010101010101010 1010101010101010' '双窗疑213 异21。拆格277'
    change_row 1 "$a $b" '1994072001764026611. 1994077500587012100.'
    check 大窗退一 "$book" 1 '26 2 ??10101010101010 1010101010101010 1010101010101010' '双窗疑213 异21。拆格277'
    change_row 1 "$a $b" '199407200012900252.. 199407750515610937..'
    check 对调两格 "$book" 1 '26 2 0110101010101010 0110101010101010 0110101010101010' '瑟旁点7668 白7676 疑16，对试位合15339/15360 异5，整栏940/960'
    change_row 1 "$a" '19940720051561093701'
    check 拆读与回页 "$book" 1 '26 2 1010101010101010 0010101010101010 1010101010101010' '拆格276，与两窗已判相歧2。拆读后疑13 异23。回页36。'
    change_row 1 "$a" '199407200515610937.?'
    check 回页留疑 "$book" 1 '26 2 1010101010101010 1010101010101010 ?010101010101010' '瑟旁点7667 白7676 疑17，对试位合15340/15360 异3'
    # 临时造连续格，只给两界量，不携目读。此例不入影录。
    awk '{ printf "%s %s",$1,$2; for(i=3;i<=NF;i++)printf " %s%s",substr($i,1,8),(i%2?"0176402662..":"0058701209.."); print "" }' "$original" > "$work/试本"
    check 界量模拟齐 "$book" 0 '双窗疑0 异0。拆格0' '瑟旁点7680 白7680 疑0，对试位合15360/15360 异0，整栏960/960'
    change_row 1 "$a" '199407200176302662..'
    check 未定缺读 "$book" 2 '两窗未决且缺目读'
    change_row 1 "$a" '199407201249610937..'
    check 七窗越量 "$book" 2 '七窗越量'
    change_row 1 "$a" '199407200515630856..'
    check 十一窗越量 "$book" 2 '十一窗越量'
    change_row 1 "$a" '199407200515610937x.'
    check 量码不识 "$book" 2 '量栏字段'
    change_row 1 "$b" '199407200012900252..'
    check 两印重位 "$book" 2 '同行或倒序'
    change_row 1 "$b" '204007750012900252..'
    check 印心跨栏 "$book" 2 '跨栏右'
    change_row 1 '26 2 ' '26 3 '
    check 两栏错位 "$book" 2 '缺读'
    cat "$original" "$original" > "$work/试本"
    check 重抄一遍 "$book" 2 '量录余栏'
)
check_sepang_pairs() (
    book=$original
    imgs="$here/../影本旁证"
    a="$imgs/关雎瑟旁复量.txt"
    b="$imgs/关雎瑟旁初量.txt"
    qin="$imgs/关雎琴格.txt"
    se="$imgs/关雎逐印.txt"
    part="$imgs/合节对栏影录.txt"
    grid="$here/验例/关雎逐格.tsv"
    pairs() {
        name=$1; want=$2; shift 2
        got=0
        "$here/复跑.sh" --瑟旁对栏 "$book" "$a" "$b" "$qin" "$se" "$part" "$grid" >"$work/回单" 2>&1 || got=$?
        [ "$got" -eq "$want" ] || { cat "$work/回单" >&2; exit 1; }
        for line do grep -F -e "$line" "$work/回单" >/dev/null || { cat "$work/回单" >&2; exit 1; }; done
        echo "$name 通过（退 ${got}）"
    }
    pairs 全谱对读 1 '琴瑟各15360格，旁点同15330 明异5 至少一疑25。比试位琴疑异11 瑟疑异19 印形异0，三项齐931/960。' '独琴有点3 独瑟有点2' '仍疑异14 新疑异5' '声义待校'
    cmp "$work/回单" "$here/验例/瑟旁对栏回单.txt"
    change_row 2286 '每吹一聲，彈琴三十二聲' '每吹一聲，彈琴十六聲'
    book="$work/试本"
    pairs 改吹声所随 1 '琴瑟各16声' '各16格合1。作一歌字，各32格合0'
    book=$original
    change_row 3001 '歌彼一字，弦此二段' '歌彼一字，弦此三段'
    book="$work/试本"
    pairs 改歌字段数 1 '一字3段' '作一歌字，各48格合0'
    book=$original
    original=$part
    change_row 2 '26 2 點白' '26 2 白點'
    part="$work/试本"
    pairs 摘栏换位 1 '复量与旧摘19栏逐格异2' '页栏 26 2 格1 琴點 瑟點 印圓 试點 旧摘白'
    part=$original
    original=$qin
    change_row 1 '26 2 散弦三點大十七白' '26 2 散弦三白大十七點'
    qin="$work/试本"
    pairs 琴旁换位 1 '明异7 至少一疑25' '琴疑异13 瑟疑异19 印形异0' '独琴有点4 独瑟有点3'
    qin=$original
    original=$se
    change_row 1 '26 2 圓姑方姑' '26 2 方姑圓姑'
    se="$work/试本"
    pairs 印形换位 1 '琴疑异11 瑟疑异19 印形异2' '旁点同15330 明异5'
    se=$original
    original=$grid
    change_row 81 '關' '雎'
    grid="$work/试本"
    pairs 同字次异词 2 '同位歌字' '缺读'
    grid=$original
    original=$b
    change_row 1 '26 2 ' '26 3 '
    b="$work/试本"
    pairs 初录错栏 2 '缺读'
)
check_xuezao() (
    mode=--学造
    mainbook=$original
    chart_sample="$here/../影本旁证/舂牍末简影录.txt"
    page_sample="$here/../影本旁证/学造次第影录.txt"
    t="$work/试本"
    check 学造原录 "$original" 1 '学先絲，造先竹' '口吹3类，非口吹5类，共8类' '余「遂」，独余1' '余「篴」，独余1' '余「笛」，独余1' '四列逐名排余与五器互校1，九月次格输入「□」' '篴为候读'
    cmp "$work/回单" "$here/验例/学造次第回单.txt"
    original=$chart_sample
    chart_sample="$t"
    change_row 50 '□' '篴'
    check 试与七页同字 "$mainbook" 0 '四列逐名排余与五器互校1，九月次格输入「篴」' '篴为候读'
    cp "$t" "$work/试篴"
    change_row 50 '□' '笛'
    check 试用周礼字 "$mainbook" 1 '四列逐名排余与五器互校1，九月次格输入「笛」'
    change_row 50 '□' '管'
    check 试填重名 "$mainbook" 1 '四列逐名排余与五器互校1，九月次格输入「管」'
    change_row 50 '□' ''
    check 缺第二格 "$mainbook" 2 '缺读「九月第二格」'
    original="$work/试篴"
    change_row 45 '大笙' '大竽'
    check 大小错配 "$mainbook" 1 '大小同名0' '五器互校0'
    change_row 48 '排簫' '排管'
    check 课列重器 "$mainbook" 1 '扣去6名' '独余0' '五器互校0'
    change_row 42 '學琴' '學瑟'
    check 首月误瑟 "$mainbook" 1 '次第合0' '后两等合0'
    chart_sample="$work/试篴"
    original=$mainbook
    change_row 1784 '以笙定琴' '以笙定瑟'
    check 失琴接瑟 "$t" 1 '口诀笙定瑟、琴定瑟，次第合0'
    change_row 1818 '造樂先竹，何也' '造樂先絲，何也'
    check 两先混同 "$t" 1 '造先絲' '次第合0'
    change_row 1818 '餘五者' '餘四者'
    check 八音短一 "$t" 1 '共7类。数合0'
    change_row 1818 '籥遂笙竽' '籥笙笙竽'
    check 底稿重名 "$t" 1 '重1' '独余0'
    change_row 1998 '遂，即橫笛也' '遂，即橫管也'
    check 失横笛释 "$t" 2 '即橫笛也'
    original=$page_sample
    page_sample="$t"
    change_row 8 '篴管' '笛管'
    check 同器异字 "$mainbook" 1 '各循其字合0'
    change_row 10 '笛、管' '竽、管'
    check 经列重竽 "$mainbook" 1 '重1' '独余0'
    change_row 12 '篴管' '笛管'
    check 疏异字 "$mainbook" 1 '周禮注疏列「竽笙塤籥簫篪笛管」' '五器互校0'
    change_row 5 '金石革木' '金石革土'
    check 节乐误土 "$mainbook" 1 '后两等合0'
)
check_hejie_duilan() (
    src="$here/验例/合节原刊回单.txt"
    chart="$here/../影本旁证/合节对栏影录.txt"
    qin="$here/../影本旁证/关雎琴格.txt"
    se="$here/../影本旁证/关雎逐印.txt"
    tail -n 18 "$chart" | cmp - "$here/../影本旁证/十八首旁点影录.txt"
    test_pair() {
        label=$1; want=$2; book=$3; marks=$4; record=$5; seals=$6; shift 6
        got=0
        "$here/复跑.sh" --合节对栏 "$book" "$marks" "$record" "$seals" > "$work/回单" 2>&1 || got=$?
        if [ "$got" != "$want" ]; then tail -7 "$work/回单" >&2; echo "$label 应退 ${want}，实退 $got" >&2; exit 1; fi
        for line do
            grep -F -e "$line" "$work/回单" >/dev/null || { tail -7 "$work/回单" >&2; echo "$label 缺 $line" >&2; exit 1; }
        done
        echo "$label 通过（退 ${got}）"
    }
    t="$work/试本"
    test_pair 现录对栏 1 "$src" "$chart" "$qin" "$se" '十八题36栏522格，点位合520 疑2 异0' '琴旁合15349/15360 疑9 异2' '瑟印形合15360/15360' '另录瑟旁19栏，合304/304'
    cmp "$work/回单" "$here/验例/合节对栏回单.txt"
    original=$src
    change '三路同取22121221' '三路同取22122121'
    test_pair 取式移一位 2 "$t" "$chart" "$qin" "$se" '三路同取22121221'
    change '组宽11122222 点0' '组宽11212222 点0'
    test_pair 组宽重列 2 "$t" "$chart" "$qin" "$se" '重组宽'
    change '组宽11122222 点0' '组宽11122222 点1'
    test_pair 独取多一式 2 "$t" "$chart" "$qin" "$se" '取舍另有一式'
    change '对内七两界1，对外八两界1' '对内七两界0，对外八两界1'
    test_pair 两界不明 2 "$t" "$chart" "$qin" "$se" '句界不合'
    original=$chart
    change_row 2 '26 2 點白' '26 2 白點'
    test_pair 只反瑟点两格 1 "$src" "$t" "$qin" "$se" '合302/304' '琴旁合15349/15360' '瑟印形合15360/15360'
    change_row 10 '66 8 點白點白點白點' '66 8 點白點白點白白'
    test_pair 琴异处瑟也缺 1 "$src" "$t" "$qin" "$se" '琴旁异处瑟旁合1' '合303/304'
    change_row 9 '61 10 點白點白點白' '61 10 點白點白點點'
    test_pair 琴疑处瑟误点 1 "$src" "$t" "$qin" "$se" '琴旁疑处瑟旁合8'
    change_row 23 '按二散四 點空' '按二散四 空點'
    test_pair 长栏移点 1 "$src" "$t" "$qin" "$se" '点位合518 疑2 异2' '第2题长1 录白 候點'
    change_row 23 '點空點空點點空點' '點空點空點空點點'
    test_pair 短栏移点 1 "$src" "$t" "$qin" "$se" '点位合518 疑2 异2' '第2题短6 录白 候點'
    change_row 23 '按二散四' '按一散三'
    test_pair 题签重复 2 "$src" "$t" "$qin" "$se" '重题签'
    change_row 2 '26 2 點白' '26 2 點'
    test_pair 瑟点断栏 2 "$src" "$t" "$qin" "$se" '瑟旁点栏长'
    original=$se
    change_row 1 '26 2 圓姑' '26 2 方姑'
    test_pair 只动瑟印形 1 "$src" "$chart" "$qin" "$t" '瑟印形合15359/15360' '合304/304'
    change_row 2 '26 3 圓蕤' '26 3 方蕤'
    test_pair 未录点处印亦查 1 "$src" "$chart" "$qin" "$t" '页栏 26 3 格1 琴旁點 瑟印方 瑟旁未录' '两项整栏949/960'
    original=$qin
    change_row 960 '106 12 散弦二點' '106 12 散弦二白'
    test_pair 尾栏琴点少一 1 "$src" "$chart" "$t" "$se" '琴旁合15348/15360 疑9 异3' '琴旁异处瑟旁合3'
    change_row 1 '26 2 散弦三點' '26 3 散弦三點'
    test_pair 琴栏错序 2 "$src" "$chart" "$t" "$se" '26 2'
    # 只在临时副本将旧回单十一处按候式试补。瑟影、琴原录均不回填。
    sed -e '47s/一疑/一點/' -e '196s/四疑/四點/g' -e '374s/六疑/六點/' -e '379s/二疑/二點/' \
        -e '424s/三疑/三白/' -e '481s/六白/六點/' -e '533s/六白/六點/' -e '563s/四疑/四點/' \
        -e '760s/一疑/一點/' -e '775s/六疑/六點/' "$qin" > "$t"
    sed '22,39s/疑/空/g' "$chart" > "$work/试旁"
    test_pair 只试补点 0 "$src" "$work/试旁" "$t" "$se" '点位合522 疑0 异0' '琴旁合15360/15360' '两项整栏960/960'
)
check_qinzi_marks() (
    mode=--琴字对点
    bookpath=$original
    marks="$here/../影本旁证/十八首旁点影录.txt"
    letters="$here/验例/琴字原刊回单.txt"
    chart_sample="$marks"
    page_sample="$letters"
    check 原刊旁点 "$bookpath" 1 '36栏可辨点288，疑迹2，明点独合细节数34/36' '明合518 待4 实差0'
    cmp "$work/回单" "$here/验例/琴字对点回单.txt"
    change_row 3001 '一章之間，細節有八' '一章之間，細節有七'
    check 细节改七 "$work/试本" 1 '外八一章细节7' '明点独合细节数0/36'
    change_row 1652 '每句字旁有點' '每句字旁有圈'
    check 旁点句缺 "$work/试本" 2 '每句字旁有點'
    original=$marks
    chart_sample="$work/试本"
    change_row 2 '十徽按二散四 點空' '十徽按二散四 空空'
    check 疑字失明点 "$bookpath" 1 '题2長1，书正，字疑，旁空，差' '可辨点287' '明合518 待3 实差1'
    change_row 18 '九徽按七散五 點空' '九徽按七散五 空點'
    check 点数未变移一位 "$bookpath" 1 '题18長1，书正，字正，旁空，差' '题18長2，书應，字應，旁點，差' '可辨点288' '明合516 待4 实差2'
    change_row 1 '點疑點' '點點點'
    check 疑迹作点 "$bookpath" 1 '可辨点289，疑迹1' '明合518 待3 实差1'
    change_row 10 '點疑點' '點空點'
    check 疑迹作空 "$bookpath" 1 '明点独合细节数35/36' '明合519 待3 实差0'
    change_row 2 '點空點空點點空點' '點空點空空點空點'
    check 同位漏点 "$bookpath" 1 '题2短5，书同，字同，旁空，差' '明合517 待4 实差1'
    change_row 2 '十徽按二散四' '十徽按二散三'
    check 题签易弦 "$bookpath" 2 '第46页 十徽按二散四'
    change_row 3 '十徽按三散五 點空' '十徽按三散五 空'
    check 旁点少格 "$bookpath" 2 '旁点栏长'
    change_row 1 '點疑點' '點圈點'
    check 旁点混入圈 "$bookpath" 2 '圈'
    cat "$marks" "$marks" > "$work/试本"
    check 旁点重抄 "$bookpath" 2 '旁点多题'
    original="$letters"
    chart_sample="$marks"
    page_sample="$work/试本"
    change '题18短 正應正和同' '题18短 正應正應同'
    check 皆无点仍分和应 "$bookpath" 1 '题18短4，书和，字應，旁空，差' '明合517 待4 实差1'
    change '题18長 正應正和' '题18長 正應正'
    check 逐字回单截短 "$bookpath" 2 '回单栏长'
    # 只为检验全合分支，在临时样本里补齐两格并把两迹记空。
    sed -e '35s/疑凵四/艹凵四/' -e '52s/艹勹疑/艹勹四/' "$here/../影本旁证/十八首逐字影录.txt" > "$work/试字"
    "$here/复跑.sh" --琴字单验 "$bookpath" "$work/试字" > "$work/试本"
    sed 's/疑/空/g' "$marks" > "$work/试点"
    chart_sample="$work/试点"
    check 四疑皆试补 "$bookpath" 0 '明点独合细节数36/36' '明合522 待0 实差0'
)
check_shibaying_sets() (
    mode=--十八应选题
    old="$here/验例/十八应移均回单.txt"
    titles="$here/../影本旁证/哈佛本第九册/046至050操缦十八题.txt"
    # 冻结的移均回单和琴图回单也须逐行同字，含律名及先后候选数。
    grep '均散[1-7] ' "$old" > "$work/移均"
    grep '均散[1-7] ' "$here/验例/十八应原刊回单.txt" > "$work/图"
    test "$(wc -l < "$work/图")" -eq 84
    cmp "$work/移均" "$work/图"
    original=$old
    check 移均选题 "$original" 0 '独选10，双选4' '试撤题3，失位10，有替0，仍及74/84' '试撤题8，失位0，有替10，仍及84/84' '累计失位60次、有替48次' '逐行复点且互异16/16套'
    cmp "$work/回单" "$here/验例/十八应选题回单.txt"
    change_row 8 '取10徽' '取9徽'
    check 实取错徽 "$work/试本" 1 '移均逐行对题83/84' '黃鍾均散3'
    change_row 8 '按6（大指）' '按6（中指）'
    check 一处异指 "$work/试本" 1 '移均逐行对题83/84'
    change_row 8 '按6（大指）' '按1（中指）'
    check 同处重按 "$work/试本" 1 '移均逐行对题83/84'
    change_row 8 '两徽候选数2、0' '两徽候选数1、0'
    check 候选少记 "$work/试本" 1 '移均逐行对题83/84'
    change_row 10 '两徽候选数0、2' '两徽候选数1、2'
    check 十徽先得未取 "$work/试本" 1 '移均逐行对题83/84'
    change_row 8 ' 按6（大指）；两徽候选数2' '；两徽候选数1'
    check 两组交叠 "$work/试本" 1 '移均逐行对题84/84' '互不重叠0'
    if grep -F '逐行复点且互异' "$work/回单" >/dev/null; then echo '重叠后不应按乘法给出套数' >&2; exit 1; fi
    change_row 9 '均散4' '均散3'
    check 移均漏序 "$work/试本" 2 '缺读'
    change_row 97 '合' '有差'
    check 旧路未合 "$work/试本" 2 '缺读'
    original=$titles
    chart_sample="$work/试本"
    change_row 18 '按六散三' '按一散三'
    check 八题重一 "$old" 1 '移均逐行对题74/84'
    change_row 30 '按七散五' '按七散四'
    check 末题失散 "$old" 1 '移均逐行对题82/84'
    change_row 9 '按一散三' '按八散三'
    check 弦号逾七 "$old" 2 '缺读'
    # 对调第一、二题的行序。此程序只跟题号选练，仍应能取齐且随之换号。
    change_row 9 '按一散三' '按二散四'
    cp "$work/试本" "$work/换题"
    original="$work/换题"
    change_row 10 '按二散四' '按一散三'
    check 调序随题 "$old" 0 '组3 可选题 2 8' '组4 可选题 1 9' '逐行复点且互异16/16套'
    original=$titles
    change_row 9 '按一散三' '按三散五'
    cp "$work/试本" "$work/换题"
    original="$work/换题"
    change_row 12 '按三散五' '按一散三'
    check 换题后试撤 "$old" 0 '试撤题1，失位10，有替0，仍及74/84' '试撤题3，失位0，有替10，仍及84/84' '组3 可选题 3 8'
)
check_shibaying() (
    head -n 12 "$sample" | cmp - "$here/../影本旁证/哈佛本第五册/十二均琴图弦签.txt"
    sed -n '13,42p' "$sample" | cmp - "$here/../影本旁证/哈佛本第九册/046至050操缦十八题.txt"
    check 十八应底稿 "$original" 0 '文合1' '相生连读12/12' '琴图音律84/84，分徽84/84' '两徽俱得50，实取108（双按24处），另缓64' '长短首对弦36/36，指徽36/36，框序36/36' '实用题18/18，重题0，反查实取108/108，缓用64/64' '同组异指4对，占双按24/24处' '最少14题，可择16套'
    change_row 1608 '第十徽實音為散聲之母' '第九徽實音為散聲之母'
    check 母徽互误 "$work/试本" 1 '母九子九' '文合0'
    change_row 1608 '第九徽實音為散聲之子' '第十徽實音為散聲之子'
    check 子徽独误 "$work/试本" 1 '母十子十' '文合0'
    change_row 1608 '與第一弦、第二弦散聲' '與第二弦、第一弦散聲'
    check 复弦错序 "$work/试本" 1 '六七应第二弦、第一弦，文合0'
    change_row 1656 '林鍾生太蔟' '林鍾生姑洗'
    check 生律错接 "$work/试本" 1 '相生连读11/12'
    change_row 1656 '仲呂生黃鍾' '仲呂生太蔟'
    check 相生不回黄 "$work/试本" 1 '相生连读0/12，末生太蔟'
    change_row 1658 '隻按十徽音' '隻按九徽音'
    check 内诀首音失 "$work/试本" 1 '文合0'
    change_row 1658 '十徽尋不見，方去九徽尋' '九徽尋不見，方去十徽尋'
    check 内诀倒寻 "$work/试本" 1 '内先九后十' '文合0'
    change_row 1662 '大弦中指' '大弦大指'
    check 歌改大弦 "$work/试本" 1 '文合0' '指徽36/36'
    change_row 1664 '左手大指' '左手中指'
    check 小弦用中 "$work/试本" 1 '大弦中指小弦中指' '文合0' '指徽18/36'
    change_row 1664 '左手中指' '左手大指'
    check 大弦用大 "$work/试本" 1 '大弦大指小弦大指' '文合0' '指徽18/36'
    change_row 1664 '隔一弦者' '隔二弦者'
    check 小隔丢失 "$work/试本" 1 '隔2/2' '文合0'
    change_row 1664 '隔二弦者' '隔三弦者'
    check 大隔丢失 "$work/试本" 1 '隔1/3' '文合0'
    change_row 2492 '太蔟為商' '大呂為商'
    check 移宫错商 "$work/试本" 1 '黃鍾均七弦徵羽宮商角徵羽，移宫对6/7'
    change_row 3063 '十八首' '十七首'
    check 外八少题 "$work/试本" 1 '题数17' '文合0'
    change_row 3065 '惟角音按' '惟商音按'
    check 外八易角 "$work/试本" 1 '商用九徽' '文合0'
    change_row 3065 '角音按九' '角音按十'
    check 例徽变十 "$work/试本" 1 '角用十徽' '分徽67/84'
    change_row 3065 '其餘皆按十' '其餘皆按九'
    check 常徽变九 "$work/试本" 1 '其余九徽' '分徽17/84'
    change_row 3065 '十徽尋不見，方去九徽尋' '九徽尋不見，方去十徽尋'
    check 外诀倒寻 "$work/试本" 1 '外先九后十' '文合0'
    change_row 1608 '散聲之母' '散聲之'
    check 内句落母 "$work/试本" 2 '缺读'
    change_row 1656 '陽律配陰呂' '陽律配呂'
    check 生表失界 "$work/试本" 2 '缺读'
    change_row 2492 '太蔟為商，' ''
    check 外二漏商 "$work/试本" 2 '缺读'
    change_row 3065 '其餘皆按' '其餘按'
    check 外诀缺字 "$work/试本" 2 '缺读'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 1 '南呂羽 黃鍾宮' '無射羽 黃鍾宮'
    check 黄均单律 "$mainbook" 1 '琴图音律83/84' '移宫对6/7'
    change_row 2 '丑月大呂均' '丑月黃鍾均'
    check 移宫改签 "$mainbook" 1 '琴图音律77/84'
    change_row 3 '蕤賓角 南呂徵 應鍾羽' '南呂徵 蕤賓角 應鍾羽'
    check 整签对调 "$mainbook" 1 '移宫对7/7，五声循序0'
    change_row 12 '大呂商 夾鍾角' '大呂角 夾鍾角'
    check 应均末音 "$mainbook" 1 '琴图音律83/84' '五声循序0'
    change_row 21 '十徽按一散三' '十徽按一散二'
    check 两簿不应 "$mainbook" 1 '实用题17/18' '题1 十徽按一散二 ············ 取0缓0'
    change_row 21 '十徽按一' '九徽按一'
    check 第一题改徽 "$mainbook" 1 '指徽34/36' '实用题17/18'
    change_row 30 '按六散三' '按一散三'
    check 同组复题 "$mainbook" 1 '实用题17/18，重题1' '覆盖84/84' '同组异指3对'
    change_row 42 '按七散五' '按七散四'
    check 末题错散弦 "$mainbook" 1 '实用题17/18' '首对弦34/36'
    change_row 45 '凵三中十勹一 凵三' '凵五中十勹一 凵三'
    check 长栏错散 "$mainbook" 1 '长011短111' '首对弦35/36'
    change_row 66 '凵七 勹五大九凵七' '凵七 勹五大九凵六'
    check 短栏错按 "$mainbook" 1 '长111短011' '首对弦35/36'
    change_row 56 '凵四中九勹一 凵四' '凵四中十勹一 凵四'
    check 九十之交 "$mainbook" 1 '长101短111' '指徽35/36'
    change_row 55 '凵七 勹四大十凵七' '凵七 勹四中十凵七'
    check 独换短指 "$mainbook" 1 '长111短101' '指徽35/36'
    change_row 48 '凵五中十勹三 凵五' '勹五中十凵三 凵五'
    check 长栏反框 "$mainbook" 1 '长110短111' '框序35/36'
    change_row 61 '凵三 勹一大九凵三' '凵三 凵一大九勹三'
    check 短栏反框 "$mainbook" 1 '长111短110' '框序35/36'
    change_row 60 '凵七中九勹四 凵七中九勹四' '凵七大九勹四 凵七大九勹四'
    check 两栏同错指 "$mainbook" 1 '指徽34/36' '长101短101'
    change_row 4 '7页4张' '7页3张'
    check 重复页号 "$mainbook" 2 '缺读'
    change_row 7 '大呂徵 夾鍾羽' '大呂徵 鍾羽'
    check 琴图缺律 "$mainbook" 2 '缺读'
    change_row 33 '四十九頁' '四十八頁'
    check 题次移页 "$mainbook" 2 '缺读'
    change_row 58 '凵五中九勹二 凵五中九勹二' '凵五中九勹二'
    check 指录缺栏 "$mainbook" 2 '缺读'
    change_row 64 '勹三大九凵五 勹三' '勹三疑九凵五 勹三'
    check 指录疑字 "$mainbook" 2 '缺读'
    change_row 65 '凵六 勹四大九凵六' '凵六 勹四大九凵六六'
    check 指录多字 "$mainbook" 2 '缺读'
    # 两处同时出错，连题、连栏同移也得显出缺口。
    original=$mainbook
    change_row 1664 '左手中指' '左手大指'
    cp "$work/试本" "$work/同错"
    original=$sample
    change_row 45 '凵三中十勹一 凵三中十勹一' '凵三大十勹一 凵三大十勹一'
    check 诀格同错 "$work/同错" 1 '文合0' '题1 十徽按一散三' '大指，长111短111' '指徽20/36'
    change_row 30 '按六散三' '按一散三'
    cp "$work/试本" "$work/题错"
    original="$work/题错"
    change_row 54 '勹三大十凵六 勹三大十凵六' '凵三中十勹一 凵三中十勹一'
    check 题格同错 "$mainbook" 1 '首对弦36/36，指徽36/36，框序36/36' '实用题17/18，重题1' '覆盖84/84' '反查实取98/108'
)
check_qinzi() (
    check 琴字底稿 "$original" 1 '内六琴义4/4' '注合1，两路同1' '题2長1，影疑凵四，按正推艹凵四，疑' '题9短9，影艹勹疑，按正推艹勹四，疑' '纸上522格，合520 待辨2 实差0，和合108/108 同合54/54，书义与指法合1'
    change_row 1656 '和者，散聲相生' '和者，按聲相生'
    check 琴义和改按 "$work/试本" 1 '内六琴义3/4' '书义与指法合0'
    change_row 1656 '同者，齊撮兩弦' '同者，齊撮一弦'
    check 琴义同少一弦 "$work/试本" 1 '内六琴义3/4' '书义与指法合0'
    change_row 1664 '則用左手中指' '則用左手大指'
    check 中指误大 "$work/试本" 1 '题1長2，影中十勹一，按應推大十勹一，差' '实差63' '书义与指法合0'
    change_row 1664 '則用左手大指' '則用左手中指'
    check 大指误中 "$work/试本" 1 '题6長2，影大十凵四，按應推中十凵四，差' '实差63' '书义与指法合0'
    change_row 1796 '三字譜正應正和' '三字譜正應正應'
    check 长谱和易应 "$work/试本" 1 '两路同0' '题1長4，影艹勹一，按應推中十勹一，差' '实差18，和合90/108'
    change_row 3001 '別傅譜雲『風清月朗聲' '別傅譜雲『風清月清聲'
    check 别传朗易清 "$work/试本" 1 '两路同0' '题1短4，影艹勹一，按應推中十勹一，差' '实差18，和合90/108'
    change_row 3001 '月朗聲』，是亦有謂' '月朗清』，是亦有謂'
    check 别传换尾 "$work/试本" 1 '两路同0' '实差18' '同合36/54'
    change_row 1796 '正應關雎五章' '正關雎五章'
    check 三字谱短缺 "$work/试本" 2 '三字谱字数'
    change_row 3001 '風清月朗聲，月朗聲，風清月朗聲' '風清月朗聲，風清月朗聲'
    check 别传缺段 "$work/试本" 2 '别传字数'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 33 '長 艹凵三 中十勹一 艹凵三 艹勹一' '長 艹凵三 中十勹一 艹凵三 中十勹一'
    check 影和改按 "$mainbook" 1 '题1長4，影中十勹一，按和推艹勹一，差' '合519 待辨2 实差1，和合107/108'
    change_row 34 '日三一 艹凵三 艹勹一 日三一' '日三一 艹凵三 艹勹三 日三一'
    check 别弦号易位 "$mainbook" 1 '题1短7，影艹勹三，按和推艹勹一，差' '实差1'
    change_row 72 '日五七 艹勹五 大九凵七 艹勹五 艹凵七 日五七' '日五七 艹勹五 大九凵七 艹勹五 艹凵七 日七五'
    check 同弦序反 "$mainbook" 1 '题18短13，影日七五，按同推日五七，差' '同合53/54'
    change_row 47 '長 艹勹二 大十凵五' '長 艹勹二 中十凵五'
    check 指形异 "$mainbook" 1 '题7長2，影中十凵五，按應推大十凵五，差' '实差1'
    change_row 54 '短 艹凵四 中九勹一' '短 艹凵四 中十勹一'
    check 徽异 "$mainbook" 1 '题10短2，影中十勹一，按應推中九勹一，差' '实差1'
    change_row 65 '長 艹勹二' '長 艹凵二'
    check 框反 "$mainbook" 1 '题15長1，影艹凵二，按正推艹勹二，差' '实差1'
    change_row 35 '疑凵四' '疑勹四'
    check 疑头仍核框 "$mainbook" 1 '题2長1，影疑勹四，按正推艹凵四，差' '待辨1 实差1'
    change_row 52 '艹勹疑' '中勹疑'
    check 疑数仍核头 "$mainbook" 1 '题9短9，影中勹疑，按正推艹勹四，差' '待辨1 实差1'
    change_row 35 '疑凵四' '艹凵四'
    check 只试补头 "$mainbook" 1 '合521 待辨1 实差0'
    change_row 52 '艹勹疑' '艹勹四'
    check 只试补号 "$mainbook" 1 '合521 待辨1 实差0'
    change_row 32 '四十六頁' '四十七頁'
    check 影页错序 "$mainbook" 2 '影页错序'
    change_row 10 '十徽按二散四相應' '十徽按一散三相應'
    check 题重 "$mainbook" 2 '琴字重题'
    change_row 33 '長 艹凵三' '長 艹凵三 艹凵三'
    check 栏多一格 "$mainbook" 2 '谱栏多格'
    change_row 35 '疑凵四' '凵四'
    check 缺部件 "$mainbook" 2 '谱字部件不足'
    change_row 52 '艹勹疑' '艹勹疑七七'
    check 多部件 "$mainbook" 2 '谱字部件过多'
    # 两处按推填入只是正控，绝不写回影录。
    sed -e '35s/疑凵四/艹凵四/' -e '52s/艹勹疑/艹勹四/' "$sample" > "$work/试本"
    check 两疑试补 "$mainbook" 0 '合522 待辨0 实差0' '书义与指法合1'
    head -n 30 "$sample" | cmp - "$here/../影本旁证/哈佛本第九册/046至050操缦十八题.txt"
)
check_hejie() (
    check 合节底稿 "$original" 1 '三册旁点240，点位同式30/30，书数1 影栏1 试排1 论字0' '三路同取22121221 第3组长6省兮/兮入短5 第5组长10省兮/兮入短8 第8组长16省兮/兮入短13' '对内七两界1，对外八两界1' '共试256式，留56式。只看旁点1式，只看清浊词1式，只看指字1式，交集1式'
    change_row 3017 '蓋昕省三聲者' '蓋所省三聲者'
    check 照影试所 "$work/试本" 0 '书数1 影栏1 试排1 论字1'
    change_row 3017 '昕省三聲者' '昕省二聲者'
    check 只改后一个三 "$work/试本" 2 '省三聲者'
    change_row 3017 '今或省去三聲' '今或省去二聲'
    check 省二失配 "$work/试本" 1 '论称16省2得14' '书中数度或圈点解释未合，停排'
    change_row 3001 '一章之間，細節有八' '一章之間，細節有七'
    check 细节少一 "$work/试本" 1 '章细节7' '书数0' '停排'
    change_row 1646 '合二段為一章，象太極' '合三段為一章，象太極'
    check 段改三 "$work/试本" 1 '内六3段一章' '书数0' '停排'
    change_row 1652 '每句字旁有點，即所謂細節' '每句字旁有點，即所謂總節'
    check 点误总节 "$work/试本" 1 '点为總節' '停排'
    change_row 1796 '正應〓正和正應' '正〓應正和正應'
    check 三字谱只移界 "$work/试本" 1 '交集1式' '对内七两界0，对外八两界1' '试排0'
    change_row 3001 '風清月朗聲，月朗聲' '風清月朗，聲月朗聲'
    check 别传只移逗 "$work/试本" 1 '交集1式' '对内七两界1，对外八两界0' '试排0'
    change_row 3001 '別傅譜雲『風清月朗聲' '別傅譜雲『風清月清聲'
    check 指字异义 "$work/试本" 1 '只看指字0式，交集0式'
    change_row 1794 '清兮，之水' '兮清，之水'
    check 词句调位 "$work/试本" 1 '合词对内七0' '影栏0 试排1'
    change_row 1796 '應〓正和' '應正和'
    check 句界脱一 "$work/试本" 2 '三字谱指名或两处〓'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 2 '點空點空點點' '點空點點空點'
    check 短栏移点不改总数 "$mainbook" 1 '组宽21221221 点1 词0 指0' '组宽22121221 点0 词1 指1' '三册旁点240' '交集0式'
    change_row 4 '之水清/之水清' '之水青/之水清'
    check 歌词易字 "$mainbook" 1 '另对序引及清浊词6/7' '只看旁点1式，只看清浊词0式，只看指字1式，交集0式'
    change_row 5 '水濁/之水濁' '水/濁之水濁'
    check 移留距 "$mainbook" 1 '三句留距3/4' '影栏0 试排1'
    change_row 7 '[纓足]' '[足纓]'
    check 异文易左右 "$mainbook" 1 '合词对内七0' '只看清浊词0式'
    change_row 7 '[纓足]' '[纓足'
    check 同栏缺括 "$mainbook" 2 '缺读'
    change_row 8 '應 點空' '應 空空'
    check 指字失点 "$mainbook" 1 '指字 16格7点' '三册旁点239' '只看旁点0式'
    change_row 9 '倡林鍾和 點空' '倡林鍾和 空點'
    check 双点互换 "$mainbook" 1 '圆有点方无点190/192' '三册旁点240，点位同式29/30' '影栏0 试排1'
    change_row 37 '林鍾和 圓黃' '林鍾和 方黃'
    check 印改不改点 "$mainbook" 1 '圆有点方无点191/192' '三册旁点240，点位同式30/30' '影栏0'
    change_row 20 '仲呂倡黃鍾和' '林鍾倡黃鍾和'
    check 瑟栏乱序 "$mainbook" 2 '仲呂倡黃鍾和'
    change_row 23 '點空點空點點' '點空點空點點點'
    check 十三字多格 "$mainbook" 2 '旁点格数不符'
    change_row 24 '二金 圈' '二金 无'
    check 无圈有点 "$mainbook" 1 '二金段首录无' '首圈11/12' '三册旁点240'
    change_row 33 '極 點空' '極 圈空'
    check 圈混进点 "$mainbook" 2 '圈'
    change_row 33 '志不可滿' '誌不可滿'
    check 志字改读 "$mainbook" 1 '六谱对旧录11/12' '影栏0 试排1'
    change_row 35 '助字云' '助詞云'
    check 改影论一字 "$mainbook" 2 '助字云界'
    change_row 68 '不可滿' '不可少'
    check 只动末谱 "$mainbook" 1 '六谱对旧录11/12' '影栏0'
    sed -n '37,49p' "$sample" > "$work/印栏"
    sed -n '11,23p' "$here/../影本旁证/瑟指对读.txt" | cmp - "$work/印栏"
    sed -n '51,68p' "$sample" | cmp - "$here/../影本旁证/哈佛本第九册/037操缦六谱.txt"
)
check_shengsui() (
    check 琴笙试奏 "$original" 0 '复引与同收之戒合1' '口段与随琴之戒合1' '長题16，一段16格齐撮0，两段琴止32，歌止32，歌弦同收。钟1磬17，节位合1' '短题13，一段13格齐撮3，两段琴止26，歌止26，歌弦同收。钟1磬14，节位合1' '短笙2口止26，段内断口0，笙随1'
    change_row 1646 '歌彼一聲，彈此二段' '歌彼一聲，彈此三段'
    check 内六三段 "$work/试本" 1 '内六歌1声弹3段' '歌弦书义未合，停试'
    change_row 3001 '二段既盡，一字方終' '二段既盡，二字方終'
    check 歌两字收 "$work/试本" 1 '同收之戒合0' '歌弦书义未合，停试'
    change_row 3001 '勿令弦聲先終' '許令弦聲先終'
    check 容弦先终 "$work/试本" 1 '同收之戒合0'
    change_row 3001 '後段第一聲擊玉磬' '後段第二聲擊玉磬'
    check 改书磬位 "$work/试本" 1 '后段第2声磬' '停试'
    change_row 3053 '笙吹出一口氣' '笙吹出二口氣'
    check 吹两口随一段 "$work/试本" 1 '吹2口随琴1段' '笙琴书义未合，停试'
    change_row 3053 '亦彈操縵一段' '亦彈操縵二段'
    check 吸一口随两段 "$work/试本" 1 '吸1口随琴2段' '停试'
    change_row 3053 '亦不許忽吹忽吸' '亦可許忽吹忽吸'
    check 随琴之戒反义 "$work/试本" 1 '口段与随琴之戒合0' '停试'
    change_row 3053 '亦彈操縵一段' '亦彈操縵某段'
    check 失吸段 "$work/试本" 2 '某'
    change_row 3053 '十三字者，弦聲有間斷' '十二字者，弦聲有間斷'
    check 只变短题 "$work/试本" 1 '短题12，一段13格齐撮3' '笙随1，谱合0'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 2 '吹十三 吸十三' '吹十二 吸十四'
    check 早换一格 "$mainbook" 1 '短第2口吸，琴格13至26，齐段0' '短笙2口止26，段内断口1，笙随0' '歌止26，歌弦同收'
    change_row 1 '吹十六 吸十六' '吹十七 吸十五'
    check 迟换一格 "$mainbook" 1 '長第1口吹，琴格1至17，齐段0' '長笙2口止32，段内断口1，笙随0'
    change_row 1 '吹十六' '吹八 吹八'
    check 同向断口 "$mainbook" 1 '長第2口吹，琴格9至16' '長笙3口止32，段内断口1，笙随0'
    change_row 2 '吸十三' '吸六 吹七'
    check 段中忽吸忽吹 "$mainbook" 1 '短第3口吹，琴格20至26' '短笙3口止26，段内断口1，笙随0'
    change_row 1 '吹十六 吸十六' '吹三十二'
    check 一口跨两段 "$mainbook" 1 '長笙1口止32，段内断口0，笙随0'
    change_row 2 '吸十三' '吸十二'
    check 笙口短一格 "$mainbook" 1 '短笙2口止25' '笙随0'
    change_row 1 '歌三十二' '歌三十一'
    check 歌声先尽 "$mainbook" 1 '歌止31，歌先尽' '笙随1'
    change_row 2 '歌二十六' '歌二十七'
    check 弦声先终 "$mainbook" 1 '歌止27，弦先终' '短笙2口止26，段内断口0，笙随1'
    change_row 2 '磬十四' '磬十三'
    check 磬落前段末 "$mainbook" 1 '钟1磬13，节位合0'
    change_row 1 '鍾一' '鍾二'
    check 钟迟一声 "$mainbook" 1 '钟2磬17，节位合0'
    change_row 1 '吹十六 吸十六' '吸十六 吹十六'
    check 先吸后吹 "$mainbook" 0 '長第1口吸，琴格1至16，齐段1' '長第2口吹，琴格17至32，齐段1'
    change_row 2 '吹十三 吸十三' '吹十三 吹十三'
    check 不定起向与交替 "$mainbook" 0 '短第2口吹，琴格14至26，齐段1'
    change_row 2 '吸十三' '吸零'
    check 空口 "$mainbook" 2 '零'
    change_row 1 '吹十六' '停十六'
    check 口向未识 "$mainbook" 2 '口向须吹或吸'
    change_row 2 '短 歌' '長 歌'
    check 误记两长 "$mainbook" 2 '短 歌'
    cat "$sample" "$sample" > "$work/试本"
    check 多两式 "$mainbook" 2 '多记一式'
)
check_mojian() (
    check 影经分核 "$original" 1 '图说12枚' '暗合9' '图文合1' '单答6、末段并答4' '月序与课次合12/12' '简5格8，章4句2，经籩 影邊' '第5章第2句五字「君子有孝子」' '诗129字加8圈加题7字=144。版面1，字合128/129'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 6 '邊豆' '籩豆'
    check 仅试经字 "$mainbook" 0 '版面1，字合129/129'
    cp "$work/试本" "$work/试经字"
    original="$work/试经字"
    change_row 6 '告○其' '告其○'
    check 圈挪一格 "$mainbook" 1 '章界合6/8' '版面0'
    change_row 13 '四句' '五句'
    check 题记改句 "$mainbook" 1 '章句合8/8' '版面0，字合129/129'
    change_row 70 '有孝子' '孝子'
    check 经脱一字 "$mainbook" 1 '章界合7/8' '经16字影17字' '诗128字加8圈加题7字=143'
    change_row 2 '以酒' '酒'
    check 断简 "$mainbook" 2 '简2有12格，首简11格'
    change_row 13 '○既醉' '〇既醉'
    check 圈误作零 "$mainbook" 2 '缺读「○」'
    change_row 15 '孔長二分' '孔長三分'
    check 孔长误 "$mainbook" 1 '孔长3分' '图文合0'
    change_row 18 '二六編聯' '三四編聯'
    check 等积异文 "$mainbook" 1 '再引3×4联12' '图文合0'
    change_row 36 '其制長二尺' '其制長二尺四寸'
    check 误并两说 "$mainbook" 1 '五答别引长240分' '图文合0'
    change_row 37 '十二簡' '十三簡'
    check 奇简留余 "$mainbook" 1 '全数折半商6余1，图文合0'
    change_row 38 '長尺四寸' '長尺二寸'
    check 误同竹木 "$mainbook" 1 '木30×120分' '图文合0'
    change_row 38 '凡六枚' '凡七枚'
    check 木版多一 "$mainbook" 1 '共7枚' '图文合0'
    change_row 25 '五問' '六問'
    check 问次重 "$mainbook" 1 '顺次合9/10' '题答合0'
    change_row 40 '第八' '第九'
    check 合答错标 "$mainbook" 1 '顺次合10/10' '题答合0'
    change_row 33 '每通暗合舂牘三聲' '每通暗合舂牘四聲'
    check 暗合异 "$mainbook" 1 '暗合12' '数合0'
    change_row 35 '右手重擊' '右手輕擊'
    check 搏拊失轻重 "$mainbook" 1 '题答合0'
    change_row 43 '【兼歌】' ''
    check 漏兼歌 "$mainbook" 1 '学10（兼歌1）' '月序与课次合11/12'
    change_row 52 '十一月' '十月'
    check 月次重 "$mainbook" 1 '月序与课次合11/12'
    change_row 50 '□' '篴'
    check 疑字不擅补 "$mainbook" 1 '月序与课次合11/12'
    change_row 54 '卷之九' '卷之十'
    check 失卷界 "$mainbook" 2 '缺读'
    original=$mainbook
    chart_sample="$work/试经字"
    change_row 2270 '二六編聯' '三四編聯'
    check 底稿编联误 "$work/试本" 1 '编联3×4得12 有差' '图文合1'
    change_row 2286 '播跳三通' '播跳二通'
    check 底稿改通 "$work/试本" 1 '底稿播跳2通' '数合0'
)
check_qipin() (
    check 七品底稿 "$original" 1 '铭与字注 精义有差 晋书有差 隋书有差 新书有差 始平与两志合' '晋减本铭1/5分' '实计80对82 差-2' '实计79对82 差-3'
    change_row 2426 '』銘八十二字' '』銘八十字'
    check 只调本注 "$work/试本" 1 '实计80对80 差0' '铭与字注 精义合 晋书有差'
    change_row 2426 '五曰銅斛，六曰古錢' '五曰古錢，六曰銅斛'
    check 器序互换 "$work/试本" 1 '第5 古錢 同' '同序5/7'
    change_row 2426 '五曰銅斛' '五曰古錢'
    check 器重 "$work/试本" 2 '器重'
    change_row 2426 '所校古法有七品' '所校古法有六品'
    check 品数少一 "$work/试本" 1 '载6品 同序7/7'
    change_row 2426 '長四分半' '長五分半'
    check 本铭增分 "$work/试本" 1 '今尺长11/2分' '晋减本铭-4/5分'
    change_row 2426 '姑洗微強' '姑洗微弱'
    check 姑洗反弱 "$work/试本" 1 '第1 姑洗玉律 弱' '同5强0弱2'
    change_row 2426 '西京望臬微弱' '西京望臬微強'
    check 望臬反强 "$work/试本" 1 '第3 西京銅望臬 強' '同5强2弱0'
    change_row 2426 '一日姑洗玉律' '一曰姑洗玉律'
    check 日作曰 "$work/试本" 1 '精义原字 有品 一曰'
    change_row 2426 '晉泰始十年' '晉泰始九年'
    check 铭年改九 "$work/试本" 1 '精义 泰始9年' '实计80对82'
    change_row 2428 '惟夾鍾有題刻' '惟姑洗有題刻'
    check 题改姑洗 "$work/试本" 1 '题姑洗 舍夾鍾' '留样有差'
    change_row 2428 '古玉律八枚' '古玉律七枚'
    check 玉律七枚 "$work/试本" 1 '辨疑 玉律7枚' '留样有差'
    change_row 2426 '果長勖尺四分' '果長勖尺五分'
    check 始平本异 "$work/试本" 1 '精义5分 晋书4分' '始平与两志有差'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 6 '銘八十二字' '銘七十九字'
    check 晋注七九 "$mainbook" 1 '精义有差 晋书合 隋书有差'
    change_row 5 '其與此' '其餘與此'
    check 晋铭增餘 "$mainbook" 1 '晋书原字 有品 一曰 姑洗微彊 西京微弱 有餘' '实计80对82'
    change_row 8 '果長勖尺四分' '果長勖尺五分'
    check 始平晋异 "$mainbook" 1 '精义4分 晋书5分' '始平与两志有差'
    change_row 10 '四分七氂' '四分八氂'
    check 晋杜多氂 "$mainbook" 1 '晋24/5分 隋47/10分 晋减本铭3/10分' '始平与两志有差'
    change_row 10 '四分七氂' '四分十氂'
    check 氂满分 "$mainbook" 2 '氂满分'
    change_row 18 '四分七氂' '四分六氂'
    check 隋杜少氂 "$mainbook" 1 '晋47/10分 隋23/5分' '始平与两志有差'
    change_row 16 '其餘與此' '其與此'
    check 隋铭去餘 "$mainbook" 1 '隋书原字 有品 一曰 姑洗微強 西京微弱 无餘'
    change_row 20 '有七一曰' '有七品一曰'
    check 新书补品 "$mainbook" 1 '新书原字 有品 一曰' '实计80对82'
    change_row 6 '銘八十二字' '銘七十九字'
    cp "$work/试本" "$work/晋注"
    original="$work/晋注"
    change_row 16 '銘八十二字' '銘八十字'
    cp "$work/试本" "$work/晋隋注"
    original="$work/晋隋注"
    change_row 20 '銘八十二字' '銘七十九字'
    cp "$work/试本" "$work/三注"
    chart_sample="$work/三注"
    original="$mainbook"
    change '』銘八十二字。此尺者，勖新尺也。' '』銘八十字。此尺者，勖新尺也。'
    check 四注同实 "$work/试本" 0 '铭与字注 精义合 晋书合 隋书合 新书合 始平与两志合'
)
check_lvcha() (
    check 律差底稿 "$original" 0 '内外互核20/20' '蔡减冷(5,6)律' '两说差2' '金减通考1' '异引留样合 高下分歧待校'
    change_row 1554 '黃鍾聲中夾鍾' '黃鍾聲中姑洗'
    check 内五换名 "$work/试本" 1 '内五蔡氏应律 4对3 有差'
    change_row 1554 '蓋四家比古律高三律' '蓋四家比古律低三律'
    check 内五蔡反低 "$work/试本" 1 '内五蔡氏应律 3对-3 有差' '内外蔡氏 -3对3 有差'
    change_row 1556 '無射倍律' '無射正律'
    check 内五无射换正 "$work/试本" 1 '内五李照倍律 10对-2 有差'
    change_row 1556 '無射倍律' '無射重律'
    check 内五倍字错 "$work/试本" 2 '無射重'
    change_row 1558 '南呂倍律微高' '南呂倍律微低'
    check 微高反低 "$work/试本" 1 '蔡减冷(6,7)律' '合0/2'
    change_row 1558 '南呂倍律微高' '南呂倍律'
    check 去微成整 "$work/试本" 1 '蔡减冷整6律' '合0/2'
    change_row 1558 '低三律' '低四律'
    check 冷载低四 "$work/试本" 1 '冷谦载-4 具名-3微高' '合2/2'
    change_row 2430 '蔡氏黃鍾應古律之夾鍾' '蔡氏黃鍾應古律之姑洗'
    check 外蔡换名 "$work/试本" 1 '外一蔡氏应律 4对3 有差' '蔡减冷(6,7)律'
    change_row 2430 '實高三律雲' '實高四律雲'
    check 外蔡改数 "$work/试本" 1 '外一蔡氏应律 3对4 有差'
    change_row 2438 '視古樂高五律' '視古樂高三律'
    check 李引王改三 "$work/试本" 1 '李引击一 5对3 有差' '两说差0'
    change_row 2438 '視禁坊胡部樂高二律' '視禁坊胡部樂高三律'
    check 禁坊独改 "$work/试本" 1 '内外互核20/20' '禁坊胡部另载3' '异引留样有差'
    change_row 2438 '擊黃鍾才應仲呂' '擊黃鍾才應姑洗'
    check 击一换名 "$work/试本" 1 '李引击一 4对5 有差' '李引击二 5对5 合'
    change_row 2438 '擊夾鍾才應夷則' '擊夾鍾才應林鍾'
    check 击二换名 "$work/试本" 1 '李引击二 4对5 有差'
    change_row 2438 '乃下太常四律' '乃下太常三律'
    check 通考改三 "$work/试本" 1 '太常两引 -3对-4 有差' '金减通考0'
    change_row 2442 '中無射倍聲' '中無射正聲'
    check 玉海去倍 "$work/试本" 1 '玉海歌韵 10对-2 有差'
    change_row 2442 '照新樂比舊樂下三律' '照新樂比舊樂下四律'
    check 旧乐独改 "$work/试本" 1 '旧乐另述减铜 -4对-3 有差' '太常两引 -4对-4 合'
    change_row 2452 '乃下太常四律' '乃下太常三律'
    check 通考复引独改 "$work/试本" 1 '通考-4 复引-3 金志-3' '异引留样有差'
    change_row 2452 '果差五律' '果差六律'
    check 蔡李改六 "$work/试本" 1 '蔡李第一对 5对6 有差' '蔡李第二对 5对6 有差' '同以古律求蔡李差 5对6 有差' '内外互核17/20'
    change_row 2452 '蔡之夾鍾，李之夷則' '蔡之夾鍾，李之南呂'
    check 蔡李二换名 "$work/试本" 1 '蔡李第二对 6对5 有差'
    change_row 2452 '樸之樂比古樂高三律' '樸之樂比古樂高四律'
    check 王高四 "$work/试本" 1 '王朴应古 3对4 有差' '王朴还古 1对0 有差'
    change_row 2452 '古無射之倍聲' '古無射倍聲'
    check 李之倍通读 "$work/试本" 0 '李照应古倍声 -2对-2 合' '内外互核20/20'
    change_row 2452 '比樸下一律' '比樸下二律'
    check 和岘再低 "$work/试本" 1 '从王朴折和岘 1对2 有差' '太常依和岘 -3对-4 有差' '和对王 金志-1 朱按-2'
    change_row 2452 '照律比太常下四律' '照律比太常下三律'
    check 太常按语异 "$work/试本" 1 '太常两引 -4对-3 有差' '太常依和岘 -4对-3 有差'
    change_row 2452 '樸以夾鍾為黃鍾' '樸以姑洗為黃鍾'
    check 王改名误 "$work/试本" 1 '王朴改名反读 4对3 有差'
    change_row 2452 '若下樸三律' '若下樸四律'
    check 还古过一 "$work/试本" 1 '王朴还古 -1对0 有差'
    change_row 2454 '取聲下王樸一律' '取聲下王樸二律'
    check 金志和异 "$work/试本" 1 '和对王 金志-2 朱按-1' '异引留样有差'
    change_row 2454 '遂下太常樂三律' '遂下太常樂四律'
    check 金志从通考 "$work/试本" 1 '金志-4 金减通考0' '异引留样有差'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change_row 22 '蔡元定下五律餘' '蔡元定下六律餘'
    check 影下改六 "$mainbook" 1 '影下6余 高5余 合1/2'
    change_row 22 '比謙高五律餘' '比謙高四律餘'
    check 影高改四 "$mainbook" 1 '影下5余 高4余 合1/2'
    change_row 22 '高五律餘' '高五律'
    check 影高去余 "$mainbook" 2 '缺读'
)
check_siyin() (
    check 丝音底稿 "$original" 0 '瑟铭合 三尺合 依筝合 中弦合 四礼合 五事合' '弃余8908 舍余8909 刊8908'
    change '大琴小琴皆止七弦' '大琴小琴皆止八弦'
    check 琴数 "$work/试本" 1 '总序琴8瑟25' '瑟铭有差'
    change '弦大衍之五十兮' '弦大衍之五十一兮'
    check 半折有余 "$work/试本" 1 '51半折商25余1/2' '瑟铭有差'
    change '必五五而乃定兮' '必五六而乃定兮'
    check 五五变五六 "$work/试本" 1 '5×6得30' '瑟铭有差'
    change '弦二十有五兮，旋宮具也' '弦二十有六兮，旋宮具也'
    check 铭文复载 "$work/试本" 1 '复载26' '瑟铭有差'
    change '中者，以太簇正律之管' '中者，以太蔟正律之管'
    check 等名异写 "$work/试本" 0 '中尺太蔟对太蔟' '三尺合'
    change '小者，以姑洗正律之管' '小者，以黃鍾正律之管'
    check 大小换律 "$work/试本" 1 '小尺引黃鍾，实序0 应序4' '三尺有差'
    change '太蔟長八寸九分○八毫夾鍾長八寸四分○八毫姑洗長七寸九分三厘七毫三分' '太蔟長八寸九分一厘八毫夾鍾長八寸四分○八毫姑洗長七寸九分三厘七毫三分'
    check 太蔟厘位入一 "$work/试本" 1 '刊8918 刊减商10 有差' '三尺有差'
    change '太蔟長八寸九分○八毫夾鍾長八寸四分○八毫姑洗長七寸九分三厘七毫三分' '太蔟長八寸九分○九毫夾鍾長八寸四分○八毫姑洗長七寸九分三厘七毫三分'
    check 太蔟进毫 "$work/试本" 1 '弃余8908 舍余8909 刊8909 刊减商1 有差' '三尺有差'
    change '黃鍾長一尺【用夏尺造，依新法算。】' '黃鍾長二尺【用夏尺造，依新法算。】'
    check 大尺管数 "$work/试本" 1 '刊20000 刊减商10000 有差' '三尺有差'
    change '姑洗長七寸九分三厘七毫三分' '姑洗長七寸九分三厘六毫三分'
    check 小尺降毫 "$work/试本" 1 '刊7936 刊减商-1 有差' '三尺有差'
    change '太蔟之率八億九千○八十九萬八千七百一十八夾鍾' '太蔟之率八億九千○九十九萬八千七百一十八夾鍾'
    check 太蔟亿率进毫 "$work/试本" 1 '商8909余98718/100000夏毫' '三尺有差'
    change '太蔟之率八億九千○八十九萬八千七百一十八夾鍾' '太蔟之率八億九千○八十五萬○○○○夾鍾'
    check 太蔟半毫 "$work/试本" 0 '商8908余50000/100000夏毫，弃余8908 舍余8909' '三尺合'
    change '太蔟之率八億九千○八十九萬八千七百一十八夾鍾' '太蔟之率八億九千○八十四萬九千九百九十九夾鍾'
    check 太蔟近半 "$work/试本" 0 '商8908余49999/100000夏毫，弃余8908 舍余8908' '三尺合'
    change '長短高低，比箏加半倍' '長短高低，比箏加一倍'
    check 筝样长高 "$work/试本" 1 '依筝加长高一倍，得2/1' '依筝有差'
    change '首尾廣狹，比箏加一倍' '首尾廣狹，比箏加半倍'
    check 筝样首尾 "$work/试本" 1 '加首尾宽半倍，得3/2' '依筝有差'
    change '或問，瑟長八尺一寸' '或問，瑟長七尺一寸'
    check 问句换尺 "$work/试本" 1 '问7尺1寸' '依筝有差'
    change '頌瑟，長七尺二寸' '頌瑟，長七尺三寸'
    check 颂瑟颠寸 "$work/试本" 1 '外八引通典7尺3寸25弦' '依筝有差'
    change '分內外各十二弦以應' '分內外各十一弦以應'
    check 两侧改数 "$work/试本" 1 '两侧各11与复载12' '中弦有差'
    change '黃清第十三弦黃鍾清聲' '黃清第十四弦黃鍾清聲'
    check 内七弦位 "$work/试本" 1 '内七黄中1 黄清14 小黄清25' '中弦有差'
    change '第十三弦黃鍾清應。其按習' '第十二弦黃鍾清應。其按習'
    check 内九双弹 "$work/试本" 1 '配1、12，明指第13' '中弦有差'
    change '第十三弦黃鍾清聲，即中弦也' '第十一弦黃鍾清聲，即中弦也'
    check 外八通考 "$work/试本" 1 '外八通考引1、11' '中弦有差'
    change '其第二十五弦，《文獻通考》雖不言之' '其第二十四弦，《文獻通考》雖不言之'
    check 外八续说 "$work/试本" 1 '朱续第24' '中弦有差'
    change '又吹合字，定第十三弦，即是中間黃弦' '又吹合字，定第十四弦，即是中間黃弦'
    check 笙定中弦 "$work/试本" 1 '笙定瑟1、14、25' '中弦有差'
    change '瑟先。相者二人，皆左何瑟' '瑟先。相者三人，皆左何瑟'
    check 乡饮相者 "$work/试本" 1 '相者3 有差' '四礼有差'
    change '其西。工四人，二瑟，瑟先' '其西。工四人，三瑟，瑟先'
    check 乡射多瑟 "$work/试本" 1 '乡射 工4瑟3，差1' '四礼有差'
    change '小臣納工，工四人，二瑟。小臣左何瑟' '小臣納工，工五人，三瑟。小臣左何瑟'
    check 燕工与瑟同增 "$work/试本" 1 '燕礼 工5瑟3，差2' '四礼有差'
    change '小臣納工，工六人，四瑟' '小臣納工，工五人，四瑟'
    check 大射换工数 "$work/试本" 1 '大射 工5瑟4，差1' '四礼有差'
    change '若工六人，則四人彈瑟，用瑟四張' '若工六人，則四人彈瑟，用瑟三張'
    check 朱解张数 "$work/试本" 1 '朱解工6弹4张3随歌2' '四礼有差'
    change '以上三條證瑟體輕' '以上二條證瑟體輕'
    check 五事轻证 "$work/试本" 1 '轻2 无架1 无架兼坐鼓1，共4' '五事有差'
    change '小者，以姑洗正律之管' '小者，以姑姑正律之管'
    check 未识律名 "$work/试本" 2 '瑟谱缺读「姑姑」' '缺读'
    change '仲中隔八下生黃清【勾仲擘黃）。】黃清隔八下生林清' '仲中隔八下生黃清【勾仲擘黃）。】黃清隔八下生南清'
    check 失清弦相生 "$work/试本" 2 '仲中隔八下生黃清' '缺读'
    change '今之士庶學瑟，隻用冰弦可也。' '今之士庶學瑟。'
    check 移去朱弦议 "$work/试本" 2 '今之士庶學瑟' '缺读'
    change '太蔟長八寸九分○八毫夾鍾長八寸四分○八毫姑洗長七寸九分三厘七毫仲呂' '太蔟長八寸九分○九毫夾鍾長八寸四分○八毫姑洗長七寸九分三厘七毫仲呂'
    check 卷八同句不串 "$work/试本" 0 '舍余8909 刊8908' '三尺合'
    change '以上三條證瑟體輕，是故荷執取舍利便。】四、《曲禮》：「琴瑟在前，坐而遷之，戒勿越。」【以上一條證瑟無架' '以上二條證瑟體輕，是故荷執取舍利便。】四、《曲禮》：「琴瑟在前，坐而遷之，戒勿越。」【以上二條證瑟無架'
    check 五事同总异分 "$work/试本" 1 '轻2 无架2 无架兼坐鼓1，共5' '五事有差'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change '廣一尺八寸二十七絃音' '廣一尺八寸二十六絃音'
    check 大瑟弦数 "$mainbook" 1 '尔雅注大瑟8尺1寸26弦' '依筝有差'
    change '常用者十九絃' '常用者十八絃'
    check 礼图常弦 "$mainbook" 1 '常18加番4得22' '依筝有差'
    change '常用者十九絃其餘四絃' '常用者十八絃其餘五絃'
    check 同数换番 "$mainbook" 1 '常18加番5得23' '依筝有差'
    change '廣尺八寸二十五絃' '廣尺八寸二十四絃'
    check 颂瑟弦数 "$mainbook" 1 '礼图颂瑟7尺2寸24弦' '依筝有差'
    change '作五十絃黄帝' '作五十二絃黄帝'
    check 世本古弦 "$mainbook" 1 '疏引世本52至25' '瑟铭有差'
)
check_rongshu() (
    check 容黍底稿 "$original" 0 '法马合5/5' '卷三径求幂4/4' '耳折4龠合' '面幂3/3 实积3/3' '倍律留全数后截3928371006591930' '两次整码差2' '半律比例推容 1/4龠 300黍'
    change_row 370 '通長二尺' '通長一尺'
    check 倍管题长 "$work/试本" 1 '对卷二长容重2/3' '通长0/3 面幂3/3 实积3/3'
    change_row 370 '容黍二合' '容黍一合'
    check 倍容折半 "$work/试本" 1 '倍量衡2400与4800' '倍8 正4 半推2余0/8' '面幂1/3 实积1/3'
    change_row 370 '容黍二合' '容黍三合'
    check 倍容改三 "$work/试本" 1 '倍24 正4 半推0余16/24' '半律未落整份，停在商余'
    change_row 370 '稱重二兩' '稱重一兩'
    check 倍重减半 "$work/试本" 1 '倍量衡4800与2400' '对卷二长容重2/3'
    change_row 370 '隻容半合' '隻容一合'
    check 正容倍写 "$work/试本" 1 '正量衡2400与1200' '倍16 正8 半推4' '面幂1/3 实积1/3'
    change_row 370 '隻重半兩' '隻重一兩'
    check 正重倍写 "$work/试本" 1 '正量衡1200与2400' '法马合4/5'
    change_row 372 '通長二尺' '通長一尺'
    check 倍长表 "$work/试本" 1 '长100分合0' '通长2/3 面幂2/3 实积3/3'
    change_row 386 '通長一尺' '通長二尺'
    check 正长表 "$work/试本" 1 '长200分合0' '通长2/3 面幂2/3 实积3/3'
    change_row 410 '通長五寸' '通長六寸'
    check 半长表 "$work/试本" 1 '长60分合0' '通长2/3 面幂2/3 实积3/3'
    change_row 740 '內徑五分' '內徑六分'
    check 径求幂首 "$work/试本" 1 '卷三径求幂3/4' '耳折4龠合'
    change_row 740 '自乘得二十五分' '自乘得二十六分'
    check 径初方 "$work/试本" 1 '卷三径求幂3/4'
    change_row 740 '自乘得六百二十五分' '自乘得六百二十四分'
    check 径再方 "$work/试本" 1 '卷三径求幂3/4'
    change_row 740 '得六萬二千五百分' '得六萬二千六百分'
    check 乘后改数 "$work/试本" 1 '卷三径求幂3/4'
    change_row 740 '以一百乘之' '以一百一十乘之'
    check 幂乘数 "$work/试本" 1 '卷三径求幂3/4' '耳折4龠有差'
    change_row 740 '一百六十二除之' '一百六十三除之'
    check 幂除数 "$work/试本" 1 '管积方2500000000/163' '耳折4龠有差'
    change_row 750 '五十五絲○三忽' '五十五絲○四忽'
    check 倍幂加一 "$work/试本" 1 '幂码1964185504界有差' '面幂2/3 实积3/3'
    change_row 772 '二十七絲五十一忽' '二十七絲五十忽'
    check 正幂减一 "$work/试本" 1 '幂码982092750界有差' '面幂2/3 实积3/3'
    change_row 796 '六十三絲七十五忽' '六十三絲七十六忽'
    check 半幂取近 "$work/试本" 1 '幂码491046376界有差' '面幂2/3 实积3/3'
    change_row 822 '九百三十忽○為實' '九百三十一忽為實'
    check 倍积改取近 "$work/试本" 1 '积码3928371006591931界有差' '实积2/3'
    change_row 822 '九百三十忽○為實' '九百二十八忽為實'
    check 倍积先截 "$work/试本" 1 '积码3928371006591928界有差' '两次整码差2'
    change_row 846 '九百八十二忽為實' '九百八十三忽為實'
    check 正积加一 "$work/试本" 1 '积码982092751647983界有差' '两次整码差-2'
    change_row 870 '九百九十五忽為實' '九百九十六忽為實'
    check 半积取近 "$work/试本" 1 '积码245523187911996界有差' '实积2/3'
    change_row 1966 '其於度量衡也，通長二尺' '其於度量衡也，通長一尺'
    check 夏籥题长 "$work/试本" 1 '夏籥长100分径5分' '对卷二长容重2/3' '耳折4龠有差'
    change_row 1966 '容黍二合' '容黍三合'
    check 夏籥题容 "$work/试本" 1 '对卷二长容重2/3' '耳折6龠有差'
    change_row 1966 '稱重二兩' '稱重一兩'
    check 夏籥题重 "$work/试本" 1 '对卷二长容重2/3' '耳折4龠合'
    change_row 1966 '內徑五分，外徑' '內徑四分，外徑'
    check 夏籥内径 "$work/试本" 1 '对卷二长容重3/3' '卷三径求幂0/4' '耳折4龠有差'
    change_row 2340 '其耳容二十龠' '其耳容二十一龠'
    check 耳容多一 "$work/试本" 1 '耳容21龠' '两载与耳合0' '面幂0/3 实积0/3'
    change_row 2340 '一萬九千六百四十一分有奇' '一萬九千六百四十二分有奇'
    check 耳整升数 "$work/试本" 1 '两载与耳合0' '实积3/3'
    change_row 2340 '千二百粒' '千三百粒'
    check 一龠误黍 "$work/试本" 1 '半合1300黍 半两1200黍' '法马合2/5' '325黍余0/4'
    change_row 2340 '九百八十二分有奇' '九百八十一分有奇'
    check 一龠误整 "$work/试本" 1 '两载与耳合0' '实积3/3'
    change_row 2346 '六微九纖半' '六微九纖'
    check 半纤不带 "$work/试本" 1 '两载与耳合0'
    change_row 2346 '以深四寸' '以深三寸'
    check 深度少寸 "$work/试本" 1 '耳 深30分' '两载与耳合0' '面幂0/3 实积0/3'
    change_row 2346 '四十一分有奇' '四十二分有奇'
    check 积整末字 "$work/试本" 1 '两载与耳合0' '面幂3/3 实积3/3'
    change_row 2348 '一升乃二十龠' '一升乃二十一龠'
    check 耳龠复引 "$work/试本" 1 '两载与耳合0' '实积3/3'
    change_row 2348 '以二十龠為法' '以十九龠為法'
    check 耳龠置法 "$work/试本" 1 '两载与耳合0'
    change_row 2348 '置耳之積一萬九千六百四十一分' '置耳之積一萬九千六百四十分'
    check 耳龠置实 "$work/试本" 1 '两载与耳合0'
    change_row 2348 '九百八十二分有奇' '九百八十三分有奇'
    check 耳龠刊得 "$work/试本" 1 '两载与耳合0'
    change_row 2382 '千二百黍' '千一百黍'
    check 半两改粒 "$work/试本" 1 '半合1200黍 半两1100黍' '法马合2/5'
    change_row 2382 '一兩：兩龠' '一兩：三龠'
    check 一两改龠 "$work/试本" 1 '一两3龠 二两4龠' '法马合3/5'
    change_row 2382 '二兩：四龠' '二兩：五龠'
    check 二两改龠 "$work/试本" 1 '一两2龠 二两5龠' '法马合3/5'
    change_row 370 '隻容半合' '隻容合'
    check 正容佚字 "$work/试本" 2 '缺读'
    change_row 750 '五十五絲○三忽' '五十五絲三忽'
    check 面幂失圈 "$work/试本" 2 '缺读'
    change_row 822 '○○六毫' '○六毫'
    check 实积失圈 "$work/试本" 2 '缺读'
    change_row 2340 '千二百粒' '一千二百粒'
    check 律龠千前明一 "$work/试本" 0 '半合1200黍 半两1200黍' '法马合5/5'
    change_row 2382 '千二百黍' '一千二百黍'
    check 法马千前明一 "$work/试本" 0 '半合1200黍 半两1200黍' '法马合5/5'
    change_row 2340 '千二百粒' '千五百粒'
    check 千五百不漏 "$work/试本" 1 '半合1500黍 半两1200黍' '法马合2/5' '375黍余0/4'
    change_row 2340 '千二百粒' '千百粒'
    check 省首缺百位 "$work/试本" 2 '缺读'
)
check_jialiang() (
    check 嘉量底稿 "$original" 0 '卷十龠积逐位开方 982.092751647982立方分' '腹合 臀合 耳合 鬴比合 豆比合 龠界合 总表合 分容合、合、合'
    change '得弦一尺四寸一分四釐二毫' '得弦一尺四寸一分四厘二毫'
    check 釐厘同位 "$work/试本" 0 '腹合 臀合 耳合'
    change '勾十寸，自乘得一百寸；股十寸' '勾九寸，自乘得一百寸；股十寸'
    check 鬴勾独改 "$work/试本" 1 '勾90 股100 径方18100' '鬴比有差'
    change '股十寸，自乘得一百寸，相並' '股十寸，自乘得一百零一寸，相並'
    check 鬴股方 "$work/试本" 2 '缺读'
    change '相並共得二百寸。開方' '相並共得三百寸。開方'
    check 鬴并方 "$work/试本" 1 '腹有差' '鬴比合'
    change '一絲三忽五微六纖，即鬴' '一絲三忽五微七纖，即鬴'
    check 鬴径末纤 "$work/试本" 1 '刊141421357 有差'
    change '假如方面九寸，則圓周四十寸' '假如方面八寸，則圓周四十寸'
    check 率例误写 "$work/试本" 1 '例周方40/8 率40/9 乘归40/9 有差'
    change '今鬴容方一尺，四十乘之，得四十尺' '今鬴容方一尺，四十乘之，得三十九尺'
    check 周实少尺 "$work/试本" 1 '乘归40/9 有差'
    change '四忽四微四纖，即鬴' '四忽四微五纖，即鬴'
    check 鬴周末纤 "$work/试本" 1 '舍余444444444 刊444444445 有差'
    change '為鬴之面冪。以深一尺' '為鬴之面冪。以深九寸'
    check 鬴深独改 "$work/试本" 1 '鬴 深90分' '鬴对豆 未截两积之比对20 有差'
    change '七寸○分七厘一毫○絲六忽七微八纖，即臀' '七寸七厘一毫○絲六忽七微八纖，即臀'
    check 臀缺占位 "$work/试本" 2 '缺读'
    change '七寸○分七厘一毫○絲六忽七微八纖，即臀' '七寸一分七厘一毫○絲六忽七微八纖，即臀'
    check 臀空位进一 "$work/试本" 1 '容方圈1' '臀有差'
    change '六忽七微八纖，即臀' '六忽七微八纖半，即臀'
    check 臀添半 "$work/试本" 1 '带半1 有差'
    change '一百寸，折半得五十寸為實，開方' '一百寸，折半得五十一寸為實，開方'
    check 臀折半 "$work/试本" 1 '折载51000' '臀有差'
    change '二丈八尺二寸八分四厘二毫七絲一忽二微' '一丈八尺二寸八分四厘二毫七絲一忽二微'
    check 臀周实丈 "$work/试本" 1 '刊182842712' '臀有差'
    change '七絲一忽二微，九歸，得三尺' '七絲一忽二微，八歸，得三尺'
    check 臀归法 "$work/试本" 1 '鬴比有差 豆比有差'
    change '得四，是知一豆乃四升矣' '得四，是知一豆乃五升矣'
    check 豆比复述 "$work/试本" 1 '豆对升 未截两积之比对4 合' '豆比有差'
    change '二寸五分。斜求方術：二寸五分自乘' '二寸五分。斜求方術：二寸四分自乘'
    check 耳径复置 "$work/试本" 1 '耳 径25分 置24' '豆比有差'
    change '自乘得六寸二分五厘，折半' '自乘得六寸二分六厘，折半'
    check 耳平方 "$work/试本" 1 '方载6260' '耳有差'
    change '七絲六忽六微九纖半，即耳' '七絲六忽六微九纖，即耳'
    check 耳去半纤 "$work/试本" 1 '刊17677669 带半0 有差' '留半70710678微 去半70710676微'
    change '七尺○寸七分一厘○毫六絲七忽八微，九歸' '七尺○寸七分一厘○毫六絲七忽六微，九歸'
    check 耳周实少二微 "$work/试本" 1 '留半70710678微 去半70710676微 对刊70710676微' '耳有差'
    change '七尺○寸七分一厘○毫六絲七忽八微，九歸' '七尺○七分一厘○毫六絲七忽八微，九歸'
    check 耳周实缺单位 "$work/试本" 2 '缺读'
    change '七絲四忽二微，即耳之內周' '七絲四忽三微，即耳之內周'
    check 耳周尾错 "$work/试本" 1 '刊7856743 有差'
    change '一萬九千六百四十一分有奇，為耳之積實' '一萬九千六百四十二分有奇，為耳之積實'
    check 耳容取近 "$work/试本" 1 '取近19642 刊19642 有奇有差' '总表合'
    change '其耳容二十龠，是為一升' '其耳容十九龠，是為一升'
    check 升率改变 "$work/试本" 1 '龠界有差' '升分龠 前载率19 复述20 置法20 首尾对总表有差'
    change '一百五十七萬一千三百四十八分有奇。其臀' '一百五十七萬一千三百四十九分有奇。其臀'
    check 鬴总表 "$work/试本" 1 '总表有差 分容有差、合、合'
    change '如是選一般者千二百粒' '如是選一般者一千三百粒'
    check 黍数互核 "$work/试本" 1 '黍1200对1300 表有差'
    change '是為半合，積實九百八十二分有奇' '是為半合，積實九百八十三分有奇'
    check 龠总表 "$work/试本" 1 '总表有差 分容合、合、有差'
    change '九百八十二分有奇，為黃鍾一龠' '九百八十二分，為黃鍾一龠'
    check 缺有奇 "$work/试本" 2 '缺读'
    change '一鬴乃二十豆，以二十豆為法' '一鬴乃十九豆，以二十豆為法'
    check 前述独改 "$work/试本" 1 '前载率20 复述19 置法20 首尾对总表有差'
    change '一豆乃四升，以四升為法' '一豆乃四升，以五升為法'
    check 除率独改 "$work/试本" 1 '豆分升 78567除5' '总表合 分容合、有差、合'
    change '置鬴之積一百五十七萬一千三百四十八分' '置鬴之積一百五十七萬一千三百四十九分'
    check 分豆置实多一 "$work/试本" 1 '商78567余9' '分容有差、合、合'
    change '一萬九千六百四十一分有奇，為其耳一升' '一萬九千六百四十二分有奇，為其耳一升'
    check 分升舍余 "$work/试本" 1 '弃余19641 舍余19642 刊19642 有差'
    change '九百八十二分有奇，為黃鍾一龠' '九百八十一分有奇，為黃鍾一龠'
    check 末龠差一 "$work/试本" 1 '分容合、合、有差'
    change '六百四十七絲九百八十二忽，為黃鍾。' '六百四十七絲九百八十三忽，為黃鍾。'
    check 卷三得数取近 "$work/试本" 1 '得982092751647983界有差 置982092751647982界合'
    change '置黃鍾正律實積九百八十二分○九十二厘七百五十一毫六百四十七絲九百八十二忽' '置黃鍾正律實積九百八十二分○九十二厘七百五十一毫六百四十七絲九百八十一忽'
    check 卷三置数少一 "$work/试本" 1 '得982092751647982界合 置982092751647981界有差'
)
check_pingheng() (
    check 平衡底稿 "$original" 0 '法马次序21/21 题对黍龠21/21 古今互算21/21 黍对今准21/21' '黍准合 换秤合 法马合 五件合 周鬴合'
    change '千二百黍適重三錢' '千二百黍適重四錢'
    check 准重前改 "$work/试本" 1 '时秤800半厘 再准600半厘 有差'
    change '定須以重三錢為準' '定須以重四錢為準'
    check 准重后改 "$work/试本" 1 '古今互算21/21 黍对今准0/21'
    change '律龠容黍千二百粒' '律龠容黍千三百粒'
    check 黍龠错 "$work/试本" 1 '题对黍龠12/21 古今互算21/21 黍对今准9/21'
    change '十一銖：千一百黍' '十一銖：一千一百黍'
    check 省一复写 "$work/试本" 0 '法马次序21/21 题对黍龠21/21'
    change '今之二厘半也。十累' '今之二厘也。十累'
    check 去累半 "$work/试本" 1 '半厘4、50、1200'
    change '二十四銖為兩，今之六錢' '二十三銖為兩，今之六錢'
    check 改铢数 "$work/试本" 1 '一两2300黍' '换秤有差'
    change '二十兩為鎰，今之十二兩' '二十兩為鎰，今之十兩'
    check 改镒 "$work/试本" 1 '换秤有差 法马合'
    change '十五斤為稱，今之九斤' '十六斤為稱，今之九斤'
    check 称改斤 "$work/试本" 1 '称、倍称、石 古斤16、30、120 时斤9、18、72 有差'
    change '今之七十二斤也。右係衡之大者' '今之七十一斤也。右係衡之大者'
    check 石改斤 "$work/试本" 1 '时斤9、18、71 有差'
    change '算術置今求古，十乘六除' '算術置今求古，十乘七除'
    check 只改今求古 "$work/试本" 1 '今求古10乘7除' '古今互算0/21 黍对今准21/21'
    change '置古求今，六乘十除' '置古求今，三乘五除'
    check 同率异文 "$work/试本" 1 '古求今3乘5除' '换秤有差 法马合 五件合'
    change '三銖：三百黍之重，為今之七分半' '三銖：三百黍之重，為今之七分'
    check 半分丢失 "$work/试本" 1 '古今互算20/21 黍对今准20/21'
    change '三銖：三百黍之重，為今之七分半' '三銖：四百黍之重，為今之一錢'
    check 黍重同改 "$work/试本" 1 '题对黍龠20/21 古今互算20/21 黍对今准21/21'
    change '三銖：三百黍之重，為今之七分半' '四銖：四百黍之重，為今之一錢'
    check 整档重抄 "$work/试本" 1 '法马次序20/21 题对黍龠21/21 古今互算21/21 黍对今准21/21'
    change '一兩：兩龠黍之重' '一兩：二龠黍之重'
    check 两作二 "$work/试本" 0 '第13档 题一兩对一兩 2龠计2400粒合'
    change '一兩：兩龠黍之重' '一兩：一龠黍之重'
    check 两龠少一 "$work/试本" 1 '题对黍龠20/21 古今互算21/21 黍对今准20/21'
    change '一斤：三十二龠黍之重' '一斤：三十一龠黍之重'
    check 一斤少一龠 "$work/试本" 1 '31龠计37200粒差'
    change '七銖：七百黍之重，為今之一錢七分半' '七銖：七百黍之重，為今之七分一錢半'
    check 钱分倒置 "$work/试本" 2 '缺读'
    change '一斤：三十二龠黍之重，為今之九兩六錢。' ''
    check 缺末档 "$work/试本" 2 '缺读'
    change '對白錫一兩，共為七兩' '對白錫一兩，共為八兩'
    check 铜锡之和 "$work/试本" 1 '整器 时288两 古480两 按率分铜1728/8 锡288/8时两 互算有差'
    change '重時秤十三兩左右' '重時秤十四兩左右'
    check 单改臀重 "$work/试本" 1 '臀约14两 连耳推42对39' '五件有差'
    change '重時秤一百八十兩，為古黍秤三百兩。中截底者，形類鏡麵而薄，重時秤六十九兩' '重時秤一百七十九兩，為古黍秤三百兩。中截底者，形類鏡麵而薄，重時秤七十兩'
    check 上底移一两 "$work/试本" 1 '时两288 古两480' '鬴 时179两' '底 时70两' '五件有差'
    change '四百八十兩，是為三十斤也' '四百八十一兩，是為三十斤也'
    check 整器古两 "$work/试本" 1 '整器 时288两 古481两' '五件有差'
    change '五件焊成一器' '四件焊成一器'
    check 合件数 "$work/试本" 1 '五件有差'
    change '私秤二十兩者勿用' '私秤十六兩者勿用'
    check 私秤改平 "$work/试本" 1 '平秤16 私秤16勿用 有差'
    change '齊西之粟，釜百泉則鏂二十也' '齊西之粟，釜百泉則鏂十九也'
    check 齐西非整 "$work/试本" 1 '齐西100除19得5余5' '周鬴有差'
    change '齊東之粟，釜十泉則鏂二泉也' '齊東之粟，釜二十泉則鏂四泉也'
    check 齐东同倍异载 "$work/试本" 1 '齐东20除4得5余0 两引对复述及5区一釜有差'
    change '曰：「四升為豆。各自其四，以登' '曰：「四升為豆。各自其五，以登'
    check 各自其四 "$work/试本" 1 '逐四推100对异说64升 有差'
    change '誤以六斗四升為釜' '誤以六斗五升為釜'
    check 异说独改 "$work/试本" 1 '逐四推64对异说65升 有差'
    change '則每量各加四分之一' '則每量各加八分之二'
    check 增幅同值 "$work/试本" 1 '增量有差'
    change '五區為釜，釜乃百升' '五區為釜，釜乃九十升'
    check 新量釜升 "$work/试本" 1 '陈氏区釜钟推20、100、1000升 增量有差'
    change '釜多二斗，鍾多二斛' '釜多二斗，鍾多三斛'
    check 增量钟 "$work/试本" 1 '增量有差'
    change '亦謂鍾為八斛，然則釜為八斗' '亦謂鍾為八斛，然則釜為七斗'
    check 洪武另载 "$work/试本" 1 '逐四推64对异说64升 有差'
    change '量腹容二十豆，是為一鬴' '量腹容十九豆，是為一鬴'
    check 腹容别载 "$work/试本" 1 '旧釜载80升 对量腹76升' '周鬴有差'
)
# 复引可能逐字相同。在指定行只改一个字串，必须命中恰一次。
change_row() {
    LINE_NO="$1" OLD="$2" NEW="$3" perl -pe '
        BEGIN { $a=$ENV{OLD}; $b=$ENV{NEW}; $hits=0 }
        if ($. == $ENV{LINE_NO}) { $hits += s/\Q$a\E/$b/g }
        END { die "expected one edit on line $ENV{LINE_NO}" unless $hits==1 }
    ' "$original" > "$work/试本"
}
check_shendu() (
    check 审度底稿 "$original" 0 '卷四卷十重引12/12 两卷月序与生向12/12' '變宮依生法推128/3分' '變徵依生法推512/9分' '旁试 变宫先取43分再生 得172/3分' '审度两法合 淮南合 重引合 古注合 郑注合'
    change_row 2298 '命為一分，九分為一寸' '命為一分，十分為一寸'
    check 纵法独改 "$work/试本" 1 '纵黍9寸×10分 得90对81' '审度两法有差'
    change_row 2306 '共計百分' '共計一百分'
    check 横黍补一 "$work/试本" 0 '横黍10寸×10分 得100对100'
    change_row 2304 '八百一十分' '八百二十分'
    check 日法失位 "$work/试本" 1 '歆改820 两法有差'
    change_row 2310 '得八十一分，與縱黍' '得八十二分，與縱黍'
    check 洛书复述 "$work/试本" 1 '两法有差'
    change_row 2310 '誤以九寸解之' '誤以十寸解之'
    check 旧解误并 "$work/试本" 1 '两法有差'
    change_row 2300 '應鍾之數四十三' '應鍾之數四十二'
    check 卷十应钟 "$work/试本" 1 '應鍾 重引内四43 内十42 有差' '卷十郑注 管长5/5 口诀5/5 损益对引5/5 分法6/6 二变1/2'
    change_row 2300 '主正月' '主一月'
    check 正月写一 "$work/试本" 0 '两卷月序与生向12/12'
    change_row 2300 '主六月' '主七月'
    check 六月差一 "$work/试本" 1 '两卷月序与生向11/12'
    change_row 2300 '主五月，上生大呂' '主五月，下生大呂'
    check 蕤宾反生 "$work/试本" 1 '两卷月序与生向11/12'
    change_row 2300 '主四月，極不生' '主四月，上生黃鍾'
    check 仲吕越尾 "$work/试本" 1 '两卷月序与生向11/12'
    change_row 1204 '六九五十四' '六九五十三'
    check 卷四口诀改 "$work/试本" 1 '卷四古注 管长5/5 口诀4/5' '卷十郑注 管长5/5 口诀5/5'
    change_row 1184 '應鍾之數四十三' '應鍾之數四十二'
    check 应钟卷四末数 "$work/试本" 1 '應鍾 重引内四42 内十43 有差' '淮南有差 重引有差'
    change_row 1184 '七百四十九為法' '七百四十八為法'
    check 淮南换除数 "$work/试本" 1 '淮南有差 重引合'
    change_row 2300 '太蔟之數七十二' '太蔟七十二'
    check 两引缺律 "$work/试本" 2 '缺读'
    change_row 2302 '宮數八十一' '宮數八十二'
    check 错宫数 "$work/试本" 1 '管长4/5 口诀4/5 损益对引4/5'
    change_row 2302 '太蔟長八寸' '太蔟長七寸'
    check 商管独改 "$work/试本" 1 '商太蔟 长7寸 折63分 推72 注72 淮南72 管0 诀0 生1'
    change_row 2302 '南呂長五寸三分寸之一' '南呂長五寸六分寸之二'
    check 羽管等值 "$work/试本" 1 '羽南呂 长16/3寸 折48分 推48 注48 淮南48 管1 诀0 生1'
    change_row 2302 '四十五又三分寸之一' '四十五又六分寸之二'
    check 羽诀等值 "$work/试本" 1 '卷十郑注 管长5/5 口诀4/5'
    change_row 2302 '五寸三分寸之一，五九四十五又三分寸之一' '五寸六分寸之二，五九四十五又六分寸之二'
    check 羽两载同改 "$work/试本" 1 '卷十郑注 管长5/5 口诀4/5'
    change_row 2302 '七九六十三' '七九六十二'
    check 角诀积 "$work/试本" 1 '卷十郑注 管长5/5 口诀4/5'
    change_row 2302 '七九六十三又九分寸之一，為六十四' '七九六十三'
    check 角诀漏余 "$work/试本" 1 '卷十郑注 管长5/5 口诀4/5'
    change_row 2302 '五寸三分寸之一' '五寸三分寸之三'
    check 羽寸满一 "$work/试本" 2 '缺读'
    change_row 2302 '三分宮去一生徵' '六分宮去二生徵'
    check 损益同值 "$work/试本" 1 '分法有差 6分宮去2生徵' '卷十郑注 管长5/5 口诀5/5 损益对引5/5 分法5/6 二变2/2'
    change_row 2302 '三分角去一生變宮' '三分角益一生變宮'
    check 三分换向 "$work/试本" 1 '變宮依生法推256/3分' '分法5/6 二变0/2'
    change_row 2302 '三分變宮益一生變徵' '三分變宮去一生變徵'
    check 先取未续 "$work/试本" 1 '變徵依生法推256/9分' '分法5/6 二变1/2'
    change_row 2302 '三分角去一' '三分角去三'
    check 生法损尽 "$work/试本" 2 '缺读'
    change_row 1226 '二十七分寸之二十' '二十七分寸之十九'
    check 应钟管余改 "$work/试本" 1 '卷四應鍾127/27寸折127/3分 有差' '二变1/2'
    change_row 1230 '八十一分寸之二十六' '八十一分寸之二十五'
    check 蕤宾管余改 "$work/试本" 1 '卷四蕤賓511/81寸折511/9分 有差'
    change_row 1212 '每寸九分' '每寸十分'
    check 两变管法 "$work/试本" 1 '二变0/2'
    change_row 1204 '還相為宮' '遲相為宮'
    check 还改迟 "$work/试本" 1 '卷四古注 末句留样有差' '古注有差 郑注合'
    change_row 2302 '遲相為宮' '還相為宮'
    check 迟改还 "$work/试本" 1 '卷十郑注 末句留样有差' '古注合 郑注有差'
)
check_qianchi() (
    check 钱尺底稿 "$original" 0 '按全尺对律长计5种 原载7代5种 分段留样合' '成汤引12寸 分段25/2夏寸 释25/2夏寸' '一分对律长 黄帝1/81 宋1/81' '丁引大泉12分12铢 货泉10分5铢 径比6/5' '钱尺互核21/21 两法合 分段合 钱数合 三代引数合 丁引留样合'
    change_row 34 '成湯十二寸' '成湯十三寸'
    check 汤尺前引 "$work/试本" 1 '成汤两引寸 12对13 有差' '钱尺互核20/21'
    change_row 2312 '成湯十二寸' '成湯十三寸'
    check 汤尺后引 "$work/试本" 1 '成汤两引寸 13对12 有差' '三代引数有差'
    change_row 34 '夏禹十寸' '夏禹九寸'
    check 夏禹首引 "$work/试本" 1 '钱尺互核21/21' '三代引数有差'
    change_row 34 '武王八寸' '武王九寸'
    check 武王前引 "$work/试本" 1 '武王两引寸 8对9 有差'
    change_row 42 '十二寸有半寸為尺' '十二寸為尺'
    check 汤释漏半 "$work/试本" 1 '成汤释夏寸 25/2对12 有差'
    change_row 42 '商尺之八寸' '商尺之九寸'
    check 商管释改 "$work/试本" 1 '释文商尺黄钟寸 8对9 有差'
    change_row 42 '周尺之十二寸有半寸' '周尺之十二寸'
    check 周管释改 "$work/试本" 1 '释文周尺黄钟寸 25/2对12 有差'
    change_row 2312 '四段，加出一段' '八段，加出二段'
    check 商段同倍 "$work/试本" 1 '钱尺互核21/21 两法合 分段有差'
    change_row 2312 '四段，加出一段' '四段，加出二段'
    check 商多加段 "$work/试本" 1 '商尺合夏分 150对125 有差' '唐商同尺 5/4对3/2 有差'
    change_row 2312 '五段，減去一段' '五段，減去五段'
    check 周减过尽 "$work/试本" 2 '缺读'
    change_row 2312 '五段，減去一段' '五段，減去二段'
    check 周减二段 "$work/试本" 1 '周尺合夏分 60对80 有差' '开元夏周占律长 1/10对3/40 有差'
    change_row 2312 '九寸，外加一寸' '九寸，外加二寸'
    check 汉多一寸 "$work/试本" 1 '汉全寸 11对10 有差' '大泉宋汉占律长 1/9对11/90 有差'
    change_row 2312 '八寸，外加二寸' '八寸，外加一寸'
    check 唐少一寸 "$work/试本" 1 '唐商同尺 9/8对5/4 有差' '按全尺对律长计6种'
    change_row 2312 '外加十九分' '外加十八分'
    check 宋错一分 "$work/试本" 1 '宋全分 99对100 有差'
    change_row 2312 '八十一分，外加十九分' '八十分，外加二十分'
    check 宋整尺不改 "$work/试本" 1 '宋本分与纵黍分 80对81 有差' '宋全分 100对100 合' '分段有差'
    change_row 2312 '七代尺' '六代尺'
    check 换代数 "$work/试本" 1 '计5种 原载6代5种 分段留样有差'
    change_row 2312 '共五種' '共六種'
    check 换种数 "$work/试本" 1 '计5种 原载7代6种 分段留样有差'
    change_row 2314 '徑為九分' '徑為八分'
    check 大泉宋径 "$work/试本" 1 '大泉宋汉占律长 8/81对1/9 有差' '钱数有差'
    change_row 2314 '漢尺以大泉之徑為十分' '漢尺以大泉之徑為十二分'
    check 大泉汉径 "$work/试本" 1 '大泉宋汉占律长 1/9对2/15 有差' '内十汉尺大泉12分'
    change_row 2314 '開元錢之徑為十分' '開元錢之徑為九分'
    check 开元夏径 "$work/试本" 1 '开元夏商占律长 9/100对1/10 有差' '开元夏周占律长 9/100对1/10 有差'
    change_row 2314 '開元錢之徑為八分' '開元錢之徑為九分'
    check 开元商径 "$work/试本" 1 '开元夏商占律长 1/10对9/80 有差'
    change_row 2314 '八枚為十寸' '十枚為十寸'
    check 开元周径 "$work/试本" 1 '开元夏周占律长 1/10对2/25 有差'
    change_row 2314 '八枚為十寸' '四枚為五寸'
    check 周钱等值 "$work/试本" 1 '开元夏周占律长 1/10对1/10 合' '周4枚5寸 原数有差' '钱尺互核21/21'
    change_row 2314 '八枚為十寸' '八枚為一十寸'
    check 周钱明一 "$work/试本" 0 '周8枚10寸 原数合' '钱尺互核21/21'
    change_row 1430 '黃鍾長一尺' '黃鍾長九寸'
    check 卷五夏尺 "$work/试本" 1 '卷五黄钟夏尺分 100对90 有差'
    change_row 1470 '黃鍾長八寸' '黃鍾長九寸'
    check 卷五商尺 "$work/试本" 1 '卷五黄钟商尺分 80对90 有差'
    change_row 1498 '黃鍾長一尺二寸五分' '黃鍾長一尺二寸'
    check 卷五周尺 "$work/试本" 1 '卷五黄钟周尺分 125对120 有差'
    change_row 2404 '徑一寸二分' '徑一寸'
    check 丁引变十 "$work/试本" 1 '丁引大泉10分12铢 货泉10分5铢 径比1。' '钱尺互核21/21' '丁引留样有差'
    change_row 2404 '重五銖，徑一寸' '重五銖，徑一寸二分'
    check 丁引货泉 "$work/试本" 1 '货泉12分5铢 径比1。' '丁引留样有差'
    change_row 2404 '重十二銖' '重十三銖'
    check 丁引铢数 "$work/试本" 1 '丁引大泉12分13铢' '丁引留样有差'
    change_row 2404 '圓好徑二分半' '圓好徑二分'
    check 货布半分 "$work/试本" 1 '圆好2分' '丁引留样有差'
    change_row 2404 '首長八分有奇' '首長八分'
    check 货布首缺奇 "$work/试本" 2 '缺读'
    change_row 2404 '圓好徑二分半' '圓好徑二寸半'
    check 货布半误 "$work/试本" 2 '缺读'
    change_row 2404 '有奇，廣八分' '有奇，廣七分'
    check 货布首广 "$work/试本" 1 '首广14 足16' '丁引留样有差'
    change_row 2404 '間廣二分' '間廣三分'
    check 货布间广 "$work/试本" 1 '足16 间6' '丁引留样有差'
    change_row 2406 '高若訥所定' '高若甲所定'
    check 丁引归属 "$work/试本" 1 '丁引留样有差'
)
check_gemu() (
    check 革木底稿 "$original" 0 '诸鼓合 木音合 舂牍合 合乐合' '两旁径 刊「六尺六寸六分」算2000/3分' '兔罝 章题播靴3处共9通'
    change '共該徑六尺六寸六分' '共該徑六尺六寸七分'
    check 腹径舍余 "$work/试本" 1 '弃余666 舍余667 刊对弃余差' '单旁、两处腹径与旧说 3/4'
    change '先儒以為五尺三寸三分，誤也' '先儒以為六尺六寸六分，誤也'
    check 旧说改今 "$work/试本" 1 '所引旧说一旁径 刊「六尺六寸六分」算1600/3分' '诸鼓有差'
    change '算法四尺為實，三歸得' '算法四尺為實，四歸得'
    check 三归变四 "$work/试本" 1 '经1/3 注1/3 对4归有差' '按宽比推径2000/3分 对两旁术有差'
    change '穹者三之一。【穹謂' '穹者四之一。【穹謂'
    check 经文独改 "$work/试本" 1 '经1/4 注1/3 对3归有差' '单旁、两处腹径与旧说 4/4'
    change '中圍加三之一，【中圍' '中圍加三之二，【中圍'
    check 三分注独改 "$work/试本" 1 '经1/3 注2/3 对3归有差' '诸鼓有差'
    change '一周共二十版。】中' '一周共十九版。】中'
    check 鼓版减一 "$work/试本" 1 '19版端合1140分 中合1900分，宽厚有差' '按宽比推径2000/3分 对两旁术合'
    change '左右端廣六寸，【古人' '左右端廣五寸，【古人'
    check 端广变动 "$work/试本" 1 '20版端合1000分 中合2000分' '按宽比推径800分 对两旁术有差'
    change '兩頭廣六寸厚二寸。】穹者' '兩頭廣六寸厚三寸。】穹者'
    check 注端厚单载 "$work/试本" 1 '端厚单载30分，留样有差' '诸鼓有差'
    change '中間廣一尺厚三寸，兩頭' '中間廣一尺厚二寸，兩頭'
    check 中厚复读 "$work/试本" 1 '宽厚有差' '按宽比推径2000/3分 对两旁术合'
    change '】鼓四尺，【麵徑同前。】' '】鼓五尺，【麵徑同前。】'
    check 皋面独改 "$work/试本" 1 '对3归有差' '诸鼓有差'
    change '兩面相距丈二。】鼓' '兩面相距丈三。】鼓'
    check 丈二改丈三 "$work/试本" 1 '皋1300，回推一寻900' '留样有差'
    change '長六尺有六寸，【此乃晉鼓' '長六尺有五寸，【此乃晉鼓'
    check 晋鼓改寸 "$work/试本" 1 '腔长晋650' '留样有差'
    change '方二尺四寸，深一尺八寸，中有椎，柄連底，桐之' '方二尺四寸，深一尺九寸，中有椎，柄連底，桐之'
    check 漆桶初引 "$work/试本" 1 '起乐器方深240、190分 对240、180分' '木音有差'
    change '《文獻通考》曰： 「如漆桶，方二尺四寸' '《文獻通考》曰： 「如漆桶，方二尺三寸'
    check 漆桶后引 "$work/试本" 1 '起乐器方深240、180分 对230、180分' '木音有差'
    change '背上有二十七齟齬' '背上有二十六齟齬'
    check 齿数改动 "$work/试本" 1 '敔背27对26' '木音有差'
    change '古法不擊首，止戛三聲' '古法不擊首，止戛四聲'
    check 古戛改四 "$work/试本" 1 '终乐古法戛4对3' '木音有差'
    change '宋元以來，先擊三聲，而後擽三聲' '宋元以來，先擊二聲，而後擽四聲'
    check 后法同总易分 "$work/试本" 1 '后法击2加擽4得6 对6、6' '木音有差'
    change '二六編聯，以象律呂之數' '六二編聯，以象律呂之數'
    check 编联同积换序 "$work/试本" 1 '编联6×2得12 有差' '舂牍有差'
    change '牘長尺有二寸' '牘長尺有三寸'
    check 牍长变寸 "$work/试本" 1 '策240分 牍130分' '舂牍有差'
    change '宜用黍尺製造，廣一寸' '宜用黍尺製造，廣二寸'
    check 拟牍改宽 "$work/试本" 1 '朱拟广20长120分' '舂牍有差'
    change '一章之首，播跳三通' '一章之首，播跳二通'
    check 章首独改 "$work/试本" 1 '章跳2对鞉3' '合乐有差'
    change '每吹一聲，彈琴三十二聲' '每吹一聲，彈琴三十一聲'
    check 琴瑟改声 "$work/试本" 1 '琴瑟各31' '合乐有差'
    change '每一句畢，朄鼓一聲，應鞞一聲，大鼓三聲' '每一句畢，朄鼓三聲，應鞞一聲，大鼓二聲'
    check 句尾同总换声 "$work/试本" 1 '句毕朄3 应1 大2，应间之推8声 有差' '计8对推8，句末共推96声 有差'
    change '每一句畢，朄鼓一聲，應鞞一聲' '每一句畢，朄鼓一聲，應鞞二聲'
    check 应鞞增一 "$work/试本" 1 '应间之推12声 有差' '计8对推12，句末共推144声 有差'
    change '首章【播靴三通，然後擊鍾。】肅肅兔買椽之丁丁赳赳武夫公侯幹城' '首章【播靴四通，然後擊鍾。】肅肅兔買椽之丁丁赳赳武夫公侯幹城'
    check 首章增一 "$work/试本" 1 '兔罝 章题播靴3处共10通' '合乐有差'
    change '箱、鞞共八聲。】△舞容' '箱、鞞共七聲。】△舞容'
    check 羊末换数 "$work/试本" 1 '「箱、鞞」朄1 大3 计7对推8' '合乐有差'
    change '二說異焉，未詳孰是。△木音' '二說異焉，已詳孰是。△木音'
    check 土鼓撤疑 "$work/试本" 2 '未詳孰是' '缺读'
    change '堂上樂工聞撫拊乃弦歌' '堂上樂工聞撫拊乃吹管'
    check 上下互换 "$work/试本" 2 '堂上樂工聞撫拊乃弦歌' '缺读'
    change '先鼓而擊者曰朔鞞' '先鼓而擊者曰應鞞'
    check 失朔鞞 "$work/试本" 2 '先鼓而擊者曰朔鞞' '缺读'
    change '長六尺有六寸，【此乃晉鼓' '長六尺有六寸一尺，【此乃晉鼓'
    check 两度倒序 "$work/试本" 2 '六寸一尺' '缺读'
    change '首章【播靴三通，然後擊鍾。】羔羊之皮素絲五紽退食自公委蛇委蛇二章【播靴三通' '首章【播靴二通，然後擊鍾。】羔羊之皮素絲五紽退食自公委蛇委蛇二章【播靴四通'
    check 章通总数不变 "$work/试本" 1 '羔羊 章题播靴3处共9通' '合乐有差'
    change '二十版。】中尺，厚三寸' '二十版。】中一尺，厚三寸'
    check 鼓宽尺补一 "$work/试本" 0 '宽厚合' '诸鼓合'
)
check_jinshi() (
    check 金石底稿 "$original" 1 '钟体 40/41，数差0 残字1' '小钟唇厚 刊「三分厘」残，独算16/5分' '磬铭逆推4/4'
    change '小鍾唇厚三分厘，體厚' '小鍾唇厚三分二釐，體厚'
    cp "$work/试本" "$work/照影"
    original="$work/照影"
    check 照影试读 "$original" 0 '钟体 41/41，数差0 残字0' '下距柄根 刊「八分八厘八毫」算80/9分' '十二均推6例对外四合'
    change '折作四折，每折二寸五分' '折作五折，每折二寸五分'
    check 四折改五 "$work/试本" 1 '初折5，铣120分' '反求钲96分 有差'
    change '共該一尺二寸五分，是其兩旁' '共該一尺二寸六分，是其兩旁'
    check 铣长改一分 "$work/试本" 1 '肩至足 刊「一尺二寸六分」算125分 恰比差' '钟体 40/41，数差1 残字0'
    change '折，止餘八折，除了二寸五分' '折，止餘七折，除了二寸五分'
    check 铣留数 "$work/试本" 1 '推留8 刊留7' '钟体合 尺合 折有差'
    change '兩角為一尺者，折作十折，裁去二折' '兩角為一尺者，折作十折，裁去三折'
    check 鼓间独裁 "$work/试本" 1 '鼓间70分，10折去3 留7对8' '折合 肩有差'
    change '自左至右長八寸者，折作十折，裁去二折' '自左至右長八寸者，折作十折，裁去三折'
    check 舞广独裁 "$work/试本" 1 '舞广56分，10折去3 有差' '鼓间80分'
    change '二寸六分六厘，止餘五寸' '二寸六分七厘，止餘五寸'
    check 衡围改近值 "$work/试本" 1 '衡围所去 刊「二寸六分七厘」' '弃余266 舍余267 刊对弃余差'
    change '謂其一折二寸六分六厘為下節也' '謂其一折二寸六分五厘為下節也'
    check 柄下节错数 "$work/试本" 1 '柄下节 刊「二寸六分五厘」' '钟体 40/41'
    change '廣九分柄之二。】' '廣九分柄之一。】'
    check 束子改率 "$work/试本" 1 '束广取1/9 有差' '束广 刊「一寸七分七厘」算80/9分'
    change '下距柄根八分八厘八毫' '下距柄根八分八厘九毫'
    check 下距取近 "$work/试本" 1 '弃余888 舍余889 刊对弃余差' '钟体 40/41'
    change '下距柄根八分八厘八毫' '下距柄根八分九厘'
    check 下距先截 "$work/试本" 1 '先截下节到厘再减刊广得890毫，刊距890毫' '下距柄根 刊「八分九厘」算80/9分'
    change '小鍾唇厚三分二釐' '小鍾唇厚三分一厘'
    check 小唇改一厘 "$work/试本" 1 '小钟唇厚 刊「三分一厘」算16/5分' '钟体 40/41，数差1 残字0'
    change '小鍾唇厚三分二釐' '小鍾唇厚三分二厘'
    check 小唇厘釐同值 "$work/试本" 0 '小钟唇厚 刊「三分二厘」' '钟体 41/41'
    change '黃鍾長一尺【用夏尺造，依新法算。】' '黃鍾長二尺【用夏尺造，依新法算。】'
    check 夏黄换尺 "$work/试本" 1 '卷五夏尺黄钟20000毫，卷九钲长10000毫 有差' '两磬 0/10'
    change '其率一寸六分六厘六毫' '其率一寸六分六厘七毫'
    check 笙磬近取 "$work/试本" 1 '弃余1666 舍余1667 刊对弃余差' '两磬 9/10'
    change '七分其股博，以其一為厚' '六分其股博，以其一為厚'
    check 颂磬改厚法 "$work/试本" 1 '颂磬厚 刊「一寸四分二厘八毫」算50/3分' '笙厚小与颂薄大有差'
    change '股博三分去一，以為鼓博；鼓長' '股博三分去二，以為鼓博；鼓長'
    check 磬铭改股 "$work/试本" 1 '磬铭逆推2/4' '两磬 10/10'
    change '鼓長三分去一，以為股長。倨句' '鼓長三分去二，以為股長。倨句'
    check 磬铭改鼓 "$work/试本" 1 '磬铭逆推2/4' '磬铭笙股长 3分去2'
    change '股博三分去一，以為鼓博；鼓長' '股博六分去二，以為鼓博；鼓長'
    check 磬铭等比 "$work/试本" 1 '磬铭逆推4/4 分法有差' '两磬 10/10'
    change '白錫一斤，是鑄鍾分兩也' '白錫二斤，是鑄鍾分兩也'
    check 锡复引独改 "$work/试本" 1 '两处斤例6比1、6比2' '首例对嘉量比合 逐数有差'
    change '紅銅六兩，對白錫一兩，共為七兩' '紅銅五兩，對白錫二兩，共為七兩'
    check 嘉量共七换份 "$work/试本" 1 '嘉量5加2得7两 刊7' '首例对嘉量比有差'
    change '謂稱準六一之數也' '謂稱準一六之數也'
    check 称准换次 "$work/试本" 1 '称准1比6' '金锡有差'
    change '皆不出乎十六。十六而天地' '皆不出乎十五。十六而天地'
    check 蔡引改中数 "$work/试本" 1 '蔡引16、15、16' '编悬有差'
    change '或云每架十二，或云每架二十四' '或云每架二十四，或云每架十二'
    check 旧说互易 "$work/试本" 1 '编悬旧说24、12' '编悬有差'
    change '以謂夷則、南呂、無射、應鍾四宮管短' '以謂南呂、夷則、無射、應鍾四宮管短'
    check 宫同数换位 "$work/试本" 1 '内九4宫南呂、夷則' '次序对推有差'
    change '無射為宮，則黃鍾為商、太蔟為角' '無射為宮，則太蔟為商、黃鍾為角'
    check 商角互换 "$work/试本" 1 '十二均推6例对外四有差' '次序对推合'
    change '唐制以十六枚為小架' '唐制以十五枚為小架'
    check 小架减一 "$work/试本" 1 '小架15 大架24' '正清有差'
    change '如黃鍾為宮，則太蔟為商，姑洗為角，林鍾為徵，南呂為羽' '如黃鍾為宮，則太蔟為商，姑洗為角，林鍾為徵，夷則為羽'
    check 同均换羽 "$work/试本" 1 '十二均推6例对外四合' '0、2、4、7、8，不折低声，试排有差'
    change '帝令權用十二枚為一格' '帝令權用十一枚為一格'
    check 权用减一 "$work/试本" 1 '留12 权用11' '罢复有差'
    change '以七管為應聲，用之已久' '以六管為應聲，用之已久'
    check 应声换数 "$work/试本" 1 '笙12加6对19' '罢复有差'
    change '後段第一聲擊玉磬為節' '後段第二聲擊玉磬為節'
    check 击磬换次 "$work/试本" 1 '后段第2声磬' '分击有差'
    change '共該一尺二寸五分，是其兩旁' '共該一尺五分二寸，是其兩旁'
    check 乱排尺位 "$work/试本" 2 '瑟谱缺读「一尺五分二寸」' '缺读'
    change '自左至右長八寸者，折作十折，裁去二折' '自左至右長八寸者，折作十折，裁去十折'
    check 去尽折数 "$work/试本" 2 '裁去不小于全折' '缺读'
    change '後師涓至，果知鍾之不調。' '後師涓至，果知鍾之調。'
    check 师涓失听 "$work/试本" 2 '後師涓至' '缺读'
    change '設於廟中則是，施於燕射則非' '設於廟中則非，施於燕射則是'
    check 架饰互置 "$work/试本" 2 '設於廟中則是' '缺读'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change '小鐘唇厚三分二釐' '小鐘唇厚三分三釐'
    check 影厚独改 "$mainbook" 1 '第59页钟厚 3/4' '钟体 41/41'
    change '每架二十四' '每架二十五'
    check 影架独改 "$mainbook" 1 '影页1、12、25、16' '编悬有差'
)
check_paotu() (
    check 匏土底稿 "$original" 1 '小竽逐步推得19/19 对第37页18/19 对子琴10/11' '大笙逐步推得19/19 对第37页19/19 对子琴10/10' '小竽姑倍俗呼「濁—字」与子琴实音笙字「一」有差' '大竽合 十九簧有差 小笙合 四簧合 匏材合 埙文图合'
    change '濁—字' '濁一字'
    cp "$work/试本" "$work/照影"
    original="$work/照影"
    check 依影读一 "$original" 0 '小竽逐步推得19/19 对第37页19/19 对子琴11/11' '按步对止位 相同13 相距十九律位6' '四簧俱载 大竽12/12 小竽2/12 大笙1/12' '大对小 围比15/11' '大竽合 十九簧合 小笙合 四簧合 匏材合 埙文图合'
    change '二十四簧為大竽【倍正俱全' '二十三簧為大竽【倍正俱全'
    check 大竽题数 "$work/试本" 1 '大竽题23 倍正共24' '大竽有差 十九簧合'
    change '申、子、辰三陽在前之左；巳、酉、醜三陰在前之右；寅、午、戌' '申、午、辰三陽在前之左；巳、酉、醜三陰在前之右；寅、子、戌'
    check 支位互易 "$work/试本" 1 '左右12/12 四方10/12'
    change '夷則、無射六律屬陽' '夷則、夷則六律屬陽'
    check 左右重名 "$work/试本" 2 '左右律名重出'
    change '倍多正少，是名小竽。】黃正生黃倍' '倍多正少，是名小竽。】大正生黃倍'
    check 首步改起 "$work/试本" 1 '接序18/19' '小竽逐步推得18/19'
    change '姑正生姑倍【俗呼濁一字】' '姑正生黃倍【俗呼濁一字】'
    check 同区重簧 "$work/试本" 2 '同一音区律簧重出'
    change '大正生夷正【俗呼亞工】夷正生夷倍【俗呼濁亞工】' '大正生夷正【俗呼亞工】夷正生夷倍【俗呼清亞工】'
    check 改呼不改位 "$work/试本" 1 '大笙逐步推得19/19 对第37页18/19 对子琴10/10' '两表同位同俗呼12/13'
    change '仲正生黃半【俗呼六字】' '仲正生黃半【俗呼合字】'
    check 半声另名 "$work/试本" 1 '大笙逐步推得19/19 对第37页18/19 对子琴10/10'
    change '林正生林倍【俗呼濁尺】

林倍生太正【俗呼正四】太正生南正' '林正生太正【俗呼正四】

太正生林倍【俗呼濁尺】林倍生南正'
    check 倒挪两簧仍接得上 "$work/试本" 1 '大笙题19 实列19 倍6 正12 半1，接序19/19' '大笙逐步推得16/19' '两表同位同俗呼13/13'
    change '五弦林鍾為徽吹合字按十徽定之，實音為黃鍾' '五弦林鍾為徽吹合字按十徽定之，實音為大呂'
    check 子琴独改实音 "$work/试本" 1 '小竽大正俗呼「亞四」与子琴实音笙字「合」有差' '同位同俗呼13/13'
    change '黃半生黃正【俗呼合字】此十九簧' '黃半生黃正【俗呼合字】此十八簧'
    check 末题改数 "$work/试本" 1 '大笙题18 实列19'
    change '故去二簧，止吹一調' '故去三簧，止吹一調'
    check 去簧求余 "$work/试本" 1 '大笙19去3余16 书载17'
    change '其十二簧為六律六呂之正聲' '其十一簧為六律六呂之正聲'
    check 小笙改正 "$work/试本" 1 '小笙正11 黃鍾半1 共12' '小笙有差'
    change '有林鍾倍律四字者，右手中指' '有林鍾倍律四字者，左手中指'
    check 四指换手 "$work/试本" 1 '左右3/4 按指3/4' '停移用'
    change '左手大指按之；有黃鍾正律四字者，左手食指' '左手食指按之；有黃鍾正律四字者，左手大指'
    check 同手指次换位 "$work/试本" 1 '左右4/4 按指2/4' '停移用'
    change '有林鍾正律四字者，右手食指' '有林鍾正律四字者，右手中指'
    check 四指重用 "$work/试本" 2 '齐鸣同指重出'
    change '四簧齊鳴，總是一個黃字' '四簧齊鳴，總是一個林字'
    check 黄字起例不合 "$work/试本" 1 '黃合林' '停移用'
    change '黃鍾生林鍾，此二律相協' '黃鍾生太蔟，此二律相協'
    check 首对子律错 "$work/试本" 1 '起谱、相生、合字或手指有差，停移用'
    change '蕤賓生大呂，此二律相協' '蕤賓生林鍾，此二律相協'
    check 卷五牵动移用 "$work/试本" 1 '蕤賓生林鍾 大竽4/4 小竽3/4缺林正 大笙4/4' '四簧俱载 大竽12/12 小竽1/12 大笙2/12'
    change '用棗木鑽作匏麵' '用桐木鑽作匏麵'
    check 匏面异材 "$work/试本" 1 '桐木身桐木面' '匏材有差'
    change '圍五寸半，長三寸半，有四孔' '圍五寸五分，長三寸五分，有四孔'
    check 寸半改寸五分 "$work/试本" 0 '第39页三段对正文11/11' '大埙图对正文5/5'
    change '長三寸半作一寸半' '長三寸半作二寸半'
    check 通考读数独改 "$work/试本" 1 '另作250 两读差100釐' '第39页三段对正文10/11' '尺寸分读有差'
    change '長三寸半作一寸半' '長三寸作一寸半'
    check 复引脱半 "$work/试本" 1 '通考异文句复述300' '第39页三段对正文10/11'
    change '大塤當圍七寸半' '大塤當圍八寸半'
    check 大埙拟围 "$work/试本" 1 '大埙拟围850 末列围750' '尺寸分读有差'
    change '小塤圍五寸半長三寸半' '小塤圍五寸半長一寸半'
    check 小埙末列改高 "$work/试本" 1 '长比7/3' '小埙图对正文4/5'
    change '祇是兩孔之通者耳' '祇是三孔之通者耳'
    check 腰贯通改数 "$work/试本" 1 '对穿3通' '贯通有差 计孔合'
    change '所謂前三後二，並吹孔為六者' '所謂前二後三，並吹孔為六者'
    check 前后倒置总数不动 "$work/试本" 1 '前2后3加吹孔得6' '计孔有差' '大埙图对正文3/5'
    change '鄭司農雲六孔，是相傳為然也' '鄭司農雲五孔，是相傳為然也'
    check 郑注独改 "$work/试本" 1 '郑注5 风俗通6' '计孔有差'
    mainbook=$original
    original=$sample
    chart_sample="$work/试本"
    change '姑正生姑倍 濁一字' '姑正生姑倍 濁—字'
    check 影页一字独改 "$mainbook" 1 '小竽逐步推得19/19 对第37页18/19 对子琴11/11'
    change '二寸四分吹孔徑三分五釐' '二寸四分吹孔徑三分四釐'
    check 图注独改大埙径 "$mainbook" 1 '大埙图对正文5/5 三径对留样2/3' '小埙图对正文5/5 三径对留样3/3'
    change '底徑一寸七分五釐' '底徑一寸七分四釐'
    check 图注独改小埙底 "$mainbook" 1 '小埙图对正文5/5 三径对留样2/3'
    change '長三寸半作一寸半' '長三寸半作三寸半'
    check 第39页两读误并 "$mainbook" 1 '第39页三段对正文10/11' '尺寸分读合'
    change '一分七釐
前三後二頂一' '一分七釐
前二後三頂一'
    check 图孔互改 "$mainbook" 1 '大埙图对正文3/5 三径对留样3/3' '计孔合'
)
check_chi_refs() (
    mode=--篪旁证
    chart_sample="$here/../影本旁证/篪三引.txt"
    check 篪三引 "$original" 0 '郭注字句对尔雅注、疏2/2' '本书寸三分 注寸三分 疏寸三分 周礼疏寸三分' '不数上出故七。朱氏见器连吹孔七' '礼图九空，司农七孔'
    cmp "$work/回单" "$here/验例/篪旁证回单.txt"
    change '蓋不數其上出者，故七也。' '蓋數其上出者，故七也。'
    check 七孔读法须保留 "$work/试本" 2 '蓋不數其上出者，故'
    change '一孔上出，寸三分，名翹' '一孔上出，徑三分，名翹'
    check 朱疑仍依引文 "$work/试本" 1 '郭注字句对尔雅注、疏0/2' '本书徑三分 注寸三分'
    mainbook=$original
    original=$chart_sample
    chart_sample="$work/试本"
    change '名翹横吹之小者尺二寸廣雅云八孔鄭' '名翹横吹之小者尺三寸廣雅云八孔鄭'
    check 单改疏不累注 "$mainbook" 1 '郭注字句对尔雅注、疏1/2'
    change '一孔上出寸三分禮圖云篪' '一孔上出徑三分禮圖云篪'
    check 单改周礼 "$mainbook" 1 '郭注字句对尔雅注、疏2/2' '周礼疏徑三分'
    change '禮圖云篪九空' '禮圖云篪七空'
    check 礼图独列 "$mainbook" 1 '礼图七空，司农七孔'
)
check_chi() (
    check 篪原刊 "$original" 0 '折界1 再折 1/6 大70/3（商23余2/6）分 小20分' '折界4 合界 1/2 大70分 小60分' '折界7 再折 5/6 大350/3（商116余4/6）分 小100分' '篪3孔林鍾 俯 依通则推蕤賓 本孔未载' '含音区15位，折同名11律。补推后12律，新增蕤賓' '篪比量合 折界合 太常合 吹法合'
    change '夏尺，唐謂之黍尺，以開元錢之徑為十分' '夏尺，唐謂之黍尺，以開元錢之徑為九分'
    check 钱径跨卷 "$work/试本" 1 '每枚10分，卷十夏尺9分' '篪比量有差 折界合'
    change '擇大者一枚作為古尺一寸' '擇大者三枚作為古尺一寸'
    check 径不整除 "$work/试本" 1 '每枚10/3（商3余1/3）分' '大篪14钱得140/3（商46余2/3）分'
    change '長十四錢即為尺四' '長十三錢即為尺四'
    check 大篪少一钱 "$work/试本" 1 '大篪13钱得130分 制长140 见器横排14枚长140'
    change '長十二錢即為尺二' '長十二錢即為尺一'
    check 小篪牵动折界 "$work/试本" 1 '小篪12钱得120分 制长110 注120' '折界4 合界 1/2 大70分 小55分'
    change '其中空處約徑七分，筒厚一分半' '其中空處約徑六分，筒厚一分半'
    check 一侧筒厚 "$work/试本" 1 '内径约6分 推一侧厚2分 记3/2（商1余1/2）分'
    change '孔徑約一分半，惟居中' '孔徑約一分，惟居中'
    check 小孔不吞半 "$work/试本" 1 '小孔约1分 翘孔可径3分'
    change '一孔上出，寸三分，名翹' '一孔上出，徑三分，名翹'
    check 寸字疑文 "$work/试本" 1 '注作「徑三分」' '篪比量有差'
    change '今觀此器，連吹孔惟七孔' '今觀此器，連吹孔惟八孔'
    check 见器不混引说 "$work/试本" 1 '共7 记8 郑7' '篪比量有差 折界有差'
    change '徑三分，凡八孔。橫吹之' '徑三分，凡七孔。橫吹之'
    check 诗传不借见器 "$work/试本" 1 '诗传7加1得8 载7 广雅8' '篪比量有差 折界合'
    change '折為四折，以墨界之；又折為六折' '折為三折，以墨界之；又折為六折'
    check 折痕两重 "$work/试本" 1 '3折并6折 重2 得5道 载7道。左2 中1 右2' '篪比量合 折界有差'
    change '折為四折，以墨界之；又折為六折' '折為六折，以墨界之；又折為四折'
    check 反序同界仍识原句 "$work/试本" 1 '6折并4折 重1 得7道 载7道' '折界1 头折 1/6 大70/3' '折界有差'
    change '左右六小孔向外' '左右五小孔向外'
    check 侧孔合数 "$work/试本" 1 '左3 中1 右3' '折界有差'
    change '又有穿繩二小孔，共九孔' '又有穿繩一小孔，共九孔'
    check 穿绳另计 "$work/试本" 1 '另穿绳1 合8 载9' '太常有差 吹法合'
    change '而在右旁，其底左端' '而在左旁，其底左端'
    check 吹处与合数分判 "$work/试本" 1 '太常篪吹左旁1' '另穿绳2 合9 载9' '太常有差'
    change '唇仰則清一律，唇俯則濁一律' '唇仰則清二律，唇俯則濁一律'
    check 唇仰改变 "$work/试本" 1 '兼音合5/10' '仰 明列黃鍾半声 算大呂半声'
    change '仰則兼乎黃鍾之半聲' '仰則兼乎黃鍾'
    check 跨黄钟不丢音区 "$work/试本" 1 '明列黃鍾 算黃鍾半声' '兼音合9/10'
    change '三孔林鍾也，仰則兼夷則' '三孔林鍾也，俯則兼蕤賓，仰則兼夷則'
    check 误把推读添入明文 "$work/试本" 1 '明列分布4/5 兼音合11/11 另推4' '吹法有差'
    change '二孔姑洗也，仰則兼仲呂，仰而急則為姑洗之半聲' '二孔姑洗也，仰則兼仲呂'
    check 兼音脱文 "$work/试本" 1 '明列分布4/5 兼音合9/9 另推6' '吹法有差'
    change '如第一孔太簇也' '如第一孔太蔟也'
    check 太簇同位 "$work/试本" 0 '篪1孔太蔟 俯 明列大呂 算大呂' '本律5/5'
    change '二孔姑洗也，仰則兼仲呂' '二孔姑洗也，仰則兼仲呂，仰則兼仲呂'
    check 同孔重列 "$work/试本" 2 '同孔重法'
    change '但指某孔為某律則未必然。' '但指某孔為某律則必然。'
    check 按语不得丢 "$work/试本" 2 '但指某孔為某律則未必然'
)
check_yizu() (
    mode=--异组单验
    root='还推斜黍正律夷則长 5669至5669毫'
    bounds='遮正律夷則长 倍方交界[158734801,158760000)'
    check 两组还推 "$original" 2 "$bounds" "${root} 刊缺读" '卷五夏尺对本组48/48' '唯一合164 多值含刊123 界外0 缺读1 两来源无交0/48' '还推夏尺正律黃鍾外 499至500毫 刊500 含刊'
    cmp "$work/回单" "$here/验例/异组还推回单.txt"
    change '夷則長五寸六分六嫠九毫' '夷則長五寸六分六釐九毫'
    check 按影试读 "$work/试本" 0 "$bounds" "${root} 刊5669 唯一" '唯一合165 多值含刊123 界外0 缺读0 两来源无交0/48'
    change '夷則長五寸六分六嫠九毫' '夷則長五寸六分六厘八毫'
    check 下探一毫 "$work/试本" 1 "$bounds" "${root} 刊5668 界外"
    change '夷則長五寸六分六嫠九毫' '夷則長五寸六分七厘'
    check 上探一毫 "$work/试本" 1 "$bounds" "${root} 刊5670 界外"
    perl -0777 -pe 's/(## 律吕精义·内篇卷八.*?夷則長六寸二分九厘)九毫/${1}八毫/s or die' "$original" > "$work/试本"
    check 遮组不借自身 "$work/试本" 1 "$bounds" "${root} 刊缺读" '夏尺正律夷則长 卷八6298 卷五6299'
    change '夷則長一尺二寸五分九厘九毫南呂長一尺一寸八分九厘二毫' '夷則長一尺二寸六分南呂長一尺一寸八分九厘二毫'
    check 只触开端亦无交 "$work/试本" 1 '遮正律夷則长 倍方交界[158760000,158760000)' '两来源无交1/48'
)
check_zhuyin() (
    mode=--竹音单验
    check 竹音原刊 "$original" 0 '共合108/108' '内径对下组外径24/24' '舍毫相容16/16' '管合 箫合 籥孔合 籥声合 籥黍合 笛合'
    change '應鍾長一尺○五分九厘四毫===△外徑' '應鍾長一尺一寸五分九厘四毫===△外徑'
    check 应钟寸位误加一 "$work/试本" 1 '倍律應鍾长 刊11594 算10594夏毫' '共合107/108' '依例應鍾 倍管11594'
    change '三分六厘三毫===△正律黃鍾長一尺' '三分六厘四毫===△正律黃鍾長一尺'
    check 内径增毫 "$work/试本" 1 '倍律應鍾内 刊364 算363夏毫' '内径对下组外径23/24' '孔径182夏毫'
    change '二分一厘○二分○四毫一分九厘八毫' '二分一厘一毫二分○四毫一分九厘八毫'
    check 连排尾圈 "$work/试本" 1 '半律蕤賓内 刊211 算210夏毫' '半律林鍾内 刊204 算204夏毫' '共合107/108'
    change '===△半律黃鍾長五寸大呂長四寸七分一厘九毫' '===△半律黃鍾長五寸大呂長四寸七分一厘八毫'
    check 清管牵动小架 "$work/试本" 1 '排箫14 大呂清 大9438 小4718 差2夏毫' '舍毫相容15/16'
    change '大小二等皆十六管，以筆竹' '大小二等皆十五管，以筆竹'
    check 排箫少一管 "$work/试本" 1 '各15管，复述16枚' '管合 箫有差'
    change '排簫長管當在左手，短管當在右手' '排簫長管當在右手，短管當在左手'
    check 朱宋左右分列 "$work/试本" 1 '宋蜜底16管右起' '朱长管右手，短管當在左手' '管合 箫有差'
    change '自下數至三截、五截、七截' '自下數至三截、六截、七截'
    check 中界上移 "$work/试本" 1 '孔距合2/3' '下中上 3000 6000 7000 孔径250夏毫'
    change '將紙條折作二十截' '將紙條折作二十一截'
    check 折二十一不吞余 "$work/试本" 1 '20000/7（商2857余3/21）' '孔距合0/3'
    change '三孔皆徑二分五厘也' '三孔皆徑二分四厘也'
    check 孔径两载分判 "$work/试本" 1 '折纸例孔径240 另载孔径250' '箫合 籥孔有差'
    change '六孔盡閉，緩為黃，急為林' '六孔盡閉，緩為黃，急為南'
    check 六孔改急 "$work/试本" 1 '实读急高七律6/7' '对六孔偶数步缓4/4 急2/3'
    change '啟第六孔，緩為蕤，急為大清' '啟第六孔，緩為蕤，急為大'
    check 清声退一周 "$work/试本" 1 '急列清声1' '实读急高七律6/7' '对六孔偶数步缓4/4 急3/3'
    change '啟上下二孔，緩為中也。' '啟上下二孔，緩為和也。'
    check 三孔末缓错音 "$work/试本" 1 '三孔啟上下二孔 缓應 急未载' '得6律。对六孔偶数步缓3/4 急3/3'
    change '謂有黃、林、太、南、姑、應、蕤、大' '謂有黃、林、太、南、姑、應、蕤、黃'
    check 八律重名 "$work/试本" 1 '书列8律黃林太南姑應蕤黃' '籥声有差'
    change '林鍾之均有大呂，無黃鍾，於籥' '林鍾之均有大呂，無太蔟，於籥'
    check 二均有无 "$work/试本" 1 '二均有无1/2' '籥声有差'
    change '通長二尺，容黍二合，稱重二兩，律則具二均' '通長二尺，容黍三合，稱重二兩，律則具二均'
    check 量改衡不动 "$work/试本" 1 '容得7200黍 衡得4800黍' '籥黍有差'
    change '二十四銖為兩，今之六錢' '二十三銖為兩，今之六錢'
    check 衡改量不动 "$work/试本" 1 '容得4800黍 衡得4600黍' '籥黍有差'
    change '置古求今，六乘十除' '置古求今，七乘十除'
    check 古今改率 "$work/试本" 1 '准3钱得6/5' '依古求今7乘10除得7/5' '籥黍有差'
    change '其或曰七孔者，連吹孔而言也' '其或曰八孔者，連吹孔而言也'
    check 连吹孔 "$work/试本" 1 '毛传6加吹孔得7，广雅7，重述8' '笛有差'
    change '若不比籥長出五分，' '若不比籥長出六分，'
    check 笛增量复引 "$work/试本" 1 '移用黄钟由籥得205分，由管表得206分' '笛有差'
    ( original="$here/../影本旁证/箫籥笛引文.txt"; change '一曰簫十六管' '一曰簫十五管' )
    chart_sample="$work/试本"
    check 单改隋志 "$original" 1 '隋志与阁本合3/4' '管合 箫有差'
    ( original="$here/../影本旁证/箫籥笛引文.txt"; change '故本四孔加以一' '故本五孔加以一' )
    check 赋句不借本书 "$original" 1 '赋本5加1' '笛有差'
    chart_sample=
    change '啟上下二孔，緩為中也。' '啟上下二孔，緩為中急羽也。'
    check 末式不添急 "$work/试本" 2 '上下二孔末句'
    change '二分一厘○二分○四毫一分九厘八毫' '二分一厘○一分九厘八毫'
    check 径栏少一管 "$work/试本" 2 '径栏分位'
)
check_cross() (
    mode=--同管
    held='遮斜黍正律夷則长　据5尺，[4133000/729,5670) 毫（纵九、纵十），可刊 5669 至 5669'
    check 遮尺底稿 "$original" 2 "${held}，刊缺读" '六尺齐合 47，余尺相容 1，相离 0' '唯一合刊 207，多值含刊 80，刊缺读 1，刊在界外 0，他尺无共同值 0'
    change '夷則長五寸六分六嫠九毫' '夷則長五寸六分六釐九毫'
    check 依影补读 "$work/试本" 0 "${held}，刊5669" '六尺齐合 48，余尺相容 0，相离 0'
    change '夷則長五寸六分六嫠九毫' '夷則長五寸六分六厘八毫'
    check 降一毫界不动 "$work/试本" 1 "${held}，刊5668" '六尺齐合 47，余尺相容 0，相离 1'
    change '夷則長五寸六分六嫠九毫' '夷則長五寸六分七厘'
    check 触开上界 "$work/试本" 1 "${held}，刊5670" '六尺齐合 47，余尺相容 0，相离 1' '遮夏尺正律夷則长　据5尺，他尺无共同值'
)
check_zhoujing() (
    mode=
    check 尘位开闭与两种整算 --验尘界 0 '整算闭 300000000、开 299999999，长积闭 300000001、开 300000000'
    mode=--周径
    check 两起四术 "$original" 0 '余 2/9 尘，合刊 1' '余 0/40 尘，合刊 1' '末果 70710677 至 70710680 尘，五步合 1，单取起数刊面 0，按通长真数 1' '末果 222222196 至 222222228 尘，五步合 1，单取起数刊面 0，按通长真数 1' '末果 157134840 至 157134840 尘，五步合 1，单取起数刊面 1，按通长真数 1' '末果 49999999 至 50000003 尘，五步合 1，单取起数刊面 0，按通长真数 1'
    change '徑求周術：置黃鍾倍律內徑五分，自乘得二十五分，折半得一十二分半為實' '徑求周術：置黃鍾倍律內徑五分，自乘得二十五分，折半得一十二分為實'
    check 中间少半分 "$work/试本" 1 '第2步　折半得一十二分，刊值 120000000 尘，末位余宽 0 尘，累交相离' '末果 157134840 至 157134840 尘，五步合 0'
    change '開平方法除之，得七分○七毫' '開平方法除之，得七分七毫'
    check 厘位少一圈 "$work/试本" 2 '七分七毫一絲○六微七纖'
    change '周求徑者，置周全數，九因，四十除之，所得自乘' '周求徑者，置周全數，九因，四十一除之，所得自乘'
    check 总术改除数 "$work/试本" 2 '卷二周径总术缺读'
    change '徑求周術：置黃鍾倍律外徑七分○七毫一絲○六微七纖' '徑求周術：置黃鍾倍律外徑七分○七毫一絲○六微七纖八塵'
    check 起点细读独合而两术不接 "$work/试本" 1 '起数与前项所得不同' '五步合 1，单取起数刊面 0，按通长真数 1，首句接上 0'
)
check_sibiao() (
    mode=--四表
    check 底稿四表 "$original" 2 '四栏方因　外周 162、外径 1600、内径 3200、内周 324' '外周　首接 1/1，接数同字 34/34，逐句相容 35/35' '外徑　首接 1/1，接数同字 33/34，逐句相容 34/35，相离 0，待核 1' '內徑　首接 1/1，接数同字 34/34，逐句相容 35/35' '內周　首接 1/1，接数同字 33/34，逐句相容 33/35，相离 1，待核 1' '正律蕤賓四栏同位　得 1，置 0' '半律姑洗四栏同位　得 1，置 -1' '得数共解 36/36，缺读 0；置数共解 34/36，缺读 1'
    make_sibiao_image
    check 三处依影试读 "$original" 0 '外徑　首接 1/1，接数同字 34/34，逐句相容 35/35' '內周　首接 1/1，接数同字 34/34，逐句相容 35/35，相离 0，待核 0' '得数共解 36/36，缺读 0；置数共解 36/36，缺读 0'
    change '置黃鍾倍律外周二寸二分二厘二毫二絲二忽二微二纖為實，以十億乘之，以十億○二千九百三十萬○二千二百三十六除之，得二寸一分五厘八毫九絲五忽九微八纖，為大呂。' '置黃鍾倍律外周二寸二分二厘二毫二絲二忽二微二纖為實，以十億乘之，以十億○二千九百三十萬○二千二百三十七除之，得二寸一分五厘八毫九絲五忽九微八纖，為大呂。'
    check 单句除数增一 "$work/试本" 1 '黃鍾倍律外周→大呂　置222222220+宽10，乘1000000000除1029302237' '外周　首接 1/1，接数同字 34/34，逐句相容 35/35，相离 0，待核 0，乘除异文 1'
    change '置黃鍾倍律外周二寸二分二厘二毫二絲二忽二微二纖為實，以十億乘之，以十億○二千九百三十萬○二千二百三十六除之，得二寸一分五厘八毫九絲五忽九微八纖，為大呂。' '置黃鍾倍律外周二寸二分二厘二毫二絲二忽二微二纖為實，以十億乘之，以十億○二千九百三十萬○二千二百三十六除之，得二寸一分五厘八毫九絲五忽九微八纖，為太蔟。'
    check 初步生错律 "$work/试本" 2 '黃鍾倍律外周应生大呂，实载太蔟'
    change '周求徑者，置周全數，九因，四十除之' '周求徑者，置周全數，八因，四十除之'
    check 通长除数与周径总术不合 "$work/试本" 1 '四栏周法与周求径之因不同'
)
make_sibiao_image() {
    change '姑洗半律外徑三分一厘四毫九線' '姑洗半律外徑三分一厘四毫九絲'
    cp "$work/试本" "$work/影读1"
    original="$work/影读1"
    change '蕤賓正律內周九分二厘四毫三絲' '蕤賓正律內周九分三厘四毫三絲'
    cp "$work/试本" "$work/影读2"
    original="$work/影读2"
    change '以十億承之，以十億○二千九百三十萬○二千二百三十六除之，得六分八厘' '以十億乘之，以十億○二千九百三十萬○二千二百三十六除之，得六分八厘'
    cp "$work/试本" "$work/影读3"
    original="$work/影读3"
}
check_liantui() (
    mode=
    check 合成开闭与断证 --验连推界 0 '开端初触有差，定数同点合，缺一栏缺读，缺一步乘数缺读' '界例开端 首离倍律大呂，下据倍律大呂，上据倍律黃鍾' '界例定数　最后有据且可行 半律應鍾，黄钟起数界 [2/1,2/1] 尘'
    mode=--连推
    check 底稿同起 "$original" 1 '外周得栏 首离正律太蔟，下据倍律蕤賓，上据正律太蔟' '外徑得栏 至正律黃鍾首次定为唯一黄钟起数' '外徑得栏　可约 36/36，所到缺栏 0，率断 无，首离 无，判合' '外徑置栏　可约 35/36，所到缺栏 1，率断 无，首离 无，判缺读' '內徑得栏 首离半律黃鍾，下据倍律黃鍾，上据半律黃鍾' '內周得栏　可约 29/36，所到缺栏 0，率断 半律仲呂，首离 正律南呂，判有差' '內周得置同验　可约 29/36，所到缺栏 0，率断 半律仲呂，首离 正律蕤賓，判有差'
    make_sibiao_image
    check 影读同起 "$original" 1 '外徑得置同验　可约 36/36，所到缺栏 0，率断 无，首离 无，判合' '內周得置同验　可约 36/36，所到缺栏 0，率断 无，首离 正律南呂，判有差'
    change '置黃鍾正律外徑五分為實，以十億乘之，以十億○二千九百三十萬○二千二百三十六除之，得四分八厘五毫七絲六忽五微九纖，為大呂。' '置黃鍾正律外徑五分為實，以十億乘之，以十億○二千九百三十萬○二千二百三十○除之，得四分八厘五毫七絲六忽五微九纖，為大呂。'
    check 单率改六仍逐句合 "$work/试本" 1 '外徑　首接 1/1，接数同字 34/34，逐句相容 35/35，相离 0，待核 0，乘除异文 1' '外徑得置同验　可约 36/36，所到缺栏 0，率断 无，首离 正律應鍾，判有差'
)
check_tongchang() (
    mode=--通长
    held='可刊 28061550 至 28061551 纤'
    check 通长底稿 "$original" 2 '首接 1/1，接数同字 33/34，逐句相容 34/35，相离 0，待核 1，乘除异文 0' '遮半律南呂　邻步缺据' "${held}，得栏-1，置栏1" '唯一刊纤 9，多值 24，前后无交 0，邻步缺据 1' '通長得置同验　可约 36/36，所到缺栏 1，率断 无，首离 倍律夷則，判有差'
    change '二寸八分○六毫一線五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微一纖，為無射'
    check 只依影读前得 "$work/试本" 1 '接数同字 33/34，逐句相容 35/35' "${held}，得栏1，置栏1" '通长分判　逐句有差，遮位合，全商同起有差'
    cp "$work/试本" "$work/影得"
    original="$work/影得"
    change '置無射半律通長二寸八分○六毫一絲五忽五微一纖為實' '置無射半律通長二十八分○六毫一絲五忽五微一纖為實'
    check 前后同读影页 "$work/试本" 0 '接数同字 34/34，逐句相容 35/35' '唯一刊纤 9，多值 25，前后无交 0，邻步缺据 0，可读中栏越界 0 位' '通长分判　逐句合，遮位合，全商同起有差'
    cp "$work/试本" "$work/影双"
    original="$work/影双"
    change '二十八分○六毫一絲五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微二纖，為無射'
    check 中间越一纤 "$work/试本" 1 "${held}，得栏0，置栏1" '通长分判　逐句有差，遮位有差，全商同起有差'
    change '置黃鍾倍律通長二尺為實，以十億乘之，以十億○五千九百四十六萬三千○九十四除之，得一尺八寸八分七厘七毫四絲八忽六微二纖，為大呂。' '置黃鍾倍律通長二尺為實，以十億乘之，以十億○二千九百三十萬○二千二百三十六除之，得一尺八寸八分七厘七毫四絲八忽六微二纖，為大呂。'
    check 通长错用周径刊率 "$work/试本" 1 '黃鍾倍律通長→大呂　置2000000000+宽0，乘1000000000除1029302236' '相离 1，待核 0，乘除异文 1'
)
check_mianmi() (
    mode=--面幂
    check 黄钟面幂底稿 "$original" 1 '周求冪術　共8步，首差0' '冪求周術　共8步，首差2' '徑求冪術　共5步，首差0' '冪求徑術　共5步，首差2' '黄钟面幂　六术逐句共解 4/6' '下 6249999997962/100000000，上 6249999998124/100000000' '卷三全数　19.64185503295965，尾14位，与五分径独验 1' '全数截至8位与短幂同' '幂取8位再自乘　每分100000000格，弃余38580246901，舍余38580246902' '幂取10位再自乘　每分100000000格，弃余38580246913，舍余38580246913' '幂取14位再自乘　每分100000000格，弃余38580246913，舍余38580246914'
    # 只在两条还原法里用正推的同位值做反事实试算。
    perl -pe 'if (/^(?:冪求周術：|冪求徑術：)/) { $n += s/六十九絲○一忽/六十九絲一十三忽/g } END { die "应替换两处" unless $n == 2 }' "$original" > "$work/试本"
    check 逆术换正推中数 "$work/试本" 0 '冪求周術　共8步，首差0' '冪求徑術　共5步，首差0' '黄钟面幂　六术逐句共解 6/6'
    change '六四一八五五○三二九五九六五為實' '六四一八五五○三二九五九六六為實'
    check 全数末位加一 "$work/试本" 1 '黄钟面幂　六术逐句共解 4/6' '与五分径独验 0'
    change '五分折半得二分半乘之，得' '五分折半得三分半乘之，得'
    check 单改半径 "$work/试本" 1 '两倍所刊半径与本句内径有差' '半周半徑相乘得冪術　共2步，首差2' '六术逐句共解 3/6'
    change '六十九絲○一忽，以一百六十二乘之，得六萬二千五百分，以一百除之，得六百二十五分為實，開平方法除之，得二十五分，折半得' '六十九絲一忽，以一百六十二乘之，得六萬二千五百分，以一百除之，得六百二十五分為實，開平方法除之，得二十五分，折半得'
    check 面积单数缺圈 "$work/试本" 2 '面积组位缺读'
)
check_fangliu() (
    mode=--仿六术
    check 仿术底稿 "$original" 2 '麵冪　首接 1/1，接数同字 34/34，逐句相容 31/35，相离 3，待核 1' '正律蕤賓　周幂1，径幂1，旧术1；三栏同解 得1，置0' '公比交(1558975067/1471476520, 1853944242/1749890347)，非空1' '首句所载除/乘 1059463094/1000000000，入遮率交 0' '应钟长率整段落在遮率交内 1' '周求幂与幂求周 35/35，径求幂与幂求径 35/35，两道旧术 35/35' '得 36/36，置 35/36。面幂递推另取长率 35/35'
    change '十憶○五千九百四十六萬三千○九十四除之' '十億○五千九百四十六萬三千○九十四除之'
    check 夷则依影读億 "$work/试本" 1 '逐句相容 32/35，相离 3，待核 0' '应钟长率整段落在遮率交内 1'
    cp "$work/试本" "$work/仅卷三影读"
    (
        original="$work/仅卷三影读"
        change '蕤賓正律內周九分二厘四毫三絲' '蕤賓正律內周九分三厘四毫三絲'
        check 跨卷两处影读 "$work/试本" 1 '逐句相容 32/35，相离 3，待核 0' '得 36/36，置 36/36。面幂递推另取长率 35/35'
    )
    change '得一十八分五十三厘九十四毫四十二絲四十一忽，為大呂' '得一十八分五十三厘九十四毫四十二絲九十一忽，為大呂'
    check 单改大吕前得 "$work/试本" 2 '接数同字 33/34' '倍律大呂　周幂1，径幂1，旧术1；三栏同解 得1，置1' '非空0' '应钟长率整段落在遮率交内 0'
    change '右乃無射倍律積算【置無射倍律積算進一位為實，以應鍾倍律積算為法除之，得應鍾。】一○五九四六三' '右乃無射倍律積算【置無射倍律積算進一位為實，以應鍾倍律積算為法除之，得應鍾。】一○五八四六三'
    check 单改卷一长率 "$work/试本" 2 '公比交(1558975067/1471476520, 1853944242/1749890347)，非空1' '应钟长率整段落在遮率交内 0' '得 36/36，置 35/36。面幂递推另取长率 0/35'
    mode=
    check 宽幂与开闭界 --验仿界 0 '宽幂三栏　周1，径1，旧1，同0；开界0，闭点1'
)
check_shiji() (
    mode=--实积
    check 实积底稿 "$original" 0 '實積　首接 1/1，接数同字 34/34，逐句相容 35/35' '内径独起包含在首乘余宽内 1' '书面点 35/36，首格1，首离倍律大呂；留余共解 36/36，内径独起 36/36' '下据倍律大呂，上据倍律應鍾；原刊之后再截六位，可刊086181至373952'
    change '六四一八五五○三二九五九六五為實' '六四一八五五○三二九五九六四為實'
    check 首幂末位减一 "$work/试本" 1 '内径独起包含在首乘余宽内 0' '实积同起　书面点 20/36，首格0' '留余共解 0/36，内径独起 36/36'
    change '一百○二絲七百八十六忽，為應鍾' '一百○二絲七百八十七忽，為應鍾'
    check 实积末格加一 "$work/试本" 1 '半律應鍾实积　首乘书面点0，留余累计共解0，内径独起0' '留余共解 35/36，内径独起 35/36'
    change '置黃鍾倍律實積三千九百二十八分三百七十一厘○○六毫五百九十一絲九百三十忽○為實' '置黃鍾倍律實積三千九百二十八分三百七十一厘○○六毫五百九十一絲九百三十忽為實'
    check 实积忽后少圈 "$work/试本" 2 '立方分三位组或位后占圈缺读'
)
check_michangji() (
    mode=--幂长积
    check 幂长积底稿 "$original" 2 '半律無射幂长合积　得-1，置1；遮通长据幂积得栏，可刊28061551至28061551纤' '得合35/36，得缺1；置合36/36，置缺0。遮长唯一整纤30/36'
    change '二寸八分○六毫一線五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微一纖，為無射'
    check 无射前得依影 "$work/试本" 0 '半律無射幂长合积　得1，置1' '得合36/36，得缺0；置合36/36，置缺0'
    change '二寸八分○六毫一線五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微○纖，為無射'
    check 无射前得少一纤 "$work/试本" 1 '半律無射幂长合积　得0，置1；遮通长据幂积得栏，可刊28061551至28061551纤' '得合35/36，得缺0；置合36/36'
)
check_jilicheng() (
    mode=--积立成
    check 实积立成底稿 "$original" 0 '实积立成　短表得置36/36，逐句短率11/36（首离倍律大呂），卷一无射刊点36/36，长率两端同格36/36'
    change '黃鍾三九二八三七一○○六五九一九三○六九' '黃鍾三九二八三七一○○六五九一九三○六八'
    check 只动倍黄钟第十八位 "$work/试本" 1 '倍律黃鍾　刊392837100659193068，短表得置1，逐句短率0，无射刊点0，长率两端0' '长率两端同格35/36'
    change '一一二二四六二○四八三○九三七二九八一四三三五三三' '一一二二四六二○四八三○九三七二九八○○○○○○○'
    check 无射长率截到逐句短率 "$work/试本" 1 '短表得置36/36，逐句短率11/36（首离倍律大呂），卷一无射刊点11/36'
    change '一一二二四六二○四八三○九三七二九八一四三三五三三' '一一二二四六二○四八三○九三七二九八一五○三三三○'
    check 无射刊点合而上端出格 "$work/试本" 1 '卷一无射刊点36/36，长率两端同格35/36'
    change '黃鍾○二四五五二三一八七九一一九九五六六' '黃鍾二四五五二三一八七九一一九九五六六'
    check 半黄钟删前置圈 "$work/试本" 2 '半律黃鍾' '实积立成十八位缺读'
)
check_liulan() (
    mode=--六栏立成
    check 六栏底稿 "$original" 2 '实刊独算167/168，按夹注展开独算214/216，对前得215/216，对后置214/216，得置缺2' \
        '正律黃鍾內周 刊011111111111111121，较下界-1，较上界-1，借栏0' \
        '半律黃鍾外周 刊011111111111111121，较下界-1，较上界-1，借栏1' '半律黃鍾外周 独算011111111111111111，刊减算10个末位'
    change '【與半律外周同】' '【與半律內周同】'
    check 夹注错指 "$work/试本" 2 '应见「【與半律外周同】」'
    change '二一【與半律外周同】' '一【與半律外周同】'
    check 共用格失一位 "$work/试本" 2 '正律黃鍾內周未读足十八位'
    change '二一【與半律外周同】' '一一【與半律外周同】'
    cp "$work/试本" "$work/立成依影"
    original="$work/立成依影"
    check 只改实刊依影 "$original" 2 '实刊独算168/168，按夹注展开独算216/216，对前得215/216，对后置214/216，得置缺2'
    change '二寸八分○六毫一線五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微一纖，為無射'
    cp "$work/试本" "$work/通长依影"
    original="$work/通长依影"
    change '姑洗半律外徑三分一厘四毫九線' '姑洗半律外徑三分一厘四毫九絲'
    cp "$work/试本" "$work/外径依影"
    original="$work/外径依影"
    change '蕤賓正律內周九分二厘四毫三絲' '蕤賓正律內周九分三厘四毫三絲'
    cp "$work/试本" "$work/六栏齐影"
    original="$work/六栏齐影"
    check 长短四处依影 "$original" 0 '实刊独算168/168，按夹注展开独算216/216，对前得216/216，对后置216/216，得置缺0'
    change '一一【與半律外周同】' '二一【與半律外周同】'
    check 短表齐而共用格仍差 "$work/试本" 1 '实刊独算167/168，按夹注展开独算214/216，对前得216/216，对后置216/216，得置缺0'
    change '倍律通長：（尺寸分）黃鍾二○○○○○○○○○○○○○○○○○' '倍律通長：（尺寸分）黃鍾一九九九九九九九九九九九九九九九九九'
    check 倍黄钟定长退一末位 "$work/试本" 1 '倍律黃鍾通長 独算200000000000000000，刊减算-1个末位' '实刊独算167/168，按夹注展开独算215/216，对前得215/216，对后置215/216，得置缺0'

)
check_sanzutonglv() (
    mode=
    check 同律收界五例 --验同律界 0 '定点在下端　成界1，有差0，缺0' '开上随后　成界0，有差1，缺0' '开上在先　成界0，有差1，缺0' '三组全缺　成界0，有差0，缺3' '有缺且余栏相离　成界0，有差1，缺1'
    mode=--三组同律
    check 三组七栏底稿 "$original" 2 '三组得数無射 缺读半律通長' '三组置数姑洗 缺读半律外徑' \
        '三组置数蕤賓 面幂平方无交，下据倍律外周，上据正律內周' \
        '按得数　全合11/12，有差0，余值相容而缺读1' '按置数　全合10/12，有差1，余值相容而缺读1'
    change '二寸八分○六毫一線五忽五微一纖，為無射' '二十八分○六毫一絲五忽五微一纖，為無射'
    cp "$work/试本" "$work/同律通长"
    original="$work/同律通长"
    change '姑洗半律外徑三分一厘四毫九線' '姑洗半律外徑三分一厘四毫九絲'
    cp "$work/试本" "$work/同律外径"
    original="$work/同律外径"
    check 只除两处缺读 "$original" 1 '按得数　全合12/12，有差0，余值相容而缺读0' \
        '按置数　全合11/12，有差1，余值相容而缺读0' '三组置数蕤賓 面幂平方无交'
    change '蕤賓正律內周九分二厘四毫三絲' '蕤賓正律內周九分三厘四毫三絲'
    cp "$work/试本" "$work/同律齐影"
    original="$work/同律齐影"
    check 三处依影七栏 "$original" 0 '按得数　全合12/12，有差0，余值相容而缺读0' \
        '按置数　全合12/12，有差0，余值相容而缺读0'
    # 只换卷三实积短表里的前得、后置各一次；其他卷可能另有相同词。
    shift_ji() {
        OLD="$1" NEW="$2" perl -0777 -pe '
            BEGIN { $a=$ENV{OLD}; $b=$ENV{NEW} }
            $n=s{(次求三十六律實積真數，)(.*?)(新法倍、正、半律，通長、周、徑、冪、積，算率立成。)}{
                ($h,$m,$t)=($1,$2,$3); $m=~s/\Q$a\E/$b/g==2 or die "expected two volume cells"; $h.$m.$t
            }gse;
            die "expected one volume table" unless $n==1' "$original" > "$work/试本"
        cp "$work/试本" "$work/改积"
        original="$work/改积"
    }
    shift_ji '二千七百七十七分七百七十七厘' '二千七百九十三分七百七十七厘'
    check 只移倍夹钟容积 "$original" 1 '三组得数夾鍾 实积平方无交，下据倍律實積，上据正律實積' \
        '三组置数夾鍾 实积平方无交' '按置数　全合11/12，有差1，余值相容而缺读0'
    shift_ji '六百九十四分四百四十四厘' '六百九十八分四百四十四厘'
    shift_ji '一百七十三分六百一十一厘' '一百七十四分六百一十一厘'
    check 容积三组同比同移 "$original" 1 '三组得数夾鍾 三类各自有交，长乘面幂与实积无交' \
        '三组置数夾鍾 三类各自有交，长乘面幂与实积无交' \
        '按得数　全合11/12，有差1，余值相容而缺读0' '按置数　全合11/12，有差1，余值相容而缺读0'
)
check_beizheng() (
    mode=--半律倍正
    check 三半倍正 "$original" 0 '先截再倍93644260纤，全分数先倍再截93644261纤' '三条半律对辰分3/3，另段正律对全商3/3，正律落入刊半倍界3/3，先截半律再倍合刊0/3'
    change '大呂長九寸三分六厘四毫四絲二忽六微一纖有奇' '大呂長九寸三分六厘四毫四絲二忽六微○有奇'
    check 正律改作先截再倍 "$work/试本" 1 '三条半律对辰分3/3，另段正律对全商2/3，正律落入刊半倍界3/3，先截半律再倍合刊1/3'
    change '四寸一分六厘一毫九絲六忽七微一纖。求正律' '四寸一分六厘一毫九絲六忽七微二纖。求正律'
    check 夹钟半律多一纤 "$work/试本" 1 '三条半律对辰分2/3，另段正律对全商3/3，正律落入刊半倍界2/3'
)
check_caijiu() (
    mode=--蔡九因
    check 蔡氏别法底稿 "$original" 0 '林鍾九因　置66666666纤，足数至纤66666666余2/3纤' '书面末位商5余99999994/100000000，弃余5，舍余6，原句异0处' '足数逐位「6 5 8 3 4 6 」末位合数393216' '蔡段别法置数与足数逐位核书12/12；仅依书面置数，末位弃余同书1/12，舍余同书12/12'
    change '六寸六分六厘六毫六絲六忽六微六纖為實，九因一遍，命作六寸。' '六寸六分六厘六毫六絲六忽六微七纖為實，九因一遍，命作六寸。'
    check 林钟置数增纤 "$work/试本" 1 '林鍾九因　置66666667纤，足数至纤66666666余2/3纤' '书面末位商6余3/100000000，弃余6，舍余6，原句异1处' '足数逐位核书11/12'
    change '又九因一遍至忽位住，得六忽；共得六寸五分八厘三毫四絲六忽。' '又九因一遍至忽位住，得五忽；共得六寸五分八厘三毫四絲六忽。'
    check 仲吕只改第六商 "$work/试本" 1 '逐位位商有差，刊5忽，算6忽' '足数逐位核书11/12'
    change '共得六寸五分八厘三毫四絲六忽。' '共得六寸五分八厘三毫四絲五忽。'
    check 仲吕只改总句 "$work/试本" 1 '共得有差，刊5忽，算6忽' '足数逐位核书11/12'
    change '別法置黃鍾長一尺為實，九因一遍退位，命作九寸。' '別法置黃鍾長十寸為實，九因一遍退位，命作九寸。'
    check 黄钟同数换刊位 "$work/试本" 1 '黄钟置数所刊「十寸」，原术以一尺退位' '足数逐位核书11/12'
)
# 仍由各专题造样。只合并开炉，不合并判词或期望。
fast_suite() (
    suite=$1
    case "$suite" in
        律准) sample="$here/../影本旁证/王朴律准两载.txt" ;;
        舞学) sample="$here/../影本旁证/舞学对读.txt" ;;
        十八首) sample="$here/../影本旁证/哈佛本第九册/046至050操缦十八题.txt" ;;
        乡饮) sample="$here/../影本旁证/乡饮对读.txt" ;;
        外五) sample="$here/../影本旁证/外五对读.txt" ;;
        篪|革木|容黍|嘉量|平衡|审度|钱尺|两尺|文利) sample= ;;
        蔡围) sample="$here/../影本旁证/律吕新书围径.txt" ;;
        太常) sample="$here/../影本旁证/太常四谱.txt" ;;
        五音谱) sample="$here/../影本旁证/五音谱类.txt" ;;
        御制) sample="$here/../影本旁证/御制释奠.txt" ;;
        横笛) sample="$here/../影本旁证/七始笛谱.txt" ;;
        河图) sample="$here/../影本旁证/河图五方.txt" ;;
        南风) sample="$here/../影本旁证/南风两格影录.txt" ;;
        试竹) sample="$here/../影本旁证/试竹旁证.txt" ;;
        十八应) sample="$here/../影本旁证/十八应合读.txt" ;;
        琴字) sample="$here/../影本旁证/十八首逐字影录.txt" ;;
        合节) sample="$here/../影本旁证/操缦合节影录.txt" ;;
        笙随) sample="$here/验例/笙随试记.txt" ;;
        瑟旁) sample="$here/../影本旁证/关雎瑟旁复量.txt" ;;
        末简) sample="$here/../影本旁证/舂牍末简影录.txt" ;;
        七品|律差) sample="$here/../影本旁证/外一尺律旁证.txt" ;;
        丝音) sample="$here/../影本旁证/尔雅瑟制.txt" ;;
        金石) sample="$here/../影本旁证/钟制影录.txt" ;;
        匏土) sample="$here/../影本旁证/笙竽埙影录.txt" ;;
        竹音) sample="$here/../影本旁证/箫籥笛引文.txt" ;;
        三调) sample="$here/../影本旁证/三调主声三载.txt" ;;
        歌诗) sample="$here/../影本旁证/歌诗与乐舞九段.txt" ;;
        *) exit 2 ;;
    esac
    joined=0
    separate=0
    check() {
        case "$3" in
            2) separate=$((separate+1)); group="$work/炉缺$separate"; idx=1 ;;
            *) joined=$((joined+1)); group="$work/炉联"; idx=$joined ;;
        esac
        mkdir -p "$group"
        cp "$2" "$group/书$idx"
        if [ "$suite" != 篪 ] && [ "$suite" != 革木 ] && [ "$suite" != 容黍 ] && [ "$suite" != 嘉量 ] && [ "$suite" != 平衡 ] && [ "$suite" != 审度 ] && [ "$suite" != 钱尺 ] && [ "$suite" != 两尺 ] && [ "$suite" != 文利 ]; then cp "${chart_sample:-$sample}" "$group/旁$idx"; fi
        if [ "$suite" = 舞学 ]; then cp "$page_sample" "$group/影$idx"; fi
        printf '%s' "$idx" > "$group/总"
        printf '%s\n' "$1" > "$group/名$idx"
        printf '%s\n' "$3" > "$group/码$idx"
        shift 3
        printf '%s\n' "$@" > "$group/期$idx"
    }
    case "$suite" in
        律准) check_lvzhun ;;
        舞学) check_wuxue ;;
        十八首) check_shiba ;;
        乡饮) check_xiang ;;
        外五) check_waiwu ;;
        容黍) check_rongshu ;;
        嘉量) check_jialiang ;;
        平衡) check_pingheng ;;
        审度) check_shendu ;;
        钱尺) check_qianchi ;;
        革木) check_gemu ;;
        篪) check_chi ;;
        蔡围) check_caiwei ;;
        太常) check_taichang ;;
        五音谱) check_wuyin ;;
        御制) check_yuzhi ;;
        横笛) check_hengdi ;;
        河图) check_hetu ;;
        南风) check_nanfeng ;;
        试竹) check_shizhu ;;
        十八应) check_shibaying ;;
        琴字) check_qinzi ;;
        合节) check_hejie ;;
        笙随) check_shengsui ;;
        瑟旁) check_sepang ;;
        末简) check_mojian ;;
        七品) check_qipin ;;
        律差) check_lvcha ;;
        文利) check_wenli ;;
        两尺) check_liangchi ;;
        丝音) check_siyin ;;
        金石) check_jinshi ;;
        匏土) check_paotu ;;
        竹音) check_zhuyin ;;
        三调) check_sandiao ;;
        歌诗) check_geshi ;;
    esac
    for group in "$work"/炉*; do
        total=$(cat "$group/总")
        got=0
        "$here/复跑.sh" "--验${suite}" "$group" > "$group/回单" 2>&1 || got=$?
        # 复跑按末行定退出码，前面的每例另查各自的末行。
        if [ "$got" != "$(cat "$group/码$total")" ]; then cat "$group/回单" >&2; exit 1; fi
        (
            cd "$group"
            awk -v total="$total" -v mark="【${suite}例" '
                index($0,mark)==1 {
                    if (n) close("实" n)
                    ++n
                    if ($0 != mark n "】") exit 1
                    next
                }
                n { print > ("实" n) }
                END { if (n != total) exit 1 }
            ' 回单
            idx=1
            while [ "$idx" -le "$total" ]; do
                label=$(cat "名$idx")
                # 同炉首例是未改的底稿，全文核到主卷留下的每一格。
                if [ "$idx" -eq 1 ] && [ "$group" = "$work/炉联" ]; then
                    if [ "$suite" = 十八首 ]; then
                        cmp "$here/验例/十八首四义回单.txt" "实$idx"
                    elif [ "$suite" = 瑟旁 ]; then
                        cmp "$here/验例/瑟旁复量回单.txt" "实$idx"
                    else
                        cmp "$here/验例/${suite}原刊回单.txt" "实$idx"
                    fi
                fi
                if [ "$suite" = 瑟旁 ] && [ "$idx" -eq 2 ] && [ "$group" = "$work/炉联" ]; then
                    cmp "$here/验例/瑟旁初量回单.txt" "实$idx"
                fi
                if { [ "$suite" = 匏土 ] || [ "$suite" = 金石 ]; } && [ "$idx" -eq 2 ] && [ "$group" = "$work/炉联" ]; then
                    cmp "$here/验例/${suite}照影回单.txt" "实$idx"
                fi
                case "$(cat "码$idx")" in 0) want=合 ;; 1) want=有差 ;; 2) want=缺读 ;; esac
                if [ "$(tail -n 1 "实$idx")" != "$want" ]; then echo "$label 应得 $want" >&2; exit 1; fi
                while IFS= read -r line; do
                    grep -F -e "$line" "实$idx" >/dev/null || { echo "$label 缺 $line" >&2; exit 1; }
                done < "期$idx"
                echo "$label 通过（${want}）"
                idx=$((idx+1))
            done
        )
    done
)
# 仅按需读取另版谱位。日常道码复算不依赖 C++。
check_grid() (
    mode=--十八首对格
    table=$1
    chart_sample="$here/验例/十八首四义回单.txt"
    check 四义对旧表 "$table" 1 '相同828/1044格，未比图框' '仅对照按而道码和216格，其他差0格'
    original=$table
    headcell=$(printf '谱格\t46\t10\t1\t3\t16\t1\t4\t水\t按\t')
    change "${headcell}1" "${headcell}2"
    check 和差另错弦 "$work/试本" 1 '相同828/1044格' '仅对照按而道码和215格，其他差1格'
    chart_sample="$here/验例/十八首原刊回单.txt"
    check 原表逐格 "$table" 0 '相同1044/1044格，未比图框'
    original=$table
    cell=$(printf '谱格\t46\t10\t1\t3\t13\t1\t5\t清\t撮\t3+')
    change "${cell}1" "${cell}2"
    check 首题齐撮异弦 "$work/试本" 1 "${cell}1" "${cell}2" '相同1043/1044格'
    last=$(printf '谱格\t50\t9\t7\t5\t13\t2\t13\t足\t撮\t5+7\t')
    awk -v key="$last" 'index($0,key)!=1' "$table" > "$work/少格"
    check 末题少格 "$work/少格" 2 '对照表少格或错行'
    awk -v key="$last" '{print} index($0,key)==1 {print}' "$table" > "$work/多格"
    check 末题多格 "$work/多格" 2 '对照表多格'
    original=$chart_sample
    chart_sample="$work/试本"
    change '13足撮5+7' '13足撮5+6'
    check 道码末格异弦 "$table" 1 '5+6' '5+7' '相同1043/1044格'
)
check_wuxue() (
    mode=--舞学
    chart_sample="$here/../影本旁证/舞学对读.txt"
    page_sample="$here/../影本旁证/哈佛本第九册/088至090二南与再辞.txt"
    check 舞学原刊 "$original" 1 \
        '十议目录序名10/10，卷九9议合1，舞声另含2拟谱，卷十「人舞舞譜」承末议合1' \
        '舞佾独用2佾，制合1，等第4/4，引注4/4，朱按4/4，乡乐3/3' \
        '四表逐成0→1→2→3→2→1→0→1→2→3，合9/9。六成距南0，七成借读1合1，八成距南2，九成距南3段' \
        '表距礼书100及50步，朱引100及50步，周礼100及50步，名数合1。朱按不必50步，太常殿内立定1、无表1，舞距留空' \
        '兔罝第2章，底题「二立早」，影题「二章」' '兔罝章题合2/3，实配12句48格，底对经7/12，底对影7/12，影对经12/12' \
        '羔羊章题合3/3，实配12句48格，底对经11/12，底对影11/12，影对经12/12' \
        '底「箱、鞞」8声，影「鼓鞞」8声，数量合1，字合0' '兔罝句毕鼓鞞推96声' '羔羊句毕鼓鞞推96声' \
        '宋三变16/16/17令，朱引首变16令，同字10/16，令数合1，首变进位合1' '宋三变16/17/15令，朱引首变16令，同字13/16' \
        '宋史文舞第2变17令，明写進一步在2,6,12,' '对朱引再辞合1' \
        '名辞4/4，释名4/4，孟子四端4/4' '目8，分5加3，复数合1，列号12/12。四端与五常共辞4/4，白虎通五常5/5，三纲回指3/3，两端3/3' \
        '舞学十议，目录1，舞佾1，舞表1，二南0，宋舞0，人舞1'
    change '五、舞佾' '八、舞佾'
    check 目录移号 "$work/试本" 1 '十议目录序名9/10' '目录0，舞佾1'
    change '九、舞衣十、舞譜' '九、舞衣十、舞衣'
    check 末议重名 "$work/试本" 1 '承末议合0'
    change '△舞衣
' '△舞人△舞衣
'
    check 多设末小题 "$work/试本" 1 '卷九10议合0'
    change '八八六十四人。」「『諸侯' '八八六十三人。」「『諸侯'
    check 佾注少人 "$work/试本" 1 '引注天子用8，8×8得64，载63人，合0' '引注3/4，朱按4/4'
    change '士用二二如四' '士用二三如四'
    check 士用长方 "$work/试本" 1 '朱按士用2，2×3得6，载4人，合0' '舞佾0，舞表1'
    change '大夫用四四一十六' '大夫用二八一十六'
    check 同积非方 "$work/试本" 1 '朱按大夫用4，2×8得16，载16人，合0'
    change '佾六人，共三十六人' '佾六人，共三十五人'
    check 乡乐少人 "$work/试本" 1 '乡乐諸侯，6列各6人，实乘36，载35，合0' '乡乐2/3'
    change '今此舞譜獨用二佾' '今此舞譜獨用四佾'
    check 改初习佾数 "$work/试本" 1 '舞佾独用4佾，制合0'
    change '語舞佾之等，則天子八' '語舞佾之等，則天子六'
    check 等第改数 "$work/试本" 1 '等第3/4，引注4/4'
    change '大夫用四四一十六' '大夫用四四
一十六'
    check 大夫乘句断行 "$work/试本" 1 '朱按大夫用4，4×4得16，载16人，合1' '舞佾1，舞表1'
    change '士用二二如四' '士用二二如'
    check 士乘句缺数 "$work/试本" 2 '舞佾乘句缺人数'
    change '自一表至二表為四成' '自南表至二表為四成'
    check 折返未另起 "$work/试本" 1 '第4成，刊4成，南表至二表，距南0至2段，承前应到2，合0' '合8/9' '舞表0'
    change '自二表至三表為八成' '自三表至三表為八成'
    check 七成借位不接 "$work/试本" 1 '七成借读2合0' '合7/9'
    change '至北表為九成' '至北表為八成'
    check 易末成号 "$work/试本" 1 '第9成，刊8成' '合8/9' '九成距南3段'
    change '自二表至三表為二成' '自二表至五表為二成'
    check 出界表号 "$work/试本" 2 '表号越界'
    change '司馬之四表，三表百步' '司馬之四表，三表九十步'
    check 百步错九十 "$work/试本" 1 '表距礼书90及50步，朱引100及50步，周礼100及50步，名数合0'
    change '不必五十步而立一表' '不必六十步而立一表'
    check 不必误作另数 "$work/试本" 1 '朱按不必60步' '舞表0'
    change '不設四表，亦無進退之容' '仍設四表，亦無進退之容'
    check 殿内误设表 "$work/试本" 1 '太常殿内立定1、无表0' '舞表0'
    change '《周南》《兔罝》譜黃鍾之角【姑洗起調' '《周南》《兔罝》譜黃鍾之角【仲呂起調'
    check 兔罝易起律 "$work/试本" 1 '按黄钟均推姑洗，刊仲呂起姑洗毕，合0' '首末对题0/3'
    change '兔買椽之丁丁' '兔罝椓之丁丁'
    check 兔首两句改影字 "$work/试本" 1 '底对经9/12，底对影9/12'
    change '二立早【播靴' '三章【播靴'
    check 兔次章错位 "$work/试本" 1 '兔罝题3章每章4句，合0' '兔罝章句或鼓数有差，不推全篇总声'
    change '兔買椽之丁丁' '兔買椽之丁'
    check 兔首缺字 "$work/试本" 1 '实15字' '实配8句32格' '兔罝章句或鼓数有差，不推全篇总声'
    change '二立早【播靴三通' '二立早【播靴二通'
    check 兔次章少通 "$work/试本" 1 '章首共8通，合内九2/3'
    change '一章之首，播跳三通' '一章之首，播跳四通'
    check 合乐章首改通 "$work/试本" 1 '章首共9通，合内九0/3'
    change '每一句畢，朄鼓一聲，應鞞一聲' '每一句畢，朄鼓一聲，應鞞二聲'
    check 应鞞加一 "$work/试本" 1 '朄1、大3、每击应2，推12声' '羔羊章句或鼓数有差，不推全篇总声'
    change '朄鼓一聲，大鼓三聲，皆以應鞞間之。箱' '朄鼓二聲，大鼓二聲，皆以應鞞間之。箱'
    check 同声异分 "$work/试本" 1 '朄2、大2、每击应1，推8声' '影「鼓鞞」8声，数量合0' '羔羊章句或鼓数有差，不推全篇总声'
    change '五絨委蛇委蛇' '五緎委蛇委蛇'
    check 羊字校影 "$work/试本" 1 '底对经12/12，底对影12/12，影对经12/12'
    change '《羔羊》三章，章四句' '《羔羊》二章，章四句'
    check 羊题章数变 "$work/试本" 1 '羔羊题2章每章4句，合0' '羔羊章句或鼓数有差，不推全篇总声'
    change '左手推出，為再辭' '左手推後，為再辭'
    check 再辞试从宋 "$work/试本" 1 '同字14/16' '对朱引再辞合0'
    change '再鼓，皆舞，進一步，正立。再鼓，皆稍前' '再鼓，皆舞，進二步，正立。再鼓，皆稍前'
    check 文舞进字不再一步 "$work/试本" 1 '朱引文舞第1变16令，明写進一步在7,12,' '首变进位合0'
    change '再鼓，各退身復位' '再鼓，再鼓，各退身復位'
    check 重鼓中空 "$work/试本" 2 '再鼓空令'
    change '八勢為目，象五常' '七勢為目，象五常'
    check 人舞八目改额 "$work/试本" 1 '目7，分5加3，复数合0' '人舞0'
    change '七曰仰瞻勢' '六曰仰瞻勢'
    check 人舞同号 "$work/试本" 1 '列号11/12' '人舞0'
    change '送搖招邀。上轉' '送搖招邀邀。上轉'
    check 释名字多一 "$work/试本" 1 '题「送搖招邀邀」' '人舞0'
    change '上轉若邀賓之勢' '上轉若送賓之勢'
    check 改邀为送 "$work/试本" 1 '释名3/4' '人舞0'
    change '轉周勢，象篤實之信' '轉周勢，象篤實之仁'
    check 转周改德 "$work/试本" 1 '白虎通五常4/5' '人舞0'
    change '上轉勢，象惻隱之仁' '上轉勢，象惻隱之信'
    check 四端换德 "$work/试本" 1 '孟子四端3/4' '四端与五常共辞3/4' '人舞0'
    change '夫為妻綱之象' '夫為子綱之象'
    check 三纲易属 "$work/试本" 1 '三纲回指3/3，两端2/3' '人舞0'
    change '仰瞻勢表親愛' '仰瞻勢表和順'
    check 三纲回指失配 "$work/试本" 1 '三纲回指2/3，两端3/3' '人舞0'
    change '轉之一言，眾妙之門也。' ''
    check 去四转释尾 "$work/试本" 2 '轉之一言，眾妙之門也。'
    change '《周禮》所謂小舞，蓋此類雲。' '《周禮》所謂小舞，蓋此類雲。另有文字。'
    check 人舞末句多文 "$work/试本" 2 '人舞末句后另有文字'
    change '△舞器
' '△舞人△舞器
'
    check 拟谱错居 "$work/试本" 2 '拟谱错居'
    bookpath=$original
    original=$chart_sample
    chart_sample="$work/试本"
    change '又五十步為一表。' '又六十步為一表。'
    check 周礼末距换数 "$bookpath" 1 '周礼100及60步，名数合0'
    change '施于中林' '施於中林'
    check 诗经多一异读 "$bookpath" 1 '底对经8/12，底对影7/12，影对经11/12'
    change '再鼓皆三謙躬而授之正立節樂則蹲' '再鼓皆三謙再鼓躬而授之正立節樂則蹲'
    check 改宋三变末令数 "$bookpath" 1 '宋三变16/17/16令' '令数合0'
    change '再鼔各前進' '再鼓各前進'
    check 宋史两鼓字同读 "$bookpath" 1 '武舞《威加四海之舞》，题合1，宋三变16/16/17令，朱引首变16令，同字10/16'
    change '惻隱之心，仁之端也；羞惡之心，義之端也' '羞惡之心，義之端也；惻隱之心，仁之端也'
    check 孟子前两端换序 "$bookpath" 1 '孟子四端4/4' '人舞1'
    change '羞惡之心，義之端也' '惻隱之心，仁之端也'
    check 孟子重复一端 "$bookpath" 1 '孟子四端3/4' '人舞0'
    change '五常者何謂仁義禮智信也' '五常者何謂仁義禮智仁也'
    check 五常信改仁 "$bookpath" 1 '白虎通五常4/5'
    change '父為子綱' '父為臣綱'
    check 白虎通易属 "$bookpath" 1 '三纲回指3/3，两端2/3'
    chart_sample=$original
    original=$page_sample
    page_sample="$work/试本"
    change '施于中逵 蕤姑應南' '施于中逵 蕤黃應南'
    check 影谱中格易律 "$bookpath" 1 '兔罝第2章圈律异于留样，第6格' '圈对留样并同首章47/48，首末对题3/3'
    change '首章
羔羊之皮 姑黃蕤姑' '首章
羔羊之皮 黃黃蕤姑'
    check 影谱首律错 "$bookpath" 1 '羔羊第1章圈律异于留样，第1格' '首末对题2/3'
    change '素絲五緎 南姑黃姑' '素絲五絨 南姑黃姑'
    check 影字留差 "$bookpath" 1 '底对经11/12，底对影12/12，影对经11/12'
    change '左手推出為再辭' '左手推後為再辭'
    check 影令从宋 "$bookpath" 1 '对朱引再辞合0' '同字13/16'
    change '施于中林 蕤姑應南' '施于中林 蕤姑○南'
    check 影格缺读 "$bookpath" 2 '圈律字'
    page_sample=$original
    # 仅在试本中令三方同字，验证有差可以消去。改字范围限于拟谱和宋制两段。
    sed -e '/^△擬《周南》/,/△舞容/{
        s/兔買椽之丁丁/兔罝椓之丁丁/
        s/公侯幹城/公侯干城/
        s/二立早/二章/
        s/施於中/施于中/g
        s/素絲五絨/素絲五緎/
        s/箱、鞞共八聲/鼓、鞞共八聲/
    }' -e '/^「宋制，武舞曰/,/^「文舞曰/{
        s/幹/干/g
        s/持於荷戈/持干荷戈/
        s/轉麵/轉面/g
        s/少卻身/少郤身/
        s/僥身/俛身/
    }' "$bookpath" > "$work/同字"
    check 仅余再辞 "$work/同字" 1 '同字16/16' '同字15/16' '二南1，宋舞0，人舞1'
    original=$chart_sample
    change '左手推後為再辭' '左手推出為再辭'
    chart_sample="$work/试本"
    check 人造三方同字 "$work/同字" 0 '舞学十议，目录1，舞佾1，舞表1，二南1，宋舞1，人舞1'
)

check_shiba() (
    mode=--十八首
    check 十八题原样 "$original" 0 \
        '外八题18首，先10徽后9徽，口诀合1。呼1口配1段，吸1口配1段，合1' \
        '清段长16字，逗位6,10,兮位6,10,16,省后13字，齐撮位5,8,13,长短词对影录合1' \
        '浊段长16字，逗位6,10,兮位6,10,16,省后13字，齐撮位5,8,13,长短词对影录合1' \
        '内七16及13字，外八16及13字，影录16及13字，题合1，齐撮与谱列合1' \
        '4水和1' '8水和1' '14我和1' '7水和1' '12我和1' '第1题 第46页，10徽按1散3' '5清撮3+1' '第10题 第48页，9徽按1散4' \
        '第18题 第50页，9徽按7散5' '13足撮5+7' '反查命中18/18题，只验编号' \
        '影题18，十徽9、九徽9，按散题序合18/18。展开1044字位，其中齐撮108位，双弦各计共1152弦次'
    change_row 1656 '和者，散聲相生' '和者，按聲相生'
    check 十八首和义改按 "$work/试本" 1 '内六琴义3/4' '展开0字位'
    change_row 3001 '別傅譜雲『風清月朗聲' '別傅譜雲『風清月清聲'
    check 十八首朗易清 "$work/试本" 1 '两路同0' '展开0字位'
    change '五音操縵共十八首' '五音操縵共十七首'
    check 十八题名少一 "$work/试本" 1 '外八题17首' '展开0字位'
    change '惟角音按九徽，其餘皆按十徽' '惟角音按十徽，其餘皆按十徽'
    check 角徽误植 "$work/试本" 1 '先10徽后9徽，口诀合0' '展开0字位'
    change '方去九徽尋。」' '方去十徽尋。」'
    check 寻徽不换 "$work/试本" 1 '先10徽后10徽，口诀合0'
    change '笙吹出一口氣，琴彈' '笙吹出二口氣，琴彈'
    check 呼气改二 "$work/试本" 1 '呼2口配1段，吸1口配1段，合0' '展开0字位'
    change '十三字操縵用正、應、和、同四字' '十二字操縵用正、應、和、同四字'
    check 内七短题改十二 "$work/试本" 1 '内七16及12字' '题合0，齐撮与谱列合1' '展开0字位'
    change '十三字者，弦聲有間斷' '十四字者，弦聲有間斷'
    check 外八短题改十四 "$work/试本" 1 '外八16及14字' '题合0'
    change '滄浪之水清兮，之水清兮，可以濯我纓兮！' '滄浪之水兮清，之水清兮，可以濯我纓兮！'
    check 移兮字数不变 "$work/试本" 1 '兮位5,10,16,省后13字，齐撮位4,8,13' '展开0字位'
    change '滄浪之水濁兮，之水濁兮，可以濯我足兮！' '滄浪之水濁兮，之水濁兮，可以濯我纓兮！'
    check 浊词易字不易位 "$work/试本" 1 '浊段长16字，逗位6,10,兮位6,10,16,省后13字，齐撮位5,8,13,长短词对影录合0' '展开0字位'
    bookpath=$original
    original="$here/../影本旁证/哈佛本第九册/046至050操缦十八题.txt"
    chart_sample="$work/试本"
    change '短欄：散按散按撮散按撮' '短欄：散按散撮按散按撮'
    check 短栏撮移一格 "$bookpath" 1 '题合1，齐撮与谱列合0' '展开0字位'
    change '十徽按一散三相應' '十徽按一散四相應'
    check 散弦改一题 "$bookpath" 1 '反查命中17/18题' '按散题序合17/18'
    change '十徽按一散三相應
十徽按二散四相應' '十徽按二散四相應
十徽按一散三相應'
    check 题全而次序颠倒 "$bookpath" 1 '反查命中18/18题' '按散题序合16/18'
    change '十徽按一散三相應' '十徽按二散四相應'
    check 题数未变却重题 "$bookpath" 2 '十八题重题'
    change '四十八頁' '四十九頁'
    check 十八题影页错序 "$bookpath" 2 '十八题页序'
    change '九徽按七散五相應' '九徽按八散五相應'
    check 十八题按弦越界 "$bookpath" 2 '按弦越七'
    change '九徽按七散五相應' '九徽按七散八相應'
    check 十八题散弦越界 "$bookpath" 2 '散弦越七'
    change '九徽按七散五相應' '九徽按七散五相應九徽按七散五相應'
    check 十八题尾多一行 "$bookpath" 2 '十八题后有余文'
)
check_xiang() (
    mode=--乡饮
    check 乡饮原刊 "$original" 1 \
        '仪礼周召分列，对礼记疏逐对3/3' '第8终，朱「《嘉魚》《崇丘》共為一終」，礼次《南有嘉魚》《崇丘》' \
        '四节同数4/4，实分12终18篇，终式12/12，逐位18/18' '笙奏及间歌后题去重6篇，卷七载6篇' \
        '朱按四例及所据语同4/4' '宋拟作题位/1/4/9/10/13/14，三载同题6/6，两表逐题章句同6/6，与笙诗重2题《南陔》《崇丘》' \
        '朱载34章，通考题头34章、分计34章176句，宋史题头33章、分计34章176句' \
        '乡饮十二终，礼例1，终次1，奏法异说留样1，宋分项1，宋史题头0'
    change '臣謹按：弦歌三終者' '臣謹按：弦歌四終者'
    check 弦歌题多一终 "$work/试本" 1 '弦歌题载4终，礼记3终，实分3终3篇' '四节同数3/4' '终次0'
    change '《四牡》為一終，《皇皇者華》為一終' '《皇皇者華》為一終，《四牡》為一終'
    check 弦歌换次 "$work/试本" 1 '终式12/12，逐位16/18' '终次0'
    change '《白華》為一終' '《南陔》為一終'
    check 笙奏重题 "$work/试本" 1 '逐位17/18' '去重5篇，卷七载6篇' '终次0'
    change '《嘉魚》《崇丘》共為一終' '《崇丘》《嘉魚》共為一終'
    check 歌笙倒置 "$work/试本" 1 '逐位16/18' '终次0'
    change '《魚麗》《由庚》共為一終' '《魚麗》《由庚》為一終'
    check 题对而少共字 "$work/试本" 1 '终式11/12，逐位18/18' '终次0'
    change '《有台》《由儀》共為一終' '《南山有臺》《由儀》共為一終'
    check 间歌全题 "$work/试本" 1 '第9终，朱「《南山有臺》《由儀》共為一終」' '逐位18/18' '终次1'
    change '《嘉魚》《崇丘》共為一終' '《南有嘉魚》《崇丘》共為一終'
    check 嘉鱼全题 "$work/试本" 1 '逐位18/18' '终次1' '宋分项1'
    change '《有台》《由儀》共為一終' '《有台》《由庚》共為一終'
    check 间笙重题 "$work/试本" 1 '去重5篇，卷七载6篇' '终次0'
    change '惟笙詩六篇者' '惟笙詩五篇者'
    check 亡诗题数少一 "$work/试本" 1 '去重6篇，卷七载5篇' '终次0'
    change '《葛覃》《采蘩》共為一終' '《葛覃》《采蘋》共為一終'
    check 二南同声异题 "$work/试本" 1 '合樂题载3终，礼记3终，实分3终6篇，逐题同5' '逐位17/18' '终次0'
    change '《關雎》《鵲巢》共為一終，《葛覃》《采蘩》共為一終' '《關雎》為一終，《鵲巢》《葛覃》《采蘩》共為一終'
    check 同篇同序分终错 "$work/试本" 1 '实分12终18篇，终式10/12，逐位18/18' '终次0'
    change '蓋接續奏之，非並奏也' '蓋並奏之，非接續也'
    check 奏法反转 "$work/试本" 1 '终次核合1，奏法异说留样吻合0'
    change '《鹿鳴》為一終' '為一終'
    check 初题脱落 "$work/试本" 2 '一终无题'
    change '《由庚》共為一終' '《由庚》'
    check 终辞脱落 "$work/试本" 2 '缺终辞'
    change '《皇皇者華》為一終' '《皇皇者華為一終'
    check 题尾失界 "$work/试本" 2 '乡饮缺读「》」'
    change '犍為郡於水濱得古磬十六枚' '犍為郡於水濱得古磬十五枚'
    check 刘向引磬少一 "$work/试本" 1 '汉得磬15枚' '礼例0'
    change '歌至《白華》《華黍》《由庚》' '歌至《由庚》《華黍》《白華》'
    check 唐引三题换次 "$work/试本" 1 '对笙诗次/4/3/2' '礼例0'
    change '其禮三年一行' '其禮二年一行'
    check 乡大夫错年 "$work/试本" 1 '周礼3年，朱记2年1行' '所据语同3/4' '礼例0'
    change '先行鄉飲，其禮一年再行' '先行鄉飲，其禮一年一行'
    check 州长少行 "$work/试本" 1 '所据语同3/4' '礼例0'
    change '其禮每年蠟祭一行' '其禮每年蠟祭再行'
    check 党正多行 "$work/试本" 1 '所据语同3/4' '礼例0'
    change '亦不拘幾次也' '亦每年一行也'
    check 乡人妄定次数 "$work/试本" 1 '所据语同3/4' '礼例0'
    change '然後行禮，並不作樂' '然後行禮，並作樂'
    check 绍兴十三改作乐 "$work/试本" 1 '绍兴十三不作乐0' '礼例0'
    change '《南陔》《嘉魚》《崇丘》《關雎》' '《南陔》《崇丘》《嘉魚》《關雎》'
    check 拟作倒置 "$work/试本" 1 '宋拟作题位/1/4/10/9/13/14，三载同题4/6' '宋分项0'
    change '凡三十四章，後不果行' '凡三十三章，後不果行'
    check 朱数改从宋史题头 "$work/试本" 1 '朱载33章，通考题头34章' '宋分项0'
    change '凡三十四章，後不果行' '凡三十四章，後遂行'
    check 拟作改为已行 "$work/试本" 1 '朱记命苏易简「後遂行。」' '宋分项0'
    bookpath=$original
    original="$here/../影本旁证/乡饮对读.txt"
    chart_sample="$work/试本"
    change '工入，升歌三終' '工入，升歌二終'
    check 礼记终数独改 "$bookpath" 1 '题载3终，礼记2终，实分3终' '终次0'
    change '併亡也)乃合樂周南關雎葛覃卷耳召南鵲巢采蘩采蘋' '併亡也)乃合樂周南關雎葛覃卷耳召南采蘩鵲巢采蘋'
    check 仪礼召南换位 "$bookpath" 1 '对礼记疏逐对1/3' '逐位16/18' '终次0'
    change '若工歌關雎則笙吹鵲巢合之' '若工歌關雎則笙吹采蘋合之'
    check 疏误配篇 "$bookpath" 1 '对礼记疏逐对2/3' '逐位18/18' '终次0'
    change '堂上下歌瑟及笙並作也' '堂上下歌瑟及笙接續也'
    check 疏奏法改字 "$bookpath" 1 '终次核合1，奏法异说留样吻合0'
    change '鄉人飲酒，杖者出，斯出矣' '鄉人飲酒，杖者入，斯出矣'
    check 乡党句改字 "$bookpath" 1 '所据语同3/4' '礼例0'
    change '三年則大比' '二年則大比'
    check 周礼改大比 "$bookpath" 1 '周礼2年' '所据语同3/4' '礼例0'
    change '《嘉鱼》（八章，章四句）' '《嘉鱼》（八章，章五句）'
    check 通考章同句变 "$bookpath" 1 '两表逐题章句同5/6' '分计34章184句' '宋分项0'
    change '《南陔》（二章，章八句）' '《南陔》（三章，章八句）'
    check 通考分计改章 "$bookpath" 1 '分计35章184句' '宋分项0'
    change '右崇邱二章章八句' '右崇邱二章章七句'
    check 史尾异句 "$bookpath" 1 '宋史题头33章、分计34章174句' '宋分项0'
    change '右關雎十章章四句' '右關雎九章章四句'
    check 史分项凑题头 "$bookpath" 1 '宋史题头33章、分计33章172句' '宋分项0，宋史题头1'
    change '右南陔二章章八句' '右南陔二章八句'
    check 史小计断界 "$bookpath" 2 '乡饮缺读'
    change '淳化鄉飲酒三十三章' '淳化鄉飲酒三十四章'
    check 人造题头同分项 "$bookpath" 0 '宋史分计减题头为0章' '宋分项1，宋史题头1'
    # 人造题头相合后才动一处，验有差能够重新出现。另验合计未变但一处多、一处少。
    cp "$work/试本" "$work/同头"
    original="$work/同头"
    change '《鹿鸣》（六章，章八句），《南陔》（二章，章八句）' '《鹿鸣》（五章，章八句），《南陔》（三章，章八句）'
    check 同章同句两题增减相抵 "$bookpath" 1 '两表逐题章句同4/6' '通考题头34章、分计34章176句，宋史题头34章、分计34章176句' '宋分项0，宋史题头1'
    change '右崇邱二章章八句' '右崇丘二章章八句'
    check 宋题丘邱异字 "$bookpath" 0 '宋史《崇丘》2章×8句' '三载同题6/6'
    change '右崇邱二章章八句' '右崇叩二章章八句'
    check 同头异题不猜改 "$bookpath" 1 '三载同题5/6' '宋分项0，宋史题头1'
    chart_sample="$work/同头"
    original=$bookpath
    change '《卷耳》《采蘋》共為一終' '《卷耳》《采蘋》為一終'
    check 同头而合乐脱共 "$work/试本" 1 '终式11/12，逐位18/18' '终次0' '宋分项1，宋史题头1'
    change '復有《南陔》等名' '復有《嘉魚》等名'
    check 七卷按语前同名不占题位 "$work/试本" 0 '实分12终18篇，终式12/12，逐位18/18' '宋分项1，宋史题头1'
    change '《卷耳》《采蘋》共為一終' '《卷耳》《采蘋》共為二終'
    check 同头而终辞讹数 "$work/试本" 1 '终式11/12，逐位18/18' '终次0' '宋史题头1'
)
check_qinge() (
    qin="$here/../影本旁证/关雎琴格.txt"
    se="$here/../影本旁证/关雎逐印.txt"
    tune="$here/../影本旁证/七音琴.txt"
    tabl="$here/验例/关雎逐格.tsv"
    check_grid() {
        tag=$1; want=$2; shift 2
        got=0
        "$here/复跑.sh" "$mode" "$book" "$first" "$next" "$table" > "$work/回单" 2>&1 || got=$?
        if [ "$got" != "$want" ]; then tail -10 "$work/回单" >&2; echo "$tag 应退 $want 实退 $got" >&2; exit 1; fi
        for term do
            grep -F -e "$term" "$work/回单" >/dev/null || { tail -10 "$work/回单" >&2; echo "$tag 缺 $term" >&2; exit 1; }
        done
        echo "$tag 通过（退 ${got}）"
    }
    book=$original; table=$tabl
    if [ "$1" = 同栏 ]; then
        mode=--琴应同栏; first=$qin; next=$se
        check_grid 本栏五应 2 '五应全同956/960，含疑3栏，读出异式1栏' '按印异 69 6 不 第5应 中十三 和仲 回求無 瑟见黃' '同4716 异10 待74'
        cmp "$work/回单" "$here/验例/琴应同栏回单.txt"
        ( original=$tabl; change '關	姑洗	姑洗	26	2' '關	林鍾	未取	26	2' )
        table="$work/试本"; check_grid 不借题律旧推 2 '九徽59/60'
        cmp "$work/回单" "$here/验例/琴应同栏回单.txt"
        table=$tabl
        perl -pe 'if (/^69 6 /) { s/中十三白$/中九三白/ or die; }' "$qin" > "$work/试本"
        first="$work/试本"; check_grid 仅试改末徽 2 '五应全同957/960，含疑3栏，读出异式0栏' '九徽60/60' '同4717 异9 待74'
        ( original=$qin; change '26 2 散弦三點大十七白' '26 2 散弦三點大十六白' )
        check_grid 应和不同弦不推 2 '读出异式2栏' '同4715 异10 待75'
        ( original=$qin; change '26 2 散弦三點大十七白散弦三點散弦七白' '26 2 散弦三點大十七白散弦三點散弦六白' )
        check_grid 和弦不齐整栏待 2 '三和齐备946/960' '同4711 异10 待79'
        ( original=$qin; change '26 2 散弦三點' '26 2 ' )
        check_grid 残琴栏 2 '同栏缺琴'
        first=$qin; next="$work/试本"
        ( original=$se; change '69 6 圓黃方黃圓黃方仲' '69 6 圓黃方黃圓黃方疑' )
        check_grid 一和未辨不判五应 2 '三和齐备946/960' '同4712 异9 待79' '读出异式1栏'
        ( original=$se; change '69 6 圓黃方黃' '69 6 圓黃方疑' )
        check_grid 缺一印待一格 2 '同4715 异10 待75'
        ( original=$se; change '69 6 圓黃方黃' '69 6 圓黃' )
        check_grid 残瑟栏 2 '同栏缺瑟'
        exit 0
    fi
    mode=--关雎琴格单验; first=$tune; next=$qin
    check_grid 复核琴格 2 '指式15352/15360' '点疑9，点异2' '琴格差 69 6 16 不 應 录中十三白 推中九三白'
    cmp "$work/回单" "$here/验例/琴格复核回单.txt"
    next="$here/验例/关雎琴格初录.txt"
    check_grid 首次影读 1 '字疑0，字异543' '点疑0，点异40'
    cmp "$work/回单" "$here/验例/琴格初录回单.txt"
    # 由辨字表还原各次输入，逐格检查页、栏、原值、终值及漏记。谱义仍交单验。
    perl -e '
        use strict;
        my ($diff,$before,$after,$dir)=@ARGV;
        open my $t,"<",$diff or die;
        open my $f,"<",$before or die;
        open my $ref,"<",$after or die;
        open my $a,">","$dir/一读" or die;
        open my $b,">","$dir/二读" or die;
        <$t>;
        my %edits;
        while (<$t>) {
            chomp;
            my @r=split /\t/;
            my $key=join " ", @r[0..2];
            die unless @r==12 && !exists $edits{$key};
            $edits{$key}=[@r[3..6]];
        }
        die unless keys(%edits)==1090;
        my $n=0;
        while (<$f>) {
            my ($p,$c,$s)=split;
            my @out=("", "", "");
            for my $k (1..16) {
                my $old=substr($s,12*($k-1),12);
                my $r=delete $edits{"$p $c $k"} || [($old)x4];
                die unless $old eq $r->[0];
                $n++ if $old ne $r->[3];
                for my $j (0..2) {
                    die unless length($r->[$j+1])==12;
                    $out[$j].=$r->[$j+1];
                }
            }
            print $a "$p $c $out[0]\n";
            print $b "$p $c $out[1]\n";
            die unless <$ref> eq "$p $c $out[2]\n";
        }
        die unless eof($ref) && !keys(%edits) && $n==579;
    ' "$here/验例/琴格辨字.tsv" "$next" "$qin" "$work"
    next="$work/一读"; check_grid 混排还原 2 '字疑0，字异104' '点疑9，点异4'
    cmp "$work/回单" "$here/验例/琴格混排回单.txt"
    next="$work/二读"; check_grid 放大还原 2 '字疑0，字异7' '点疑9，点异3'
    cmp "$work/回单" "$here/验例/琴格放大回单.txt"
    # 只在临时试本按已存差单换入预测，确认三种判词和单项差异均能出现。
    perl -e '
        use strict;
        my ($log,$src)=@ARGV; my %edits;
        open my $r,"<",$log or die;
        while (<$r>) {
            my @a=split; next unless $a[0] eq "琴格差";
            my $pair="$a[1] $a[2]"; die if exists $edits{$pair}{$a[3]};
            $edits{$pair}{$a[3]}=[substr($a[6],3),substr($a[7],3)];
        }
        open my $f,"<",$src or die;
        my $n=0;
        while (<$f>) {
            my ($p,$c,$s)=split;
            my $at=delete $edits{"$p $c"} || {};
            for my $k (keys %$at) {
                my ($old,$new)=@{$at->{$k}};
                my $pos=12*($k-1);
                die unless length($new)==12 && substr($s,$pos,12) eq $old;
                substr($s,$pos,12)=$new; $n++;
            }
            print "$p $c $s\n";
        }
        die if keys %edits or $n!=19;
    ' "$here/验例/琴格复核回单.txt" "$qin" > "$work/合样"
    next="$work/合样"; check_grid 临时合样 0 '指点同格15360/15360，全栏960/960'
    next="$work/试本"
    edit_trial() ( original="$work/合样"; change "$1" "$2" )
    edit_trial '26 2 散弦三點' '26 2 散弦二點'
    check_grid 只改正弦 1 '琴格差 26 2 1 關 正 录散弦二點 推散弦三點' '字异1' '点异0'
    edit_trial '26 2 散弦三點' '26 2 散弦三白'
    check_grid 只抹正点 1 '字异0' '点异1' '指式15360/15360'
    edit_trial '26 2 散弦三點大十七白' '26 2 散弦三點大九七白'
    check_grid 第二格改徽 1 '二读异 26 2 大九七 旧大十七' '第二格对前录959/960，对琴推959/960' '按徽4799/4800'
    edit_trial '26 2 散弦三點大十七白散弦三點散弦七白' '26 2 散弦三點大十七白散弦三點散弦六白'
    check_grid 和取另一弦 1 '琴格差 26 2 4 關 和 录散弦六白 推散弦七白' '和2879/2880'
    edit_trial '26 2 散弦三點' '26 2 散弦疑點'
    check_grid 一字未辨 2 '字疑1，字异0' '点异0'
    edit_trial '26 2 散弦三點' '26 2 散弦三疑'
    check_grid 一点未辨 2 '字疑0，字异0' '点疑1，点异0'
    edit_trial '26 2 散弦三點' '26 2 '
    check_grid 缺首格 2 '琴栏须十六格'
    edit_trial '26 2 散弦三點' '26 2 散弦八點'
    check_grid 越七弦 2 '琴栏须十六格'
    cat "$qin" "$qin" > "$next"
    check_grid 余栏 2 '琴格余页'
    next=$qin; table="$work/试本"
    ( original=$tabl; change '關	姑洗	姑洗	26	2' '關	姑洗	未取	26	2' )
    check_grid 去表中旧推 2 '指式15352/15360'
    cmp "$work/回单" "$here/验例/琴格复核回单.txt"
    ( original=$tabl; change '關	姑洗	姑洗	26	2' '關	姑洗	姑洗	26	3' )
    check_grid 题圈串栏 2 '题圈页栏'
    table=$tabl; book="$work/试本"
    change '每句字旁有點，即所謂細節也。' '每句字旁有記，即所謂細節也。'
    check_grid 点句失据 2 '每句字旁有點，即所謂細節也。'
)
check_qinmutual() (
    score="$here/../影本旁证/七音琴.txt"
    stamps="$here/../影本旁证/关雎逐印.txt"
    compare_qin() {
        name=$1; paper=$2; other=$3; term=$4
        got=0
        "$here/复跑.sh" --琴瑟互读 "$original" "$paper" "$other" > "$work/回单" 2>&1 || got=$?
        if [ "$got" != 2 ] || ! grep -F -e "$term" "$work/回单" >/dev/null; then
            tail -7 "$work/回单" >&2; echo "$name 退 $got，需见 $term" >&2; exit 1
        fi
        echo "$name 通过（退 ${got}）"
    }
    compare_qin 只据按弦逆读 "$score" "$stamps" '和至少两枚相合958栏，未及2栏'
    cmp "$work/回单" "$here/验例/琴瑟互读回单.txt"
    sed -e '/^【操缦·/,/^【关雎·页 栏 第二格指徽弦】/ { /^【/!d; }' "$score" > "$work/遮去"
    compare_qin 遮去操谱和双关 "$work/遮去" "$stamps" '正應同律12428/12480'
    cmp "$work/回单" "$here/验例/琴瑟互读回单.txt"
    ( original=$score; change '62 5 中九三' '62 5 中十三' )
    compare_qin 同和改徽正律变 "$work/试本" "$stamps" '62 5 中十三 按指合1 得正「南」和「姑」 正應合0'
    ( original=$score; change '62 6 中十三' '62 6 大十三' )
    compare_qin 同弦改指 "$work/试本" "$stamps" '62 6 大十三 按指合0 得正「南」和「姑」 正應合13'
    ( original=$score; change '91 8 中十一' '91 8 中十二' )
    compare_qin 邻读误加一画 "$work/试本" "$stamps" '91 8 中十二'
    ( original=$stamps; change '62 5 圓應方應圓應方疑' '62 5 圓應方應圓應方南' )
    compare_qin 不因琴推填瑟 "$score" "$work/试本" '和见南姑疑 和合1 疑1 异1'
    ( original=$stamps; change '62 5 圓應方應圓應方疑' '62 5 圓應方應圓應方姑' )
    compare_qin 合数达二 "$score" "$work/试本" '和至少两枚相合959栏，未及1栏'
    ( original=$stamps; change '62 5 圓應方應圓應方疑' '62 5 圓應方應圓應' )
    compare_qin 缺一格 "$score" "$work/试本" '互读十六格'
)
check_qinyin() (
    score="$here/../影本旁证/七音琴.txt"
    notes="$here/../影本旁证/关雎和位.txt"
    tbl="$here/验例/关雎逐格.tsv"
    run_qin() {
        name=$1; code=$2; shift 2
        got=0
        "$here/复跑.sh" --七音琴单验 "$book" "$paper" "$other" "$chart" > "$work/回单" 2>&1 || got=$?
        if [ "$got" != "$code" ]; then tail -12 "$work/回单" >&2; echo "$name 应退 $code 实退 $got" >&2; exit 1; fi
        for term do
            grep -F -e "$term" "$work/回单" >/dev/null || { tail -12 "$work/回单" >&2; echo "$name 缺 $term" >&2; exit 1; }
        done
        echo "$name 通过（退 ${got}）"
    }
    trial() {
        source=$1; shift
        from=$1; to=$2; shift 2
        ( original=$source; change "$from" "$to" )
        case "$source" in
            "$original") book=$work/试本 ;;
            "$score") paper=$work/试本 ;;
            "$notes") other=$work/试本 ;;
            "$tbl") chart=$work/试本 ;;
            *) exit 2 ;;
        esac
        run_qin "$@"
        book=$original; paper=$score; other=$notes; chart=$tbl
    }
    book=$original; paper=$score; other=$notes; chart=$tbl
    run_qin 原图与正本 0 '宫弦12/12，定弦84/84（十徽49，十一徽35），操缦84/84（十徽72，九徽12），两均文例14/14' \
        '两缦九徽另定2/2' '吹一按十一，实姑倒得黃' '吹上按十，实仲倒得黃' '推和对瑟合读960/960' '九徽同栏192，徽同960/960，指徽弦同960/960'
    cmp "$work/回单" "$here/验例/七音琴回单.txt"
    paper="$here/验例/七音琴初录.txt"
    run_qin 第二格初录 1 '九徽同栏192，徽同960/960，指徽弦同955/960'
    cmp "$work/回单" "$here/验例/七音琴初录回单.txt"
    paper="$here/验例/七音琴邻读.txt"
    run_qin 第二格邻读 1 '指徽弦同958/960' '二格异 91 8' '二格异 93 4'
    cmp "$work/回单" "$here/验例/七音琴邻读回单.txt"
    paper=$score
    trial "$original" '置八十四以十二除之' '置八十五以十二除之' 商同余一 1 '置85以12除之，得7余1，刊7'
    trial "$original" '凡彈操縵者，隻按十徽音。十徽尋不見，方去九徽尋。' '凡彈操縵者，隻按十徽音。十徽尋不見，方去十徽尋。' 寻序误 2 '母子徽与先后不合'
    trial "$original" '九徽按三與散七應，是為仲呂之中' '十徽按三與散七應，是為仲呂之中' 文例改徽 1 '仲呂按散对正文6/7' '操缦84/84'
    trial "$original" '又縵其第七弦，按九徽吹上字' '又縵其第七弦，按九徽吹合字' 缦弦错吹 1 '两缦九徽另定1/2'
    trial "$original" '七弦黃鍾為中吹一字按十一徽' '七弦黃鍾為中吹一字按十徽' 午琴改徽 1 '吹一按十，实姑倒得應' '定弦84/84'
    trial "$score" '11 17 黃 子' '11 18 黃 子' 影页错栏 2 '11 17 黃'
    trial "$score" '夷緩二 黃大' '大緩二 黃大' 自指回环 2 '张法回环不及黄钟'
    trial "$score" '夾緩六 黃太' '大緩六 黃太' 互指回环 2 '张法回环不及黄钟'
    trial "$score" '17 1 夷 申 六' '17 1 夷 申 五' 宫位异 1 '宫弦11/12，定弦84/84'
    trial "$score" '上上尺工合合四' '上尺尺工合合四' 图改笙字 1 '定弦异 大均二弦' '定弦83/84'
    trial "$score" '上尺工凡合四上 十一、十一' '上尺工凡合四上 九、十一' 误拿操徽定弦 2 '定弦徽'
    trial "$score" '黃 黃林太南姑應蕤 一大十五五' '黃 黃林太南姑應蕤 一中十五五' 只改按指 1 '操缦异 黃均宮' '指徽弦同960/960'
    trial "$score" '大 大夷夾無仲黃林 二大十六六' '大 大夷夾無仲黃林 二大十六五' 只改和弦 1 '操缦异 大均宮' '操缦83/84'
    trial "$score" '黃 三大十七七 四大九七七' '黃 三大十七七 四大十七七' 双关另改 1 '琴栏异 26 3' '指徽弦同960/960，首二字另录相同23/24'
    trial "$score" '26 3 大九七' '26 3 大十七' 只改第二格 1 '二格异 26 3' '九徽同栏191，徽同959/960'
    trial "$score" '26 3 大九七' '26 4 大九七' 逐栏错位 2 '26 3 '
    trial "$score" '106 12 大十六' '106 12 大十六
106 12 大十六' 余行 2 '第二格余页'
    trial "$notes" '26 林應林應應姑蕤姑蕤應應題' '26 林應林應應姑蕤姑蕤應南題' 仅动瑟录 1 '琴瑟异 26 2' '指徽弦同960/960'
    trial "$tbl" '關	姑洗	姑洗	26	2' '關	姑洗	不用	26	2' 旧推列不入判 0 '推和对瑟合读960/960'
    cmp "$work/回单" "$here/验例/七音琴回单.txt"
    trial "$tbl" '關	姑洗	姑洗	26	2' '關	蕤賓	姑洗	26	2' 题动同和异徽 1 '推和对瑟合读960/960' '徽同959/960'
)
check_quanyin() (
    src="$here/../影本旁证/关雎逐印.txt"
    early="$here/验例/关雎逐印初录.txt"
    pair="$here/../影本旁证/关雎首二字.txt"
    notes="$here/../影本旁证/关雎和位.txt"
    tbl="$here/验例/关雎逐格.tsv"
    b=$original
    inspect() {
        label=$1; want=$2; mode=$3; paper=$4; left=$5; right=$6
        shift 6
        got=0
        "$here/复跑.sh" "$mode" "$b" "$paper" "$left" "$right" >"$work/回单" 2>&1 || got=$?
        if [ "$got" != "$want" ]; then tail -9 "$work/回单" >&2; echo "$label 应退 $want 实退 $got" >&2; exit 1; fi
        for line do
            grep -F -e "$line" "$work/回单" >/dev/null || { tail -9 "$work/回单" >&2; echo "$label 缺 $line" >&2; exit 1; }
        done
        echo "$label 通过（退 ${got}）"
    }
    full() {
        name=$1; code=$2; input=$3; shift 3
        inspect "$name" "$code" --关雎逐印单验 "$input" "$notes" "$tbl" "$@"
    }
    inner() {
        name=$1; code=$2; input=$3; shift 3
        inspect "$name" "$code" --逐印内校 "$input" "$pair" "$notes" "$@"
    }
    full 逐印初录 1 "$early" '印形15358/15360，律字15248/15360，同格15247/15360' '存疑0格，已读有差113格'
    cmp "$work/回单" "$here/验例/逐印初录回单.txt"
    inner 同栏原录 2 "$src" '和未过半 62 5 疑姑疑 旧姑' '和未过半 62 6 疑姑疑 旧姑' '双关重读 86 11 15 南均 旧圓大 今圓太' '独取后对旧合读同律958栏'
    cmp "$work/回单" "$here/验例/逐印内校回单.txt"
    full 逐印复读 2 "$src" '印形15360/15360，律字15293/15360' '存疑34格，已读有差33格' '余下同格14914/14976，全栏896/936'
    cmp "$work/回单" "$here/验例/逐印复读回单.txt"
    # 仅造测试输入。按道码回单的页栏格将录换作推。拼样不得当作影录或原刊证据。
    perl -CSD -e '
        use utf8;
        open my $fh, "<:utf8", shift or die;
        my %edits;
        while (<$fh>) {
            next unless /^印差 (\d+) (\d+) (\d+) .* 录(..) 推(..)$/;
            push @{$edits{"$1 $2"}}, [$3,$4,$5];
        }
        while (<>) {
            /^(\d+ \d+) / or die;
            my $p=$1;
            for my $r (@{delete($edits{$p}) // []}) {
                my ($n,$old,$new)=@$r;
                my $k=length($p)+1+2*($n-1);
                substr($_,$k,2) eq $old or die;
                substr($_,$k,2)=$new;
            }
            print;
        }
        die if keys %edits;
    ' "$work/回单" "$src" >"$work/拼样"
    original="$work/拼样"
    full 拼样只试合判 0 "$original" '同格15360/15360，全栏960/960'
    inner 拼样只试同栏 0 "$original" '首二字旧录对逐印384/384，疑0，异0' '独取后对旧合读同律960栏'
    change '26 2 圓姑方姑' '26 2 圓姑圓姑'
    full 单改應形 1 "$work/试本" '印差 26 2 2 黃均關 應 录圓姑 推方姑' '印形15359/15360，律字15360/15360'
    change '26 2 圓姑方姑' '26 2 圓應方姑'
    full 单改正字 1 "$work/试本" '正7679/7680 應4800/4800 和2880/2880'
    change '26 2 圓姑方姑圓姑方應' '26 2 圓姑方姑圓姑方南'
    full 合读不代单印 1 "$work/试本" '印差 26 2 4 黃均關 和 录方南 推方應' '三处和印另对合读2879/2880'
    inner 两枚相合仍报异 1 "$work/试本" '和未齐 26 2 南應應' '和三枚全同959/960，见不同实字1栏，至少两枚同律960/960'
    change '26 2 圓姑方姑圓姑方應圓姑方姑圓姑方應' '26 2 圓姑方姑圓姑方南圓姑方姑圓姑方夷'
    inner 三字各异不取众 1 "$work/试本" '和未过半 26 2 南夷應 旧應' '至少两枚同律959/960'
    change '26 2 圓姑方姑圓姑方應圓姑方姑圓姑方應' '26 2 圓姑方姑圓姑方南圓姑方姑圓姑方南'
    inner 两印改动不随旧录 1 "$work/试本" '和多数异于旧录 26 2 南南應 旧應' '独取后对旧合读同律959栏'
    change '26 2 圓姑方姑' '26 2 疑太方姑'
    full 形疑律异两记 2 "$work/试本" '存疑1格，已读有差1格'
    change '26 2 圓姑方姑' '26 2 圓疑方姑'
    full 律疑不补 2 "$work/试本" '印形15360/15360，律字15359/15360' '存疑1格，已读有差0格'
    change '26 2 圓姑方姑' '26 2 圓姑'
    full 短一格 2 "$work/试本" '第26页右数2栏须十六枚形律'
    change '26 2 圓姑方姑' '26 2 圓姑方宮'
    full 非律名 2 "$work/试本" '第26页右数2栏须十六枚形律'
    change '106 12 圓夾' '106 11 圓夾'
    full 末页错栏 2 "$work/试本" '106 12 '
    cat "$original" "$original" >"$work/试本"
    full 全谱复叠 2 "$work/试本" '全谱余印'
    original=$notes
    change '26 林應林應應姑蕤姑蕤應應題' '26 林應林應應姑蕤姑蕤應南題'
    inspect 只改旧合读 1 --关雎逐印单验 "$work/拼样" "$work/试本" "$tbl" '三处和印另对合读2877/2880' '同格15360/15360'
    inspect 不以旧录定众 1 --逐印内校 "$work/拼样" "$pair" "$work/试本" '和多数异于旧录 26 2 應應應 旧南'
    original=$b
    change '正者中聲，右手中指鼓。【圓印朱書】' '正者中聲，右手中指鼓。【疑印朱書】'
    b="$work/试本"
    full 不吞坏指诀 2 "$src" '指诀印形'
)

check_shuang() (
    book=$original
    original="$here/../影本旁证/关雎首二字.txt"
    prints=$original
    notes="$here/../影本旁证/关雎和位.txt"
    judge_pair() {
        label=$1; want=$2
        shift 2
        got=0
        "$here/复跑.sh" --双关对印 "$book" "$prints" "$notes" > "$work/回单" 2>&1 || got=$?
        if [ "$got" != "$want" ]; then tail -8 "$work/回单" >&2; echo "$label 应退 $want 实退 $got" >&2; exit 1; fi
        for line do
            grep -F -e "$line" "$work/回单" >/dev/null || { tail -6 "$work/回单" >&2; echo "$label 缺 $line" >&2; exit 1; }
        done
        echo "$label 通过（退 ${got}）"
    }
    judge_pair 双关原印 0 '第26页黃均，两關题姑蕤，六枚和印應應應應應應' '第39页太均，两關题蕤夷，六枚和印大大大大大大' '双关题角与变徵24/24，印形384/384，律字384/384，和印对合读72/72，两關同和12/12'
    cmp "$work/回单" "$here/验例/双关对印回单.txt"
    prints="$work/试本"
    change '26 3 黃 關 蕤 圓蕤方蕤圓蕤方應' '26 3 黃 關 蕤 圓蕤方蕤圓蕤方大'
    judge_pair 六枚只错一枚 1 '第26页右数3栏第4格和，影方大推方應' '律字383/384，和印对合读71/72，两關同和11/12'
    change '39 8 太 關 蕤 圓蕤方蕤' '39 8 太 關 蕤 圓蕤圓蕤'
    judge_pair 应位圆方独动 1 '第39页右数8栏第2格應，影圓蕤推方蕤' '印形383/384，律字384/384'
    change '26 2 黃 關 姑 圓姑' '26 2 黃 關 姑 圓蕤'
    judge_pair 正位律字独动 1 '第26页右数2栏第1格正，影圓蕤推圓姑' '律字383/384，和印对合读72/72，两關同和12/12'
    change '100 6 應 關 仲' '100 5 應 關 仲'
    judge_pair 双关末栏错位 2 '100 6 應 關'
    change '46 6 夾 關 南 圓南方南' '46 6 夾 關 南 圓南'
    judge_pair 双关缺一格 2 '谱栏不足'
    prints=$original
    original=$notes; notes="$work/试本"
    change '26 林應林應應姑蕤姑蕤應應題' '26 林應林應應姑蕤姑蕤大應題'
    judge_pair 合读独动 1 '律字384/384，和印对合读69/72，两關同和12/12'
)

check_sezhi() (
    book0=$original
    prints0="$here/../影本旁证/瑟指对读.txt"
    notes0="$here/../影本旁证/关雎和位.txt"
    chart0="$here/验例/关雎逐格.tsv"
    judge_se() {
        label=$1; want=$2
        shift 2
        got=0
        if [ "$scope" = 指 ]; then
            "$here/复跑.sh" --瑟指单验 "$book" "$prints" > "$work/回单" 2>&1 || got=$?
        else
            "$here/复跑.sh" --关雎和声单验 "$book" "$notes" "$chart" > "$work/回单" 2>&1 || got=$?
        fi
        if [ "$got" != "$want" ]; then tail -12 "$work/回单" >&2; echo "$label 应退 $want 实退 $got" >&2; exit 1; fi
        for line do
            grep -F -e "$line" "$work/回单" >/dev/null || { tail -10 "$work/回单" >&2; echo "$label 缺 $line" >&2; exit 1; }
        done
        echo "$label 通过（退 ${got}）"
    }
    scope=指
    prints=$prints0; book=$book0; notes=$notes0; chart=$chart0
    judge_se 第六册二十五页 0 '四义手与印4/4，底影指字与留距1，十二栏1，别传1' '印形192/192，律字192/192，二者同格192/192' '长句末正應合读同与短句相合3/3'
    cmp "$work/回单" "$here/验例/瑟指四义回单.txt"
    book="$work/试本"
    change '正者中聲，右手中指鼓。' '正者中聲，左手中指鼓。'
    judge_se 改右为左 1 '正者中聲左手中指鼓' '四义手与印3/4'
    change '同者專壹，兩手聲一般。【圓印墨書】' '同者專壹，兩手聲一般。【圓印朱書】'
    judge_se 同改墨为朱 1 '四义手与印3/4'
    change '和者隔八，右手大指擘。' '和者隔七，右手大指擘。'
    judge_se 和改隔七 1 '和隔7' '十二栏0'
    change '十三字操縵用正、應、和、同四字。' '十二字操縵用正、應、和、同四字。'
    judge_se 十三题改十二 1 '题长16短12' '别传0'
    change '十六字操縵惟用正、應、和三字。' '十五字操縵惟用正、應、和三字。'
    judge_se 十六题改十五 1 '题长15短13'
    change '正應正和正應〓正和正應〓' '正應正和正應正和正應〓'
    judge_se 去首号 2 '三字谱指名或两处〓'
    change '正應正和正應〓正和正應〓' '正應正和正〓應正和正應〓'
    judge_se 挪首号 1 '底影指字与留距0' '二者同格192/192'
    change '正應正和正應〓正和正應〓' '正應正同正應〓正和正應〓'
    judge_se 长谱误用同 2 '三字谱指名或两处〓'
    change '正應正和正應〓正和正應〓' '正應正應正應〓正和正應〓'
    judge_se 和改应印形不变 1 '印形192/192，律字180/192，二者同格180/192' '合读同与短句相合2/3'
    change '別傅譜雲『風清月朗聲' '別傅譜雲『清風月朗聲'
    judge_se 别传风清倒置 1 '5字配應正正和同' '合读同与短句相合2/3'
    change '正者，本律散音，『風月』二字是也。' '正者，本律散音，『風清』二字是也。'
    judge_se 两义抢清 2 '别传一字两收'
    change '別傅譜雲『風清月朗聲' '別傅譜雲『雪清月朗聲'
    judge_se 别传字无义 2 '瑟谱缺读「雪」'
    change '十三字者，弦聲有間斷，故用齊撮耳。' '十二字者，弦聲有間斷，故用齊撮耳。'
    judge_se 外八齐撮题数 1 '用齐撮12字' '别传0'
    book=$book0; prints="$work/试本"; original=$prints0
    change '正應正和正應
正和正應' '正應正和正
應正和正應'
    judge_se 影距前移 1 '底影指字与留距0'
    change '黃鍾倡林鍾和 圓黃方黃' '黃鍾倡林鍾和 方黃方黃'
    judge_se 圆印误方 1 '第1栏第1格正，影方黃推圓黃' '印形191/192，律字192/192'
    change '仲呂倡黃鍾和 圓仲方仲圓仲方黃' '仲呂倡黃鍾和 圓仲方仲圓仲方仲'
    judge_se 末栏和误应 1 '第12栏第4格和，影方仲推方黃' '印形192/192，律字191/192'
    change '林鍾倡太蔟和' '林鍾倡大呂和'
    judge_se 倡和标题不合 1 '栏题11/12' '二者同格189/192'
    change '蕤賓倡大呂和 圓蕤方蕤' '蕤賓倡大呂和 圓蕤'
    judge_se 缺一印 2 '谱栏不足'
    change '【止】' '【止】多'
    judge_se 多印余文 2 '十二栏表末'
    scope=和; prints=$prints0; notes=$notes0; original=$book0
    judge_se 五章十二均合读 0 '只顺取合768/960，顺出本均后试反取192栏，择向合960/960' '题为变徵192栏，其中反取且印为变宫192栏。反取总数192' '和律归黄钟均对同字880/880'
    cmp "$work/回单" "$here/验例/关雎和声回单.txt"
    notes="$here/验例/关雎和位初录表.txt"
    judge_se 保留初读九差 1 '择向合951/960' '和律归黄钟均对同字871/880' '第44页右数第7栏女' '第78页右数第11栏荇'
    grep -v '^题为变徵' "$work/回单" | cmp - "$here/验例/关雎和位初读.txt"
    notes=$notes0; book="$work/试本"
    change '正應正和正應〓正和正應〓' '正應和正正應〓正和正應〓'
    judge_se 改和位须重新采录 2 '三处和位与采录不合'
    change '和者隔八，右手大指擘。' '和者隔六，右手大指擘。'
    judge_se 本术只收隔八 2 '本表只验隔八'
    book=$book0; notes="$work/试本"; original=$notes0
    change '26 林應林應應姑蕤姑蕤應應題' '26 林應林應應姑蕤姑蕤大應題'
    judge_se 第二关改顺取 1 '第26页右数第3栏關，黃均题蕤賓，印大顺大候應' '只顺取合769/960' '择向合959/960' '均在七声959/960' '其中反取且印为变宫191栏' '对同字869/880'
    change '26 林應林應應姑蕤姑蕤應應題' '26 林應林應應姑蕤姑蕤應太題'
    judge_se 第一关用商 1 '均在七声960/960，均避商959/960' '择向合959/960'
    change '106 無無夾仲夾蕤無蕤無無夾無' '106 蕤無夾仲夾蕤無蕤無無夾無'
    judge_se 末页末栏独动 1 '第106页右数第12栏之' '择向合959/960' '对同字879/880'
    change '26 林應林應應姑蕤姑蕤應應題' '26 林應林應應姑蕤姑蕤應應仲'
    judge_se 题栏不可作歌 2 '关雎均题占栏'
    change '26 林應林應應姑蕤姑蕤應應題' '26 林應林應應姑蕤姑蕤應題'
    judge_se 缺一和位 2 '每页十二栏'
    change '26 林應林應應姑蕤姑蕤應應題' '27 林應林應應姑蕤姑蕤應應題'
    judge_se 页次跳过 2 '瑟谱缺读「26 」'
    change '26 林應林應應姑蕤姑蕤應應題' '26 林應林應應姑蕤姑蕤缺應題'
    judge_se 谱外一字 2 '瑟谱缺读「缺」'
    original=$chart0; chart="$work/试本"; notes=$notes0
    change '黃鍾	1	1	2	關	蕤賓	蕤賓	26	3' '黃鍾	1	1	2	關	蕤賓	蕤賓	26	4'
    judge_se 旧表栏号改位 2 '关雎页栏错位'
    change '黃鍾	1	1	2	關	蕤賓	蕤賓	26	3' '黃鍾	1	1	2	關	南呂	蕤賓	26	3'
    judge_se 题圈改南 1 '第26页右数第3栏關，黃均题南呂，印應顺姑候姑' '择向合959/960'
    change '黃鍾	1	1	2	關	蕤賓	蕤賓	26	3' '黃鍾	1	1	2	關	蕤賓	南呂	26	3'
    judge_se 不借旧推 0 '择向合960/960'
)

check_sishi() (
    # 每例由道码读全书、外五对读、续谱和六册逐格表。脚本只换试本，核末判及分项。
    src_book=$original
    src_base="$here/../影本旁证/外五对读.txt"
    src_score="$here/../影本旁证/四始续谱.txt"
    src_table="$here/验例/关雎逐格.tsv"
    judge_sishi() {
        label=$1; want=$2
        shift 2
        got=0
        "$here/复跑.sh" --四始单验 "$ss_book" "$ss_base" "$ss_score" "$ss_table" > "$work/回单" 2>&1 || got=$?
        if [ "$got" != "$want" ]; then tail -8 "$work/回单" >&2; echo "$label 应退 $want 实退 $got" >&2; exit 1; fi
        for line do
            grep -F -e "$line" "$work/回单" >/dev/null || { tail -9 "$work/回单" >&2; echo "$label 缺 $line" >&2; exit 1; }
        done
        echo "$label 通过（退 ${got}）"
    }
    ss_book=$src_book; ss_score=$src_score; ss_table=$src_table; ss_base=$src_base
    judge_sishi 四始原刊 1 '四始16章，445歌字，5340圈。子行取445，余行比4895，亥行横读445，首末比384' '续谱圈律全合14/14，末两章联合判1，关雎五章两册同字同律960/960' '影对底题3/4、章7/16。影对诗题4/4、章16/16' '4调各十二均得48曲，内七7声各行十二均得84声'
    cmp "$here/验例/四始原刊回单.txt" "$work/回单"
    original=$src_book
    ss_book="$work/试本"
    change '詩》四十八曲，八十四聲在其中矣' '詩》四十七曲，八十四聲在其中矣'
    judge_sishi 卷末曲数独动 1 '影结48曲84声，底结47曲84声'
    change '士虜敏祼將於京' '士膚敏祼將于京'
    judge_sishi 文王五章尚余一字 1 '侯服於周天命靡常殷士膚敏祼將于京' '影对底题3/4、章7/16'
    cp "$ss_book" "$work/五章"
    original="$work/五章"
    change '侯服於周天命靡常殷' '侯服于周天命靡常殷'
    original=$src_book
    judge_sishi 文王五章依影 1 '影对底题3/4、章8/16。影对诗题4/4、章16/16'
    change '△二章呦呦鹿食野之蒿' '△三章呦呦鹿食野之蒿'
    judge_sishi 鹿鸣底次断 2 '卷五章次'
    change '大雅》始，宮調曲也，各以其均宮音' '大雅》始，徵調曲也，各以其均宮音'
    judge_sishi 大雅调音不协 2 '宮調曲也'
    ss_book=$src_book
    original=$src_score
    ss_score="$work/试本"
    change '【088左】' '【088右】'
    judge_sishi 跨半页误接 2 '【088左】'
    change '【四章】
【104左】' '【三章】
【104左】'
    judge_sishi 关雎续谱章次断 2 '续谱章次'
    change '【105右】' '【106右】'
    judge_sishi 续末接错页 2 '【105右】'
    change '苹 林夷南無應黃大太夾姑仲蕤' '苹 林夷南無應黃大太夾姑仲'
    judge_sishi 缺圈不得借次栏 2 '【亥】'
    change '膚 南無應黃大太夾姑仲蕤林夷' '膚 南無應黃大太夾姑仲蕤林東'
    judge_sishi 圈外字 2 '一歌字十二圈'
    change '【续止】' '【续止】字'
    judge_sishi 续谱尾附字 2 '续谱余段'
    change '鹿鳴爲小雅始徵調' '鹿鳴爲小雅始角調'
    judge_sishi 擅换影调 2 '鹿鳴爲小雅始徵調'
    change '其 姑仲蕤林夷南無應黃大太夾
麗 林夷南無應黃大太夾姑仲蕤' '其 姑仲蕤林夷南無應黃太太夾
麗 林夷南無應黃大太夾姑仲蕤'
    judge_sishi 九十三页其酉另读太 1 '《文王·4》第22字其，酉行影太推大' '《文王·4》以子推余十一行362/363' '《文王·4》亥行纵横同位33/33' '续谱圈律全合13/14'
    grep -F '《文王·4》' "$work/回单" | grep -v '与底' > "$work/其酉"
    cmp "$here/验例/四始其酉另读.txt" "$work/其酉"
    change '熙 姑仲蕤林夷南無應黃大太夾' '熙 姑仲蕤林夷南夷應黃大太夾'
    judge_sishi 文王午行动 1 '《文王·4》第7字熙，午行影夷推無' '《文王·4》以子推余十一行362/363' '续谱圈律全合13/14'
    change '【亥】應夾夷蕤夷蕤夾應無蕤' '【亥】夾應夷蕤夷蕤夾應無蕤'
    judge_sishi 亥行首两字互换 1 '《文王·1》亥行纵横同位30/32' '《文王·1》以子推余十一行352/352' '续谱圈律全合13/14'
    change '鳩 南無應黃大太夾姑仲蕤林夷' '鳩 黃大太夾姑仲蕤林夷南無應'
    judge_sishi 关雎整列挪律 1 '《關雎·1》以子推余十一行176/176' '《關雎·1》亥行纵横同位15/16' '五章两册同字同律948/960'
    change '芩 林夷南無應黃大太夾姑仲蕤' '芩 黃夷南無應黃大太夾姑仲蕤'
    judge_sishi 鹿鸣子行独动 1 '《鹿鳴·3》以子推余十一行374/385' '《鹿鳴·3》亥行纵横同位35/35'
    change '文 黃大太夾姑仲蕤林夷南無應' '文 姑仲蕤林夷南無應黃大太夾'
    judge_sishi 文王首列挪调 1 '《文王·1》以子推余十一行352/352，按宮音核首末12/24' '续谱圈律全合13/14'
    change '膚 南無應黃大太夾姑仲蕤林夷' '虜 南無應黃大太夾姑仲蕤林夷'
    judge_sishi 文王影膚改虜 1 '《文王·5》影' '影对诗题4/4、章15/16' '续谱圈律全合14/14'
    ss_score=$src_score
    original=$src_base
    ss_base="$work/试本"
    change '國風·周南·關雎' '國風·周南·關睢'
    judge_sishi 诗题独动 1 '影对诗题3/4、章16/16'
    change '文王在上，於昭于天。' '文王在上，於昭於天。'
    judge_sishi 经于改於 1 '影对诗题4/4、章15/16'
    change '承 姑仲蕤林夷南無應黃大太夾' '丞 姑仲蕤林夷南無應黃大太夾'
    judge_sishi 清庙影歌动 1 '影对诗题4/4、章15/16' '《清廟·1》影'
    change '參 姑仲蕤林夷南無應黃大太夾' '參 姑夾蕤林夷南無應黃大太夾'
    judge_sishi 关雎第五章接旧谱 1 '末两章联合判0' '两册同字同律959/960'
    ss_base=$src_base
    original=$src_table
    ss_table="$work/试本"
    change '大呂	1	1	1	關	仲呂	仲呂	32	11' '大呂	1	1	1	關	太蔟	仲呂	32	11'
    judge_sishi 六册首章一格动 1 '六册關太，八册關仲' '关雎五章两册同字同律959/960'
    change '大呂	1	1	1	關	仲呂	仲呂	32	11' '夾鍾	1	1	1	關	仲呂	仲呂	32	11'
    judge_sishi 六册均次跳 2 '关雎表均次'
    ss_table=$src_table
    # 只在试本按本轮所读影字换字，复用外五的逐处清单。
    ss_book="$work/同影"
    cp "$src_book" "$ss_book"
    original=$ss_book
    adjust_copy() {
        change "$1" "$2"
        cp "$work/试本" "$original"
    }
    adjust_copy '文王在上於昭於天周' '文王在上於昭于天周'
    adjust_copy '侯於周服△五章' '侯于周服△五章'
    adjust_copy '侯服於周天命靡常殷' '侯服于周天命靡常殷'
    adjust_copy '士虜敏祼將於京' '士膚敏祼將于京'
    adjust_copy '無念爾祖聿脩厥德永' '無念爾祖聿修厥德永'
    adjust_copy '宜鑒於殷駿命不易△七章' '宜鑒于殷駿命不易△七章'
    adjust_copy '△一章呦呦鹿鳴食野食野之' '△一章呦呦鹿鳴食野之'
    adjust_copy '蘋我有嘉賓鼓瑟吹笙' '苹我有嘉賓鼓瑟吹笙'
    adjust_copy '△二章呦呦鹿食野之蒿' '△二章呦呦鹿鳴食野之蒿'
    adjust_copy '△三章呦鹿鳴食野之芩' '△三章呦呦鹿鳴食野之芩'
    adjust_copy '窕窕淑女鍾鼓樂之《清朝》' '窕淑女鐘鼓樂之《清廟》'
    adjust_copy '於穆清朝肅雍顯相' '於穆清廟肅雝顯相'
    adjust_copy '駿奔走在朝不顯不無射於人斯' '駿奔走在廟不顯不承無射於人斯'
    judge_sishi 四始人造全同 0 '影对底题4/4、章16/16。影对诗题4/4、章16/16'
    change '詩》四十八曲，八十四聲在其中矣' '詩》四十八曲，八十五聲在其中矣'
    ss_book="$work/试本"
    judge_sishi 单留底结异数 1 '底结48曲85声'
    ss_book="$work/同影"
    original=$src_score
    ss_score="$work/试本"
    change '逑 姑仲蕤林夷南無應黃大太夾' '逑 姑仲蕤林夷南無應黃大太蕤'
    judge_sishi 单留关雎首章尾音错 1 '按角音核首末23/24' '两册同字同律959/960'
    change '【亥】應夾夷蕤夷蕤夾應無蕤' '【亥】夾應夷蕤夷蕤夾應無蕤'
    judge_sishi 单留亥行错序 1 '续谱圈律全合13/14' '影对底题4/4、章16/16。影对诗题4/4、章16/16'
    ss_score=$src_score
    original=$src_table
    ss_table="$work/试本"
    change '大呂	1	1	1	關	仲呂	仲呂	32	11' '大呂	1	1	1	關	仲呂	夾鍾	32	11'
    judge_sishi 六册旧推不代影 0 '关雎五章两册同字同律960/960'
)

check_guanju() (
    mode=--关雎对格
    saved_book=$original
    original="$here/验例/关雎逐格.tsv"
    check 关雎两册 "$original" 0 '内七题5章，章4句，石经复引5章' '均位与页栏960/960，歌字对诗960/960，角起毕24/24' '推余十一均880/880，道码对旧推栏960/960，第五章两册同字同律192/192'
    cmp "$here/验例/关雎对格回单.txt" "$work/回单"
    change '大呂	5	1	1	參	仲呂	仲呂	38	3' '大呂	5	1	1	參	姑洗	仲呂	38	3'
    check 六册一律动 "$work/试本" 1 '六册參姑，八册參仲' '推余十一均879/880，道码对旧推栏960/960，第五章两册同字同律191/192'
    change '黃鍾	1	1	1	關	姑洗	姑洗	26	2' '黃鍾	1	1	1	關	仲呂	姑洗	26	2'
    check 黄钟始音独改 "$work/试本" 1 '角起毕23/24' '推余十一均869/880，道码对旧推栏948/960'
    change '大呂	5	1	1	參	仲呂	仲呂	38	3' '大呂	5	1	1	參	仲呂	姑洗	38	3'
    check 旧推不入道码推数 "$work/试本" 1 '应參推仲，见參仲旧推姑' '推余十一均880/880，道码对旧推栏959/960，第五章两册同字同律192/192'
    change '應鍾	5	4	4	之	夾鍾	夾鍾	106	12' '應鍾	5	4	4	之	夾鍾	夾鍾	106	11'
    check 末栏不占题位 "$work/试本" 1 '第106页第12栏' '均位与页栏959/960'
    change '大呂	1	1	1	關	仲呂	仲呂	32	11' '大呂	1	1	1	雎	仲呂	仲呂	32	11'
    check 六册歌字独改 "$work/试本" 1 '歌字对诗959/960' '第五章两册同字同律192/192'
    change '應鍾	5	4	4	之	夾鍾	夾鍾	106	12' '應鍾	5	4	3	之	夾鍾	夾鍾	106	12'
    check 末格回退 "$work/试本" 2 '外五缺读'
    table=$original
    original="$here/../影本旁证/外五对读.txt"
    chart_sample="$work/试本"
    change '芼 蕤林夷南無應黃大太夾姑仲' '芼 姑仲蕤林夷南無應黃大太夾'
    check 八册整列另调 "$table" 1 '六册芼蕤，八册芼姑' '推余十一均880/880，道码对旧推栏960/960，第五章两册同字同律180/192'
    original=$saved_book
    chart_sample="$here/../影本旁证/外五对读.txt"
    page_sample="$work/试本"
    change '關雎五章，章四句。' '關雎五章，章五句。'
    check 内七题句数动 "$table" 1 '内七题5章，章5句，石经复引5章'
    change '前代石經作《關雎》五章，今從之。' '前代石經作《關雎》六章，今從之。'
    check 石经复引动 "$table" 1 '内七题5章，章4句，石经复引6章'
)

check_waiwu() (
    mode=--外五
    check 外五原刊 "$original" 1 '《關雎》亥行纵横同位16/16' '《清廟》亥行纵横同位34/34' \
        '内七七声选得合四一勾尺工凡，五音字合四一尺工，去商字四余合一勾尺工凡' \
        '内七琴有84声，置84除12得7余0' '合300。另计商颂5，共305。内七记300另5' \
        '宮调底推120/120' '徵调底推120/120' '角调底推120/120' '羽调底推119/120' \
        '影校羽调第20行第6栏，影「凡工尺工」底「凡工凡工」推「凡工尺工」' \
        '四调题记4/4，底推479/480，商字0，影推480/480，影底479/480' \
        '冷氏同词11/12，其9个圈字南南潢南南太太潢姑，所用4律对引名4/4。兮南黃对南黃，末三句同字异谱4/4对' \
        '四始部属调头4/4，篇名同字3/4，逐章同字7/16' '十二均起毕去重48组，卷五载48曲84声，内七84声' \
        '外五，笙字1，均声1，周诗1，韵脚0，冷谱用律1，冷谱文字0，旋宫1，四始诗文0，末谱1' '末两章影对诗2/2，影对底0/2，颂影题对诗1，对底0' '以子推余十一行176/176，按角音核首末24/24' '以子推余十一行374/374，按羽音核首末24/24'
    change '凡工凡工△起調畢曲新說' '凡工尺工△起調畢曲新說'
    check 羽末依影 "$work/试本" 1 '羽调影推120/120，影底120/120' '底推480/480，商字0，影推480/480，影底480/480' '韵脚1，冷谱用律1，冷谱文字0'
    change '合一勾合一合勾合勾合一合' '合一四合一合勾合勾合一合'
    check 宫首混商 "$work/试本" 1 '宮调第1行第1栏，底「合一四合」推「合一勾合」' '底推478/480，商字1'
    change '合一勾合一合勾合勾合一合' '一合勾合合一勾合勾合一合'
    check 宫首两栏互换 "$work/试本" 1 '宮调底推118/120，商字0' '底推477/480'
    change '合一勾合一合勾合勾合一合' '合一上合一合勾合勾合一合'
    check 外字上 "$work/试本" 2 '七谱字以外'
    change '合一勾合一合勾合勾合一合' '合一合一合勾合勾合一合'
    check 宫少一字 "$work/试本" 2 '谱表字数'
    change '合凡工一一凡工一勾凡工一' '合凡尺一一凡工一勾凡工一'
    check 角末首栏题位 "$work/试本" 1 '影校角调第20行第1栏' '角调影推120/120，影底119/120'
    change '合工一工一工合工勾工合工' '合工合工一工合工勾工合工'
    check 次遇尾须避首 "$work/试本" 1 '羽调第13行第1栏，底「合工合工」推「合工一工」' '羽调底推118/120'
    change '正《小雅》十六篇起調畢曲用徵' '正《小雅》十七篇起調畢曲用徵'
    check 正小雅误计 "$work/试本" 1 '正《小雅》17篇' '四调题记3/4，底推479/480'
    change '韻腳或角或羽，通不用商' '韻腳或角或徵，通不用商'
    check 角失所协 "$work/试本" 1 '韵脚角或徵，通不用商。题合0' '四调题记3/4'
    change '用宮，韻腳或宮或徵，通不用商' '用宮，韻腳或宮或徵，通用商'
    check 题改用商 "$work/试本" 1 '通用商。题合0' '四调题记3/4'
    change '置八十四以十二除之，得七' '置八十五以十二除之，得七'
    check 内七有余 "$work/试本" 1 '置85除12得7余1' '均声0'
    change '置八十四以十二除之，得七' '置八十四以零除之，得七'
    check 不取零作除数 "$work/试本" 2 '外五缺读「零」'
    change '黃、太、姑、蕤、林、南、應七音，為黃鍾之均' '黃、太、姑、林、蕤、南、應七音，為黃鍾之均'
    check 琴笙换位 "$work/试本" 1 '明列黃太姑林蕤南應，对笙黃太姑蕤林南應' '均声0'
    change '南呂為羽，應鍾為變宮，蕤賓為變徵。此聲氣之元' '南呂為羽，應鍾為變宮，應鍾為變徵。此聲氣之元'
    check 后汉重律 "$work/试本" 2 '后汉志重律'
    change '一字之上有上字為仲呂正律' '一字之上有上字為夾鍾正律'
    check 未入七音的笙字也须核 "$work/试本" 1 '笙字合四一上勾尺工凡配黃太姑夾蕤林南應' '笙字0，均声1'
    change '上字之上有勾字為蕤賓正律' '四字之上有勾字為蕤賓正律'
    check 笙字链失接 "$work/试本" 2 '笙字前后失接'
    change '《國風》凡一百六十篇，皆角調' '《國風》凡一百六十一篇，皆角調'
    check 国风多一篇 "$work/试本" 1 '合301。另计商颂5，共306' '周诗0'
    change '《周頌》凡三十一篇及《魯頌》四篇' '《周頌》凡三十篇及《魯頌》五篇'
    check 两颂此增彼减 "$work/试本" 1 '周颂30、鲁颂5，合300' '周诗0'
    change '《變風》《變雅》雖有商音，亦無商調' '《變風》《變雅》雖有商音，亦有商調'
    check 商音商调分辨 "$work/试本" 1 '周诗0，韵脚0'
    change '神其燕矣安其所適' '神其燕娭安其所適'
    check 冷谱依影尚有引尾差 "$work/试本" 1 '冷氏同词12/12' '首尾同字0' '冷谱文字0'
    change '至「於其主在室」，共計九個其字' '至「其主在室」，共計九個其字'
    check 引尾依卷三尚有影差 "$work/试本" 1 '首尾同字1' '冷氏同词11/12' '冷谱文字0'
    change '以上九個「其」字' '以上八個「其」字'
    check 其少一 "$work/试本" 1 '外三原词「其」实9个，书载「其」8个' '冷谱用律0'
    change '兩個「如」字、兩個「在」字' '兩個「在」字、兩個「如」字'
    check 同数换字 "$work/试本" 1 '外三原词「如」实2个，书载「在」2个' '冷谱用律0'
    change '來格來從顯兮幽兮子子孫孫' '來從來格顯兮幽兮子子孫孫'
    check 卷三叠句移位 "$work/试本" 1 '另列叠句2/3' '冷谱用律0'
    change '安其所適其靈在天其主在濁聲' '安其所適其靈在地其主在濁聲'
    check 太常末三句断 "$work/试本" 1 '末三句连读0，另列叠句3/3' '冷谱用律0'
    change '右譜八句，共計三十二字。其間用中聲之宮者四字，用清聲之宮者三字' '右譜八句，共計三十二字。其間用中聲之宮者四字，用清聲之宮者四字'
    check 次曲分计多一 "$work/试本" 1 '分计33字，用律黃太姑林南' '冷谱用律0'
    change '有協太蔟者，有協黃鍾者' '有協林鍾者，有協黃鍾者'
    check 其改协林 "$work/试本" 1 '所用4律对引名3/4' '冷谱用律0'
    change '有協太蔟者，有協黃鍾者' '有協黃鍾者，有協黃鍾者'
    check 所协重名 "$work/试本" 2 '所协律名重出'
    change '兮字，一個是南呂，一個是黃鍾' '兮字，一個是黃鍾，一個是南呂'
    check 两兮翻序 "$work/试本" 1 '兮南黃对黃南' '冷谱用律0'
    change '「子子孫孫」一句內重疊兩字' '「子子孫孫」一句內重疊三字'
    check 重字种数 "$work/试本" 1 '子孙重字2种载3种' '冷谱用律0'
    change '右《四始詩》四十八曲' '右《四始詩》四十七曲'
    check 四始少一曲 "$work/试本" 1 '起毕去重48组，卷五载47曲' '旋宫0'
    change '四十八曲，八十四聲在其中矣' '四十八曲，八十三聲在其中矣'
    check 载声与琴不合 "$work/试本" 1 '卷五载48曲83声，内七84声' '旋宫0'
    change '羽調曲也，各以其均羽音起調畢曲' '羽調曲也，各以其均角音起調畢曲'
    check 两调同端 "$work/试本" 1 '起毕去重36组' '过周4，新组0' '四始部属调头3/4' '旋宫0'
    change '《鹿鳴》為《小雅》始' '《鹿鳴》為《大雅》始'
    check 鹿鸣改属 "$work/试本" 1 '四始部属调头3/4，篇名同字3/4' '旋宫0'
    change '《清朝》為《頌》之始' '《清廟》為《頌》之始'
    check 正题不正词 "$work/试本" 1 '篇名同字4/4，逐章同字7/16' '四始诗文0'
    change '△二章呦呦鹿食野之蒿' '△二章呦呦鹿鳴食野之蒿'
    check 鹿鸣补一字 "$work/试本" 1 '《鹿鳴》逐章同字1/3' '逐章同字8/16'
    change '△二章呦呦鹿食野之蒿' '△三章呦呦鹿食野之蒿'
    check 跳章 "$work/试本" 2 '外五章次'
    change '關關雎鳩在河之洲窈' '關關雎鳩，在河之洲窈'
    check 注点混入正文 "$work/试本" 2 '歌词夹杂非汉字'
    bookpath=$original
    original="$here/../影本旁证/外五对读.txt"
    chart_sample="$work/试本"
    change '合凡尺工 一凡尺工 勾凡尺工' '合凡一工 一凡尺工 勾凡尺工'
    check 仅改羽影 "$bookpath" 1 '影校羽调第20行第1栏' '羽调影推119/120，影底118/120'
    change '工凡尺工 凡工尺工' '工凡尺工 凡工凡工'
    check 影底同讹仍与推不同 "$bookpath" 1 '影校羽调第20行第6栏，影「凡工凡工」底「凡工凡工」推「凡工尺工」' '羽调影推119/120，影底120/120'
    change '合凡勾一 一凡勾一 勾凡勾一' '合凡勾一 一凡勾一 勾凡尺一'
    check 角末三列独改 "$bookpath" 1 '影校角调第18行第3栏' '角调影推119/120，影底119/120'
    change '來格來從 林姑潢林' '來格來從 林姑林林'
    check 来字两音改同 "$bookpath" 1 '末三句同字异谱3/4对' '冷谱用律0'
    change '如見其形 林姑潢林' '如見其形 林姑黃林'
    check 潢黄仅对律名时合 "$bookpath" 1 '圈字南南黃南南太太潢姑，所用4律对引名4/4' '冷谱用律1'
    change '顯兮幽兮 林南姑黃' '顯兮幽兮 林黃姑南'
    check 影中两兮互换 "$bookpath" 1 '兮黃南对南黃' '冷谱用律0'
    change '其主在室 姑黃太姑' '其主在室 東黃太姑'
    check 圈律失识 "$bookpath" 2 '外五缺读「東」'
    change '○ 周頌·清廟之什·清廟' '○ 周頌·清廟之什·清朝'
    check 诗经题改同底 "$bookpath" 1 '篇名同字4/4，逐章同字7/16' '四始诗文0'
    change '左右流之。' '左右求之。'
    check 诗经独改一字 "$bookpath" 1 '《關雎》第2章首差第7字' '逐章同字6/16'
    change '式燕以敖。(二章)' '式燕以敖。(三章)'
    check 诗经章次断 "$bookpath" 2 '诗经章次'
    change '合一勾合 一合勾合 勾合一合' '合一凡合 一合勾合 勾合一合'
    check 宫影首格 "$bookpath" 1 '影校宮调第1行第1栏' '宮调影推119/120，影底119/120'
    change '合工勾尺 一工勾尺 勾工勾尺' '一工勾尺 合工勾尺 勾工勾尺'
    check 徵影过页错置 "$bookpath" 1 '影校徵调第15行第1栏' '影校徵调第15行第2栏' '徵调影推118/120，影底118/120'
    change '參 姑仲蕤林夷南無應黃大太夾' '參 姑夾蕤林夷南無應黃大太夾'
    check 关首丑行 "$bookpath" 1 '《關雎》第1字參，丑行影夾推仲' '以子推余十一行175/176，按角音核首末23/24' '末谱0'
    change '參 姑仲蕤林夷南無應黃大太夾' '參 黃大太夾姑仲蕤林夷南無應'
    check 关首整列齐移 "$bookpath" 1 '以子推余十一行176/176，按角音核首末12/24' '末谱0'
    change '芼 蕤林夷南無應黃大太夾姑仲' '芼 姑林夷南無應黃大太夾姑仲'
    check 关中子行独动 "$bookpath" 1 '《關雎》第7字芼，丑行影林推仲' '以子推余十一行165/176，按角音核首末24/24' '末谱0'
    change '清廟爲頌之始' '清朝爲頌之始'
    check 颂题改同底 "$bookpath" 1 '颂影题对诗0，对底1' '末谱0'
    change '始羽調曲也各以其均羽音' '始角調曲也各以其均羽音'
    check 颂影调音相背 "$bookpath" 1 '第105页影题《清廟》角调羽音' '末谱0'
    change '於 南無應黃大太夾姑仲蕤林夷' '於 南無應黃大太夾姑仲蕤林仲'
    check 颂首亥行 "$bookpath" 1 '《清廟》第1字於，亥行影仲推夷' '以子推余十一行373/374，按羽音核首末23/24' '末谱0'
    change '駿 蕤林夷南無應黃大太夾姑仲' '駿 蕤林夷南無應黃大太夾東仲'
    check 颂圈外字 "$bookpath" 2 '一歌字十二圈'
    change '承 姑仲蕤林夷南無應黃大太夾' '丞 姑仲蕤林夷南無應黃大太夾'
    check 颂影承字动 "$bookpath" 1 '影对诗1/2，影对底0/2' '以子推余十一行374/374' '末谱0'
    change '斯 南無應黃大太夾姑仲蕤林夷' '斯 南無應黃大太夾姑仲蕤林'
    check 颂影脱末圈 "$bookpath" 2 '107页颂九字'
    change '右四始詩四十八曲八十四聲' '右四始詩四十九曲八十四聲'
    check 影结曲数独改 "$bookpath" 1 '第107页结49曲84声' '卷五载48曲84声' '末谱0'
    change '右四始詩四十八曲八十四聲' '右四始詩四十八曲八十五聲'
    check 影结声数独改 "$bookpath" 1 '第107页结48曲85声' '卷五载48曲84声' '末谱0'
    # 人造全同样本。只换试本，明列每一处改字，不能据此销案。
    chart_sample=
    cp "$bookpath" "$work/全同"
    original="$work/全同"
    adjust_copy() {
        change "$1" "$2"
        cp "$work/试本" "$original"
    }
    adjust_copy '凡工凡工△起調畢曲新說' '凡工尺工△起調畢曲新說'
    adjust_copy '神其燕矣安其所適' '神其燕娭安其所適'
    adjust_copy '至「於其主在室」，共計九個其字' '至「其主在室」，共計九個其字'
    adjust_copy '文王在上於昭於天周' '文王在上於昭于天周'
    adjust_copy '侯於周服△五章' '侯于周服△五章'
    adjust_copy '侯服於周天命靡常殷' '侯服于周天命靡常殷'
    adjust_copy '士虜敏祼將於京' '士膚敏祼將于京'
    adjust_copy '無念爾祖聿脩厥德永' '無念爾祖聿修厥德永'
    adjust_copy '宜鑒於殷駿命不易△七章' '宜鑒于殷駿命不易△七章'
    adjust_copy '△一章呦呦鹿鳴食野食野之' '△一章呦呦鹿鳴食野之'
    adjust_copy '蘋我有嘉賓鼓瑟吹笙' '苹我有嘉賓鼓瑟吹笙'
    adjust_copy '△二章呦呦鹿食野之蒿' '△二章呦呦鹿鳴食野之蒿'
    adjust_copy '△三章呦鹿鳴食野之芩' '△三章呦呦鹿鳴食野之芩'
    adjust_copy '窕窕淑女鍾鼓樂之《清朝》' '窕淑女鐘鼓樂之《清廟》'
    adjust_copy '於穆清朝肅雍顯相' '於穆清廟肅雝顯相'
    adjust_copy '駿奔走在朝不顯不無射於人斯' '駿奔走在廟不顯不承無射於人斯'
    check 人造全同 "$original" 0 '底推480/480，商字0，影推480/480，影底480/480' '冷氏同词12/12' '篇名同字4/4，逐章同字16/16' '外五，笙字1，均声1，周诗1，韵脚1，冷谱用律1，冷谱文字1，旋宫1，四始诗文1，末谱1' '末两章影对诗2/2，影对底2/2，颂影题对诗1，对底1'
    change '凡工尺工△起調畢曲新說' '凡工凡工△起調畢曲新說'
    check 单留韵脚差 "$work/试本" 1 '周诗1，韵脚0，冷谱用律1，冷谱文字1，旋宫1，四始诗文1'
    change '神其燕娭安其所適' '神其燕矣安其所適'
    check 单留冷谱字差 "$work/试本" 1 '韵脚1，冷谱用律1，冷谱文字0，旋宫1，四始诗文1'
    change '侯于周服△五章' '侯於周服△五章'
    check 单留文王于字差 "$work/试本" 1 '逐章同字15/16' '韵脚1，冷谱用律1，冷谱文字1，旋宫1，四始诗文0'
    change '有協南呂者，有協姑洗者' '有協姑洗者，有協南呂者'
    check 所协集合换列序无妨 "$work/试本" 0 '外五载9个其协姑南太黃' '所用4律对引名4/4'
    change '徵調曲也，各以其均徵音起調畢曲' '徵調曲也，各以其均宮音起調畢曲'
    check 单留旋宫冲突 "$work/试本" 1 '起毕去重36组' '冷谱文字1，旋宫0，四始诗文1'
    # 照第106页两个「濟」曾误置的情形复做。余十一行全合，末谱一项必须报差。
    bookpath=$original
    original="$here/../影本旁证/外五对读.txt"
    chart_sample="$work/试本"
    change '濟 姑仲蕤林夷南無應黃大太夾
濟 黃大太夾姑仲蕤林夷南無應' '濟 黃大太夾姑仲蕤林夷南無應
濟 姑仲蕤林夷南無應黃大太夾'
    check 二济整列颠倒 "$bookpath" 1 '第9字濟，亥行纵录應横录夾' '第10字濟，亥行纵录夾横录應' '《清廟》亥行纵横同位32/34' '以子推余十一行374/374，按羽音核首末24/24' '韵脚1，冷谱用律1，冷谱文字1，旋宫1，四始诗文1，末谱0'
    change '【106右】夾應夾無夷仲夷夾應仲夾仲' '【106右】夾應夾無夷仲夷應夾仲夾仲'
    check 二济横行颠倒 "$bookpath" 1 '第9字濟，亥行纵录夾横录應' '第10字濟，亥行纵录應横录夾' '《清廟》亥行纵横同位32/34' '四始诗文1，末谱0'
    change '【105关】夾應無夷仲夷仲夾' '【105关】夾應無夷仲夷應夾'
    check 关亥横读一格动 "$bookpath" 1 '第7字芼，亥行纵录仲横录應' '《關雎》亥行纵横同位15/16' '四始诗文1，末谱0'
    change '【107颂】無夷仲夾仲夾應無夷' '【107颂】無夷仲夾仲夾應無夷林'
    check 颂末横读多字 "$bookpath" 2 '亥行多字'
)
check_sandiao() (
    mode=--三调
    check 三调原刊 "$original" 1 \
        '魏书平調作宮，卷八引作角' '魏书「其瑟調以宫為主清調以商為主平調以宫為主」有名3/3，同主声2/3' \
        '通典「其瑟調以宮為主，清調以商為主，平調以角為主。」有名3/3，同主声3/3' \
        '文献通考有主声宮而未明调名，留空' '有名2/3，同主声2/2' \
        '平调五弦十徽对内五相生5/5；散声林鍾南呂黃鍾太蔟姑洗林鍾南呂' \
        '平調引主角，定弦句主角，先上第3弦，琴家旧名角，对黃鍾管' '内六反推第3弦散声黃鍾，内六另题平調第3弦黃鍾，合1' \
        '清調引主商，定弦句主商，先上第2弦' '瑟調引主宮，定弦句主宮，先上第1弦' \
        '朱氏推古调为正調，先上第4弦对黃鍾，推句合1。内七3等4调，次第4/4，瑟調最高' \
        '三调引主对定弦3/3，所上弦对旧名3/3，律管对均主3/3，旁本无差2/3'
    change '平調以角為主，清調以商為主，瑟調以宮為主。' '平調以宮為主，清調以商為主，瑟調以宮為主。'
    check 朱引平调暂从魏书 "$work/试本" 1 '有名3/3，同主声3/3' '通典平調作角，卷八引作宮' '文献通考平調作角，卷八引作宮' '三调引主对定弦2/3' '旁本无差1/3'
    change '平調以角為主，清調以商為主，瑟調以宮為主。' '清調以商為主，瑟調以宮為主，平調以角為主。'
    check 朱引轮次仍按名取 "$work/试本" 1 '三调引主对定弦3/3' '旁本无差2/3'
    change '平調以角為主，清調以商為主，瑟調以宮為主。' '平調以角為主，平調以商為主，瑟調以宮為主。'
    check 引语重名 "$work/试本" 2 '三调引语重名'
    change '以角為主者，先上第三弦' '以角為主者，先上第二弦'
    check 平调改上二弦 "$work/试本" 1 '内六反推第2弦散声南呂，内六另题平調第3弦黃鍾，合0' '所上弦对旧名2/3'
    change '以商為主者，先上第二弦，吹黃鍾律管' '以商為主者，先上第二弦，吹大呂律管'
    check 清调改吹大吕 "$work/试本" 1 '律管对均主2/3' '内六另题平調第3弦黃鍾，合1'
    change '蓋琴家謂琴一弦為宮，二弦為商，三弦為角' '蓋琴家謂琴一弦為宮，二弦為角，三弦為商'
    check 琴家旧名移次 "$work/试本" 1 '三调引主对定弦3/3，所上弦对旧名1/3'
    change '由是推之，古調當先上第四弦' '由是推之，古調當先上第三弦'
    check 古调改上三弦 "$work/试本" 1 '朱氏推古调为正調，先上第3弦对黃鍾，推句合0'
    change '六十調新說：五音琴以第三弦散聲為黃鍾' '六十調新說：五音琴以第三弦散聲為大呂'
    check 只换内六明文 "$work/试本" 1 '内六反推第3弦散声黃鍾，内六另题平調第3弦大呂，合0'
    change '三曰小琴清調；四曰瑟調。瑟調最高' '三曰小琴瑟調；四曰清調。清調最高'
    check 只换内七列次 "$work/试本" 1 '内七3等4调，次第2/4，清調最高'
    bookpath=$original
    original="$here/../影本旁证/三调主声三载.txt"
    chart_sample="$work/试本"
    change '平調以宫為主' '平調以角為主'
    check 旁本平调试作角 "$bookpath" 0 '旁本无差3/3' '有名2/3，同主声2/2'
    change '其调以宫为主' '其瑟调以宫为主'
    check 通考试添名 "$bookpath" 1 '文献通考「其瑟调以宫为主，清调商为主，平调以角为主。」有名3/3，同主声3/3' '旁本无差1/3'
    change '平調以角為主。' '平調以商為主。'
    check 通典平主改商 "$bookpath" 1 '通典平調作商，卷八引作角' '旁本无差1/3'
)
check_geshi() (
    mode=--歌诗
    check 歌诗原刊 "$original" 1 \
        '简用「瑟笙磬鼓」，无磬用缶、无瑟用琴，合1' \
        '题6器「靴拊鼓鍾琴笙」，次第6/6，末段「琴笙鍾鼓靴拊」同器6/6，省祝、先拊、代鞞、钟磬用法4/4' \
        '魯鼓半以下圆7方5，尽用圆13方10，题与谱号次序对留样1' '薛鼓半以下圆5方3，尽用圆16方12，题与谱号次序对留样1' \
        '两本题名各对留样4/4，节数对周礼4/4，先听三例3/3，首例复引合1' \
        '例9节，先听5，余4' '例7节，先听3，余4' '例5节，先听1，余4' \
        '郊祀舞谱9段，文7、武2' '至元八室舞谱14段，文12、武2' '泰定十室舞谱16段，文14、武2' '天历新制舞谱1段，文0、武1' \
        '元谱第11段，至元八室「大吕角二成」原作「問聲作」' '间声明注1处，首注合1，問字1处' \
        '元谱40段，场合4/4，始听对朱文40，前令对始听及小结40，后令对书载15声合40，终听三鼓40，后令共600' \
        '乾宁调题4/4，逐调共6成，乐章题6成，舞谱题6成，词实数32字，字数合1' \
        '惟皇｜上帝｜監德｜昭明｜祀考｜承天｜治底｜隆平｜孝思｜維則｜禋祀｜薦誠｜神其｜降格｜萬福｜来并' \
        '原词整组16，余0字，完整组间15处' '4言8句得32字，刊32字。每2字1鼓，整组得16声，余0字，刊15声，差1' \
        '明太常每1句3鼓，若取8句折24声，余0句（推算）' '朱引与元谱、歌句对读合1，逐组算鼓与刊数差1' \
        '两卷五声对读5/5，康衢起毕5/5，次序5/5，异调5种，题5调、下2首同' '夏商专调2/2，五篇歌词逐字全同0/5' \
        '康衢卷八16字、旁本16字，首差第3字' '击壤卷八21字、旁本22字，首差第17字' '南风卷八26字、旁本26字，首差第12字' \
        '夏训卷八63字、旁本63字，首差第47字' '那卷八89字、旁本88字，首差第7字' '按篇计调共17组，明题7组，推得10组' \
        '外八歌诗，歌器与鼓图1，四曲乐节1，逐组歌鼓0，诗调与歌词0'
    change '若無瑟，則以琴代之' '若無瑟，則以笙代之'
    check 简用换器 "$work/试本" 1 '无瑟用笙，合0' '歌器与鼓图0'
    change '第四，鍾不可缺。如有磬' '第四，琴不可缺。如有磬'
    check 六器重名 "$work/试本" 1 '次第5/6' '同器5/6'
    change '琴笙鍾鼓靴拊節奏' '琴笙鍾鼓靴靴節奏'
    check 末段缺拊 "$work/试本" 1 '次第6/6，末段「琴笙鍾鼓靴靴」同器5/6'
    change '擊跳鼓邊以代應鞞' '擊跳鼓邊以代朔鞞'
    check 代应有误 "$work/试本" 1 '钟磬用法3/4' '歌器与鼓图0'
    change '無以知其得失，雖見於經' '知其得失，雖見於經'
    check 去存疑句 "$work/试本" 1 '释与存疑句合0' '歌器与鼓图0'
    change '七節者，三節先以聽' '七節者，二節先以聽'
    check 少听一节 "$work/试本" 1 '例7节，先听2，余5' '节数对周礼4/4，先听三例2/3'
    change '《采蘋》《采繁》皆五節' '《采繁》《采蘋》皆五節'
    check 同节换题 "$work/试本" 1 '两本题名各对留样2/4，节数对周礼4/4，先听三例3/3'
    change '《狸首》七節，《采蘋》' '《狸首》八節，《采蘋》'
    cp "$work/试本" "$work/换节"
    bookpath=$original
    original="$work/换节"
    change '七節者，三節先以聽' '八節者，四節先以聽'
    check 两句同改 "$work/试本" 1 '例8节，先听4，余4' '节数对周礼3/4，先听三例3/3'
    original=$bookpath
    change '凡擊鼓十五聲' '凡擊鼓十六聲'
    cp "$work/试本" "$work/十六声"
    check 只改十五为十六 "$work/试本" 1 '后令对书载16声合0' '刊16声，差0' '朱引与元谱、歌句对读合0'
    change '以後每歌二字擊鼓一聲' '以後每歌三字擊鼓一聲'
    check 三字一鼓 "$work/试本" 1 '原词整组10，余2字，完整组间9处' '整组得10声，余2字，刊15声，差-5'
    change '下有小注雲「二聲鍾、一聲鼓」' '下有小注雲「一聲鍾、二聲鼓」'
    check 朱注钟鼓对换 "$work/试本" 1 '首段间声2钟1鼓，朱引1钟2鼓' '首注合0'
    change '歌用四言八句，共計三十二字' '歌用四言七句，共計二十八字'
    check 句与字同改 "$work/试本" 1 '词实数32字，字数合0' '4言7句得28字，刊28字' '若取7句折21声'
    change '每歌一句畢，乃擊鼓三聲' '每歌三句畢，乃擊鼓三聲'
    check 太常改三句 "$work/试本" 1 '明太常每3句3鼓，若取8句折6声，余2句' '朱引与元谱、歌句对读合0'
    change '以後每歌二字擊鼓一聲' '以後每歌○字擊鼓一聲'
    check 缺读组字 "$work/试本" 2 '外八缺读「○」'
    change '【黃鍾之羽，南呂起調畢曲】' '【黃鍾之羽，林鍾起調畢曲】'
    check 羽调改律 "$work/试本" 1 '康衢黃鍾之羽，刊林鍾起毕，内七推南呂' '康衢起毕4/5' '暂不推下二首'
    change '【黃鍾之羽，南呂起調畢曲】' '【黃鍾之徵，林鍾起調畢曲】'
    check 同律重调 "$work/试本" 1 '康衢起毕5/5，次序4/5，异调4种' '暂不推下二首'
    change '譜乃黃鍾五調，下二首同' '譜乃黃鍾五調，下一首同'
    check 下改一首 "$work/试本" 1 '题5调、下1首同' '暂不推下二首'
    change '黃鍾徵以林鍾起調林鍾畢曲' '黃鍾徵以林鍾起調姑洗畢曲'
    check 夏训只改毕曲 "$work/试本" 1 '夏训黃鍾徵，林鍾起、姑洗毕，推林鍾，合0' '夏商专调1/2'
    change '《後漢志》曰：「黃鍾為宮，太蔟為商，姑洗為角' '《後漢志》曰：「黃鍾為宮，夾鍾為商，姑洗為角'
    check 内七换商 "$work/试本" 1 '内七夾鍾为商，外四太蔟为商' '两卷五声对读4/5，康衢起毕4/5' '夏商专调1/2'
    change '各以本律為宮而生四律。如黃鍾為宮，則太蔟為商' '各以本律為宮而生四律。如黃鍾為宮，則夾鍾為商'
    check 外四换商 "$work/试本" 1 '两卷五声对读4/5，康衢起毕5/5' '暂不推下二首'
    change '立我丞民莫匪爾極' '立我烝民莫匪爾極'
    check 康衢同旁本 "$work/试本" 1 '康衢逐字同，共16字' '五篇歌词逐字全同1/5'
    original="$here/../影本旁证/歌诗与乐舞九段.txt"
    chart_sample="$work/试本"
    change '鼓：○□○○□□○□○○□' '鼓：□○○○□□○□○○□'
    check 圆方换序 "$bookpath" 1 '魯鼓半以下圆7方5，尽用圆13方10，题与谱号次序对留样0' '歌器与鼓图0'
    change '○□○□○○○□□○□○。魯鼓' '○□○□○○○□□○□□。魯鼓'
    check 圆改一方 "$bookpath" 1 '魯鼓半以下圆6方6，尽用圆12方11'
    change '鼓：○□○○□□○□○○□' '鼓：●□○○□□○□○○□'
    check 鼓图未识 "$bookpath" 2 '鼓图有未识谱号'
    change '《貍首》，七節三正' '《貍首》，八節三正'
    check 只动周礼 "$bookpath" 1 '节数对周礼3/4，先听三例3/3'
    change '姑洗羽一成(詞同前)' '姑洗羽二成(詞同前)'
    check 乾宁末成 "$bookpath" 1 '乾宁调题3/4，逐调共7成，乐章题6成，舞谱题6成'
    change '惟皇上帝監德昭明祀考承天治底隆平' '惟皇上帝監德昭明祀考承天治底隆'
    check 乾宁脱字 "$bookpath" 1 '词实数31字，字数合0' '原词整组15，余1字，完整组间14处'
    change '問聲' '間聲'
    check 擅同问间 "$bookpath" 1 '后令对书载15声合40' '問字0处' '朱引与元谱、歌句对读合0'
    change '圜鐘宫三成始聽三鼓' '圜鐘宫三成始聽四鼓'
    check 只换始听 "$bookpath" 1 '始听对朱文39，前令对始听及小结39，后令对书载15声合40'
    change '(二聲鐘一聲鼓)一鼓稍前' '(二聲鐘一聲鼓)二鼓稍前'
    check 元谱跳号 "$bookpath" 2 '元谱第1段鼓次不连续，应为第1鼓，读到第2鼓'
    change '三鼓畢間聲作(二聲鐘一聲鼓)' '二鼓畢間聲作(二聲鐘一聲鼓)'
    check 前奏小结 "$bookpath" 1 '始听对朱文40，前令对始听及小结39'
    change '十四鼓三叩頭拜舞十五鼓躬身受終聽三鼓(止)裕宗' '十四鼓五叩頭拜舞十五鼓躬身受終聽三鼓(止)裕宗'
    check 动作数不作鼓数 "$bookpath" 1 '后令对书载15声合40，终听三鼓40，后令共600'
    change '南風之薰兮可以解吾民之愠兮' '南風之薰兮可以解吾民之慍兮'
    check 旁本南风 "$bookpath" 1 '南风逐字同，共26字' '五篇歌词逐字全同1/5'
    change '十五鼓躬身受終聽三鼓(止)裕宗' '十五鼓躬身受終聽二鼓(止)裕宗'
    check 末鼓独改 "$bookpath" 1 '后令对书载15声合40，终听三鼓39，后令共600'
    change '天歷三年新製樂舞' '天历三年新製樂舞'
    check 脱第四场 "$bookpath" 2 '元谱应有四场'
    # 人工对照，专验判词可以翻转。所有改动均在临时副本。
    # 逐段添十六鼓，对十六声试本。先保留五篇原差，再使这五段旁词逐字同底稿。
    perl -0777 -pe '$n=s/受\n?終\n?聽/十六鼓受終聽/g; die "expected forty endings" unless $n==40' "$original" > "$work/试本"
    check 人造四十段十六鼓 "$work/十六声" 1 '后令对书载16声合40，终听三鼓40，后令共640' '逐组歌鼓1，诗调与歌词0'
    perl -0777 -pe 's/立我烝民/立我丞民/;s/帝何力於我\n哉/何有帝力哉/;s/之愠兮/之慍兮/;s/懔乎/凜乎/;s/爲人上者/為人上者/;s/置我鞉鼓/置我跳鼓/;s/鞉鼓淵淵/靴鼓淵淵/;s/嘒嘒管聲/彗々管聲/;s/庸鼓有斁/庸鼓有敦/;s/顧予烝嘗/顧予丞嘗/' "$work/试本" > "$work/同词试本"
    chart_sample="$work/同词试本"
    check 人造鼓词皆同 "$work/十六声" 0 '五篇歌词逐字全同5/5' '外八歌诗，歌器与鼓图1，四曲乐节1，逐组歌鼓1，诗调与歌词1'
)
check_lvzhun_directions() (
    mode=--律准分向
    check 分向九法 "$original" 1 '宣声九尺折900分' \
        '损弃益弃，合3/12' '损弃益舍，合3/12' '损弃益进，合3/12' \
        '损舍益弃，合3/12' '损舍益舍，合3/12' '损舍益进，合3/12' \
        '损进益弃，合8/12' '损进益进，合5/12' \
        '损进益舍，合11/12，依设柱次序 600 800 534 712 475 633 844 563 751 501 668 450。差 姑洗推712刊713' \
        '分向九法最多合11/12，共1种搭配'
    change '第五弦七尺一寸三分設柱' '第五弦七尺一寸二分設柱'
    check 分向姑洗试减一分 "$work/试本" 0 '损进益舍，合12/12' '分向九法最多合12/12，共1种搭配'
)
check_lvzhun() (
    mode=--律准
    check 律准原刊 "$original" 1 \
        '京房13弦、隐间9尺、管9寸，王朴13弦、宣声900分、管9寸，制合1' \
        '朱氏瑟尺9段，9寸乘9分乘9厘，得729厘，分度合1' '旋宫12均乘7调得84调，原题84调，合1' \
        '承前刊800分得1600/3，商533余1，弃533舍533' '承前刊534分得712/1，商712余0，弃712舍712' \
        '第11弦無射，清标0，位合1，刊501分' '另取全弦900分折半得450/1' \
        '弦号律名清标12/12，全程恰等3/12；恰算弃余3/12、舍余3/12，承书弃余7/12、舍余10/12' \
        '全程恰算统一取整偏量最多合6/12，偏量范围[25/27, 1)分' '逐步承书统一取整偏量最多合10/12，偏量范围[1/3, 2/3)分' \
        '整分自续[0, 1/3)分，合3/12，首差步号3，依设柱次序 600 800 533 710 473 630 840 560 746 497 662 450' \
        '整分自续[1/3, 1/2)分，合3/12，首差步号3，依设柱次序 600 800 533 711 474 632 843 562 749 499 665 450' \
        '整分自续[1/2, 2/3)分，合3/12，首差步号3，依设柱次序 600 800 533 711 474 632 843 562 749 499 665 450' \
        '整分自续[2/3, 1)分，合5/12，首差步号4，依设柱次序 600 800 534 712 475 634 846 564 752 502 670 450' \
        '整分自续统一偏量最多合5/12，至少7柱不同' '外四实得正律12种、清声1处，三段数合1' \
        '和笙半声黃鍾，准末弦黃鍾，外八黃鍾清，声合1，末柱恰半1' \
        '文献通考宣声「九尺」折900分，对底稿同长1，13弦，逐柱同号同长同律同音区12/12，超过本载全长0柱' \
        '旧五代史宣声「九寸」折90分，对底稿同长0，13弦，逐柱同号同长同律同音区12/12，超过本载全长12柱'
    change '第十一弦五尺一分設柱' '第十一弦五尺一寸設柱'
    check 无射改寸 "$work/试本" 1 '第11弦無射，清标0，位合1，刊510分' '逐柱同号同长同律同音区11/12'
    change '第五弦七尺一寸三分設柱' '第六弦七尺一寸三分設柱'
    check 重占第六弦 "$work/试本" 1 '第6弦姑洗，清标0，位合0' '弦号律名清标11/12'
    change '六尺設柱如林鍾' '六尺設柱如南呂'
    check 首柱重律 "$work/试本" 1 '第8弦南呂，清标0，位合0' '外四实得正律11种、清声1处，三段数合0'
    change '設柱為黃鍾之清聲' '設柱為黃鍾'
    check 末柱失清 "$work/试本" 1 '第13弦黃鍾，清标0，位合0' '清声0处，三段数合0'
    change '第十三弦四尺五寸設柱' '第十三弦四尺六寸設柱'
    check 末柱非半 "$work/试本" 1 '刊460分，恰算450/1' '末柱恰半0'
    change '宣聲長九尺，張弦各如' '宣聲長九寸，張弦各如'
    check 主载改寸 "$work/试本" 1 '王朴13弦、宣声90分、管9寸，制合0' '旧五代史宣声「九寸」折90分，对底稿同长1' '超过本载全长12柱'
    # 原表全长为偶数。只在试本加一分，使末弦折半恰好落在舍余的分界上。
    change '宣聲長九尺，張弦各如' '宣聲長九尺一分，張弦各如'
    check 半分临界 "$work/试本" 1 '另取全弦901分折半得901/2，商450余1，弃450舍451' \
        '整分自续[1/3, 1/2)分，合9/12，首差步号1，依设柱次序 601 801 534 712 475 633 844 563 751 501 668 450' \
        '整分自续[1/2, 2/3)分，合8/12，首差步号1，依设柱次序 601 801 534 712 475 633 844 563 751 501 668 451'
    change '聲有十二均，合八十四調' '聲有十二均，合八十三調'
    check 旋宫少调 "$work/试本" 1 '旋宫12均乘7调得84调，原题83调，合0'
    change '長丈而十三弦，隱間九尺' '長丈而十二弦，隱間九尺'
    check 京房少弦 "$work/试本" 1 '京房12弦' '宣声900分、管9寸，制合0'
    change '分內均作九厘，擬軒轅' '分內均作八厘，擬軒轅'
    check 瑟尺末级少厘 "$work/试本" 1 '9寸乘9分乘8厘，得648厘，分度合0'
    change '和笙之十三簧，律準之十三弦' '和笙之十二簧，律準之十三弦'
    check 外八少簧 "$work/试本" 1 '外八12簧、13弦' '三段数合0'
    change '古人律準十三弦，和笙' '古人律準十四弦，和笙'
    check 内八多弦 "$work/试本" 1 '复引律准14弦' '三段数合0'
    change '其一簧為黃鍾之半聲' '其一簧為大呂之半聲'
    check 小笙错律 "$work/试本" 1 '和笙半声大呂' '声合0'
    change '皆以小者為黃鍾之清聲' '皆以小者為大呂之清聲'
    check 外八错律 "$work/试本" 1 '外八大呂清，声合0'
    change '△十三簧為小笙' '△十二簧為小笙'
    check 题笙少簧 "$work/试本" 1 '内八小笙题12簧，注13簧' '三段数合0'
    change '第五弦七尺一寸三分設柱' '第五弦七尺一寸二分設柱'
    check 试姑洗少分 "$work/试本" 1 '全程恰算统一取整偏量最多合7/12' '逐步承书统一取整偏量最多合11/12，偏量范围[1/3, 1)分'
    change '第十弦五尺三寸四分設柱' '第十弦五尺三寸三分設柱'
    check 试南吕少分 "$work/试本" 1 '逐步承书统一取整偏量最多合11/12，偏量范围[1/3, 2/3)分'
    # 人造一个可自续的序列，只用于验证偏量边界。
    change '第五弦七尺一寸三分設柱為姑洗，第十二弦四尺七寸五分設柱為應鍾，第七弦六尺三寸三分設柱為蕤賓，第二弦八尺四寸四分設柱為大呂，第九弦五尺六寸三分設柱為夷則，第四弦七尺五寸一分設柱為夾鍾，第十一弦五尺一分設柱為無射，第六弦六尺六寸八分設柱為仲呂' \
           '第五弦七尺一寸二分設柱為姑洗，第十二弦四尺七寸五分設柱為應鍾，第七弦六尺三寸四分設柱為蕤賓，第二弦八尺四寸六分設柱為大呂，第九弦五尺六寸四分設柱為夷則，第四弦七尺五寸二分設柱為夾鍾，第十一弦五尺二分設柱為無射，第六弦六尺七寸設柱為仲呂'
    check 人造自续全合 "$work/试本" 1 '逐步承书统一取整偏量最多合12/12，偏量范围[2/3, 1)分' '整分自续[2/3, 1)分，合12/12，首差步号0' '整分自续统一偏量最多合12/12，至少0柱不同'
    change '第十弦五尺三寸四分設柱' '第十弦五尺三分四寸設柱'
    check 寸分倒置 "$work/试本" 2 '律准尺、寸、分缺读或倒置'
    change '，第七弦六尺三寸三分設柱為蕤賓' ''
    check 缺蕤宾柱 "$work/试本" 2 '律准不足十二柱'
    bookfile=$original
    original="$here/../影本旁证/王朴律准两载.txt"
    chart_sample="$work/试本"
    change '十三弦宣聲長九寸' '十三弦宣聲長九尺'
    check 旁本只换尺寸 "$bookfile" 1 '旧五代史宣声「九尺」折900分，对底稿同长1，13弦，逐柱同号同长同律同音区12/12，超过本载全长0柱'
    change '第十一弦五尺一分，设柱为无射' '第十一弦五尺一寸，设柱为无射'
    check 通考只换柱长 "$bookfile" 1 '文献通考宣声「九尺」折900分，对底稿同长1，13弦，逐柱同号同长同律同音区11/12' '旧五代史宣声「九寸」折90分，对底稿同长0，13弦，逐柱同号同长同律同音区12/12'
)
check_shengse() (
    mode=--笙定瑟
    check 笙定瑟底稿 "$original" 0 \
        '外八所引通考对内七24/24，第二十五弦另见朱氏续说' '取定瑟笙字反查定琴五句5/5' \
        '大呂在「合四」间，左推1、右推1、暂隔1，邻音合1' '补第2、14弦，对内七2/2' \
        '补第4、16弦，对内七2/2' '补第9、21弦，对内七2/2' '补第11、23弦，对内七2/2' \
        '七组次吹四一上勾尺工凡，明列17/17，邻音4/4，补弦8/8，对内七25/25'
    change '無射在於 「工凡」二音之間' '無射在於「工凡」二音之間'
    check 夹律空格可省 "$work/试本" 0 '邻音4/4，补弦8/8，对内七25/25'
    change '第十三弦黃鍾清聲，即中弦也' '第十三弦大呂清聲，即中弦也'
    check 引文单改 "$work/试本" 1 '外八所引通考对内七23/24' '对内七25/25'
    change '復吹六字，定第二十五弦，為黃鍾之子聲' '復吹六字，定第二十五弦，為大呂之子聲'
    check 末弦另改 "$work/试本" 1 '外八所引通考对内七24/24' '瑟第25弦内七律位24，外八律位25' '明列16/17'
    change '隔第二弦不先定者，以俗笙無背四故也' '隔第四弦不先定者，以俗笙無背四故也'
    check 暂隔错弦 "$work/试本" 1 '左推1、右推1、暂隔3，邻音合0' '邻音3/4，补弦6/8，对内七23/25'
    change '夾鍾在於「四一」二音之間，比四微清，比一微濁' '夾鍾在於「四一」二音之間，比一微清，比四微濁'
    check 清浊对调 "$work/试本" 1 '夾鍾在「四一」间，左推3、右推3、暂隔3，邻音合0' '对内七23/25'
    change '夷則在於「尺工」二音之間' '夷則在於「尺凡」二音之間'
    check 右邻过远 "$work/试本" 1 '左推8、右推10、暂隔8，邻音合0' '补弦6/8'
    change '大清第十四弦大呂清聲，與午琴第一弦' '大清第十四弦夷則清聲，與午琴第一弦'
    check 内七牵动引文与补弦 "$work/试本" 1 '外八所引通考对内七23/24' '瑟第14弦内七律位20，外八律位13' '邻音4/4，补弦7/8，对内七24/25'
    change '律子雲者，散聲所生者也。先吹合字，上第一弦' '律子雲者，散聲所生者也。先吹四字，上第一弦'
    check 反查琴谱 "$work/试本" 1 '取定瑟笙字反查定琴五句4/5' '对内七25/25'
    change '次吹勾字，定第七弦及第十九弦，為蕤賓' '次吹勾字，定第十九弦及第七弦，為蕤賓'
    check 两音区换位 "$work/试本" 1 '明列15/17，邻音4/4，补弦8/8，对内七23/25'
    change '次吹尺字，定第八弦及第二十弦' '次吹尺字，定第七弦及第二十弦'
    check 重占明弦 "$work/试本" 2 '笙定瑟重复占第7弦'
    change '次吹四字，定第三弦及第十五弦' '次吹四字，定第二弦及第十五弦'
    check 补弦碰明弦 "$work/试本" 2 '笙定瑟重复占第2弦'
    change '次吹勾字，定第七弦及第十九弦' '次吹上字，定第七弦及第十九弦'
    check 谱字重出 "$work/试本" 2 '定瑟谱字重出'
)
check_tingse() (
    mode=--听瑟
    check 听瑟底稿 "$original" 0 \
        '外八五弦十徽对内五相生5/5' '安柱前逐弦对留样25/25，微低6、相同17、微高2' \
        '中弦先上参琴3，与第十三弦合1；后十三弦同参同声13/13' \
        '子琴散声加徽距对实音7/7，末弦展至律位11' '午琴散声加徽距对实音7/7，末弦展至律位12' \
        '瑟第13弦黃清，律位12' '瑟第25弦小黃清，律位24' \
        '柱后纸条实数51字，题51字，签与音区25/25，以琴定弦25/25，二琴同举2弦' \
        '末十三弦实列13个不同律位' '顺隔8、逆隔6，接序24/24，隔数与律差24/24，指法24/24' \
        '相生经25弦，第12步到中弦，末到第25弦'
    change '第一弦第二弦散聲比琴第一弦散聲微低；第三弦第四弦散聲與琴第一弦散聲同' '第一弦第二弦散聲與琴第一弦散聲同；第三弦第四弦散聲比琴第一弦散聲微低'
    check 调换两组总数相同 "$work/试本" 1 '瑟第1弦原参琴1低，实参琴1同' '安柱前逐弦对留样21/25，微低6、相同17、微高2'
    change '先上中弦，空彈散聲，令與琴第三弦散聲相同' '先上中弦，空彈散聲，令與琴第二弦散聲相同'
    check 中弦另引 "$work/试本" 1 '中弦先上参琴2，与第十三弦合0；后十三弦同参同声0/13' '安柱前逐弦对留样25/25'
    change '自第十三弦起至第二十五弦散聲皆與琴第三弦' '自第十三弦起至第二十五弦散聲皆與琴第二弦'
    check 仅换琴弦 "$work/试本" 1 '安柱前逐弦对留样12/25，微低6、相同17、微高2' '后十三弦同参同声0/13'
    change '後項白文五十一字，寫紙條' '後項白文五十二字，寫紙條'
    check 纸条另题 "$work/试本" 1 '柱后纸条实数51字，题52字，签与音区25/25'
    change '蕤清第十九弦蕤賓清聲，與子午二琴第四弦' '蕤清第十九弦蕤賓清聲，與子琴第四弦'
    check 两琴漏引其一 "$work/试本" 1 '瑟第19弦蕤清，律位18' '以琴定弦24/25，二琴同举1弦'
    change '小黃清第二十五弦小黃鍾清聲' '小黃清第二十五弦黃鍾清聲'
    check 末弦缺小 "$work/试本" 1 '瑟第25弦小黃清，律位12' '末十三弦实列12个不同律位' '隔数与律差23/24'
    change '小黃鍾清聲，與午琴第七弦七徽實音同' '小黃鍾清聲，與午琴第七弦散聲同'
    check 换去七徽 "$work/试本" 1 '瑟第25弦小黃清，律位24，午琴第七弦散聲，签合1、琴合0' '末十三弦实列13个不同律位'
    change '七弦黃鍾為中吹一字按十一徽定之，實音為姑洗，散聲即黃鍾' '七弦黃鍾為中吹一字按十一徽定之，實音為姑洗，散聲即大呂'
    check 午琴散声牵末弦 "$work/试本" 1 '午琴散声加徽距对实音6/7，末弦展至律位13' '以琴定弦24/25'
    change '仲中隔八下生黃清【勾仲擘黃）。】' '仲中隔六下生黃清【勾仲擘黃）。】'
    check 中弦前一步隔数 "$work/试本" 1 '第12步仲中至黃清，接序1、隔数0、指法1' '隔数与律差23/24，指法24/24'
    change '林清隔六上生太清【擘林抹太）。】' '林清隔六上生太清【擘林抹大）。】'
    check 换一指 "$work/试本" 1 '原指擘林抹大，应指擘林抹太' '隔数与律差24/24，指法23/24'
    change '仲中隔八下生黃清【勾仲擘黃）。】' '仲中隔八下生黃中【勾仲擘黃）。】'
    check 同名跨区折返 "$work/试本" 1 '接序22/24' '相生经24弦，未到中弦'
    change '下生順行，隔八相和。用右手中指鉤' '下生順行，隔七相和。用右手中指鉤'
    check 总诀牵全段 "$work/试本" 1 '顺隔7、逆隔6，接序24/24，隔数与律差12/24，指法24/24'
    change '自第十三弦起至第二十五弦散聲皆與琴第三弦' '自第十四弦起至第二十五弦散聲皆與琴第三弦'
    check 柱前漏弦 "$work/试本" 2 '瑟弦分组有重、漏或错序'
    change '自第十三弦起至第二十五弦散聲皆與琴第三弦' '自第十三弦起至第二十六弦散聲皆與琴第三弦'
    check 参照越界 "$work/试本" 2 '弦号超出本器'
    change '仲中隔八下生黃清【勾仲擘黃）。】' '仲中隔八下生黃低【勾仲擘黃）。】'
    check 未见弦签 "$work/试本" 2 '相生所指「黃低」未见于弦签'
)
check_wujie() (
    mode=--五节
    check 五节底稿 "$original" 0 '第1徽：折纸1/8，归法1/8' '第13徽：折纸7/8，归法7/8' '折纸对归法13/13，折界由岳山起递增13/13，对徽弦长互补13/13' '折纸两徽对内六2/2、对外八2/2' '第1节 10降9徽，理想按音频比9/8' '第2节 9降8徽，理想按音频比10/9' '第3节 8降7徽，理想按音频比6/5' '第4节 7降6徽，理想按音频比5/4' '第5节 6降5徽，理想按音频比6/5' '逐段接序5/5' '逐节连乘9/4，首末直比9/4，合1'
    change '琴之徽十有三，惟第十徽' '琴之徽十三，惟第十徽'
    check 十三两种写法 "$work/试本" 0 '题13徽，中声10与9徽' '逐段接序5/5'
    change '自九降八為第二節，自八降七為第三節' '自八降七為第二節，自九降八為第三節'
    check 错序仍同积 "$work/试本" 1 '逐段接序2/5' '第2节 8降7徽，理想按音频比6/5，接序合0' '逐节连乘9/4，首末直比9/4，合1'
    change '琴從第十徽降至第五徽謂之五節' '琴從第十徽降至第四徽謂之五節'
    check 只改远端 "$work/试本" 1 '计数合0，逐段接序5/5' '逐节连乘9/4，首末直比3/1，合0'
    change '中聲以降，五降之後，不容彈矣' '中聲以降，四降之後，不容彈矣'
    check 引句降数另核 "$work/试本" 1 '引5节4降；计数合0，逐段接序5/5'
    change '自十降九為第一節' '自十四降九為第一節'
    check 徽号超界 "$work/试本" 2 '徽号须在一至十三'
    change '九徽居其三分之二，林鍾之正位也' '九徽居其四分之三，林鍾之正位也'
    check 两卷各自对折纸 "$work/试本" 1 '折纸两徽对内六1/2、对外八2/2' '逐段接序5/5'
    book=$original
    original="$here/../影本旁证/七十页琴徽折算.txt"
    chart_sample="$work/试本"
    change '八歸得一徽七因之卽十三徽也' '八歸得一徽六因之卽十三徽也'
    check 算法七因改六因 "$book" 1 '第13徽：折纸7/8，归法3/4' '折纸对归法12/13' '逐段接序5/5'
    change '首末兩徽乃四徽折半也' '首末兩徽乃三徽折半也'
    check 仅改两端折半所据 "$book" 1 '第1徽：折纸1/10，归法1/8' '第13徽：折纸9/10，归法7/8' '折纸对归法11/13，折界由岳山起递增13/13，对徽弦长互补13/13'
    change '六折以定二徽五徽七徽九徽十二徽' '六折以定二徽五徽六徽九徽十二徽'
    check 重得同徽不同长 "$book" 2 '6徽重定有异：2/5与1/2'
    change '四歸得四徽一倍卽七徽二倍卽十徽也' '四歸得四徽一倍卽七徽也'
    check 归法漏记一界 "$book" 2 '归法定徽个数与等分数不合'
)
check_huyi() (
    mode=--互易
    check 互易底稿 "$original" 0 '长路对图律84/84' '五音正位5/5；十一徽4、九徽7、八徽9律位' '9徽一路108向，例外22向指八九徽間，归类108，按处与角色合108' '10徽一路108向，例外22向指十一徽，归类108，按处与角色合108' '归类216/216，按处与角色216/216，其中例外44向'
    change '餘音皆會於九徽，獨宮音不然，而乃應於八九徽間；餘音皆會於十徽，獨角音不然，而乃應於十一徽' '餘音皆會於十徽，獨角音不然，而乃應於十一徽；餘音皆會於九徽，獨宮音不然，而乃應於八九徽間'
    check 两诀换序仍依徽名 "$work/试本" 0 '归类216/216，按处与角色216/216，其中例外44向'
    change '餘音皆會於九徽，獨宮音不然' '餘音皆會於九徽，獨商音不然'
    check 单改例外音 "$work/试本" 1 '归类173/216' '10徽一路108向，例外22向指十一徽，归类108，按处与角色合108'
    change '八九徽間實音相應，則知散者其弦為宮，按者其弦為角' '八九徽間實音相應，則知散者其弦為角，按者其弦為宮'
    check 徽间按散倒置 "$work/试本" 1 '归类216/216，按处与角色194/216，其中例外44向'
    change '獨宮音不然，而乃應於八九徽間' '獨宮音不然，而乃應於十一徽'
    check 只移例外按处 "$work/试本" 1 '9徽一路108向，例外22向指十一徽，归类108，按处与角色合86' '归类216/216，按处与角色194/216'
    change '羽在八徽，此五音之正位也' '徵在八徽，此五音之正位也'
    check 徽间上界改动 "$work/试本" 1 '五音正位4/5；十一徽4、九徽7、八徽7律位' '归类216/216，按处与角色194/216'
    change '九徽居其三分之二，林鍾之正位也' '九徽居其六分之四，林鍾之正位也'
    check 徽长等值异形 "$work/试本" 0 '9徽弦长4/6' '依徽号与内六弦长相合2/2' '按处与角色216/216'
    change '九徽居其三分之二，林鍾之正位也' '九徽居其三分之三，林鍾之正位也'
    check 徽长取满弦 "$work/试本" 2 '徽长须在零与全弦之间'
    change '餘音皆會於十徽，獨角音不然' '餘音皆會於九徽，獨角音不然'
    check 两路重读同徽 "$work/试本" 2 '两路常应徽重出'
    change '琴體三分之二、四分之三' '琴體四分之三、三分之二'
    check 外八两分互换 "$work/试本" 1 '外八9徽3/4、10徽2/3；依徽号与内六弦长相合0/2' '按处与角色216/216'
    change '隻用九徽十徽一節，其音亦無不備。蓋此兩徽實乃琴體三分之二、四分之三' '隻用十徽九徽一節，其音亦無不備。蓋此兩徽實乃琴體四分之三、三分之二'
    check 外八徽与分同换序 "$work/试本" 0 '外八10徽3/4、9徽2/3；依徽号与内六弦长相合2/2'
    chart_sample="$work/试琴图"
    perl -pe 's/林鍾徵 南呂羽 黃鍾宮/林鍾角 南呂羽 黃鍾宮/' "$here/../影本旁证/哈佛本第五册/十二均琴图弦签.txt" > "$chart_sample"
    check 互易单改图签 "$original" 1 '长路对图律84/84；图上五音对图律83/84' '归类216/216，按处与角色216/216'
)
check_xunying() (
    mode=--寻应
    check 寻应底稿 "$original" 0 '首10次9，母10子9，寻序合1；大弦中指、小弦大指，歌诀合1；大小隔数与撮法2/2' '黃鍾均散5 姑洗 取9徽： 按2（中指） 按7（大指）' '首徽67、转次徽17，共84/84；两徽皆有50，转寻而为角17/17' '正调按散原例4/4；三应例入所取候选3/3' '外八母10子9、口诀先10后9，对内六2/2' '逐弦实取对外八分徽84/84'
    change '隻按十徽音。十徽尋不見，方去九徽尋。' '隻按十徽音。九徽尋不見，方去十徽尋。'
    check 两徽掉序 "$work/试本" 1 '首9次10，母10子9，寻序合0' '共84/84；两徽皆有50，转寻而为角0/17' '三应例入所取候选2/3'
    change '按聲在小弦，則用左手大指按之' '按聲在小弦，則用左手中指按之'
    check 小弦换指 "$work/试本" 1 '歌诀合0' '姑洗 取9徽： 按2（中指） 按7（中指）' '首徽67、转次徽17，共84/84'
    change '隔二弦者名大間勾' '隔一弦者名大間勾'
    check 大勾缩距 "$work/试本" 1 '大小隔数与撮法1/2' '首徽48、转次徽26，共74/84'
    change '須於九徽按二，方與散五' '須於九徽按七，方與散五'
    check 第二个候选也入选 "$work/试本" 0 '正调9徽按7配散5，书称角，律位核合1' '三应例入所取候选3/3'
    change '惟按三弦不與散五' '惟按二弦不與散四'
    check 不应例实应 "$work/试本" 1 '正调10徽按2配散4，书称不应，律位核合0' '正调按散原例3/4；三应例入所取候选3/3'
    change '十徽按一而與散三相應，是為宮也' '十徽按一而與散三相應，是為羽也'
    check 指法合而音名有差 "$work/试本" 1 '正调按散原例3/4；三应例入所取候选3/3'
    change '須於九徽按二，方與散五' '須於九徽按八，方與散五'
    check 寻应弦号越界 "$work/试本" 2 '两弦相应超出七弦'
    change '隔二弦者名大間勾' '隔六弦者名大間勾'
    check 间隔越出七弦 "$work/试本" 2 '间隔逾七弦可取范围'
    change '惟角音按九徽，其餘皆按十徽。秘傳口訣' '惟羽音按九徽，其餘皆按十徽。秘傳口訣'
    check 单改外八分徽 "$work/试本" 1 '外八所指羽走9徽、其余走10徽' '首徽67、转次徽17，共84/84' '转寻而为角17/17' '逐弦实取对外八分徽50/84'
    change '皆按十徽音。十徽尋不見，方去九徽尋。' '皆按十徽音。十徽尋不見，方去十徽尋。'
    check 单改外八口诀 "$work/试本" 1 '外八母10子9、口诀先10后10，对内六1/2' '逐弦实取对外八分徽84/84'

)
check_caoman() (
    mode=--操缦
    check 操缦底稿 "$original" 1 '旧谱首句5字、余两句8字，序说5与8；从头再作2章，合2章为一篇' '对复引和内六合4/4' '序引旧谱金声引文段首多「定」' '序引别传金声引文段首多「風」' '内七玉振引文段首多「滄」' '六谱题与序论6/6，十二段足题0/12；外八序引0/3，内六同词4/4，内七同词0/2' '影题对底稿6/6，影录足影题12/12；两本全词同0/12，影仅多圈首11/12' '不可長欲不可從志不可滿樂不可極'
    change '金聲。當達理定，達理定' '金聲。定當達理定，達理定'
    check 只依序引补首字 "$work/试本" 1 '十二段足题1/12；外八序引1/3，内六同词3/4'
    change '金聲。浪之水清兮，之水清兮，可以濯我纓兮。後段名曰玉振。浪之水濁兮' '金聲。滄浪之水清兮，之水清兮，可以濯我纓兮。後段名曰玉振。滄浪之水濁兮'
    check 只依内七试读第四谱 "$work/试本" 1 '十二段足题2/12；外八序引0/3，内六同词4/4，内七同词2/2'
    change '金聲浪之水清之水清可以濯我纓後段' '金聲浪之水清之水清可以濯我衣後段'
    check 内六同长异字 "$work/试本" 1 '十二段足题0/12；外八序引0/3，内六同词3/4'
    change '前段第一聲擊金鍾' '前段第二聲擊金鍾'
    check 只移钟点 "$work/试本" 1 '钟第2声、磬第1声；篇总节2、章细节8，对复引和内六合3/4'
    change '從頭再作，是為二章。合二章為一篇' '從頭再作，是為三章。合二章為一篇'
    check 再作章数独核 "$work/试本" 1 '从头再作3章，合2章为一篇' '对复引和内六合3/4'
    change '首句五字，象五聲也' '首句四字，象五聲也'
    check 首句实数独核 "$work/试本" 1 '数合0' '旧谱首句5字、余两句8字，序说4与8'
    change '金聲。當達理定，達理定' '金聲。當達理定，，達理定'
    check 操缦空句 "$work/试本" 2 '操缦谱有空句'
    change '金聲。當達理定，達理定' '金聲。？當達理定，達理定'
    check 操缦不识符 "$work/试本" 2 '操缦谱待识「？」'
    # 试本把外八改读为影录，并使内六的四处引文同步；检查全合出口。
    perl -Mutf8 -CSD -pe '
        if (/△(?:又)?(?:十三|十六)字操縵前段名曰金聲。/) {
            @gold = qw(定 風 滄 滄 月 非); @jade = qw(定 高 滄 滄 風 敖);
            s/前段名曰金聲。/前段名曰金聲。$gold[$i]/;
            s/後段名曰玉振。/後段名曰玉振。$jade[$i]/ or die "missing second half";
            s/誌不可滿/志不可滿/ if $i == 5;
            ++$i;
        } elsif (/舊譜前後二段文同/) {
            s/名曰(金聲|玉振)當/名曰${1}定當/g == 2 or die "old score";
        } elsif (/前段名曰金聲浪之水清之水清/) {
            s/名曰(金聲|玉振)浪/名曰${1}滄浪/g == 2 or die "new score";
        }
        END {die "expected six scores" unless $i == 6}
    ' "$original" > "$work/合成试本"
    check 依影同步全合对照 "$work/合成试本" 0 '数合1' '对复引和内六合4/4' '六谱题与序论6/6，十二段足题12/12；外八序引3/3，内六同词4/4，内七同词2/2' '影录足影题12/12；两本全词同12/12，影仅多圈首0/12'
    chart_sample="$work/试影谱"
    sample="$here/../影本旁证/哈佛本第九册/037操缦六谱.txt"
    perl -pe 's/高山流水聲流水聲高山流水聲/山流水聲流水聲高山流水聲/' "$sample" > "$chart_sample"
    check 只掉影录圈首 "$original" 1 '影录足影题11/12；两本全词同1/12，影仅多圈首10/12'
    cp "$sample" "$chart_sample"
    echo '重出' >> "$chart_sample"
    check 多一行影谱 "$original" 2 '操缦影谱有余行'
)
check_jiangou() (
    mode=--间勾
    check 散弦原本 "$original" 0 '首步7律位，同距、相接及末步还首12/12' '五音生与不生对律距5/5，重述逐对5/5，操缦生句4/4' '撮数、间隔与后文复引合2/2' '黃鍾均不相生：大0对、小1对；由例外辨宫黃鍾、角姑洗，合' '大间勾逐对48/48（不相生10对），小间勾逐对60/60（不相生12对）；由例外辨回宫角12/12'
    change '大間勾中有不合者，則小弦為宮，大弦為角' '大間勾中有不合者，則小弦為角，大弦為宮'
    check 大勾宫角倒置 "$work/试本" 1 '太蔟均撮4第1与第4弦' '大间勾逐对38/48（不相生10对），小间勾逐对60/60（不相生12对）；由例外辨回宫角2/12'
    change '小間勾中有不合者，則大弦為宮，小弦為角' '小間勾中有不合者，則大弦為角，小弦為宮'
    check 小勾宫角倒置 "$work/试本" 1 '黃鍾均不相生：大0对、小1对；由例外辨宫姑洗、角黃鍾，有差' '小间勾逐对48/60（不相生12对）；由例外辨回宫角0/12'
    change '隔一弦者名小間勾；隔二弦者名大間勾' '隔二弦者名小間勾；隔二弦者名大間勾'
    check 另载隔数独核 "$work/试本" 1 '撮数、间隔与后文复引合1/2' '大间勾逐对48/48' '辨回宫角12/12'
    change '宮生徵，徵生商，商生羽，羽生角是也；' '宮生徵，徵生角，商生羽，羽生角是也；'
    check 操缦五声另载独差 "$work/试本" 1 '重述逐对5/5，操缦生句3/4' '辨回宫角12/12'
    change '夫宮與徵合，徵與商合' '夫宮與徵合，徵與角合'
    check 第二遍相生独差 "$work/试本" 1 '五音生与不生对律距5/5，重述逐对4/5，操缦生句4/4'
    change '仲呂生黃鍾，陽律配陰呂' '仲呂生大呂，陽律配陰呂'
    check 生律末句未还首 "$work/试本" 1 '首步7律位，同距、相接及末步还首11/12' '辨回宫角12/12'
    change '下生者撮四，中間隔兩弦' '下生者撮八，中間隔兩弦'
    check 撮数逾七 "$work/试本" 2 '撮数须在二至七'
    change '此調緊五即古仲呂調' '此調緊四即古仲呂調'
    check 改琴谱后重辨 "$work/试本" 1 '五音生与不生对律距5/5' '仲呂均撮' '例外与诀不符'
)
check_wusheng() (
    mode=--五声倍半
    source_book=$original
    voices="$here/../影本旁证/史记与通考五声.txt"
    check 倍半原本 "$source_book" 0 '卷六大小2/2；加倍54至108（一百八）合1，折半108（一百八）至54合1' '史载5/5，通考所引及成数5/5，卷四旧表5/5；徵羽取倍、其余同数5/5' '各加1倍对史载2/2。管数降序对平调5/5' '第4弦蕤賓（非本均宫），对瑟中声两句2/2'
    change '蓋一百八即五十四加倍之數' '蓋一百八十即五十四加倍之數'
    check 百八与百八十分判 "$work/试本" 1 '加倍54至180（一百八十）合0，折半108（一百八）至54合1' '卷四旧表5/5'
    change '管子之書謂宮數八十有一' '管子之書謂宮數八有十一'
    check 有字越过十位 "$work/试本" 2 '音数有字位置缺读'
    change '太史公之書謂八十一數為宮' '太史公之書謂八十二數為宮'
    check 首数变后全余递传 "$work/试本" 1 '徵：史推54余2/3' '商：史推72余8/9' '通考所引及成数5/5'
    change '姑洗之數六十四【或云六寸十分四】' '姑洗之數六十三【或云六寸十分四】'
    check 卷四角数改一 "$work/试本" 1 '史载5/5，通考所引及成数5/5，卷四旧表4/5'
    change '徵羽之數各加一倍即此理也' '徵羽之數各加二倍即此理也'
    check 外八倍数另核 "$work/试本" 1 '对通考3/3；各加2倍对史载0/2' '卷四旧表5/5'
    change '蕤中第七弦蕤賓中聲，與子午二琴第四弦散聲同' '蕤中第七弦仲呂中聲，與子午二琴第四弦散聲同'
    check 瑟中声独改 "$work/试本" 1 '中间第4弦蕤賓（非本均宫），对瑟中声两句1/2'
    original=$voices
    change '三分去一，五十四以為徵' '三分益一，五十四以為徵'
    chart_sample="$work/试本"
    check 改史记首生方向 "$source_book" 1 '徵：史推108余0/3、史载54' '史载1/5，通考所引及成数5/5，卷四旧表1/5'
    change '通前百有八，是为徵数' '通前百有九，是为徵数'
    check 管引与徵数括注各读 "$source_book" 1 '史载5/5，通考所引及成数4/5，卷四旧表5/5'
    change '三分七十二而益一分二十四，合为九十六' '三分七十二而益一分二十四，合为九十五'
    check 羽数括注独差 "$source_book" 1 '羽：史推48余0/27、史载48，管推96余0/27、通考载95' '通考所引及成数4/5'
)
check_jiangkui() (
    mode=--姜夔
    book_path=$original
    sources="$here/../影本旁证/五调引句与定徽.txt"
    check 五调四载 "$book_path" 1 '五折、六折的折界对归除与倍数9/9' '清商調徽数：底稿十一、影录十一、宋史十二、通考十二' '底稿对朱书影录5/5，宋史对通考5/5；底稿对通考均列5/5，调名5/5，弦号5/5，徽数4/5' '引句所题均合0/12，另有0均未推；重查全表可落5/5方' '朱书太蔟均清商十一徽，发声弦长4/5，频比5/4；按二应四需升5律位，244140625对536870912，偏低' '通考夾鍾均清商十二徽，发声弦长5/6，频比6/5；按二应四需升5律位，2176782336对7812500000，偏低'
    change '太蔟夾鍾並用清商調，故於二弦十一徽應四弦散聲' '太蔟夾鍾並用清商調，故於二弦十二徽應四弦散聲'
    check 仅改底稿清商 "$work/试本" 1 '底稿对朱书影录4/5，宋史对通考5/5' '徽数5/5' '引句所题均合0/10，另有2均未推' '朱书太蔟均清商十二徽，发声弦长5/6'
    change '黃鍾大呂並用縵角調，故於大弦十一徽應三弦散聲' '黃鍾大呂並用縵角調，故於三弦十一徽應五弦散聲'
    check 更换底稿弦对 "$work/试本" 1 '弦号4/5，徽数4/5' '引句所题均合2/12' '按三应五，原题黃鍾大呂，朱表可落黃鍾大呂'
    change '而琴家舊謂緊羽為蕤賓調' '而琴家舊謂緊羽為南呂調'
    check 旧称错均 "$work/试本" 1 '旧称对朱表1/2'
    original=$sources
    change '二弦十二晖应四弦散声' '二弦十一晖应四弦散声'
    chart_sample="$work/试本"
    check 通考独改 "$book_path" 1 '宋史对通考4/5' '徽数5/5' '通考太蔟均清商十一徽，发声弦长4/5'
    cp "$chart_sample" "$work/通考试读"
    original="$work/通考试读"
    change '二絃十二暉應四絃散聲' '二絃十一暉應四絃散聲'
    check 四份同读的试样 "$book_path" 0 '底稿对朱书影录5/5，宋史对通考5/5' '徽数5/5' '引句所题均合0/12'
    cp "$chart_sample" "$work/同读"
    original="$work/同读"
    change '三倍卽十一徽也' '二倍卽十一徽也'
    check 定徽算句少一倍 "$book_path" 1 '折界对归除与倍数8/9' '徽数5/5'
    original=$sources
    change '南吕、无射、应锺并用' '南吕、无射、无射并用'
    check 通考重列一均 "$book_path" 2 '無射均重出'
)
check_qinzhi() (
    mode=--琴指
    check 琴指底稿 "$original" 0 '縵角調2均，按一六弦十一徽，应三弦散声' '按散与徽位合12/12' '逐调另列四音20/20，所指宫弦与第三弦黄钟5/5，俗名对指法5/5'
    change '按十一徽彈第一弦第六弦，與第三弦散聲相應是也' '按十一徽彈第一弦，與第三弦散聲相應是也'
    check 缦角漏按同律六弦 "$work/试本" 1 '林鍾按一应三；由散律求宫弦一六、角弦三' '按散与徽位合10/12' '逐调另列四音20/20'
    change '按十一徽彈第五弦，與第二弦第七弦散聲相應是也' '按十一徽彈第五弦，與第二弦第六弦散聲相應是也'
    check 紧羽应错空弦 "$work/试本" 1 '姑洗按五应二六；由散律求宫弦五、角弦二七' '按散与徽位合9/12'
    change '俗呼清商調。按十一徽' '俗呼清商調。按十徽'
    check 清商误按十徽 "$work/试本" 1 '南呂第二弦按十徽得太蔟，本均角为大呂' '按散与徽位合9/12'
    change '按十一徽彈第四弦，與第一弦第六弦' '按十一徽彈第四弦，與第一弦第一弦'
    check 缦宫应弦重登 "$work/试本" 2 '指诀同一弦重出'
    change '俗名縵角調者，古之黃鍾角也，此調以夷則為宮' '俗名縵角調者，古之黃鍾角也，此調以林鍾為宮'
    check 黄钟角误列宫律 "$work/试本" 1 '縵角調宮原列林鍾，推得夷則' '逐调另列四音19/20，所指宫弦与第三弦黄钟5/5，俗名对指法5/5'
    change '故其宮音在第四弦之散聲。俗名緊羽調者' '故其宮音在第五弦之散聲。俗名緊羽調者'
    check 缦宫改宫弦 "$work/试本" 1 '縵宮調第五弦实为仲呂，所列宫为夾鍾' '所指宫弦与第三弦黄钟4/5'
    change '俗呼縵角調。按十一徽' '俗呼清商調。按十一徽'
    check 指法题名与五调分验 "$work/试本" 1 '按散与徽位合12/12' '黄钟角称縵角調，指法题作清商調' '俗名对指法4/5'
    change '古之黃鍾羽也，此調以夾鍾為宮，仲呂為商' '古之黃鍾羽也，此調以夾鍾為宮，仲呂為宮'
    check 一调误列两宫 "$work/试本" 2 '一调五音有重'
)
check_shierjun() (
    mode=--十二均
    chart="$here/../影本旁证/哈佛本第五册/十二均琴图弦签.txt"
    check 十二均原本 "$original" 0 '逐句紧7步、缦4步' '两路十一均逐弦合77/77；长路对图律84/84；图上五音对图律84/84' '所指弦合宫律12/12，合取主弦位12/12'
    change '此調緊五即古仲呂調' '此調緊四即古仲呂調'
    check 长路换弦 "$work/试本" 1 '仲呂第4弦，图签太蔟、长路夾鍾' '图上五音对图律84/84'
    change '仲呂調緊二、七，即無射調' '仲呂調緊二，即無射調'
    check 短路漏调一弦 "$work/试本" 1 '無射第7弦，长路無射、短路南呂' '两路十一均逐弦合76/77；长路对图律84/84；图上五音对图律84/84'
    change '每弦九徽實音與蕤賓調十徽' '每弦十徽實音與蕤賓調九徽'
    check 两琴对徽倒置 "$work/试本" 1 '姑洗第1弦' '两路十一均逐弦合63/77；长路对图律84/84'
    change '此調緊五即古仲呂調' '此調緊五五即古仲呂調'
    check 一步重调同弦 "$work/试本" 2 '调弦号重出或越界「五五」'
    change '林鍾夷則二均，其宮在第六弦之散聲' '林鍾夷則二均，其宮在第一弦之散聲'
    check 同音换到禁用主弦 "$work/试本" 1 '林鍾第一弦同宫律' '所指弦合宫律12/12，合取主弦位10/12'
    change '姑洗仲呂蕤賓三均，其宮在第五弦' '姑洗仲呂蕤賓二均，其宮在第五弦'
    check 均主漏计 "$work/试本" 2 '均主组内题数与律名数不合'
    book=$original
    original=$chart
    change '大呂徵 夾鍾羽 蕤賓宮' '大呂徵 夾鍾徵 蕤賓宮'
    chart_sample="$work/试本"
    check 琴图只改音名 "$book" 1 '蕤賓第4弦，图音徵应大呂、图律夾鍾' '长路对图律84/84；图上五音对图律83/84'
    change '大呂徵 夾鍾羽 蕤賓宮' '大呂徵 大呂羽 蕤賓宮'
    check 琴图只改律名 "$book" 1 '蕤賓第4弦，图签大呂、长路夾鍾' '长路对图律83/84；图上五音对图律83/84'
)
check_qinzheng() (
    mode=--正调七弦
    check 内六外八逐字分判 "$original" 1 '高琴散声移1律位；第二张琴图律名合7/7、音名合7/7' '据第三弦散声定宫　低黃鍾、高大呂，合调名2/2' '谱字异文　内六「工寧」，外八「工字」' '五句笙谱首字同5/5，题字全同4/5；对第五页原刊内六4/5、外八5/5' '三弦散黃鍾，按十一徽得姑洗，题角应姑洗' '三弦按十一徽得姑洗，五弦散姑洗，角位句记十一徽，三项合3/3' '按徽实律合7/7，少字位置合7/7；实俗题同7/7，俗说复引同7/7，俗题对散律0/7' '七散声与第一张琴图律名、音名同合7/7'
    change '次吹工寧，上第五弦' '次吹工字，上第五弦'
    check 校字后琴谱 "$work/试本" 0 '题字全同5/5；对第五页原刊内六5/5、外八5/5' '按徽实律合7/7'
    cp "$work/试本" "$work/齐字本"
    change '次吹工字，上第五弦' '次吹工寧，上第五弦'
    check 两处同误由影查出 "$work/试本" 1 '题字全同5/5；对第五页原刊内六4/5、外八4/5' '按徽实律合7/7'
    original="$work/齐字本"
    change '三弦十一徽實音為角' '三弦十徽實音為角'
    check 定弦徽误作取角徽 "$work/试本" 1 '三弦散黃鍾，按十徽得仲呂，题角应姑洗' '按徽实律合6/7' '七散声与第一张琴图律名、音名同合7/7'
    change '其第六弦、第七弦散聲，與第一弦、第二弦散聲相應' '其第六弦、第七弦散聲，與第二弦、第二弦散聲相應'
    check 六弦所应错位 "$work/试本" 1 '六弦散南呂，按十徽得太蔟，题少宮应黃鍾' '七散声与第一张琴图律名、音名同合6/7'
    change '六弦十徽實音為少宮' '六弦十徽實音為宮'
    check 同律删少字 "$work/试本" 1 '按徽实律合7/7，少字位置合6/7；实俗题同6/7'
    change '世俗琴家謂琴第一弦為宮' '世俗琴家謂琴第一弦為商'
    check 俗说重引异一音 "$work/试本" 1 '实俗题同7/7，俗说复引同6/7'
    change '正調。按十一徽彈第三弦，與第五弦散聲相應' '正調。按十一徽彈第三弦，與第四弦散聲相應'
    check 换应弦 "$work/试本" 1 '三弦按十一徽得姑洗，四弦散太蔟，角位句记十一徽，三项合1/3'
    change '取琴二張，一張按十徽，一張按十一徽' '取琴二張，一張按十徽，一張按十徽'
    check 两琴同徽没有移均 "$work/试本" 1 '高琴散声移0律位；第二张琴图律名合0/7、音名合0/7' '低黃鍾、高黃鍾，合调名1/2'
    change '黃鍾大呂二均，其宮在第三弦之散聲' '黃鍾大呂二均，其宮在第四弦之散聲'
    check 宫弦引文错一弦 "$work/试本" 1 '据第四弦散声定宫　低太蔟、高夾鍾，合调名0/2'
    change '角在十一徽，徵在九徽' '角在十徽，徵在九徽'
    check 角位口诀错一徽 "$work/试本" 1 '五弦散姑洗，角位句记十徽，三项合2/3'
    change '琴弦散聲為律之正音，按第十徽為律之母' '琴弦散聲為律之正音，按第九徽為律之母'
    check 外八母徽倒置 "$work/试本" 1 '母内十徽、外九徽，子内九徽、外九徽，两条合1/2' '按徽实律合7/7'
    change '三弦十一徽實音為角' '三弦十三徽實音為角'
    check 本口未识徽号 "$work/试本" 2 '本段徽位缺读「十三」'
    change '黃鍾之均：黃鍾為宮，太蔟為商，姑洗為角' '黃鍾之均：黃鍾為宮，太蔟為商，仲呂為角'
    check 五音所据外表改角 "$work/试本" 1 '三弦散黃鍾，按十一徽得姑洗，题角应仲呂' '七散声与第一张琴图律名、音名同合6/7'
)

check_jiuguanji() (
    mode=--旧管积
    check 两管原刊 "$original" 0 '内四纵黍　9寸×9分得81分，载81分，合1' '内四横黍　10寸×10分得100分，载100分，合1' '纵81分当横100分，分数合2/2；纵黍寸率、寸数对外一古法2/2' '卷二总法100/162、逆162/100；卷三径求幂100/162、幂求径162/100；三项率比合3/3' '本尺积方405000/1，去尾636、取近636，书积636；去尾合1、取近合1' '本尺积方895745041/1250，去尾846、取近847，书积846；去尾合1、取近合0' '淮南太史公称9寸，例9寸×9分得81分，载81分，合1' '李照称9寸，例9寸×10分得90分，载90分，合1' '及内五长、径合4/4'
    change '蓋縱黍之八十一分適當橫黍之一百分耳' '蓋縱黍之八十一分適當橫黍之九十分耳'
    check 横黍复引错借李照九十 "$work/试本" 1 '内四横黍　10寸×10分得100分，载100分，合1' '纵81分当横90分，分数合1/2' '及内五长、径合4/4'
    change '依古法以九分為寸，九寸乃八十一分也。照等' '依古法以八分為寸，九寸乃七十二分也。照等'
    check 古法自合与纵黍分歧 "$work/试本" 1 '例9寸×8分得72分，载72分，合1' '纵黍寸率、寸数对外一古法1/2'
    change '積八百四十六分，比古黃鍾' '積八百四十七分，比古黃鍾'
    check 冷管刊近数 "$work/试本" 1 '去尾846、取近847，书积847；去尾合0、取近合1'
    change '空徑三分，積六百三十六分' '空徑二分，積六百三十六分'
    check 李管少一分径 "$work/试本" 1 '去尾282、取近283，书积636' '及内五长、径合3/4'
    change '工部營造尺。黃鍾長九寸，空徑三分四厘六毫' '工部營造尺。黃鍾長九寸○○一毫，空徑三分四厘七毫'
    check 冷管长径各加一毫 "$work/试本" 1 '本尺积方1174625494150385281/1620000000000，去尾851、取近852'
    change '九寸乃八十一分也。照等' '九寸乃八十二分也。照等'
    check 古法载数差一分 "$work/试本" 1 '例9寸×9分得81分，载82分，合0' '及内五长、径合4/4'
    change '依《漢志》以十分為寸，九寸乃九十分也' '依《漢志》以九分為寸，九寸乃八十一分也'
    check 李照辨文自合而异表 "$work/试本" 1 '李照称9寸，例9寸×9分得81分，载81分，合1' '及内五长、径合3/4'
    change '依《漢志》以十分為寸，九寸乃九十分也' '依《漢志》以十分為寸，八寸乃八十分也'
    check 辨文例寸与所称有别 "$work/试本" 1 '李照称9寸，例8寸×10分得80分，载80分，合0'
    change '【筭以十為率，度用太府尺。】' '【筭以九為率，度用太府尺。】'
    check 表头改率 "$work/试本" 1 '及内五长、径合2/4' '本尺积方405000/1'
    change '二項各又自乘，以一百乘之，一百六十二除之' '二項各又自乘，以一乘之，十六除之'
    check 半整数实根 "$work/试本" 1 '卷二总法1/16' '三项率比合0/3' '本尺积方164025/4，去尾202、取近203'
    change '二項各又自乘，以一百乘之，一百六十二除之' '二項各又自乘，以一乘之，四除之'
    check 恰为整数实根 "$work/试本" 1 '本尺积方164025/1，去尾405、取近405'
    change '冪求徑術：置黃鍾倍律麵冪一十九分六十四厘一十八毫五十五絲○三忽，自乘得三百八十五分八十厘○二十四毫六十九絲○一忽，以一百六十二乘之' '冪求徑術：置黃鍾倍律麵冪一十九分六十四厘一十八毫五十五絲○三忽，自乘得三百八十五分八十厘○二十四毫六十九絲○一忽，以一百六十一乘之'
    check 只改卷三逆术乘数 "$work/试本" 1 '幂求径161/100；三项率比合2/3' '去尾846、取近847，书积846；去尾合1、取近合0'
    change '積八百四十六分，比古黃鍾' '積八百四十未知分，比古黃鍾'
    check 书积缺读 "$work/试本" 2 '旧管正数缺读「八百四十未知」'
)

check_chuikou() (
    mode=--吹口
    check 吹口原文 "$original" 0 '正律内径353夏毫，折半商176、余1/2毫；弃余176，舍余177；卷五口176、卷八口176夏毫' '口下界247808，倍径方250000，口上界250632，整毫区间合1' '方向合2/2；吹口计入通长2/2' '倍径独核正径整毫区间合1'
    change '洞門縱橫皆廣一分七厘六毫' '洞門縱橫皆廣一分七厘七毫'
    check 八卷改为就近数 "$work/试本" 1 '卷五口176、卷八口177' '整毫区间合0'
    change '豁口，長廣一分七厘六毫' '豁口，長廣一分七厘五毫'
    check 五卷少一毫 "$work/试本" 1 '卷五口175、卷八口176' '整毫区间合1'
    change '#### △內徑

三分五厘三毫三分四厘三毫' '#### △內徑

三分五厘二毫三分四厘三毫'
    check 改径未改整商 "$work/试本" 1 '内径352夏毫，折半商176、余0/2毫' '倍径独核正径整毫区间合0'
    change '五分一厘四毫===△內徑五分四分八厘五毫' '五分一厘四毫===△內徑四分九厘四分八厘五毫'
    check 倍径独改 "$work/试本" 1 '倍径490毫独核' '整毫区间合0' '正径整毫区间合0'
    change '勿過不及，不及則濁，過則清矣。' '勿過不及，不及則清，過則濁矣。'
    check 两卷清浊相反 "$work/试本" 1 '五卷濁清，八卷清濁，方向合0/2'
    change '故口在正數內，乃自然之理也' '故口在正數外，乃自然之理也'
    check 吹口计在通长之外 "$work/试本" 1 '吹口计入通长1/2'
)

check_diansheng() (
    mode=--点笙
    check 点笙原文 "$original" 0 '与实列首对同2/2' '第1攒实读6对，于蕤賓收' '第2攒实读6对，于黃鍾收' '十二相生接序12/12；六对成攒2/2，尾余0对；新法用2攒，旧法用2攒' '实读下生5次、上生7次，新法长度比2^(0/12)；旧法前十一生对蔡表11/11' '旧法末长524288/59049寸，起长减末长7153/59049寸'
    change '蕤賓生大呂，此二律相協。' '林鍾生大呂，此二律相協。'
    check 跨攒断接 "$work/试本" 1 '第7对「林鍾生大呂」接序有差' '接序11/12'
    change '仲呂生黃鍾，此二律相協。' '仲呂生太蔟，此二律相協。'
    check 末对未回黄钟 "$work/试本" 1 '第12对「仲呂生太蔟」接序有差' '于太蔟收'
    change '應鍾生蕤賓，此二律相協。【以上用笙一攢。】' '【以上用笙一攢。】應鍾生蕤賓，此二律相協。'
    check 两攒数同而分界早一对 "$work/试本" 1 '第1攒实读5对' '第2攒实读7对' '接序12/12；六对成攒0/2'
    change '別取二攢，卻依舊法' '別取三攢，卻依舊法'
    check 只改旧法攒数 "$work/试本" 1 '新法用2攒，旧法用3攒'
    change '亦令增減其蠟，務與林鍾' '亦令增減其蠟，務與太蔟'
    check 所调与所吹异律 "$work/试本" 1 '调蜡就黃鍾、太蔟' '与实列首对同1/2' '接序12/12'
    change '仲呂長六寸五分八厘三毫四線六忽' '仲呂長六寸五分八厘三毫四線五忽'
    check 书表动一忽 "$work/试本" 1 '仲呂沿点笙次序生长与蔡表' '旧法前十一生对蔡表10/11' '旧法末长524288/59049寸'
    change '應鍾生蕤賓，此二律相協。' '應鍾生天樞，此二律相協。'
    check 簧位无此名 "$work/试本" 2 '点笙律名缺读「天樞」'
    change '【以上用笙一攢。】蕤賓生大呂' '【以上用笙一攢。】
蕤賓生大呂'
    check 换行不改分攒 "$work/试本" 0 '接序12/12；六对成攒2/2'
)

check_chitu() (
    mode=--尺图
    sample="$here/../影本旁证/哈佛本第四册/117墨线取样.txt"
    chart_sample=$sample
    check 原图实读 "$original" 0 '实读墨线　歆分45，蔡分28，管端12，歆寸界4，蔡寸界4' '歆面六至九寸，每寸10格合3/3' '蔡面六至九寸，每寸9格合3/3' '管上题对京表12/12；管端距刊长不足一歆分12/12，距蔡数同界12/12。最大刊差8/7歆厘（應鍾）'
    change '止用九寸，每寸均作九分，每分九厘，是名蔡氏律尺' '止用九寸，每寸均作十分，每分九厘，是名蔡氏律尺'
    check 蔡面文字十格图仍九格 "$work/试本" 1 '蔡面六至九寸，每寸10格合0/3' '歆面六至九寸，每寸10格合3/3'
    # 取样行首是63；第67、68行是应钟管端的两行墨。只改试样。
    chart_sample="$work/试样"
    for trial in 擦线 移线 超白; do
        LC_ALL=C awk -v trial="$trial" '
            NR==4 {
                n=split($4,a,",")
                if (trial=="移线") { a[83-63+1]=a[67-63+1]; a[84-63+1]=a[68-63+1] }
                if (trial=="超白") a[1]=9181
                else { a[67-63+1]=9180; a[68-63+1]=9180 }
                printf "%s %s %s ",$1,$2,$3
                for (i=1;i<n;i++) printf "%s,",a[i]
                print ""; next
            }
            { print }
        ' "$sample" > "$chart_sample"
        case "$trial" in
            擦线) check 少一根管端 "$original" 1 '管端11' '图中线数与尺图布局有差' ;;
            移线) check 管端偏移而根数不变 "$original" 1 '管端12' '應鍾管端行83' '管端距刊长不足一歆分11/12，距蔡数同界11/12' ;;
            超白) check 灰度超过整带纯白 "$original" 2 '灰度和越过白值' '缺读' ;;
        esac
    done
)
check_caibiao() (
    mode=--蔡短表
    check 蔡表原字分判 "$original" 1 '内五「六寸五分八厘三毫四線六忽」外一「六寸五分八厘三毫四絲六忽」影「六寸五分八釐三毫四絲六忽」；影长131072/19683寸' '内四12/12、12/12；内五12/12、11/12；外一12/12、12/12。影数对足数12/12' '同留之长歆面90分、蔡面81分；蔡一分折10/9歆分' '整厘相等3/12，整量及强弱方向12/12，不足半歆厘12/12' '内五夹注300、346毫；冷图通径346毫，合1' '十进整毫12/12，整管或小分末位12/12，图注方向12/12，图京注字相同11/12'
    change '仲呂長六寸五分八厘三毫四線六忽' '仲呂長六寸五分八厘三毫四絲六忽'
    cp "$work/试本" "$work/依影"
    original="$work/依影"
    check 依影只换絲字 "$original" 0 '内四12/12、12/12；内五12/12、12/12；外一12/12、12/12'
    change '亥：仲呂長六寸五分八厘三毫四絲六忽。△偽尺辨疑' '亥：仲呂長六寸五分八厘三毫四絲五忽。△偽尺辨疑'
    check 外一末数少一忽 "$work/试本" 1 '外一11/12、12/12。影数对足数12/12' '不足半歆厘12/12'
    change '命作八寸。南呂長五寸三分' '命作八寸。南呂長五寸三分○厘'
    check 卷四同值异末位 "$work/试本" 1 '内四12/12、11/12；内五12/12、12/12；外一12/12、12/12'
    change '止用九寸，每寸均作九分，每分九厘，是名蔡氏律尺' '止用九寸，每寸均作九分，每分十厘，是名蔡氏律尺'
    check 只改蔡面分厘 "$work/试本" 1 '每分10厘，改刻合0' '整量及强弱方向12/12，不足半歆厘12/12'
    change '仲呂長六寸六分小分六弱【以上見《後漢志》，即京氏所算也】' '仲呂長六寸六分小分六強【以上見《後漢志》，即京氏所算也】'
    check 只反京表注向 "$work/试本" 1 '京刊666厘「強」，方向合0，距不足半厘1' '整量及强弱方向11/12，不足半歆厘12/12'
    change '亥：仲呂長六寸五分八厘三毫四絲六忽。△偽尺辨疑' '亥：仲呂長六寸九分八厘三毫四絲六忽。△偽尺辨疑'
    check 外表九位未进 "$work/试本" 2 '蔡表寸下满九' '缺读'
    change '【舊法每管內經三分，或經三分四厘六毫，係胡法。】' '【舊法每管內經三分，或經三分四厘五毫，係胡法。】'
    check 只改五卷胡径 "$work/试本" 1 '内五夹注300、345毫；冷图通径346毫，合0' '十进整毫12/12'
    change '空徑之數，但依歆尺。蔡氏所謂徑圍之分，以十為法是也。' '空徑之數，但依歆尺。蔡氏所謂徑圍之分，以九為法是也。'
    check 径法误用九进 "$work/试本" 1 '外一刊9进，按十进京刘300毫、胡蔡346毫；内五夹注300、346毫；冷图通径346毫，合0' '整量及强弱方向12/12'
    change '仲呂長六寸六分小分六弱【以上見《後漢志》，即京氏所算也】' '仲呂長六寸六分小分六微弱【以上見《後漢志》，即京氏所算也】'
    check 微弱与弱同向另验字 "$work/试本" 0 '冷图仲呂「六寸六分五釐九毫」6659毫' '图注「微弱」京注「微弱」' '图注方向12/12，图京注字相同12/12'
    change '仲呂長六寸五分八厘三毫四絲六忽

漢劉歆、晉荀' '仲呂長六寸五分八厘三毫四絲五忽

漢劉歆、晉荀'
    check 五卷动一忽未跨十进毫 "$work/试本" 1 '内五11/12、12/12' '十进整毫12/12'

)
check_cailv() (
    mode=--蔡率
    check 蔡氏率除底稿 "$original" 0 '外一大数177147，三之11次' '仲呂率除　刊率131072，相生应率131072，书止六寸五分八厘三毫四絲，余2，异0处' '仲呂下位另算　余2乘九除3，得6余0' '蔡氏旧法率除12/12，位法对外一及位商36/36'
    change '七三之為分法，五三之為厘法，三三之為毫法' '七三之為分法，五三之為厘法，四三之為毫法'
    check 只改外篇毫法次数 "$work/试本" 1 '大呂毫位　刊法27，三之4次合0，刊商6，算商6' '蔡氏旧法率除7/12，位法对外一及位商31/36'
    change '餘六千三百一十八為實，以分法' '餘六千三百一十九為實，以分法'
    check 只改下位承余 "$work/试本" 1 '移入下位之余有差，刊6319，算6318' '蔡氏旧法率除11/12，位法对外一及位商36/36'
    change '以絲法三除之，得四絲，餘二不盡；共得' '以絲法三除之，得四絲，餘一不盡；共得'
    check 仲吕只改丝后余 "$work/试本" 1 '末位余有差，刊1，算2' '仲呂下位另算　余2乘九除3，得6余0' '蔡氏旧法率除11/12'
    change '以毫法二十七除之，得一毫；共得五寸五分五厘一毫。' '以毫法二十七除之，得一毫；共得五寸五分五厘二毫。'
    check 只改总句末商 "$work/试本" 1 '总句位商有差，刊2，算1' '蔡氏旧法率除11/12'
    change '得五厘；餘二十七為實，以毫法二十七除之，得一毫；共得五寸五分五厘一毫。' '得五厘，餘二十七不盡；共得五寸五分五厘，餘二十七不盡。'
    check 丝前提前写不尽 "$work/试本" 1 '丝位以前仍有余实，旧栏提前收束' '蔡氏旧法率除11/12，位法对外一及位商35/35'
    change '置南呂之率十萬○四千九百七十六為實' '置南呂之率十萬四千九百七十六為實'
    check 南吕省圈仍同数 "$work/试本" 0 '南呂率除　刊率104976，相生应率104976' '蔡氏旧法率除12/12'
    change '置林鍾之率十一萬八千○九十八為實' '置林鍾之率十一萬○八千○九十八為實'
    check 万与千俱有数而插圈 "$work/试本" 2 '蔡率萬后圈位待校「十一萬○八千○九十八」' '缺读'
)
check_zheng() (
    mode=--郑术
    check 郑术底稿 "$original" 0 '郑术置、通、纳、乘、除、命分与题长12/12' '再生黄钟524288/59049寸，短7153/59049寸' '蔡题仲呂　六寸五分八厘三毫四絲六忽，九进折131072/19683寸，与郑术同值1' '蔡氏十二题长对郑术12/12'
    change '分母三通之，得十五寸，納分子之一，共得十六寸' '分母三通之，得十四寸，納分子之一，共得十六寸'
    check 只改通分积 "$work/试本" 1 '通分积有差，刊14，算15' '算64/9寸，整7余1/9寸，本步差1处' '命分与题长11/12' '蔡氏十二题长对郑术12/12'
    change '而餘二十，命作二十七分寸之二十，為應鍾' '而餘二十，命作五十四分寸之四十，為應鍾'
    check 等值倍写命分 "$work/试本" 1 '命分母有差，刊54，算27' '命分子有差，刊40，算20' '算128/27寸，整4余20/27寸，本步差2处' '蔡氏十二题长对郑术12/12'
    change '五萬九千○四十九分寸之七千一百五十三。以上諸律出於' '五萬九千○四十九分寸之七千一百五十四。以上諸律出於'
    check 只改回生差 "$work/试本" 1 '命分与题长12/12' '刊短分子7154，末差异1处'
    change '仲呂長六寸五分八厘三毫四絲六忽

舊法置仲呂之率' '仲呂長六寸五分八厘三毫四絲五忽

舊法置仲呂之率'
    check 蔡题末位少一忽 "$work/试本" 1 '九进折393215/59049寸，与郑术同值0' '命分与题长12/12' '蔡氏十二题长对郑术11/12'
    change '命作八寸。南呂長五寸三分' '命作八寸。南呂長五寸三分○厘'
    check 蔡题末位明写空位 "$work/试本" 0 '蔡题南呂　五寸三分○厘，九进折16/3寸，与郑术同值1' '蔡氏十二题长对郑术12/12'
    change '林鍾長六寸為實，上生者四因得二十四寸' '林鍾長六寸為實，下生者四因得二十四寸'
    check 相生乘数同而方向改 "$work/试本" 1 '相生方向有差，刊下，算上' '算8/1寸，整8余0/1寸，本步差1处' '蔡氏十二题长对郑术12/12'
    change '命作八寸。南呂長五寸三分' '命作八寸。南呂長五寸九分'
    check 九分尚未进寸 "$work/试本" 2 '蔡氏寸下数位已满九' '缺读'
)
check_shuoyu() (
    mode=--朔余
    check 朔余底稿 "$original" 0 '古历　499/940日，折53刻余4/47刻' '落下闳　43/81日，折53刻余7/81刻' '反问用积实　43/810日，折5刻余25/81刻' '三句有奇共容一日100至101整数刻' '闳法减古历1/76140日' '对古历全月27759/940，合1' '对闳法全月2392/81，合1'
    change '九百四十分之四百九十九為朔餘算法' '九百三十九分之四百九十九為朔餘算法'
    check 同刊刻而古历异值 "$work/试本" 1 '古历　499/939日，折53刻' '刊53刻有奇，合1' '对古历全月' '合0；《汉书》'
    change '若以八百一十為法除之，止得五刻有奇' '若以八百一十為法除之，止得四刻有奇'
    check 反问刻数相离 "$work/试本" 1 '刊4刻有奇，合0' '三句有奇无共同整数日刻'
    change '九百四十分之四百九十九為朔餘算法，除之得五十三刻' '二分之一為朔餘算法，除之得五十刻'
    check 整数下端不可纳 "$work/试本" 1 '折50刻余0/1刻，刊50刻有奇，合0' '三句有奇共容一日101至101整数刻'
    change '九百四十分之四百九十九為朔餘算法，除之得五十三刻' '二分之一為朔餘算法，除之得四十九刻'
    check 整数上端不可纳 "$work/试本" 1 '由刊句反求一日99至99刻' '三句有奇无共同整数日刻'
    change '積八百一十分之理矣。' '積八百二十分之理矣。'
    check 反问末句积实独改 "$work/试本" 1 '黄钟长81分、积实810分，前后相接0' '对闳法全月2392/81，合1'
)
check_old_three() (
    mode=--旧法三黍
    check 三黍底稿题字分存 "$original" 1 '横黍旧法　方向及逐句合诀12/12，古别同商12/12，书长与有奇12/12，卷十辰分折正11/11' '斜黍旧法　方向及逐句合诀12/12，古别同商12/12，书长与有奇12/12，卷十辰分折正11/11' '纵黍旧法　方向及逐句合诀12/12，古别同商12/12，书长与有奇12/12，卷十辰分折正11/11' '横黍题「依售法算」'
    change '橫黍百分律依售法算黃鍾長十寸' '橫黍百分律依舊法算黃鍾長十寸'
    cp "$work/试本" "$work/只换题"
    original="$work/只换题"
    check 只换横题 "$original" 0 '横黍再生黄钟5242880/531441寸' '斜黍再生黄钟524288/59049寸' '纵黍再生黄钟262144/32805寸' '横黍题「依舊法算」'
    change '別法以一百乘之，七十五除之，亦得黃鍾。黃鍾長九寸八分' '別法以四乘之，三除之，亦得黃鍾。黃鍾長九寸八分'
    check 别术同商而用数变 "$work/试本" 1 '横黍旧法　方向及逐句合诀11/12，古别同商12/12，书长与有奇12/12'
    change '別法以一百乘之，七十五除之，亦得黃鍾。黃鍾長九寸八分' '別法以一百○一乘之，七十五除之，亦得黃鍾。黃鍾長九寸八分'
    check 只改别术的乘数 "$work/试本" 1 '横黍旧法　方向及逐句合诀11/12，古别同商11/12，书长与有奇12/12，卷十辰分折正11/11'
    change '南呂長五十三分三厘三毫三絲三忽三微三纖有奇' '南呂長五寸三分三厘三毫三絲三忽三微三纖有奇'
    check 五十三分拆写等值 "$work/试本" 0 '斜黍旧法　方向及逐句合诀12/12，古别同商12/12，书长与有奇12/12'
    change '比黃鍾正律少一分○九毫○二忽三微○有奇' '比黃鍾正律少一分○九毫○二忽三微一纖有奇'
    check 纵表末差多一纤 "$work/试本" 1 '刊1090231纤，商1090230余' '末差合0' '纵黍旧法　方向及逐句合诀12/12，古别同商12/12，书长与有奇12/12'
    change '亥十七萬七千一百四十七分六萬五千五百三十六。」' '亥十七萬七千一百四十七分六萬五千五百三十七。」'
    check 只改卷十亥子 "$work/试本" 1 '横黍旧法　方向及逐句合诀12/12，古别同商12/12，书长与有奇12/12，卷十辰分折正10/11' '纵黍旧法　方向及逐句合诀12/12，古别同商12/12，书长与有奇12/12，卷十辰分折正10/11'
)
check_haobiao() (
    mode=--斜纵毫表
    check 斜纵毫表底稿 "$original" 0 '斜黍短表对影页原栏12/12' '纵黍短表对影页原栏12/12' '淮南夷则后的无名栏' '斜黍仲呂　短栏6742毫，亿率6742毫余381842000/1000000000，卷一书长6742毫余3818纤' '斜黍短表　对亿率12/12，对卷一书长及毫下余量12/12' '纵黍短表　对亿率12/12，对卷一书长及毫下余量12/12' '亿率候1，刊纤候1，共同候1；斜黍仲吕合1'
    change '六寸七分四厘二毫【有奇】新法' '六寸○六厘八毫【有奇】新法'
    check 唯一候选落在别表 "$work/试本" 1 '两据同指纵黍仲呂' '亿率候1，刊纤候1，共同候1；斜黍仲吕合0'
    change '仲呂長六寸七分四厘二毫三絲八忽一微八纖' '仲呂長六寸七分四厘二毫○○○○'
    check 卷一恰整而短表仍注有奇 "$work/试本" 1 '卷一书长6742毫余0纤' '斜黍短表　对亿率12/12，对卷一书长及毫下余量11/12' '亿率候1，刊纤候0，共同候0'
    change '夷則之率六億二千九百九十六萬○五百二十四南呂之率' '夷則之率七億四千九百一十五萬三千五百三十八南呂之率'
    check 一路出现重候 "$work/试本" 1 '亿率候2，刊纤候1，共同候1；斜黍仲吕合1'
    cp "$work/试本" "$work/夷率同仲"
    saved=$original
    original="$work/夷率同仲"
    change '夷則長五寸六分六厘九毫六絲四忽四微七纖' '夷則長六寸七分四厘二毫三絲八忽一微八纖'
    check 两据皆见重候 "$work/试本" 1 '两据同指斜黍夷則' '两据同指斜黍仲呂' '亿率候2，刊纤候2，共同候2'
    original=$saved
    change '六寸七分四厘二毫【有奇】新法' '新法'
    check 无名栏实缺 "$work/试本" 2 '少无名毫栏'
    cp "$work/试本" "$work/已取出"
    original="$work/已取出"
    change '五寸○五厘一毫【有奇】仲呂長' '五寸○五厘一毫【有奇】六寸七分四厘二毫【有奇】仲呂長'
    check 原字移到仲吕标题前 "$work/试本" 0 '京房仲吕前的无名栏' '亿率候1，刊纤候1，共同候1；斜黍仲吕合1'
    change '仲呂長六寸六分小分六弱其三出《淮南子》' '仲呂長六寸六分小分六弱六寸七分四厘二毫【有奇】其三出《淮南子》'
    check 依影先读仲吕上栏再读下栏 "$work/试本" 0 '京房仲吕后的无名栏' '斜黍短表对影页原栏12/12' '两据同指斜黍仲呂'
)
check_jingfang() (
    mode=--京房小分
    check 京氏底稿 "$original" 0 '内五对影页115人工录栏12/12' '整量与强弱方向12/12，最近一厘12/12；刊厘与注字对内五12/12、对外一12/12'
    change '太蔟長八寸南呂長五寸三分小分三強姑洗長' '太蔟長八寸南呂長五寸三分小分二強姑洗長'
    check 方向相同而偏离最近厘 "$work/试本" 1 '整量与强弱方向12/12，最近一厘11/12；刊厘与注字对内五11/12、对外一11/12'
    change '小分一微強。應鍾長四寸七分小分四微強。' '小分一強。應鍾長四寸七分小分四微強。'
    check 外一单独省微 "$work/试本" 1 '整量与强弱方向12/12，最近一厘12/12；刊厘与注字对内五12/12、对外一11/12'
    change '小分九強新法九寸【每寸十分，整九十分。】' '小分九弱新法九寸【每寸十分，整九十分。】'
    check 无射注字反向 "$work/试本" 1 '整量与强弱方向11/12，最近一厘12/12；刊厘与注字对内五11/12、对外一11/12'
    perl -0777 -pe 'die "expected three matching readings" unless s/姑洗長七寸一分小分一微強/姑洗長七寸一分小分一強/g == 3' "$original" > "$work/试本"
    check 三卷同去微字 "$work/试本" 1 '整量与强弱方向12/12，最近一厘12/12；刊厘与注字对内五12/12、对外一12/12' '内五对影页115人工录栏11/12'

)
check_chen() (
    mode=--生钟分
    check 辰分底稿 "$original" 0 '十二辰递推12/12，首两条乘除释句2/2，书长至纤11/11，正半与倍句11/11' '原分子母12/12，分值12/12，折正律12/12，同数异写5项，横黍尺法合1' '旧法12/12，新法12/12'
    change '子一分，醜三分二，寅九分八' '子一分，醜六分四，寅九分八'
    check 引分倍写 "$work/试本" 1 '原分子母11/12，分值12/12，折正律12/12'
    change '申六千五百六十一分四千九十六，' '申六千五百六十一分一百一，'
    check 省圈而末位不明 "$work/试本" 2 '辰分数词缺读「一百一」'
    change '長四寸六分八厘二毫二絲一忽三微○。求正律' '長四寸六分八厘二毫二絲一忽三微一纖。求正律'
    check 半律刊数多一纤 "$work/试本" 1 '书长至纤10/11' '旧法12/12，新法12/12'
    change '太蔟長八寸八分八厘八毫【有奇】' '太蔟長八寸八分八厘九毫【有奇】'
    check 旧表末毫独移 "$work/试本" 1 '旧法11/12，新法12/12'
    change '新法十寸【整一百分】六寸六分七厘四毫【有奇】' '新法十寸【整一百分】六寸六分七厘五毫【有奇】'
    check 新表末毫独移 "$work/试本" 1 '旧法12/12，新法11/12'
    change '以八乘之，以九除之，得太蔟' '以十六乘之，以十八除之，得太蔟'
    check 算法释句倍写 "$work/试本" 1 '首两条乘除释句1/2，书长至纤11/11'
)
check_sifachizhi() (
    mode=--四法尺制
    check 四尺制底稿 "$original" 0 '横黍分段所题「依售法算」' '古人四法总叙对分段4/4；两种纵黍同总分1，直书每寸10分，命寸每寸9分'
    change '其二以黃鍾為九寸，每寸十分，共計九十分' '其二以黃鍾為九寸，每寸九分，共計八十一分'
    check 寸法总数一同改 "$work/试本" 1 '斜黍九寸　9寸，每寸9分，算81分，书计81分；分段题9寸、90分，合0' '总叙对分段3/4'
    change '縱黍八十一分律依舊法算【不作九寸】' '縱黍八十二分律依舊法算【不作九寸】'
    check 直书八寸除不尽 "$work/试本" 1 '82分扣余再除，商10余1' '总叙对分段3/4；两种纵黍同总分0'
    change '縱黍八十一分律依舊法算【命作九寸】' '縱黍八十一分律依舊法算【不作九寸】'
    check 两个不作不能顶替命作 "$work/试本" 2 '尺题重出' '分律依舊法算【不作'
)
case "${1:-}" in
    --半律倍正) check_beizheng; exit ;;
    --蔡九因) check_caijiu; exit ;;
    --五声倍半) check_wusheng; exit ;;
    --姜夔) check_jiangkui; exit ;;
    --律准分向) check_lvzhun_directions; exit ;;
    --撮比) check_cuobi; exit ;;
    --辨声) check_biansheng; exit ;;
    --还元) check_huanyuan; exit ;;
    --朔余辨法) check_shuoyu_bianfa; exit ;;
    --朔余积月) check_shuoyu_jiyue; exit ;;
    --朔余逐月) check_shuoyu_zhuyue; exit ;;
    --大衍诸率) check_dayan_zhulv; exit ;;
    --瑟尺刻律) check_sechi_ke; exit ;;
    --瑟尺对弦) check_sechi_xian; exit ;;
    --瑟尺辨格) check_sechi_ge; exit ;;
    --瑟尺毫界) check_sechi_hao; exit ;;
    --太常七字) check_taichang_qizi; exit ;;
    --神乐观笙) check_shenyue_sheng; exit ;;
    --五调反求) check_wudiao_fan; exit ;;
    --五声无定) check_wusheng_ding; exit ;;
    --字中有声) check_zizhong_yousheng; exit ;;
    --冷氏遮圈) check_leng_tui; exit ;;
    --冷氏圈音) check_leng_quan; exit ;;
    --冷氏遮题) check_leng_fan; exit ;;
    --冷氏互求) check_leng_hu; exit ;;
    --四始辨声) check_shi_sheng; exit ;;
    --四始落脚) check_shi_jiao; exit ;;
    --三栏还律) check_sanlan; exit ;;
    --六尺辨余) check_bianyu; exit ;;
    --隔栏还管) check_gelan; exit ;;
    --整尺还管) check_zhengchi; exit ;;
    --六尺取位) check_quwei; exit ;;
    --法马还准) check_fama; exit ;;
    --唐志三积) check_q_tang; exit ;;
    --四器存亡) check_q_four; exit ;;
    --法马全配) check_q_all; exit ;;
    --法马缺档) check_q_missing; exit ;;
    --法马倒验) check_q_back; exit ;;
    --两引对影) check_q_pages; exit ;;
    --实积择余) check_zeyu; exit ;;
    --实积换法) check_huanfa; exit ;;
    --实积留尾) check_liuwei; exit ;;
    --实积双表) check_shuangbiao; exit ;;
    --七栏连推) check_chuan_true; exit ;;
    --实积续商) check_chuan_chain; exit ;;
    --实积传位) check_chuan_digits; exit ;;
    --七栏反率) check_seven_hidden; exit ;;
    --七栏辨位) check_seven_digit; exit ;;
    --七栏求商) check_seven_grid; exit ;;
    --范议分器) check_fan_sections; exit ;;
    --宋磬轻重) check_song_weight; exit ;;
    --宋磬试格) check_song_lattice; exit ;;
    --宋磬还界) check_song_bounds; exit ;;
    --斤两通铢) check_jinliang; exit ;;
    --择黍入式) check_zeshu; exit ;;
    --有奇还龠) check_youqi; exit ;;
    --四器相参) check_siqi; exit ;;
    --九十黍辨) check_jiushi; exit ;;
    --大泉异尺) check_daqian; exit ;;
    --蔡李还尺) check_cailichi; exit ;;
    --蔡李隔律) check_cailige; exit ;;
    --隔律反求) check_gefan; exit ;;
    --仲吕余差) check_zhonglv; exit ;;
    --朱表旁校) check_zhubiao; exit ;;
    --舞礼引注) check_wuli_zhu; exit ;;
    --舞礼分数) check_wuli_fen; exit ;;
    --翟羽两说) check_zhaiyu; exit ;;
    --羽籥三引) check_yueyin; exit ;;
    --乐悬舞佾) check_yuexuan; exit ;;
    --八音递增) check_bayin; exit ;;
    --夷则四数) check_yize; exit ;;
    --夷则四来) check_yilai; exit ;;
    --四法换率) check_huanlv; exit ;;
    --四法逐宽) check_zhukuan; exit ;;
    --姑洗一位) check_guxi; exit ;;
    --四法续商) check_xushang; exit ;;
    --四法半格) check_bange; exit ;;
    --半律两余) check_liangyu; exit ;;
    --倍表直传) check_zhichuan; exit ;;
    --旁通邻率) check_linlv; exit ;;
    --旁通回推) check_huitui; exit ;;
    --旁通首推) check_shoutui; exit ;;
    --首推立成) check_shoutable; exit ;;
    --首推省位) check_shousheng; exit ;;
    --立成返尺) check_fanchi; exit ;;
    --立成定率) check_dinglv; exit ;;
    --传商择余) check_chuanze; exit ;;
    --立成验端) check_yanduan; exit ;;
    --三毫寻席) check_haoxi; exit ;;
    --三毫互推) check_haotui; exit ;;
    --三毫取舍) check_haoshe; exit ;;
    --三毫辨法) check_haobian; exit ;;
    --三毫追纤) check_haoxian; exit ;;
    --九因寻母) check_cai_mu; exit ;;
    --九因还率) check_cai_huan; exit ;;
    --九因省位) check_cai_sheng; exit ;;
    --九因进位) check_cai_jin; exit ;;
    --九因定止) check_cai_zhi; exit ;;
    --九因对句) check_cai_dui; exit ;;
    --九十验余) check_jiushi; exit ;;
    --京房微界) check_wei_jie; exit ;;
    --管表辨进|--管表揭题|--管表省位|--管表辨圈|--管表追圈|--管表补圈) check_guanbiao "$1"; exit ;;
    --环田寻率) check_huan_xunlv; exit ;;
    --环田同管) check_huan_tongguan; exit ;;
    --环田补阙) check_huan_buque; exit ;;
    --环田定四) check_huan_dingsi; exit ;;
    --环田揭表) check_huan_jiebiao; exit ;;
    --九分辨围) check_huan_bianwei; exit ;;
    --两谱通格) check_tong_ge; exit ;;
    --两谱互取) check_hu_qu; exit ;;
    --四始连格) check_shi_lian; exit ;;
    --御制连格) check_yu_lian; exit ;;
    --太常入格) check_tai_ge; exit ;;
    --释奠入格) check_dian_ge; exit ;;
    --四始入格) check_shi_ge; exit ;;
    --四始寻均) check_shi_jun; exit ;;
    --四始新说) check_shi_shuo; exit ;;
    --御制横读) check_yu_heng; exit ;;
    --御制逐声) check_yu_sheng; exit ;;
    --御制落脚) check_yu_jiao; exit ;;
    --御制寻均) check_yu_jun; exit ;;
    --御制入格) check_yu_ge; exit ;;
    --御制遮字) check_yu_zhe; exit ;;
    --释奠复见) check_shi_fu; exit ;;
    --释奠叠字) check_shi_die; exit ;;
    --释奠继律) check_shi_ji; exit ;;
    --释奠四录) check_shi_lu; exit ;;
    --释奠寻句) check_shi_xun; exit ;;
    --释奠分均) check_shi_fen; exit ;;
    --释奠反求) check_shi_fan; exit ;;
    --释奠转谱) check_shi_zhuan; exit ;;
    --释奠排宫) check_shi_pai; exit ;;
    --律准四载) check_wang_si; exit ;;
    --律准逆校) check_wang_ni; exit ;;
    --四通强弱) check_tong_qiang; exit ;;
    --律准辨尺) check_wang_chi; exit ;;
    --文利辰位) check_wen_chen; exit ;;
    --文利生数) check_wen_sheng; exit ;;
    --文利举成) check_wen_ju; exit ;;
    --文利辨位) check_wen_bian; exit ;;
    --京房六十) check_jing_sixty; exit ;;
    --方圆两籥) check_yue_shapes; exit ;;
    --隋志盈朒) check_tiao_limit; exit ;;
    --六鼓四金) check_gu_ten; exit ;;
    --四金补位) check_gu_four; exit ;;
    --小师和鼓) check_gu_shi; exit ;;
    --鼓人三事) check_gu_roles; exit ;;
    --三祭四声) check_gu_ji; exit ;;
    --四钟定位) check_si_positions; exit ;;
    --三祭生声) check_si_steps; exit ;;
    --三祭还分) check_si_length; exit ;;
    --三竹配宫) check_si_bamboo; exit ;;
    --三竹对影) check_si_compare; exit ;;
    --两司查金) check_gu_si; exit ;;
    --古斛庣旁) check_tiao_hu; exit ;;
    --龠律同容) check_yue_capacity; exit ;;
    --范律围差) check_yue_perimeter; exit ;;
    --鬴斛两算) check_yue_measure; exit ;;
    --通考围字) check_yue_graph; exit ;;
    --鬴差分升) check_yue_fraction; exit ;;
    --京房相生) check_jing_chain; exit ;;
    --京房十二) check_jing_twelve; exit ;;
    --京王分刻) check_jing_wang; exit ;;
    --五经对律) check_five_lu; exit ;;
    --七等尾数) check_seven_tails; exit ;;
    --南事不生) check_nanshi; exit ;;
    --文利逐舍) check_wen_steps; exit ;;
    --文利过尺) check_wen_scales; exit ;;
    --文利返校) check_wen_back; exit ;;
    --文利存余) check_wen_remain; exit ;;
    --文利半格) check_wen_half; exit ;;
    --文利雌雄) check_wen_ci; exit ;;
    --二变补位) check_bian_bu; exit ;;
    --变声小分) check_bian_fen; exit ;;
    --六律再生) check_bian_sheng; exit ;;
    --变律全半) check_bian_ban; exit ;;
    --七声分位) check_bian_wei; exit ;;
    --应钟反率) check_bian_ying; exit ;;
    --六十起毕) check_liu_qibi; exit ;;
    --五声逆查) check_wu_nicha; exit ;;
    --七栏正变) check_qi_zhengbian; exit ;;
    --同均五见) check_tong_wujian; exit ;;
    --蔡表排谱) check_cai_paipu; exit ;;
    --十二均子声) check_jun_zisheng; exit ;;
    --四生正查) check_sisheng_zhengcha; exit ;;
    --律位排徽) check_hui_lie; exit ;;
    --五音徽差) check_hui_wuyin; exit ;;
    --宫角反按) check_hui_gongjiao; exit ;;
    --关雎遮均) check_guan_mask; exit ;;
    --琴声逐印) check_qin_yin; exit ;;
    --琴瑟还弦) check_qin_huan; exit ;;
    --逐印前后) check_yin_gai; exit ;;
    --商声逐格) check_shang_ge; exit ;;
    --关雎勘合) check_guan_trace; exit ;;
    --两徽始终) check_hui_shizhong; exit ;;
    --五节律距) check_hui_jie; exit ;;
    --齐撮计分) check_cuo_fen; exit ;;
    --长短合撮) check_cuo_he; exit ;;
    --淮南四引) check_huainan_yin; exit ;;
    --黄钟大数) check_huangzhong_dashu; exit ;;
    --淮南反法) check_huainan_fa; exit ;;
    --淮南首末) check_huainan_shou; exit ;;
    --淮南异读) check_huainan_zhu; exit ;;
    --淮南传余) check_huainan_yu; exit ;;
    --立成还幂) check_lichenghuan; exit ;;
    --二尺还幂) check_erchihuan; exit ;;
    --实积邻格) check_jilinge; exit ;;
    --幂传位) check_michuan; exit ;;
    --宋磬两等) check_song_shapes; exit ;;
    --范磬损益) check_fan_shapes; exit ;;
    --钟律取分) check_zhong_fen; exit ;;
    --倍半量钟) check_zhong_double; exit ;;
    --八音造次) check_bayin_order; exit ;;
    --典同数度) check_diantong; exit ;;
    --卦候八音) check_bayin_terms; exit ;;
    --乐悬左右) check_yue_positions; exit ;;
    --朔应八声) check_first_response; exit ;;
    --七量整幂) check_qiliang_power; exit ;;
    --幂差四读) check_area_switch; exit ;;
    --幂差验端) check_area_limits; exit ;;
    --短幂同法) check_mi_short_common; exit ;;
    --长幂同法) check_mi_long_common; exit ;;
    --幂法验端) check_mi_integer_power; exit ;;
    --幂法揭书) check_mi_reveal; exit ;;
    --径幂合表) check_mi_diameter; exit ;;
    --面幂同法)
        for topic in 短幂同法 长幂同法 幂法验端 幂法揭书 径幂合表; do
            case "$topic" in
                幂法验端|幂法揭书) set -- "$original" "$work/短幂同法" "$work/长幂同法" ;;
                *) set -- "$original" ;;
            esac
            "$here/复跑.sh" "--$topic" "$@" >"$work/$topic" || { cat "$work/$topic" >&2; exit 1; }
            cmp "$work/$topic" "$here/验例/${topic}回单.txt"
            echo "$topic 退 0，回单逐字相同"
        done
        echo "两表当场反求、验端、揭书，径求幂另起，五份皆同"
        exit 0 ;;
    --幂择位) check_mize; exit ;;
    --中实还原) check_zhongshi; exit ;;
    --幂反求) check_mifan; exit ;;
    --五表) check_wubiao; exit ;;
    --五表择率) check_wubiao_rate; exit ;;
    --夷则一纤) check_yizexian; exit ;;
    --算盘) check_suanpan; exit ;;
    --四尺反求) check_sichifan; exit ;;
    --四尺对表) check_sichidui; exit ;;
    --归尽) check_guijin; exit ;;
    --传位) check_chuanwei; exit ;;
    --四法分段) check_fenduan; exit ;;
    --四法求率) check_qiulv; exit ;;
    --四法取舍) check_qushe; exit ;;
    --三开) check_sankai; exit ;;
    --瑟旁对栏) check_sepang_pairs; exit ;;
    --学造) check_xuezao; exit ;;
    --合节对栏) check_hejie_duilan; exit ;;
    --琴栏倒题|--琴栏揭题) check_qin_blind; exit ;;
    --两磬图孔) check_chime_figure; exit ;;
    --特编取尺) check_chime_scale; exit ;;
    --磬氏辨字) check_chime_text; exit ;;
    --磬声去厚长) check_chime_sound; exit ;;
    --宋磬递厚) check_chime_ends; exit ;;
    --内九石音)
        count=0
        for topic in 两磬图孔 特编取尺 磬氏辨字 磬声去厚长 宋磬递厚; do
            echo "【${topic}】"
            if "$here/复验.sh" "--$topic" > "$work/本题"; then
                cat "$work/本题"
            else
                cat "$work/本题" >&2
                echo "$topic 复验中断" >&2
                exit 1
            fi
            cmp "$work/本题" "$here/验例/${topic}复验回单.txt"
            rows=$(awk 'END{ print NR }' "$work/本题")
            count=$((count + rows))
        done
        echo "内九石音复验 $count 例，五份复验回单逐字相同"
        exit 0 ;;
    --木音辨位) check_wood_place; exit ;;
    --柷式读尺) check_wood_start; exit ;;
    --敔式读尺) check_wood_stop; exit ;;
    --敔背数齿) check_wood_teeth; exit ;;
    --堂上六器) check_wood_hall; exit ;;
    --内九木音)
        count=0
        for topic in 木音辨位 柷式读尺 敔式读尺 敔背数齿 堂上六器; do
            echo "【${topic}】"
            if "$here/复验.sh" "--$topic" > "$work/本题"; then
                cat "$work/本题"
            else
                cat "$work/本题" >&2
                echo "$topic 复验中断" >&2
                exit 1
            fi
            cmp "$work/本题" "$here/验例/${topic}复验回单.txt"
            rows=$(awk 'END{ print NR }' "$work/本题")
            count=$((count + rows))
        done
        echo "内九木音复验 $count 例，五份复验回单逐字相同"
        exit 0 ;;
    --舂牍收合) check_slip_fold; exit ;;
    --舂牍带位) check_slip_band; exit ;;
    --舂牍寻带) check_du_marks; exit ;;
    --舂牍反尺) check_du_inverse; exit ;;
    --舂牍择位) check_du_precision; exit ;;
    --舂牍取点) check_du_pixels; exit ;;
    --舂牍掌地) check_slip_hand; exit ;;
    --舂牍两尺) check_slip_length; exit ;;
    --内九舂牍)
        count=0
        for topic in 舂牍收合 舂牍带位 舂牍掌地 舂牍两尺; do
            echo "【${topic}】"
            "$here/复验.sh" "--$topic" > "$work/本题" || { cat "$work/本题" >&2; exit 1; }
            cmp "$work/本题" "$here/验例/${topic}复验回单.txt"
            cat "$work/本题"
            rows=$(awk 'END{ print NR }' "$work/本题")
            count=$((count + rows))
        done
        echo "内九舂牍复验 $count 例，四份复验回单逐字相同"
        exit 0 ;;
    --立成还率) check_ratio_long; exit ;;
    --七栏逐句) check_ratio_short; exit ;;
    --立成寻格) check_ratio_cell; exit ;;
    --立成校术)
        count=0
        for topic in 立成还率 立成寻格 七栏逐句; do
            echo "【${topic}】"
            "$here/复验.sh" "--$topic" > "$work/本题" || { cat "$work/本题" >&2; exit 1; }
            cmp "$work/本题" "$here/验例/${topic}复验回单.txt"
            cat "$work/本题"
            rows=$(awk 'END{ print NR }' "$work/本题")
            count=$((count + rows))
        done
        echo "立成校术复验 $count 例，三份复验回单逐字相同"
        exit 0 ;;
    --或问撤窗) check_question_holdout; exit ;;
    --或问辨名) check_question_ink; exit ;;
    --六经策长) check_question_size; exit ;;
    --百名分书) check_question_page; exit ;;
    --一简容字) check_question_lines; exit ;;
    --内九或问)
        count=0
        for topic in 或问辨名 六经策长 百名分书 一简容字; do
            echo "【${topic}】"
            "$here/复验.sh" "--$topic" > "$work/本题" || { cat "$work/本题" >&2; exit 1; }
            cmp "$work/本题" "$here/验例/${topic}复验回单.txt"
            cat "$work/本题"
            rows=$(awk 'END{ print NR }' "$work/本题")
            count=$((count + rows))
        done
        echo "内九或问复验 $count 例，四份复验回单逐字相同"
        exit 0 ;;
    --内九钟鼓)
        count=0
        for topic in 钟枚分区 钟遂辨厚 设旋取位 鼓腹两解 三鼓图读; do
            echo "【${topic}】"
            if "$here/复验.sh" "--$topic" > "$work/本题"; then
                cat "$work/本题"
            else
                cat "$work/本题" >&2
                echo "$topic 复验中断" >&2
                exit 1
            fi
            cmp "$work/本题" "$here/验例/${topic}复验回单.txt"
            rows=$(awk 'END{ print NR }' "$work/本题")
            count=$((count + rows))
        done
        echo "内九钟鼓复验 $count 例，五份复验回单逐字相同"
        exit 0 ;;
    --鼓腹两解) check_drum_ratios; exit ;;
    --三鼓图读) check_drum_figures; exit ;;
    --钟枚分区) check_bell_studs; exit ;;
    --钟遂辨厚) check_bell_depth; exit ;;
    --设旋取位) check_bell_band; exit ;;
    --瑟谱辨距) check_se_gap; exit ;;
    --琴谱两本) check_qin_both; exit ;;
    --琴字对点) check_qinzi_marks; exit ;;
    --十八应选题) check_shibaying_sets; exit ;;
    --十八首对格)
        [ "$#" -eq 2 ] && [ -r "$2" ] && [ -f "$2" ] || { echo '请给出 C++ --操缦谱位 的原始输出路径' >&2; exit 2; }
        check_grid "$2"; exit ;;
    --舞学) check_wuxue; exit ;;
    --舞学快验) fast_suite 舞学; exit ;;
    --十八首) check_shiba; exit ;;
    --十八首快验) fast_suite 十八首; exit ;;
    --乡饮) check_xiang; exit ;;
    --乡饮快验) fast_suite 乡饮; exit ;;
    --关雎琴格) check_qinge 琴格; exit ;;
    --琴应同栏) check_qinge 同栏; exit ;;
    --琴瑟互读) check_qinmutual; exit ;;
    --七音琴) check_qinyin; exit ;;
    --关雎逐印) check_quanyin; exit ;;
    --双关对印) check_shuang; exit ;;
    --瑟指) check_sezhi; exit ;;
    --四始) check_sishi; exit ;;
    --关雎对格) check_guanju; exit ;;
    --外五) check_waiwu; exit ;;
    --外五快验) fast_suite 外五; exit ;;
    --三调) check_sandiao; exit ;;
    --三调快验) fast_suite 三调; exit ;;
    --歌诗) check_geshi; exit ;;
    --歌诗快验) fast_suite 歌诗; exit ;;
    --律准快验) fast_suite 律准; exit ;;
    --律准) check_lvzhun; exit ;;
    --笙定瑟) check_shengse; exit ;;
    --听瑟) check_tingse; exit ;;
    --五节) check_wujie; exit ;;
    --互易) check_huyi; exit ;;
    --寻应) check_xunying; exit ;;
    --操缦) check_caoman; exit ;;
    --间勾) check_jiangou; exit ;;
    --琴指) check_qinzhi; exit ;;
    --十二均) check_shierjun; exit ;;
    --正调七弦) check_qinzheng; exit ;;
    --旧管积) check_jiuguanji; exit ;;
    --吹口) check_chuikou; exit ;;
    --点笙) check_diansheng; exit ;;
    --尺图) check_chitu; exit ;;
    --蔡短表) check_caibiao; exit ;;
    --蔡率) check_cailv; exit ;;
    --郑术) check_zheng; exit ;;
    --朔余) check_shuoyu; exit ;;
    --旧法三黍) check_old_three; exit ;;
    --斜纵毫表) check_haobiao; exit ;;
    --京房小分) check_jingfang; exit ;;
    --生钟分) check_chen; exit ;;
    --四法尺制) check_sifachizhi; exit ;;
    --三组同律) check_sanzutonglv; exit ;;
    --六栏立成) check_liulan; exit ;;
    --积立成) check_jilicheng; exit ;;
    --实积) check_shiji; exit ;;
    --幂长积) check_michangji; exit ;;
    --仿六术) check_fangliu; exit ;;
    --面幂) check_mianmi; exit ;;
    --通长) check_tongchang; exit ;;
    --连推) check_liantui; exit ;;
    --四表) check_sibiao; exit ;;
    --周径) check_zhoujing; exit ;;
    --异组) check_yizu; exit ;;
    --篪旁证) check_chi_refs; exit ;;
    --匏土旁证) check_paotu_refs; exit ;;
    --埙图试比) check_xuntu; exit ;;
    --内四合读) check_neisi; exit ;;
    --蔡围) fast_suite 蔡围; exit ;;
    --吕览旁证) check_lvlan; exit ;;
    --瑟旁|--末简|--笙随|--合节|--琴字|--十八应|--试竹|--南风|--河图|--横笛|--御制|--五音谱|--太常|--文利|--七品|--律差|--两尺) fast_suite "${1#--}"; exit ;;
    --尺律) "$here/复验.sh" --两尺; "$here/复验.sh" --七品; "$here/复验.sh" --律差; exit ;;
    --丝音) fast_suite 丝音; exit ;;
    --金石) fast_suite 金石; exit ;;
    --匏土) fast_suite 匏土; exit ;;
    --容黍) fast_suite 容黍; exit ;;
    --嘉量) fast_suite 嘉量; exit ;;
    --平衡) fast_suite 平衡; exit ;;
    --审度) fast_suite 审度; exit ;;
    --钱尺) fast_suite 钱尺; exit ;;
    --革木) fast_suite 革木; exit ;;
    --篪) fast_suite 篪; exit ;;
    --竹音) fast_suite 竹音; exit ;;
    --同管) check_cross; exit ;;
    --六尺径) check_diameters; exit ;;
    --六尺) check_six; exit ;;
    --管长) check_pipes; exit ;;
    --分度) check_fendu; exit ;;
    --起度) check_qidu; exit ;;
    --九因) check_jiu; exit ;;
    --三黍) check_san; exit ;;
    --横黍) check_heng; exit ;;
    '') ;;
    *) echo '用法：复验.sh [--横黍|--三黍|--九因|--起度|--分度|--管长|--六尺|--六尺径|--异组|--竹音|--内四合读|--蔡围|--尺律|--十八应选题|--琴字对点|--琴栏倒题|--琴栏揭题|--琴谱两本|--瑟谱辨距|--内九木音|--木音辨位|--柷式读尺|--敔式读尺|--敔背数齿|--堂上六器|--内九舂牍|--舂牍收合|--舂牍寻带|--舂牍反尺|--舂牍择位|--舂牍取点|--舂牍带位|--舂牍掌地|--舂牍两尺|--内九或问|--或问撤窗|--立成校术|--立成寻格|--立成还率|--七栏逐句|--或问辨名|--六经策长|--百名分书|--一简容字|--内九石音|--两磬图孔|--特编取尺|--磬氏辨字|--磬声去厚长|--宋磬递厚|--内九钟鼓|--鼓腹两解|--三鼓图读|--钟枚分区|--钟遂辨厚|--设旋取位|--撮比|--辨声|--学造|--关雎遮均|--琴声逐印|--琴瑟还弦|--逐印前后|--商声逐格|--关雎勘合|--律位排徽|--五音徽差|--宫角反按|--五节律距|--两徽始终|--齐撮计分|--长短合撮|--六十起毕|--五声逆查|--七栏正变|--同均五见|--蔡表排谱|--十二均子声|--四生正查|--二变补位|--变声小分|--六律再生|--变律全半|--七声分位|--应钟反率|--文利辰位|--文利生数|--文利举成|--六鼓四金|--四金补位|--小师和鼓|--鼓人三事|--四钟定位|--三祭生声|--三祭还分|--三竹配宫|--三竹对影|--三祭四声|--两司查金|--隋志盈朒|--古斛庣旁|--方圆两籥|--龠律同容|--范律围差|--鬴斛两算|--通考围字|--鬴差分升|--京房六十|--京房相生|--京王分刻|--京房十二|--五经对律|--七等尾数|--南事不生|--文利辨位|--文利逐舍|--文利过尺|--文利返校|--文利存余|--文利半格|--文利雌雄|--律准四载|--律准逆校|--四通强弱|--律准辨尺|--释奠四录|--释奠寻句|--释奠分均|--释奠反求|--释奠转谱|--释奠排宫|--释奠复见|--释奠叠字|--释奠继律|--御制横读|--御制逐声|--御制落脚|--御制寻均|--御制入格|--御制遮字|--四始辨声|--四始落脚|--三栏还律|--六尺辨余|--隔栏还管|--整尺还管|--六尺取位|--唐志三积|--四器存亡|--法马全配|--法马缺档|--法马倒验|--范议分器|--宋磬轻重|--宋磬试格|--宋磬还界|--七栏连推|--实积续商|--实积择余|--实积换法|--实积留尾|--实积双表|--实积传位|--七栏反率|--七栏辨位|--七栏求商|--两引对影|--法马还准|--斤两通铢|--择黍入式|--有奇还龠|--四器相参|--九十黍辨|--大泉异尺|--蔡李还尺|--蔡李隔律|--隔律反求|--仲吕余差|--朱表旁校|--舞礼引注|--舞礼分数|--翟羽两说|--羽籥三引|--乐悬舞佾|--八音递增|--夷则四数|--夷则四来|--四法换率|--四法逐宽|--姑洗一位|--四法续商|--四法半格|--半律两余|--倍表直传|--旁通邻率|--旁通回推|--旁通首推|--首推立成|--首推省位|--立成返尺|--立成定率|--传商择余|--立成验端|--三毫寻席|--三毫互推|--三毫取舍|--三毫辨法|--三毫追纤|--九因寻母|--九因还率|--九因省位|--九因进位|--九因定止|--九因对句|--九十验余|--京房微界|--管表辨进|--管表揭题|--管表省位|--管表辨圈|--管表追圈|--管表补圈|--环田寻率|--环田同管|--环田补阙|--环田定四|--环田揭表|--九分辨围|--两谱通格|--两谱互取|--四始连格|--御制连格|--太常入格|--释奠入格|--四始入格|--四始寻均|--四始新说|--冷氏遮圈|--冷氏圈音|--冷氏遮题|--冷氏互求|--太常七字|--神乐观笙|--五调反求|--五声无定|--字中有声|--瑟尺刻律|--瑟尺对弦|--瑟尺辨格|--瑟尺毫界|--朔余辨法|--朔余积月|--朔余逐月|--大衍诸率|--淮南四引|--黄钟大数|--淮南反法|--淮南首末|--淮南异读|--淮南传余|--立成还幂|--二尺还幂|--实积邻格|--幂传位|--八音造次|--典同数度|--卦候八音|--钟律取分|--倍半量钟|--乐悬左右|--朔应八声|--宋磬两等|--范磬损益|--七量整幂|--幂差四读|--幂差验端|--短幂同法|--长幂同法|--幂法验端|--幂法揭书|--径幂合表|--面幂同法|--幂择位|--中实还原|--幂反求|--五表|--五表择率|--夷则一纤|--算盘|--四尺反求|--四尺对表|--归尽|--传位|--四法分段|--四法求率|--四法取舍|--三开|--还元|--瑟旁|--瑟旁对栏|--合节对栏|--末简|--笙随|--合节|--琴字|--十八应|--试竹|--南风|--河图|--横笛|--御制|--五音谱|--太常|--吕览旁证|--文利|--七品|--律差|--两尺|--丝音|--金石|--容黍|--嘉量|--平衡|--审度|--钱尺|--革木|--匏土|--匏土旁证|--埙图试比|--篪|--篪旁证|--同管|--周径|--面幂|--仿六术|--实积|--幂长积|--积立成|--六栏立成|--三组同律|--半律倍正|--蔡九因|--点笙|--操缦|--舞学|--舞学快验|--十八首|--十八首快验|--十八首对格 谱位表路径|--乡饮|--乡饮快验|--瑟指|--双关对印|--关雎琴格|--琴应同栏|--琴瑟互读|--七音琴|--关雎逐印|--四始|--关雎对格|--外五|--外五快验|--三调|--三调快验|--歌诗|--歌诗快验|--律准|--律准分向|--律准快验|--笙定瑟|--听瑟|--五节|--互易|--寻应|--间勾|--五声倍半|--姜夔|--琴指|--十二均|--正调七弦|--旧管积|--吹口|--尺图|--蔡短表|--蔡率|--郑术|--朔余|--旧法三黍|--斜纵毫表|--京房小分|--生钟分|--四法尺制|--通长|--四表|--连推]' >&2; exit 2 ;;
esac
check 原刊 "$original" 0 '管表 2 夏尺，折 20 寸' '下孔　折纸 3 寸' '中孔　折纸 5 寸' '上孔　折纸 7 寸' '另载孔距 3/3'
change '三截、五截、七截之際' '三截、六截、七截之際'
check 只移中界 "$work/试本" 1 '中孔　折纸 6 寸，另载 5 寸，有差' '另载孔距 2/3'
change '下、中、上孔相去各二寸' '下、中、上孔相去各三寸'
check 只改另载孔间 "$work/试本" 1 '中孔　折纸 5 寸，另载 6 寸，有差' '上孔　折纸 7 寸，另载 9 寸，有差' '另载孔距 1/3'
change '紙條折作二十截' '紙條折作二十一截'
check 二十一截留分数 "$work/试本" 1 '下孔　折纸 20/7 寸' '中孔　折纸 100/21 寸' '上孔　折纸 20/3 寸' '另载孔距 0/3'
change '黃鍾長二尺【樂器皆用夏尺造' '黃鍾長三尺【樂器皆用夏尺造'
check 只改倍管 "$work/试本" 1 '管表 3 夏尺，折 30 寸' '下孔　折纸 9/2 寸' '另载孔距 0/3'
change '三天兩地之數也。長二十寸' '三天兩地之數也。長二十一寸'
check 只改孔距段通长 "$work/试本" 1 '折 20 寸；孔距段载 21 寸' '另载孔距 3/3'
change '惟多三孔，孔皆徑' '惟多四孔，孔皆徑'
check 孔数另核 "$work/试本" 1 '书载 4 孔' '另载孔距 3/3'
change '三截、五截、七截之際' '三截、七截、五截之際'
check 倒置折界 "$work/试本" 2 '缺读'
change '紙條折作二十截' '紙條折作廿截'
check 未收数形 "$work/试本" 2 '缺读'
change '下孔去下端三寸' '下孔距下端三寸'
check 缺定位原句 "$work/试本" 2 '未交出完整回单'
check 缺书 "$work/无此书" 2 '底稿不可读'
check 舍余边界与原书留样 --验舍余 0 '正恰半　商 2，余 5；弃余 2，舍余 3' '负恰半　商 -2，余 -5；弃余 -2，舍余 -3' '林钟　商 54，余 54；弃余 54，舍余 54' '应钟　商 42，余 542；弃余 42，舍余 43'
check 淮南原刊 "$original" 0 '應鍾　积 32000，商 42，余 542/749；书收，取 43 分，合' '夷則　积 38000，商 50，余 550/749；书收，取 51 分，合' '淮南十一生 11/11，书收 2 步'
change '得四萬○五百分，以七百四十九' '得四萬○六百分，以七百四十九'
check 只改刊积 "$work/试本" 1 '林鍾　积 40500，商 54，余 54/749；书弃，取 54 分，有差' '淮南十一生 10/11'
change '舊法置四十三分為實，上生者以一千' '舊法置四十二分為實，上生者以一千'
check 只改应钟传入蕤宾的起数 "$work/试本" 1 '蕤賓　积 43000，商 57，余 307/749；书弃，取 57 分，有差' '淮南十一生 10/11'
change '收之作四十三分，為應鍾' '收之作四十二分，為應鍾'
check 只改收作分数 "$work/试本" 1 '應鍾　积 32000，商 42，余 542/749；书收，取 43 分，有差' '淮南十一生 10/11'
change '得五十四分，為林鍾。餘數在半分以下，棄之不用。' '得五十四分，餘數在半分以上，收之作五十四分，為林鍾。'
check 取数相同而收弃文字错 "$work/试本" 1 '书收，取 54 分，有差' '淮南十一生 10/11，书收 3 步'
change '得四萬○五百分，以七百四十九' '得四萬○○五百分，以七百四十九'
check 大数占位写坏 "$work/试本" 2 '缺读'
change '得三萬二千分，以七百四十九' '得三萬二千分，以○'
check 不可读除法 "$work/试本" 2 '缺读'
check 淮南表序原刊 "$original" 0 '淮南前表 12/12，主月与所生 12/12'
change '應鍾之數四十三【《晉書》作一' '應鍾之數四十一【《晉書》作一'
check 前表应钟与后段异 "$work/试本" 1 '應鍾　前表 41，复算 43' '淮南前表 11/12，主月与所生 12/12' '淮南十一生 11/11'
change '「一」字。《宋書》脫「一」字。' '「二」字。《宋書》脫「一」字。'
check 表内校注数字独立 "$work/试本" 0 '淮南前表 12/12'
change '黃鍾之數八十一【或云八寸十分一】' '黃鍾之數八十【或云八寸十分一】'
check 前表起数独核 "$work/试本" 1 '黃鍾　前表 80，起数 81' '淮南前表 11/12'
change '無射之數四十五仲呂之數六十' '無射之數四十五仲呂之數六十仲呂之數六十'
check 前表多出一律 "$work/试本" 2 '缺读'
change '大呂之數七十六夷則之數五十一【' '夷則之數五十一大呂之數七十六【'
check 前表两律错序 "$work/试本" 2 '前表次序应见 大呂，实见 夷則'
change '茲不載。黃鍾位子，其數八十一，主十一月' '茲不載。黃鍾位子，其數八十一，主十月'
check 黄钟主月独核 "$work/试本" 1 '黃鍾　刊 十月、下生林鍾；推 11月、下生林鍾' '主月与所生 11/12'
change '為林鍾。餘數在半分以下，棄之不用。林鍾之數五十四，主六月，上生太蔟' '為林鍾。餘數在半分以下，棄之不用。林鍾之數五十四，主六月，下生太蔟'
check 下步方向冒换 "$work/试本" 1 '林鍾　刊 六月、下生太蔟；推 6月、上生太蔟' '主月与所生 11/12'
change '為仲呂。餘數在半分以下，棄之不用。仲呂之數六十，主四月，極不生' '為仲呂。餘數在半分以下，棄之不用。仲呂之數六十，主四月，上生黃鍾'
check 末律妄续 "$work/试本" 1 '仲呂　刊 四月、上生黃鍾；推 4月、極不生' '主月与所生 11/12'
check 起度原刊 "$original" 0 '商尺　同一黄钟 8/1 寸' '周尺　同一黄钟 25/2 寸' '起度自乘　100 除 8，商 12 余 4；与换尺互核，合'
change '成湯以夏尺之十二寸有半寸為尺' '成湯以夏尺之十二寸為尺'
check 商尺失半寸 "$work/试本" 1 '商尺　同一黄钟 25/3 寸，书载 16 个半寸，有差' '周尺　同一黄钟 25/2 寸，书载 25 个半寸，合'
change '乃周尺之十二寸有半寸。黃鍾無所改' '乃周尺之十二寸。黃鍾無所改'
check 周尺刊数失半寸 "$work/试本" 1 '周尺　同一黄钟 25/2 寸，书载 24 个半寸，有差' '与换尺互核，有差'
change '十寸自乘為實，八寸為法除之' '十寸自乘為實，九寸為法除之'
check 改自乘术的除法 "$work/试本" 1 '100 除 9，商 11 余 1；与换尺互核，有差'
change '成湯以夏尺之十二寸有半寸為尺' '成湯以夏尺之十二寸有餘寸為尺'
check 半寸字形缺读 "$work/试本" 2 '缺读'
check 密率原刊 "$original" 0 '新造密率　兆表 12/12，亿表 12/12，倍折正 12/12' '大呂　兆表 188774862536338699，亿表 943874312；倍折正 943874312，余 136338699/200000000'
change '三千六百三十三萬八千六百九十九' '三千六百三十三萬八千六百九十八'
check 兆率少一末位 "$work/试本" 1 '大呂　倍律兆表末位有差' '兆表 11/12，亿表 12/12，倍折正 12/12'
change '命作十億。】大呂之率九億四千三百八十七萬四千三百一十二' '命作十億。】大呂之率九億四千三百八十七萬四千三百一十三'
check 亿率多一末位 "$work/试本" 1 '大呂　正律亿表末位有差' '兆表 12/12，亿表 11/12，倍折正 11/12'
change '一千七百萬○○三千四百三十六' '一千七百萬○三千四百三十六'
check 兆表缺组尾圈 "$work/试本" 2 '林鍾　倍律兆表刊形缺读'
change '一千七百萬○○三千四百三十六' '一千七百○萬○三千四百三十六'
check 兆表圈数未变而位置错 "$work/试本" 2 '林鍾　倍律兆表刊形缺读'
change '應鍾之率十兆○五千九百四十六' '應鍾之率十兆五千九百四十六'
check 应钟缺首圈 "$work/试本" 2 '應鍾　倍律兆表刊形缺读'
check 开方原刊 "$original" 0 '句股自乘 100 + 100，刊弦幂 200 平方寸' '蕤宾·弦幂开平　尺下 24 位，舍尾有差，最近合' '南吕·由弦幂直验四次根　尺下 22 位，舍尾有差，最近合' '应钟·由弦幂直验十二次根　尺下 24 位，舍尾合，最近合' '南吕·刊平方积开平　尺下 22 位，舍尾合' '应钟·刊立方积开立　尺下 24 位，舍尾合'
change '○一六八九為實，開平方法除之' '○一六八八為實，開平方法除之'
check 开方平方积末位换字 "$work/试本" 1 '蕤宾乘句与刊平方积有差'
change '七一七五，即南呂倍律之率' '七一七四，即南呂倍律之率'
check 南吕改为直接舍尾 "$work/试本" 1 '南吕·由弦幂直验四次根　尺下 22 位，舍尾合，最近有差' '南吕·刊平方积开平　尺下 22 位，舍尾有差' '南吕乘句股与刊立方积有差'
change '六忽七一七五為實，開立方法除之' '六忽七一七五○為實，開立方法除之'
check 立方积同值多一末位 "$work/试本" 1 '南吕乘句股与刊立方积有差' '应钟·刊立方积开立　尺下 24 位，舍尾合'
change '二五為法除之，即得其次律也' '二六為法除之，即得其次律也'
check 末句除率另计 "$work/试本" 1 '末句应钟除率与所开长数异值或异位'
change '一十五厘○○二毫七百二十一絲' '一十五厘○二毫七百二十一絲'
check 立方积百位占圈缺读 "$work/试本" 2 '立方积字位缺读'
mode=--旁通
check 旁通底稿 "$original" 1 '逐步舍尾，算减刊 −1200 个末位' '林鍾　前行刊数舍尾，算减刊 +1133' '留全商 1/11、0/11；逐步取位 10/11、0/11；从前行刊数 9/11、5/11' '十二除全商的整部，算减刊 +3' '十二除全商仍有余分' '逐步舍尾的第十二除恰还一尺，余零' '旁通长数折短表　倍律兆表 12/12，正律亿表 12/12' '旁通 8802889，开方 8801689' '旁通直验十二次根　舍尾 5/12，最近 11/12' '蕤賓·旁通直验十二次根　尺下 24 位，舍尾有差，最近有差'
change '得蕤賓。】一四一四二一三五六二三七三○九五○四八八○二八八九' '得蕤賓。】一四一四二一三五六二三七三○九五○四八八○一六八九'
check 旁通影本试读 "$work/试本" 0 '逐步取位 11/11' '从前行刊数 11/11' '逐步舍尾的第十二除恰还一尺，余零' '旁通长数折短表　倍律兆表 12/12，正律亿表 12/12' '旁通 8801689，开方 8801689' '旁通直验十二次根　舍尾 5/12，最近 12/12' '蕤賓·旁通直验十二次根　尺下 24 位，舍尾有差，最近合'
change '得蕤賓。】一四一四二一三五六二三七三○九五○四八八○二八八九' '得蕤賓。】一四一四二一三五六二三七三○九五○四八八二八八九'
check 旁通缺一圈 "$work/试本" 2 '旁通数词须有整尺一位、尺下二十四位'
change '右乃仲呂倍律積算【置仲呂倍律積算進一位為實，以應鍾倍律積算為法除之，得蕤賓。' '右乃仲呂倍律積算【置仲呂倍律積算進一位為實，以應鍾倍律積算為法除之，得林鍾。'
check 旁通错接下律 "$work/试本" 2 '旁通题序缺读：应由仲呂得蕤賓'
change '○五九四六三○九四三五九二九五二六四五六一八二五' '○五九四六三○九四三五九二九五二六四五六一八二六'
check 旁通应钟末位改一 "$work/试本" 1 '應鍾　逐步舍尾，算减刊 −1 个末位' '逐步取位 9/11' '逐步舍尾的第十二除恰还一尺'
change '一八二五為法除之，即得其次律也。' '一八二六為法除之，即得其次律也。'
check 旁通只改开方末句除率 "$work/试本" 1 '黃鍾　逐步舍尾还元，算减刊 −13 个末位' '留全商 0/11、0/11；逐步取位 0/11、0/11'

# 在影本试读已经逐步全合的情况下，单改短表仍须改变总判词。
check_short() {
    perl -pe 's/○四八八○二八八九/○四八八○一六八九/ if /得蕤賓。】/' "$work/试本" > "$work/影读"
    check "$1" "$work/影读" 1 '逐步取位 11/11' "$2" "$3"
}
change '三千六百三十三萬八千六百九十九' '三千六百三十三萬八千六百九十八'
check_short 大吕兆表独差 '大呂　旁通折兆 188774862536338699，刊 188774862536338698' '倍律兆表 11/12，正律亿表 12/12'
change '命作十億。】大呂之率九億四千三百八十七萬四千三百一十二' '命作十億。】大呂之率九億四千三百八十七萬四千三百一十三'
check_short 大吕亿表独差 '折亿 943874312，刊 943874313' '倍律兆表 12/12，正律亿表 11/12'
change '一千七百萬○○三千四百三十六' '一千七百萬○三千四百三十六'
check 旁通所对兆表缺圈 "$work/试本" 2 '林鍾' '倍律兆表刊形缺读'
change '二三七三○九五○四八八○一六八九為方之斜' '二三七三○九五○五八八○一六八九為方之斜'
check_short 蕤宾开方跨一兆表末位 '开方折兆 141421356237309505，折亿 707106781' '蕤宾开方弦长折短表有差'

check_heng
check_san
check_jiu
check_qidu
check_fendu
check_pipes
check_six
check_diameters
check_cross
check_zhoujing
check_sibiao
check_liantui
check_tongchang
check_mianmi
check_fangliu
check_shiji
check_michangji
check_jilicheng
check_liulan
check_sanzutonglv
check_sifachizhi
check_chen
check_beizheng
check_jingfang
check_haobiao
check_old_three
check_shuoyu
check_zheng
check_cailv
check_caijiu
check_caibiao
check_chitu
check_diansheng
check_chuikou
check_jiuguanji
check_qinzheng
check_shierjun
check_qinzhi
check_jiangkui
check_wusheng
check_jiangou
check_caoman
check_xunying
check_huyi
check_wuxue
check_shiba
check_xiang
check_sezhi
check_shuang
check_sishi
check_guanju
check_waiwu
check_sandiao
check_geshi
check_lvzhun
check_lvzhun_directions
check_shengse
check_tingse
check_wujie
