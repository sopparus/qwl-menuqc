#!/usr/bin/env bash
# the backend's whole suite in 5 parts side by side, each with a scratch dir of its own
cd ~/qwl-menuqc/brain/backend/api; PY=~/qwleague/backend/api/.venv/bin/python; O=$(mktemp -d); export PYTHONDONTWRITEBYTECODE=1
for i in 0 1 2 3 4; do f=$(ls tests/test_*.py | awk "NR%5==$i"); (TMPDIR=$(mktemp -d -p $O) nice $PY -m pytest -q -p no:cacheprovider -W ignore $f > $O/$i.txt 2>&1; echo "part $i exit $?" >> $O/$i.txt) & done; wait
for i in 0 1 2 3 4; do grep -E '^(FAILED|ERROR)|passed|failed|part ' $O/$i.txt | tail -12; done; echo $O
