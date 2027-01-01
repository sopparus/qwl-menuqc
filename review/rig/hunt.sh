cd ~/qwl-menuqc/review/rig; PAGES='setup . 1|setup . 6|setup . 1|setup . 0|setup . 2|setup . 3|setup . 4|setup . 5|settings all 3' ./monkey.sh 42 $* 2>&1 | cut -c1-1500
