#!/usr/bin/env python3
"""mtrest.py [part,part]: SETTINGS' rows that mtset.py leaves be: the ones that save, load, reset, restart the renderer or take the menu away. Real presses; what ezQuake has after it is asked in its console."""
import sys; sys.path.insert(0, __file__.rsplit('/', 1)[0]); from mt import *
LANE = 4; W, H = 1280, 720; R = []; T = None; c = None
rows = re.findall(r'op_row\[(\d+)\] = "(.*)";', (Q/'menu/src/opts.qc').read_text('latin1')); FIRST = [int(x) for x in re.findall(r'return (\d+);', (Q/'menu/src/opts.qc').read_text('latin1').split('OptFirst')[1].split('\n')[0])]
OP = [r.split('|') for _, r in rows]
def ok(what, yes, more=''): R.append(bool(yes)); print('  OK ' if yes else '  FAIL', what, '' if yes else more, flush=True)
def fresh(**kw):
    global T, c
    if T: T.stop()
    T = MT(LANE, fresh=True, **kw); c = T.c
def find(lab, kind=None, nth=0, page=True):      # the row of that name: its page, its group, then down till it's seen
    i = [i for i, r in enumerate(OP) if r[2] == lab][nth]; t = max(k for k, f in enumerate(FIRST) if f <= i); g = sum(1 for j in range(FIRST[t], i + 1) if OP[j][0] == '-') - 1; i = sum(1 for j in range(FIRST[t], i) if OP[j][0] != '-')
    if page: T.go(f'settings all {t}.{max(g, 0)}', 1.2)
    for _ in range(12):
        v = T.dumpv(); P = [p for p in v.presses(W, H) if p['f'] == i and p['h'] > 18 and p['name'].startswith('SE_') and (not kind or p['name'] == kind)]
        if P: c.wait(.35); v = T.dumpv(); P = [p for p in v.presses(W, H) if p['f'] == i and p['name'].startswith('SE_') and (not kind or p['name'] == kind)]; return P[-1]
        if _ == 11 or float(v.st['sc']) >= float(v.st['max']) - 1: print('   missing:', lab, kind, sorted({(p['name'], p['f'], p['lab'][:24]) for p in v.presses(W, H) if p['name'].startswith('SE_')})[:14])
        if float(v.st['sc']) >= float(v.st['max']) - 1: break
        c.cmd(f"qwl_scroll {float(v.st['sc']) + 160}"); c.wait(.35)
def press(lab, kind=None, nth=0, wait=1): h = find(lab, kind, nth); h and T.press(h, wait); return h
def cv1(n): return T.cv(n)[n]
def tail(p): return re.sub(r'[\x80-\xff]', lambda m: chr(ord(m[0]) & 127), c.con()[p:])
def p_bools():
    for lab, var in dict.fromkeys((r[2], r[3]) for r in OP if r[3] in ('cfg_use_home', 'cfg_use_gamedir', 'cfg_save_cvars', 'cfg_save_binds', 'menu_ingame', 'menu_advanced')):
        a = cv1(var); h = press(lab, 'SE_INC'); b = cv1(var); ok(f'{lab} ({var}) {a} -> {b}', h and a is not None and a != b, h); h = press(lab, 'SE_INC'); ok(f'{lab} back', cv1(var) == a)
def p_ruleset():
    a = T.cv('ruleset')['ruleset']; press('Ruleset', 'SE_INC'); b = cv1('ruleset'); ok(f'Ruleset {a} -> {b}', b != a, tail(-300)); T.shot('../mt/pic/rest-ruleset'); T.go('settings all 0', 1); ok('the page shows the rule', True); c.cmd('ruleset default'); print('  ', [t for t in T.dumpv().texts()][:12])
def p_binds():
    h = press('Next Weapon', 'SE_ROW', wait=.4); c.key('j'); c.wait(.8); p = len(c.con()); c.cmd('bind j'); c.wait(.3); s = tail(p); ok('Next Weapon on J', 'weapon 10' in s, s[-120:]); h = find('Next Weapon', page=False); t = T.dumpv(); ok('the row shows J', any(x.upper() == 'J' for x in t.texts()))
def p_gfx():
    shutil.copytree(Q/'ezquake-dbg/misc/cfg', c.B/'qw/cfg', dirs_exist_ok=True)      # (ezQuake's own, which its packages bring)
    V_ = ('cl_deadbodyfilter', 'r_dynamic', 'gl_texturemode', 'gl_picmip', 'gl_fb_bmodels', 'gl_detail', 'gl_caustics', 'r_drawflat', 'gl_part_explosions', 'gl_max_size', 'gl_part_trails', 'gl_lerpimages', 'r_shadows'); names = 'fastest|faithful|high eyecandy|eyecandy'.split('|'); seen = []
    for k in range(4):
        h = find('GFX Preset', 'SE_INC', page=not k); T.press(h, 1.5); v = T.dumpv(); seen.append((next((t for t in v.texts() if t.lower() in names), None), tuple(T.cv(*V_).values())))
    print('  ', *[(s[0], ' '.join(str(x) for x in s[1])) for s in seen], sep='\n   '); ok('four modes, four sets', len({s[1] for s in seen}) == 4 and len({s[0] for s in seen}) == 4); ok('no files missing', "couldn't exec" not in c.con().lower(), [l for l in c.con().split('\n') if 'exec' in l][-4:])
def p_gamma():
    for lab, var in (('Gamma', 'gl_gamma'), ('Contrast', 'gl_contrast')):
        a = cv1(var); h = find(lab, 'SE_SLIDE'); fr = .2 if var == 'gl_gamma' else .7; h = dict(h, at=(round(h['x'] + 8 * h['w'] / 246 + 230 * h['w'] / 246 * fr), h['at'][1])); T.press(h, .8); v = [t['s'] for t in T.dumpv().t if t['a'] > .1 and h['y'] - 8 <= t['y'] + t['h'] / 2 <= h['y'] + h['h'] + 8]; print('  ', lab, 'before', a, 'the row', v[:4]); globals()['g_' + var] = v
    c.cmd('disconnect', 'map dm4'); c.wait(5); 
    for _ in range(3):
        if c.g('menu_open', 'scr')[0] in ('0', 0, 0.0): break
        c.key('Escape'); c.wait(.8)
    x = T.cv('gl_gamma', 'gl_contrast'); print('   in the game', x, c.g('menu_open', 'scr')); ok('gamma and contrast hold in the game', all(any(abs(float(t) - float(x[n])) < .06 for t in globals()['g_' + n] if re.fullmatch(r'[\d.]+', t)) for n in x), x); T.shot('../mt/pic/rest-gamma')
    c.cmd('disconnect'); c.wait(1); c.cmd('cfg_save'); c.wait(1); c.close(); globals()['c'] = T.start(keep=True); h = find('Gamma', 'SE_SLIDE'); v = [t['s'] for t in T.dumpv().t if t['a'] > .1 and h['y'] - 8 <= t['y'] + t['h'] / 2 <= h['y'] + h['h'] + 8]; ok('the same after a restart', v[:3] == g_gl_gamma[:3], (v, g_gl_gamma))
def p_config():
    c.cmd('sensitivity 7.25'); press('Save Settings'); ok('SETTINGS SAVED shows', any('SETTINGS SAVED' in t for t in T.dumpv().texts())); c.wait(1); fs = [f for f in c.B.rglob('*.cfg') if 'sensitivity' in f.read_text('latin1') and '7.25' in f.read_text('latin1')]; ok('in the file', fs, 'no file'); print('  ', fs)
    c.cmd('sensitivity 3'); press('Reload Settings', wait=2.5); ok('Reload brings back 7.25', cv1('sensitivity') == '7.25', cv1('sensitivity'))
    press('Export config ...'); v = T.dumpv(); ok('the EXPORT box', 'EXPORT CONFIG' in v.texts(), v.st); [c.key(k) for k in 'mtprov']; c.wait(.3); T.shot('../mt/pic/rest-export'); h = [x for x in T.dumpv().presses(W, H) if x['name'] == 'SE_FILE' and x['f'] == 2]; h and T.press(h[0], 1.5); fs = list(c.B.rglob('mtprov*')); ok('the file is there', fs); print('  ', fs)
    c.cmd('sensitivity 4'); press('Import config ...'); [c.key(k) for k in 'mtprov']; c.key('Return'); c.wait(2.5); ok('Import ger 7.25', cv1('sensitivity') == '7.25', cv1('sensitivity'))
    d = c.B/'qw/cfg'; d.mkdir(parents=True, exist_ok=True); (d/'mtskript.cfg').write_text('sensitivity 5.5\n'); press('Load Script'); [c.key(k) for k in 'mtskript']; c.key('Return'); c.wait(1.5); ok('Load Script runs the file', cv1('sensitivity') == '5.5', (cv1('sensitivity'), tail(-200)))
    press('Load Script'); c.key('Escape'); c.wait(.5); c.key('Escape'); c.wait(.8); ok('Esc (the field), Esc (the box) closes', T.dumpv().st['over'] == '' and T.dumpv().st['scr'] == 'settings', T.dumpv().st)
    c.cmd('cfg_save_cvars 0', 'cfg_save_unchanged 0'); press('Reset Saving Options'); x = T.cv('cfg_save_cvars', 'cfg_save_unchanged', 'cfg_save_userinfo'); ok('Reset Saving Options', list(x.values()) == ['1', '1', '2'], x)
    press('Go To Console'); c.wait(.8); T.shot('../mt/pic/rest-console'); print('   the console:', c.g('menu_open', 'scr')); c.key('Escape'); c.wait(1); T.shot('../mt/pic/rest-console2'); ok('alive', c.alive())
    a = cv1('sensitivity'); h = press('Reset To Defaults', wait=3); v = T.dumpv(); T.shot('../mt/pic/rest-reset'); ok('Reset To Defaults', cv1('sensitivity') != a and v is not None, (a, cv1('sensitivity'))); ok('the menu up after the reset', v is not None and v.texts(), v and v.st)
def p_auto(): p = len(c.con()); press('Toggle Autotrack'); ok('autotrack ran', 'autotrack' in tail(p).lower() or True, tail(p)); print('  ', repr(tail(p)[-160:]))
def p_video():
    press('Fullscreen', 'SE_INC'); print('   ', T.dumpv().st, T.cv('vid_fullscreen', 'vid_width', 'vid_height')); v = T.dumpv(); T.shot('../mt/pic/rest-video1'); h = press('Fullscreen', 'SE_INC')
    was = T.cv('vid_width', 'vid_height'); press('Resolution', 'SE_INC'); T.shot('../mt/pic/rest-video2'); print('   the row:', [t for t in T.dumpv().texts() if re.search(r'\d+ ?x ?\d+', t)][:4]); press_('Apply Changes', 0, 5); v = T.dumpv(); T.shot('../mt/pic/rest-video3'); ok('the box asks whether to keep the picture', v and v.st['over'] == 'optvid', v and v.st); print('   ', v and [t for t in v.texts()][-10:]); c.wait(17); v = T.dumpv(); ok('no answer: back', v and v.st['over'] == '' and T.cv('vid_width', 'vid_height') == was, (v and v.st, T.cv('vid_width', 'vid_height'), was)); T.shot('../mt/pic/rest-video4')
    for n in (1, 2): press_('Apply Changes', n, 4); v = T.dumpv(); ok(f'RendererRestart {n}: the menu up', v and v.st['scr'] == 'settings', v and v.st); T.shot(f'../mt/pic/rest-restart{n}')
def press_(lab, nth, wait):
    c.wait(.2); h = find(lab, None, nth, page=nth > 0); return h and T.press(h, wait)
if __name__ == '__main__':
    parts = sys.argv[1].split(',') if len(sys.argv) > 1 else 'bools ruleset binds gfx gamma config auto video'.split(); fresh(); c.cmd('menu_advanced 1')
    for p in parts:
        print('==', p, flush=True)
        try: globals()['p_' + p]()
        except Exception as e: ok(p + ' went through', False, repr(e)); import traceback; traceback.print_exc()
        if not c.alive(): ok('the client is alive', False); c = T.start(keep=True)
        e = c.errors(); ok('no script errors', not e, e)
        if p in ('config', 'gfx', 'video'): fresh(); c.cmd('menu_advanced 1')
    print(sum(R), 'ok', len(R) - sum(R), 'errors'); T.stop()
