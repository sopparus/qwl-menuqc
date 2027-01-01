import sys; from match import *
ctl(prod=1); put(None); c = Client(f'ht{PORT}', API); c.wait(5); c.cmd('developer 1'); c.cmd('qwl_go clips 0'); c.wait(3); n0 = len(log())
c.click(140, 420); c.wait(3); print([l for l in log() if 'matches' in l][:4]); s = c.g('rp_slot'); print('document', c.g(f'doc_key[{int(float(s))}]')); print(subprocess.run(['ss', '-tnp'], capture_output=True, text=True).stdout.count('ezquake')); c.close()
