"""ready.py <port> [mod]: who's ready by name (qwl_ready, which KTX tells the menu alone), two players on a real server; mod: with the client module too. Its server: run/tmp/svr, a copy of
run/svk with the KTX of docs/testserver/ktx-ready.patch in ktx/qwprogs.so"""
import os; os.environ.setdefault('SIZE', '1280x720'); os.environ['API'] = 'x'
import sys, socket; from match import *
MOD = 'mod' in sys.argv[2:]; SV = 28970 + PORT % 10; S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); R = Q/'run/tmp/svr'; T = 'm' if MOD else 'n'; bad = 0
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
cfg = (Q/'run/svk/ktx/realgame.cfg').read_text().split('map dm4')[0].replace('"rigtoken-1"', '"u8-aaa u101-bbb"') + 'set k_mm_bots 0\nset k_mm_players 2\nset k_series_bestof 1\nset k_series_maps "dm4"\nset k_mm_warmup 60\n' + ('' if MOD else 'set sv_csqc_progname none.dat\n') + 'map dm4\n'
(R/f'ktx/rd{PORT}.cfg').write_text(cfg); slog = S + f'rd-sv{PORT}.log'
sv = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', str(SV), '-mem', '64', '+exec', f'rd{PORT}.cfg'], cwd=R, stdin=subprocess.PIPE, stdout=open(slog, 'wb'), stderr=subprocess.STDOUT)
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
    a = Client(f'rda{PORT}', API, size=(1280, 720)); b = Client(f'rdb{PORT}', 'http://127.0.0.1:9', size=(640, 360), signed=False, fps=30, args=('+qport', '4711'))
    time.sleep(8); a.cmd('bind F3 ready', 'qwl_go play'); s = ses('active', 2, 1, maps=['dm4'], server_port=SV, join_token='u8-aaa'); s['server_host'] = '127.0.0.1'
    for k, v in s.items():
        if v == 'rigtoken-1': s[k] = 'u8-aaa'
    put(s); ok('alone: no list', till(lambda: b'entered' in open(slog, 'rb').read(), 25) and rd() is None, repr(rd()))
    j = [f'setinfo qwleague_token "u101-bbb"', f'connect 127.0.0.1:{SV}']; b.cmd(*j)
    is_('warmup, nobody ready', '-', 25); time.sleep(3); a.shot(S + f'rd-{T}1.png')
    ok('orb mode off: no mark', a.g('ob_was').strip("' ")[:3] == 'off' and float(a.g('ob_lit')) == 0, a.g('ob_was'), a.disp)
    ok('none of it in the server\'s own', not [k for k in info() if 'qwl' in k], len(str(info()))); b.cmd('cmd ready'); is_('the other one ready', '101'); time.sleep(1); a.shot(S + f'rd-{T}2.png'); ok('the menu: not you', a.g('rc_ready') in ('0', '0.0'), a.g('rc_ready'))
    b.cmd('cmd break'); is_('the other one takes it back', '-')
    a.key('F3'); is_('you ready, with your key', '8'); time.sleep(1); a.shot(S + f'rd-{T}3.png'); ok('the menu: you are ready', float(a.g('rc_ready')) == 1, a.g('rc_ready'))
    b.cmd('disconnect'); is_('the other one leaves: no warmup, no list', None); time.sleep(1); a.shot(S + f'rd-{T}4.png')
    b.cmd(*j); ok('the other one back: the list again', till(lambda: rd() is not None, 20), repr(rd())); was = rd(); time.sleep(1)
    if was == '-': a.cmd('cmd ready'); is_('you ready again', '8')
    b.cmd('cmd ready'); ok('all ready: countdown, no list', till(lambda: info().get('status') == 'Countdown' or 'min left' in info().get('status', ''), 12) and till(lambda: rd() is None, 3), repr(rd()), info().get('status'))
    ok('the game on', till(lambda: 'min left' in info().get('status', ''), 20) and rd() is None, info().get('status')); a.shot(S + f'rd-{T}5.png')
    ok('no menu errors', not a.errors())
finally:
    print('FAILED IN ALL', bad)
    try: put(None)
    except Exception: pass
    for c in (a, b): c and c.close()
    sv.kill(); (R/f'ktx/rd{PORT}.cfg').unlink(missing_ok=True)
