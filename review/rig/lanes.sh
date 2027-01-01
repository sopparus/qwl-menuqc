#!/usr/bin/env bash
# lanes.sh <script> <args>...: the script three times at once, told which it is (1/3 2/3 3/3), under the rig's lock
cd ~/qwl-menuqc/review/rig; s=$1; shift; exec 9> ~/qwl-menuqc/run/rig.lock; flock 9; for i in 1 2 3; do python3 $s $i/3 "$@" 9>&- & done; wait
