"""buy.py <port>: a purchase that gets no answer (Q31): is the shop stuck afterwards? The spend never reaches the brain (cut at the proxy)."""
import os
import sys, json; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); urllib.request.urlopen(urllib.request.Request(API + '/_patch', data=json.dumps({'/api/shop/balance': {'balance': 99999, 'runes': 99999, 'rune_balance': 99999}}).encode())).read()
c = Client(f'by{PORT}', API, size=(1600, 900)); c.wait(5.5); c.cmd('qwl_go shop'); c.wait(2); ctl(mode='cut', only='/api/shop/spend'); c.click(244, 140); c.wait(1.2)
V = ('sp_busy', 'sp_sel', 'sp_conf', 'rune_n', 'send_busy'); show = lambda w: print(f'{w:30}', dict(zip(V, c.g(*V))), flush=True)
c.click(349, 720); c.wait(1.2); show('item opened'); c.shot(S + 'buy2.png'); B = [float(x) for x in sys.argv[2:4]] or [1000, 700]
for k in range(2): c.click(*B); c.wait(.8); show(f'click {k + 1} on buy')
c.shot(S + 'buy3.png'); c.wait(3); show('3 s later'); c.shot(S + 'buy4.png'); ctl(mode='pass'); print([x for x in log() if 'spend' in x])
c.click(*B); c.wait(1); show('another try'); print([x for x in log() if 'spend' in x], c.errors()); c.close()
