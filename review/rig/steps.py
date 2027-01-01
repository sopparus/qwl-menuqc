"""steps.py <port> <step>...: a page and what's pressed on it, as told: "go <page args>", "x,y" a click, "wheel x,y n" (n down, -n up), "type <text>", "key <k>", "wait <s>", "shot <n>", "g a,b" the menu's variables, "cmd <console>"; what's sent to the API is told"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'st{PORT}', API, size=tuple(map(int, os.environ.get('SIZE', '1280x720').split('x')))); c.wait(5.5); log(); K = {' ': 'space', ':': 'colon', '-': 'minus', '.': 'period', ',': 'comma', '!': 'exclam'}
for a in sys.argv[2:]:
    k, _, v = a.partition(' ')
    if k == 'go': c.cmd('qwl_go ' + v); c.wait(2)
    elif k == 'cmd': c.cmd(v); c.wait(.8)
    elif k == 'key': c.key(v); c.wait(.35)
    elif k == 'type': [c.key(K.get(ch, ch)) for ch in v]; c.wait(.4)
    elif k == 'wait': c.wait(float(v))
    elif k == 'ctl': ctl(**dict(x.split('=') for x in v.split()))
    elif k == 'to': n, w, t = v.split(); e_ = time.time() + float(t); [c.wait(.3) for i in range(400) if time.time() < e_ and c.g(n)[0] != w]; print('  ', n, c.g(n), flush=True)
    elif k == 'wheel': xy, n = v.split(); x, y = map(int, xy.split(',')); [(c.click(x, y, b=5 if int(n) > 0 else 4, hold=.03), c.wait(.06)) for i in range(abs(int(n)))]; c.wait(.8)
    elif k == 'g': print('  ', dict(zip(v.split(','), c.g(*v.split(',')))), flush=True)
    elif k == 'shot': c.shot(S + f'st-{v}.png')
    else: x, y = k.split(','); c.click(int(x), int(y), hold=.15); c.wait(.9)
    e = c.errors(); e and print('FAIL', a, e, flush=True)
print('sent:', [l.split(None, 1)[1][:110] for l in log() if re.search(r'(POST|PUT|PATCH|DELETE) /api/(?!menu/state|chat/typing)', l)]); print('alive', c.alive()); c.close()
