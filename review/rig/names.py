"""names.py: the real site's names and tags, our server's folding against the right one (quake_text.normalize)"""
import json, glob, sys, pathlib, collections
B = pathlib.Path.home()/'qwl-menuqc/brain/backend/api'; sys.path.insert(0, str(B))
from app.services.quake_text import normalize
src = (B/'app/routers/menu_client.py').read_text(); from app.services import quake_text; g = {'quake_text': quake_text}
exec('import re, time, unicodedata\nfrom datetime import datetime, timezone\nfrom typing import Any\n' + src[src.index('_FOLD = '):src.index('def _said_in_glyphs')], g)
KEY = {'players\' names': lambda x: g['_dated']({'name': x, 'frags': 1}, 0, 0)['name'], 'clan tag': lambda x: g['_dated']({'team': x}, 0, 0)['team'], 'the clips\' players': lambda x: g['_dated']({'perspective': x}, 0, 0)['perspective']}
seen = {'players\' names': {}, 'clan tag': {}, 'the clips\' players': {}}
def walk(o, up=''):
    if isinstance(o, list):
        for v in o: walk(v, up)
    if not isinstance(o, dict): return
    if 'frags' in o and isinstance(o.get('name'), str): seen['players\' names'][o['name']] = 1
    if isinstance(o.get('team'), str) and ('topcolor' in o or 'slug' in o): seen['clan tag'][o['team']] = 1
    if isinstance(o.get('perspective'), str): seen['the clips\' players'][o['perspective']] = 1
    for k, v in o.items(): walk(v, k)
for f in glob.glob('prod/*.json'): walk(json.load(open(f)))
for k, s in seen.items():
    plain = KEY[k]; bad = [x for x in s if plain(x) != normalize(x)]
    print(f'{k}: {len(bad)} of {len(s)} errors;', ', '.join(f'{normalize(x)!r} shows {plain(x)!r}' for x in bad[:14]))
