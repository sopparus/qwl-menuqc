"""pk3only.py: the packed menu (run/dist/qwl.pk3) alone in a Quake folder (ENG=ezquake-master: the official one, which takes no commands from here, so HOME only): ten pages, their pictures, what couldn't be loaded, script errors."""
import os, re, shutil, subprocess; from rig import *
B = Q/'run/base-pk3'; P = B/'qw/qwl.pk3'; shutil.copy2(Q/'run/dist/qwl.pk3', P); (B/'qw/data').mkdir(exist_ok=True)
print('in the folder:', sorted(str(p.relative_to(B)) for p in B.rglob('*') if p.is_file()))
c = Client('pk3', 'http://127.0.0.1:8001', size=(1600, 900), base=B, eng=os.environ.get('ENG', 'ezquake-dbgm')); c.wait(7); c.cmd('togglemenu'); c.wait(3)
out = []; S = os.path.expanduser('~/qwl-menuqc/run/tmp/pk-')
for p in ('home', 'play', 'shop', 'ladder', 'profile', 'settings', 'clips', 'tournaments', 'clans', 'setup'):
    c.cmd(f'qwl_go {p}'); c.wait(2.2); c.shot(f'{S}{p}.png'); out.append(f'{S}{p}.png')
con = c.con(); i = con.find('QWLeague menu loaded'); print('the menu loaded:', i >= 0); print('errors in the menu:', c.errors()); print('alive:', c.p.poll() is None)
print('could not be loaded:', sorted({l for l in con[max(i, 0):].splitlines() if re.search(r"couldn.t|not found|missing|unable|no such", l, re.I)})[:20]); c.close()
subprocess.run(['montage', *out, '-tile', '4x3', '-geometry', '640x360+3+3', S + 'all.png'])
