#!/usr/bin/env bash
# shot.sh fork|menu <name> "<startup args>" <second>... [WxH via SIZE=]: run a client in its own
# X server and grab its window at each of the given seconds: run/shots/<who>-<name>-<sec>.png
# (a second may be <sec>:x,y - a click there then, no picture; <sec>:x,y,x2,y2 a drag)
set -u
Q=$HOME/qwl-menuqc; who=$1 name=$2 cmds=$3; shift 3
size=${SIZE:-1600x900}; W=${size%x*} H=${size#*x}
bin=$Q/${ENG:-ezquake-master}/build/ezquake-linux-x86_64; [ $who = fork ] && bin=$Q/fork/build/ezquake-linux-x86_64
base=$Q/run/base-$who out=$Q/run/shots/$who-$name
export HOME=$Q/run/homes/$who-$name SDL_AUDIODRIVER=dummy SDL_VIDEODRIVER=x11 SDL_VIDEO_DRIVER=x11 LP_NUM_THREADS=3 LIBGL_ALWAYS_SOFTWARE=1
unset WAYLAND_DISPLAY
export QWL_API=${API:-http://127.0.0.1:8001} QWL_SESSION=$(sed 's/.*qwl_session=\([^ ]*\).*/\1/' $Q/run/session.txt) QWL_CSRF=$(sed 's/.*qwl_csrf=\([^ ]*\).*/\1/' $Q/run/session.txt)
mkdir -p $HOME
ls -d $base >/dev/null
export Q bin base out W H cmds ats="$*"
xvfb-run -a -s "-screen 0 $((W+40))x$((H+90))x24" bash -c '
 stdbuf -oL -eL $bin -basedir $base -nosound ${XARGS:-} -window -width $W -height $H +vid_vsync 0 +cl_maxfps 60 +cl_maxfps_menu 60 $cmds > $out.log 2>&1 & p=$!
 was=0; for a in $ats; do s=${a%%:*}; sleep $(echo "$s-$was" | bc); was=$s; case $a in *:*) python3 $Q/tools/clickat.py $(echo ${a#*:} | tr , " "); continue;; esac; w=$(xwininfo -root -tree | grep -o "0x[0-9a-f]* .*ezquake-linux" | head -1 | cut -d" " -f1); import -window ${w:-root} $out-$a.png; done
 kill $p; sleep 0.3; kill -9 $p 2>/dev/null; true' 2>/dev/null
