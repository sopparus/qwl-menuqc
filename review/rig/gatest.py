import sys; from match import *
c = Client(f'ga{PORT}', API); c.wait(6); c.cmd('qwl_go match 7055 0'); c.wait(3); n0 = len(c.text()); c.cmd('@g doc_st#0', '@g doc_st#1', '@g doc_key#0', '@g doc_err#0'); c.wait(.6); print(repr(c.text()[n0:][:600])); print(c.ga(['doc_st#0', 'doc_key#0', 'doc_err#0'])); print(log()[:20]); c.close()
