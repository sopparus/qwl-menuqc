"""mtpressread.py [all]: what mtpress.py found, a line a press, those that did nothing or went wrong first"""
import json, glob, sys
from rig import Q
R = {r['i']: r for n in ('press', 'again') for f in glob.glob(str(Q/f'run/mt/{n}-*.json')) for r in json.load(open(f))}; R = [R[i] for i in sorted(R)]; import collections; print(len(R), collections.Counter(r['res'] for r in R))
line = lambda r: f"{r['i']} {r['view']} | {r['name']} {r['f']:g} {r['s'][:30]} | {r['lab'][:30]} | {r['res']} | " + ' '.join(f'{k}:{a}>{b}' for k, (a, b) in r.get('chg', {}).items()) + (' SENT ' + ' ; '.join(r['sent']) if r.get('sent') else '') + (' NEW ' + ' / '.join(x[:26] for x in r['new'][:3]) if r.get('new') and not r.get('chg') else '') + (f" FAIL {r['err']}" if r.get('err') else '')
for r in R:
    if r['res'] != 'ok': print(line(r), r.get("look", ""), "look")
if len(sys.argv) > 1:
    print('---'); [print(line(r)) for r in R if r['res'] == 'ok' and not (r['name'] == 'A_TAB' and set(r.get('chg', {})) <= {'tab', 'sub', 'sc', 'max'} and r.get('chg'))]
