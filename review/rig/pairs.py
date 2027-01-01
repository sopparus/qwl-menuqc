"""pairs.py <list>: the lists' pages in both clients, same data, 1600x900: run/pairs/<name>.png (theirs over ours). A list: name | the original's clicks (x,y each, '>' a wait of a second) | ours, qwl_go's words (or steps ;-split)"""
import sys, os, subprocess, time, re; from PIL import Image
W, H = map(int, os.environ.get('SIZE', '1600x900').split('x')); K = H / 900      # (the original's one-unit lines vanish under 923 high)
Q = os.path.expanduser('~/qwl-menuqc/'); S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); NAV = dict(ladder='110,39', shop='200,39', clans='283,39', tourn='402,39', active='553,39', play='800,40', recent='1049,39', schedule='1172,39', clips='1262,39', bell='1343,41', friends='1400,41', news='1456,41', me='1511,41', gear='1570,41', back='33,39')
LISTS = {
 'a': [('ladder', 'ladder', 'ladder'), ('shop', 'back > shop', 'shop'), ('clans', 'clans', 'clans'), ('tourn', 'tourn', 'tournaments'), ('active', 'active', 'active'), ('play', 'play 1196,770', 'play')],
 'b': [('recent', 'recent', 'recent'), ('schedule', 'schedule', 'schedule'), ('clips', 'clips', 'clips'), ('profile', 'me', 'profile'), ('settings', 'back > gear', 'settings'), ('home', 'back', 'home')],
}
def at_px(c): return c if c[0] == '=' else ','.join(str(round(int(v) * K)) for v in c.split(','))
def main(k):
    L = LISTS[k]; t = 15.0; at = []; ours = ['wait 3']
    for name, cl, go in L:   # once round first: it reads its pictures as it goes
        for c in cl.replace('>', ' ').split(): at.append(f'{t:g}:{at_px(NAV.get(c, c))}'); t += 1.7
    for name, cl, go in L:
        for c in cl.split():
            if c == '>': t += 1
            else: at.append(f'{t:g}:{at_px(NAV.get(c, c))}'); t += 1.2
        t += 2.6; at.append(f'{t:g}'); at_name[name] = f'{t:g}'; t += .6
        g = go.split(';'); ours += [g[0] if ' ' in g[0] and g[0].split()[0] in ('cmd', 'key', 'wait') else 'go ' + g[0]] + g[1:] + ['wait 2.4', f'shot pr-{name}']
    e = dict(os.environ, SIZE=f'{W}x{H}', API='http://127.0.0.1:8001')
    a = subprocess.Popen(['timeout', str(int(t + 25)), 'tools/shot.sh', 'fork', 'pr' + k, '', *at], cwd=Q, env=e, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    b = subprocess.Popen(['./r.sh', str(8640 + ord(k) % 16), 'steps.py', *ours], cwd=Q + 'review/rig', env=dict(e, T=str(int(t + 25))), stdout=open(Q + f'run/pairs/{k}.txt', 'w'), stderr=subprocess.STDOUT); a.wait(); b.wait()
    for name, *_ in L:
        try:
            o = Image.open(f'{Q}run/shots/fork-pr{k}-{at_name[name]}.png').convert('RGB'); v = Image.open(S + f'st-pr-{name}.png').convert('RGB').crop((3, 39, 3 + W, 39 + H))
            o.save(f'{Q}run/pairs/{name}-o.png'); v.save(f'{Q}run/pairs/{name}-v.png'); z = Image.new('RGB', (W, 2 * H + 6), (60, 0, 60)); z.paste(o, (0, 0)); z.paste(v, (0, H + 6)); z.save(f'{Q}run/pairs/{name}.png'); print(name, 'done', flush=True)
        except Exception as x: print(name, 'FAIL', x, flush=True)
at_name = {}
if __name__ == '__main__': [main(k) for k in sys.argv[1:]]
