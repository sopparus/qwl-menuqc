"""cfg.py <port>: SETTINGS -> CONFIG's RUN buttons, one at a time: is the client still there after each, and whose API does it ask?"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/')
for nm, y in (('Reload Settings', 186), ('Save Settings', 212), ('Reset To Defaults', 238), ('Go To Console', 160)):
    put(None); c = Client(f'cf{PORT}', API); c.wait(5.5); c.cmd('qwl_go settings all 6'); c.wait(1.5); c.click(608, y); c.wait(4); a = c.alive(); print(f'{nm:20} alive {a}', c.g('scr', 'menu_open', 'api_down') if a else '', end=' ')
    if a: c.cmd('qwl_api'); c.wait(.3); print(re.findall(r'current value is "(http[^"]*)"', c.con())[-1:], end=' ')
    c.shot(S + f'cfg-{y}.png'); print(subprocess.run(['ps', '-o', 'stat,wchan:24,pcpu,nlwp', '-p', str(c.p.pid)], capture_output=True, text=True).stdout.split('\n')[1:2], c.errors(), repr(c.text()[-160:]) if not a else ''); c.close()
