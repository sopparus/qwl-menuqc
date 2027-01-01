#!/usr/bin/env bash
# r.sh <proxy port> <script> <args>...: a script against the local API, its proxy started and stopped with it
cd ~/qwl-menuqc/review/rig; p=$1; s=$2; shift 2; python3 proxy.py $p > /dev/null 2>&1 & P=$!; sleep 1; cd ~/qwl-menuqc/review/rig; timeout ${T:-110} python3 $s $p "$@"; kill $P
