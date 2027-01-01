"""prodwalk.py <proxy port> <k/n>: the pages with the real site's public data in them: script errors, answers that failed, a picture of each (review/prod/<page>.png)"""
import sys; from match import *
k, n = (int(x) for x in sys.argv[2].split('/')); O = Q/'review/prod'; O.mkdir(exist_ok=True); L = []
def add(p, vs, *args):
    for a in args or ('.',): L.extend((p, a, v) for v in vs)
if os.environ.get('PAGES'): L = [tuple((q.split() + ['.', '0'])[:3]) for q in os.environ['PAGES'].split('|')]
else:
    add('home', [0]); add('ladder', range(5)); add('clans', [0, 1]); add('tournaments', [0, 1]); add('active', [0]); add('recent', [0, 1]); add('schedule', range(3)); add('clips', [0, 1]); add('match', range(4), 7296, 7055, 7206, 1509); add('profile', range(7), 'Milton', 'Xterm', 'edvin')
    add('clan', range(4), '4on4/black-book', '4on4/furia-do-sertao', '2on2/dots'); add('event', range(6), 'draft-of-death-season-1', 'qwl-4on4-invitational-draft', '4on4-season-1')
L = L[k::n]; c = Client(f'pw{k}', API, size=(1600, 900)); c.wait(6); seen = set(); bad = 0
for p, a, v in L:
    c.cmd(f'qwl_go {p} {a} {v}'); c.wait(float(os.environ.get('SECS', 2.2))); c.shot(O/f"{p}-{str(a).replace('/', '_')}-{v}.png")
    for e in c.errors():
        if str(e) not in seen: seen.add(str(e)); bad += 1; print('SCRIPT ERROR', p, a, v, e, flush=True)
    st = [v[0] for v in c.ga([f'doc_st[{i}]' for i in range(48)]).values()]
    for i, s in enumerate(st):
        if s == '3':
            q = c.ga([f'doc_key[{i}]', f'doc_err[{i}]']); u, e = (v[0] for v in q.values())
            if (u, e) not in seen: seen.add((u, e)); print(f'answers with errors: {p} {a} {v}: {u} -> {e}', flush=True)
print(f'{k}: {len(L)} pages, {bad} script errors, alive {c.alive()}'); c.close()
