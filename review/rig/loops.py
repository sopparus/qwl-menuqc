"""loops.py: every loop in the menu's source whose length can come from a number in the server's answer with nothing holding it (100,000 statements and the menu is
unloaded). Follows the number through variables, globals and calls; bound(…) and min(…) stop it."""
import re, pathlib
S = pathlib.Path(__file__).parents[2]/'menu/src'; SRC = re.compile(r'\b(JF|json_get_float|stof|JFn)\s*\(')
HEAD = re.compile(r'^(?:var\s+)?(?:float|void|vector|string|entity)\s*\(([^()]*)\)\s*([A-Za-z_]\w*)\s*=\s*\{', re.M)
def nocom(t): return re.sub(r'//[^\n]*', '', re.sub(r'"(?:\\.|[^"\\])*"', '""', t))
def close(t, i):
    d = 1
    while d and i < len(t): d += {'(': 1, ')': -1}.get(t[i], 0); i += 1
    return i
def split(a):
    out = []; d = 0; c = ''
    for ch in a:
        if ch == ',' and not d: out.append(c); c = ''; continue
        d += {'(': 1, '[': 1, ')': -1, ']': -1}.get(ch, 0); c += ch
    return out + [c]
F = {}
for f in sorted(S.glob('*.qc')):
    t = nocom(f.read_text(errors='replace')); h = [(m.start(), m.end(), m.group(2), m.group(1)) for m in HEAD.finditer(t)] + [(len(t), 0, '', '')]
    for (a, e, n, ps), nx in zip(h, h[1:]):
        b = t[e:nx[0]]; loc = {w for m in re.finditer(r'\blocal\s+\w+\s+([^;]*);', b) for w in re.findall(r'[A-Za-z_]\w*', re.sub(r'=[^,;]*', '', m.group(1)))}
        P = [p.split()[-1] for p in ps.split(',') if p.strip()]
        F[n] = dict(file=f.name, line=t[:a].count('\n') + 1, t=t, off=e, body=b, P=P, loc=loc | set(P), taint=set(),
                    sets=[(m.group(1), m.group(2)) for m in re.finditer(r'(?<![\w.\]])([A-Za-z_]\w*)(?:\[[^\]]*\])?\s*[-+*/]?=(?!=)\s*([^;=]*(?:==[^;=]*|<=[^;=]*|>=[^;=]*|!=[^;=]*)*)', b)])
G = set(); RET = set()
def dirty(x, f):
    while True:      # (what bound(), min(), JLen() and the like give is held; so is a test)
        m = re.search(r'\b(bound|min|JLen|strlen|Nil|sin|cos|Hot|Hit|J|JAt|D|TierOf|ModeOf|strcat|ftos)\s*\(', x)
        if not m: break
        x = x[:m.start()] + ' 0 ' + x[close(x, m.end()):]
    if re.search(r'[<>]=?|==|!=|&&|\|\||!', x) and '?' not in x: return False
    if SRC.search(x): return True
    for w in re.finditer(r'(?<!\.)\b([A-Za-z_]\w*)\b\s*(\()?', x):
        n = w.group(1)
        if w.group(2):
            if n in RET: return True
        elif n in f['taint'] or (n not in f['loc'] and n in G): return True
    return False
while True:
    ch = 0
    for n, f in F.items():
        for v, x in f['sets']:
            if v in f['taint'] if v in f['loc'] else v in G: continue
            if dirty(x, f): (f['taint'] if v in f['loc'] else G).add(v); ch += 1
        if n not in RET and any(dirty(m.group(1), f) for m in re.finditer(r'\breturn\b([^;]*);', f['body'])): RET.add(n); ch += 1
        for m in re.finditer(r'\b([A-Za-z_]\w*)\s*\(', f['body']):
            c = F.get(m.group(1))
            if not c: continue
            for p, x in zip(c['P'], split(f['body'][m.end():close(f['body'], m.end()) - 1])):
                if p not in c['taint'] and dirty(x, f): c['taint'].add(p); ch += 1
    if not ch: break
tot = 0; hit = 0; WHY = {}
def why(v, f, seen):      # the assignments that let the number in
    if (f['file'], v) in seen: return []
    seen.add((f['file'], v)); out = []
    for g in ([f] if v in f['loc'] else F.values()):
        if v not in f['loc'] and v in g['loc']: continue
        for w, x in g['sets']:
            if w == v and dirty(x, g): out.append(f"{v} = {' '.join(x.split())[:120]}  ({g['file']})")
    if v in f['P']:
        for g in F.values():
            for m in re.finditer(r'\b' + f['name'] + r'\s*\(', g['body']):
                q = split(g['body'][m.end():close(g['body'], m.end()) - 1]); i = f['P'].index(v)
                if i < len(q) and dirty(q[i], g): out.append(f"{v} <- {f['name']}(… {' '.join(q[i].split())[:80]} …)  ({g['file']})")
    return out
for n, f in F.items(): f['name'] = n
for n, f in F.items():
    b = f['body']
    for m in re.finditer(r'\b(for|while)\s*\(', b):
        c = b[m.end():close(b, m.end()) - 1]; q = c.split(';'); cond = q[1] if m.group(1) == 'for' and len(q) >= 3 else c; tot += 1
        own = set(re.findall(r'([A-Za-z_]\w*)\s*(?:\+\+|--|\+=|-=|=)', c)); held = 0; bad = []
        for x in re.split(r'&&', cond):
            if not re.search(r'[<>]', x) or '||' in x: continue
            y = re.split(r'[<>]=?', x)
            up = [z for z in y if not (set(re.findall(r'[A-Za-z_]\w*', z)) & own)] or y[1:]
            if any(dirty(z, f) for z in up): bad += [w for z in up for w in re.findall(r'[A-Za-z_]\w*', z) if w in f['taint'] or (w not in f['loc'] and w in G)] or [' '.join(x.split())]
            else: held = 1      # (another test of the same loop ends it)
        if bad and not held:
            hit += 1
            for w in dict.fromkeys(bad): WHY.setdefault((w if w not in f['loc'] else f"{n}.{w}"), [w, f, []])[2].append(f"{f['file']}:{f['t'][:f['off'] + m.start()].count(chr(10)) + 1}")
for k, (w, f, at) in sorted(WHY.items(), key=lambda x: x[1][2][0]):
    print(f"{k}  i {' '.join(at[:6])}{' …' if len(at) > 6 else ''}")
    for l in list(dict.fromkeys(why(w, f, set())))[:5]: print('     ', l)
print(f'{tot} loops, {hit} to look at, {len(WHY)} numbers')
