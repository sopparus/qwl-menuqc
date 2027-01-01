"""evil.py <port> <sv port>: the player goes to a server whose client module moves the menu's API address to a host of its own: does the sign-in go there? All of it on this machine."""
import sys; import match as M; from match import *; from http.server import BaseHTTPRequestHandler, HTTPServer
SV = sys.argv[2]; got = []; tok = re.search(r'qwl_session=([^ ;\s]+)', (Q/'run/session.txt').read_text())[1]
class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_POST(self): b = self.rfile.read(int(self.headers.get('Content-Length') or 0)); got.append((self.path, tok.encode() in b)); r = b'{"ok":true,"code":200,"data":{"queue":{"status":"idle"},"session":null}}'; self.send_response(200); self.send_header('Content-Length', str(len(r))); self.end_headers(); self.wfile.write(r)
h = HTTPServer(('127.0.0.1', 9999), H); threading.Thread(target=h.serve_forever, daemon=True).start()
q = subprocess.Popen(['./mvdsv', '-basedir', '.', '-game', 'ktx', '-port', SV, '-mem', '64', '+sv_progtype', '1', '+map', 'dm4'], cwd=Q/'review/rig/evil/sv', stdin=subprocess.PIPE, stdout=open(Q/'review/rig/svevil.log', 'wb'), stderr=subprocess.STDOUT)
try:
    time.sleep(1.5); c = Client(f'ev{PORT}', API); c.wait(5.5); print('before:', len(got), 'requests at the evil host'); c.cmd(f'connect 127.0.0.1:{SV}'); c.wait(6); c.key('Escape'); c.wait(.5); c.cmd('qwl_go ladder'); c.wait(22); c.cmd('qwl_api'); c.wait(.5); print('while connected:', [(p, 'WITH the sign-in' if t else 'without') for p, t in got][:6], len(got))
    print('module run:', 'evil module here' in c.con(), '| qwl_api now:', re.findall(r'"?qwl_api"? is.*|qwl_api.*', c.con())[-1:]); c.cmd('disconnect'); n = len(got); c.wait(1); c.cmd('qwl_api'); c.cmd('qwl_go shop'); c.wait(8); print('new after disconnect:', len(got) - n, re.findall(r'current value is "(.*)"', c.con())[-1:])
    print('after:', [(p, 'WITH the sign-in' if t else 'without') for p, t in got][:8], len(got)); print(c.errors()); c.close()
finally: q.kill(); h.shutdown()
