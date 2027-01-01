#!/usr/bin/env bash
# dd.sh <page>...: the menu built, both dumped (OLD=1: the original's kept if there), what differs (run/dump/dd.txt)
cd ~/qwl-menuqc; ( tools/build.sh & python3 review/rig/dumpmenu.py & wait ) 2>&1 | grep -i "error" && { echo "THE BUILD FAILED"; exit 1; }
cd review/rig; w=; [ "${OLD:-}" ] && w=-v; SHOT=1 python3 dumps.py $w "$@"; python3 dumpdiff.py "$@" | cut -c1-${CUT:-190} | tee ../../run/dump/dd.txt
