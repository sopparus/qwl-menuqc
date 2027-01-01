import sys; from match import *
ctl(prod=1); put(None); c = Client(f'hs{PORT}', API); c.wait(5); c.cmd('developer 1'); c.cmd('qwl_go clips 0'); c.wait(3); n = len(c.con()); c.click(140, 420); c.wait(5); print([l for l in c.con()[n:].split('\n') if re.search(r'(?i)uri|http|curl|ssl|cert|web|replay', l)][:12]); print(c.g('rp_st', 'rp_err')); c.close()
