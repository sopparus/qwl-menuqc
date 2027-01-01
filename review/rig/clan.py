"""clan.py <proxy port> [x,y ...]: Blaze's own clan as its captain, then each click with a picture"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read(); c = Client(f'cl{PORT}', API, size=(1600, 900)); c.wait(6); pg = os.environ.get('PG', 'clan 1 0'); c.cmd('qwl_go ' + pg); c.wait(2.5); c.shot(S + 'cl-0.png'); n = 0
for a in sys.argv[2:]:
    n += 1
    if a[0] == '=': [c.key({'_': 'underscore', ' ': 'space'}.get(k, k)) for k in a[1:]]
    elif a[0] == '+': c.key(a[1:])
    elif a[0] == ':': c.cmd(a[1:])
    else: x, y, *b = a.split(','); c.click(int(x), int(y), *(int(q) for q in b))
    c.wait(.9); c.shot(S + f'cl-{n}.png'); print(n, a, c.g('over', 'over_was', 'fld_on', 'send_busy', 'send_err'), c.errors())
print([l[8:150] for l in log() if 'POST' in l or 'DELETE' in l or 'PATCH' in l][-8:]); c.close()
