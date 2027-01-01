"""mt.py: the button by button test. "mt.py build": the menu built out in run/dump-mt, telling on asking (qwl_dump) all that a frame draws AND all that can be pressed in it (H lines).
As a module: T = MT(lane) gives an API of its own on a copy of the database, the proxy and a client with that menu; T.view(cmd) a page as it's drawn: its texts, its presses."""
import os, sys, re, json, time, shutil, subprocess, pathlib, sqlite3, urllib.request, atexit
sys.path.insert(0, str(pathlib.Path(__file__).parent)); import dumpmenu; from rig import Client, Q
D = str(Q) + '/run/dump-mt/'
def build():
    dumpmenu.D = D; os.makedirs(D, exist_ok=True); assert dumpmenu.main()
    n = 0
    for f in pathlib.Path(D + 'src').glob('*.qc'):
        t = f.read_text('latin1'); u = t
        if f.name == 'kit.qc': u = u.replace('float  act_n;\nfloat  act_k[512], act_f[512];\nstring act_s[512];\n', ''); assert u != t
        if f.name == 'ui.qc':
            u = u.replace('void(float id, vector p, vector z) Hit = {\n	local vector q, e;\n	if (ui_inert || ui_alpha < 0.3) return;\n	q = SP(p); e = SP(p + z);\n', '''float  act_n;
float  act_k[512], act_f[512];
string act_s[512];
void(float id, vector p, vector z) Hit = {
	local vector q, e;
	if (ui_inert || ui_alpha < 0.3) return;
	q = SP(p); e = SP(p + z);
	if (dump_f) { if (id >= 128) Dump("H", strcat(ftos(id), "~", ftos(act_k[id - 128]), "~", strcat(ftos(act_f[id - 128]), "~", act_s[id - 128])), q, e - q, 0, '0 0 0', ui_alpha); else Dump("H", ftos(id), q, e - q, 0, '0 0 0', ui_alpha); }
'''); assert u != t
        elif f.name == 'main.qc':
            u = u.replace('DumpFrame();', 'DumpFrame(); if (dump_f) fputs(dump_f - 1, strcat("Z\\t", ftos(scr), "\\t", strcat(ftos(pg_tab[scr]), "\\t", ftos(pg_sub[scr]), "\\t", strcat(over, "\\t", drop_on, "\\t", strcat(fld_on, "\\t", pg_arg, "\\t", strcat(ftos(menu_open), "\\t", ftos(q_state), "\\t", strcat(ftos(sc_to), "\\t", ftos(sc_max), "\\n")))))));', 1); assert u != t
            u = u.replace('hit_next = 0;', 'hit_next = 0; if (dump_f) Dump("X", "x", \'0 0 0\', \'0 0 0\', 0, \'0 0 0\', 1);')
        else: u = u.replace('hit_next = 0;', 'hit_next = 0; if (dump_f) Dump("X", "x", \'0 0 0\', \'0 0 0\', 0, \'0 0 0\', 1);')
        n += u != t; f.write_text(u, 'latin1')
    r = subprocess.run([str(Q/'tools/fteqcc64')], cwd=D + 'src', capture_output=True, text=True); print(n, 'files;', *[l for l in (r.stdout + r.stderr).split('\n') if re.search('error|Compile|globals', l)][-4:], sep='\n')
KIND = {}
for f in (Q/'menu/src').glob('*.qc'):
    for m in re.finditer(r'const float ((?:A|P|PP|SP|CP|PC|MP|CU|TP|PO|HE|SE|SU|PY|OF|SG|LC|MS|RM|VO|RC|H)_[A-Z0-9]+) = (\d+);', f.read_text('latin1')):
        KIND.setdefault((int(m[2]), m[1].startswith('H_')), []).append(m[1])
def kname(k, h=False):
    n = KIND.get((k, h), [str(k)]); n = [x for x in n if not (x.startswith('RC_') and k < 100)] or n; return '/'.join(n[:2])
class V:      # a frame: .t its texts (s, x, y, w, h), .h its presses {id,k,f,s,x,y,w,h (what's to be seen of it), at (where to press), lab}
    def __init__(s, path):
        s.t = []; s.h = []; s.pics = []; order = []
        for l in open(path, encoding='latin1'):
            c = l.rstrip('\n').split('\t')
            if c[0] == 'S': s.px, s.cw, s.ch = map(float, c[1:4]); continue
            if c[0] == 'Z': s.st = dict(zip(('scr', 'tab', 'sub', 'over', 'drop', 'fld', 'arg', 'open', 'q', 'sc', 'max'), c[1:])); s.st['scr'] = PAGES[int(s.st['scr'])]; continue
            if len(c) < 11: continue
            x, y, w, h = map(float, c[1:5]); a = float(c[7]); cl = c[9].split(); n = '\t'.join(c[10:])
            if cl[0] != '0': x0, y0, x1, y1 = max(x, float(cl[1])), max(y, float(cl[2])), min(x + w, float(cl[3])), min(y + h, float(cl[4]))
            else: x0, y0, x1, y1 = x, y, x + w, y + h
            if c[0] == 'X': order = []; s.t = [q for q in s.t]; continue
            if c[0] in 'DB': s.t.append(dict(s=n, x=x, y=y, w=w, h=h, a=a, clip=(x0, y0, x1, y1), k=c[0]))
            elif c[0] == 'P': s.pics.append((n, x, y, w, h, a))
            elif c[0] == 'H' and x1 > x0 + 1 and y1 > y0 + 1:
                p = n.split('~', 3); d = dict(id=int(float(p[0])), x=x0, y=y0, w=x1 - x0, h=y1 - y0)
                if len(p) > 1: d.update(k=int(float(p[1])), f=float(p[2]), s=p[3])
                else: d.update(k=None, f=0, s='')
                order.append(d)
        s.h = order
    def presses(s, W, H):      # with a place on each that nothing drawn later covers; those that have none are left out
        out = []
        for i, d in enumerate(s.h):
            if d['id'] == 1: continue
            at = None
            for fx, fy in ((.5, .5), (.25, .5), (.75, .5), (.5, .2), (.5, .8), (.1, .1), (.9, .9), (.05, .5), (.95, .5)):
                x, y = d['x'] + d['w'] * fx, d['y'] + d['h'] * fy
                if not (1 <= x < W - 1 and 1 <= y < H - 1): continue
                if not any(e['x'] <= x < e['x'] + e['w'] and e['y'] <= y < e['y'] + e['h'] for e in s.h[i + 1:]): at = (round(x), round(y)); break
            if not at: continue
            lab = [t for t in s.t if t['a'] > .1 and t['x'] + t['w'] / 2 >= d['x'] - 2 and t['x'] + t['w'] / 2 <= d['x'] + d['w'] + 2 and t['y'] + t['h'] / 2 >= d['y'] - 2 and t['y'] + t['h'] / 2 <= d['y'] + d['h'] + 2]
            out.append(dict(d, at=at, lab=' '.join(t['s'] for t in lab)[:70], name=kname(d['k']) if d['k'] is not None else kname(d['id'], True)))
        return out
    def texts(s): return [t['s'] for t in s.t if t['a'] > .1]
class MT:
    def __init__(s, lane, size=(1280, 720), eng=None, dump=True, fresh=True, **kw):
        s.lane, s.size = lane, size; s.api = 8020 + lane; s.port = 8120 + lane; s.dir = Q/f'run/data-mt{lane}'; (s.dir/'demos').mkdir(parents=True, exist_ok=True); db = s.dir/'menu.db'
        if fresh or not db.exists():
            [f.unlink() for f in s.dir.glob('menu.db*')]; a = sqlite3.connect(Q/'run/data/menu.db'); b = sqlite3.connect(db); a.backup(b); a.close(); b.close(); seed = 1
        else: seed = 0
        s.env = dict(os.environ, QWL=str(Q), QWLEAGUE_DB_PATH=str(db), QWLEAGUE_DEMOS_DIR=str(s.dir/'demos'), QWLEAGUE_DEV_MODE='1', QWLEAGUE_DEV_OPEN_LOGIN='1', QWLEAGUE_MATCHMAKING_DISABLED='', QWLEAGUE_PUBLIC_URL=f'http://127.0.0.1:{s.api}', QWLEAGUE_API=f'http://127.0.0.1:{s.api}', PYTHONDONTWRITEBYTECODE='1')
        s.db = db; s.pr = []; atexit.register(s.stop)
        if seed: subprocess.run([s.env.get('PY', 'python3'), str(Q/'tools/seed.py')], env=s.env, stdout=subprocess.DEVNULL, check=True)      # (its days counted from now)
        s.pr.append(subprocess.Popen([str(pathlib.Path.home()/'qwleague/backend/api/.venv/bin/python'), '-m', 'uvicorn', 'main:app', '--host', '127.0.0.1', '--port', str(s.api)], cwd=Q/'brain/backend/api', env=s.env, stdout=open(Q/f'run/api-mt{lane}.log', 'wb'), stderr=subprocess.STDOUT))
        for _ in range(80):
            try: urllib.request.urlopen(f'http://127.0.0.1:{s.api}/api/regions', timeout=2).read(); break
            except Exception: time.sleep(.4)
        s.pr.append(subprocess.Popen([sys.executable, str(Q/'review/rig/proxy.py'), str(s.port), f'http://127.0.0.1:{s.api}'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)); time.sleep(1)
        s.kw = dict(kw); s.eng = eng; s.dump = dump; s.start()
    def start(s, keep=False, **kw):      # keep: the same Quake folder as before (what was saved in it is there still)
        k = dict(s.kw, size=s.size, dat=D + 'menu.dat' if s.dump else None, **kw)
        if s.eng: k['eng'] = s.eng
        if keep: k['base'] = str(s.c.B)
        s.c = Client(f'mt{s.lane}', f'http://127.0.0.1:{s.port}', **k); s.c.wait(5); return s.c
    def http(s, p, body=None): return urllib.request.urlopen(urllib.request.Request(f'http://127.0.0.1:{s.port}{p}', data=json.dumps(body).encode() if body is not None else None), timeout=8).read().decode()
    def log(s): return [l.split(None, 3) for l in s.http('/_log').split('\n') if l]      # [when, took, code, "bytes METHOD path"]
    def sent(s, all_=False):      # what's been asked for since last: all but the state's poll and (not all_) the reading
        out = []
        for l in s.log():
            m = re.search(r'(GET|POST|PUT|PATCH|DELETE) (/api/.*)', ' '.join(l))
            if m and '/api/menu/state' not in m[2] and (all_ or m[1] != 'GET'): out.append(f'{m[1]} {m[2]}')
        return out
    def dumpv(s, name='x'):
        f = s.c.B/f'qw/data/dump-{name}.txt'; f.unlink(missing_ok=True); s.c.cmd(f'set qwl_dump {name}')
        for _ in range(100):
            if f.exists() and f.read_bytes()[-4:] == b'END\n': return V(f)
            time.sleep(.05)
    def go(s, page, wait=1.4, restart=True):
        if restart: s.c.cmd('menu_restart'); s.c.wait(.8)
        s.c.cmd('qwl_go ' + page); s.c.wait(wait)
    def press(s, h, wait=.9): s.c.click(h['at'][0] + 3, h['at'][1] + 39, hold=.12); s.c.wait(wait)
    def shot(s, n): p = Q/'run/tmp'/f'{n}.png'; subprocess.run(['import', '-window', 'root', '-crop', f'{s.size[0]}x{s.size[1]}+3+39', '+repage', str(p)], env=s.c.env); return p
    def cv(s, *n):      # what ezQuake itself has: {name: value, None: there's none of that name}
        c = s.c; k = f'RV{time.time():.3f}'; p = len(c.con()); c.cmd(*n, f'echo {k}'); t = ''
        for _ in range(80):
            t = c.con()[p:]
            if k in t: break
            time.sleep(.03)
        t = re.sub(r'[\x80-\xff]', lambda m: chr(ord(m[0]) & 127), t); out = {}
        for x in n: m = re.search(r'(?mi)^\s*' + re.escape(x) + r' : default value is ".*"\s*\n\s*current value is "(.*)"', t) or re.search(r'(?mi)^\s*"?' + re.escape(x) + r'"? (?:is|=|:) ?:?\s*"(.*)"', t); out[x] = m[1] if m else None
        return out
    def stop(s):
        try: s.c.close()
        except Exception: pass
        for p in s.pr:
            if p.poll() is None: p.terminate()
        s.pr = []
PAGES = 'signin play settings home ladder shop clans tournaments active recent schedule clips profile match clan event custom setup'.split()
if __name__ == '__main__' and sys.argv[1:] == ['build']: build()
