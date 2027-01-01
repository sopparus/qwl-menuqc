"""dumpmenu.py: the menu built once more, out in run/dump, with a frame's drawing told on asking (set qwl_dump <name> -> qw/data/dump-<name>.txt): not for playing, for dumps.py"""
import os, shutil, subprocess, re
Q = os.path.expanduser('~/qwl-menuqc/'); D = Q + 'run/dump/'
def main():
    shutil.rmtree(D + 'src', ignore_errors=True); shutil.copytree(Q + 'menu/src', D + 'src'); f = D + 'src/ui.qc'; t = open(f, encoding='latin1').read()
    def put(a, b, n=1):
        nonlocal t; assert t.count(a) == n, (t.count(a), a); t = t.replace(a, b)
    put('string(string n) Art = {', '''string(string fmt, ...) sprintf = #627;
float dump_f, dump_mute, tf; vector clip_p, clip_z; float clip_on; string dump_was;
float dump_seen, dump_force;
float(string n, float t) DumpT = {      // a scene's own clock: asked for at a moment of it (qwl_dump_w, qwl_dump_at), that frame's drawn with it at just that
	if (cvar_string("qwl_dump_w") != n) return t; dump_seen = t; return (dump_f && dump_force) ? stof(cvar_string("qwl_dump_at")) : t;
};
void(string k, string n, vector p, vector z, float e, vector c, float a) Dump = {      // (p, z in the engine's pixels)
	local float s; local string o; local vector q, w; if (!dump_f || dump_mute) return; s = ui_px / ui_v;
	o = strcat(k, sprintf("\\t%.2f\\t%.2f\\t%.2f\\t%.2f\\t%.3f\\t", p_x * s, p_y * s, z_x * s, z_y * s, e), sprintf("%.0f %.0f %.0f\\t%.3f\\t%.0f\\t", c_x * 255, c_y * 255, c_z * 255, a, ui_add));
	q = SP(clip_p) * s; w = SP(clip_p + clip_z) * s; o = strcat(o, sprintf("%.0f %.0f %.0f %.0f %.0f\\t", clip_on, q_x, q_y, w_x, w_y), n, "\\n"); fputs(dump_f - 1, o);
};
void() DumpFrame = {
	local string s; if (dump_f) { fputs(dump_f - 1, "END\\n"); fclose(dump_f - 1); dump_f = 0; dump_force = 0; dump_seen = -1; }
	s = cvar_string("qwl_dump"); if (s == "" || s == "0") return; if (cvar_string("qwl_dump_w") != "") { if (dump_seen < stof(cvar_string("qwl_dump_at")) - 0.004) return; dump_force = 1; } dump_f = fopen(strcat("dump-", s, ".txt"), 2) + 1; localcmd("set qwl_dump 0; set qwl_dump_w \\"\\"\\n");
	if (dump_f) fputs(dump_f - 1, sprintf("S\\t%f\\t%f\\t%f\\n", ui_px, CW, CH));
};
string(string n) Art = {''')
    put('''	n = PicArt(n, z_x); if (ui_add) a = sqrt(a);
''', '''	Dump("P", n, SP(p), SZ(z), -1, rgb, a);
	n = PicArt(n, z_x); if (ui_add) a = sqrt(a);
''')
    put('''	if (ui_add) a = sqrt(a);
	drawsubpic(SP(p), SZ(z), PicArt(n, z_x / sz_x), sp, sz, rgb, a, ui_add);''', '''	Dump("P", n, SP(p), SZ(z), sp_x + sp_y * 7, rgb, a); if (ui_add) a = sqrt(a);
	drawsubpic(SP(p), SZ(z), PicArt(n, z_x / sz_x), sp, sz, rgb, a, ui_add);''')
    put('	k = ui_px / ui_v; q = SP(p) * k; e = SZ(z) * k;\n', '	Dump("F", "fill", SP(p), SZ(z), 0, rgb, a); k = ui_px / ui_v; q = SP(p) * k; e = SZ(z) * k;\n')
    put('	q = SP(p); e = SP(p + z);\n	q_x = SnapV(q_x); q_y = SnapV(q_y);\n	e_x = max(', '	q = SP(p); e = SP(p + z); Dump("P", "solid-white", q, e - q, -1, rgb, a);\n	q_x = SnapV(q_x); q_y = SnapV(q_y);\n	e_x = max(')
    put('if (tx_on) r *= tx_k_y; if (ui_add) a = sqrt(a);\n', 'if (tx_on) r *= tx_k_y; Dump("N", n, q, e - q, min(r * ui_px, min(e_x - q_x, e_y - q_y) * k / 2), rgb, a); if (ui_add) a = sqrt(a);\n')
    put('sp_art = PicArt(n, az_x); Slice(p, z, ap, az, rgb, a);', 'Dump("P", n, SP(ap), SZ(az), -1, rgb, a); sp_art = PicArt(n, az_x); Slice(p, z, ap, az, rgb, a);')
    put('	sp_art = PicArt(n, az_x);\n	px = 1 / ui_px;', '	Dump("P", n, SP(ap), SZ(az), -1, rgb, a);\n	sp_art = PicArt(n, az_x);\n	px = 1 / ui_px;')
    put('if (a < 0.012 || p_y > CH || p_y + em < 0) return; if (ui_add) a = sqrt(a);', 'if (a < 0.012 || p_y > CH || p_y + em < 0) return; if (dump_f) Dump(tf ? "D" : "B", s, SP(p), V2(TextW(s, px) * ui_v * (tx_on ? tx_k_x : 1), em * ui_v), ttr, rgb, a); if (ui_add) a = sqrt(a);')
    open(f, 'w', encoding='latin1').write(t)
    f = D + 'src/kit.qc'; t = open(f, encoding='latin1').read(); put('void(vector a, vector b, float w, vector c, float al) Line = { if (ui_alpha * al < 0.004) return; a_z = 0; b_z = 0;', 'void(vector a, vector b, float w, vector c, float al) Line = { if (ui_alpha * al < 0.004) return; a_z = 0; b_z = 0; Dump("L", "line", SP(a), SP(b) - SP(a), w * ui_px, c, al * ui_alpha);'); open(f, 'w', encoding='latin1').write(t)
    f = D + 'src/main.qc'; t = open(f, encoding='latin1').read(); put('	ui_px = px_y / ui_h;\n', '	ui_px = px_y / ui_h; DumpFrame();\n'); put('	if (argv(0) == "qwl_dt")', '	if (argv(0) == "qwl_scroll") { sc_to = min(stof(argv(1)) * (ui_v > 0 ? 1 : 1), sc_max); sc_pos = sc_to; return 1; }\n	if (argv(0) == "qwl_dt")'); put('registercommand("qwl_go");', 'registercommand("qwl_go"); registercommand("qwl_scroll"); registercvar("qwl_dump", "", 0);'); open(f, 'w', encoding='latin1').write(t)
    for f, *ab in (('match', ('	e = Arrive(t, 0.3, 0.35); left = VoteLeft();', '	t = DumpT("lobby", t); e = Arrive(t, 0.3, 0.35); left = VoteLeft();'), ('	dt = ui_t - drawn_t0; rt', '	dt = DumpT("draw", ui_t - drawn_t0); rt'), ('	t = ui_t - menu_t0;\n	Backdrop(1);', '	t = DumpT("room", ui_t - menu_t0);\n	Backdrop(1);'),
            ('	t = ui_t - rm_t0; ec = rm_in ? ui_t - rm_in : -1;', '	t = DumpT("ready", ui_t - rm_t0); ec = rm_in ? DumpT("in", ui_t - rm_in) : -1;'), ('	t = ui_t - ig_t0;\n', '	t = DumpT("after", ui_t - ig_t0);\n'), ('	if (!md_up && t > 0) {', '	t = DumpT("series", t); if (!md_up && t > 0) {')),
            ('fx', ("	Hit(1, '0 0 0', V2(CW, CH));\n	Fill('0 0 0', V2(CW, CH), C_BLACK, OutCubic(Clamp01(t / 0.45)));", "	t = DumpT(\"join\", t); Hit(1, '0 0 0', V2(CW, CH));\n	Fill('0 0 0', V2(CW, CH), C_BLACK, OutCubic(Clamp01(t / 0.45)));")),
            ('intro', ('	m = in_t - IN_MAP_AT;', '	in_t = DumpT("intro", in_t); m = in_t - IN_MAP_AT;')), ('after', ('	BoardTake(m); SbSort();', '	t = DumpT("board", t); BoardTake(m); SbSort();'), ('	pz_t = t; pz_cues', '	t = DumpT("progress", t); pz_t = t; pz_cues')),
            ('result', ('	if (!af_ph) {\n', '	if (!af_ph) {\n		t = DumpT("sting", t);\n'), ('	b = t - 0.35; out = 1', '	t = DumpT("victory", t); b = t - 0.35; out = 1'), ("void(float t, float won, vector c) SummaryView = {      // out of black, on a match's ground\n", "void(float t, float won, vector c) SummaryView = {\n	t = DumpT(\"summary\", t);\n")),
            ('watch', ("	c = wt_won ? C_WIN : C_FG;", "	t = DumpT(\"sting\", t); c = wt_won ? C_WIN : C_FG;"))):
        f = D + 'src/' + f + '.qc'; t = open(f, encoding='latin1').read(); [put(a, b) for a, b in ab]; open(f, 'w', encoding='latin1').write(t)
    f = D + 'src/progs.src'; t = open(f).read(); open(f, 'w').write(t.replace('../menu.dat', '../menu.dat'))
    r = subprocess.run([Q + 'tools/fteqcc64'], cwd=D + 'src', capture_output=True, text=True); print(*[l for l in (r.stdout + r.stderr).split('\n') if re.search('error|Done|Compile', l)][-3:], sep='\n'); return os.path.exists(D + 'menu.dat')
if __name__ == '__main__': main()
