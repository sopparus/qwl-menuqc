"""realgame.py <port> -o|-v [bots] [maps…]: a real series on a real server (run/svk: niQQe's KTX with a bot, the first frag takes the map), in the original (-o) or in ours (-v), its brain made up a second behind.
Pictures from each map's end on: <scratchpad>/rg-<o|v>-<map no>-<secs>.png; what the menu says of itself beside them. TRY=esc|tab: pressed 2 s into it. SECS=0.3,1,…"""
import os; os.environ.setdefault('SIZE', '960x540'); os.environ['API'] = 'x'
import sys, threading; from match import *; import mdump
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); W = sys.argv[2][1]; A = sys.argv[3:]; BOTS = int(A[0]) if A else 1; MAPS = A[1:] or ['dm4', 'dm2', 'dm6']; SIDE = (BOTS + 1) // 2; SV = 28960 + PORT % 10; BO = len(MAPS); DUMPS = os.environ.get('DUMP', '').split('|'); TAG = os.environ.get('TAG', ''); FILM = float(os.environ.get('FILM', 0)); QUICK = os.environ.get('QUICK', '1') == '1'; LATE = float(os.environ.get('LATE', 1)); TRY = os.environ.get('TRY', ''); WINS = [int(x) for x in os.environ.get('WIN', '0').split(',')]
AT = [float(x) for x in os.environ.get('SECS', '0.4,2,3.5,5.5,7,9,11,13,16,19').split(',')]
cfg = (Q/'run/svk/ktx/realgame.cfg').read_text().split('map dm4')[0] + f'set k_mm_bots {BOTS}\nset k_mm_players {BOTS+1}\nset k_series_bestof {BO}\nset k_series_maps "{" ".join(MAPS)}"\nset k_mm_warmup {os.environ.get("WARMUP", "10")}\n' + ('set k_token_teams "rigtoken-1 red"\nteamplay 2\nset k_membercount 1\nset k_lockmin 1\nset k_lockmax 2\nset k_mode 2\nset k_pow 0\nset k_match_fraglimit 30\n' if BOTS > 1 else '') + f'map {MAPS[0]}\n'
cfg = 'set sv_csqc_progname none.dat\n' + cfg if os.environ.get('NOMOD') else cfg      # (NOMOD=1: no client module, csqc/match.qc, from the server)
(Q/f'run/svk/ktx/rg{PORT}.cfg').write_text(cfg); slog = S + f'rg-sv{PORT}.log'
sv = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', str(SV), '-mem', '64', '+exec', f'rg{PORT}.cfg'], cwd=Q/'run/svk', stdin=subprocess.PIPE, stdout=open(slog, 'wb'), stderr=subprocess.STDOUT)
said = lambda: ''.join(chr(c & 127) if c > 31 or c == 10 else chr(48 + c - 18) if 18 <= c <= 27 else ' ' for c in open(slog, 'rb').read())
import socket; us = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); us.settimeout(.4)
def info():      # its serverinfo, as asked over the net
    try: us.sendto(b'\xff\xff\xff\xffstatus 1\n', ('127.0.0.1', SV)); f = us.recv(4000).split(b'\n')[0].decode('latin1').split('\\')[1:]; return dict(zip(f[::2], f[1::2]))
    except Exception: return {}
def folks():      # who's on it, and in which team
    import re
    try: us.sendto(b'\xff\xff\xff\xffstatus 18\n', ('127.0.0.1', SV)); return [(''.join(chr(c & 127) for c in n), g.decode()) for n, g in re.findall(rb'^-?\d+ \S+ \S+ \S+ "([^"]*)" "[^"]*" \S+ \S+ "?([^"\n]*)"?', us.recv(4000).replace(b'\xff\xff\xff\xffn', b'', 1), re.M)]
    except Exception as x: print('folks', x); return []
def srv(l):
    try: sv.stdin.write((l + '\n').encode()); sv.stdin.flush()
    except OSError: pass
def ach():      # ACH=1: three achievements unlocked by it, and your families each just over a tier with it counted
    import urllib.request; tok = open(Q/'run/base-ui/st8655/qw/data/qwleague_menu.txt').readline().strip()
    ask = lambda p: json.load(urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:8001/api/menu/call', json.dumps({'token': tok, 'v': 1, 'local': '2026-12-25_15-40', 'method': 'GET', 'path': p}).encode(), {'Content-Type': 'application/json'})))['data']
    d = ask('/api/user/Blaze/achievements')
    for i, f in enumerate(d['families']): th = [x['threshold'] for x in f['tiers']]; f['current'] = th[i % 4 + 1] + (0 if f['id'] in ('matches', 'wins') else 2)
    s = f'/api/session/{7001 + PORT % 10 * 10}/achievements'; a = {'pending': False, 'items': [d['items'][3], d['items'][7], d['items'][5]]}; g = {}
    for k, v in ((s, a), ('/api/user/Blaze/achievements', d)): g[k] = g['GET ' + k] = v
    urllib.request.urlopen(urllib.request.Request(f'http://127.0.0.1:{PORT}/_give', json.dumps(g).encode())).read()
if os.environ.get('ACH'): ach()
put(None); t0 = time.time(); say = lambda *a: print(f'{time.time()-t0:6.1f}', *a, flush=True)
won = []; s = None; NAMES = []; ME = os.environ.get('ME', 'player')
def tell(st, **k):
    global s; n = ses(st, SIDE, BO, new=s is None, won=tuple(won), maps=MAPS); n['server_port'] = SV; n['id'] = 7001 + PORT % 10 * 10
    for i, m in enumerate(n['series_maps']):
        if i < len(won): m['t1_frags'], m['t2_frags'] = (1, 0) if won[i] == 1 else (0, 1)
    if NAMES:
        for g, who in ((n['my_team'], NAMES[0]), (3 - n['my_team'], NAMES[1])):
            for q, w in zip([q for q in n['players'] if q['team'] == g], who): q['username'] = w
    if BOTS == 1:      # (named as on the server, as the brain has it for real)
        for q in n['players']: q['username'] = ME if q['team'] == n['my_team'] else '/ bro'
    n.update(k); s = n; put(n)
if W == 'o':
    tell('spawning'); c = mdump.Fork(); env = c.e; go = lambda l: c.put(l); errs = lambda: []
else: c = Client(f'real{PORT}', API, size=mdump.SZ, **({'dat': str(mdump.D/'menu.dat')} if any(DUMPS) else {})); env = c.env; go = lambda l: c.cmd(l); errs = c.errors
def key(k, hold=.08):
    sys.path.insert(0, str(Q/'run/pyx')); from Xlib import display, X, XK; from Xlib.ext import xtest
    def run():
        d = display.Display(env['DISPLAY']); kc = d.keysym_to_keycode(XK.string_to_keysym(k)); xtest.fake_input(d, X.KeyPress, kc); d.sync(); time.sleep(hold); xtest.fake_input(d, X.KeyRelease, kc); d.sync(); d.close()
    threading.Thread(target=run).start()
def shot(n): subprocess.run(['import', '-window', 'root', '-crop', f'{mdump.SZ[0]}x{mdump.SZ[1]}+3+39', '+repage', S + n + '.png'], env=env)
try:
    time.sleep(9 if W == 'v' else 12); go('qwl_go play' if W == 'v' else 'qwl_tab play')
    if ME != 'player': go(f'name {ME}')
    tell('active')
    end = time.time() + 35
    while time.time() < end and 'entered the game' not in said(): time.sleep(.2); (int(time.time() * 5) % 25 == 0) and shot(f'rg-wait-{int(time.time() - t0)}')
    say('in on the server' if 'entered the game' in said() else 'NEVER GOT IN')
    if 'entered the game' not in said(): shot('rg-stuck'); raise SystemExit('no match')
    if os.environ.get('INTRO'):      # INTRO=<secs>: pictures of the way in, from the server's entered on
        x0 = time.time()
        while time.time() < x0 + float(os.environ['INTRO']): shot(f'intro{TAG}-{time.time() - x0:05.2f}'); time.sleep(.12)
    if BOTS > 1:
        t = time.time() + 12
        while time.time() < t and len(folks()) < BOTS + 1: time.sleep(.3)
        f = folks(); mine = next((g for w, g in f if w == 'player'), ''); NAMES[:] = [sorted([w for w, g in f if g == mine], key=lambda w: w != 'player'), [w for w, g in f if g != mine]]; say('the teams', f); tell('active')
    if os.environ.get('PEEK') and W == 'v':      # PEEK=1: warming up, who the menu says is on it, its room seen
        time.sleep(11); key('Escape', .2); time.sleep(4); c.cmd('echo WHO $qwl_who'); time.sleep(.5); print(c.ga(['on_n', 'on_st[0]', 'menu_open', 'rc_mock']), [l for l in (c.B/'qw/qconsole.log').read_text(errors='replace').split('\n') if 'WHO' in l][-2:]); shot('rg-peek'); c.cmd('togglemenu')
    go('cmd ready')
    for i in range(BO):
        t = time.time() + 40; posts = lambda: said().count('Failure contacting')
        while time.time() < t and 'min left' not in info().get('status', ''): time.sleep(.1)
        if 'min left' not in info().get('status', ''): shot('rg-stuck'); raise SystemExit(f'map {i+1} never started')
        say(f'map {i+1}:', info().get('map'), info().get('status')); n0 = posts(); t = time.time() + 75
        over = lambda: (lambda d: d and ('qwl_epilogue' in d or 'min left' not in d.get('status', 'min left')))(info())
        if QUICK: time.sleep(float(os.environ.get('PLAY', 2))); srv(f'set k_test_end {1 + WINS[i % len(WINS)]}')      # (my KTX's: the bot takes the map now; WIN=1 you do, WIN=0,1,1 map by map)
        while time.time() < t and not over(): time.sleep(.05)
        e0 = time.time(); say(f'map {i+1} over' if over() else f'MAP {i+1} NEVER ENDED', {k: v for k, v in info().items() if k in ('status', 'qwl_epilogue', 'map')}); won.append(1 if WINS[i % len(WINS)] else 2)
        last = max(won.count(1), won.count(2)) > BO // 2; threading.Timer(LATE, lambda: tell('finished' if last else 'active')).start(); did = 0
        for q in filter(None, (DUMPS[i] if i < len(DUMPS) else '').split(',')):      # DUMP=<clock>:<secs>/…,key=<keysym>,wait=<secs>|<the next map's>: at those moments of the scene's own clock, in the words of mdump.py
            if q[:4] == 'key=': key(q[4:], .25); continue
            if q[:5] == 'wait=': time.sleep(float(q[5:])); continue
            for x in q.split(':')[1].split('/'): k = q.split(':')[0]; n = f'rg{i+1}-{k}{x}{TAG}'; c.dump(n, f'{k} {x}') if W == 'o' else mdump.vdump(c, n, f'{k} {x}')
        if FILM:      # pictures one after the other from the end on, named by their second; what ours says of itself beside them
            f0 = float(os.environ.get('FROM', 0)); time.sleep(max(0, e0 + f0 - time.time()))
            while time.time() < e0 + f0 + FILM:
                x = time.time() - e0; shot(f'film-{W}-{i+1}-{x:05.1f}'); time.sleep(.1)
                if not did and TRY and x >= float(os.environ.get('TRYAT', 2)): did = 1; go(TRY[4:]) if TRY.startswith('cmd:') else key(*{'esc': ('Escape', .25), 'tab': ('Tab', 1.6)}[TRY])
        for x in [] if FILM or any(DUMPS) else AT if last else [a for a in AT if a < 14]:
            time.sleep(max(0, e0 + x - time.time())); 
            if not did and TRY and x >= float(os.environ.get("TRYAT", 2)): did = 1; go(TRY[4:]) if TRY.startswith('cmd:') else key(*{'esc': ('Escape', .25), 'tab': ('Tab', 1.6)}[TRY])
            if W == 'o': shot(f'rg-o-{i+1}-{x:g}'); continue
            v = c.ga(['q_state', 'menu_open', 'ig_t0', 'af_ph', 'af_down', 'sr_us', 'sr_them', 'ss_status', 'in_on', 'ge_id', 'ge_win']); v['end'] = [repr((c.ask(r'RIG g ge_was (?:= )?(.*)\n', '@g ge_was', 1) or [0, ''])[1][:60])] if W == 'v' else {}; shot(f'rg-{W}-{i+1}-{x:g}'); say(f'{x:g}', ' '.join(f'{a}={b[0]}' for a, b in v.items()), c.con().count('RIG missing') if W == 'v' else '')
        for q in errs(): print('FAIL', q)
        if last or any(DUMPS) and not any(DUMPS[i+1:]): break      # (nothing more to dump: done)
        go('cmd ready')
    if os.environ.get('NOMOD') and W == 'v':      # ezQuake's own scoreboard: off under the end, as it was once off the server
        q = lambda w: (c.cmd('echo SB $scr_scoreboard_posx $scr_scoreboard_fadescreen'), time.sleep(.6), say(w, [l for l in c.con().split('\n') if l.startswith('SB ')][-1:], c.ga(['q_state', 'menu_open', 'af_down'])))
        q('at the end'); c.cmd('disconnect'); time.sleep(3); q('afterwards')
finally:
    if errs(): print('FAIL', errs())
    put(None); c.close(); srv('quit'); time.sleep(.5); sv.kill(); (Q/f'run/svk/ktx/rg{PORT}.cfg').unlink(missing_ok=True)
