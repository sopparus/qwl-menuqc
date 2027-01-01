#!/usr/bin/env bash
# pairs.sh <name> "<the original's clicks, shot.sh's way, the last a second to picture it>" "<ours: qwl_go's words; more steps.py ones after a |>": the same page in both, same data, 1600x900 -> run/pairs/<name>.png (theirs over ours)
cd ~/qwl-menuqc; n=$1; last=${2##* }; P=${PORT:-8630}; O=$HOME/qwl-menuqc/run/pairs
SIZE=1600x900 API=http://127.0.0.1:8001 timeout 60 tools/shot.sh fork pr-$n "" $2 > /dev/null 2>&1 &
IFS='|' read -ra more <<< "$3"; a=("go ${more[0]}"); for m in "${more[@]:1}"; do a+=("$m"); done
(cd review/rig; T=55 SIZE=1600x900 ./r.sh $P steps.py "wait 3" "${a[@]}" "wait ${W8:-3}" "shot pr-$n" > $O-$n.txt 2>&1 || true) &
wait
python3 - $n $last <<'P'
import sys, os; from PIL import Image
n, l = sys.argv[1:]; Q = os.path.expanduser('~/qwl-menuqc/'); a = Image.open(f'{Q}run/shots/fork-pr-{n}-{l}.png').convert('RGB'); b = Image.open(os.path.expanduser(f'~/qwl-menuqc/run/tmp/st-pr-{n}.png')).convert('RGB').crop((3, 39, 1603, 939))
a.save(f'{Q}run/pairs/{n}-o.png'); b.save(f'{Q}run/pairs/{n}-v.png'); o = Image.new('RGB', (1600, 1806), (60, 0, 60)); o.paste(a, (0, 0)); o.paste(b, (0, 906)); o.save(f'{Q}run/pairs/{n}.png'); print(n, 'done')
P
