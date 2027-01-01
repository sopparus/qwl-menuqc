#!/usr/bin/env bash
# snap.sh <name> <page..>: pictures of the menu's pages with the script checked, in one sheet for looking at
cd ~/qwl-menuqc; n=$1; shift; o=$HOME/qwl-menuqc/run/tmp
rm -f run/shots/menu-pg-*.log; ENG=${ENG:-ezquake-dbg} AT=${AT:-6} tools/pages.sh $o/$n.png "$@" >/dev/null 2>&1
tools/trace.sh run/shots/menu-pg-*.log 2>&1 | grep -v 'no error'; mogrify -resize ${SHEET:-1700x} $o/$n.png; echo $o/$n.png
