#!/usr/bin/env bash
# shots.sh <out.png> <mock>:<seconds>... : the QC menu in each made-up state, a sheet of them (3 at a time)
cd ~/qwl-menuqc; out=$1; shift; f=()
for a in "$@"; do m=${a%%:*} t=${a#*:}; n=${m//_/-}; tools/shot.sh menu $n "+qwl_mock ${m//_/ }" ${t//,/ } & 
 for x in ${t//,/ }; do f+=(run/shots/menu-$n-$x.png); done; while [ $(jobs -rp | wc -l) -ge 3 ]; do sleep 0.3; done; done; wait
montage "${f[@]}" -tile 2x -depth 8 -geometry 1000x+4+4 $out
