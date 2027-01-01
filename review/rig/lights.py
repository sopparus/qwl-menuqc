"""lights.py <port>: what's under the pointer lights up, goes out when it's left; nothing kept lit"""
import sys; from match import *
put(None); c = Client(f'li{PORT}', API, size=(960, 540)); c.wait(6); c.cmd('qwl_go home'); c.wait(1.2); out = []
for x in (72, 132, 175): c.move(x, 64); c.wait(.8); n = c.g('hit_now', 'lit_n'); out.append((x, n))
print(out); c.move(480, 520); c.wait(1.2); print('gone:', c.g('hit_now', 'lit_n'))
for k in range(60): c.move(60 + k * 14 % 800, 64 + (k % 7) * 60)
c.wait(1.2); c.move(480, 520); c.wait(1.2); print('after a sweep:', c.g('hit_now', 'lit_n'), c.errors()); c.close()
