"""voicedrag.py <port>: the VOICE page's place for who's talking dragged, its keys bound, swapped and let go again"""
import os
import sys; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); c = Client(f'vd{PORT}', API, size=(1600, 900)); c.wait(5); c.cmd('developer 1'); bad = 0
def ok(w, v, *a):
    global bad; bad += not v; print('OK  ' if v else 'FAIL ', w, *a, flush=True)
def con(cmd, rx, d='?'):
    k = len(c.con()); c.cmd(cmd); e = time.time() + 4
    while time.time() < e:
        c.wait(.15); m = re.findall(rx, c.con()[k:])
        if m: return m[-1]
    return d
V = ('hud_voice_align_x', 'hud_voice_align_y', 'hud_voice_pos_x', 'hud_voice_pos_y'); pos = lambda: [con(n, r'current value is "(.*?)"') for n in V]
c.cmd('qwl_go setup . 5'); c.wait(1.5); a = pos(); c.drag(1312, 733, 1480, 780); c.wait(.6); b = pos(); ok('dragged right and down', a != b, a, b); c.shot(S + 'vd0.png')
c.drag(1470, 780, 1312, 690); c.wait(.6); d = pos(); ok('up to the left', d != b, d)
bind = lambda k: con('bind ' + k, r'"%s" = "(.*?)"|"%s" is (not bound)' % (k, k), ('?', '?'))
c.click(1196, 706, hold=.2); c.wait(.4); c.key('v'); c.wait(.6); ok('PUSH TO TALK on v', '+voip' in str(bind('v')), bind('v'))
c.click(1196, 756, hold=.2); c.wait(.4); c.key('v'); c.wait(.6); ok('the same key to MUTE: moved', '+voip' not in str(bind('v')) and str(bind('v')) != "('?', '?')", bind('v'))
c.click(1196, 756, hold=.2); c.wait(.4); c.key('Escape'); c.wait(.6); ok('ESC while it waits: still there', c.g('scr') == '17', c.g('scr'), bind('v'))
c.shot(S + 'vd1.png'); print(bad, 'errors;', c.errors() or 'no script errors'); c.close()
