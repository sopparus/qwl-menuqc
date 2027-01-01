"""stall.py <port> dead|hang|ready|vote|draw: the way into a match, stuck: what it says, ESC to the menu, RETURN back (screen 960x540)."""
import sys; import match as M; from match import *; import socket, threading
what = sys.argv[2]; SVP = PORT + 20000; sv = {'server_port': SVP, 'connect_deadline_at': time.time() + 280}; ok = True
def say(good, *a):
    global ok; ok &= bool(good); print('  OK  ' if good else '  FAIL ', *a, flush=True)
def hang():      # it takes you, then says nothing more
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(('127.0.0.1', SVP))
    while True:
        m, a = s.recvfrom(4000)
        if m.startswith(b'\xff\xff\xff\xffgetchallenge'): s.sendto(b'\xff\xff\xff\xffc12345\0', a)
        elif m.startswith(b'\xff\xff\xff\xffconnect'): s.sendto(b'\xff\xff\xff\xffj', a)
if what == 'hang': threading.Thread(target=hang, daemon=True).start()
put(None); log(); c = Client(f'stall{PORT}', API); end = time.time() + 40
while time.time() < end and not any('/api/menu/state' in l for l in log()): time.sleep(.3)
c.wait(2.5); c.cmd('qwl_go home'); c.wait(.6)
def g(n): v = c.g(n); return float(v) if v and re.fullmatch(r'-?[\d.]+(e[+-]?\d+)?', v) else v
a = ses('ready_check', 1, 3, ready_deadline_at=time.time() + (-9 if what == 'ready' else 40)); i = a['id']; put(a); c.wait(1.8); stage = lambda st, **k: put(dict(ses(st, 1, 3, new=False, **k), id=i))
def pic(n): c.shot(Q/f'review/rig/pic-stall-{what}-{n}.png')
def until(f, secs):
    e = time.time() + secs
    while time.time() < e:
        if f(): return True
        time.sleep(.3)
    return False
if what == 'ready':
    r = ses('ready_check', 1, 3, new=False, ready_deadline_at=time.time() - 7); r['id'] = i; r['players'][0]['ready'] = True; put(r); c.wait(1.5); say(g('q_state') == 3, 'ready, waiting for the other'); c.key('Escape'); c.wait(.4); say(g('away_id') == i, 'ready: ESC steps out at once'); c.click(565, 524); c.wait(.8); say(g('away_id') == 0, 'RETURN: back'); c.wait(3.5); pic(0)
elif what == 'vote':
    stage('banning', vote_deadline_at=time.time() - 12); c.wait(1.5); say(g('q_state') == 4, 'the vote'); c.key('Escape'); c.wait(.4); say(g('away_id') == 0, 'ESC does nothing before it has stalled'); c.wait(4); pic(0)
else:
    stage('banning'); c.wait(1.2); stage('spawning'); c.wait(1)
    if what == 'draw': c.wait(41); pic(0)
    else:
        stage('active', **sv); say(until(lambda: g('q_state') == 5, 40), 'on the way in'); c.wait(1.5); pic('in'); c.key('Escape'); c.wait(.4); say(g('away_id') == 0, 'ESC does nothing while all goes as it should')
        if what == 'dead': say(until(lambda: g('join_tries') == 4, 40), 'three tries, then it gives up'); c.wait(.5); pic(0); n = c.con().count('connect'); c.key('Return'); c.wait(1); say(g('join_tries') == 1, 'ENTER tries again', g('join_tries')); say(until(lambda: g('join_tries') == 4, 40), 'and gives up again')
        else: c.wait(29); pic(0); say(g('join_tries') == 1, 'connected: no more tries', g('join_tries'))
c.key('Escape'); c.wait(1); say(g('away_id') == i, 'ESC: the menu meanwhile'); pic(1); c.cmd('qwl_go ladder'); c.wait(1.2); pic(2); c.cmd('qwl_go play'); c.wait(.8); pic(3)
c.click(565, 524); c.wait(.8); say(g('away_id') == 0, 'RETURN: back'); pic(4)
if what == 'dead': say(g('join_tries') == 1, 'and tries anew', g('join_tries'))
e = c.errors(); say(not e, 'no errors in the menu', e or ''); put(None); c.wait(1); say(g('q_state') == 0, 'the match gone: nothing left', g('q_state')); c.close(); print(what, 'ALL OK' if ok else 'FAIL')
