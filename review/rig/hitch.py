"""hitch.py <port>: how long the menu stands still as each page opens, the first time and the second (the time until it answers again); software drawing, so many times a real graphics card's"""
import sys; from rig import *
PORT = int(sys.argv[1]); c = Client(f'hitch{PORT}', f'http://127.0.0.1:{PORT}', size=(960, 540)); c.wait(12)
P = [('home', '.'), ('play', '.'), ('ladder', '.'), ('shop', '.'), ('clans', '.'), ('tournaments', '.'), ('active', '.'), ('recent', '.'), ('schedule', '.'), ('clips', '.'), ('profile', '.'), ('match', '233'), ('clan', '1'), ('event', '1'), ('settings', '.'), ('setup', '.')]
def ask():
    t = time.time(); c.g('ui_t'); return time.time() - t
base = sorted(ask() for i in range(9))[4]; print('rest', round(base * 1000), 'ms'); out = {}
for r in range(2):
    for p, a in P:
        c.cmd(f'qwl_go {p} {a} 0'); worst = max(ask() for i in range(7)); out.setdefault(p, []).append(round(worst * 1000)); c.wait(.25)
for p, v in out.items(): print(f'{p:12} {v[0]:5} {v[1]:5}')
print(c.errors() or 'no errors'); c.close()
