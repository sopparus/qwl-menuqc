"""gamma.py <config.cfg>: a player's own config with a bright gamma: the menu's colours as with none, theirs back where it's closed, saved, restarted and quit."""
import sys, shutil; from rig import *
B = Q/'run/tmp/base-gamma'; CFG = pathlib.Path(sys.argv[1]); ok = lambda w, v, *a: print('OK  ' if v else 'FAIL ', w, *a, flush=True)
subprocess.run(['rsync', '-a', '--delete', str(Q/'run/base-menu')+'/', str(B)+'/'], check=True); (B/'ezquake/configs').mkdir(parents=True, exist_ok=True); cf = B/'ezquake/configs/config.cfg'
API = 'http://127.0.0.1:8001'; (B/'qw/autoexec.cfg').write_text(f'qwl_api "{API}"\nset qwl_orb_intro hidden\n');      # (a config read puts back what the command line said)
A = ('-nohome', '-width', '1280', '-height', '720', '+togglemenu')
def shot(c, n):
    f = Q/f'run/tmp/gamma-{n}.png'; subprocess.run(['import', '-window', 'root', '-crop', '1280x720+3+39', '+repage', str(f)], env=c.env); return f
mean = lambda f, g: float(subprocess.run(['convert', str(f), '-crop', g, '-colorspace', 'gray', '-format', '%[fx:mean*255]', 'info:'], capture_output=True, text=True).stdout)
saved = lambda f=None: {k: re.search(rf'^ *{k} +"([^"]*)"', (f or cf).read_text(errors='replace'), re.M)[1] for k in ('gl_gamma', 'gl_contrast')}
def cv(c):          # by a file, not echo: a player's own config can keep echo out of the log
    f = B/'ezquake/configs/gmread.cfg'; f.unlink(missing_ok=True); c.cmd('cfg_save gmread'); end = time.time()+4
    while time.time() < end and not (f.exists() and 'gl_contrast' in f.read_text(errors='replace')): time.sleep(.1)
    time.sleep(.2); return list(saved(f).values()) if f.exists() else None
pics = {}
for n in ('without', 'with'):
    cf.unlink(missing_ok=True)
    if n == 'with': shutil.copy(CFG, cf); own = list(saved().values())
    c = Client('gamma', API, size=(1280, 720), base=B, args=A); time.sleep(9); c.cmd('qwl_go play'); time.sleep(5); pics[n] = shot(c, n)
    if n == 'without': c.close(); continue
    a, b = (mean(pics[k], '1280x600+0+80') for k in ('without', 'with')); ok('the colours as without a config', abs(a - b) < 2, f'{a:.1f} {b:.1f}'); ok('neutral in the menu', cv(c) == ['1.0001', '1.0001'], cv(c))
    c.cmd('gl_gamma .7'); time.sleep(.5); ok('changed in the console: taken as the player\'s', c.g('gm_g').strip("'") == '.7' and cv(c)[0] == '1.0001', c.g('gm_g')); c.cmd(f'gl_gamma {own[0]}'); time.sleep(.5)
    c.cmd('cfg_save'); time.sleep(1); ok('saved from the console with the menu up: our neutral one', saved()['gl_gamma'] == '1.0001', saved()); shutil.copy(cf, Q/'run/tmp/neutral.cfg')
    c.cmd('map dm4'); time.sleep(6); (c.g('menu_open') != '0') and c.cmd('togglemenu'); time.sleep(1.5); ok('menu down: the player\'s', c.g('menu_open').strip("'") == '0' and cv(c) == own, cv(c), own); shot(c, 'game')
    c.cmd('togglemenu'); time.sleep(1); ok('up again: neutral', cv(c) == ['1.0001', '1.0001'], cv(c)); c.cmd('menu_restart'); time.sleep(5); ok('menu reloaded: the player\'s kept', c.g('gm_g').strip("'") == own[0], c.g('gm_g')); print('errors in the menu', c.errors()); c.close()
shutil.copy(Q/'run/tmp/neutral.cfg', cf); c = Client('gamma', API, size=(1280, 720), base=B, args=A); time.sleep(8); ok('started with our neutral one saved: the player\'s is found', [c.g('gm_g').strip("'"), c.g('gm_c').strip("'")] == own, c.g('gm_g'), c.g('gm_c'))
c.cmd('disconnect', 'qwl_go settings'); time.sleep(2); shot(c, 'settings'); print('errors in the menu', c.errors()); c.close()
