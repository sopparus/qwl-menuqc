// Clips and replays. A clip pressed (or a map's replay, from a match's report): its demo found, fetched and played under
// the menu's own controls; a range of it marked and saved as a clip. After qwl_page_clips.c, qwl_handoff.c, qwl_replay.c.

const float PC_PLAY = 140;              // pressed: a clip's replay (f: its place in the cards drawn)...
const float PC_RX = 141;                // ...a reaction (s "id|word", f: it's yours: taken back)
const float PC_PICK = 142;              // ...the picker (f: the clip, 0 closes)
const float PC_REN = 143;               // ...RENAME
const float PC_RENOK = 144;
const float PC_ALL = 145;               // ...every mode's
const float PC_HO = 146;                // ...the hand-off: 0 cancel, 1 again
const float PC_RP = 147;                // ...the replay's controls (RP_*)
const float PC_TRACK = 148;             // ...someone's eyes (s)
const float PC_SPEED = 149;

const float RP_NONE = 0;
const float RP_FIND = 1;               // asked where the demo is, and where in it the match begins...
const float RP_FETCH = 2;              // ...fetching it...
const float RP_OPEN = 3;               // ...opening...
const float RP_ON = 4;
const float RP_FAIL = 5;
float  rp_st, rp_clip, rp_match, rp_slot, rp_a, rp_b, rp_off, rp_t0, rp_ask, rp_at, rp_cur, rp_got_at, rp_speed, rp_back, rp_k, rp_seek, rp_seeking, rp_trk;
float  rp_gen, rp_part, rp_have;       // which was asked for (its answers' ids), how far it's found (1: the match known, its analysis asked, 2: that's in); the match whose demo's on disk
string rp_title, rp_map, rp_mode, rp_pov, rp_err, rp_file, rp_url; string rp_names;
float  rp_vis, rp_moved, rp_mx, rp_my, rp_hidden, rp_hid_t, rp_pick, rp_scores, rp_again;
float  cut_on, cut_a, cut_b, cut_grip, cut_card, cut_t0, cut_pub, cut_board, cut_prev, cut_st;   // cut_st: 1 on its way, 2 saved, 3 turned down
string cut_err;
float  tl_x, tl_w;
string rx_ids = "fire|gg|wow|laugh|clap|sad|poo";

float() RpLen = { return max(1, rp_b - rp_a); };
void(float clip, float match, string title, string map, string mode, string pov, float a, float b) ReplayPlay = {
	rp_clip = clip; rp_match = match; rp_title = title; rp_map = map; rp_mode = mode; rp_pov = pov; rp_a = a; rp_b = b;
	rp_st = RP_FIND; rp_t0 = ui_t; rp_err = ""; rp_gen = Mod(rp_gen + 1, 1000); rp_part = 0; rp_url = ""; rp_slot = Get(strcat("/api/matches/", ftos(match)), 600); rp_hidden = 0; rp_pick = 0; cut_on = 0; cut_card = 0;
	Sound("confirm");
};
void(string s) RpFail = { rp_st = RP_FAIL; rp_err = s; };
float() RpFrom = { return rp_at + rp_off + rp_a; };      // its start on the demo's own clock: the server's, from what it was as the demo began
void(float t) RpSeek = {      // (whole seconds is all demo_jump takes: the start's never cut)
	rp_cur = bound(0, t, RpLen()); rp_seek = ui_t; rp_seeking = 1; rp_got_at = ui_t; rp_trk = 0; t = rp_off + rp_a + rp_cur;
	localcmd(strcat("demo_jump ", ftos(max(0, floor(rp_cur < 1 ? t : t + 0.5))), "\n"));
};
void(float v) RpSpeed = { rp_speed = v; localcmd(strcat("cl_demospeed ", ftos(v), "\n")); };
void(string who) RpTrack = {      // (said again after a jump, which can move the camera, and now and then; all the time if the demo's own camera is on)
	rp_pov = who; Track(who); rp_trk = ui_t + ((ui_t - rp_seek < 3 || cvar("demo_autotrack") || cvar("mvd_autotrack")) ? 0.5 : 5);
};
void() RpStop = {
	if (rp_scores) { localcmd("-showscores\n"); rp_scores = 0; }
	if (rp_st == RP_ON || rp_st == RP_OPEN) localcmd("cl_demospeed 1\ndisconnect\n");
	rp_st = RP_NONE; cut_on = 0; cut_card = 0;
};
void() RpLeave = { RpStop(); MenuShow(1); setkeydest(2); Sound("back"); };
float() RpEnded = { return rp_cur >= RpLen() - 0.05; };
void() RpOpen = {
	rp_st = RP_OPEN; rp_t0 = ui_t; rp_at = -1; rp_speed = 1; rp_cur = 0; rp_ask = 0; rp_seeking = 0; rp_vis = 1; rp_moved = ui_t;
	localcmd(strcat("disconnect\ncl_demospeed 1\nplaydemo \"", rp_file, "\"\n"));
};
float(float v) RpOffset = { return v >= 0 && v <= 3600; };      // the pregame's seconds in a demo: more isn't one
void(string data) ReplayAnalysis = {      // the session's, the match's map in it: when it began as measured, over what the match says (often nothing), and where its demo is
	local float d, a, i, m;
	local string u;
	rp_part = 2; if (data == "") return; d = json_parse(data); if (!d) return;
	a = J(d, "maps");
	for (i = 0; i < JLen(a); i++) {
		m = JAt(a, i); if (JF(m, "match_id") != rp_match) continue;
		u = JS(m, "demo_url"); if (u != "") rp_url = u;
		m = J(m, "demo_offset_seconds"); if (m && itof(json_get_value_type_raw(m)) == 1 && RpOffset(json_get_float(m))) rp_off = json_get_float(m);
	}
	json_free(d);
};
void(string data, float bytes) ReplayDemo = {
	local float f, n;
	if (rp_st != RP_FETCH) return;
	rp_have = 0;
	if (itof(bytes) < 1000) { RpFail("Couldn't fetch the demo from the demo host. Check your connection."); return; }
	rp_file = str2chr(data, 0) == 31 ? "data/qwl_replay.mvd.gz" : "data/qwl_replay.mvd"; f = fopen(rp_file, 2);
	if (f < 0) { RpFail("The demo couldn't be saved to disk. Is the drive full?"); return; }
	n = fwrite(f, data, bytes); fclose(f); if (itof(n) != itof(bytes)) { RpFail("The demo couldn't be saved to disk. Is the drive full?"); return; }
	rp_have = rp_match; RpOpen();
};
void(float which, string data, float bytes) ReplayAnswer = {      // an answer: the one's now showing, or one's left since?
	if (floor(which / 2) != rp_gen) return;
	if (which & 1) ReplayDemo(data, bytes); else if (rp_st == RP_FIND) ReplayAnalysis(data);
};
void(float at) ReplayAt = {      // the demo's own clock (qwl_dt)
	local float want;
	if (rp_st == RP_OPEN) {
		if (rp_at < 0) { rp_at = at; RpSeek(0); return; }
		if (at >= RpFrom() - 1.5) { rp_st = RP_ON; rp_seeking = 0; rp_cur = max(0, at - RpFrom()); rp_got_at = ui_t; RpTrack(rp_pov); if (rp_clip) Send("POST", strcat("/api/clips/", ftos(rp_clip), "/view"), "{}", "/api/clips", ""); return; }
		if (ui_t - rp_seek > 2) RpSeek(0);
		return;
	}
	if (rp_st != RP_ON) return;
	want = at - RpFrom();
	if (rp_seeking) { if (fabs(want - rp_cur) < 2.5 || ui_t - rp_seek > 8) rp_seeking = 0; else return; }
	rp_cur = max(0, want); rp_got_at = ui_t;
};
void() ReplayTick = {
	local float d, a, i, n;
	local string u;
	if (rp_st == RP_NONE) return;
	if (rp_st == RP_FIND) {
		if (rp_part == 1) { if (ui_t - rp_t0 < 15) return; rp_part = 2; }      // (no analysis: what the match says)
		if (rp_part == 2) {
			if (rp_url == "") { RpFail("This match has no demo to play."); return; }
			if (rp_have == rp_match) { RpOpen(); return; }
			u = rp_url; if (substring(u, 0, 8) != "https://" && substring(u, 0, 7) != "http://") u = strcat(ApiBase(), u);
			if (uri_get(u, RQ_REPLAY + rp_gen * 2 + 1)) { rp_st = RP_FETCH; rp_t0 = ui_t; } else RpFail("The demo host can't be asked. Is pr_enable_uriget on?");
			return;
		}
		d = D(rp_slot);
		if (!d) { if (doc_st[rp_slot] == 3) RpFail(doc_err[rp_slot]); else if (ui_t - rp_t0 > 20) RpFail("QWLeague didn't answer."); return; }
		rp_url = JS(d, "hub_demo_download_url"); if (rp_url == "") rp_url = JS(d, "demo_url");
		rp_off = JF(d, "demo_offset"); if (!RpOffset(rp_off)) rp_off = 0;
		if (rp_b <= 0) rp_b = JF(d, "duration");
		rp_names = ""; a = J(d, "players"); n = JLen(a);
		for (i = 0; i < n; i++) rp_names = strcat(rp_names, i ? "|" : "", JS(JAt(a, i), "name") == "" ? JS(JAt(a, i), "username") : JS(JAt(a, i), "name"));
		if (rp_pov == "") rp_pov = Part(rp_names, 0);
		i = JF(d, "session_id"); rp_part = (i > 0 && uri_get(strcat(ApiBase(), "/api/sessions/", ftos(i), "/highlights"), RQ_REPLAY + rp_gen * 2)) ? 1 : 2;
		return;
	}
	if (rp_st == RP_FETCH) { if (ui_t - rp_t0 > 120) RpFail("The demo host didn't answer."); return; }
	if (rp_st == RP_FAIL) return;
	if (!menu_open) MenuShow(1);
	if (getkeydest() != 2) setkeydest(2);
	if (rp_st == RP_OPEN && ui_t - rp_t0 > 25) { localcmd("disconnect\n"); RpFail("The demo would not play. A model or a map it needs may be missing from your Quake folder."); return; }
	if (rp_st == RP_ON && !isdemo()) { if (ui_t - rp_got_at > 1.5) { rp_st = RP_NONE; MenuShow(1); setkeydest(2); } return; }
	if (rp_st == RP_ON) {
		if (!rp_seeking) rp_cur = min(RpLen(), rp_cur + rp_speed * ui_dt);
		if (ui_t > rp_trk) { u = rp_pov; RpTrack(u); }
		if (RpEnded() && rp_speed > 0) { RpSpeed(0); rp_moved = ui_t; }
		if (cut_prev && rp_cur >= cut_b) { cut_prev = 0; RpSpeed(0); }
	}
	if (isdemo() && cvar_string("mapname") != "" && ui_t > rp_ask) { rp_ask = ui_t + (rp_at < 0 ? 0 : 0.4); localcmd("qwl_dt $demotime\n"); }
};

// --- the hand-off: over any page while it's found and fetched, or why it can't

float ho_k; float ho_st;
void() Handoff = {
	local vector p;
	local float w, h, f, y, up;
	up = (rp_st == RP_FIND || rp_st == RP_FETCH || rp_st == RP_FAIL); ho_k = Ease(ho_k, up, ui_dt, 12); if (up) ho_st = rp_st; if (ho_k < 0.01) return;
	f = ho_st == RP_FAIL; w = 520 * W; h = 470 * W; p = V2((CW - w) / 2, (CH - h) / 2 + 14 * (1 - OutCubic(ho_k))); y = PushA(OutCubic(ho_k));
	Fill('0 0 0', V2(CW, CH), '0.0157 0.0157 0.0235', 0.82); if (up) Hit(Do(A_NONE, "", 0), '0 0 0', V2(CW, CH)); Drop(p, V2(w, h), 30, 0.9); Box(p, V2(w, h), C_S1); MapShot(p, V2(w, w * 9 / 16), rp_map, RAD); Fill(p, V2(w, 3), f ? C_LOSS : C_ACCENT, 1);
	p_x += 32; p_y += w * 9 / 16 + 22 * W; w -= 64;
	Label(p, f ? (rp_clip ? "COULDN'T PLAY THIS CLIP" : "COULDN'T PLAY THIS REPLAY") : ho_st == RP_FIND ? "FINDING THE DEMO" : ho_st == RP_FETCH ? "DOWNLOADING DEMO" : "STARTING REPLAY", 9 * W, 0.35, f ? C_LOSS : C_ACCENT);
	THead(); TextAt(p + V2(0, 20 * W), Fit(strtoupper(rp_title), 18 * W, w), 18 * W, C_WHITE);
	if (f) { para_lines = 2; Para(p + V2(0, 52 * W), rp_err, 12 * W, w, 17 * W, C_FG2); }
	else { Nine(p + V2(0, 56 * W), V2(w, 6 * W), 3 * W, "rr-bg", C_WHITE, 1); Clip(p + V2(0, 50 * W), V2(w, 20 * W)); Nine(p + V2(-w * 0.3 + Mod(ui_t / 1.4, 1) * w * 1.3, 56 * W), V2(w * 0.3, 6 * W), 3 * W, "rr-accent", C_WHITE, 1); ClipEnd(); TBody(); TextAt(p + V2(0, 76 * W), strcat("POV ", rp_pov == "" ? "-" : rp_pov, "  -  ", strcat(rp_map, rp_b > 0 ? strcat("  -  ", MinSec(rp_b - rp_a)) : "")), 11 * W, C_DIM); }
	p_y = (CH + h) / 2 - 42 * W - 24 * W;
	if (up) { if (f) Button(Do(PC_HO, "", 1), p + V2(w - 150 * W, 0), V2(150 * W, 42 * W), BTN_PRIMARY, "TRY AGAIN"); Button(Do(PC_HO, "", 0), p + V2(w - (f ? 280 : 120) * W, 0), V2(120 * W, 42 * W), BTN_MUTED, f ? "CLOSE" : "CANCEL"); }
	PopA(y);
};

// --- the replay's controls

const float RC_BACK = 1;
const float RC_PLAY = 2;
const float RC_FWD = 3;
const float RC_TRACK = 4;
const float RC_POV = 5;
const float RC_PREV = 6;
const float RC_NEXT = 7;
const float RC_HIDE = 8;
const float RC_SHOW = 9;
const float RC_LEAVE = 10;
const float RC_AGAIN = 11;
const float RC_CLIP = 12;
const float RC_IN = 13;
const float RC_OUT = 14;
const float RC_SAVECARD = 15;
const float RC_CUTX = 16;
const float RC_PUBLIC = 17;
const float RC_BOARD = 18;
const float RC_PREVIEW = 19;
const float RC_CANCEL = 20;
const float RC_SAVE = 21;
const float RC_DONE = 22;
vector C_KEY = '0.149 0.153 0.176';
vector C_KEYHOT = '0.216 0.220 0.251';

void(float id, float cx, float cy, float r, string icon, float big) RpButton = {
	local float k;
	k = HotK(id);
	if (big) { PicC(cx, cy, r * 4.8, r * 3.2, "glow-white", C_ACCENT, 0.2 + 0.2 * k); Disc(cx, cy, r * (1 + 0.06 * k), C_ACCENT, 1); } else Disc(cx, cy, r, C_WHITE, (18 + 30 * k) / 255);
	PicC(cx, cy, r, r, icon, (big || k > 0.5) ? C_WHITE : C_FG, 1); Hit(id, V2(cx - r - 4, cy - r - 4), V2(2 * r + 8, 2 * r + 8));
};
void(float id, vector p, vector z, string s, float prim) RpPill = {
	local float k;
	k = HotK(id); Nine(p, z, z_y * 0.25, "rr-white", prim ? (k > 0.5 ? C_HOT : C_ACCENT) : Mix(C_KEY, C_KEYHOT, k), 0.95); if (!prim) Nine(p, z, z_y * 0.25, "rim-white", C_WHITE, 0.1 + 0.12 * k);
	LabelIn(p, z, s, z_y * 0.3, 0.2, CENTER, C_WHITE); Hit(id, p, z);
};
float(float x, float cy, float h, string k, string s, float draw) Keycap = {      // a key and what it does; how wide
	local float w, l;
	w = max(h, LabelW(k, h * 0.4, 0.1) + h * 0.6); l = s == "" ? 0 : LabelW(s, h * 0.375, 0.25) + h * 0.35;
	if (draw) {
		Nine(V2(x, cy - h * 0.4), V2(w, h), h / 4, "rr-white", '0.0157 0.0157 0.0235', 0.9); Nine(V2(x, cy - h / 2), V2(w, h), h / 4, "rr-white", C_BORDER, 1); Nine(V2(x, cy - h / 2), V2(w, h), h / 4, "rim-white", C_WHITE, 0.16);
		LabelIn(V2(x, cy - h / 2), V2(w, h), k, h * 0.4, 0.1, CENTER, C_WHITE); if (s != "") Label(V2(x + w + h * 0.35, cy - CapH(h * 0.375) / 2), s, h * 0.375, 0.25, C_DIM);
	}
	return w + l;
};
void(float x0, float x1, float ty, float x, float secs) RpTimeAt = {
	local float w, sx;
	local string s;
	s = MinSec(secs); tf = F_DISP; ttr = 0.02; w = TextW(s, 11) + 16; sx = bound(x0, x - w / 2, x1 - w);
	Nine(V2(sx, ty - 36), V2(w, 20), 5, "rr-white", C_BG, 0.9); Nine(V2(sx, ty - 36), V2(w, 20), 5, "rim-white", C_STRONG, 1); tf = F_DISP; ttr = 0.02; TextIn(V2(sx, ty - 36), V2(w, 20), s, 11, CENTER, C_WHITE);
};
void(float a, float b) CutSet = { cut_b = bound(1, b, max(1, RpLen() - 0.5)); cut_a = bound(0, a, cut_b - 1); };
void(vector p, float w, string l, string s, float on, float id) RpSwitch = {
	local float cy;
	cy = p_y + 19; Label(V2(p_x, cy - 9 - CapH(9) / 2), l, 9, 0.25, C_WHITE); TBody(); TextAt(V2(p_x, cy + 9 - CapH(11) / 2), s, 11, C_DIM);
	Nine(V2(p_x + w - 40, cy - 11), V2(40, 22), 11, "rr-white", on ? C_ACCENT : Mix(C_KEY, C_KEYHOT, HotK(id)), 1); Disc(p_x + w - (on ? 11 : 29), cy, 8, C_WHITE, 1); Hit(id, p, V2(w, 38));
};
void() RpCard = {
	local vector c;
	local float o, e, by, x;
	e = OutCubic(Clamp01((ui_t - cut_t0) / 0.18)); c = V2(CW / 2 - 220, (CH - 150) / 2 - 159 + 10 * (1 - e)); o = PushA(e); by = c_y + 260;
	PicT(c - V2(120, 80), V2(680, 478), "glow-white", C_ACCENT, 0.12); Nine(c, V2(440, 318), 14, "rr-white", C_BG, 1); Nine(c, V2(440, 318), 14, "rim-white", C_ACCENT, 0.55); Hit(Do(A_NONE, "", 0), c, V2(440, 318));
	if (cut_st == 2) {
		Disc(c_x + 220, c_y + 78, 28, C_WINDEEP, 1); PicC(c_x + 220, c_y + 78, 28, 28, "icon-check", C_WHITE, 1); LabelC(c_x + 220, c_y + 124, "CLIP SAVED", 9, 0.4, C_WIN); HeadIn(c + V2(28, 144), V2(384, CapH(18)), Fld("clip"), 18, CENTER, C_WHITE);
		BodyIn(c + V2(28, 172), V2(384, 12), cut_pub ? "It's on your profile and in the Clips feed." : "It's on your profile, for you only.", 12, CENTER, C_DIM); RpPill(Do(PC_RP, "", RC_DONE), V2(c_x + 145, by), V2(150, 36), "DONE", 1); PopA(o); return;
	}
	Label(c + V2(28, 26), "SAVE CLIP", 9, 0.4, C_ACCENT); THead(); TextAt(c + V2(28, 46), strcat(MinSec(cut_a), "  -  ", MinSec(cut_b)), 18, C_WHITE); x = TextW(strcat(MinSec(cut_a), "  -  ", MinSec(cut_b)), 18);
	TBody(); TextAt(c + V2(40 + x, 50), strcat(ftos(ceil(cut_b) - floor(cut_a)), " seconds"), 12, C_DIM); TextAt(c + V2(28, 74), Fit(strcat("Through ", rp_pov, "'s eyes  -  ", rp_map), 12, 384), 12, C_DIM);
	Label(c + V2(28, 102), "TITLE", 8, 0.3, C_DIM); Field("clip", c + V2(28, 116), V2(384, 36), "A title");
	RpSwitch(c + V2(28, 160), 384, "PUBLIC", "Anyone can find it in the Clips feed", cut_pub, Do(PC_RP, "", RC_PUBLIC)); RpSwitch(c + V2(28, 204), 384, "SCOREBOARD", "The scores over the picture as it plays", cut_board, Do(PC_RP, "", RC_BOARD));
	if (cut_err != "") { TBody(); TextAt(V2(c_x + 28, by - 14), Fit(cut_err, 11, 384), 11, C_LOSS); }
	RpPill(Do(PC_RP, "", RC_PREVIEW), V2(c_x + 28, by), V2(104, 36), "PREVIEW", 0); RpPill(Do(PC_RP, "", RC_CANCEL), V2(c_x + 166, by), V2(96, 36), "CANCEL", 0); RpPill(Do(PC_RP, "", RC_SAVE), V2(c_x + 272, by), V2(140, 36), cut_st == 1 ? "SAVING..." : "SAVE CLIP", 1); PopA(o);
};
void() ReplayDraw = {
	local float len, t, v, x0, x1, by, o, idle, ty, hot, th, id, x, w, i, n, k, at, y;
	local string s;
	local vector p;
	if (rp_st == RP_OPEN) {
		Fill('0 0 0', V2(CW, CH), '0.0157 0.0157 0.0235', 0.92); p = V2(CW / 2 - 190, CH / 2 - 60); Nine(p, V2(380, 120), 14, "rr-surface-grad", C_WHITE, 1); Nine(p, V2(380, 120), 14, "rim-accent", C_WHITE, 0.5);
		Label(p + V2(28, 24), "LOADING REPLAY", 9, 0.35, C_ACCENT); THead(); TextAt(p + V2(28, 44), Fit(rp_title, 18, 324), 18, C_WHITE); Nine(p + V2(28, 84), V2(324, 4), 2, "rr-bg", C_WHITE, 1); Clip(p + V2(28, 80), V2(324, 12)); Nine(p + V2(28 - 97 + Mod(ui_t / 1.4, 1) * 421, 84), V2(97, 4), 2, "rr-accent", C_WHITE, 1); ClipEnd(); return;
	}
	if (fabs(ui_mouse_x - rp_mx) > 1 || fabs(ui_mouse_y - rp_my) > 1) { rp_mx = ui_mouse_x; rp_my = ui_mouse_y; rp_moved = ui_t; }
	len = RpLen(); t = bound(0, rp_cur, len); idle = (rp_speed > 0 && !rp_pick && !cut_on && ui_t - rp_moved > 2.6); rp_vis = Ease(rp_vis, !(rp_hidden || idle), ui_dt, idle ? 4 : 14); v = rp_vis; x0 = 40; x1 = CW - 40; by = CH - 64;
	Fill(V2(0, CH - 2), V2(CW, 2), C_WHITE, 0.1 * (1 - v)); Fill(V2(0, CH - 2), V2(CW * t / len, 2), C_ACCENT, 0.78 * (1 - v));
	if (rp_hidden) {
		id = Do(PC_RP, "", RC_SHOW); k = HotK(id); o = PushA((1 - v) * max(0.3 + 0.7 * Clamp01(1 - (ui_t - max(rp_hid_t, rp_moved) - 2.5) / 0.8), k)); w = 78 + LabelW("CONTROLS", 8.5, 0.3); p = V2(CW / 2 - w / 2, CH - 46); Nine(p, V2(w, 32), 16, "rr-white", C_BG, 0.88); Nine(p, V2(w, 32), 16, "rim-white", k > 0.5 ? C_ACCENT : C_STRONG, 0.9);
		PicT(p + V2(14, 9 - 2 * k), V2(14, 14), "icon-chevron-up", C_WHITE, 1); LabelIn(p + V2(34, 0), V2(w, 32), "CONTROLS", 8.5, 0.3, LEFT, C_WHITE); Keycap(p_x + w - 34, p_y + 16, 20, "H", "", 1); Hit(id, p, V2(w, 32)); PopA(o); return;
	}
	if (v < 0.01) return;
	o = PushA(v); Pic('0 0 0', V2(CW, 110), "shade-top", 0.9); w = LabelW("REPLAY", 9, 0.2) + 30; Nine(V2(x0, 26), V2(w, 20), 5, "rr-white", C_ACCENT, 1); LabelIn(V2(x0 + 12, 26), V2(w - 12, 20), "REPLAY", 9, 0.2, CENTER, C_WHITE); Disc(x0 + 9, 36, 3, C_WHITE, 0.4 + 0.6 * PulseK());
	THead(); TextAt(V2(x0 + w + 12, 28), Fit(rp_title, 17, CW / 2), 17, C_WHITE); TBody(); TextAt(V2(x0, 58), strcat(ModeUp(rp_mode), "  -  ", strtoupper(rp_map)), 11, C_DIM); Pic(V2(x1 - 22, 28), V2(22, 22), "logo-mark", 0.9);
	Pic(V2(0, CH - 190), V2(CW, 190), "shade-bottom", 1); Nine(V2(x0 - 18, by - 30), V2(x1 - x0 + 36, 60), 14, "rr-white", C_BG, 0.78); Nine(V2(x0 - 18, by - 30), V2(x1 - x0 + 36, 60), 14, "rim-white", C_STRONG, 1);
	// the timeline
	ty = by - 40; id = Do(PC_RP, "", RC_TRACK); hot = Hot(id); th = hot ? 6 : 4; tl_x = x0; tl_w = x1 - x0; at = bound(0, (ui_mouse_x / ui_v - x0) / tl_w, 1) * len; Hit(id, V2(x0, ty - 12), V2(tl_w, 24));
	Fill(V2(x0, ty - th / 2), V2(tl_w, th), C_WHITE, 0.157); if (hot) Fill(V2(x0, ty - th / 2), V2(tl_w * at / len, th), C_WHITE, 0.196); Fill(V2(x0, ty - th / 2), V2(tl_w * t / len, th), C_ACCENT, 1);
	if (cut_on) { Fill(V2(x0 + tl_w * cut_a / len, ty - th / 2 - 3), V2(tl_w * (cut_b - cut_a) / len, th + 6), C_WHITE, 0.18); Fill(V2(x0 + tl_w * cut_a / len, ty - th / 2), V2(tl_w * (cut_b - cut_a) / len, th), C_HOT, 1); }
	x = x0 + tl_w * t / len; PicC(x, ty, 120, 28, "glow-white", C_ACCENT, 0.5); Disc(x, ty, hot ? 8 : 6, C_WHITE, 1); Disc(x, ty, hot ? 4 : 3, C_ACCENT, 1);
	if (cut_on) {
		if (cut_grip) { if (cut_grip == RC_IN) CutSet(min(at, cut_b - 1), cut_b); else CutSet(cut_a, max(at, cut_a + 1)); }
		for (i = 0; i < 2; i++) { id = Do(PC_RP, "", i ? RC_OUT : RC_IN); k = (Hot(id) || cut_grip == (i ? RC_OUT : RC_IN)); x = x0 + tl_w * (i ? cut_b : cut_a) / len; Nine(V2(x - (k ? 6 : 5), ty - (k ? 16 : 14)), V2(k ? 12 : 10, k ? 32 : 28), 5, "rr-white", C_BG, 1); Nine(V2(x - (k ? 4 : 3), ty - (k ? 14 : 12)), V2(k ? 8 : 6, k ? 28 : 24), 3, "rr-white", k ? C_HOT : C_WHITE, 1); Hit(id, V2(x - 10, ty - 18), V2(20, 36)); if (k) RpTimeAt(x0, x1, ty, x, i ? cut_b : cut_a); }
	}
	if (hot) RpTimeAt(x0, x1, ty, x0 + tl_w * at / len, at);
	// left: back, play, on, the clock, CLIP
	RpButton(Do(PC_RP, "", RC_BACK), x0 + 16, by, 16, "icon-skip-back", 0); RpButton(Do(PC_RP, "", RC_PLAY), x0 + 62, by, 22, RpEnded() ? "icon-restart" : rp_speed > 0 ? "icon-pause" : "icon-play", 1); RpButton(Do(PC_RP, "", RC_FWD), x0 + 108, by, 16, "icon-skip-fwd", 0);
	x = x0 + 142; tf = F_DISP; ttr = 0.02; TextAt(V2(x, by - CapH(15) / 2), MinSec(t), 15, C_WHITE); x += TextW(MinSec(t), 15) + 6; s = strcat("/ ", MinSec(len)); TextAt(V2(x, by - CapH(15) / 2), s, 15, C_DIM); x += TextW(s, 15) + 20;
	if (!rp_clip && me_state) { id = Do(PC_RP, "", RC_CLIP); w = 54 + LabelW("CLIP", 9, 0.25); Nine(V2(x, by - 15), V2(w, 30), 8, "rr-white", cut_on ? C_ACCENT : Mix(C_KEY, C_KEYHOT, HotK(id)), 0.95); PicT(V2(x + 14, by - 8), V2(16, 16), "icon-clips", C_WHITE, 1); LabelIn(V2(x + 38, by - 15), V2(w, 30), "CLIP", 9, 0.25, LEFT, C_WHITE); Hit(id, V2(x, by - 15), V2(w, 30)); }
	// the middle: whose eyes
	n = Parts(rp_names); id = Do(PC_RP, "", RC_POV); w = max(170, NameW(rp_pov, 16) + 70); p = V2(CW / 2 - w / 2, by - 20); Nine(p, V2(w, 40), 20, "rr-white", C_BG, 0.7); Nine(p, V2(w, 40), 20, "rim-white", (rp_pick || Hot(id)) ? C_ACCENT : C_STRONG, 1); Hit(id, p, V2(w, 40));
	s = Hot(id) ? "1" : ""; ChevBtn(Do(PC_RP, "", RC_PREV), V2(p_x + 6, by - 12), 24, -1); ChevBtn(Do(PC_RP, "", RC_NEXT), V2(p_x + w - 30, by - 12), 24, 1); LabelC(CW / 2, p_y + 7, "WATCHING", 7.5, 0.35, C_DIM); THead(); TextAt(V2(CW / 2 - TextW(rp_pov, 16) / 2, p_y + 18), rp_pov, 16, s != "" ? C_HOT : C_WHITE);
	if (rp_pick && n) {
		p = V2(CW / 2 - 120, by - 46 - n * 30); Nine(p, V2(240, n * 30 + 16), 10, "rr-white", C_BG, 0.95); Nine(p, V2(240, n * 30 + 16), 10, "rim-white", C_STRONG, 1); Hit(Do(A_NONE, "", 0), p, V2(240, n * 30 + 16));
		for (i = 0; i < n; i++) { s = Part(rp_names, i); id = Do(PC_TRACK, s, 0); y = p_y + 8 + i * 30; if (Hot(id) || s == rp_pov) Nine(V2(p_x + 8, y), V2(224, 30), 6, "rr-white", s == rp_pov ? '0.173 0.071 0.063' : C_S2, 1); BodyIn(V2(p_x + 22, y), V2(200, 30), s, 12, LEFT, s == rp_pov ? C_HOT : C_WHITE); Hit(id, V2(p_x + 8, y), V2(224, 30)); }
	}
	// right: leave, hide, the speeds
	RpPill(Do(PC_RP, "", RC_LEAVE), V2(x1 - 132, by - 17), V2(132, 34), "LEAVE REPLAY", 0); id = Do(PC_RP, "", RC_HIDE); RpButton(id, x1 - 162, by, 16, "icon-chevron-down", 0); Tip(id, "HIDE CONTROLS  (H)"); x = x1 - 192 - 208; Nine(V2(x, by - 17), V2(208, 34), 8, "rr-white", C_BG, 0.7); Nine(V2(x, by - 17), V2(208, 34), 8, "rim-white", C_STRONG, 1);
	for (i = 0; i < 5; i++) { k = stof(Part("0.25|0.5|1|2|4", i)); id = Do(PC_SPEED, "", k); hot = fabs(rp_speed - k) < 0.01; if (hot) Nine(V2(x + 4 + i * 40, by - 13), V2(40, 26), 6, "rr-white", '0.173 0.071 0.063', 1); LabelIn(V2(x + 4 + i * 40, by - 13), V2(40, 26), Part(".25X|.5X|1X|2X|4X", i), 9, 0.05, CENTER, hot ? C_HOT : Hot(id) ? C_WHITE : C_DIM); Hit(id, V2(x + 4 + i * 40, by - 13), V2(40, 26)); }
	// the keys, along the foot
	s = cut_on ? "I~SET START|O~SET END|< >~SEEK|SPACE~NEXT PLAYER|ENTER~SAVE|ESC~STOP CLIPPING" : strcat("SPACE~NEXT PLAYER|TAB~SCORES|< >~SEEK|^ v~SPEED|H~HIDE|ESC~LEAVE", rp_clip ? "" : "|C~CLIP");
	n = Parts(s); w = -22; for (i = 0; i < n; i++) { tokenizebyseparator(Part(s, i), "~"); w += Keycap(0, 0, 20, argv(0), argv(1), 0) + 22; } x = CW / 2 - w / 2; k = PushA(0.75); for (i = 0; i < n; i++) { tokenizebyseparator(Part(s, i), "~"); x += Keycap(x, CH - 16, 20, argv(0), argv(1), 1) + 22; } PopA(k);
	if (cut_on && !cut_card) {
		s = strcat(MinSec(cut_a), "  -  ", MinSec(cut_b)); tf = F_DISP; ttr = 0.02; k = TextW(s, 14); at = LabelW("CLIP", 8.5, 0.3) + 20; w = k + at + 260; x = bound(x0, x0 + tl_w * (cut_a + cut_b) / 2 / len - w / 2, x1 - w); p = V2(x, by - 124); Nine(p, V2(w, 40), 12, "rr-white", C_BG, 1); Nine(p, V2(w, 40), 12, "rim-white", C_ACCENT, 0.7); Hit(Do(A_NONE, "", 0), p, V2(w, 40));
		Nine(p + V2(6, 8), V2(at, 24), 6, "rr-white", C_ACCENT, 1); LabelIn(p + V2(6, 8), V2(at, 24), "CLIP", 8.5, 0.3, CENTER, C_WHITE); tf = F_DISP; ttr = 0.02; TextIn(p + V2(at + 20, 0), V2(k, 40), s, 14, LEFT, C_WHITE); LabelIn(p + V2(at + k + 32, 0), V2(80, 40), strcat(ftos(ceil(cut_b) - floor(cut_a)), " S"), 9, 0.2, LEFT, C_DIM);
		RpPill(Do(PC_RP, "", RC_SAVECARD), p + V2(w - 156, 5), V2(112, 30), "SAVE CLIP", 1); id = Do(PC_RP, "", RC_CUTX); k = HotK(id); Disc(p_x + w - 21, p_y + 20, 13, C_WHITE, 0.118 * k); Cross(p_x + w - 21, p_y + 20, 4.68, 1.6, k > 0.5 ? C_WHITE : C_FG, 1); Hit(id, p + V2(w - 37, 4), V2(32, 32));
	}
	if (cut_card) RpCard();
	else if (RpEnded()) {
		p = V2(CW / 2 - 180, (CH - 120) / 2 - 75); PicT(p - V2(120, 80), V2(600, 310), "glow-white", C_ACCENT, 0.14); Nine(p, V2(360, 150), 14, "rr-white", C_BG, 0.9); Nine(p, V2(360, 150), 14, "rim-white", C_ACCENT, 0.55); LabelC(CW / 2, p_y + 26, "END OF REPLAY", 9, 0.4, C_ACCENT); THead(); TextIn(p + V2(20, 46), V2(320, CapH(18)), Fit(rp_title, 18, 320), 18, CENTER, C_WHITE);
		RpPill(Do(PC_RP, "", RC_AGAIN), p + V2(24, 96), V2(150, 36), "WATCH AGAIN", 1); RpPill(Do(PC_RP, "", RC_LEAVE), p + V2(186, 96), V2(150, 36), "LEAVE", 0);
	}
	PopA(o);
};
void(float d) RpCycle = {
	local float i, n, k;
	n = Parts(rp_names); if (!n) return; k = 0;
	for (i = 0; i < n; i++) if (Part(rp_names, i) == rp_pov) k = i;
	RpTrack(Part(rp_names, Mod(k + d + n, n))); Sound("tick");
};
void(float d) RpStep = {
	local float i, k;
	k = 2; for (i = 0; i < 5; i++) if (fabs(stof(Part("0.25|0.5|1|2|4", i)) - rp_speed) < 0.01) k = i;
	RpSpeed(stof(Part("0.25|0.5|1|2|4", bound(0, k + d, 4))));
};
void() CutOpen = { cut_on = 1; cut_card = 0; cut_prev = 0; if (rp_cur >= 1) CutSet(rp_cur - 10, rp_cur); else CutSet(0, 10); Sound("confirm"); };
void() CutSave = {
	local string b;
	if (cut_st == 1) return;
	if (rp_pov == "" || Fld("clip") == "") { cut_err = rp_pov == "" ? "Pick whose eyes to watch it through." : "Give the clip a title, 80 characters at most."; Sound("back"); return; }
	b = strcat("{\"match_id\":", ftos(rp_match), ",\"start_seconds\":", strcat(ftos(rp_a + floor(cut_a)), ",\"end_seconds\":", ftos(min(rp_a + ceil(cut_b), rp_b)), ",\"perspective\":\""));
	b = strcat(b, Esc(rp_pov), "\",\"title\":\"", strcat(Esc(Fld("clip")), "\",\"is_public\":", cut_pub ? "true" : "false", strcat(",\"show_overlay\":", cut_board ? "true" : "false", "}")));
	cut_st = 1; cut_err = ""; Send("POST", "/api/clips", b, "/api/clips|/api/user/", ""); Sound("confirm");
};
void(float f) RpPress = {
	rp_moved = ui_t; if (f != RC_PREVIEW) cut_prev = 0; if (f != RC_POV) rp_pick = 0;
	if (f == RC_PLAY) { if (RpEnded()) { RpSeek(0); RpSpeed(1); } else if (rp_speed > 0) { rp_back = rp_speed; RpSpeed(0); } else RpSpeed(rp_back ? rp_back : 1); }
	else if (f == RC_BACK) RpSeek(rp_cur - 10); else if (f == RC_FWD) RpSeek(rp_cur + 10); else if (f == RC_TRACK) RpSeek(bound(0, (ui_mouse_x / ui_v - tl_x) / tl_w, 1) * RpLen());
	else if (f == RC_POV) rp_pick = !rp_pick; else if (f == RC_PREV) RpCycle(-1); else if (f == RC_NEXT) RpCycle(1);
	else if (f == RC_HIDE || f == RC_SHOW) { rp_hidden = f == RC_HIDE; rp_hid_t = ui_t; Sound("tick"); } else if (f == RC_LEAVE) RpLeave(); else if (f == RC_AGAIN) { RpSeek(0); RpSpeed(1); }
	else if (f == RC_CLIP) { if (cut_on) { cut_on = 0; Sound("back"); } else CutOpen(); } else if (f == RC_IN || f == RC_OUT) cut_grip = f;
	else if (f == RC_SAVECARD) { cut_card = 1; cut_t0 = ui_t; cut_st = 0; cut_err = ""; cut_pub = 1; cut_board = 1; FldSet("clip", strcat(rp_map, " - ", rp_pov)); FldFocus("clip"); fld_max = 80; Sound("confirm"); }
	else if (f == RC_CUTX) { cut_on = 0; Sound("back"); } else if (f == RC_PUBLIC) { cut_pub = !cut_pub; Sound("tick"); } else if (f == RC_BOARD) { cut_board = !cut_board; Sound("tick"); }
	else if (f == RC_PREVIEW) { RpSeek(cut_a); RpSpeed(1); cut_prev = 1; } else if (f == RC_CANCEL) { cut_card = 0; FldFocus(""); Sound("back"); } else if (f == RC_SAVE) CutSave(); else if (f == RC_DONE) { cut_on = 0; cut_card = 0; FldFocus(""); Sound("confirm"); }
};
float(float key, float chr) ReplayKey = {
	local float r;
	if (rp_st == RP_NONE) return 0;
	if (key == K_MOUSE1) return 0;
	rp_moved = ui_t;
	if (rp_st != RP_ON) { if (key == K_ESC) { if (rp_st == RP_FAIL) { rp_st = RP_NONE; Sound("back"); } else RpLeave(); } return 1; }
	if (cut_card) {      // the title has the keys, wherever was clicked last; saved: ENTER is DONE; on its way: as it was sent
		if (key == K_ESC) { cut_card = 0; FldFocus(""); Sound("back"); } else if (cut_st == 2) { if (key == K_ENTER || key == 172) RpPress(RC_DONE); }
		else if (cut_st != 1) { if (fld_on != "clip") FldFocus("clip"); fld_max = 80; r = FldKey(key, chr); if (r == 2) CutSave(); else if (r) cut_err = ""; }
		return 1;
	}
	if (key >= 65 && key <= 90) key += 32;
	if (cut_on) {
		if (key == 105) { CutSet(rp_cur, rp_cur > cut_b - 1 ? rp_cur + 10 : cut_b); Sound("tick"); return 1; }
		if (key == 111) { CutSet(rp_cur < cut_a + 1 ? rp_cur - 10 : cut_a, rp_cur); Sound("tick"); return 1; }
		if (key == K_ENTER) { RpPress(RC_SAVECARD); return 1; }
		if (key == 99 || key == K_ESC) { RpPress(RC_CUTX); return 1; }
	}
	if (key == 99 && !rp_clip && me_state) CutOpen();
	else if (key == K_ESC) { if (rp_pick) rp_pick = 0; else RpLeave(); }
	else if (key == K_SPACE) RpCycle(1);
	else if (key == K_LEFT) RpSeek(rp_cur - 5); else if (key == K_RIGHT) RpSeek(rp_cur + 5); else if (key == 106) RpSeek(rp_cur - 10); else if (key == 108) RpSeek(rp_cur + 10);
	else if (key == K_UP) RpStep(1); else if (key == K_DOWN) RpStep(-1); else if (key == K_TAB) { rp_scores = 1; localcmd("+showscores\n"); }
	else if (key == 114 || key == 151) { RpSeek(0); if (!rp_speed) RpSpeed(1); } else if (key == 104) RpPress(rp_hidden ? RC_SHOW : RC_HIDE);
	else if (key >= 49 && key <= 56 && key - 49 < Parts(rp_names)) RpTrack(Part(rp_names, key - 49));
	return 1;
};
void(float key) ReplayKeyUp = { if (key == K_TAB && rp_scores) { rp_scores = 0; localcmd("-showscores\n"); } if (key == K_MOUSE1) cut_grip = 0; };

// --- the cards

float cl_n, cl_doc[24], rx_open, rx_x, rx_y, rx_mine, ren_id;
float(float x, float y, string s, float px, vector c, float a) Words = { TBody(); TextAt(V2(x, y), s, px, c); return TextW(s, px) * (a > 0); };
void(float x, float y, float w, float c, float own, float px) ClipByline = {
	local float id;
	local string o, v, u;
	local float m;
	m = J(c, "match"); o = JS(c, "owner"); v = JS(c, "perspective"); u = JS(c, "perspective_user"); Clip(V2(x, y - 6 * W), V2(w, CapH(px) + 12 * W)); own = own != 0;
	if (own) { x += Words(x, y, "by ", px, C_DIM, 1); id = Do(A_PLAYER, o, 0); TBody(); Hit(id, V2(x - 2, y - 5 * W), V2(TextW(o, px) + 4, CapH(px) + 10 * W)); x += Words(x, y, o, px, Hot(id) ? C_HOT : C_ACCENT, 1); }
	if (!own || strtolower(o) != strtolower(v)) { x += Words(x, y, own ? "  -  POV " : "POV ", px, C_DIM, 1); id = u != "" ? Do(A_PLAYER, u, 0) : 0; TBody(); if (id) Hit(id, V2(x - 2, y - 5 * W), V2(TextW(v, px) + 4, CapH(px) + 10 * W)); x += Words(x, y, v, px, (id && Hot(id)) ? C_HOT : C_ACCENT, 1); }
	Words(x, y, strcat("  -  ", JS(m, "mode") == "" ? "?" : ModeUp(JS(m, "mode")), "  -  ", strcat(JS(m, "map") == "" ? "?" : JS(m, "map"), "  -  ", DateLong(On(m, "received_at")))), px, C_DIM, 1); ClipEnd();
};
void(float x, float y, float maxw, float c) ReactBar = {
	local float i, h, w, id, mine, x1, n, hot;
	local string r;
	h = 26 * W; x1 = x + maxw;
	for (i = 0; i < 7; i++) {
		r = Part(rx_ids, i); n = JF(J(c, "reactions"), r); if (n <= 0) continue;
		mine = JS(c, "my_reaction") == r; id = me_state ? Do(PC_RX, strcat(ftos(JF(c, "id")), "|", r), mine) : 0; hot = (id && Hot(id)); TBody(); w = 38 * W + TextW(ftos(n), 11 * W); if (x + w > x1 - h - 6 * W) break;
		Nine(V2(x, y), V2(w, h), h / 2, mine ? "rr-accent-dim" : hot ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1); if (mine) Nine(V2(x, y), V2(w, h), h / 2, "rim-accent", C_WHITE, 0.6);
		Pic(V2(x + 8 * W, y + 5 * W), V2(16 * W, 16 * W), strcat("react/", r), 1); BodyIn(V2(x + 29 * W, y), V2(w, h), ftos(n), 11 * W, LEFT, mine ? C_HOT : hot ? C_WHITE : C_FG2); if (id) Hit(id, V2(x, y), V2(w, h)); x += w + 6 * W;
	}
	if (!me_state) return;
	id = Do(PC_PICK, "", rx_open == JF(c, "id") ? 0 : JF(c, "id")); hot = (Hot(id) || rx_open == JF(c, "id")); w = h + 14 * W; Nine(V2(x, y), V2(w, h), h / 2, hot ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1); Nine(V2(x, y), V2(w, h), h / 2, hot ? "rim-accent" : "rim-border", C_WHITE, hot ? 0.6 : 0.8);
	PicT(V2(x + 7 * W, y + 5.5 * W), V2(15 * W, 15 * W), "icon-smile", hot ? C_HOT : C_DIM, 1); PicT(V2(x + 23 * W, y + 8 * W), V2(10 * W, 10 * W), "icon-plus", hot ? C_HOT : C_DIM, 1); Hit(id, V2(x, y), V2(w, h));
	if (rx_open == JF(c, "id")) { rx_x = x; rx_y = y; rx_mine = -1; for (i = 0; i < 7; i++) if (Part(rx_ids, i) == JS(c, "my_reaction")) rx_mine = i; }
};
void() ReactPicker = {      // over the cards
	local float s, i, id, x, y, d;
	if (!rx_open) return;
	s = 34 * W; Hit(Do(PC_PICK, "x", 0), '0 0 0', V2(CW, CH)); x = min(rx_x, CW - 32 * W - 7 * s); y = rx_y + 34 * W; if (y + s + 16 * W > PB) y = rx_y - 24 * W - s; Drop(V2(x, y), V2(7 * s + 16 * W, s + 16 * W), 18, 0.9); Card(V2(x, y), V2(7 * s + 16 * W, s + 16 * W), '0.094 0.098 0.122', 1);
	for (i = 0; i < 7; i++) { id = Do(PC_RX, strcat(ftos(rx_open), "|", Part(rx_ids, i), "|p"), i == rx_mine); d = s * (0.7 + 0.2 * Hot(id)); if (i == rx_mine) Box(V2(x + 10 * W + i * s, y + 10 * W), V2(s - 4 * W, s - 4 * W), '0.180 0.102 0.090'); PicC(x + 8 * W + (i + 0.5) * s, y + 8 * W + s / 2, d, d, strcat("react/", Part(rx_ids, i)), C_WHITE, 1); Hit(id, V2(x + 8 * W + i * s, y + 8 * W), V2(s, s)); }
};
void(float cx, float cy, float r, float k, float busy) PlayDisc = {
	r = r * (1 + 0.12 * k); PicC(cx, cy, r * 5.2, r * 3.2, "glow-white", C_ACCENT, 0.25 + 0.35 * k); Disc(cx, cy, r, C_ACCENT, 0.92 * (busy ? 0.55 + 0.45 * sin(ui_t * 6) : 1)); PicT(V2(cx - r * 0.36, cy - r * 0.42), V2(r * 0.84, r * 0.84), "icon-play", C_WHITE, 1);
};
float(float c) ClipSlot = { if (cl_n < 24) { cl_doc[cl_n] = c; cl_n++; } return cl_n - 1; };
void(vector p, vector z, float c, float own, float e) ClipCard = {
	local float o, id, th, m, x, w, hot, y, tw, demo, busy, gy;
	local string s;
	m = J(c, "match"); demo = JF(m, "has_demo"); o = PushA(e); p_y += 12 * W * (1 - e); th = z_x * 9 / 16; id = Do(PC_PLAY, "", ClipSlot(c)); hot = Hot(id); busy = ((rp_st == RP_FIND || rp_st == RP_FETCH) && rp_clip == JF(c, "id")); Grow(id, p, z); Box(p, z, hot ? C_BOXHOT : C_BOX);
	s = JS(m, "map"); Pic(p, V2(z_x, th), strcat("mapcard/", HasShot(s) ? s : "_none"), 1); Hit(id, p, z);
	x = p_x + 10 * W; x += Badge(V2(x, p_y + 10 * W), 18 * W, strtoupper(s == "" ? "unknown" : s), C_FG2, "rim-dim") + 5 * W; if (JS(m, "mode") != "") Badge(V2(x, p_y + 10 * W), 18 * W, ModeUp(JS(m, "mode")), C_ACCENT, "rim-accent");
	s = MinSec(JF(c, "end_seconds") - JF(c, "start_seconds")); TBody(); w = TextW(s, 10.5 * W) + 12 * W; Nine(V2(p_x + z_x - 10 * W - w, p_y + 10 * W), V2(w, 18 * W), 4 * W, "rr-ink", C_WHITE, 0.62); BodyIn(V2(p_x + z_x - 10 * W - w, p_y + 10 * W), V2(w, 18 * W), s, 10.5 * W, CENTER, C_FG2);
	if (demo) PlayDisc(p_x + z_x / 2, p_y + th / 2 + 4 * W, 21 * W, hot, busy); else LabelIn(p, V2(z_x, th), "DEMO UNAVAILABLE", 9 * W, 0.3, CENTER, C_DIM);
	s = ftos(JF(c, "views")); TBody(); w = TextW(s, 10.5 * W) + 30 * W; Nine(V2(p_x + z_x - 10 * W - w, p_y + th - 28 * W), V2(w, 18 * W), 4 * W, "rr-ink", C_WHITE, 0.55); PicT(V2(p_x + z_x - 4 * W - w, p_y + th - 25 * W), V2(12 * W, 12 * W), "icon-eye", C_FG2, 1); BodyIn(V2(p_x + z_x + 12 * W - w, p_y + th - 28 * W), V2(w, 18 * W), s, 10.5 * W, LEFT, C_FG2);
	x = p_x + 14 * W; y = p_y + th + 14 * W; tw = z_x - 28 * W;
	if (JS(c, "owner") == me_name) { id = Do(PC_REN, JS(c, "title"), JF(c, "id")); w = LabelW("RENAME", 8.5 * W, 0.2); gy = y + (CapH(14 * W) - CapH(8.5 * W)) / 2; Label(V2(x + tw - w, gy), "RENAME", 8.5 * W, 0.2, Hot(id) ? C_HOT : C_ACCENT); Hit(id, V2(x + tw - w - 6 * W, gy - 7 * W), V2(w + 12 * W, CapH(8.5 * W) + 14 * W)); tw -= w + 12 * W; }
	THead(); TextAt(V2(x, y), Fit(strtoupper(JS(c, "title")), 14 * W, tw), 14 * W, hot ? C_WHITE : C_FG); ClipByline(x, y + 24 * W, tw, c, own, 10.5 * W); ReactBar(x, p_y + z_y - 40 * W, tw - (JF(c, "is_public") ? 0 : 84 * W), c);
	if (!JF(c, "is_public")) { PicT(V2(p_x + z_x - 74 * W, p_y + z_y - 33 * W), V2(12 * W, 12 * W), "icon-lock", C_DIM, 1); Label(V2(p_x + z_x - 58 * W, p_y + z_y - 26 * W - CapH(8 * W) / 2), "PRIVATE", 8 * W, 0.2, C_DIM); }
	GrowEnd(); PopA(o);
};
float(float i) ClipsIn = { return Stagger(ViewT() - 0.12, min(i, 12), 0.05, 0.6); };      // the page's: a moment after it
float(float x, float y, float w, float a, float first, float own) ClipGrid = {
	local float i, n, cw, ch, k, gy;
	n = JLen(a); cw = (w - 42 * W) / 4; ch = cw * 9 / 16 + 118 * W; k = 0;
	for (i = first; i < n; i++) { gy = y + floor(k / 4) * (ch + 14 * W); if (gy < CH && gy + ch > BAR_H - 40) ClipCard(V2(x + Mod(k, 4) * (cw + 14 * W), gy), V2(cw, ch), JAt(a, i), own, own ? ClipsIn(k) : ViewIn(1 + min(k, 12), 0.05, 0.6)); k++; }
	return y + ceil(k / 4) * (ch + 14 * W) - (k ? 14 * W : 0);
};
float(string who) ClipsOf = {      // a player's clips, asked for; how many (the tab's count)
	local float s, a;
	s = Get(strcat("/api/user/", uri_escape(who), "/clips?limit=100&offset=0"), 45); a = J(D(s), "items"); pf_clips = J(D(s), "total") ? JF(D(s), "total") : JLen(a); return s;
};
float(float x, float y, float w, string who) ClipsTab = {
	local float s, a;
	s = ClipsOf(who); a = J(D(s), "items"); cl_n = 0;
	if (!D(s)) { Fetching(V2(x, y), V2(w, FETCH), s, "CLIPS"); return y + FETCH; }
	if (!JLen(a)) { s = PushA(ViewIn(1, 0, 0.6)); EmptyPanel(V2(x, y), V2(w, 180 * W), "NO SAVED CLIPS YET", "Clips cut from your matches show up here.", 0, ""); PopA(s); return y + 180 * W; }
	y = ClipGrid(x, y, w, a, 0, 0); ReactPicker(); return y;
};
void(vector p, vector z, float c, float e) ClipHero = {
	local float o, id, id2, aw, ah, x, w, y, i, m, busy, rx, hot;
	local string s;
	m = J(c, "match"); o = PushA(e); p_y += 14 * W * (1 - e); id = Do(PC_PLAY, "", ClipSlot(c)); id2 = Do(PC_PLAY, "", cl_n - 1); busy = ((rp_st == RP_FIND || rp_st == RP_FETCH) && rp_clip == JF(c, "id")); ah = z_y - 28 * W; aw = ah * 16 / 9; hot = (Hot(id) || Hot(id2)); GrowK(hot, p, z); Nine(p, z, 14 * W, "rr-surface-grad", C_WHITE, 1); PicT(p + V2(aw * 0.6, -z_y * 0.6), V2(z_x - aw * 0.4, z_y * 2), "glow-white", C_ACCENT, 0.16 + 0.12 * hot);
	MapShot(p + V2(14 * W, 14 * W), V2(aw, ah), JS(m, "map"), 8 * W); Nine(p + V2(14 * W, 14 * W), V2(aw, ah), 8 * W, "rim-strong", C_WHITE, 0.8); Nine(p, z, 14 * W, "rim-border", C_WHITE, 1); Hit(id, p + V2(14 * W, 14 * W), V2(aw, ah)); if (JF(m, "has_demo")) PlayDisc(p_x + 14 * W + aw / 2, p_y + z_y / 2, 34 * W, hot, busy);
	x = p_x + 28 * W; x += Badge(V2(x, p_y + 28 * W), 18 * W, JS(m, "map") == "" ? "UNKNOWN" : strtoupper(JS(m, "map")), C_FG2, "rim-dim") + 5 * W; if (JS(m, "mode") != "") Badge(V2(x, p_y + 28 * W), 18 * W, ModeUp(JS(m, "mode")), C_ACCENT, "rim-accent");
	x = p_x + 46 * W + aw; w = p_x + z_x - x - 28 * W; Label(V2(x, p_y + 40 * W), Part("LATEST CLIP|MOST WATCHED|MOST REACTED", Opt("csort")), 9 * W, 0.45, C_ACCENT);
	Clip(V2(x, p_y + 58 * W), V2(w, 84 * W)); THead(); Para_(V2(x, p_y + 62 * W), strtoupper(JS(c, "title")), 30 * W, w, 36 * W, C_WHITE, 1); ClipEnd(); y = p_y + z_y - 156 * W; ClipByline(x, y, w, c, 1, 12 * W); y += 36 * W;
	for (i = 0; i < 3; i++) { if (i) Fill(V2(x + (i * 110 - 16) * W, y), V2(1, 36 * W), C_WHITE, 0.086); s = i == 0 ? MinSec(JF(c, "end_seconds") - JF(c, "start_seconds")) : i == 1 ? ftos(JF(c, "views")) : "0"; if (i == 2) { rx = 0; for (m = 0; m < 7; m++) rx += JF(J(c, "reactions"), Part(rx_ids, m)); s = ftos(rx); } tf = F_DISP; ttr = 0.02; TextAt(V2(x + i * 110 * W, y), s, 20 * W, C_WHITE); Label(V2(x + i * 110 * W, y + CapH(20 * W) + 9 * W), Part("LENGTH|VIEWS|REACTIONS", i), 8 * W, 0.3, C_DIM); }
	y = p_y + z_y - 72 * W; rx = x; if (JF(J(c, "match"), "has_demo")) { Button(id2, V2(x, y), V2(190 * W, 42 * W), BTN_PRIMARY, busy ? "LOADING..." : "WATCH REPLAY"); rx = x + 208 * W; } ReactBar(rx, y + 8 * W, x + w - rx, c); GrowEnd(); PopA(o);
};
string() ClipsPath = { local float m; m = pg_tab[SCR_CLIPS]; return strcat("/api/clips?limit=40&offset=0&sort=", Part("new|top|reactions", Opt("csort")), m ? strcat("&mode=", ModeId(m - 1)) : ""); };
void() ClipsPage = {
	local float x, w, y, y0, s, a, m, e, o, tot;
	x = Margin(); w = CW - 2 * x; y0 = SUB_END + 22 * W - sc_pos; m = pg_tab[SCR_CLIPS]; cl_n = 0;
	s = Get(ClipsPath(), 45); a = J(D(s), "items"); tot = JF(D(s), "total");
	o = PushA(HeadIn_(0, 0, 0.6)); SectionTitle(V2(x, y0), V2(w - 264 * W, SEC), m ? strcat(ModeLabel(m - 1), " CLIPS") : "ALL CLIPS", D(s) ? strcat(ftos(tot), "  -  CUT FROM MATCH DEMOS") : ""); PopA(o); y = y0 + SEC + 20 * W;
	if (!JLen(a)) { o = PushA(ClipsIn(0)); if (!D(s)) Fetching(V2(x, y), V2(w, 280 * W), s, "CLIPS"); else EmptyPanel(V2(x, y), V2(w, (m ? 260 : 180) * W), m ? strcat("NO ", ModeLabel(m - 1), " CLIPS YET") : "NO CLIPS YET", "Clips cut from match demos show up here.", m ? Do(PC_ALL, "", 0) : 0, "ALL CLIPS"); PopA(o); y += 300 * W; }
	else {
		ClipHero(V2(x, y), V2(w, 330 * W), JAt(a, 0), ClipsIn(0)); y += 364 * W;
		if (JLen(a) > 1) { e = PushA(ClipsIn(1)); SectionTitle(V2(x, y), V2(w, SEC), "MORE CLIPS", ftos(tot - 1)); PopA(e); y = ClipGrid(x, y + SEC + 10 * W, w, a, 1, 1); }
		ReactPicker();
	}
	ScrollEnd(y + 20 * W); o = PushA(HeadIn_(0, 0, 0.6)); Dropdown("csort", V2(x + w - 240 * W, y0), V2(240 * W, SEC), "NEWEST|MOST WATCHED|MOST REACTIONS", Opt("csort"), 0); PopA(o);
};
void(float k) RenameBox = {      // your own clip's title
	DlgBtn(Do(PC_RENOK, "", 0), BTN_PRIMARY, "RENAME"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "CANCEL"); DialogBegin(560 * W, 40 * W, "CLIP", "RENAME", C_ACCENT, k); Field("rename", dg_p, V2(dg_z_x, 40 * W), "CLIP TITLE"); DialogEnd();
};
void() RenameSend = { if (ren_id && Fld("rename") != "") Send("PATCH", strcat("/api/clips/", ftos(ren_id)), strcat("{\"title\":\"", Esc(Fld("rename")), "\"}"), "/api/clips|/api/user/", "Clip renamed"); ren_id = 0; over = ""; FldFocus(""); Sound("confirm"); };
float(float k, string s, float f) ClipsPress = {
	local float c, m;
	if (k == PC_PLAY) { c = cl_doc[f]; m = J(c, "match"); if (JF(m, "has_demo")) ReplayPlay(JF(c, "id"), JF(m, "id"), JS(c, "title"), JS(m, "map"), JS(m, "mode"), JS(c, "perspective"), JF(c, "start_seconds"), JF(c, "end_seconds")); }
	else if (k == PC_RX) { tokenizebyseparator(s, "|"); if (f) Send("DELETE", strcat("/api/clips/", argv(0), "/reaction"), "null", "/api/clips|/api/user/", ""); else Send("PUT", strcat("/api/clips/", argv(0), "/reaction"), strcat("{\"emoji\":\"", argv(1), "\"}"), "/api/clips|/api/user/", ""); rx_open = 0; Sound(argv(2) == "p" ? "confirm" : "tick"); }
	else if (k == PC_PICK) { rx_open = f; if (s == "") Sound("tick"); }
	else if (k == PC_REN) { ren_id = f; FldSet("rename", s); FldFocus("rename"); fld_max = 80; over = "rename"; over_t0 = ui_t; Sound("tick"); }
	else if (k == PC_RENOK) RenameSend();
	else if (k == PC_ALL) { pg_tab[SCR_CLIPS] = 0; ViewNew(); Sound("tick"); }
	else if (k == PC_HO) { if (f) ReplayPlay(rp_clip, rp_match, rp_title, rp_map, rp_mode, rp_pov, rp_a, rp_b); else { rp_st = RP_NONE; Sound("back"); } }
	else if (k == PC_RP) RpPress(f);
	else if (k == PC_TRACK) { RpTrack(s); rp_pick = 0; Sound("tick"); }
	else if (k == PC_SPEED) { RpSpeed(f); rp_moved = ui_t; }
	else return 0;
	return 1;
};
