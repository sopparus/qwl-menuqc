"""voiceset.py <port>: SET UP's VOICE page and SETTINGS' CONFIG rows pressed: does each setting take? (Values as the engine has them.)"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'vs{PORT}', API, size=(1600, 900)); c.wait(5); c.cmd('developer 1')
def cv(n):
    k = len(c.con()); c.cmd(n); e = time.time() + 5
    while time.time() < e:
        c.wait(.15); m = re.findall(r'current value is "(.*?)"', c.con()[k:])
        if m: return m[-1]
    return '?'
if len(sys.argv) < 3: c.cmd('qwl_go setup . 5'); c.wait(1.5); c.shot(S + 'vs0.png'); c.cmd('qwl_go settings all 7'); c.wait(1.5); c.shot(S + 'vs1.png'); c.close(); sys.exit()
page = None
for a in sys.argv[2:]:      # page:tab:x,y:cvar[:x2,y2 a drag's end]
    pg, tab, xy, name, *to = a.split(':'); x, y = map(int, xy.split(','))
    if page != (pg, tab): page = (pg, tab); c.cmd(f'qwl_go {pg} {"." if pg == "setup" else "all"} {tab}'); c.wait(1.3)
    was = cv(name); c.click(x, y, hold=.35); c.wait(.5); now = cv(name); print('OK  ' if now != was else 'FAIL ', name, was, '->', now, flush=True)
c.shot(S + 'vs2.png'); print('refused without a word:', len(re.findall(r'cvar_set (\S+) refused', c.con())), sorted(set(re.findall(r'cvar_set (\S+) refused', c.con())))); print(c.errors() or 'no errors'); c.close()
