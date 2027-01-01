"""mtdoc.py: the lists at the end of review/MENYTEST.md, from what mtlist.py, mtpress.py, mtset.py, mtkeys.py and mtmatch.py found (run/mt/): all between its two marks, what's written by hand above them left"""
import json, glob, re, collections; from rig import Q
def load(n): return [json.load(open(f)) for f in sorted(glob.glob(str(Q/f'run/mt/{n}-[0-9].json')))]
import mtlist
WHAT = json.load(open(Q/'review/rig/mtnames.json')) if (Q/'review/rig/mtnames.json').exists() else {}
def cell(s): return re.sub(r'\s+', ' ', str(s)).replace('|', '/').strip()
def did(r):
    c = r.get('chg', {}); o = []
    if 'scr' in c: o.append(f"to {c['scr'][1]}")
    if 'over' in c: o.append(f"the box {c['over'][1]} opens" if c['over'][1] else f"the box {c['over'][0]} closes")
    if 'drop' in c: o.append('list opens' if c['drop'][1] else 'list closes')
    if 'fld' in c and c['fld'][1]: o.append('the field takes text')
    if 'arg' in c and 'scr' not in c: o.append(f"shows {c['arg'][1]}")
    if ('tab' in c or 'sub' in c) and 'scr' not in c: o.append('changes tab')
    if c.get('open', [0, '1'])[1] == '0': o.append('the menu closes')
    if r.get('sent'): o.append('asks ' + ', '.join(dict.fromkeys(re.sub(r'\?.*', '', s) for s in r['sent'][:2])))
    if not o and (r.get('new') or r.get('gone')): o.append('the page changes')
    if not o and r.get('pics'): o.append('the picture changes')
    return '; '.join(o)
out = []; L = {k: v for d in load('list') for k, v in d.items()}; P = {r['i']: r for n in ('press', 'again') for d in load(n) for r in d}; P = [P[i] for i in sorted(P)]; by = collections.defaultdict(list); [by[r['view']].append(r) for r in P]
ov = {tuple(x) for x in (json.load(open(Q/'review/rig/mtjudged.json')) if (Q/'review/rig/mtjudged.json').exists() else [])}
out += ['## Pages, tabs and boxes: every button', '', 'A row per kind of button and view; "×n" is how many alike there were (rows in a list), one or two of them pressed. A button that is the same on several views is pressed on the first.', '']
for v in mtlist.VIEWS:
    if v not in L or v not in by: continue
    out += [f'### `{v}`', '', '| Button | What | Outcome |', '|---|---|---|']; n = collections.Counter(h['name'] for h in L[v]['h'])
    for r in by[v]:
        res = r['res']; j = [x[2] for x in ov if x[0] in ('*', v) and re.fullmatch(x[1], f"{r['name']} {r['f']:g} {r['s']}")]
        if res != 'ok' and j: res = j[0]
        out.append(f"| {cell(r['lab'])[:48] or '(picture)'} | {cell(WHAT.get(r['name'], r['name']))}{' ×' + str(n[r['name']]) if n[r['name']] > 1 else ''} | {'OK' if r['res'] == 'ok' else cell(res)}{': ' + cell(did(r))[:110] if r['res'] == 'ok' and did(r) else ''} |")
    out.append('')
S = [o for d in load('set') for o in d]
if S:
    out += ['## SETTINGS: every row', '', 'Changed with real presses, read in ezQuake, saved, Quake restarted, read again.', '', '| Row | Variable | Before | After | After a restart | Outcome |', '|---|---|---|---|---|---|']
    for o in S:
        a, b = o.get('before') or {}, o.get('after') or {}; k = next(iter(a), o['var']); out.append(f"| {cell(o['lab'])} | `{cell(o['var'])}` | {cell(a.get(k, ''))} | {cell(b.get(k, ''))} | {cell(o['kept'][1] if isinstance(o.get('kept'), list) else o.get('kept', ''))} | {cell(o['res'])} |")
    out.append('')
M = [r for d in load('match') for r in d]
if M:
    out += ['## The match\'s screens: every button', '', '| Screen | Button | Outcome |', '|---|---|---|'] + [f"| {cell(r['state'])} | {cell(r['lab'])[:40] or '(picture)'} (`{r['name']}`) | {'OK' if r['res'] == 'ok' else r['res']}{': ' + cell(did(r))[:110] if did(r) else ''} |" for r in M] + ['']
f = Q/'review/MENYTEST.md'; A, B = '<!-- lists: mtdoc.py -->', '<!-- end -->'; t = f.read_text(); a, rest = t.split(A); f.write_text(a + A + '\n\n' + '\n'.join(out) + '\n' + B + rest.split(B)[-1])
print(len(P), 'presses', collections.Counter(r['res'] for r in P), len(S), 'settings', len(M), 'in the match')
