"""con.py <port>: what the console's size is on a page and in a replay, and what the module sees"""
import os
import sys; import match as M; from match import *
S = os.path.expanduser('~/qwl-menuqc/run/tmp/'); put(None); ctl(demo=1); c = Client(f'co{PORT}', API); c.wait(5); c.cmd('qwl_go match 282 0'); c.wait(3)
def show(w):
    n = len(c.con()); c.cmd('vid_conwidth', 'vid_conheight', 'vid_conaspect', 'r_conwidth', 'r_conheight', 'vid_width', 'vid_height', 'vid_win_width', 'vid_win_height', 'cl_mouse_scale', 'scr_menualpha', 'scr_centerMenu', 'scr_scaleMenu', 'menu_scale'); c.wait(.5); print(w, c.g('ui_v', 'ui_px', 'CW'), re.findall(r'"?(\w+)"? is[ :]*"?([^"\n]*)', c.con()[n:]), flush=True)
show('page'); c.click(259, 440); c.wait(7); show('replay'); c.cmd('disconnect'); c.wait(2); show('after'); c.close()
