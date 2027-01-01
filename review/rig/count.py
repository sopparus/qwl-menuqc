"""count.py <port> [mod]: the warmup, the countdown and the orb's badge as KTX tells the menu them (qwl_count, qwl_orb: into its copy of the serverinfo, no one else's); the other player, without the menu, gets KTX's prints. Its server: ready.py's"""
import os; os.environ.setdefault('SIZE', '1280x720'); os.environ['API'] = 'x'
import sys, socket; from match import *
MOD = 'mod' in sys.argv[2:]; SV = 28970 + PORT % 10; S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); R = Q/'run/tmp/svr'; T = 'm' if MOD else 'n'; bad = 0
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
cfg = (Q/'run/svk/ktx/realgame.cfg').read_text().split('map dm4')[0].replace('"rigtoken-1"', '"u8-aaa u101-bbb"') + 'set k_orb 1\nset k_orb_cooldown 8\nset k_match_start_delay 10\nset k_mm_bots 0\nset k_mm_players 2\nset k_series_bestof 1\nset k_series_maps "dm4"\nset k_mm_warmup 60\n' + ('' if MOD else 'set sv_csqc_progname none.dat\n') + 'map dm4\n'
(R/f'ktx/ct{PORT}.cfg').write_text(cfg); slog = S + f'rd-sv{PORT}.log'
sv = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', str(SV), '-mem', '64', '+exec', f'ct{PORT}.cfg'], cwd=R, stdin=subprocess.PIPE, stdout=open(slog, 'wb'), stderr=subprocess.STDOUT)
us = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); us.settimeout(.4)
def info():
    try: us.sendto(b'\xff\xff\xff\xffstatus 1\n', ('127.0.0.1', SV)); f = us.recv(4000).split(b'\n')[0].decode('latin1').split('\\')[1:]; return dict(zip(f[::2], f[1::2]))
    except Exception: return {}
def till(f, secs=12):
    e = time.time() + secs
    while time.time() < e:
        if f(): return True
        time.sleep(.1)
    return False
rd = lambda: (lambda v: None if float(v[0] or 0) == 0 else (v[1] or '').strip("' "))(a.g('wh_total', 'rn_was'))
def is_(w, v, secs=12): ok(w, till(lambda: info() and rd() == v, secs), repr(rd()), info().get('status'))
put(None); a = b = None
try:
    a = Client(f'cta{PORT}', API, size=(1280, 720)); b = Client(f'ctb{PORT}', 'http://127.0.0.1:9', size=(640, 360), signed=False, fps=30, dat='/dev/null', args=('+qport', '4711'))
    time.sleep(8); a.cmd('bind F3 ready', 'qwl_go play'); s = ses('active', 2, 1, maps=['dm4'], server_port=SV, join_token='u8-aaa'); s['server_host'] = '127.0.0.1'
    for k, v in s.items():
        if v == 'rigtoken-1': s[k] = 'u8-aaa'
    put(s); ok('alone: no list', till(lambda: b'entered' in open(slog, 'rb').read(), 25) and rd() is None, repr(rd()))
    j = [f'setinfo qwleague_token "u101-bbb"', f'connect 127.0.0.1:{SV}']; b.cmd(*j)
    is_('warmup, nobody ready', '-', 25); time.sleep(3); a.shot(S + f'rd-{T}1.png')
    def g(*n): return [float(x or 0) for x in ([a.g(*n)] if len(n) == 1 else a.g(*n))]
    pic = lambda n: a.shot(S + f'ct-{T}-{n}.png')
    w = g('wh_total', 'wh_secs'); ok('the warmup reached the menu', w[0] == 2 and 5 < w[1] <= 60, w); ok('none of it in the server\'s own', not [k for k in info() if 'qwl' in k])
    b.key('Escape'); time.sleep(1); pic('warm'); b.shot(S + f'ct-{T}-other.png'); print('     ', a.disp, b.disp); ok('the orb ready', g('ob_lit') == [1], a.g('ob_was'))
    a.cmd('bind MOUSE2 "cmd orb"', 'cmd orb'); ok('thrown: dark', till(lambda: g('ob_lit') == [0], 2), a.g('ob_was')); ok('sticks: ring', till(lambda: g('ob_out') == [2], 4), a.g('ob_was')); time.sleep(.5); pic('stuck')
    ok('over: reloads', till(lambda: g('ob_out') == [0], 6) and g('ob_lit') == [0], a.g('ob_was')); pic('dark'); ok('ready again', till(lambda: g('ob_lit') == [1], 10), a.g('ob_was'))
    b.cmd('cmd ready'); a.key('F3'); ok('the countdown came', till(lambda: g('ch_left')[0] > 0, 5), a.g('ch_left')); seen = {g('ch_left')[0]}; time.sleep(1); b.shot(S + f'ct-{T}-other2.png'); e = time.time() + 14
    while time.time() < e and 'min left' not in info().get('status', ''): seen.add(g('ch_left')[0]); time.sleep(.15)
    ok('every second', {1, 2, 3, 4, 5} <= seen, sorted(seen)); time.sleep(.3); w = g('ch_left', 'wh_total'); ok('gone when the match starts', w == [0, 0], w); pic('live')
    a.cmd('menu_restart'); time.sleep(4); ok('menu reloaded midway: no old countdown, the orb kept', g('ch_left', 'wh_total') == [0, 0] and a.g('ob_was'), a.g('ob_was'))
    ok('no menu errors', not a.errors())
finally:
    print('FAILED IN ALL', bad)
    try: put(None)
    except Exception: pass
    for c in (a, b): c and c.close()
    sv.kill(); (R/f'ktx/ct{PORT}.cfg').unlink(missing_ok=True)
