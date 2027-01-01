"""probe.py <port> <scene> <variables,…>…: a match's scene (mdump.py's words) in our menu, and what some variables are then"""
import os
import sys; from match import *
if __name__ == '__main__':
    put(None); c = Client(f'probe{PORT}', API); time.sleep(6); c.cmd('qwl_go play'); time.sleep(1)
    try:
        st, *a = sys.argv[2].split(','); k = dict(x.split('=') for x in a); put(ses(st, int(k.get('side', 1)), int(k.get('bo', 3)), won=tuple(int(x) for x in k.get('won', '').split('.') if x))); time.sleep(float(k.get('t', 6)))
        for v in sys.argv[3:]: print(v, c.g(*v.split(',')) if hasattr(c, 'g') else '')
        c.shot(os.path.expanduser(f'~/qwl-menuqc/run/tmp/st-probe.png')); [print('FAIL', e) for e in c.errors()]
    finally: put(None); c.close()
