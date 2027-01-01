#!/usr/bin/env bash
# scales.sh <WxH>: how much the menu's pictures are shrunk on its pages (ezquake-dbgm, QWL_SCALES): run/scales-<WxH>.txt, a line "sx sy w h name" each
export QWL_SCALES=1 SIZE=$1; cd ~/qwl-menuqc/review/rig; p=$2
T=115 ./r.sh $p steps.py "wait 2" "go ladder" "go shop" "go clans" "go tournaments" "go active" "go recent" "go schedule" "go clips" "go profile" "go settings" "go setup" "go play" "go home" "go match 1" "go clan koff" "go custom" "wait 2" | tail -3
grep -a "RIG scale" ../../run/shots/rig-st$p.log | sed 's/^.*RIG scale //' > ~/qwl-menuqc/run/scales-$1.txt; wc -l ~/qwl-menuqc/run/scales-$1.txt
