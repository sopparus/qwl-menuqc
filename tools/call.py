#!/usr/bin/env python3
"""call.py METHOD path [json-body]: one call through the relay as the signed-in test player."""
import json, sys, urllib.request, os
tok = open(os.path.expanduser('~/qwl-menuqc/run/base-menu/qw/data/qwleague_menu.txt')).read().strip()
b = json.loads(sys.argv[3]) if len(sys.argv) > 3 else None
r = urllib.request.Request('http://127.0.0.1:8001/api/menu/call', json.dumps({'v': 1, 'token': tok, 'method': sys.argv[1], 'path': sys.argv[2], 'body': b, 'local': '2026-12-23_00-30'}).encode(), {'content-type': 'application/json'})
print(json.dumps(json.load(urllib.request.urlopen(r)))[:3500])
