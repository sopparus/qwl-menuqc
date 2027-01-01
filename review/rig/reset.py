"""reset.py <port>: cfg_reset by the console, with the menu loaded and with none: where does the client stand?"""
import sys; from match import *
for nm in ('without a menu', 'with a menu'):
    put(None); c = Client(f'rs{PORT}', API); c.wait(1)
    if nm == 'without a menu': c.close(); (c.B/'qw/menu.dat').rename(c.B/'qw/menu.off'); d = c.B; c.p = subprocess.Popen(c.p.args, env=c.env | {'DISPLAY': c.disp}, stdin=subprocess.PIPE, stdout=open(c.log, 'wb'), stderr=subprocess.STDOUT); c.xv = subprocess.Popen(['Xvfb', c.disp, '-screen', '0', '1000x600x24'], stderr=subprocess.DEVNULL); c.p.kill(); time.sleep(1); c.p = subprocess.Popen(c.p.args, env=c.env, stdin=subprocess.PIPE, stdout=open(c.log, 'wb'), stderr=subprocess.STDOUT)
    c.wait(5); print(nm, 'before', c.alive(), end=' '); c.cmd('cfg_reset'); c.wait(3); a = c.alive(); print('after cfg_reset: alive', a)
    if not a: print(subprocess.run(f'timeout 25 gdb -p {c.p.pid} -batch -ex "bt 24" 2>/dev/null | grep "^#" | cut -c1-170', shell=True, capture_output=True, text=True).stdout)
    c.close()
