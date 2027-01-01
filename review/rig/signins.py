"""signins.py <port>: the sign-in's states in both clients, one beside the other (the original's left): the form, an error, busy, reconnect -> scratchpad/signins.png, and how far each row of text is off"""
import os, sys; os.environ.setdefault('SIZE', '960x540'); os.environ['API'] = 'x'
import mdump; from mdump import *
import numpy as np; from PIL import Image
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); W, H = SZ
def grab(env, f): subprocess.run(['import', '-window', 'root', '-crop', f'{W}x{H}+3+39', '+repage', f], env=env); return np.asarray(Image.open(f).convert('RGB')).astype(int)
def rows(a):      # where there's something bright between the form's sides
    m = (a[:, 340:620].max(2) > 105).sum(1) > 2; r = []; on = 0
    for y in range(H):
        if m[y] and not on: on = y or 1
        if not m[y] and on: r.append((on, y - 1)); on = 0
    return r
if __name__ == '__main__':
    put(None); c = Client(f'sgn{PORT}', API, size=SZ); o = Fork(); time.sleep(12); out = []; o.put('qwl_mousex 0'); c.cmd('qwl_nosplash 1')
    try:
        for a, b in (('', 'signin'), ('error', 'signin 5'), ('busy', 'signin 3'), ('reconnect', 'signin 4'), ('browser', 'signin 2')):
            o.put('qwl_mock signin ' + a); c.cmd('qwl_mock ' + b); time.sleep(4.5); p, q = grab(o.e, S + 'sg-o.png'), grab(c.env, S + 'sg-v.png'); print(a or 'form', '\n   o', rows(p), '\n   v', rows(q)); out.append(np.hstack([p, q]))
        print(c.errors())
    finally: o.close(); c.close()
    Image.fromarray(np.vstack(out).astype('uint8')).save(S + 'signins.png')
