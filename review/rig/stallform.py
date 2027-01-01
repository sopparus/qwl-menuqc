"""stallform.py <port>: the sign-in page while the game stands still a while (SIGSTOP), the password half typed: is it still the password's caret? (QWL_DAT: another build)"""
import signal; from match import *
put(None); c = Client(f'sf{PORT}', API, size=(960, 540), signed=False, dat=os.environ.get('QWL_DAT')); c.wait(5); c.cmd('qwl_go signin'); c.wait(3); bad = 0
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
ok('starts on EMAIL', 'siemail' in str(c.g('fld_on')), c.g('fld_on')); [c.key(k) for k in ('b', 'l', 'a', 'Tab', 'h', 'e')]; c.wait(.3); ok('in the password', 'sipass' in str(c.g('fld_on')), c.g('fld_on')); t = c.g('sg_shown')
for s in (.4, 1.2, 4): c.p.send_signal(signal.SIGSTOP); time.sleep(s); c.p.send_signal(signal.SIGCONT); c.wait(.6); ok(f'stod still {s} s: still in the password', 'sipass' in str(c.g('fld_on')), c.g('fld_on')); c.key('m')
ok('the page did not start over', c.g('sg_shown') == t, t, c.g('sg_shown')); c.cmd('qwl_go home'); c.wait(1.2); c.cmd('qwl_go signin'); c.wait(1.2); ok('opened anew: EMAIL', 'siemail' in str(c.g('fld_on')), c.g('fld_on')); print(c.errors() or 'no errors'); c.close()
