#!/usr/bin/env bash
# pk3test.sh <display> <name> <basedir> [arguments...]: a client started on a folder as it is; pictures at 6 and 13 s
cd ~/qwl-menuqc; n=$1 name=$2 B=$3; shift 3; Xvfb :$n -screen 0 1600x900x24 >/dev/null 2>&1 & x=$!; sleep .7; cd ~/qwl-menuqc; mkdir -p run/homes/$name
export DISPLAY=:$n HOME=$PWD/run/homes/$name LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=2 SDL_AUDIODRIVER=dummy SDL_VIDEODRIVER=x11 SDL_VIDEO_DRIVER=x11; unset WAYLAND_DISPLAY
${ENG:-ezquake-master}/build/ezquake-linux-x86_64 -basedir $PWD/$B -condebug -window -width 1600 -height 900 -conwidth 640 +pr_enable_uriget 1 "$@" > run/shots/$name.log 2>&1 & c=$!
sleep 6; import -window root run/shots/$name-6.png; sleep 7; import -window root run/shots/$name-13.png; kill $c $x
