"""rc2.py <port> [demo_autotrack]: the real clip 63 of match 7206 (clox, 943-973 s) with the real analysis: when it starts, whose eyes, how often track is said, a pause and a seek while paused, the end"""
import os
import sys; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); ctl(prod=1); put(None); urllib.request.urlopen(urllib.request.Request(API + '/_patch', data=json.dumps({r'GET /api/matches/7206$': {'hub_demo_download_url': f'http://127.0.0.1:{PORT}/_demo/7206.mvd.gz'}}).encode())).read()
c = Client(f'rc{PORT}', API, size=(1600, 900), env={'https_proxy': ''}); c.wait(5); c.cmd('qwl_go clips 0'); c.wait(3.5); c.click(383, 685); f = lambda *n: [float(c.g(x)) for x in n]
def dt():
    k = len(c.con()); c.cmd('echo DT $demotime'); e = time.time() + 3
    while time.time() < e:
        m = re.findall(r'DT ([\d.]+)', c.con()[k:])
        if m: return float(m[-1])
        c.wait(.05)
t = time.time()
while time.time() - t < 25 and c.g('rp_st') != '4': c.wait(.15)
print(f'started after {time.time() - t:.1f} s', c.g('rp_pov', 'rp_off', 'rp_at', 'rp_err')); base = 152.993896 + 15.101 + 943; c.wait(1.5)
a, b = dt(), f('rp_cur')[0]; print(f'the demo at {a - base:+.2f} s of the clip, the menu says {b:.2f}'); c.shot(S + 'rc2a.png')
c.key('period') if 0 else c.click(102, 876); c.wait(.8); p0 = dt(); c.wait(1); p1 = dt(); print(f'pause: the clock ran {p1 - p0:.2f} s'); c.key('l'); c.wait(2.5); p2 = dt(); c.wait(1); p3 = dt(); print(f'forward 10 s paused: {p2 - p1:+.2f} s, then {p3 - p2:.2f} s, the menu {f("rp_cur")[0]:.2f}, demon {p3 - base:.2f}'); c.move(1406, 876); c.wait(1.2); c.shot(S + 'rc2b.png'); print('tips:', c.g('tip_on', 'tip_since', 'ui_t', 'ui_alpha', 'clip_on', 'ui_mouse_x', 'ui_mouse_y', 'ui_v', 'CW', 'CH')); c.wait(1); c.shot(S + 'rc2d.png')
c.click(102, 876); c.wait(1); c.key('Up'); c.wait(.6); w = [(round(f('rp_cur')[0], 2), round(dt() - base, 2)) for _ in range(8)]; print('double speed, the menu against the demo:', w); c.key('Down'); c.wait(3); c.key('l'); c.wait(5); print('the end:', f('rp_cur', 'rp_speed'), 'demon', round(dt() - base, 2)); c.shot(S + 'rc2c.png')
con = c.con(); print('track complaints', con.count('no such player') + con.count('no player with userid'), 'Usage', con.count('Usage: demo_jump'), 'errors', c.errors() or 'none'); c.close()
