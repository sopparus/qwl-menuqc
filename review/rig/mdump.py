"""mdump.py <port> <scene>...: a match's screens in both clients at the same moment, told of the same made-up session (r.sh starts the proxy): run/dump/{o,v}/mf-<scene>.txt + .png, dumpdiff.py mf-<scene> compares.
…,at=<scene>:<secs>[/<scene>:<secs>…]: dumped at those moments of the scene's own clock (lobby draw join ready in room intro after board series sting victory summary progress), as mf-<scene><secs>
A scene: <status>[,side=n][,bo=n][,won=1.2][,t=<secs to wait>][,ready=1][,votes=1][,as=<name>]; the same match goes on from one to the next unless new=1"""
import os; os.environ.setdefault('SIZE', '1920x1080'); os.environ['API'] = 'x'
import sys, threading, shutil; from match import *; import dumps
D = dumps.D; SZ = dumps.SZ
def once(b):      # (its sting over the game goes on drawing into the same file, frame after frame: the first alone)
    L = b.split(b'\n'); k = next((i for i in range(20, len(L)) if L[i:i+6] == L[1:7]), 0); return b'\n'.join(L[:k] + [b'END', b'']) if k else b
class Fork:
    def __init__(s):
        s.b = D/'o'/f'x{PORT}'; h = Q/f'run/homes/fork-mdump{PORT}'; h.mkdir(parents=True, exist_ok=True); c = (Q/'run/session.txt').read_text(); import random
        k = next(k for k in random.sample(range(200, 300), 50) if not os.path.exists(f'/tmp/.X{k}-lock')); s.xv = subprocess.Popen(['Xvfb', f':{k}', '-screen', '0', f'{SZ[0]+40}x{SZ[1]+90}x24'], stderr=subprocess.DEVNULL); time.sleep(.5)
        s.e = dict(os.environ, DISPLAY=f':{k}', HOME=str(h), SDL_AUDIODRIVER='disk' if os.environ.get('HEAR') else 'dummy', SDL_DISKAUDIOFILE=os.environ.get('HEAR', '') + '-o.raw', SDL_VIDEODRIVER='x11', SDL_VIDEO_DRIVER='x11', LIBGL_ALWAYS_SOFTWARE='1', LP_NUM_THREADS=os.environ.get('LP', '3'), QWL_API=API, QWL_SESSION=re.search(r'qwl_session=([^ ;\s]+)', c)[1], QWL_CSRF=re.search(r'qwl_csrf=([^ ;\s]+)', c)[1], QWL_DUMP=str(s.b)); s.e.pop('WAYLAND_DISPLAY', None)
        for f in (D/'o').glob(f'x{PORT}.*'): f.unlink()
        s.p = subprocess.Popen([str(Q/'fork/build/ezquake-linux-x86_64'), '-basedir', str(Q/'run/base-fork'), *([] if os.environ.get('HEAR') else ['-nosound']), '-window', '-width', str(SZ[0]), '-height', str(SZ[1]), '+vid_vsync', '0', '+cl_maxfps', '60', '+cl_maxfps_menu', '60'], env=s.e, stdout=open(Q/'run/shots/fork-mdump.log', 'wb'), stderr=subprocess.STDOUT)
    def put(s, t):
        f = s.b.with_suffix('.tmp'); f.write_text('\n'.join(x.strip() for x in t.split(';')) + '\n'); f.rename(s.b.with_suffix('.cmd'))
        for _ in range(100):
            if not s.b.with_suffix('.cmd').exists(): return
            time.sleep(.05)
    def dump(s, n, at=''):
        f = D/'o'/f'x{PORT}-{n}.txt'; f.unlink(missing_ok=True); t = s.b.with_suffix('.tmp'); t.write_text(f'{n} {at}'.strip() + '\n'); t.rename(s.b.with_suffix('.go'))
        for _ in range(int(WAIT * 20)):
            if f.exists() and f.read_bytes()[-4:] == b'END\n': (D/'o'/f'{n}.txt').write_bytes(once(f.read_bytes())); f.unlink(); break
            time.sleep(.05)
        else: print('the original gave nothing for', n, flush=True)
        subprocess.run(['import', '-window', 'root', '-crop', f'{SZ[0]}x{SZ[1]}+3+39', '+repage', str(D/'o'/f'{n}.png')], env=s.e)
    def close(s):
        for q in (s.p, s.xv): q.terminate()
        time.sleep(.4); [q.kill() for q in (s.p, s.xv) if q.poll() is None]
WAIT = float(os.environ.get('MOST', 14))      # (at the most this long for a scene's moment)
def vdump(c, n, at=''):
    q = c.B/'qw/data'; f = q/f'dump-{n}.txt'; f.unlink(missing_ok=True); c.cmd(*([f'set qwl_dump_w {at.split()[0]}', f'set qwl_dump_at {at.split()[1]}'] if at else []), f'set qwl_dump {n}')
    for _ in range(int(WAIT * 20)):
        if f.exists() and f.read_bytes()[-4:] == b'END\n': shutil.move(f, D/'v'/f'{n}.txt'); break
        time.sleep(.05)
    else: print('ours gave nothing for', n, flush=True)
    subprocess.run(['import', '-window', 'root', '-crop', f'{SZ[0]}x{SZ[1]}+3+39', '+repage', str(D/'v'/f'{n}.png')], env=c.env)
class None_:      # the client left out (-o: only the original, -v: only ours)
    def __getattr__(s, n): return lambda *a, **k: []
if __name__ == '__main__':
    ONLY = sys.argv.pop(2) if sys.argv[2] in ('-o', '-v') else ''
    if sys.argv[2].startswith('say,'):      # (first: up from the start)
        m = {'message': {'id': 1798199936, 'level': sys.argv.pop(2)[4:], 'text': 'Copenhagen is down for an hour from 21:00: the disks are being swapped.'}}; urllib.request.urlopen(urllib.request.Request(API + '/_give', data=json.dumps({'/api/system-message': m, 'GET /api/system-message': m}).encode()), timeout=5).read()
    put(None); c = Client(f'mdump{PORT}', API, size=SZ, dat=str(D/'menu.dat')) if ONLY != '-o' else None_(); o = Fork() if ONLY != '-v' else None_(); s = None; time.sleep(13); o.put('qwl_tab play'); c.cmd('qwl_go play'); time.sleep(2)
    try:
        for w in sys.argv[2:]:
            st, *a = w.split(','); k = dict(x.split('=', 1) for x in a if '=' in x); side = int(k.get('side', 1)); won = tuple(int(x) for x in k.get('won', '').split('.') if x)
            if st == 'none': put(None); time.sleep(float(k.get('t', 2))); s = None; continue
            if st == 'ctl': urllib.request.urlopen(API + '/_ctl?' + '&'.join(a), timeout=5).read(); continue      # ctl,mode=cut: the proxy told (no way to the brain)
            if st == 'say':      # say,<info|warning|critical>: the site's broadcast up from here
                m = {'message': {'id': 1798199936, 'level': a[0], 'text': 'Copenhagen is down for an hour from 21:00: the disks are being swapped.'}}
                urllib.request.urlopen(urllib.request.Request(API + '/_give', data=json.dumps({'/api/system-message': m, 'GET /api/system-message': m}).encode()), timeout=5).read(); continue
            if st == 'page':      # page,<the original's line>|<ours>,as=<name>[,t=secs]
                u, v = a[0].replace('%', ' ').split('|'); o.put(u); c.cmd(v); time.sleep(float(k.get('t', 4))); nm = 'mf-' + k['as']; T = [threading.Thread(target=o.dump, args=(nm,))] * (ONLY != '-v') + [threading.Thread(target=vdump, args=(c, nm))] * (ONLY != '-o'); [x.start() for x in T]; [x.join() for x in T]; continue
            if st == 'mock':      # mock,o=<the original's line>,v=<ours>,as=<name>[,at=…]: both on their own made-up match (% a space, + a new line)
                for cl, q in ((o.put, 'o'), (c.cmd, 'v')): [cl(l) for l in k.get(q, '').replace('%', ' ').split('+') if l]
                for q in (k.get('at') or '').split('/'):
                    at = q.replace(':', ' ')
                    if not at: time.sleep(float(k.get('t', 3)))
                    nm = 'mf-' + k['as'] + (at.split()[1] if at else ''); T = [threading.Thread(target=o.dump, args=(nm, at))] * (ONLY != '-v') + [threading.Thread(target=vdump, args=(c, nm, at))] * (ONLY != '-o'); [x.start() for x in T]; [x.join() for x in T]
                for e in c.errors(): print('FAIL', w, e, flush=True)
                continue
            n = ses(st, side, int(k.get('bo', 3)), new=s is None or 'new' in k, won=won)
            if s and 'new' not in k: n['id'] = s['id']
            for x in ('ready_deadline_at', 'vote_deadline_at', 'created_at', 'current_ban_started_at'):
                if s and 'new' not in k and s['status'] == st: n[x] = s[x]
            if 'ready' in k: n['players'][0]['ready'] = True
            if 'votes' in k: P = [m['map'] if isinstance(m, dict) else m for m in n['pool']]; n['my_votes'] = [{'map': P[1], 'action': 'pick'}, {'map': P[4], 'action': 'ban'}]
            for q in k:
                if q.startswith('_'): n[q[1:]] = json.loads(k[q])
            s = n; put(n)
            for q in (k.get('at') or '').split('/'):      # at=<scene>:<secs>/…: at those moments of the scene's own clock; else t secs from now
                at = q.replace(':', ' ')
                if not at: time.sleep(float(k.get('t', 5)))
                nm = 'mf-' + (k.get('as', st) if not at or '/' not in k['at'] else at.replace(' ', '')) + k.get('+', ''); T = [threading.Thread(target=o.dump, args=(nm, at))] * (ONLY != '-v') + [threading.Thread(target=vdump, args=(c, nm, at))] * (ONLY != '-o'); [t.start() for t in T]; [t.join() for t in T]
            for e in c.errors(): print('FAIL', w, e, flush=True)
    finally:
        if "LOG" in os.environ: print(*[l[:150] for l in log() if "/api/session/" in l or "heartbeat" in l or "events" in l][-40:], sep="\n")
        put(None); o.close(); c.close()
