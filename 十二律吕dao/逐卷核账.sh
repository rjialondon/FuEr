#!/bin/sh
# 静态核账。只读现有源码、总账、逐术索引与留样。全量重算另用 ./逐术复跑.sh --全表。
set -eu
cd "$(dirname "$0")"
export LC_ALL=C
for f in *.dao 验例/*.dao; do
    if [ ! -s "$f" ]; then echo "空卷或缺件 $f" >&2; exit 1; fi
done
if ! ./逐术复跑.sh --查表; then
    echo '逐术索引或登记指纹有差' >&2
    exit 1
fi
awk '
function err(msg) { print FILENAME " 第" FNR "行 " msg >"/dev/stderr"; bad++ }
function path(a) { sub(/^[^(]*\(/,"",a); sub(/\).*/,"",a); return a }
function source_at(a,   k,v) {
    k=a; sub(/^.*\[L/,"",k); sub(/\].*/,"",k)
    split(k,v,"–")
    if (v[1]!~/^[0-9]+$/ || v[1]<1 || v[1]>bookrows || !(v[1] in text)) err("底稿起行 " a)
    if (v[2]!="" && (v[2]!~/^[0-9]+$/ || v[2]+0<v[1]+0 || v[2]+0>bookrows)) err("底稿末行 " a)
    if (path(a)!="文本底稿/乐律全书·律吕精义.md#L" v[1]) err("底稿锚点 " a)
}
BEGIN { verdict[0]="合";verdict[1]="有差";verdict[2]="缺读" }
FILENAME~/\.dao$/ {
    if (FNR==1) {
        if ($0=="震 卷首 展") endmark[FILENAME]="艮 卷终"
        else if ($0=="震 篇首 展") endmark[FILENAME]="艮 篇终"
        else if ($0=="震 册首 展") endmark[FILENAME]="艮 册终"
        else err("始句")
        files++
    }
    last[FILENAME]=$0
    if ($1=="家人") {
        if (split($0,p,"\"")!=5) err("家人句形")
        target=p[4]
        if(FILENAME~/^验例\//) {
            if (target~/^\.\.\//) sub(/^\.\.\//,"",target)
            else target="验例/" target
        }
        edge[FILENAME,target]=1
        imports++
    }
    next
}
FILENAME~/律吕精义\.md$/ { bookrows=FNR; if (length) text[FNR]=1; next }
FILENAME~/\.tsv$/ {
    split($0,r,"\t")
    if (r[2]!=0) {
        kind[r[1]]=verdict[r[2]]
        source[r[1]]=r[3]
        group[r[1]]=r[4]
    }
    n=split(r[4],ids,",")
    lines=0
    while ((getline val <r[3])>0) lines++
    close(r[3])
    nlines[r[1]]=lines
    if(!lines || val!=verdict[r[2]]) err("判词 " r[3])
    for (i=1;i<=n;i++) {
        id=ids[i]
        cmd[id]="`./复跑.sh --分读" (r[1]=="默认"?"":" --" r[1]) "`"
        receipt[id]="[" verdict[r[2]] " · " lines " 行](" r[3] ")"
        mode[id]=r[1]
    }
    next
}
FILENAME~/总账\.md$/ {
    if ($0~/^<a id="v[0-9]+"/) { volume++; if($0!="<a id=\"v" volume "\"></a>") err("卷序") }
    if ($0~/^## (内|外)篇卷/) heading[volume]=$2
    if ($0~/^[0-9]+\. .*#v[0-9]+\) · [0-9]+ 条/) want[int($1)]=$(NF-1)+0
    if ($0!~/^\| \[L/) next
    split($0,r," [|] ")
    row++
    inVol[row]=volume
    place[row]=r[1]
    sub(/^\| /,"",place[row])
    sub(/\).*/,")",place[row])
    source_at(place[row])
    notes[row]=r[5]
    next
}
FILENAME~/逐术复跑\.md$/ {
    if ($0~/^### (缺读|有差) · /) section=$2
    if ($0~/^\| \[.* L[0-9]+\]\(验例\//) {
        split($0,r," [|] ")
        k=r[1]; sub(/^.*\[/,"",k); sub(/ L[0-9]+\].*/,"",k)
        ln=r[1]; sub(/^.* L/,"",ln); sub(/\].*/,"",ln)
        g=r[2]; gsub(/、/,",",g)
        if (!(k in kind) || kind[k]!=section || noted[k]++ || group[k]!=g ||
            path(r[1])!=source[k] "#L" ln || ln+0<1 || ln+0>nlines[k] || !length(r[3]))
            err("差项定位 " k)
        loc++
    }
    if ($0~/^## (内|外)篇卷/) {
        part++
        if (heading[part]!=$2) err("卷名")
    }
    if ($0!~/^\| [0-9]+ \| \[L/) next
    split($0,r," [|] ")
    id=$2
    if (seen[id]++ || !(id in cmd)) err("术号 " id)
    nr++
    if (part!=inVol[nr]) err("总账卷次 " id)
    pos=r[2]; sub(/\).*/,")",pos);sub(/\(\.\.\//,"(",pos)
    if (pos!=place[nr]) err("原文位置 " id)
    if (cmd[id]!=r[3]) err("命令 " id " " cmd[id])
    if (receipt[id]!=r[5]) err("留样 " id " " receipt[id])
    n=split(r[4],link," → "); hit=0
    for (i=1;i<=n;i++) {
        cur=path(link[i])
        if (!(cur in endmark)) err("源码 " cur)
        if (index(notes[nr],"(十二律吕dao/" cur ")")) hit=1
        if(i>1 && !((prev,cur) in edge)) err("术号 " id " 未见直引 " prev " → " cur)
        prev=cur
    }
    if(!hit) err("术号 " id " 总账与逐术未共同指向道码篇")
    if(!vseen[part,mode[id]]++) entries[part]++
    count[part]++
}
END {
    for (f in endmark) if (last[f]!=endmark[f]) err("终句 " f)
    for (pair in edge) {
        split(pair,e,SUBSEP)
        if (!(e[2] in endmark)) err("引入缺件 " e[1] " → " e[2])
    }
    for(k in kind) if(!(k in noted)) err("未定位 " k)
    for(id in cmd) if(!(id in seen)) err("缺术 " id)
    if(nr!=row || nr!=246 || volume!=20 || part!=volume) err("总数不符")
    for(i=1;i<=volume;i++) {
        if(count[i]!=want[i] || !count[i]) err("该卷术数 " i)
        print heading[i] " " count[i] " 条，涉及 " entries[i] " 个入口"
    }
    if(bad) exit 1
    print "有差、缺读定位 " loc " 份，术号组、判词类别及回单行号相合。"
    print "卷数 " volume "  术目 " nr "  道码文件 " files "  家人句 " imports
    print "始终句、引入文件、底稿位置、总账顺序、逐术引用、命令与留样对齐。"
}' *.dao 验例/*.dao ../文本底稿/乐律全书·律吕精义.md 验例/逐术核对.tsv ../附耳·十二律吕总账.md 逐术复跑.md
