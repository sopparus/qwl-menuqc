import sys; from match import *
put(None); c = Client(f'bi{PORT}', API); c.wait(3); print(c.ask(r'RIG bi of (\d+)', '@bi')[0]); print(re.findall(r'RIG nobi (.*)', c.text())); c.close()
