"""proxy.py <port> [upstream]: stands between the menu and the local brain and spoils its answers. For the review only.
GET /_ctl?mode=pass|null|drop|type|big|str|neg|count|empty|garbage|err|wrong&rate=0.25&seed=1&only=<regex on the menu's path>
POST /_session (a JSON object, or null): the match the menu is told it's in, instead of the brain's. /_log: what was asked, as lines."""
import json, os, random, re, sys, threading, time, urllib.request, urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
PORT = int(sys.argv[1]); UP = sys.argv[2] if len(sys.argv) > 2 else 'http://127.0.0.1:8001'
C = {'mode': 'pass', 'rate': .25, 'seed': 1, 'only': '', 'delay': 0.0}; SES = {'on': False, 'v': 0, 's': None, 'queue': None}; LOG = []; L = threading.Lock()
HOSTILE = ['', ' ', '|', 'a|b|c', '";quit;"', '"', '\\', '\\"', '%s%s%n', '../../../id1/pak0.pak', 'x' * 900, 'å' * 40, '日本語🦈', '\n\n', '^1red^7', '&cf00x&r', '-1', '1e30', 'NaN', '$name', '\x01\x02\x7f', '//', '/*']
KEEP = {'ok', 'code', 'tag', 'keepers', 'same', 'over', 'me', 'crowd'}      # (the envelope and the state's own: else there's nothing to see)
KEEP2 = set()
def spoil(x, r, m, rate, key=''):
    if key in KEEP or key in KEEP2: return x
    if isinstance(x, dict):
        out = {}
        for k, v in x.items():
            if m == 'drop' and k not in KEEP and k not in KEEP2 and r.random() < rate: continue
            out[k] = spoil(v, r, m, rate, k)
        if m == 'type' and r.random() < rate * .3: return r.choice([[], 'str', 7, None, [out]])
        return out
    if isinstance(x, list):
        out = [spoil(v, r, m, rate) for v in x]
        if m == 'big' and out and r.random() < max(rate, .5): out = (out * (200 // len(out) + 1))[:r.choice([17, 33, 65, 100, 200])]
        if m == 'type' and r.random() < rate * .3: return r.choice([{}, 'str', 7, None])
        if m == 'empty1': return out[:1]
        if m == 'nolists' : return []
        return out
    if r.random() >= rate: return x
    if m == 'null': return None
    if m == 'count': return r.choice([1e9, 65536, 1e30, -1, -1e9]) if isinstance(x, (int, float)) and not isinstance(x, bool) and not re.search(r'(^|_)id$|_at$|_in$|_until$|epoch|^at$', key) else x      # (how many of something, never which or when)
    if m == 'type': return r.choice(['str', 12345, -1, True, None, [], {}, 1.5]) if not isinstance(x, str) else r.choice([0, -7, 99999, None, [], {}, False])
    if m == 'str' and isinstance(x, str): return r.choice(HOSTILE)
    if m in ('neg', 'big') and isinstance(x, (int, float)) and not isinstance(x, bool): return r.choice([-1, -99999, 0, 1e9, 255, 256, 4096, 65536, 1e30, -1e30, .5]) if m == 'neg' else r.choice([x * 1000, 99999, 1e7])
    return x
# _ctl?prod=1: the public pages' answers as the real site has them (read only, no cookie, no token: just the path), kept in rig/prod; what it hasn't got comes from the local API
PUBLIC = re.compile(r'/api/(active-games|clans|seasons?|matches|clips|changelog|upcoming|user/|leaderboard|tournaments|players/search|shop/packs|regions|queue/stats|system-message|sessions?/\d|custom/map-options)(?!.*/mine)')
PL = threading.Lock(); PT = [0.0]
def _conv():      # the relay's own conversion (dates beside epochs, text in ASCII), out of brain's menu_client.py
    import pathlib, unicodedata; from datetime import datetime, timezone; from typing import Any
    s = (pathlib.Path(__file__).parents[2]/'brain/backend/api/app/routers/menu_client.py').read_text(); ns = dict(re=re, time=time, unicodedata=unicodedata, datetime=datetime, timezone=timezone, Any=Any)
    q = {}; exec((pathlib.Path(__file__).parents[2]/'brain/backend/api/app/services/quake_text.py').read_text(), q); ns['quake_text'] = type('Q', (), {'normalize': staticmethod(q['normalize'])})
    exec(s[s.index('_FOLD = '):s.index('def _said_in_glyphs')], ns); return ns['_dated']
DATED = _conv()
def prod(path, local):
    import hashlib, pathlib
    f = pathlib.Path(__file__).parent/'prod'/(re.sub(r'[^A-Za-z0-9]+', '_', path)[:60] + '-' + hashlib.sha1(path.encode()).hexdigest()[:8] + '.json')
    with PL:
        if not f.exists():
            time.sleep(max(0, PT[0] + .15 - time.time())); PT[0] = time.time()
            try:
                with urllib.request.urlopen(urllib.request.Request('https://qwleague.com' + path, headers={'User-Agent': 'curl'}), timeout=15) as r: f.write_bytes(r.read())
            except urllib.error.HTTPError as e: f.write_text(json.dumps({'__http': e.code}))
            except Exception as e: return 502, repr(e).encode()
    try: d = json.loads(f.read_bytes())
    except ValueError: d = {'__http': 0}
    if isinstance(d, dict) and '__http' in d: LOG.append(f'prod {d["__http"]} {path}'); return local()
    return 200, json.dumps({'ok': True, 'code': 200, 'error': None, 'data': DATED(d, 3600, time.time())}).encode()
class H(BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def out(self, b, code=200, t='application/json'):
        self.send_response(code); self.send_header('Content-Type', t); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)
    def do_GET(self): self.go(None)
    def do_POST(self): self.go(self.rfile.read(int(self.headers.get('Content-Length') or 0)))
    def go(self, body):
        p = self.path; t0 = time.time()
        if p.startswith('/_ctl'):
            q = dict(urllib.parse.parse_qsl(urllib.parse.urlparse(p).query)); KEEP2.clear(); KEEP2.update(filter(None, q.pop('keep', '').split(','))); C.update({k: float(v) if k in ('rate', 'delay', 'demodelay') else int(v) if k == 'seed' else v for k, v in q.items()}); return self.out(json.dumps(C).encode())
        if p.startswith('/_session'):
            d = json.loads(body or b'null')
            with L: SES['on'] = 'off' not in p; SES['s'] = d; SES['v'] += 1
            return self.out(b'{}')
        if p.startswith('/_patch'):      # {regex on the menu's path: {key: value}}: every such key in the answer
            C['patch'] = json.loads(body or b'{}'); return self.out(b'{}')
        if p.startswith('/_give'):      # {'METHOD /path as the menu says it' or its start with a *: the data it's answered (None: 500)}; what was sent there: /_sent
            C['give'] = json.loads(body or b'{}'); return self.out(b'{}')
        if p.startswith('/_sent'):
            with L: b = json.dumps(C.pop('sent', [])).encode()
            return self.out(b)
        if p.startswith('/_log'):
            with L: b = '\n'.join(LOG).encode(); LOG.clear()
            return self.out(b, t='text/plain')
        if p.startswith('/_demo/'):
            time.sleep(C.get('demodelay', 0)); f = __file__.rsplit('/', 1)[0] + '/demos/' + p.split('/')[-1]; b = open(f, 'rb').read()
            with L: LOG.append(f"{t0:.2f} demo {p}")
            try: return self.out(b, t='application/gzip')
            except OSError: return
        name = p; req = {}
        if body:
            try: req = json.loads(body)
            except Exception: req = {}
            if p == '/api/menu/call': name = f"{req.get('method')} {req.get('path')}"
        code, data = 200, b''
        if p == '/api/menu/state' and SES['on']:
            seen, end = req.get('seen', ''), t0 + float(req.get('wait') or 0)
            tag = lambda: f"rig{SES['v']}"
            time.sleep(req.get('nap') or 0)
            while seen == tag() and time.time() < end: time.sleep(.05)
            b2 = dict(req, wait=.05 if req.get('wait') else 0, nap=0, seen='', crowd='')      # (with a wait: what's been pushed at it comes along)
            code, data = self.up(p, json.dumps(b2).encode())
            try:
                d = json.loads(data)
                if d.get('ok'):
                    with L: s = json.loads(json.dumps(SES['s'])); d['data']['tag'] = tag()
                    q = s.pop('_queue', None) if s else None
                    now = time.time()
                    if s:
                        for k in ('ready_deadline', 'vote_deadline', 'connect_deadline'):
                            if k + '_at' in s: s[k + '_in'] = round(s.pop(k + '_at') - now, 2)
                    if s: d['data'].pop('gone', None)      # (the brain under this doesn't know the made-up one)
                    d['data']['session'] = s; d['data']['queue'] = {**d['data']['queue'], **(q or {}), 'session_id': s['id'] if s else None}
                    if seen == tag(): d['data']['same'] = True; [d['data'].pop(k, None) for k in ('session', 'queue', 'gone')]      # (as the brain has it: what the menu has isn't told again)
                data = json.dumps(d).encode()
            except Exception as e: data = json.dumps({'ok': False, 'code': 500, 'error': repr(e)}).encode()
        elif SES['on'] and p.startswith('/api/events'): return self.out(b'{}', 503)      # (the original's: it asks instead)
        elif SES['on'] and p == '/api/queue/heartbeat' and SES['s']:      # ...and told of the same match as ours
            with L: s = json.loads(json.dumps(SES['s']))
            q = s.get('_queue') or {}; code, data = self.up(p, body); d = json.loads(data); d.update({'status': 'matched', 'session_id': s['id'], 'now': time.time()}, **q); data = json.dumps(d).encode()
        elif SES['on'] and SES['s'] and re.match(r'/api/session/%d$' % SES['s'].get('id', 0), p) and body is None:
            with L: s = json.loads(json.dumps(SES['s']))
            for k in ('ready_deadline', 'vote_deadline', 'connect_deadline'):
                if k + '_at' in s: s[k] = s.pop(k + '_at')
            s.pop('_queue', None); s['now'] = time.time(); data = json.dumps(s).encode()
        elif any(name == k or (k.endswith('*') and name.startswith(k[:-1])) for k in C.get('give') or {}):
            g = next(v for k, v in C['give'].items() if name == k or (k.endswith('*') and name.startswith(k[:-1])))
            with L: C.setdefault('sent', []).append([round(t0, 2), name, req.get('body')])
            data = json.dumps({'ok': g is not None, 'code': 200 if g is not None else 500, 'error': None if g is not None else 'It broke.', 'data': DATED(g, 3600, time.time())} if p == '/api/menu/call' else g).encode()      # (asked straight, by the original: not wrapped)
        elif C.get('prod') and name.startswith('GET ') and PUBLIC.match(name[4:]): code, data = prod(name[4:], lambda: self.up(p, body))
        elif C.get('prod') and re.match(r'/api/sessions/\d+/highlights$', p): code, data = prod(p, lambda: self.up(p, body)); data = json.dumps((json.loads(data) or {}).get('data')).encode()      # (asked straight: not wrapped)
        elif C.get('prod') and re.match(r'/api/matches/\d+/demo$', p):      # the demo itself: only one already in rig/demos
            f = __file__.rsplit('/', 1)[0] + '/demos/' + p.split('/')[3] + '.mvd.gz'; code, data = (200, open(f, 'rb').read()) if os.path.exists(f) else (404, b'{}')
        else: code, data = self.up(p, body)
        if C.get('demo') and re.match(r'GET /api/matches/\d+$', name):
            d = json.loads(data); n = int(name.split('/')[-1])
            if d.get('data'): d['data']['hub_demo_download_url'] = f'http://127.0.0.1:{PORT}/_demo/{"ab"[n % 2]}.mvd.gz'
            for q in ((d.get('data') or {}).get('series') or {}).get('maps') or []: q['hub_demo_download_url'] = 'x'
            data = json.dumps(d).encode()
        for rx, kv in (C.get('patch') or {}).items():
            if re.search(rx, name):
                def put(x):
                    if isinstance(x, dict): return {k: kv[k] if k in kv else put(v) for k, v in x.items()}
                    return [put(v) for v in x] if isinstance(x, list) else x
                try: d = json.loads(data); d['data'] = put(d['data']); data = json.dumps(d).encode()
                except ValueError: pass
        m = C['mode']
        if C['delay']: time.sleep(C['delay'])
        if m == 'cut' and re.search(C['only'] or '.', name):      # no answer at all: the line goes dead
            with L: LOG.append(f"{t0:.2f} {time.time() - t0:.2f}s CUT {name[:200]}")
            self.close_connection = True; self.connection.shutdown(2); return
        if m != 'pass' and re.search(C['only'] or '.', name) and p.startswith('/api/menu/'):
            r = random.Random(f"{C['seed']}|{name}|{C.get('n', 0)}")
            if m == 'garbage': data = r.choice([b'', b'<html>502</html>', b'{', b'[]', b'null', b'"x"', b'123', data[:len(data) // 2]])
            elif m == 'err': data = json.dumps({'ok': False, 'code': r.choice([400, 403, 404, 409, 429, 500, 503]), 'error': r.choice(HOSTILE + ['No.', 'Rate limited. Try again in a moment.']), 'data': None}).encode()
            else:
                try:
                    d = json.loads(data)
                    if m == 'empty': d['data'] = r.choice([None, {}, [], 0, ''])
                    elif m == 'wrong': d['data'] = r.choice([{'items': [{}, {}, {}]}, [1, 2, 3], [[[]]], {'items': {'a': 1}}, {'data': None}])
                    elif d.get('ok') and d.get('data') is not None: d['data'] = spoil(d['data'], r, m, C['rate'])
                    data = json.dumps(d).encode()
                except ValueError: pass
        with L: LOG.append(f"{t0:.2f} {time.time() - t0:.2f}s {code} {len(data)} {name[:200]}")
        try: self.out(data, code)
        except (BrokenPipeError, ConnectionResetError): pass
    def up(self, p, body):
        h = {k: v for k, v in self.headers.items() if k.lower() in ('content-type', 'cookie', 'x-csrf-token', 'user-agent', 'accept')}
        try:
            with urllib.request.urlopen(urllib.request.Request(UP + p, data=body, headers=h), timeout=40) as r: return r.status, r.read()
        except urllib.error.HTTPError as e: return e.code, e.read()
        except Exception as e: return 502, repr(e).encode()
class S(ThreadingHTTPServer):
    daemon_threads = True; request_queue_size = 64
    def handle_error(self, *a): pass      # (a menu started afresh drops its calls)
S(('127.0.0.1', PORT), H).serve_forever()
