// The play of the game: the brain's pick of the series' moments, its demo fetched and played from the moment, through the
// eyes of whoever did it. After qwl_match_after.c and qwl_match_victory.c.

const float PG_ASK = 1;            // the pick asked after (the demos come up some 20 s after the end)...
const float PG_FETCH = 2;          // ...its demo on its way...
const float PG_READY = 3;
const float PG_NONE = 4;           // ...or there's none
const float PG_WAIT = 25;          // in by this: played by itself; later, a button
float  af_t0, af_heard;            // (result.qc)
void() EndTab;
float  pg_st, pg_for, pg_next, pg_seen;
string pg_who, pg_file;
float  pg_from, pg_len;            // from there in the demo (its seconds), this long

const float PG_LOAD = 1;           // the demo opening...
const float PG_ON = 2;             // ...playing
float  pg_play, pg_t0, pg_try, pg_c, pg_heard, pg_base, pg_track, pg_at;

void(float d) PotgPick = {
	local float p, h, off, a, b;
	local string url;
	if (pg_st != PG_ASK || !json_get_float(J(d, "final"))) return;      // (till it's final it may be another's)
	p = J(d, "potg"); h = J(p, "highlight"); url = JS(p, "demo_url");
	off = JF(p, "demo_offset_seconds"); a = JF(h, "start_seconds"); b = JF(h, "end_seconds"); pg_who = JS(h, "player");
	if (!h || pg_who == "" || !Clean(url, "/-_.") || b <= a || b - a > 60 || off < 0 || a < 0) { pg_st = PG_NONE; return; }
	pg_from = floor(max(0, off + a - 2)); pg_len = off + b + 1.5 - pg_from;
	pg_st = uri_get(strcat(ApiBase(), url), RQ_DEMO) ? PG_FETCH : PG_NONE;
};
void(string data, float bytes) PotgDemo = {
	local float f, n;
	if (pg_st != PG_FETCH) return;
	pg_st = PG_NONE;
	if (itof(bytes) < 1000) return;
	pg_file = str2chr(data, 0) == 31 ? "data/qwl_potg.mvd.gz" : "data/qwl_potg.mvd";
	f = fopen(pg_file, 2);
	if (f < 0) return;
	n = fwrite(f, data, bytes);
	if (itof(n) == itof(bytes)) pg_st = PG_READY;
	fclose(f);
};
void() PotgPlay = {
	if (pg_st != PG_READY || pg_play) return;
	pg_play = PG_LOAD; pg_seen = 1; pg_t0 = ui_t; pg_try = ui_t; pg_base = -1; pg_heard = -1; pg_c = 0; pg_at = 0;
	localcmd(strcat("disconnect\ncl_demospeed 1\nplaydemo \"", pg_file, "\"\n"));
};
void() PotgEnd = {
	if (!pg_play) return;
	pg_play = 0;
	if (mocked != 1) localcmd("disconnect\n");
	af_t0 = ui_t; af_heard = 0;
	MenuShow(1); setkeydest(2);
};
void(float at) PotgAt = {      // where the demo is, while it's opening
	if (pg_play != PG_LOAD) return;
	if (pg_base < 0) { pg_base = at; localcmd(strcat("demo_jump ", ftos(pg_from), "\n")); return; }
	if (at - pg_base >= pg_from - 1) { pg_at = ui_t; pg_track = 0; }      // there: through whose eyes, then seen
	else localcmd(strcat("demo_jump ", ftos(pg_from), "\n"));
};
void() PotgTick = {
	if (!(wt_on && wt_ph >= 2) && (q_state != Q_OVER || (ss_status != "finished" && !(ge_id == ss_id && ge_over)))) { if (pg_play) PotgEnd(); return; }
	if (pg_play) {
		if (!menu_open) MenuShow(1);
		if (getkeydest() != 2) setkeydest(2);
		if (pg_play == PG_ON) pg_c += ui_dt;
		if (mocked == 1) { if (pg_c > pg_len) PotgEnd(); return; }
		if (pg_at && ui_t > pg_track) { pg_track = ui_t + 1; Track(pg_who); }
		if (pg_play == PG_LOAD) {
			if (pg_at) { if (ui_t - pg_at > 0.35) { pg_play = PG_ON; pg_c = 0; } return; }
			if (ui_t - pg_t0 > 15) { pg_st = PG_NONE; PotgEnd(); return; }
			if (isdemo() && cvar_string("mapname") != "" && ui_t - pg_try > 0.4) { pg_try = ui_t; localcmd("qwl_dt $demotime\n"); }
			return;
		}
		if (pg_c > pg_len || !isdemo()) { PotgEnd(); return; }
		return;
	}
	if (mocked) return;
	if (pg_for != (wt_on ? wt_id : ss_id)) { pg_for = wt_on ? wt_id : ss_id; pg_st = PG_ASK; pg_next = 0; pg_seen = 0; pg_fail = 0; if (ss_end_title != "" && !wt_on) pg_st = PG_NONE; }      // (not played out: nothing to look back on)
	if (pg_st == PG_ASK && ui_t >= pg_next && (wt_on ? ui_t - wt_at : StateAge()) < 180) { pg_next = ui_t + 4; uri_get(strcat(ApiBase(), "/api/sessions/", ftos(wt_on ? wt_id : ss_id), "/highlights"), RQ_HL); }
};

float(float x, float cy, float h, string k, string s, float draw) Keycap;      // (clips.qc)
void() PotgBar = {
	local float t, bars, bh, tag, x, o, in, off, w, h, y, u, sw;
	t = pg_c;
	if (pg_heard < 0.25 && t >= 0.25) { Sound("potg"); Sound("vs_bass"); }
	pg_heard = t;
	if (mocked == 1) Backdrop(1);
	bars = OutCubic(Clamp01(t / 0.4)) * (1 - InOutCubic(Clamp01((t - pg_len + 0.5) / 0.5))); bh = CH * 0.085 * bars;
	Fill('0 0 0', V2(CW, bh), C_BLACK, 1);
	// the title, in on a band and off again
	in = Arrive(t, 0.25, 0.45); off = InCubic(Clamp01((t - 2.8) / 0.45));
	if (in * (1 - off) > 0) {
		o = PushA(in * (1 - off));
		x = CW * 0.07 - 90 * (1 - in) + 90 * off; w = HeadW("PLAY OF THE GAME", 64) + 36; h = CapH(64) + 36; y = CH * 0.27 - h / 2;
		ui_add = 1; PicC(x + w / 2, y + h / 2, w * 1.5, h * 3, "glow-white", C_ACCENT, 0.35); ui_add = 0;
		Fill(V2(x, y), V2(w * OutCubic(in), h), C_ACCENT, 1);
		PicT(V2(x, y), V2(w * OutCubic(in), h), "ramp-x", C_DEEP, 0.8);
		Clip(V2(x, y), V2(w * OutCubic(in), h));
		Head(V2(x + 18, y + 18), "PLAY OF THE GAME", 64, C_WHITE);
		u = Clamp01((t - 0.5) / 0.8);
		if (u > 0 && u < 1) { ui_add = 1; PicC(x - h + (w + 2 * h) * InOutCubic(u), y + h / 2, h * 1.2, h * 2, "glow-white", C_WHITE, 0.8 * sin(PI2 / 2 * u)); ui_add = 0; }
		ClipEnd();
		tf = F_DISP; ttr = 0.03; sw = TextW(pg_who, 30) + 36; y += h + 8;
		Fill(V2(x, y), V2(sw * OutCubic(Arrive(t, 0.37, 0.45)), CapH(30) + 18), C_BLACK, 1);
		tf = F_DISP; ttr = 0.03; TextAt(V2(x + 18, y + 9), pg_who, 30, C_WHITE);
		PopA(o);
	}
	if (bars <= 0) return;
	o = PushA(bars); x = CW * 0.07 + 7; u = 0.5 + 0.5 * sin(ui_t * 5);
	ui_add = 1; PicC(x, bh / 2, 28, 28, "glow-white", C_LOSS, 0.6 * u); ui_add = 0;
	Disc(x, bh / 2, 7, C_LOSS, 0.35 + 0.65 * u);
	LabelIn(V2(x + 19, 0), V2(200, bh), "REPLAY", 18, 0.12, LEFT, C_WHITE);
	Keycap(CW * 0.93 - Keycap(0, 0, 38, "ESC", "SKIP", 0), bh / 2, 38, "ESC", "SKIP", 1);
	x += 19 + LabelW("REPLAY", 18, 0.12) + 34; tag = Arrive(t, 3.1, 0.45);
	if (tag > 0) {
		u = PushA(tag); LabelIn(V2(x, 0), V2(400, bh), "PLAY OF THE GAME", 14, 0.3, LEFT, C_ACCENT);
		x += LabelW("PLAY OF THE GAME", 14, 0.3) + 16; tf = F_DISP; ttr = 0.03; TextIn(V2(x, 0), V2(400, bh), pg_who, 22, LEFT, C_WHITE); PopA(u);
	}
	PopA(o);
};
void() PotgDraw = {      // out of black, into it at its end; black till its demo's there
	local float k; if (pg_play == PG_LOAD) { Fill('0 0 0', V2(CW, CH), C_BLACK, 1); return; }
	PotgBar(); k = max(1 - pg_c / 0.4, (pg_c - pg_len + 0.4) / 0.4); if (k > 0) Fill('0 0 0', V2(CW, CH), C_BLACK, min(1, k)); EndTab();
};
