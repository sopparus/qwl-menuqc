"""after.py <port> [side] [secs…]: a match over as our menu tells it (its end not seen in its game): what's on and a picture at each moment"""
import os
import sys; from match import *
if __name__ == '__main__':
    side = int(sys.argv[2]) if len(sys.argv) > 2 else 1; at = [float(x) for x in sys.argv[3:]] or [1, 4, 9, 11, 14, 18]
    put(None); c = Client(f'after{PORT}', API, size=(960, 540)); time.sleep(6); c.cmd('qwl_go play'); time.sleep(1)
    try:
        a = ses('active', side, 3, won=(1, 2)); put(a); time.sleep(4); print('playing', c.g('q_state', 'ss_id', 'done_id', 'scr'))
        f = ses('finished', side, 3, won=(1, 2, 1), new=False); f['id'] = a['id']; put(f); t0 = time.time()
        for t in at:
            time.sleep(max(0, t0 + t - time.time())); print(t, c.g('q_state', 'ss_id', 'done_id', 'af_ph', 'af_seen', 'scr')); c.shot(os.path.expanduser(f'~/qwl-menuqc/run/tmp/af-{t:g}.png'))
        [print('FAIL', e) for e in c.errors()]; print(*[l[:160] for l in log()][-12:], sep='\n')
    finally: put(None); c.close()
