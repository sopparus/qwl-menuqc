#!/usr/bin/env bash
# build-csqc.sh: the client QC: the preview's into the menu's base folder and beside menu.dat, the match servers' into the local test server's
cd ~/qwl-menuqc/menu/csqc; for s in progs.src match.src; do ../../tools/fteqcc64 -srcfile $s 2>&1 | grep -i 'error\|warning'; done; cp ../../run/base-menu/qw/qwlpreview.dat ..; cp ../../run/sv/ktx/csprogs.dat ../qwlmatch.dat; python3 ../../tools/progchk.py ../*.dat
