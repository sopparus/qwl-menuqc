import sys; import match as M; from match import *
put(None); log(); c = Client(f'mn{PORT}', API); c.wait(5.5); show = lambda w: print(f'{w:34}', c.g('q_state', 'ui_t'), 'frames', c.perf()[3], flush=True)
show('start'); c.wait(1); show('1 s'); c.cmd('@min 1'); c.wait(1); show('min'); c.cmd('@min 0'); c.wait(1); show('back without a match'); c.wait(1); show('back +1'); a = ses('ready_check', 1, 3); put(a); c.wait(1.5); show('found, in front'); c.cmd('@min 1'); c.wait(1.5); show('min'); c.cmd('@min 0'); c.wait(1); show('back'); c.wait(1); show('back +1'); c.close()
