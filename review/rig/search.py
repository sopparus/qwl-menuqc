"""search.py <port>: what's typed in the ladder's and the clans' search is gone the next visit, kept on the way back out of a clan"""
import os
import sys; from rig import *
PORT = int(sys.argv[1]); c = Client(f'back{PORT}', f'http://127.0.0.1:{PORT}', size=(960, 540)); c.wait(8); bad = 0
def go(p, *a): c.cmd(f'qwl_go {p} ' + ' '.join(a or ['.', '0'])); c.wait(1)
def typ(t): [c.key(k) for k in t]; c.wait(.5)
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
for page, at, word in (('ladder', (90, 130), 'loc'), ('clans', (90, 130), 'red')):
    go('home'); go(page)
    for x, y in [(x, y) for y in (100, 115, 130, 145, 160, 175, 190) for x in (120, 260)]:
        c.click(x, y, hold=.1); c.wait(.2)
        if c.g('fld_on').strip("'") == page: break
    else: c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/search.png'))
    typ(word); n = c.g('fld_pos'); ok(page + ': written', n == str(len(word)), n, c.g('fld_on'))
    if page == 'clans': go('clan', '1', '0'); c.key('Escape'); c.wait(.8); c.click(x, y, hold=.1); c.wait(.3); ok('out of the clan: still there', c.g('fld_pos') == '3', c.g('scr', 'fld_pos'))
    go('home'); go(page); c.click(x, y, hold=.1); c.wait(.3); ok(page + ': the next visit empty', c.g('fld_pos') == '0' and c.g('fld_on').strip("'") == page, c.g('fld_on', 'fld_pos'))
print(bad, 'errors;', c.errors() or 'no script errors'); c.close()
