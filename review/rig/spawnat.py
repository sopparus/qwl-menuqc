"""spawnat.py <demo.mvd.gz>: at which demo time a client (ENG) becomes active, and where demo_jump 300 lands; by config only, so any build will do"""
import sys, gzip, subprocess, os, time, pathlib, re, random
Q = pathlib.Path.home()/'qwl-menuqc'; e = os.environ['ENG']; B = Q/'run/base-ui'/f'sa-{e}'; src = Q/'run/base-menu'
(B/'qw').mkdir(parents=True, exist_ok=True)
for p in ('id1', 'ezquake'):
    if (src/p).exists() and not (B/p).exists(): (B/p).symlink_to((src/p).resolve())
(B/'qw/jt.mvd').write_bytes(gzip.open(sys.argv[1]).read()); (B/'qw/qconsole.log').unlink(missing_ok=True)
w = 'wait;' * 40
(B/'qw/jt.cfg').write_text(f'alias f_spawn "echo ACTIVE $demotime;{w}echo A2 $demotime;demo_jump 300;{w}echo JUMP $demotime"\ncl_maxfps 60\ncl_maxfps_menu 60\nplaydemo jt.mvd\n')
k = random.randint(300, 390); x = subprocess.Popen(['Xvfb', f':{k}', '-screen', '0', '1000x600x24'], stderr=subprocess.DEVNULL); time.sleep(.6)
env = dict(os.environ, DISPLAY=f':{k}', HOME=str(Q/'run/homes/sa'), SDL_AUDIODRIVER='dummy', SDL_VIDEODRIVER='x11', SDL_VIDEO_DRIVER='x11', LIBGL_ALWAYS_SOFTWARE='1', LP_NUM_THREADS='2', https_proxy='http://127.0.0.1:9'); env.pop('WAYLAND_DISPLAY', None); (Q/'run/homes/sa').mkdir(exist_ok=True)
p = subprocess.Popen([str(Q/e/'build/ezquake-linux-x86_64'), '-basedir', str(B), '-condebug', '-window', '-width', '960', '-height', '540', '+vid_vsync', '0', '+exec', 'jt.cfg'], env=env, stdin=subprocess.DEVNULL, stdout=open(Q/'run/shots/sa.log', 'wb'), stderr=subprocess.STDOUT)
L = B/'qw/qconsole.log'; t = time.time()
while time.time() - t < 45 and p.poll() is None:
    time.sleep(.5); s = L.read_text('latin1') if L.exists() else ''
    if 'JUMP ' in s: time.sleep(.5); break
s = L.read_text('latin1') if L.exists() else ''
print(e, re.findall(r'(?:ACTIVE|A2|JUMP) \S+', s), 'over' if p.poll() is not None else ''); 
if 'ACTIVE' not in s: print(s[-600:])
p.kill(); x.kill()
