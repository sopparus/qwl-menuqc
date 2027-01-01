"""ends.py <port>: what follows a match, all of it (result, board, summary, progress), for odd endings; each ~16 s."""
import sys; import match as M; from match import *
put(None); log(); c = Client(f'ends{PORT}', API); end = time.time() + 40
while time.time() < end and not any('/api/menu/state' in l for l in log()): time.sleep(.3)
c.wait(2.5)
A = {'without maps': dict(maps=[], kw=dict(chosen_map=None)), 'without a report': dict(won=(1, 1), kw=dict(recorded_match_id=None)), 'draw': dict(won=(1, 2), kw=dict(my_elo_delta=0)), 'lag 0': dict(won=(1, 1), kw=dict(my_team=None)), '12 players': dict(won=(1, 1), extra=4, side=4), 'walkover': dict(won=(), kw=dict(end_reason='forfeit', my_end_title='Forfeit', my_end_body='Your opponent left.'))}
for k in (sys.argv[2:] or A):
    a = A[k]; s = ses('active', a.get('side', 1), 3, extra=a.get('extra', 0)); put(s); c.cmd('qwl_go play'); c.wait(1.5); f = dict(ses('finished', a.get('side', 1), 3, new=False, extra=a.get('extra', 0), won=a.get('won', ()), **({'maps': a['maps']} if 'maps' in a else {})), id=s['id'], **a.get('kw', {})); put(f); out = []
    for j in range(7): c.wait(2.2); out += c.errors()
    c.shot(Q/f'review/rig/pic-end-{k.replace(" ", "_")}.png'); print(k, '->', out or 'no errors', flush=True); put(None); c.cmd('menu_restart') if out else c.cmd('qwl_go home'); c.wait(2)
c.close()
