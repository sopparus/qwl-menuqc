"""room.py <port>: matches come back to (the menu started while they're on), the room opened, a map done, the result: by length of series and size."""
import sys; sys.argv = [sys.argv[0], sys.argv[1]] + sys.argv[2:]
import match as M; from match import *
def run(c, what, *steps, secs=1.6, pic=''):
    out = []
    for j, (s, cmds) in enumerate(steps):
        put(s); [c.cmd(x) for x in cmds]
        if s and not j and s['status'] == 'active': c.cmd('menu_restart'); c.wait(2.8); c.cmd('qwl_go play')      # (on already as the menu starts: its room, REJOIN)
        c.wait(secs)
        if s and s['status'] == 'active' and [float(x) for x in c.g('q_state', 'menu_open', 'join_shut')] != [5, 1, 0]: print('   (the room is not drawn:', c.g('q_state', 'menu_open', 'join_shut'), ')')
        if pic: c.shot(Q/f'review/rig/pic-{pic}-{j}.png')
        for e in c.errors(): out.append((j, *e)); c.cmd('menu_restart'); c.wait(2.2)
        if not c.alive(): out.append((j, 'THE CLIENT DIED')); break
    put(None); c.wait(.4); print(what, '->', out or 'no errors', flush=True)
if __name__ == '__main__':
    part, parts = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (0, 1)
    put(None); log(); c = Client(f'room{PORT}', API); end = time.time() + 40
    while time.time() < end and not any('/api/menu/state' in l for l in log()): time.sleep(.3)
    c.wait(2.5)
    def bo(k):
        a = ses('active', 1, k); i = a['id']; run(c, f'bo{k} the room', (a, ['qwl_go play']), (dict(ses('active', 1, k, new=False, won=(1,) * (k // 2)), id=i), []), (dict(ses('active', 1, k, new=False, won=(1, 2) * (k // 2)), id=i), []), (dict(ses('finished', 1, k, new=False, won=(1,) * (k // 2 + 1)), id=i), []), (None, []), pic=f'bo{k}')
    def nomaps(): a = ses('active', 1, 3, maps=[]); run(c, 'no maps', (a, ['qwl_go play']), (dict(ses('finished', 1, 3, new=False, maps=[]), id=a['id'], chosen_map=None), []), pic='nomaps', secs=4)
    def four(): a = ses('active', 4, 3); run(c, '4on4 the room', (a, ['qwl_go play']), (dict(ses('finished', 4, 3, new=False, won=(1, 1)), id=a['id']), []), pic='4on4')
    def many(): a = ses('active', 4, 3, extra=8); run(c, '16 players', (a, ['qwl_go play']), (dict(ses('active', 4, 3, new=False, extra=8, won=(1,)), id=a['id']), []), (dict(ses('finished', 4, 3, new=False, won=(1, 1), extra=8), id=a['id']), []), pic='16', secs=4.5)
    def alone(): a = ses('active', 1, 3, extra=-1); run(c, 'alone in the match', (a, ['qwl_go play']), (dict(ses('finished', 1, 3, new=False, won=(1, 1), extra=-1), id=a['id']), []))
    def pool(n): a = ses('banning', 1, 3); a['pool'] = [f'map{k}' for k in range(n)]; a['vote_counts'] = {} if not n else a['vote_counts']; run(c, f'{n} maps in the pool', (a, ['qwl_go play']), pic=f'pool{n}', secs=4)
    cases = [lambda: bo(1), lambda: bo(3), lambda: bo(5), lambda: bo(7), lambda: bo(9), nomaps, four, many, alone, lambda: pool(0), lambda: pool(12), lambda: pool(30)]
    for j, f in enumerate(cases):
        if j % parts == part: f()
    c.close()
