#!/usr/bin/env bash
# group.sh [name]...: the rig's scripts against the menu as it's built, three at a time, a line each; what they said: ~/qwl-menuqc/run/group/<name>.txt
cd ~/qwl-menuqc/review/rig; O=~/qwl-menuqc/run/group; mkdir -p $O; export O
one() { IFS='|' read -r n t p cmd <<< "$1"; T=$t; export T; local a=$(date +%s); case $cmd in @*) PYX=$HOME/qwleague/backend/api/.venv/bin/python ./with8002.sh $p ${cmd#@};; *) ./r.sh $p $cmd;; esac > $O/$n.txt 2>&1
 printf '%-14s %3s ok %2s FAIL %2s menu errors %4s s\n' $n $(grep -cE '^ *OK |ALL OK|: OK' $O/$n.txt) $(grep -cE '^ *FAIL |[0-9] FAIL|: FAIL' $O/$n.txt) $(grep -cE "Runtime|QC error|THE CLIENT DIED|Traceback|runaway loop|loaded 0" $O/$n.txt) $(($(date +%s) - a)); }
export -f one
while read -r l; do n=${l%%|*}; [ $# -gt 0 ] && [[ " $* " != *" $n "* ]] && continue; echo "$l"; done <<L | tr '\n' '\0' | xargs -0 -P ${LANES:-3} -I{} bash -c 'one "$1"' _ {}
stall-dead|140|8501|stall.py dead
stall-hang|140|8502|stall.py hang
stall-ready|140|8503|stall.py ready
stall-vote|140|8504|stall.py vote
stall-draw|140|8505|stall.py draw
room-0|90|8506|room.py 0 4
room-1|90|8507|room.py 1 4
room-2|90|8508|room.py 2 4
room-3|90|8509|room.py 3 4
away-a|75|8510|away.py 28961 28962 a
away-b|75|8511|away.py 28963 28964 b 30055
deadprx|75|8512|deadprx.py 28965
chal|60|8513|chal.py
late-custom|70|8514|lateon.py custom
late-started|70|8515|lateon.py started
pings-a|75|8516|pings.py a
pings-b|75|8517|pings.py b
pings-c|75|8518|pings.py c
pings-d|75|8519|pings.py d
pings-e|75|8520|pings.py e
min2|60|8521|min2.py
minimised|60|8522|minimised.py
cover-replay|60|8523|cover.py replay
cover-fetch|60|8524|cover.py fetch
cover-friends|60|8525|cover.py friends
cover-preview|60|8526|cover.py preview
ingame|65|8527|ingame.py a b
lights|60|8528|lights.py
invite|60|8529|@invite.py
schlive|60|8530|schlive.py
replay45|60|8531|replay.py q45
replay44|60|8532|replay.py q44
evil|70|8533|evil.py 28531
evil2-restart|60|8534|evil2.py restart
evil2-other|60|8535|evil2.py other
evil2-same|60|8536|evil2.py same
buy|60|8537|buy.py
miss|60|8538|miss.py
lat|60|8539|@lat.py
back|110|8540|back.py 1
back-game|60|8541|back.py 2
search|80|8542|search.py
tryout|75|8543|tryout.py
pvfound|75|8544|pvfound.py walk
dm|70|8545|@dm.py 1226,283 1226,213
L
