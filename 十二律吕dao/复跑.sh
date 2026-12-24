#!/bin/sh
# 核望天原包，取到临时目录；判词由道码给出。
set -eu
here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
split_read=0
if [ "${1:-}" = --分读 ]; then
    split_read=1
    shift
fi
mode=
case "${1:-}" in
    --内四合读) mode=内四合读; shift ;;
    --半律倍正) mode=半律倍正; shift ;;
    --蔡九因) mode=蔡九因; shift ;;
    --五声倍半) mode=五声倍半; shift ;;
    --姜夔) mode=姜夔; shift ;;
    --操缦) mode=操缦; shift ;;
    --律准分向) mode=律准分向; shift ;;
    --验律准) mode=验律准; shift ;;
    --琴应同栏|--关雎琴格|--关雎琴格单验|--琴瑟互读|--七音琴|--七音琴单验|--逐印内校|--关雎逐印|--关雎逐印单验|--瑟指|--瑟指单验|--关雎和声单验|--双关对印) mode=${1#--}; shift ;;
    --四始) mode=四始; shift ;;
    --四始单验) mode=四始单验; shift ;;
    --关雎对格) mode=关雎对格; shift ;;
    --移口) mode=移口; shift ;;
    --瑟旁对栏) mode=瑟旁对栏; shift ;;
    --学造) mode=学造; shift ;;
    --辨声) mode=辨声; shift ;;
    --撮比) mode=撮比; shift ;;
    --合节对栏) mode=合节对栏; shift ;;
    --琴字对点) mode=琴字对点; shift ;;
    --十八应选题) mode=十八应选题; shift ;;
    --十八首对格) mode=十八首对格; shift ;;
    --舞学) mode=舞学; shift ;;
    --验舞学) mode=验舞学; shift ;;
    --十八首单验) mode=十八首单验; shift ;;
    --十八首) mode=十八首; shift ;;
    --验十八首) mode=验十八首; shift ;;
    --乡饮) mode=乡饮; shift ;;
    --验乡饮) mode=验乡饮; shift ;;
    --外五) mode=外五; shift ;;
    --验外五) mode=验外五; shift ;;
    --三调) mode=三调; shift ;;
    --验容黍) mode=验容黍; shift ;;
    --验嘉量) mode=验嘉量; shift ;;
    --验平衡) mode=验平衡; shift ;;
    --验审度) mode=验审度; shift ;;
    --验钱尺) mode=验钱尺; shift ;;
    --验革木) mode=验革木; shift ;;
    --验篪) mode=验篪; shift ;;
    --验蔡围) mode=验蔡围; shift ;;
    --验瑟旁|--验末简|--验笙随|--验合节|--验琴字|--验十八应|--验试竹|--验南风|--验河图|--验横笛|--验御制|--验五音谱|--验太常|--验文利|--验七品|--验律差|--验两尺) mode=${1#--}; shift ;;
    --验丝音) mode=验丝音; shift ;;
    --验金石) mode=验金石; shift ;;
    --验匏土) mode=验匏土; shift ;;
    --验竹音) mode=验竹音; shift ;;
    --验三调) mode=验三调; shift ;;
    --歌诗) mode=歌诗; shift ;;
    --验歌诗) mode=验歌诗; shift ;;
    --律准) mode=律准; shift ;;
    --笙定瑟) mode=笙定瑟; shift ;;
    --听瑟) mode=听瑟; shift ;;
    --五节) mode=五节; shift ;;
    --互易) mode=互易; shift ;;
    --寻应) mode=寻应; shift ;;
    --间勾) mode=间勾; shift ;;
    --琴指) mode=琴指; shift ;;
    --十二均) mode=十二均; shift ;;
    --正调七弦) mode=正调七弦; shift ;;
    --旧管积) mode=旧管积; shift ;;
    --吹口) mode=吹口; shift ;;
    --点笙) mode=点笙; shift ;;
    --尺图) mode=尺图; shift ;;
    --蔡短表) mode=蔡短表; shift ;;
    --蔡率) mode=蔡率; shift ;;
    --郑术) mode=郑术; shift ;;
    --朔余) mode=朔余; shift ;;
    --旧法三黍) mode=旧法三黍; shift ;;
    --斜纵毫表) mode=斜纵毫表; shift ;;
    --京房小分) mode=京房小分; shift ;;
    --生钟分) mode=生钟分; shift ;;
    --四法尺制) mode=四法尺制; shift ;;
    --三组同律) mode=三组同律; shift ;;
    --六栏立成) mode=六栏立成; shift ;;
    --积立成) mode=积立成; shift ;;
    --幂长积) mode=幂长积; shift ;;
    --实积) mode=实积; shift ;;
    --仿六术) mode=仿六术; shift ;;
    --面幂) mode=面幂; shift ;;
    --太常入格|--释奠入格|--两谱通格|--两谱互取|--四始连格|--御制连格|--关雎勘合|--关雎遮均|--琴声逐印|--琴瑟还弦|--逐印前后|--商声逐格) mode=${1#--}; shift ;;
    --律位排徽|--五音徽差|--宫角反按|--五节律距|--两徽始终|--齐撮计分|--长短合撮|--六十起毕|--五声逆查|--七栏正变|--同均五见|--蔡表排谱|--十二均子声|--四生正查|--二变补位|--变声小分|--六律再生|--变律全半|--应钟反率|--七声分位|--文利辰位|--文利生数|--文利举成|--文利逐舍|--文利过尺|--文利返校|--文利存余|--文利半格|--方圆两籥|--龠律同容|--范律围差|--鬴斛两算|--隋志盈朒|--古斛庣旁|--通考围字|--鬴差分升|--京房六十|--京房相生|--京王分刻|--京房十二|--六鼓四金|--四金补位|--小师和鼓|--两司查金|--鼓人三事|--三祭四声|--四钟定位|--三祭生声|--三祭还分|--三竹配宫|--三竹对影|--南事不生|--五经对律|--七等尾数|--文利辨位|--文利雌雄|--律准四载|--律准逆校|--律准辨尺|--四通强弱|--释奠四录|--释奠寻句|--释奠分均|--释奠反求|--释奠转谱|--释奠排宫|--释奠复见|--释奠叠字|--释奠继律|--御制横读|--御制逐声|--御制落脚|--御制寻均|--御制入格|--御制遮字|--四始新说|--四始辨声|--四始落脚|--四始入格|--四始寻均|--冷氏遮圈|--冷氏还旧|--冷氏遮题|--冷氏圈音|--冷氏互求|--太常七字|--字中有声|--神乐观笙|--五调遮题|--五调反求|--五声无定|--瑟尺毫界|--瑟尺刻律|--瑟尺对弦|--瑟尺辨格|--大衍遮数|--大衍诸率|--朔余遮月|--朔余辨法|--朔余辨法单验|--朔余积月|--朔余逐月|--淮南四引|--黄钟大数|--淮南异读|--淮南反法|--淮南反法单验|--淮南遮法|--淮南首末|--淮南传余|--立成还幂|--立成还幂单验|--立成盲算|--二尺还幂|--二尺盲算|--实积邻格|--幂传位|--幂传位单验|--幂择位|--幂反求|--中实还原|--五表|--五表单验|--五表择率|--夷则一纤|--算盘|--算盘单验|--四尺反求|--四尺对表|--归尽|--传位|--传位单验|--四法求率|--四法分段|--四法取舍|--三开|--三开单验|--还元|--试开方|--还元逐宽) mode=${1#--}; shift ;;
    --旁通) mode=旁通; shift ;;
    --连推) mode=连推; shift ;;
    --通长) mode=通长; shift ;;
    --四表) mode=四表; shift ;;
    --周径) mode=周径; shift ;;
    --瑟旁|--瑟旁单验|--末简|--末简单验|--笙随|--笙随单验|--合节|--合节单验|--琴字|--琴字单验|--十八应|--十八应单验|--试竹|--试竹单验|--南风|--南风单验|--河图|--河图单验|--横笛|--横笛单验|--御制|--御制单验|--五音谱|--五音谱单验|--太常|--太常单验|--吕览旁证|--文利|--文利单验|--尺律|--七品单验|--律差单验|--两尺单验|--蔡围|--蔡围单验|--丝音|--丝音单验|--金石|--金石单验|--匏土旁证|--埙图试比|--匏土|--匏土单验|--容黍|--容黍单验|--嘉量|--嘉量单验|--平衡|--平衡单验|--审度|--审度单验|--钱尺|--钱尺单验|--革木|--革木单验|--篪|--篪单验|--篪旁证|--竹音|--竹音单验|--异组|--异组单验) mode=${1#--}; shift ;;
    --三栏还律|--六尺辨余|--隔栏还管|--整尺还管|--六尺取位) mode=${1#--}; shift ;;
    --两引对影|--七栏验端|--七栏连推|--实积续商|--实积择余|--实积换法|--实积留尾|--实积双表|--实积传位|--七栏反率|--七栏辨位|--七栏求商|--唐志三积|--四器存亡|--法马全配|--法马缺档|--法马倒验|--法马还准|--斤两通铢|--择黍入式|--有奇还龠|--四器相参|--九十黍辨) mode=${1#--}; shift ;;
    --立成验端|--琴栏倒题|--琴栏揭题|--琴谱两本|--瑟谱辨距|--或问撤窗|--还率端点|--幂法揭书|--幂法验端|--短幂同法|--长幂同法|--径幂合表|--八音造次|--典同数度|--卦候八音|--钟律取分|--倍半量钟|--乐悬左右|--朔应八声|--范议分器|--宋磬轻重|--宋磬试格|--宋磬还界|--宋磬两等|--范磬损益|--七量整幂|--七量验格|--幂差四读|--立成寻格|--立成还率|--七栏逐句|--或问辨名|--六经策长|--百名分书|--一简容字|--舂牍收合|--舂牍取点|--舂牍寻带|--舂牍反尺|--舂牍择位|--舂牍带位|--舂牍掌地|--舂牍两尺|--木音辨位|--柷式读尺|--敔式读尺|--敔背数齿|--堂上六器|--两磬图孔|--特编取尺|--磬氏辨字|--磬声去厚长|--宋磬递厚|--鼓腹两解|--三鼓图读|--钟枚分区|--钟遂辨厚|--设旋取位|--管表辨进|--管表揭题|--管表省位|--管表辨圈|--管表追圈|--管表补圈|--环田寻率|--环田同管|--环田补阙|--环田定四|--环田揭表|--九分辨围|--九十验余|--京房微界|--九因寻母|--九因还率|--九因省位|--九因进位|--九因定止|--九因对句|--三毫寻席|--三毫互推|--三毫取舍|--三毫辨法|--三毫追纤|--立成返尺|--立成定率|--传商择余|--首推省位|--旁通邻率|--旁通回推|--旁通首推|--首推立成|--四法续商|--四法半格|--半律两余|--倍表直传|--姑洗一位|--四法逐宽|--四法换率|--夷则四来|--夷则四数|--舞礼引注|--舞礼分数|--翟羽两说|--羽籥三引|--乐悬舞佾|--八音递增) mode=${1#--}; shift ;;
    --大泉异尺|--蔡李还尺|--蔡李隔律|--隔律反求|--仲吕余差|--朱表旁校) mode=${1#--}; shift ;;
    --同管) mode=同管; shift ;;
    --六尺径) mode=六尺径; shift ;;
    --六尺) mode=六尺; shift ;;
    --管长) mode=管长; shift ;;
    --分度) mode=分度; shift ;;
    --起度) mode=起度; shift ;;
    --九因) mode=九因; shift ;;
    --三黍) mode=三黍; shift ;;
    --横黍) mode=横黍; shift ;;
esac
max_args=1
case "$mode" in 鼓人三事|三祭四声|四钟定位|三祭生声|三祭还分|三竹配宫|三竹对影|隋志盈朒|古斛庣旁|鬴斛两算|通考围字|鬴差分升|五经对律|七等尾数|八音造次|卦候八音) max_args=3 ;; 两引对影|唐志三积|四器存亡|典同数度|倍半量钟) max_args=2 ;; 舂牍取点|舂牍寻带|舂牍反尺|舂牍择位|六鼓四金|四金补位|小师和鼓|两司查金|南事不生|范议分器|范磬损益|或问辨名|六经策长|百名分书|一简容字|舂牍掌地) max_args=4 ;; 宋磬轻重|宋磬试格|宋磬还界|宋磬两等|幂法揭书|幂法验端|舂牍收合|舂牍带位|舂牍两尺|木音辨位|柷式读尺|敔式读尺|敔背数齿|堂上六器|两磬图孔|特编取尺|磬氏辨字|磬声去厚长|鼓腹两解|三鼓图读|钟枚分区|瑟谱辨距) max_args=3 ;; 宋磬递厚|设旋取位|琴栏倒题|九分辨围|立成验端) max_args=2 ;; 释奠入格|关雎勘合) max_args=5 ;; 关雎遮均) max_args=2 ;; 钟遂辨厚|琴栏揭题|琴谱两本|太常入格|琴声逐印|琴瑟还弦|逐印前后|商声逐格) max_args=4 ;; 律位排徽|五音徽差|宫角反按|五节律距|两徽始终|长短合撮) max_args=2 ;; 齐撮计分|六十起毕|五声逆查|蔡表排谱|七栏正变|七声分位) max_args=3 ;; 十二均子声|四生正查|同均五见|二变补位|变声小分|六律再生|变律全半|应钟反率|文利辰位|文利生数|文利举成|文利逐舍|文利过尺|文利返校|文利存余|文利半格|方圆两籥|龠律同容|范律围差|京房六十|京房相生|京王分刻|京房十二|文利辨位|文利雌雄|四通强弱) max_args=2 ;; 律准四载|释奠四录|释奠寻句|释奠分均|释奠反求|释奠转谱|释奠排宫|释奠复见) max_args=3 ;; 释奠叠字|释奠继律|御制逐声|御制寻均) max_args=2 ;; 御制横读|御制落脚|御制入格|御制遮字|四始新说|四始辨声|四始落脚|四始入格|四始寻均|两谱通格|两谱互取|四始连格|御制连格) max_args=3 ;; 冷氏还旧|冷氏遮题) max_args=1 ;; 冷氏圈音|冷氏互求) max_args=3 ;; 冷氏遮圈|太常七字|字中有声|神乐观笙|五调遮题|五调反求|五声无定|瑟尺辨格|朔余辨法|朔余辨法单验|朔余积月|朔余逐月) max_args=2 ;; 大衍诸率|淮南四引) max_args=3 ;; 黄钟大数|淮南异读) max_args=2 ;; 瑟旁对栏) max_args=7 ;; 瑟指单验) max_args=2 ;; 合节对栏|琴应同栏|关雎琴格|关雎琴格单验|七音琴|七音琴单验|逐印内校|关雎逐印|关雎逐印单验|瑟指|四始|四始单验) max_args=4 ;; 琴瑟互读|双关对印|关雎和声单验|辨声|学造|舞学|琴字对点|关雎对格) max_args=3 ;; 撮比|金石|金石单验|瑟旁|瑟旁单验|末简|末简单验|笙随|笙随单验|合节|合节单验|琴字|琴字单验|十八应|十八应单验|试竹|试竹单验|南风|南风单验|河图|河图单验|横笛|横笛单验|御制|御制单验|五音谱|五音谱单验|太常|太常单验|吕览旁证|尺律|七品单验|律差单验|蔡围|蔡围单验|丝音|丝音单验|匏土旁证|埙图试比|匏土|匏土单验|篪旁证|竹音|竹音单验|十八应选题|十八首对格|尺图|律准|十八首|十八首单验|乡饮|外五|三调|歌诗|五节|互易|十二均|姜夔|五声倍半|操缦) max_args=2 ;; esac
if [ "$#" -gt "$max_args" ]; then echo '用法：复跑.sh [--分读] [--内四合读|--旁通|--横黍|--三黍|--九因|--起度|--分度|--管长|--六尺|--六尺径|--立成验端|--琴栏倒题|--琴栏揭题|--琴谱两本|--瑟谱辨距|--或问撤窗|--还率端点|--幂法揭书|--幂法验端|--短幂同法|--长幂同法|--径幂合表|--八音造次|--典同数度|--卦候八音|--钟律取分|--倍半量钟|--乐悬左右|--朔应八声|--范议分器|--宋磬轻重|--宋磬试格|--宋磬还界|--宋磬两等|--范磬损益|--七量整幂|--七量验格|--幂差四读|--立成寻格|--立成还率|--七栏逐句|--或问辨名|--六经策长|--百名分书|--一简容字|--舂牍收合|--舂牍取点 [国图原嵌 [哈佛原嵌 [国图简带逐点 [简带逐点]]]] 或 --舂牍寻带|--舂牍反尺|--舂牍择位 [底稿 [图注 [国图简带逐点 [简带逐点]]]] 或 --舂牍带位|--舂牍掌地|--舂牍两尺|--木音辨位|--柷式读尺|--敔式读尺|--敔背数齿|--堂上六器|--两磬图孔|--特编取尺|--磬氏辨字|--磬声去厚长|--宋磬递厚|--鼓腹两解|--三鼓图读|--钟枚分区|--钟遂辨厚|--设旋取位|--管表辨进|--管表揭题|--管表省位|--管表辨圈|--管表追圈|--管表补圈|--环田寻率|--环田同管|--环田补阙|--环田定四|--环田揭表|--九分辨围|--九十验余|--京房微界|--九因寻母|--九因还率|--九因省位|--九因进位|--九因定止|--九因对句|--三毫寻席|--三毫互推|--三毫取舍|--三毫辨法|--三毫追纤|--立成返尺|--立成定率|--传商择余|--首推省位|--旁通邻率|--旁通回推|--旁通首推|--首推立成|--四法续商|--四法半格|--半律两余|--倍表直传|--姑洗一位|--四法逐宽|--四法换率|--夷则四来|--夷则四数|--舞礼引注|--舞礼分数|--翟羽两说|--羽籥三引|--乐悬舞佾|--八音递增|--大泉异尺|--蔡李还尺|--蔡李隔律|--隔律反求|--仲吕余差|--朱表旁校|--同管|--法马全配|--法马缺档|--法马倒验|--法马还准|--斤两通铢|--择黍入式|--有奇还龠|--四器相参|--九十黍辨|--三栏还律|--六尺辨余|--隔栏还管|--整尺还管|--六尺取位|--容黍|--容黍单验|--嘉量|--嘉量单验|--平衡|--平衡单验|--审度|--审度单验|--钱尺|--钱尺单验|--革木|--革木单验|--篪|--篪单验|--异组|--异组单验|--周径|--面幂|--仿六术|--实积|--幂长积|--积立成|--六栏立成|--三组同律|--半律倍正|--蔡九因|--点笙|--操缦|--十八首|--乡饮|--外五|--三调|--歌诗|--律准|--律准分向|--笙定瑟|--听瑟|--五节|--互易|--寻应|--间勾|--琴指|--正调七弦|--旧管积|--吹口|--蔡短表|--蔡率|--郑术|--朔余|--旧法三黍|--斜纵毫表|--京房小分|--生钟分|--四法尺制|--通长|--四表|--连推] [底稿路径] 或 复跑.sh --舞学 [底稿路径 [对读路径 [三页影录路径]]] 或 复跑.sh --笙随|--笙随单验 [底稿 [笙随试记]] 或 复跑.sh --末简|--末简单验 [底稿 [舂牍末简影录]] 或 复跑.sh --瑟旁|--瑟旁单验 [底稿 [关雎瑟旁复量]] 或 复跑.sh --合节|--合节单验 [底稿 [操缦合节影录]] 或 复跑.sh --琴字|--琴字单验 [底稿 [十八首逐字影录]] 或 复跑.sh --十八应|--十八应单验 [底稿 [十八应合读]] 或 复跑.sh --试竹|--试竹单验 [底稿 [试竹旁证]] 或 复跑.sh --南风|--南风单验 [底稿 [南风两格影录]] 或 复跑.sh --河图|--河图单验 [底稿 [河图五方]] 或 复跑.sh --横笛|--横笛单验 [底稿 [七始笛谱]] 或 复跑.sh --御制|--御制单验 [底稿 [御制释奠]] 或 复跑.sh --五音谱|--五音谱单验 [底稿 [五音谱类]] 或 复跑.sh --太常|--太常单验 [底稿 [太常四谱]] 或 复跑.sh --吕览旁证 [底稿 [吕览原句]] 或 复跑.sh --文利|--文利单验 [底稿] 或 复跑.sh --尺律|--七品单验|--律差单验 [底稿 [外一尺律旁证]] 或 复跑.sh --两尺单验 [底稿] 或 复跑.sh --蔡围|--蔡围单验 [底稿 [律吕新书围径]] 或 复跑.sh --丝音|--丝音单验 [底稿 [尔雅瑟制]] 或 复跑.sh --金石|--金石单验 [底稿 [钟制影录]] 或 复跑.sh --匏土旁证 [底稿 [匏土引文]] 或 复跑.sh --埙图试比|--匏土|--匏土单验 [底稿 [笙竽埙影录]] 或 复跑.sh --篪旁证 [底稿 [篪三引]] 或 复跑.sh --竹音|--竹音单验 [底稿 [箫籥笛引文]] 或 复跑.sh --琴应同栏 [底稿 [琴格 [瑟逐印 [题圈]]]] 或 复跑.sh --关雎琴格|--关雎琴格单验 [底稿 [琴图及琴栏 [琴格 [题圈]]]] 或 复跑.sh --琴瑟互读 [底稿 [琴图及琴栏 [逐印]]] 或 复跑.sh --七音琴|--七音琴单验 [底稿 [琴图及琴栏 [和位 [题圈]]]] 或 复跑.sh --逐印内校 [底稿 [逐印 [首二字 [合读]]]] 或 复跑.sh --关雎逐印|--关雎逐印单验 [底稿 [逐印 [合读 [题圈]]]] 或 复跑.sh --瑟指 [底稿 [瑟指对读 [关雎和位 [关雎逐格]]]] 或 --瑟指单验 [底稿 [瑟指对读]] 或 --关雎和声单验 [底稿 [关雎和位 [关雎逐格]]] 或 --双关对印 [底稿 [关雎首二字 [关雎和位]]] 或 复跑.sh --四始|--四始单验 [底稿 [外五对读 [续谱 [关雎逐格]]]] 或 复跑.sh --关雎对格 [谱位表路径 [对读路径 [底稿路径]]] 或 复跑.sh --移口 [底稿] 或 复跑.sh --大衍遮数 [本句] 或 复跑.sh --大衍诸率 [底稿 [本句 [三书]]] 或 复跑.sh --十二均子声|--四生正查 [底稿 [典志旋均]] 或 复跑.sh --关雎勘合 [底稿 [逐印复读回单 [遮均回单 [琴声逐印回单 [前后回单]]]]] 或 复跑.sh --关雎遮均 [底稿 [逐印]] 或 复跑.sh --琴声逐印|--琴瑟还弦|--商声逐格 [底稿 [逐印 [琴格 [七音琴]]]] 或 复跑.sh --逐印前后 [底稿 [逐印 [初录 [辨字]]]] 或 复跑.sh --律位排徽|--五音徽差|--宫角反按|--五节律距|--两徽始终 [底稿 [琴徽折算]] 或 复跑.sh --齐撮计分 [底稿 [十八首逐字影录 [十八首旁点影录]]] 或 复跑.sh --长短合撮 [底稿 [十八首逐字影录]] 或 复跑.sh --六十起毕|--蔡表排谱 [底稿 [蔡氏六十调 [南风影录]]] 或 复跑.sh --五声逆查 [底稿 [典志五声 [南风影录]]] 或 复跑.sh --七栏正变 [底稿 [蔡氏六十调 [七音琴]]] 或 复跑.sh --同均五见 [底稿 [蔡氏六十调]] 或 复跑.sh --二变补位|--变声小分|--六律再生|--变律全半|--应钟反率 [底稿 [蔡氏变声变律]] 或 复跑.sh --七声分位 [底稿 [蔡氏变声变律 [七音琴]]] 或 复跑.sh --文利辰位|--文利生数|--文利举成|--文利逐舍|--文利过尺|--文利返校|--文利存余|--文利半格|--京房六十|--京房相生|--京王分刻|--京房十二 [底稿 [京房六十录]] 或 --方圆两籥|--龠律同容|--范律围差 [底稿 [宋史律龠录]] 或 --通考围字 [底稿 [宋史律龠录 [通考范镇录]]] 或 --鬴差分升 [底稿 [注疏鬴录 [音义嘉量录]]] 或 --隋志盈朒|--古斛庣旁 [底稿 [隋志圆率录 [音义圆率录]]] 或 --鬴斛两算 [底稿 [宋史律龠录 [汉志度量录]]] 或 --六鼓四金|--四金补位|--小师和鼓 [底稿 [周礼三职 [注疏三职 [鼓金影录]]]] 或 --两司查金 [底稿 [周礼三职 [注疏三职 [周礼两司]]]] 或 --鼓人三事|--三祭四声 [底稿 [周礼三职 [注疏三职]]] 或 --两引对影|--七栏验端|--七栏连推|--实积续商|--实积择余|--实积换法|--实积留尾|--实积双表|--实积传位|--七栏反率|--七栏辨位|--七栏求商|--唐志三积|--四器存亡 [底稿 [原引]] 或 --四钟定位|--三祭生声|--三祭还分|--三竹配宫 [底稿 [四钟周礼 [四钟注疏]]] 或 --三竹对影 [底稿 [四钟周礼 [三竹影录]]] 或 --南事不生 [底稿 [京房六十录 [五经算术六十录 [甄鸾按南事]]]] 或 --五经对律|--七等尾数 [底稿 [京房六十录 [五经算术六十录]]] 或 --文利辨位|--文利雌雄 [底稿 [文利三页]] 或 复跑.sh --律准四载 [底稿 [两载 [册府]]] 或 复跑.sh --律准辨尺 [底稿] 或 复跑.sh --律准逆校 [底稿] 或 复跑.sh --四通强弱 [底稿 [四通三录]] 或 复跑.sh --释奠四录|--释奠寻句|--释奠分均|--释奠反求|--释奠转谱|--释奠排宫 [底稿 [御制释奠 [释奠四录]]] 或 复跑.sh --释奠继律 [底稿 [御制释奠]] 或 复跑.sh --释奠复见 [底稿 [太常四谱 [御制释奠]]] 或 复跑.sh --释奠叠字 [底稿 [太常四谱]] 或 复跑.sh --御制逐声|--御制寻均 [底稿 [御制释奠]] 或 复跑.sh --御制横读 [底稿 [御制释奠 [横录]]] 或 复跑.sh --御制落脚|--御制入格|--御制遮字|--御制连格 [底稿 [御制释奠 [五音谱类]]] 或 复跑.sh --四始新说 [底稿 [四始续谱 [新说录]]] 或 复跑.sh --太常入格 [底稿 [太常四谱 [五音谱类 [外五对读]]]] 或 复跑.sh --释奠入格 [底稿 [御制释奠 [五音谱类 [外五对读 [释奠四录]]]]] 或 复跑.sh --两谱通格|--两谱互取 [底稿 [五音谱类 [外五对读]]] 或 复跑.sh --四始连格|--四始辨声|--四始落脚|--四始入格|--四始寻均 [底稿 [外五对读 [四始续谱]]] 或 复跑.sh --冷氏还旧 三谱录文 或 复跑.sh --冷氏遮题 [圈录] 或 复跑.sh --冷氏遮圈 [底稿 [旧谱]] 或 复跑.sh --冷氏圈音|--冷氏互求 [底稿 [旧谱 [圈录]]] 或 复跑.sh --太常七字|--字中有声|--神乐观笙|--五调遮题|--五调反求 [底稿 [太常四谱]] 或 复跑.sh --五声无定 [底稿 [琴图录文]] 或 复跑.sh --瑟尺毫界|--瑟尺刻律|--瑟尺对弦 [底稿] 或 复跑.sh --瑟尺辨格 [底稿 [试读]] 或 复跑.sh --朔余遮月 [旁引] 或 复跑.sh --朔余辨法|--朔余辨法单验|--朔余积月|--朔余逐月 [底稿 [朔余三书]] 或 复跑.sh --淮南四引 [底稿 [四引 [影录]]] 或 复跑.sh --黄钟大数 [底稿 [四引]] 或 复跑.sh --淮南异读 [底稿 [第86页上层影录]] 或 复跑.sh --淮南反法|--淮南反法单验|--淮南遮法|--淮南首末|--淮南传余 [底稿] 或 复跑.sh --立成还幂|--立成还幂单验|--立成盲算|--二尺还幂|--二尺盲算|--实积邻格 [底稿] 或 复跑.sh --幂传位|--幂传位单验|--幂择位|--幂反求|--中实还原 [底稿] 或 复跑.sh --五表|--五表单验|--五表择率|--夷则一纤 [底稿] 或 复跑.sh --算盘|--算盘单验|--四尺反求|--四尺对表|--归尽 [底稿] 或 复跑.sh --传位|--传位单验|--四法求率|--四法分段|--四法取舍 [底稿] 或 复跑.sh --三开|--三开单验|--还元 [底稿] 或 复跑.sh --试开方|--还元逐宽 或 复跑.sh --瑟旁对栏 [底稿 [复量 [初量 [琴格 [逐印 [合节对栏影录 [逐格表]]]]]]] 或 复跑.sh --学造 [底稿 [舂牍末简影录 [学造次第影录]]] 或 复跑.sh --辨声 [底稿 [合乐辨声影录 [十八首逐字影录]]] 或 复跑.sh --撮比 [底稿 [十八首逐字影录]] 或 复跑.sh --合节对栏 [合节回单 [对栏影录 [琴格 [瑟印]]]] 或 复跑.sh --琴字对点 [底稿 [旁点影录 [琴字回单]]] 或 复跑.sh --十八应选题 [寻应回单 [十八题]] 或 复跑.sh --十八首对格 谱位表路径 [道码回单路径] 或 复跑.sh --十八首|--十八首单验 [底稿路径 [五页影录路径]] 或 复跑.sh --乡饮 [底稿路径 [对读路径]] 或 复跑.sh --外五 [底稿路径 [对读路径]] 或 复跑.sh --三调 [底稿路径 [三载录文路径]] 或 复跑.sh --歌诗 [底稿路径 [九段录文路径]] 或 复跑.sh --律准 [底稿路径 [两载录文路径]] 或 复跑.sh --五节 [底稿路径 [定徽影录路径]] 或 复跑.sh --互易 [底稿路径 [琴图录文路径]] 或 复跑.sh --操缦 [底稿路径 [影谱录文路径]] 或 复跑.sh --五声倍半 [底稿路径 [五声摘句路径]] 或 复跑.sh --姜夔 [底稿路径 [引句与定徽录文路径]] 或 复跑.sh --尺图 [底稿路径 [取样路径]] 或 复跑.sh --十二均 [底稿路径 [琴图录文路径]] 或 复跑.sh --验舍余|--验径界|--验尘界|--验连推界|--验仿界|--验同律界' >&2; exit 2; fi
if [ "$mode" = 琴应同栏 ] || [ "$mode" = 关雎琴格 ] || [ "$mode" = 关雎琴格单验 ] || [ "$mode" = 琴瑟互读 ] || [ "$mode" = 七音琴 ] || [ "$mode" = 七音琴单验 ] || [ "$mode" = 逐印内校 ] || [ "$mode" = 关雎逐印 ] || [ "$mode" = 关雎逐印单验 ] || [ "$mode" = 瑟指 ] || [ "$mode" = 瑟指单验 ] || [ "$mode" = 关雎和声单验 ] || [ "$mode" = 双关对印 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/../影本旁证/瑟指对读.txt"}
    pages=${3:-"$here/../影本旁证/关雎和位.txt"}
    chart=${4:-"$here/验例/关雎逐格.tsv"}
    if [ "$mode" = 琴应同栏 ]; then
        sample=${2:-"$here/../影本旁证/关雎琴格.txt"}
        pages=${3:-"$here/../影本旁证/关雎逐印.txt"}
    elif [ "$mode" = 关雎琴格 ] || [ "$mode" = 关雎琴格单验 ]; then
        sample=${2:-"$here/../影本旁证/七音琴.txt"}
        pages=${3:-"$here/../影本旁证/关雎琴格.txt"}
    elif [ "$mode" = 琴瑟互读 ]; then
        sample=${2:-"$here/../影本旁证/七音琴.txt"}
        pages=${3:-"$here/../影本旁证/关雎逐印.txt"}
    elif [ "$mode" = 七音琴 ] || [ "$mode" = 七音琴单验 ]; then
        sample=${2:-"$here/../影本旁证/七音琴.txt"}
    elif [ "$mode" = 逐印内校 ]; then
        sample=${2:-"$here/../影本旁证/关雎逐印.txt"}
        pages=${3:-"$here/../影本旁证/关雎首二字.txt"}
        chart=${4:-"$here/../影本旁证/关雎和位.txt"}
    elif [ "$mode" = 关雎逐印 ] || [ "$mode" = 关雎逐印单验 ]; then
        sample=${2:-"$here/../影本旁证/关雎逐印.txt"}
    elif [ "$mode" = 双关对印 ]; then
        sample=${2:-"$here/../影本旁证/关雎首二字.txt"}
    elif [ "$mode" = 关雎和声单验 ]; then
        pages=${2:-"$here/../影本旁证/关雎和位.txt"}
        chart=${3:-"$here/验例/关雎逐格.tsv"}
    fi
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$pages" in /*) ;; *) pages="$PWD/$pages" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$mode" in
        琴应同栏|关雎琴格|关雎琴格单验|七音琴|七音琴单验|逐印内校|关雎逐印|关雎逐印单验|瑟指) set -- "$book" "$sample" "$pages" "$chart" ;;
        瑟指单验) set -- "$book" "$sample" ;;
        琴瑟互读|双关对印) set -- "$book" "$sample" "$pages" ;;
        关雎和声单验) set -- "$book" "$pages" "$chart" ;;
    esac
    for part do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    if [ "$mode" = 关雎琴格 ] || [ "$mode" = 七音琴 ] || [ "$mode" = 关雎逐印 ] || [ "$mode" = 瑟指 ]; then
        set -- "$here/十二律吕.dao" "$book" "$mode" "$sample" "$pages" "$chart"
    else
        set -- "$here/验例/$mode.dao" "$@"
    fi
elif [ "$mode" = 四始 ] || [ "$mode" = 四始单验 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/../影本旁证/外五对读.txt"}
    pages=${3:-"$here/../影本旁证/四始续谱.txt"}
    chart=${4:-"$here/验例/关雎逐格.tsv"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$pages" in /*) ;; *) pages="$PWD/$pages" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    for part in "$book" "$sample" "$pages" "$chart"; do
        test -f "$part" && test -r "$part" || { echo "四始缺件 $part" >&2; exit 2; }
    done
    if [ "$mode" = 四始 ]; then
        set -- "$here/十二律吕.dao" "$book" "$mode" "$sample" "$pages" "$chart"
    else
        set -- "$here/验例/四始单验.dao" "$book" "$sample" "$pages" "$chart"
    fi
elif [ "$mode" = 关雎对格 ]; then
    chart=${1:-"$here/验例/关雎逐格.tsv"}
    sample=${2:-"$here/../影本旁证/外五对读.txt"}
    book=${3:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    for part in "$chart" "$sample" "$book"; do
        test -f "$part" && test -r "$part" || { echo "关雎对格缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/关雎对格.dao" "$chart" "$sample" "$book"
elif [ "$mode" = 试开方 ] || [ "$mode" = 还元逐宽 ]; then
    test "$#" -eq 0 || { echo '此验例不取外参' >&2; exit 2; }
    set -- "$here/验例/$mode.dao"
elif [ "$mode" = 太常入格 ] || [ "$mode" = 释奠入格 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    chart=${2:-"$here/../影本旁证/太常四谱.txt"}
    if [ "$mode" = 释奠入格 ]; then chart=${2:-"$here/../影本旁证/御制释奠.txt"}; fi
    notes=${3:-"$here/../影本旁证/五音谱类.txt"}
    tab=${4:-"$here/../影本旁证/外五对读.txt"}
    rec=${5:-"$here/验例/释奠四录.txt"}
    set -- "$book" "$chart" "$notes" "$tab"
    if [ "$mode" = 释奠入格 ]; then set -- "$@" "$rec"; fi
    for part do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 关雎勘合 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    old=${2:-"$here/验例/逐印复读回单.txt"}
    mask=${3:-"$here/验例/关雎遮均回单.txt"}
    qin=${4:-"$here/验例/琴声逐印回单.txt"}
    changes=${5:-"$here/验例/逐印前后回单.txt"}
    set -- "$here/验例/$mode.dao"
    for part in "$book" "$old" "$mask" "$qin" "$changes"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
elif [ "$mode" = 关雎遮均 ] || [ "$mode" = 琴声逐印 ] || [ "$mode" = 琴瑟还弦 ] || [ "$mode" = 逐印前后 ] || [ "$mode" = 商声逐格 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    glyph=${2:-"$here/../影本旁证/关雎逐印.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$glyph" in /*) ;; *) glyph="$PWD/$glyph" ;; esac
    if [ "$mode" = 关雎遮均 ]; then
        set -- "$book" "$glyph"
    else
        if [ "$mode" = 逐印前后 ]; then
            first=${3:-"$here/验例/关雎逐印初录.txt"}
            second=${4:-"$here/验例/关雎逐印辨字.tsv"}
        else
            first=${3:-"$here/../影本旁证/关雎琴格.txt"}
            second=${4:-"$here/../影本旁证/七音琴.txt"}
        fi
        case "$first" in /*) ;; *) first="$PWD/$first" ;; esac
        case "$second" in /*) ;; *) second="$PWD/$second" ;; esac
        set -- "$book" "$glyph" "$first" "$second"
    fi
    for part do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 立成验端 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/立成定率影读回单.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample"; do
        test -f "$part" && test -r "$part" || { echo "缺读 $part" >&2; exit 2; }
    done
    set -- "$here/验例/立成验端.dao" "$book" "$sample"
elif [ "$mode" = 九分辨围 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/环田第三十四页.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for p in "$book" "$sample"; do
        test -f "$p" && test -r "$p" || { echo "缺读 $p" >&2; exit 2; }
    done
    set -- "$here/验例/九分辨围.dao" "$book" "$sample"
elif [ "$mode" = 幂法揭书 ] || [ "$mode" = 幂法验端 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    short=${2:-"$here/验例/短幂同法回单.txt"}
    long=${3:-"$here/验例/长幂同法回单.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$short" in /*) ;; *) short="$PWD/$short" ;; esac
    case "$long" in /*) ;; *) long="$PWD/$long" ;; esac
    for p in "$book" "$short" "$long"; do
        test -f "$p" && test -r "$p" || { echo "缺读 $p" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$short" "$long"
elif [ "$mode" = 还率端点 ]; then
    set -- "$here/验例/还率端点.dao"
elif [ "$mode" = 八音造次 ] || [ "$mode" = 典同数度 ] || [ "$mode" = 卦候八音 ] || [ "$mode" = 钟律取分 ] || [ "$mode" = 倍半量钟 ]; then
    side="$here/../影本旁证/八音三序"
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$mode" in
        八音造次) set -- "$book" "${2:-$side/周礼两条.txt}" "${3:-$side/汉志八音.txt}" ;;
        典同数度) set -- "$book" "${2:-$side/周礼两条.txt}" ;;
        卦候八音) set -- "$book" "${2:-$side/乐书三条.txt}" "${3:-$side/说卦一节.txt}" ;;
        钟律取分) set -- "$book" ;;
        倍半量钟) set -- "$book" "${2:-$side/注疏倍半.txt}" ;;
    esac
    for part in "$@"; do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 范议分器 ] || [ "$mode" = 宋磬轻重 ] || [ "$mode" = 宋磬试格 ] || [ "$mode" = 宋磬还界 ] || [ "$mode" = 宋磬两等 ] || [ "$mode" = 范磬损益 ]; then
    side="$here/../影本旁证/宋磬旁读"
    if [ "$mode" = 范议分器 ];then
        set -- "${1:-$here/../文本底稿/乐律全书·律吕精义.md}" "${2:-$here/验例/范议史录.txt}" "${3:-$here/验例/范议考录.txt}" "${4:-$here/验例/范议影录.txt}"
    else
        set -- "${1:-$here/../文本底稿/乐律全书·律吕精义.md}" "${2:-$side/宋史两段.txt}" "${3:-$side/通考一段.txt}" "${4:-$here/../影本旁证/石音两本/周禮注疏磬句.txt}"
        if [ "$mode" != 范磬损益 ];then set -- "$1" "$2" "$3";fi
    fi
    for part in "$@"; do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 乐悬左右 ] || [ "$mode" = 朔应八声 ] || [ "$mode" = 七量整幂 ] || [ "$mode" = 七量验格 ] || [ "$mode" = 幂差四读 ] || [ "$mode" = 径幂合表 ] || [ "$mode" = 短幂同法 ] || [ "$mode" = 长幂同法 ] || [ "$mode" = 立成寻格 ] || [ "$mode" = 立成还率 ] || [ "$mode" = 七栏逐句 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    test -f "$book" && test -r "$book" || { echo "缺读 $book" >&2; exit 2; }
    set -- "$here/验例/$mode.dao" "$book"
elif [ "$mode" = 或问撤窗 ]; then
    sample=${1:-"$here/../影本旁证/或问两本/字点.txt"}
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    test -f "$sample" && test -r "$sample" || { echo "或问撤窗 缺件 $sample" >&2; exit 2; }
    set -- "$here/验例/或问撤窗.dao" "$sample"
elif [ "$mode" = 或问辨名 ] || [ "$mode" = 六经策长 ] || [ "$mode" = 百名分书 ] || [ "$mode" = 一简容字 ]; then
    side="$here/../影本旁证/或问两本"
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$mode" in
        或问辨名) set -- "$book" "${2:-$side/字点.txt}" "${3:-$here/../影本旁证/舂牍末简影录.txt}" "${4:-$here/../影本旁证/学造次第影录.txt}" ;;
        一简容字) set -- "$book" "${2:-$side/第五答.txt}" "${3:-$side/仪礼策句.txt}" "${4:-$here/../影本旁证/舂牍末简影录.txt}" ;;
        *) set -- "$book" "${2:-$side/第五答.txt}" "${3:-$side/仪礼策句.txt}" "${4:-$side/左传策句.txt}" ;;
    esac
    for part in "$@"; do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 舂牍取点 ]; then
    side="$here/../影本旁证"
    set -- "${1:-$side/舂牍两本/国图420原嵌.jpg}" "${2:-$side/哈佛本第七册/083原嵌.jpg}" "${3:-$here/验例/国图简带逐点.txt}" "${4:-$side/舂牍两本/简带逐点.txt}"
    for part in "$@"; do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
elif [ "$mode" = 舂牍收合 ] || [ "$mode" = 舂牍带位 ] || [ "$mode" = 舂牍掌地 ] || [ "$mode" = 舂牍两尺 ] || [ "$mode" = 舂牍寻带 ] || [ "$mode" = 舂牍反尺 ] || [ "$mode" = 舂牍择位 ]; then
    side="$here/../影本旁证/舂牍两本"
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$mode" in
        舂牍收合) set -- "$book" "${2:-$side/收合录.txt}" "${3:-$here/../影本旁证/舂牍末简影录.txt}" ;;
        舂牍带位) set -- "$book" "${2:-$side/图下注.txt}" "${3:-$side/简带逐点.txt}" ;;
        舂牍寻带|舂牍反尺|舂牍择位) set -- "$book" "${2:-$side/图下注.txt}" "${3:-$here/验例/国图简带逐点.txt}" "${4:-$side/简带逐点.txt}" ;;
        舂牍掌地) set -- "$book" "${2:-$side/图下注.txt}" "${3:-$side/笙师经注疏.txt}" "${4:-$side/考证录.txt}" ;;
        舂牍两尺) set -- "$book" "${2:-$side/考证录.txt}" "${3:-$side/笙师经注疏.txt}" ;;
    esac
    for part in "$@"; do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 木音辨位 ] || [ "$mode" = 柷式读尺 ] || [ "$mode" = 敔式读尺 ] || [ "$mode" = 敔背数齿 ] || [ "$mode" = 堂上六器 ]; then
    side="$here/../影本旁证/木音两本"
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$mode" in
        木音辨位) set -- "$book" "${2:-$side/木音方位.txt}" "${3:-$side/本义八方.txt}" ;;
        柷式读尺) set -- "$book" "${2:-$side/柷小样.txt}" "${3:-$side/尔雅鼓句.txt}" ;;
        敔式读尺) set -- "$book" "${2:-$side/敔小样.txt}" "${3:-$side/尔雅鼓句.txt}" ;;
        敔背数齿) set -- "$book" "${2:-$side/敔背逐点.txt}" "${3:-$side/敔小样.txt}" ;;
        堂上六器) set -- "$book" "${2:-$side/堂上两读.txt}" "${3:-$side/十二器.txt}" ;;
    esac
    for part in "$@"; do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 两磬图孔 ] || [ "$mode" = 特编取尺 ] || [ "$mode" = 磬氏辨字 ] || [ "$mode" = 磬声去厚长 ] || [ "$mode" = 宋磬递厚 ]; then
    side="$here/../影本旁证/石音两本"
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$mode" in
        两磬图孔) set -- "$book" "${2:-$side/磬式图说.txt}" "${3:-$side/磬图十二数.txt}" ;;
        特编取尺) set -- "$book" "${2:-$side/磬式图说.txt}" "${3:-$side/特编图说.txt}" "$side/磬图十二数.txt" ;;
        磬氏辨字) set -- "$book" "${2:-$side/周礼磬句.txt}" "${3:-$side/周禮注疏磬句.txt}" ;;
        磬声去厚长) set -- "$book" "${2:-$side/磬声图说.txt}" "${3:-$side/周禮注疏磬句.txt}" ;;
        宋磬递厚) set -- "$book" "${2:-$side/宋磬两端.txt}" ;;
    esac
    for part in "$@"; do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 鼓腹两解 ] || [ "$mode" = 三鼓图读 ] || [ "$mode" = 钟枚分区 ] || [ "$mode" = 钟遂辨厚 ] || [ "$mode" = 设旋取位 ]; then
    side="$here/../影本旁证/钟制两本"
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$mode" in
        鼓腹两解) set -- "$book" "${2:-$here/../影本旁证/鼓腹两解/周礼鼓句.txt}" "${3:-$here/../影本旁证/鼓腹两解/周禮注疏鼓句.txt}" ;;
        三鼓图读) set -- "$book" "${2:-$here/../影本旁证/鼓腹两解/三鼓图.txt}" "${3:-$here/../影本旁证/鼓腹两解/鼓径两载.txt}" ;;
        钟枚分区) set -- "$book" "${2:-$side/钟枚.txt}" "${3:-$side/周禮注疏摘句.txt}" ;;
        钟遂辨厚) set -- "$book" "${2:-$side/钟厚.txt}" "${3:-$side/周礼摘句.txt}" "${4:-$side/周禮注疏摘句.txt}" ;;
        设旋取位) set -- "$book" "${2:-$side/设旋.txt}" ;;
    esac
    for part in "$@"; do
        shift
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 瑟谱辨距 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    glyphs=${2:-"$here/../影本旁证/国图00740/两页指字.txt"}
    samples=${3:-"$here/../影本旁证/国图00740/两页指字绿值.txt"}
    set -- "$here/验例/$mode.dao"
    for part in "$book" "$glyphs" "$samples"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || exit 2
        set -- "$@" "$part"
    done
elif [ "$mode" = 琴谱两本 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    glyphs=${2:-"$here/../影本旁证/十八首逐字影录.txt"}
    marks=${3:-"$here/../影本旁证/十八首旁点影录.txt"}
    sample=${4:-"$here/../影本旁证/国图00740/操缦四栏.txt"}
    set -- "$here/验例/$mode.dao"
    for part in "$book" "$glyphs" "$marks" "$sample"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "琴谱两本缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
elif [ "$mode" = 琴栏揭题 ]; then
    sample=${1:-"$here/../影本旁证/十八首逐字影录.txt"}
    scatter=${2:-"$here/验例/琴字去签.txt"}
    receipt=${3:-"$here/验例/琴栏倒题回单.txt"}
    titles=${4:-"$here/../影本旁证/国图00740/操缦题签.txt"}
    set -- "$here/验例/$mode.dao"
    for part in "$sample" "$scatter" "$receipt" "$titles"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || exit 2
        set -- "$@" "$part"
    done
elif [ "$mode" = 琴栏倒题 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/琴字去签.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    test -r "$book" && test -r "$sample" || exit 2
    set -- "$here/验例/$mode.dao" "$book" "$sample"
elif [ "$mode" = 管表补圈 ]; then
    book=${1:-"$here/验例/管表补圈题.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    test -f "$book" && test -r "$book" || { echo "缺读 $book" >&2; exit 2; }
    set -- "$here/验例/$mode.dao" "$book"
elif [ "$mode" = 两引对影 ] || [ "$mode" = 唐志三积 ] || [ "$mode" = 四器存亡 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    name=唐志三积原引
    if [ "$mode" = 四器存亡 ]; then name=通考四器原引; fi
    sample=${2:-"$here/验例/$name.txt"}
    if [ "$mode" = 两引对影 ]; then sample=${2:-"$here/../影本旁证/卷十两引/两引影录.txt"}; fi
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample";do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample"
elif [ "$mode" = 七栏验端 ]; then
    test "$#" -eq 0 || { echo "七栏验端不收底稿" >&2; exit 2; }
    set -- "$here/验例/$mode.dao"
elif [ "$mode" = 七栏连推 ] || [ "$mode" = 实积续商 ] || [ "$mode" = 实积择余 ] || [ "$mode" = 实积换法 ] || [ "$mode" = 实积留尾 ] || [ "$mode" = 实积双表 ] || [ "$mode" = 实积传位 ] || [ "$mode" = 七栏反率 ] || [ "$mode" = 七栏辨位 ] || [ "$mode" = 七栏求商 ] || [ "$mode" = 管表辨进 ] || [ "$mode" = 管表揭题 ] || [ "$mode" = 管表省位 ] || [ "$mode" = 管表辨圈 ] || [ "$mode" = 管表追圈 ] || [ "$mode" = 环田寻率 ] || [ "$mode" = 环田同管 ] || [ "$mode" = 环田补阙 ] || [ "$mode" = 环田定四 ] || [ "$mode" = 环田揭表 ] || [ "$mode" = 九十验余 ] || [ "$mode" = 京房微界 ] || [ "$mode" = 九因寻母 ] || [ "$mode" = 九因还率 ] || [ "$mode" = 九因省位 ] || [ "$mode" = 九因进位 ] || [ "$mode" = 九因定止 ] || [ "$mode" = 九因对句 ] || [ "$mode" = 三毫寻席 ] || [ "$mode" = 三毫互推 ] || [ "$mode" = 三毫取舍 ] || [ "$mode" = 三毫辨法 ] || [ "$mode" = 三毫追纤 ] || [ "$mode" = 立成返尺 ] || [ "$mode" = 立成定率 ] || [ "$mode" = 传商择余 ] || [ "$mode" = 首推省位 ] || [ "$mode" = 旁通邻率 ] || [ "$mode" = 旁通回推 ] || [ "$mode" = 旁通首推 ] || [ "$mode" = 首推立成 ] || [ "$mode" = 四法续商 ] || [ "$mode" = 四法半格 ] || [ "$mode" = 半律两余 ] || [ "$mode" = 倍表直传 ] || [ "$mode" = 姑洗一位 ] || [ "$mode" = 四法逐宽 ] || [ "$mode" = 四法换率 ] || [ "$mode" = 夷则四来 ] || [ "$mode" = 夷则四数 ] || [ "$mode" = 舞礼引注 ] || [ "$mode" = 舞礼分数 ] || [ "$mode" = 翟羽两说 ] || [ "$mode" = 羽籥三引 ] || [ "$mode" = 乐悬舞佾 ] || [ "$mode" = 八音递增 ] || [ "$mode" = 大泉异尺 ] || [ "$mode" = 蔡李还尺 ] || [ "$mode" = 蔡李隔律 ] || [ "$mode" = 隔律反求 ] || [ "$mode" = 仲吕余差 ] || [ "$mode" = 朱表旁校 ] || [ "$mode" = 法马全配 ] || [ "$mode" = 法马缺档 ] || [ "$mode" = 法马倒验 ] || [ "$mode" = 法马还准 ] || [ "$mode" = 斤两通铢 ] || [ "$mode" = 择黍入式 ] || [ "$mode" = 有奇还龠 ] || [ "$mode" = 四器相参 ] || [ "$mode" = 九十黍辨 ] || [ "$mode" = 六尺径 ] || [ "$mode" = 三栏还律 ] || [ "$mode" = 六尺辨余 ] || [ "$mode" = 隔栏还管 ] || [ "$mode" = 整尺还管 ] || [ "$mode" = 六尺取位 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    test -f "$book" && test -r "$book" || { echo "缺读 $book" >&2; exit 2; }
    set -- "$here/验例/$mode.dao" "$book"
elif [ "$mode" = 律位排徽 ] || [ "$mode" = 五音徽差 ] || [ "$mode" = 宫角反按 ] || [ "$mode" = 五节律距 ] || [ "$mode" = 两徽始终 ] || [ "$mode" = 齐撮计分 ] || [ "$mode" = 长短合撮 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$mode" in
        齐撮计分|长短合撮) sample=${2:-"$here/../影本旁证/十八首逐字影录.txt"} ;;
        *) sample=${2:-"$here/../影本旁证/七十页琴徽折算.txt"} ;;
    esac
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    if [ "$mode" = 齐撮计分 ]; then
        dot=${3:-"$here/../影本旁证/十八首旁点影录.txt"}
        case "$dot" in /*) ;; *) dot="$PWD/$dot" ;; esac
        set -- "$book" "$sample" "$dot"
    else
        set -- "$book" "$sample"
    fi
    for part do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 十二均子声 ] || [ "$mode" = 四生正查 ] || [ "$mode" = 蔡表排谱 ] || [ "$mode" = 六十起毕 ] || [ "$mode" = 五声逆查 ] || [ "$mode" = 七栏正变 ] || [ "$mode" = 同均五见 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/蔡氏六十调.txt"}
    if [ "$mode" = 十二均子声 ] || [ "$mode" = 四生正查 ]; then sample=${2:-"$here/验例/典志旋均.txt"}; fi
    if [ "$mode" = 五声逆查 ]; then sample=${2:-"$here/验例/典志五声.txt"}; fi
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$mode" in
        六十起毕|五声逆查|蔡表排谱) set -- "$book" "$sample" "${3:-$here/../影本旁证/南风两格影录.txt}" ;;
        七栏正变) set -- "$book" "$sample" "${3:-$here/../影本旁证/七音琴.txt}" ;;
        十二均子声|四生正查|同均五见) set -- "$book" "$sample" ;;
    esac
    if [ "$#" -eq 3 ]; then
        case "$3" in /*) ;; *) set -- "$1" "$2" "$PWD/$3" ;; esac
    fi
    for part do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 二变补位 ] || [ "$mode" = 变声小分 ] || [ "$mode" = 六律再生 ] || [ "$mode" = 变律全半 ] || [ "$mode" = 应钟反率 ] || [ "$mode" = 七声分位 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/蔡氏变声变律.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    set -- "$book" "$sample" "${3:-$here/../影本旁证/七音琴.txt}"
    if [ "$mode" = 七声分位 ]; then
        case "$3" in /*) ;; *) set -- "$1" "$2" "$PWD/$3" ;; esac
    else
        set -- "$1" "$2"
    fi
    for part do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 六鼓四金 ] || [ "$mode" = 四金补位 ] || [ "$mode" = 小师和鼓 ] || [ "$mode" = 两司查金 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/../影本旁证/六鼓四金/周礼三职.txt"}
    note=${3:-"$here/../影本旁证/六鼓四金/注疏三职.txt"}
    extra=${4:-"$here/../影本旁证/六鼓四金/鼓金影录.txt"}
    if [ "$mode" = 两司查金 ]; then extra=${4:-"$here/../影本旁证/六鼓四金/周礼两司.txt"}; fi
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    case "$extra" in /*) ;; *) extra="$PWD/$extra" ;; esac
    for part in "$book" "$sample" "$note" "$extra"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note" "$extra"
elif [ "$mode" = 四钟定位 ] || [ "$mode" = 三祭生声 ] || [ "$mode" = 三祭还分 ] || [ "$mode" = 三竹配宫 ] || [ "$mode" = 三竹对影 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/四钟周礼.txt"}
    note=${3:-"$here/验例/四钟注疏.txt"}
    if [ "$mode" = 三竹对影 ]; then note=${3:-"$here/../影本旁证/三竹两本/三竹影录.txt"};fi
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    for part in "$book" "$sample" "$note"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note"
elif [ "$mode" = 鼓人三事 ] || [ "$mode" = 三祭四声 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/../影本旁证/六鼓四金/周礼三职.txt"}
    note=${3:-"$here/../影本旁证/六鼓四金/注疏三职.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    for part in "$book" "$sample" "$note"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note"
elif [ "$mode" = 南事不生 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/京房六十录.txt"}
    note=${3:-"$here/验例/五经算术六十录.txt"}
    extra=${4:-"$here/验例/甄鸾按南事.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    case "$extra" in /*) ;; *) extra="$PWD/$extra" ;; esac
    for part in "$book" "$sample" "$note" "$extra"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note" "$extra"
elif [ "$mode" = 五经对律 ] || [ "$mode" = 七等尾数 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/京房六十录.txt"}
    note=${3:-"$here/验例/五经算术六十录.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    for part in "$book" "$sample" "$note"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note"
elif [ "$mode" = 隋志盈朒 ] || [ "$mode" = 古斛庣旁 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/隋志圆率录.txt"}
    note=${3:-"$here/验例/音义圆率录.txt"}
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample" "$note"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note"
elif [ "$mode" = 通考围字 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/宋史律龠录.txt"}
    note=${3:-"$here/验例/通考范镇录.txt"}
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample" "$note"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note"
elif [ "$mode" = 鬴差分升 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/注疏鬴录.txt"}
    note=${3:-"$here/验例/音义嘉量录.txt"}
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample" "$note"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note"
elif [ "$mode" = 鬴斛两算 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/宋史律龠录.txt"}
    note=${3:-"$here/验例/汉志度量录.txt"}
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample" "$note"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample" "$note"
elif [ "$mode" = 方圆两籥 ] || [ "$mode" = 龠律同容 ] || [ "$mode" = 范律围差 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/宋史律龠录.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample"
elif [ "$mode" = 京房六十 ] || [ "$mode" = 京房相生 ] || [ "$mode" = 京王分刻 ] || [ "$mode" = 京房十二 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/京房六十录.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample"
elif [ "$mode" = 文利辰位 ] || [ "$mode" = 文利生数 ] || [ "$mode" = 文利举成 ] || [ "$mode" = 文利逐舍 ] || [ "$mode" = 文利过尺 ] || [ "$mode" = 文利返校 ] || [ "$mode" = 文利半格 ] || [ "$mode" = 文利存余 ] || [ "$mode" = 文利辨位 ] || [ "$mode" = 文利雌雄 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/文利三页.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for part in "$book" "$sample"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$sample"
elif [ "$mode" = 律准四载 ] || [ "$mode" = 律准逆校 ] || [ "$mode" = 律准辨尺 ] || [ "$mode" = 四通强弱 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    if [ "$mode" = 律准四载 ]; then
        chart=${2:-"$here/../影本旁证/王朴律准两载.txt"}
        note=${3:-"$here/验例/册府律准.txt"}
        case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
        case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
        set -- "$book" "$chart" "$note"
    elif [ "$mode" = 四通强弱 ]; then
        chart=${2:-"$here/验例/四通三录.txt"}
        case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
        set -- "$book" "$chart"
    else
        set -- "$book"
    fi
    for part do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 释奠四录 ] || [ "$mode" = 释奠寻句 ] || [ "$mode" = 释奠分均 ] || [ "$mode" = 释奠反求 ] || [ "$mode" = 释奠转谱 ] || [ "$mode" = 释奠排宫 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    chart=${2:-"$here/../影本旁证/御制释奠.txt"}
    note=${3:-"$here/验例/释奠四录.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    for part in "$book" "$chart" "$note";do
        test -f "$part" && test -r "$part" || { echo "释奠四录缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$chart" "$note"
elif [ "$mode" = 释奠继律 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    chart=${2:-"$here/../影本旁证/御制释奠.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    for part in "$book" "$chart"; do
        test -f "$part" && test -r "$part" || { echo "继律缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$chart"
elif [ "$mode" = 释奠复见 ] || [ "$mode" = 释奠叠字 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    chart=${2:-"$here/../影本旁证/太常四谱.txt"}
    note=${3:-"$here/../影本旁证/御制释奠.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    set -- "$book" "$chart"
    if [ "$mode" = 释奠复见 ]; then set -- "$@" "$note"; fi
    for part do
        test -f "$part" && test -r "$part" || { echo "释奠缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 御制连格 ] || [ "$mode" = 御制横读 ] || [ "$mode" = 御制逐声 ] || [ "$mode" = 御制落脚 ] || [ "$mode" = 御制寻均 ] || [ "$mode" = 御制入格 ] || [ "$mode" = 御制遮字 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    chart=${2:-"$here/../影本旁证/御制释奠.txt"}
    case "$mode" in
        御制横读) note=${3:-"$here/验例/御制横录.txt"} ;;
        *) note=${3:-"$here/../影本旁证/五音谱类.txt"} ;;
    esac
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    case "$mode" in
        御制逐声|御制寻均) set -- "$book" "$chart" ;;
        *) set -- "$book" "$chart" "$note" ;;
    esac
    for part do
        test -f "$part" && test -r "$part" || { echo "七章缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 四始新说 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    pages=${2:-"$here/../影本旁证/四始续谱.txt"}
    note=${3:-"$here/验例/四始新说录.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$pages" in /*) ;; *) pages="$PWD/$pages" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    for part in "$book" "$pages" "$note"; do
        test -f "$part" && test -r "$part" || { echo "新说缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$pages" "$note"
elif [ "$mode" = 四始连格 ] || [ "$mode" = 两谱通格 ] || [ "$mode" = 两谱互取 ] || [ "$mode" = 四始辨声 ] || [ "$mode" = 四始落脚 ] || [ "$mode" = 四始入格 ] || [ "$mode" = 四始寻均 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    chart=${2:-"$here/../影本旁证/外五对读.txt"}
    pages=${3:-"$here/../影本旁证/四始续谱.txt"}
    case "$mode" in
        两谱通格|两谱互取)
            chart=${2:-"$here/../影本旁证/五音谱类.txt"}
            pages=${3:-"$here/../影本旁证/外五对读.txt"} ;;
    esac
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$pages" in /*) ;; *) pages="$PWD/$pages" ;; esac
    for part in "$book" "$chart" "$pages"; do
        test -f "$part" && test -r "$part" || { echo "$mode 缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$book" "$chart" "$pages"
elif [ "$mode" = 冷氏还旧 ]; then
    if [ "$#" -ne 1 ]; then echo '用法：复跑.sh --冷氏还旧 三谱录文（仅第13至48行）' >&2; exit 2; fi
    chart=$1
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    test -f "$chart" && test -r "$chart" || { echo "冷氏缺件 $chart" >&2; exit 2; }
    set -- "$here/验例/$mode.dao" "$chart"
elif [ "$mode" = 冷氏遮圈 ] || [ "$mode" = 冷氏圈音 ] || [ "$mode" = 冷氏遮题 ] || [ "$mode" = 冷氏互求 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    old=${2:-"$here/../影本旁证/太常四谱.txt"}
    chart=${3:-"$here/验例/冷氏圈录.txt"}
    if [ "$mode" = 冷氏遮题 ]; then chart=${1:-"$here/验例/冷氏圈录.txt"}; fi
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$old" in /*) ;; *) old="$PWD/$old" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$mode" in
        冷氏遮圈) set -- "$book" "$old" ;;
        冷氏遮题) set -- "$chart" ;;
        *) set -- "$book" "$old" "$chart" ;;
    esac
    for part do
        test -f "$part" && test -r "$part" || { echo "冷氏缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 大衍遮数 ] || [ "$mode" = 大衍诸率 ]; then
    if [ "$mode" = 大衍诸率 ]; then
        book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
        sample=${3:-"$here/验例/朔余三书.txt"}
        case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
        case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
        if [ "$#" -gt 0 ]; then shift; fi
    fi
    ancient=${1:-"$here/验例/大衍本句.txt"}
    case "$ancient" in /*) ;; *) ancient="$PWD/$ancient" ;; esac
    if [ "$mode" = 大衍诸率 ]; then
        set -- "$book" "$ancient" "$sample"
    else
        set -- "$ancient"
    fi
    for f do
        test -f "$f" && test -r "$f" || { echo "缺读 $f" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 朔余遮月 ]; then
    sample=${1:-"$here/验例/朔余三书.txt"}
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    test -f "$sample" && test -r "$sample" || { echo "缺读 $sample" >&2; exit 2; }
    set -- "$here/验例/朔余遮月.dao" "$sample"
elif [ "$mode" = 朔余辨法 ] || [ "$mode" = 朔余辨法单验 ] || [ "$mode" = 朔余积月 ] || [ "$mode" = 朔余逐月 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    sample=${2:-"$here/验例/朔余三书.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
    for f in "$book" "$sample"; do
        test -f "$f" && test -r "$f" || { echo "缺读 $f" >&2; exit 2; }
    done
    if [ "$mode" = 朔余辨法 ]; then
        set -- "$here/十二律吕.dao" "$book" "$mode" "$sample"
    else
        set -- "$here/验例/$mode.dao" "$book" "$sample"
    fi
elif [ "$mode" = 淮南四引 ] || [ "$mode" = 黄钟大数 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    quotes=${2:-"$here/验例/淮南四引.txt"}
    note=${3:-"$here/验例/淮南第86页上层.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$quotes" in /*) ;; *) quotes="$PWD/$quotes" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    set -- "$book" "$quotes"
    if [ "$mode" = 淮南四引 ]; then set -- "$@" "$note"; fi
    for f do
        test -f "$f" && test -r "$f" || { echo "缺读 $f" >&2; exit 2; }
    done
    set -- "$here/验例/$mode.dao" "$@"
elif [ "$mode" = 淮南异读 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    note=${2:-"$here/验例/淮南第86页上层.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$note" in /*) ;; *) note="$PWD/$note" ;; esac
    for f in "$book" "$note"; do
        test -f "$f" && test -r "$f" || { echo "缺读 $f" >&2; exit 2; }
    done
    set -- "$here/验例/淮南异读.dao" "$book" "$note"
elif [ "$mode" = 淮南反法单验 ] || [ "$mode" = 淮南遮法 ] || [ "$mode" = 淮南首末 ] || [ "$mode" = 淮南传余 ] || [ "$mode" = 立成还幂单验 ] || [ "$mode" = 立成盲算 ] || [ "$mode" = 二尺还幂 ] || [ "$mode" = 二尺盲算 ] || [ "$mode" = 实积邻格 ] || [ "$mode" = 幂传位单验 ] || [ "$mode" = 幂择位 ] || [ "$mode" = 幂反求 ] || [ "$mode" = 中实还原 ] || [ "$mode" = 五表单验 ] || [ "$mode" = 五表择率 ] || [ "$mode" = 夷则一纤 ] || [ "$mode" = 算盘单验 ] || [ "$mode" = 四尺反求 ] || [ "$mode" = 四尺对表 ] || [ "$mode" = 归尽 ] || [ "$mode" = 传位单验 ] || [ "$mode" = 四法求率 ] || [ "$mode" = 四法分段 ] || [ "$mode" = 四法取舍 ] || [ "$mode" = 三开单验 ] || [ "$mode" = 还元 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    test -f "$book" && test -r "$book" || { echo "缺底稿 $book" >&2; exit 2; }
    set -- "$here/验例/$mode.dao" "$book"
elif [ "$mode" = 移口 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    test -f "$book" && test -r "$book" || { echo "移口缺件 $book" >&2; exit 2; }
    set -- "$here/验例/移口.dao" "$book"
elif [ "$mode" = 瑟旁对栏 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    marks=${2:-"$here/../影本旁证/关雎瑟旁复量.txt"}
    early=${3:-"$here/../影本旁证/关雎瑟旁初量.txt"}
    qin=${4:-"$here/../影本旁证/关雎琴格.txt"}
    se=${5:-"$here/../影本旁证/关雎逐印.txt"}
    excerpts=${6:-"$here/../影本旁证/合节对栏影录.txt"}
    grid=${7:-"$here/验例/关雎逐格.tsv"}
    set -- "$here/验例/瑟旁对栏.dao"
    for part in "$book" "$marks" "$early" "$qin" "$se" "$excerpts" "$grid"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "瑟旁对栏缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
elif [ "$mode" = 学造 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    marks=${2:-"$here/../影本旁证/舂牍末简影录.txt"}
    chart=${3:-"$here/../影本旁证/学造次第影录.txt"}
    set -- "$here/验例/学造次第.dao"
    for part in "$book" "$marks" "$chart"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "学造缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
elif [ "$mode" = 辨声 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    marks=${2:-"$here/../影本旁证/合乐辨声影录.txt"}
    chart=${3:-"$here/../影本旁证/十八首逐字影录.txt"}
    set -- "$here/验例/合乐辨声.dao"
    for part in "$book" "$marks" "$chart"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "辨声缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
elif [ "$mode" = 撮比 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    chart=${2:-"$here/../影本旁证/十八首逐字影录.txt"}
    set -- "$here/验例/撮比.dao"
    for part in "$book" "$chart"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "撮比缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
elif [ "$mode" = 合节对栏 ]; then
    receipt=${1:-"$here/验例/合节原刊回单.txt"}
    marks=${2:-"$here/../影本旁证/合节对栏影录.txt"}
    qin=${3:-"$here/../影本旁证/关雎琴格.txt"}
    se=${4:-"$here/../影本旁证/关雎逐印.txt"}
    set -- "$here/验例/合节对栏.dao"
    for part in "$receipt" "$marks" "$qin" "$se"; do
        case "$part" in /*) ;; *) part="$PWD/$part" ;; esac
        test -f "$part" && test -r "$part" || { echo "合节对栏缺件 $part" >&2; exit 2; }
        set -- "$@" "$part"
    done
elif [ "$mode" = 琴字对点 ]; then
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    chart=${2:-"$here/../影本旁证/十八首旁点影录.txt"}
    receipt=${3:-"$here/验例/琴字原刊回单.txt"}
    case "$book" in /*) ;; *) book="$PWD/$book" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$receipt" in /*) ;; *) receipt="$PWD/$receipt" ;; esac
    for part in "$book" "$chart" "$receipt"; do
        test -f "$part" && test -r "$part" || { echo "琴字对点缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/琴字对点.dao" "$book" "$chart" "$receipt"
elif [ "$mode" = 十八应选题 ]; then
    receipt=${1:-"$here/验例/十八应移均回单.txt"}
    chart=${2:-"$here/../影本旁证/哈佛本第九册/046至050操缦十八题.txt"}
    case "$receipt" in /*) ;; *) receipt="$PWD/$receipt" ;; esac
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    for part in "$receipt" "$chart"; do
        test -f "$part" && test -r "$part" || { echo "十八应选题缺件 $part" >&2; exit 2; }
    done
    set -- "$here/验例/十八应选题.dao" "$receipt" "$chart"
elif [ "$mode" = 十八首对格 ]; then
    test "$#" -ge 1 || { echo '请给出 C++ --操缦谱位 的原始输出路径' >&2; exit 2; }
    chart=$1
    receipt=${2:-"$here/验例/十八首四义回单.txt"}
    case "$chart" in /*) ;; *) chart="$PWD/$chart" ;; esac
    case "$receipt" in /*) ;; *) receipt="$PWD/$receipt" ;; esac
    test -f "$chart" && test -r "$chart" && test -f "$receipt" && test -r "$receipt" || { echo '谱位表或回单不可读' >&2; exit 2; }
    set -- "$here/验例/十八首对格.dao" "$receipt" "$chart"
elif [ "$mode" = 验律准 ] || [ "$mode" = 验歌诗 ] || [ "$mode" = 验容黍 ] || [ "$mode" = 验嘉量 ] || [ "$mode" = 验平衡 ] || [ "$mode" = 验审度 ] || [ "$mode" = 验钱尺 ] || [ "$mode" = 验革木 ] || [ "$mode" = 验篪 ] || [ "$mode" = 验七品 ] || [ "$mode" = 验律差 ] || [ "$mode" = 验笙随 ] || [ "$mode" = 验末简 ] || [ "$mode" = 验瑟旁 ] || [ "$mode" = 验合节 ] || [ "$mode" = 验琴字 ] || [ "$mode" = 验十八应 ] || [ "$mode" = 验试竹 ] || [ "$mode" = 验南风 ] || [ "$mode" = 验河图 ] || [ "$mode" = 验横笛 ] || [ "$mode" = 验御制 ] || [ "$mode" = 验五音谱 ] || [ "$mode" = 验太常 ] || [ "$mode" = 验文利 ] || [ "$mode" = 验两尺 ] || [ "$mode" = 验蔡围 ] || [ "$mode" = 验丝音 ] || [ "$mode" = 验金石 ] || [ "$mode" = 验匏土 ] || [ "$mode" = 验竹音 ] || [ "$mode" = 验三调 ] || [ "$mode" = 验十八首 ] || [ "$mode" = 验舞学 ] || [ "$mode" = 验乡饮 ] || [ "$mode" = 验外五 ]; then
    suite=${mode#验}
    test "$#" -eq 1 && test -r "$1/总" || { echo "缺${suite}复验样本" >&2; exit 2; }
    case "$1" in /*) dir=$1 ;; *) dir="$PWD/$1" ;; esac
    set -- "$here/验例/${suite}联验.dao" "$dir"
elif [ -z "$mode" ] && [ "${1:-}" = "--验舍余" ]; then
    set -- "$here/验例/舍余.dao"
elif [ -z "$mode" ] && [ "${1:-}" = "--验同律界" ]; then
    set -- "$here/验例/同律交界.dao"
elif [ -z "$mode" ] && [ "${1:-}" = "--验仿界" ]; then
    set -- "$here/验例/仿术三栏.dao"
elif [ -z "$mode" ] && [ "${1:-}" = "--验连推界" ]; then
    set -- "$here/验例/连推交界.dao"
elif [ -z "$mode" ] && [ "${1:-}" = "--验尘界" ]; then
    set -- "$here/验例/周径尘界.dao"
elif [ -z "$mode" ] && [ "${1:-}" = "--验径界" ]; then
    set -- "$here/验例/管径临界.dao"
else
    book=${1:-"$here/../文本底稿/乐律全书·律吕精义.md"}
    case "$book" in /*) ;; *) book="$PWD/$book";; esac
    [ -r "$book" ] || { echo "底稿不可读：$book" >&2; exit 2; }
    if [ "$max_args" -eq 2 ]; then
        case "$mode" in
            太常七字|字中有声|神乐观笙|五调遮题|五调反求) sample_label=太常四谱; sample=${2:-"$here/../影本旁证/太常四谱.txt"} ;;
            五声无定) sample_label=琴图录文; sample=${2:-"$here/../影本旁证/哈佛本第五册/十二均琴图弦签.txt"} ;;
            瑟尺辨格) sample_label=瑟尺试读; sample=${2:-"$here/验例/瑟尺试读.txt"} ;;
            笙随|笙随单验) sample_label=笙随试记; sample=${2:-"$here/验例/笙随试记.txt"} ;;
            末简|末简单验) sample_label=舂牍末简影录; sample=${2:-"$here/../影本旁证/舂牍末简影录.txt"} ;;
            瑟旁|瑟旁单验) sample_label=关雎瑟旁复量; sample=${2:-"$here/../影本旁证/关雎瑟旁复量.txt"} ;;
            合节|合节单验) sample_label=操缦合节影录; sample=${2:-"$here/../影本旁证/操缦合节影录.txt"} ;;
            琴字|琴字单验) sample_label=十八首逐字影录; sample=${2:-"$here/../影本旁证/十八首逐字影录.txt"} ;;
            十八应|十八应单验) sample_label=十八应合读; sample=${2:-"$here/../影本旁证/十八应合读.txt"} ;;
            试竹|试竹单验) sample_label=试竹旁证; sample=${2:-"$here/../影本旁证/试竹旁证.txt"} ;;
            南风|南风单验) sample_label=南风两格影录; sample=${2:-"$here/../影本旁证/南风两格影录.txt"} ;;
            河图|河图单验) sample_label=河图五方; sample=${2:-"$here/../影本旁证/河图五方.txt"} ;;
            横笛|横笛单验) sample_label=七始笛谱; sample=${2:-"$here/../影本旁证/七始笛谱.txt"} ;;
            御制|御制单验) sample_label=御制释奠; sample=${2:-"$here/../影本旁证/御制释奠.txt"} ;;
            五音谱|五音谱单验) sample_label=五音谱类; sample=${2:-"$here/../影本旁证/五音谱类.txt"} ;;
            太常|太常单验) sample_label=太常四谱; sample=${2:-"$here/../影本旁证/太常四谱.txt"} ;;
            吕览旁证) sample_label=吕览原句; sample=${2:-"$here/../影本旁证/吕览原句.txt"} ;;
            尺律|七品单验|律差单验) sample_label=外一尺律旁证; sample=${2:-"$here/../影本旁证/外一尺律旁证.txt"} ;;
            蔡围|蔡围单验) sample_label=律吕新书围径; sample=${2:-"$here/../影本旁证/律吕新书围径.txt"} ;;
            丝音|丝音单验) sample_label=尔雅瑟制; sample=${2:-"$here/../影本旁证/尔雅瑟制.txt"} ;;
            金石|金石单验) sample_label=钟制影录; sample=${2:-"$here/../影本旁证/钟制影录.txt"} ;;
            匏土旁证) sample_label=匏土引文; sample=${2:-"$here/../影本旁证/匏土引文.txt"} ;;
            埙图试比|匏土|匏土单验) sample_label=笙竽埙影录; sample=${2:-"$here/../影本旁证/笙竽埙影录.txt"} ;;
            篪旁证) sample_label=篪三引; sample=${2:-"$here/../影本旁证/篪三引.txt"} ;;
            竹音|竹音单验) sample_label=箫籥笛引文; sample=${2:-"$here/../影本旁证/箫籥笛引文.txt"} ;;
            操缦) sample_label=操缦影谱; sample=${2:-"$here/../影本旁证/哈佛本第九册/037操缦六谱.txt"} ;;
            五声倍半) sample_label=五声摘句; sample=${2:-"$here/../影本旁证/史记与通考五声.txt"} ;;
            姜夔) sample_label=五调引句; sample=${2:-"$here/../影本旁证/五调引句与定徽.txt"} ;;
            尺图) sample_label=影尺取样; sample=${2:-"$here/../影本旁证/哈佛本第四册/117墨线取样.txt"} ;;
            十八首|十八首单验) sample_label=操缦影录; sample=${2:-"$here/../影本旁证/哈佛本第九册/046至050操缦十八题.txt"} ;;
            乡饮) sample_label=乡饮对读; sample=${2:-"$here/../影本旁证/乡饮对读.txt"} ;;
            外五) sample_label=外五对读; sample=${2:-"$here/../影本旁证/外五对读.txt"} ;;
            三调) sample_label=三调录文; sample=${2:-"$here/../影本旁证/三调主声三载.txt"} ;;
            歌诗) sample_label=歌诗录文; sample=${2:-"$here/../影本旁证/歌诗与乐舞九段.txt"} ;;
            律准) sample_label=律准两载; sample=${2:-"$here/../影本旁证/王朴律准两载.txt"} ;;
            五节) sample_label=定徽影录; sample=${2:-"$here/../影本旁证/七十页琴徽折算.txt"} ;;
            互易|十二均) sample_label=琴图录文; sample=${2:-"$here/../影本旁证/哈佛本第五册/十二均琴图弦签.txt"} ;;
        esac
        case "$sample" in /*) ;; *) sample="$PWD/$sample";; esac
        [ -r "$sample" ] || { echo "${sample_label}不可读：$sample" >&2; exit 2; }
    fi
    if [ "$mode" = 舞学 ]; then
        sample=${2:-"$here/../影本旁证/舞学对读.txt"}
        pages=${3:-"$here/../影本旁证/哈佛本第九册/088至090二南与再辞.txt"}
        case "$sample" in /*) ;; *) sample="$PWD/$sample" ;; esac
        case "$pages" in /*) ;; *) pages="$PWD/$pages" ;; esac
        [ -f "$sample" ] && [ -r "$sample" ] || { echo "舞学对读不可读：$sample" >&2; exit 2; }
        [ -f "$pages" ] && [ -r "$pages" ] || { echo "舞学影录不可读：$pages" >&2; exit 2; }
        set -- "$here/十二律吕.dao" "$book" "$mode" "$sample" "$pages"
    elif [ "$mode" = 太常七字 ] || [ "$mode" = 字中有声 ] || [ "$mode" = 神乐观笙 ] || [ "$mode" = 五调遮题 ] || [ "$mode" = 五调反求 ] || [ "$mode" = 五声无定 ] || [ "$mode" = 瑟尺辨格 ] || [ "$mode" = 十八首单验 ] || [ "$mode" = 笙随单验 ] || [ "$mode" = 末简单验 ] || [ "$mode" = 瑟旁单验 ] || [ "$mode" = 合节单验 ] || [ "$mode" = 琴字单验 ] || [ "$mode" = 十八应单验 ] || [ "$mode" = 试竹单验 ] || [ "$mode" = 南风单验 ] || [ "$mode" = 河图单验 ] || [ "$mode" = 横笛单验 ] || [ "$mode" = 御制单验 ] || [ "$mode" = 五音谱单验 ] || [ "$mode" = 太常单验 ] || [ "$mode" = 吕览旁证 ] || [ "$mode" = 金石单验 ] || [ "$mode" = 七品单验 ] || [ "$mode" = 律差单验 ] || [ "$mode" = 蔡围单验 ] || [ "$mode" = 丝音单验 ] || [ "$mode" = 匏土旁证 ] || [ "$mode" = 埙图试比 ] || [ "$mode" = 匏土单验 ] || [ "$mode" = 竹音单验 ] || [ "$mode" = 篪旁证 ]; then
        set -- "$here/验例/$mode.dao" "$book" "$sample"
    elif [ "$mode" = 瑟尺毫界 ] || [ "$mode" = 瑟尺刻律 ] || [ "$mode" = 瑟尺对弦 ] || [ "$mode" = 文利单验 ] || [ "$mode" = 两尺单验 ] || [ "$mode" = 内四合读 ] || [ "$mode" = 容黍单验 ] || [ "$mode" = 嘉量单验 ] || [ "$mode" = 平衡单验 ] || [ "$mode" = 审度单验 ] || [ "$mode" = 钱尺单验 ] || [ "$mode" = 革木单验 ] || [ "$mode" = 篪单验 ] || [ "$mode" = 异组单验 ]; then
        set -- "$here/验例/$mode.dao" "$book"
    elif [ "$mode" = 律准分向 ]; then
        set -- "$here/验例/律准分向.dao" "$book"
    else
        set -- "$here/十二律吕.dao" "$book"
        if [ -n "$mode" ]; then set -- "$@" "$mode"; fi
        if [ "$max_args" -eq 2 ]; then set -- "$@" "$sample"; fi
    fi
fi
if [ -n "${WANGTIAN_ROOT:-}" ]; then
    root=$WANGTIAN_ROOT
elif [ -d "$here/../香炉成品" ]; then
    root="$here/.."
else
    root="$here/../../望天"
fi
case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) platform=macos-arm64; digest=0fee888fd91724356ed1abe401119da040dad09a89469069cfacead6f4207d97 ;;
    Linux-x86_64) platform=linux-x86_64; digest=cfd95cf026bc7d4017fca3704b80f7d5270b4c87237763427ea1eb5a0d1afdf7 ;;
    Linux-aarch64|Linux-arm64) platform=linux-arm64; digest=5343b6c9a3050c6f93040b94f940920636388e1c123e694aa6c4bf1ce84a2ec5 ;;
    *) echo '望天这一版没有此平台的香炉包' >&2; exit 2 ;;
esac
archive="$root/香炉成品/香炉-$platform.tgz"
[ -r "$archive" ] || { echo "缺望天原包：$archive" >&2; exit 2; }
work=$(mktemp -d "${TMPDIR:-/tmp}/fuer-dao.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 2' HUP INT TERM
cp -- "$archive" "$work/炉.tgz"
cd -- "$work"
if command -v shasum >/dev/null 2>&1; then
    actual=$(shasum -a 256 炉.tgz)
else
    actual=$(sha256sum 炉.tgz)
fi
[ "${actual%% *}" = "$digest" ] || { echo '望天包的 SHA-256 与本版登记不符' >&2; exit 2; }
tar -xzf 炉.tgz
if [ "$mode" = 舂牍取点 ]; then
    # 仅此入口重取原页。外部工具解 JPEG、无损转写字节，取坐标与核样由道码完成。
    for tool in djpeg od tr; do
        command -v "$tool" >/dev/null 2>&1 || { echo "重取图点需 $tool" >&2; exit 2; }
    done
    du_decode_rgb() {
        djpeg -rgb "$1" >原页.ppm || { echo '不能解码原页' >&2; exit 2; }
        LC_ALL=C od -An -v -tx1 原页.ppm | LC_ALL=C tr -d '[:space:]' >"$2"
    }
    du_decode_rgb "$1" 国图.hex
    du_decode_rgb "$2" 哈佛.hex
    set -- "$here/验例/舂牍取点.dao" 国图.hex 哈佛.hex "$3" "$4"
fi
if [ "$split_read" = 1 ] && [ "$1" = "$here/十二律吕.dao" ]; then
    cp "$here"/*.dao "$work/"
    sh "$here/验例/主卷分读.sh" "$work/十二律吕.dao" "$mode" > "$work/分读.dao"
    shift
    set -- "$work/分读.dao" "$@"
fi
unset DINGQUAN
if "./香炉-$platform/香炉" "$@" > 回单; then
    cat 回单
else
    status=$?
    cat 回单
    echo "香炉未交出完整回单（香炉退 ${status}）" >&2
    exit 2
fi
case "$(tail -n 1 回单)" in
    合) exit 0 ;;
    有差) exit 1 ;;
    缺读) exit 2 ;;
    *) echo '未见道码总判词' >&2; exit 2 ;;
esac
