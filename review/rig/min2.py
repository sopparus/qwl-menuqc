import sys; import match as M; from match import *
V = ('q_state', 'ss_id', 'ss_status', 'scr', 'mocked', 'drawn_t0', 'menu_open', 'ui_t', 'joined', 'me_state', 'api_polling')
put(None); log(); c = Client(f'mn{PORT}', API); c.wait(5.5); show = lambda w: print(f'{w:34}', dict(zip(V, c.g(*V))), flush=True)
show('start'); c.cmd('@min 1'); c.wait(.5); a = ses('ready_check', 1, 3); put(a); c.wait(1.5); show('min: found'); put(dict(ses('banning', 1, 3, new=False), id=a['id'])); c.wait(1.5); show('min: vote'); put(dict(ses('active', 1, 3, new=False), id=a['id'])); c.wait(3); show('min: server up'); c.wait(8); show('min: 11 s'); c.cmd('@min 0'); c.wait(1); show('in front 1 s'); c.wait(8); show('in front 9 s'); print(c.con()[-700:]); c.close()
