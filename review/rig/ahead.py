"""ahead.py <port>: what's fetched ahead: every tab's answer once you're in (one after the other), nothing again as you go there, a name's and a tab's as the pointer rests on them"""
import os
import sys; from match import *
def ok(w, v, *a): print('OK  ' if v else 'FAIL ', w, *a, flush=True)
def gets(): return [l.split(' ', 4)[-1] for l in log() if 'GET /api' in l]
put(None); log(); c = Client(f'ahead{PORT}', API); time.sleep(9); L = gets(); print('   vid start:', len(L), 'requests'); [print('     ', l[:110]) for l in L]
want = ('leaderboard?mode=', 'clans?mode=', 'tournaments?limit=100', 'active-games', 'matches?limit=20', 'upcoming', 'clips?limit=40')
ok('every tab\'s answers fetched', all(any(w in l for l in L) for w in want), [w for w in want if not any(w in l for l in L)]); ok('none twice', len(set(L)) == len(L), sorted(l for l in set(L) if L.count(l) > 1))
for t, w in (('ladder', want[0]), ('clans', want[1]), ('tournaments', want[2]), ('recent', want[4]), ('schedule', want[5]), ('clips', want[6])):
    c.cmd('qwl_go ' + t); time.sleep(1.2); g = gets(); ok(t + ': its answer was there already', not any(w in l for l in g), [l[:90] for l in g])
c.cmd('qwl_go ladder'); time.sleep(1.5); gets(); c.move(300, 330); time.sleep(1); g = gets(); ok('the pointer on a player', any('/stats?region=eu' in l for l in g), [l[:90] for l in g]); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/ahead.png'))
print('errors in the menu:', c.errors()); c.close()
