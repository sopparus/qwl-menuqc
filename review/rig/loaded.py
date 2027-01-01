"""loaded.py <proxy port> [k/n]: every page of the walk: which of its answers came back as an error (a page that only shows a failure proves nothing)."""
import sys, re; from match import *
src = (Q/'review/rig/walk.py').read_text(); L = []
def add(p, vs, arg='.', ov=''): L.extend((p, arg, f'{v} {ov}'.strip()) for v in vs)
for l in src.split('\n'):
    if l.startswith('    add('): exec(l.strip())
k, n = (int(x) for x in (sys.argv[2] if len(sys.argv) > 2 else '0/1').split('/')); L = [p for i, p in enumerate(L) if i % n == k % n]
put(None); c = Client(f'ld{PORT}', API, size=(1280, 720)); c.wait(6); seen = set(); bad = 0
for p, a, v in L:
    c.cmd(f'qwl_go {p} {a} {v}'); c.wait(1.6); st = [v[0] for v in c.ga([f'doc_st[{i}]' for i in range(48)]).values()]
    for i, s in enumerate(st):
        if s == '3':
            q = c.ga([f'doc_key[{i}]', f'doc_err[{i}]']); u, e = (v[0] for v in q.values())
            if (u, e) not in seen: seen.add((u, e)); bad += 1; print(f'{p} {a} {v}: {u} -> {e}', flush=True)
print(len(L), 'pages,', bad, 'answers with errors', c.errors()); c.close()
