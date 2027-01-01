#!/usr/bin/env python3
"""ask.py [-n chars] <path>... : what the relay answers the menu, as the signed-in test player."""
import json, sys, urllib.request, os
R = os.path.expanduser('~/qwl-menuqc/run')
tok = open(R + '/base-menu/qw/data/qwleague_menu.txt').read().strip()
n = 900; a = sys.argv[1:]
if a[:1] == ['-n']: n = int(a[1]); a = a[2:]
def short(v, d=0):
    if isinstance(v, list): return [short(x, d + 1) for x in v[:1]] + ([f'...{len(v)}'] if len(v) > 1 else [])
    if isinstance(v, dict): return {k: short(x, d + 1) for k, x in v.items() if not k.endswith('_on')}
    return v
for p in a:
    r = urllib.request.Request('http://127.0.0.1:8001/api/menu/call', json.dumps({'v': 1, 'token': tok, 'method': 'GET', 'path': p, 'local': '2026-12-22_14-30'}).encode(), {'content-type': 'application/json'})
    j = json.load(urllib.request.urlopen(r))
    print('##', p, '' if j['ok'] else (j['code'], j['error'])); print(json.dumps(short(j['data']))[:n])
