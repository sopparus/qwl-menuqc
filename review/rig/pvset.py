"""pvset.py: SET UP's preview on a client whose own server has KTX: no spawn markers, powerups in, practice mode; and again on the next map"""
import os
import sys, shutil; from match import *
put(None); c = Client('pv', API, size=(960, 540), args=('+sv_progtype', '1', '+set', 'k_spm_show', '1', '+set', 'k_pow', '0'))
shutil.copy(Q/'run/sv/ktx/qwprogs.so', c.B/'qw/qwprogs.so')
def now():
    n = len(c.con()); c.cmd('k_spm_show', 'k_pow', 'srv_practice_mode'); c.wait(.6); return re.findall(r'(k_spm_show|k_pow|srv_practice_mode)" is "([^"]*)"', c.con()[n:])
c.wait(6); c.cmd('qwl_go setup . 2')
for i in range(6): c.wait(2.5); print(now(), c.g('pv_try', 'pv_on', 'pv_map'), flush=True)
c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/pv.png'))
c.cmd('set k_spm_show 1', 'set k_pow 0', 'map dm3')
for i in range(4): c.wait(2.5); print('dm3', now(), c.g('pv_try'), flush=True)
c.cmd('qwl_go home'); c.wait(2); print(c.errors(), c.g('pv_on')); t = c.con(); print([l for l in t.split('\n') if 'progs' in l.lower() or 'practice' in l.lower() or 'powerups' in l.lower() or 'KTX' in l][:14]); c.close()
