#!/usr/bin/env bash
# with.sh <proxy port> <upstream> <script> <args>...: a script with its proxy before the API named
cd ~/qwl-menuqc/review/rig; p=$1; up=$2; shift 2; python3 proxy.py $p $up > /dev/null 2>&1 & P=$!; sleep 1; cd ~/qwl-menuqc/review/rig; s=$1; shift; timeout ${T:-100} python3 $s $p "$@"; kill $P
