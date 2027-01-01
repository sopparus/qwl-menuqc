"""offdbg.py <port>: where a raise's offer gets lost"""
import os
import sys, httpx; from match import *
UP = 'http://127.0.0.1:8003'
b = httpx.Client(base_url=UP, timeout=30); b.post('/api/dev/login?username=Sim_Alpha'); b.headers['X-CSRF-Token'] = b.cookies.get('qwl_csrf') or ''; b.post('/api/queue/leave', json={})
urllib.request.urlopen(urllib.request.Request(API + '/_session?off', data=b'null')).read()
c = Client(f'od{PORT}', API, size=(960, 540)); c.wait(5); c.cmd('qwl_go play'); c.wait(1.2); log(); c.key('Return'); c.wait(2.5); print('\n'.join(l[:150] for l in log())); print(c.g('q_state', 'of_was', 'of_from', 'of_me', 'api_me', 'ui_t', 'ping_join', 'ping_phase'))
print(b.post('/api/queue/join', json={'modes': ['1on1']}).text); c.wait(6); print('\n'.join(l[:150] for l in log())); print(c.g('q_state', 'of_was', 'of_from', 'of_up', 'of_cap')); b.post('/api/queue/leave', json={}); c.cmd('qwl_go play'); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/offdbg.png')); print(c.errors()); c.close()
