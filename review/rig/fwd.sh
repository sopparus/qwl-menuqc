#!/usr/bin/env bash
# fwd.sh <port>: a real qwfwd on this machine only, telling no master of itself (built from ~/qwfwd into the scratch folder); its pid printed
S=$HOME/qwl-menuqc/run/tmp; cd $S/fwd && exec ../qwfwd-build/qwfwd $1 127.0.0.1 > fwd.log 2>&1 < /dev/null
