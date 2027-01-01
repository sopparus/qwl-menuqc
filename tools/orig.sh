#!/usr/bin/env bash
# orig.sh <name part> [seconds]: the original's own pictures of the screens whose name has that in it -> run/shots/orig/
Q=$HOME/qwl-menuqc; mkdir -p $Q/run/shots/orig; n=o-$1
$Q/tools/shot.sh fork $n "+set qwl_autoshot_only $1 +set qwl_autoshot 1" ${2:-40}
find $Q/run/homes/fork-$n $Q/run/base-fork -name 'qwl_*.png' -newer $Q/run/shots/fork-$n.log -size +1k 2>/dev/null | grep -i screenshot | while read -r f; do cp "$f" $Q/run/shots/orig/; echo "$(basename "$f")"; done
