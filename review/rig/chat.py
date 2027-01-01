"""chat.py <port> <x,y | key k | type text | wait s | shot n>...: the friends' panel on the monkey's database (port 8002 upstream), steps as told."""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'ch{PORT}', API, size=(1280, 720)); c.wait(5.5)
for a in sys.argv[2:]:
    k, _, v = a.partition(' ')
    if k == 'go': c.cmd('qwl_go ' + v); c.wait(1.6)
    elif k == 'key': c.key(v); c.wait(.25)
    elif k == 'type': [c.key('space' if ch == ' ' else ch) for ch in v]; c.wait(.3)
    elif k == 'wait': c.wait(float(v))
    elif k == 'shot': c.shot(S + f'chat-{v}.png')
    else: x, y = k.split(','); c.click(int(x), int(y)); c.wait(.9)
    e = c.errors(); e and print(a, e)
print([l[8:130] for l in log() if 'friends' in l or 'chat' in l or 'comment' in l][-6:]); c.close()
