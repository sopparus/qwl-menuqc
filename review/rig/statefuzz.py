"""statefuzz.py <port> <seed>...: the match itself told wrong (its fields spoiled, its status and id kept), at every stage of it."""
import sys; import match as M; from match import *
put(None); log(); c = Client(f'sf{PORT}', API); end = time.time() + 40; bad = n = 0
while time.time() < end and not any('/api/menu/state' in l for l in log()): time.sleep(.3)
c.wait(2.5)
for seed in sys.argv[2:]:
    for m in ('null', 'drop', 'type', 'big', 'neg', 'count', 'str'):
        ctl(mode=m, seed=seed, rate=.35, only='state', keep='status,id,session_id,session,queue,events')
        for st, kw, x in (('ready_check', {}, ''), ('banning', {}, ''), ('active', {}, 'qwl_go play'), ('active', {'won': (1,)}, ''), ('finished', {'won': (1, 2, 1)}, ''), ('aborted', {'my_end_title': 'Match called off', 'my_end_body': 'No.'}, '')):
            put(ses(st, 4, 3, **kw)); x and c.cmd(x); c.wait(1.1 if st != 'finished' else 2.5); n += 1
            for e in c.errors(): bad += 1; print('FAIL', seed, m, st, kw.get('won', ''), '|', *e, flush=True); c.cmd('menu_restart'); c.wait(2)
            if not c.alive(): print('THE CLIENT DIED', seed, m, st, repr(c.text()[-300:]), flush=True); sys.exit()
ctl(mode='pass', keep=''); put(None); c.close(); print(f'{n} states, {bad} errors')
