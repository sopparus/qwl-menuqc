#!/usr/bin/env bash
# sized.sh <WxH> <file> <page>...: the pages dumped in both clients at that size and compared, four at a time in two lanes; what differs -> run/dump/<file>.txt
cd ~/qwl-menuqc/review/rig; export SIZE=$1 HOLD=${HOLD:-4.6}; f=$HOME/qwl-menuqc/run/dump/$2.txt; shift 2; : > $f; P=("$@")
for ((i = 0; i < ${#P[@]}; i += 8)); do
  A=("${P[@]:i:4}"); B=("${P[@]:i+4:4}"); a=(); for p in "${A[@]}"; do n=${p//[@~,+]/-}; a+=("$p=z-$n"); done; b=(); for p in "${B[@]}"; do n=${p//[@~,+]/-}; b+=("$p=z-$n"); done
  (LP=2 timeout 60 python3 dumps.py "${a[@]}" >> $f.log 2>&1) & sleep 3; [ ${#b[@]} -gt 0 ] && (LANE=b LP=2 timeout 60 python3 dumps.py "${b[@]}" >> $f.log 2>&1) & wait
  for p in "${A[@]}" "${B[@]}"; do [ -n "$p" ] && MOST=${MOST:-14} python3 dumpdiff.py z-${p//[@~,+]/-} >> $f 2>&1; done
done
