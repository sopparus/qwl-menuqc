"""oldsign.py <port>: (with.sh <port> http://127.0.0.1:8004 oldsign.py) signed out, with a menu too old for the brain: what the sign-in page says"""
import os
from match import *
c = Client(f'os{PORT}', API, size=(1280, 720), signed=False); c.wait(5); c.cmd('qwl_go signin'); c.wait(4); c.click(642, 371, hold=.35); [c.wait(.3) for i in range(12) if len(c.g('old_say')[0] if isinstance(c.g('old_say'), list) else c.g('old_say')) < 4]; c.wait(1); c.shot(os.path.expanduser('~/qwl-menuqc/run/tmp/oldsign.png')); print(c.g('scr', 'si_state', 'si_error', 'old_say'), c.errors()); c.close()
