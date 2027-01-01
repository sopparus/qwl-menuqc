"""The menu against the local brain, by real key and mouse events: sign in by code, search, ready, vote, the draw, onto a
real mvdsv (dev_sim's stub address), the series, its result. e2e.py [mode] -> run/shots/e2e-*.png, a line a step.
e2e.py <mode> decline|missed|rejoin: the match turned down; never answered; thrown off the server, then the client restarted.
NOMOD=1: no client module (csqc/match.qc) from the server. LANE=1, 2...: beside another, with an API, a database, ports and a screen of its own (all.sh starts those)."""
import os, sys, time, subprocess, json, re, signal, socket, threading, urllib.request, pathlib
Q = pathlib.Path.home()/'qwl-menuqc'; sys.path.insert(0, str(Q/'run/pyx'))
from Xlib import display, X, XK
from Xlib.ext import xtest
mode = sys.argv[1] if len(sys.argv) > 1 else '1on1'; what = sys.argv[2] if len(sys.argv) > 2 else ''   # decline | missed | rejoin
L = int(os.environ.get('LANE') or 0); API = f'http://127.0.0.1:{8010 + L if L else 8001}'; SV, AG = 28999 + L, 7799 + L; DATA = Q/(f'run/data-lane{L}' if L else 'run/data'); BASE = f'base-e2e{L or ""}'; SHOT = f'run/shots/e2e{L or ""}-'
W, H = 1600, 900; t00 = time.time(); procs = []
ck = (Q/'run/session.txt').read_text(); sess = re.search(r'qwl_session=([^ ;\s]+)', ck)[1]; csrf = re.search(r'qwl_csrf=([^ ;\s]+)', ck)[1]
def api(path, body=None):
    r = urllib.request.Request(API+path, data=None if body is None else json.dumps(body).encode(), headers={'Content-Type': 'application/json', 'X-CSRF-Token': csrf, 'Cookie': f'qwl_session={sess}; qwl_csrf={csrf}'})
    return json.load(urllib.request.urlopen(r, timeout=8))
def say(*a): print(f'{time.time()-t00:6.1f}', *a, flush=True)
def run(args, name, **k):
    p = subprocess.Popen(args, stdout=open(Q/f'{SHOT}{name}.log', 'w'), stderr=subprocess.STDOUT, start_new_session=True, **k); procs.append(p); return p
def wait(what, f, secs):
    end = time.time()+secs
    while time.time() < end:
        try: v = f()
        except Exception as e: v = None
        if v: say('OK  ', what, v if isinstance(v, (int, str)) and v is not True else ''); return v
        time.sleep(.25)
    say('FAIL', what); shot('fail'); raise SystemExit(1)
try:
    subprocess.run(['rsync', '-a', '--delete', str(Q/'run/base-menu')+'/', str(Q/f'run/{BASE}')+'/'], check=True)      # (its own copy: a build meanwhile has the client reload its menu)
    m = Q/f'run/{BASE}/qw/menu.dat'; m.unlink(); m.write_bytes(pathlib.Path(os.environ.get('QWL_DAT', Q/'menu/menu.dat')).read_bytes())
    log = Q/f'run/{BASE}/qw/qconsole.log'; log.unlink(missing_ok=True)
    home = Q/f'run/homes/{BASE}'; subprocess.run(['rm', '-rf', str(home)]); home.mkdir(parents=True)
    for p in (Q/f'run/{BASE}/qw/data').glob('qwleague_menu.txt'): p.unlink()
    import sqlite3; db = sqlite3.connect(DATA/'menu.db')
    if not db.execute("SELECT 1 FROM agents WHERE region='se'").fetchone(): db.execute("INSERT INTO agents (region, base_url, public_host, secret, port_range_start, port_range_end) VALUES ('se',?,'127.0.0.1','devsim',?,?)", (f'http://127.0.0.1:{AG}', SV, SV))
    db.execute("UPDATE users SET cooldown_until=0, queue_ban_until=0, pref_continent=NULL WHERE username='Blaze'")
    db.execute("UPDATE match_sessions SET status='aborted' WHERE status NOT IN ('finished','aborted')"); db.execute('DELETE FROM match_queue')   # a run cut short
    db.execute("DELETE FROM user_ratings WHERE user_id IN (SELECT id FROM users WHERE username LIKE 'Sim_%' OR username='Blaze')"); db.execute("UPDATE user_elos SET elo=1612 WHERE mode='1on1' AND user_id=(SELECT id FROM users WHERE username='Blaze')")   # even again: they pair at once
    for nm in ('Alpha', 'Bravo', 'Charlie', 'Delta', 'Echo', 'Foxtrot', 'Golf'):   # (what dev_sim doesn't set up: where they are, their pings)
        if not db.execute('SELECT 1 FROM users WHERE username=?', ('Sim_'+nm,)).fetchone(): db.execute("INSERT INTO users (username, pw_hash, pw_salt, elo, created_at, email_verified) VALUES (?, 'DISABLED', 'x', 1612, ?, 1)", ('Sim_'+nm, int(time.time())))
    db.execute("UPDATE users SET pref_continent='eu' WHERE username LIKE 'Sim_%'")
    db.execute("INSERT OR REPLACE INTO user_server_pings (user_id, region, median_ms, replies, probes, measured_at) SELECT id, 'se', 12, 3, 3, ? FROM users WHERE username LIKE 'Sim_%'", (int(time.time()),)); db.execute("DELETE FROM user_server_pings WHERE user_id=(SELECT id FROM users WHERE username='Blaze')"); db.commit()
    ps = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); ps.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEPORT, 1); ps.bind(('127.0.0.1', 30000))      # (what's pinged on every box)
    def answer():
        while True: m, a = ps.recvfrom(999); ps.sendto(b'l' if m.strip(b'\xff')[:1] == b'k' else b'\xff\xff\xff\xffn\\hostname\\here\\maxclients\\8\n', a)
    threading.Thread(target=answer, daemon=True).start()
    own = lambda: db.execute("SELECT median_ms FROM user_server_pings WHERE region='se' AND user_id=(SELECT id FROM users WHERE username='Blaze')").fetchone()
    n = 90 + L; run(['Xvfb', f':{n}', '-screen', '0', f'{W}x{H}x24'], 'x'); time.sleep(1)
    env = dict(os.environ, DISPLAY=f':{n}', HOME=str(home), SDL_AUDIODRIVER='dummy', SDL_VIDEODRIVER='x11', SDL_VIDEO_DRIVER='x11', LIBGL_ALWAYS_SOFTWARE='1', LP_NUM_THREADS='3'); env.pop('WAYLAND_DISPLAY', None)
    run([str(Q/'run/sv/mvdsv'), '-basedir', '.', '-game', 'ktx', '-port', str(SV), '-mem', '64', '+sv_progtype', '1', *(['+set', 'sv_csqc_progname', 'none.dat'] if os.environ.get('NOMOD') else []), '+map', 'dm4'], 'sv', cwd=Q/'run/sv', stdin=subprocess.PIPE); sv = procs[-1]
    client = lambda name='client': run([str(Q/os.environ.get('ENG', 'ezquake-master')/'build/ezquake-linux-x86_64'), '-basedir', str(Q/f'run/{BASE}'), '-condebug', '-fullscreen' if 0 else '-window', '-width', str(W), '-height', str(H), '-conwidth', '640',
         '+vid_vsync', '0', '+cl_maxfps', '60', '+cl_maxfps_menu', '60', '+name', 'Blaze', '+pr_enable_uriget', '1', '+qwl_api', API, '+qwl_noorb', '1', '+cl_net_clientport', str(27001 + 4 * L), '+togglemenu'], name, env=env)
    cl = client()
    d = display.Display(f':{n}')
    def shot(name): subprocess.run(['import', '-window', 'root', str(Q/f'{SHOT}{name}.png')], env=env)
    def key(name):
        c = d.keysym_to_keycode(XK.string_to_keysym(name)); xtest.fake_input(d, X.KeyPress, c); d.sync(); time.sleep(.06); xtest.fake_input(d, X.KeyRelease, c); d.sync()
    def click(x, y):
        # (the menu's cursor goes by how far the mouse moved: from the corner. The window's at 3, 39.)
        xtest.fake_input(d, X.MotionNotify, 1, x=-4000, y=-4000); d.sync(); time.sleep(.15); xtest.fake_input(d, X.MotionNotify, 1, x=int(x)-3, y=int(y)-39); d.sync(); time.sleep(.35)
        xtest.fake_input(d, X.ButtonPress, 1); d.sync(); time.sleep(.06); xtest.fake_input(d, X.ButtonRelease, 1); d.sync()
    con = lambda: log.read_text(errors='replace') if log.exists() else ''
    time.sleep(2.6); shot('0-splash'); wait('the sign-in form', lambda: re.search(r'\((2\d\d),\1,\1', subprocess.run(['import', '-window', 'root', '-crop', '1x1+690+385', '-depth', '8', 'txt:'], env=env, capture_output=True, text=True).stdout.replace(' ', '')) and True, 40); time.sleep(3); shot('0-form'); what == 'pass' or click(803, 395)      # the splash, the form, CONTINUE WITH GOOGLE
    if what == 'pass':      # by typing: a wrong password first, then the right one (E2E_PASS), Return
        type_ = lambda t: [key(ch) for ch in t]
        click(803, 555); type_('blaze'); key('Tab'); type_('wrongone'); shot('1-typed'); key('Return'); time.sleep(2.5); shot('1-wrong')
        click(803, 620); key('BackSpace'); [key('BackSpace') for _ in range(12)]; type_(os.environ['E2E_PASS']); key('Return')
        wait('signed in (the token kept)', lambda: any((Q/'run'/BASE).rglob('qwleague_menu.txt')), 12); time.sleep(3); shot('2-home'); say('DONE'); raise SystemExit(0)
    asked = [time.time()]
    def coded():      # (three clients starting at once: a press may be lost)
        if time.time() - asked[0] > 5: asked[0] = time.time(); click(803, 397)
        return (re.search(r'with the code (\S+)', con()) or [0, 0])[1]
    code = wait('a code to sign in with', coded, 25)
    time.sleep(1); shot('1-signin')
    say('approve', api('/api/menu/login/approve', {'user_code': code}))
    wait('signed in (the token kept)', lambda: any((Q/'run'/BASE).rglob('qwleague_menu.txt')) or any(home.rglob('qwleague_menu.txt')), 12)
    wait('continent set', lambda: api('/api/me').get('pref_continent'), 10); time.sleep(2); shot('2-home'); say('FAIL' if own() else 'OK  ', 'nothing pinged yet'); click(800, 78); time.sleep(1.2); shot('2-play'); wait('its ping measured on PLAY', lambda: str(own() or ''), 12)
    if mode == '1on1':
        key('Return'); wait('searching', lambda: api('/api/queue/heartbeat', {}).get('status') == 'waiting', 6); time.sleep(1); shot('3-search')
        key('BackSpace'); wait('search left', lambda: api('/api/queue/heartbeat', {}).get('status') != 'waiting', 6)
    senv = dict(os.environ, QWLEAGUE_DEV_MODE='1', QWLEAGUE_DB_PATH=str(DATA/'menu.db'), PYTHONUNBUFFERED='1')
    run([str(pathlib.Path.home()/'qwleague/backend/api/.venv/bin/python'), '-c', f'import sys, dev_sim as d; d.STUB_AGENT_PORT, d.STUB_PORT = {AG}, {SV}; sys.argv[0] = "dev_sim.py"; d.main()', 'Blaze', '--mode', mode, '--api', API, '--manual', '--live', '60' if what == 'warm' else '40' if what == 'rejoin' else '8'], 'sim', cwd=Q/'brain/backend/api', env=senv)
    st = lambda: api('/api/queue/heartbeat', {})
    sid = wait('match found', lambda: st().get('session_id'), 25); S = lambda: api(f'/api/session/{sid}')
    time.sleep(1.6); shot('4-found')
    if what in ('decline', 'missed'):
        if what == 'decline': click(1030, 724)
        wait('the match called off', lambda: S()['status'] == 'aborted', 10 if what == 'decline' else 75); time.sleep(1.5); shot('5-'+what); time.sleep(4); shot('6-'+what)
        say('queue says', json.dumps(st())[:300]); say('DONE'); raise SystemExit(0)
    time.sleep(.8); key('Return')
    wait('ready, the vote on', lambda: S()['status'] == 'banning', 12)
    time.sleep(5.2); shot('5-lobby')
    # (where the lobby's buttons are at 1600x900, its maps down two columns: seven maps', six maps', or as many as 4on4 has)
    from PIL import Image
    for _ in range(12):      # the rows, by their white buttons (a busy machine: they may still be fading in)
        im = Image.open(Q/f'{SHOT}5-lobby.png').convert('L'); y = []; k = 300
        while k < 760:
            if all(im.getpixel((675, k+q)) > 195 for q in (0, 8, 20)): y.append(k+14); k += 40
            else: k += 1
        if len(y) > 2: break
        time.sleep(.5); shot('5-lobby')
    say('rows', str(y)); mine = lambda k: sum(v['kind'] == k for v in S()['my_votes'])
    click(690, y[2]); wait('a pick cast', lambda: mine('pick') == 1, 5); click(1165, y[0]); wait('a ban cast', lambda: mine('ban') == 1, 5); time.sleep(.5); shot('6-voted')
    click(690, y[0]); time.sleep(.5); click(1165, y[1]); wait('the ballot in', lambda: mine('pick') + mine('ban') == 4, 5)
    wait('the maps drawn', lambda: S()['series_maps'], 60)
    for i, m in enumerate(('dm4', 'dm2', 'dm6')): db.execute('UPDATE series_maps SET map=? WHERE session_id=? AND map_index=?', (m, sid, i))      # (maps this machine has)
    db.commit(); time.sleep(5.2); shot('7-draw')
    def joined():
        sv.stdin.write(b'user 1\nstatus\n'); sv.stdin.flush(); time.sleep(.3); return 'Blaze' in (Q/f'{SHOT}sv.log').read_text(errors='replace')
    wait('on the server', joined, 25); time.sleep(.6); shot('8-joining')
    for k in range(0 if what == 'rejoin' else 5): time.sleep(.9); shot(f'8-i{k}')
    shot('8-intro'); time.sleep(6 if what != 'potg' else 5); shot('8-game')
    if os.environ.get('FILM'):      # FILM=<folder>: a picture about every 0.2 s from here on, named by the time
        def film():
            f = pathlib.Path(os.environ['FILM']); f.mkdir(parents=True, exist_ok=True)
            while cl.poll() is None: subprocess.run(['import', '-window', 'root', '-resize', '800x', str(f/f'{time.time()-t00:06.1f}.jpg')], env=env)
        threading.Thread(target=film, daemon=True).start()
    joined(); time.sleep(.3)      # (asked again now it's in: the first answer may be from before)
    t = (Q/f'{SHOT}sv.log').read_text(errors='replace'); say('OK  ' if 'qwleague_token' in t else 'FAIL', 'its token in the userinfo')
    if what == 'warm':      # the menu over the warmup: its READY, taken by KTX (its gold letters are the high half)
        said = lambda: ''.join(chr(c & 127) for f in (Q/f'run/{BASE}').rglob('qconsole.log') for c in f.read_bytes()); key('Escape'); time.sleep(1.5); shot('w-menu'); n = len(re.findall('(?i)(is|are) ready|ready!', said())); click(1417, 212); time.sleep(1.5); shot("w-ready")
        say('OK  ' if len(re.findall('(?i)(is|are) ready|ready!', said())) > n else 'FAIL', 'KTX took READY', repr(said()[-160:])); key('Escape'); time.sleep(1.5); shot('w-game'); say('DONE'); raise SystemExit(0)
    if what == 'rejoin':
        def rjy(name):      # the middle of the box's REJOIN, wherever the box has it: the first run of the accent down x = 900 (0: none)
            im = Image.open(Q/f'{SHOT}{name}.png').convert('RGB'); y0 = 0
            for y in range(700, 899):
                p = im.getpixel((900, y)); on = p[0] > 200 and p[1] < 110 and p[2] < 70
                if on and not y0: y0 = y
                if not on and y0:
                    if y - y0 > 20: return (y0 + y) // 2
                    y0 = 0
            return 0
        svlog = lambda: (Q/f'{SHOT}sv.log').read_text(errors='replace'); n0 = svlog().count('Blaze'); joins = lambda: len(re.findall(r'(?i)client Blaze connected|Blaze entered the game', svlog()))
        j0 = joins(); say('joins so far', str(j0)); kick = lambda: (sv.stdin.write(b''.join(b'kick %d\n' % k for k in range(1, 9))), sv.stdin.flush()); kick(); time.sleep(2); shot('c-kicked')
        time.sleep(7); say('FAIL' if joins() > j0 else 'OK  ', 'not back by itself'); key('Escape'); time.sleep(1.5); shot('c-menu'); click(936, rjy('c-menu') or 848); wait('back by REJOIN', lambda: joins() > j0, 12); j0 = joins(); time.sleep(3)
        wait('a map done', lambda: S()['series_maps'][0]['winner_team'], 40); time.sleep(2.5); shot('c-board'); kick(); time.sleep(2); shot('c-end'); say('OK  ' if rjy('c-end') else 'FAIL', 'its board gone with the server, REJOIN up')
        click(936, rjy('c-end') or 848); wait('back by REJOIN again', lambda: joins() > j0, 12); j0 = joins(); time.sleep(3)
        os.killpg(cl.pid, signal.SIGTERM); time.sleep(1); cl = client('client2'); time.sleep(3.5); shot('d-splash'); time.sleep(6.5); shot('d-restarted')
        click(800, 50); time.sleep(1.5); shot('d-rejoin'); click(936, rjy('d-rejoin') or 848); wait('rejoined after a restart', lambda: joins() > j0, 12); time.sleep(3); shot('d-rejoined')
    for i in range(3):
        try: wait(f'map {i+1} done', lambda: sum(1 for m in S()['series_maps'] if m['winner_team']) > i or S()['status'] == 'finished', 40)
        except SystemExit: raise
        time.sleep(2.4); shot(f'9-map{i+1}')
        if S()['status'] != 'finished':
            m = S()['series_maps'][i+1]['map']; sv.stdin.write(f'map {m}\n'.encode()); sv.stdin.flush(); time.sleep(3.2); shot(f'9-next{i+1}')
        if S()['status'] == 'finished': break
    wait('finished', lambda: S()['status'] == 'finished', 20)
    if what == 'potg':      # each map's demo up (a real one), analysed: the moment on the first
        f = Q/f'run/{BASE}/ktx/data/qwl_potg.mvd.gz'; f.unlink(missing_ok=True)
        import gzip, shutil; sys.path.insert(0, str(Q/'brain/backend/api')); ver = re.search(r'DETECTOR_VERSION\s*=\s*(\S+)', (Q/'brain/backend/api/app/services/matchdemo.py').read_text())[1]; ver = eval(ver)
        src = pathlib.Path.home()/'stepcop-demos/2026-10-02-1632_1on1_dm4_stockholm_244680.mvd'; dd = DATA/f'demos/{sid}'; dd.mkdir(parents=True, exist_ok=True); time.sleep(float(sys.argv[3]) if len(sys.argv) > 3 else 0)
        cols = [c[1] for c in db.execute('PRAGMA table_info(match_demos)')]
        for i, (mid,) in enumerate(db.execute('SELECT match_id FROM series_maps WHERE session_id=? AND match_id IS NOT NULL ORDER BY map_index', (sid,)).fetchall()):
            with open(src, 'rb') as a, gzip.open(dd/f'm{i}.mvd.gz', 'wb', 6) as b: shutil.copyfileobj(a, b)
            env_ = {'demo_offset_seconds': 10.0, 'highlights': [] if i else [{'player': 'stepcop', 'start_seconds': 120.0, 'end_seconds': 126.0, 'score': 9, 'kills': 3}], 'detector_version': ver}
            row = {'match_id': mid, 'session_id': str(sid), 'filename': f'm{i}.mvd.gz', 'highlights_json': json.dumps(env_), 'received_at': int(time.time()), 'size_bytes': 1, 'sha256': 'x'}; row = {k: v for k, v in row.items() if k in cols}
            db.execute(f"INSERT OR REPLACE INTO match_demos ({','.join(row)}) VALUES ({','.join('?'*len(row))})", list(row.values()))
        db.commit(); say('demos up', json.dumps(api(f'/api/sessions/{sid}/highlights'))[-420:])
        wait('its demo fetched', lambda: f.exists() and f.stat().st_size > 1000, 25); import hashlib; same = hashlib.sha256(f.read_bytes()).digest() == hashlib.sha256((dd/'m0.mvd.gz').read_bytes()).digest()
        say('OK  ' if same else 'FAIL', 'byte for byte the same', str(f.stat().st_size)); 
        if len(sys.argv) > 3:      # come too late to play by itself: its button, then out of it early
            time.sleep(1.5); shot('late'); click(909, 893); time.sleep(3.5); shot('late-prog'); click(806, 893); time.sleep(4); shot('late-on'); key('Escape'); time.sleep(1.5); shot('late-esc')
        else:
            for k in range(8): time.sleep(1.6); shot(f'p{k}')
        time.sleep(3); shot('p-after')
    else: time.sleep(5)
    shot('a-result')
    say('elo', S().get('my_elo_delta')); key('Return'); time.sleep(2.5); shot('b-after'); say('DONE')
finally:
    for p in reversed(procs):
        try: os.killpg(p.pid, signal.SIGTERM)
        except ProcessLookupError: pass
    time.sleep(.5)
    for p in procs:
        if p.poll() is None: os.killpg(p.pid, signal.SIGKILL)
    c = [l for l in con().splitlines() if re.search(r'MenuQC|runaway|PR_Run|QWLeague', l)] if 'con' in globals() else []
    print('\n'.join(c[-8:]))
