#!/usr/bin/env bash
# build.sh: the menu's QuakeC, its brackets seen to, into menu/menu.dat
cd ~/qwl-menuqc/menu/src && python3 ../../tools/parens.py $(grep qc progs.src) && ../../tools/fteqcc64 2>&1 | grep -A1 -B1 'error\|warning\|numpr_globals\|used\|Compile' | grep -v '^compiling\|^--'
