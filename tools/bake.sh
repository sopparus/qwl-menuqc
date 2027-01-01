#!/usr/bin/env bash
# bake.sh [seconds]: the warrior rendered by the original client, each helmet from every side -> run/shots/hero/ (goes on from what's there)
cd ~/qwl-menuqc; mkdir -p run/shots/hero
for h in combat viking hairpiece; do
  n=$(ls run/shots/hero/hero_helmet-${h}_*_l.png 2>/dev/null | wc -l); [ $n -ge 29 ] && continue
  QWL_BAKE_FROM=$n QWL_BAKE=helmet-$h SIZE=1600x900 tools/shot.sh fork bake-$h "" ${1:-55} &
done
[ -f run/shots/hero/hero_parts_hairpiece_w.png ] || QWL_BAKE=parts SIZE=1600x900 tools/shot.sh fork bake-parts "" ${2:-50} &
wait
find run -name 'hero_*.png' -not -path '*/shots/*' -exec mv {} run/shots/hero/ \;
ls run/shots/hero | wc -l
