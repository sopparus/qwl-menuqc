import os
import sys; import match as M; from match import *
put(None); ctl(demo=1); c = Client(f'try{PORT}', API); c.wait(5); c.cmd('qwl_go match 282 0'); c.wait(3); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/t1.png')); c.close()
