"""miss.py <port>: what a frame costs when the site has things the menu's package hasn't (a new cover, frame and picture)."""
import sys; import match as M; from match import *
def patch(d): urllib.request.urlopen(urllib.request.Request(API + '/_patch', data=json.dumps(d).encode()), timeout=5).read()
for what, d in (('as usual', {}), ('new ids', {'.': {'cover_id': 's9-99', 'frame_id': 'frame-newest', 'avatar_id': 'avatar-999', 'map': 'newmap', 'emblem': 'new'}})):
    patch(d); c = Client(f'miss{PORT}', API); c.wait(4)
    for pg in ('home', 'play', 'ladder', 'recent', 'profile Sim_Alpha 0', 'match 282 0', 'clips'):
        c.cmd(f'qwl_go {pg}'); c.wait(1.6); c.perf(); c.wait(1.4); f = c.perf(); print(f'{what:12} {pg:22} {f[4]:6.2f} ms/frame ({f[3]:.0f} frames, max {f[5]:.0f})', c.errors() or '', flush=True)
    print('  missing:', sorted(set(re.findall(r'RIG missing (\S+)', c.text())))[:20]); c.close()
