"""pingsrv.py: three game servers of our own on this machine, for the menu to measure its ping to (several scripts at once: each its own)"""
import socket, threading
def start(port, names=('se', 'copenhagen', 'hamina'), delay=(.020, .035, None)):      # what the brain would say of them; None: never answers
    net = f'127.{port % 250 + 1}.{port // 250}.'; on = [True]
    def serve(ip, p, d):
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEPORT, 1); s.bind((ip, p))
        while True:
            m, a = s.recvfrom(2048)
            if on[0] and m[:1] and m.strip(b'\xff')[:1] == b'k': threading.Timer(d, s.sendto, (b'l', a)).start()
            elif on[0] and m[4:10] == b'status': threading.Timer(d, s.sendto, (b'\xff\xff\xff\xffn\\maxclients\\8\\map\\dm4\\hostname\\test ' + ip.encode() + b'\n', a)).start()
    for i, d in enumerate(delay):
        if d is not None: [threading.Thread(target=serve, args=(f'{net}{i + 2}', p, d), daemon=True).start() for p in (28501, 30000)]
    return on, {'targets': [{'region': r, 'host': r + '.test', 'port': 30000, 'city': r, 'ip': f'{net}{i + 2}'} for i, r in enumerate(names)], 'proxies': []}
