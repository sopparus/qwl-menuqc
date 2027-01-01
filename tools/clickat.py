"""clickat.py =some_command its_args: typed in the console (~, the line, ENTER, ~), _ a space after the first word
clickat.py x y [x2 y2]: one click (or a drag) in the window, in its own coordinates; both clients move their pointer by movement: from the corner"""
import os
import sys, time, pathlib; sys.path.insert(0, str(pathlib.Path.home()/'qwl-menuqc/run/pyx')) if (pathlib.Path.home()/'qwl-menuqc/run/pyx').exists() else sys.path.insert(0, os.path.expanduser('~/qwl-menuqc/run/pyx'))
from Xlib import X, XK, display; from Xlib.ext import xtest
d = display.Display()
if sys.argv[1][0] == '=':
    def key(name, shift=0):
        c = d.keysym_to_keycode(XK.string_to_keysym(name)); sh = d.keysym_to_keycode(XK.XK_Shift_L)
        if shift: xtest.fake_input(d, X.KeyPress, sh)
        xtest.fake_input(d, X.KeyPress, c); d.sync(); time.sleep(.03); xtest.fake_input(d, X.KeyRelease, c)
        if shift: xtest.fake_input(d, X.KeyRelease, sh)
        d.sync(); time.sleep(.03)
    key('grave'); time.sleep(.4)
    for ch in ' '.join(sys.argv[1:])[1:]: key({' ': 'space', '_': 'underscore', '.': 'period', '/': 'slash', '-': 'minus'}.get(ch, ch), ch == '_')
    key('Return'); time.sleep(.2); key('grave'); sys.exit()
v = list(map(int, sys.argv[1:]))
def by(x, y): xtest.fake_input(d, X.MotionNotify, 1, x=x, y=y); d.sync()
by(-4000, -4000); time.sleep(.2); by(v[0], v[1]); time.sleep(.35); xtest.fake_input(d, X.ButtonPress, 1); d.sync(); time.sleep(.12)
if len(v) > 2:
    for i in range(8): by(*[(q * (i + 1) // 8) - (q * i // 8) for q in (v[2] - v[0], v[3] - v[1])]); time.sleep(.06)
    time.sleep(.2)
xtest.fake_input(d, X.ButtonRelease, 1); d.sync(); time.sleep(.05)
