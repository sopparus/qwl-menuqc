// Over the game: KTX's warmup and its countdown, drawn in place of its centre print. A KTX that knows this menu (userinfo qwl 2)
// says them to it alone, in its serverinfo (qwl_count), and prints nothing; else the server's client QC (csqc/match.qc) may keep
// the print back and say it here (qwl_cprint). A server with neither: KTX's own print, nothing here.
// After the client's screen/qwl_count_hud.c.

string cp_was; float cp_at;                                  // as it last said, and when
float  ch_left, ch_t0, ch_begun, ch_mock, ch_last;           // the second showing (0 none), since when, the countdown's start
float  wh_total, wh_ready, wh_secs, wh_t0, wh_mock, wh_mine; // the warmup's
void(vector p, string s, float px, float track, vector c) HudText = {      // over a game: its dark copy under it
	local float o; TLabel(track); o = PushA(SHADE); TextAt(p + V2(1, 1), s, px, C_BLACK); PopA(o); TLabel(track); TextAt(p, s, px, c);
};
void() CountThink = {
	local string s; local float n, was, up;
	was = ch_left; up = wh_total;
	if (ch_mock) { n = 15 - floor(ui_t - ch_mock); if (n < 1) { n = 0; ch_mock = 0; } if (n && n != ch_left) { ch_t0 = ch_mock + 15 - n; } ch_left = n; if (n && !was) { ch_begun = ui_t; Sound("braam"); } if (n && n != was && n < 4) Sound(strcat("start_", ftos(n))); wh_total = 0; return; }
	if (wh_mock) { wh_total = 4; wh_ready = 2 + wh_mine; wh_secs = 300 - floor(ui_t - wh_mock); if (!up) wh_t0 = ui_t; return; }
	s = clientstate() == 2 ? SvKey("qwl_count") : ""; if (s == "") s = cvar_string("qwl_cprint");
	if (s != cp_was) {
		cp_was = s; cp_at = ui_t; tokenize(s);
		if (argv(0) == "c") { ch_left = stof(argv(1)); ch_t0 = ui_t; wh_total = 0; if (!was || ch_left > was) { ch_begun = ui_t; Sound("braam"); } if (ch_left < 4) Sound(strcat("start_", ftos(ch_left))); }
		else if (argv(0) == "w") { wh_ready = stof(argv(1)); wh_total = stof(argv(2)); wh_secs = stof(argv(3)); ch_left = 0; if (!up) wh_t0 = ui_t; }
		else ch_left = wh_total = 0;      // (cleared: the match has begun, or it was stopped)
	}
	if (ch_left && (ui_t - cp_at > 1.25 || clientstate() != 2)) ch_left = 0;
	if (wh_total && (ui_t - cp_at > 1.5 || clientstate() != 2)) wh_total = 0;
};
void() CountDraw = {
	local float t, k, land, in, a, grow, cx, y, o, e, cap, c, rw, x, px, w, top; local string s;
	cx = CW / 2; t = ui_t - ch_begun; k = Clamp01((ui_t - ch_t0) / 0.85); land = Clamp01((ui_t - ch_t0) / 0.18); in = Clamp01((t - 0.42) / 0.4);
	a = ch_left <= 3 ? 1 - k * k : 1; grow = ch_left <= 3 ? 0.8 * OutCubic(k) : 0.08 * (1 - OutCubic(land)); if (in < 1) grow = 0.7 * (1 - OutBack(in));
	y = CH * 0.25; top = y + CapH(13 * W) + 16 * W + CapH(28 * W) + 48 * W; px = 96 * W * (1 + grow); s = ftos(ch_left); w = HeadW(s, px);
	o = PushA(in < 1 ? OutCubic(in) : a * (ch_left <= 3 ? 1 : 0.6 + 0.4 * land)); x = top + CapH(96 * W) / 2 - CapH(px) / 2;
	if (in > 0) { tf = F_DISP; ttr = 0; k = PushA(SHADE); TextAt(V2(cx - w / 2 + 1, x + 1), s, px, C_BLACK); PopA(k); tf = F_DISP; ttr = 0; TextAt(V2(cx - w / 2, x), s, px, C_ACCENT); } PopA(o);
	o = PushA(ch_left == 1 ? a : 1); e = OutCubic(Clamp01(t / 0.45)); cap = CapH(13 * W); c = cap * 1.5; rw = c + cap + LabelW("ALL PLAYERS READY", 13 * W, 0.34); x = cx - rw / 2 - 120 * W * (1 - e);
	k = PushA(e); grow = OutBack(Clamp01((t - 0.12) / 0.3)); if (grow > 0) PicC(x + c / 2, y + cap / 2, c * grow, c * grow, "icon-check", C_WIN, 1); HudText(V2(x + c + cap, y), "ALL PLAYERS READY", 13 * W, 0.34, C_WIN); PopA(k);
	e = OutCubic(Clamp01((t - 0.14) / 0.45)); k = PushA(e); HudText(V2(cx - LabelW("MATCH STARTS IN", 28 * W, 0.22) / 2 - 120 * W * (1 - e), y + cap + 16 * W), "MATCH STARTS IN", 28 * W, 0.22, C_WHITE); PopA(k); PopA(o);
};
float  wk_at, wk_key;                                        // the key bound to ready, looked up now and then
void() WarmDraw = {
	local float o, y, cx, w, x, cap, i, n, mid, pw, kw, ready; local string a, b, s, c;
	if (ui_t - wk_at > 2 || !wk_at) { wk_at = ui_t; wk_key = KeyFor("ready"); }
	o = PushA(OutCubic(Clamp01((ui_t - wh_t0) / 0.45))); cx = CW / 2; y = CH * 0.11; ready = wh_mock ? wh_mine : (rc_ready || wh_ready == wh_total); HudText(V2(cx - LabelW("WARMUP", 13 * W, 0.34) / 2, y), "WARMUP", 13 * W, 0.34, C_ACCENT); y += CapH(13 * W) + 14 * W; cap = CapH(30 * W);
	if (ready) { w = cap * 1.95 + LabelW("YOU'RE READY", 30 * W, 0.12); x = cx - w / 2; PicC(x + cap * 0.75, y + cap / 2, cap * 1.5, cap * 1.5, "icon-check", C_WIN, 1); HudText(V2(x + cap * 1.95, y), "YOU'RE READY", 30 * W, 0.12, C_WIN); y += cap; }
	else {
		a = wk_key >= 0 ? "PRESS" : "TYPE"; b = wk_key >= 0 ? "TO READY UP" : "IN THE CONSOLE"; s = wk_key >= 0 ? strtoupper(keynumtostring(wk_key)) : "READY"; kw = Keycap(0, 0, cap * 1.35, s, "", 0); w = LabelW(a, 30 * W, 0.12) + LabelW(b, 30 * W, 0.12) + kw + cap * 0.9; x = cx - w / 2;
		HudText(V2(x, y), a, 30 * W, 0.12, C_WHITE); x += LabelW(a, 30 * W, 0.12) + cap * 0.45; Keycap(x, y + cap / 2, cap * 1.35, s, "", 1); HudText(V2(x + kw + cap * 0.45, y), b, 30 * W, 0.12, C_WHITE); y += cap * 1.175;
		if (wk_key >= 0) { TBody(); w = TextW("or type ready in the console", 13 * W); x = cx - w / 2; y += 12 * W; i = PushA(SHADE); BodyIn(V2(x + 1, y + 1), V2(w + 9, CapH(13 * W)), "or type ready in the console", 13 * W, LEFT, C_BLACK); PopA(i); TBody(); TextAt(V2(x, y), "or type ", 13 * W, C_FG2); n = TextW("or type_", 13 * W); TextAt(V2(x + TextW("or type ", 13 * W), y), "ready", 13 * W, C_WHITE); TextAt(V2(x + TextW("or type ready ", 13 * W), y), "in the console", 13 * W, C_FG2); y += CapH(13 * W); }
	}
	y += 18 * W; n = wh_total <= 16 ? wh_total : 0; s = strcat(ftos(wh_ready), " / ", ftos(wh_total), " READY"); c = strcat(ftos(floor(wh_secs / 60)), ":", Two(Mod(wh_secs, 60))); mid = y + CapH(24 * W) / 2;
	pw = n ? n * 13 * W + (n - 1) * 6 * W + 18 * W : 0; w = pw + LabelW(s, 15 * W, 0.2) + 36 * W + LabelW("STARTS IN", 15 * W, 0.2) + 6 * W + HeadW(c, 24 * W); x = cx - w / 2;
	for (i = 0; i < n; i++) { PicT(V2(x, mid - 6.5 * W), V2(13 * W, 13 * W), i < wh_ready ? "diamond" : "diamond-ring", i < wh_ready ? C_WIN : C_FG2, 1); x += 19 * W; } if (n) x += 12 * W;
	y = mid - CapH(15 * W) / 2; HudText(V2(x, y), s, 15 * W, 0.2, C_FG2); x += LabelW(s, 15 * W, 0.2) + 36 * W; HudText(V2(x, y), "STARTS IN", 15 * W, 0.2, C_FG2); x += LabelW("STARTS IN", 15 * W, 0.2) + 6 * W;
	tf = F_DISP; ttr = 0; i = PushA(SHADE); TextAt(V2(x + 1, mid - CapH(24 * W) / 2 + 1), c, 24 * W, C_BLACK); PopA(i); tf = F_DISP; ttr = 0; TextAt(V2(x, mid - CapH(24 * W) / 2), c, 24 * W, C_ACCENT); PopA(o);
};
// Who's ready, by name: qwl_ready, told with the warmup's count: their accounts ("-" none). Your side left of the warmup's words, theirs right of them.
float rn_t0, rn_seen; string rn_was;
float(string s, float id) Listed = { return strstrofs(strcat(" ", s, " "), strcat(" ", ftos(id), " ")) >= 0; };
void() ReadyNames = {
	local string s, n; local float i, x, y, w, l, on, o, k;
	if (wh_mock) s = ""; else { if (mocked || q_state != Q_INGAME || !OnServer()) return; s = SvKey("qwl_ready"); if (s == "") return; if (s != rn_was) { rn_was = s; rc_ready = Listed(s, me_id); } }
	if (ui_t - rn_seen > 0.5) rn_t0 = ui_t; rn_seen = ui_t; o = PushA(OutCubic(Clamp01((ui_t - rn_t0) / 0.45)));
	w = min(220 * W, CW / 2 - 360 * W);
	for (i = 0; i < pl_n; i++) {
		l = i < pl_us; y = CH * 0.11 + (l ? i : i - pl_us) * 32 * W; x = CW / 2 + (l ? -320 : 320) * W; on = wh_mock ? i < wh_ready : Listed(s, pl_id[i]);
		PicC(x, y + CapH(19 * W) / 2, (on ? 24 : 16) * W, (on ? 24 : 16) * W, on ? "icon-check" : "diamond-ring", on ? C_WIN : C_FG2, 1);
		TBody(); n = Fit(pl_name[i], 19 * W, w); x += l ? -24 * W - TextW(n, 19 * W) : 24 * W;
		k = PushA(SHADE); TextAt(V2(x + 1, y + 1), n, 19 * W, C_BLACK); PopA(k); TBody(); TextAt(V2(x, y), n, 19 * W, on ? C_WHITE : C_FG2);
	}
	PopA(o);
};
// Found while you're out on some other server: over the game and never missed, but the keys stay yours. A ready check let go counts against you. ESC has the
// menu's own up, ENTER there says ready. The middle's left free: you may have a fight to get out of.
float fh_clock;
void() FoundHud = {
	local float left, u, o, y, w, x, kw, cap, m, mid; local string s; local vector c;
	if (q_state != Q_FOUND || mocked) { fh_clock = 0; return; }
	left = ceil(ReadyLeft()); u = left <= 10; m = (left == 45 || left == 30 || left == 20);
	if (left != fh_clock) { if (fh_clock && left > 0) { if (u) Sound("clock"); else if (m) Sound("ready"); } fh_clock = left; }
	o = PushA(OutCubic(Clamp01(StateAge() / 0.25))); x = 0.5 + 0.5 * cos(StateAge() * PI2 * (u ? 2 : 1)); c = Mix(C_ACCENT, C_WHITE, 0.35 * x);
	w = u ? 0.1 * x : 0; w = max(w, 0.5 * (1 - Clamp01(StateAge() / 0.9))); if (w > 0.005) Fill('0 0 0', V2(CW, CH), C_ACCENT, w);      // (the whole screen as it comes, and with each of the last seconds)
	w = 16 + 12 * x; Fill('0 0 0', V2(CW, w), c, 0.55 + 0.45 * x); Fill(V2(0, CH - w), V2(CW, w), c, 0.55 + 0.45 * x); Fill(V2(0, w), V2(w, CH - 2 * w), c, 0.55 + 0.45 * x); Fill(V2(CW - w, w), V2(w, CH - 2 * w), c, 0.55 + 0.45 * x);
	y = 46; Fill(V2(0, y), V2(CW, 236), C_BG, 0.92); Fill(V2(0, y - 3), V2(CW, 3), c, 1);
	Fill(V2(0, y + 236), V2(CW, 5), C_S3, 1); Fill(V2(0, y + 236), V2(CW * Clamp01(ReadyLeft() / max(1, t_ready_win)), 5), c, 1);
	mid = CW / 2; LabelIn(V2(0, y + 24), V2(CW, CapH(18)), MatchName(), 18, 0.35, CENTER, C_FG2);
	s = ftos(left); THead(); w = HeadW("MATCH FOUND", 96) + 44 + HeadW("60", 128); x = mid - w / 2;
	HeadIn(V2(x, y + 58), V2(w, CapH(128)), "MATCH FOUND", 96, LEFT, C_WHITE); HeadIn(V2(x + w - 220, y + 58), V2(220, CapH(128)), s, 128, RIGHT, c);
	cap = CapH(36); s = "TO READY UP"; kw = Keycap(0, 0, cap * 1.5, "ESC", "", 0); w = LabelW("PRESS", 36, 0.12) + LabelW(s, 36, 0.12) + kw + cap; x = mid - w / 2; y += 182;
	HudText(V2(x, y), "PRESS", 36, 0.12, C_WHITE); x += LabelW("PRESS", 36, 0.12) + cap * 0.5; Keycap(x, y + cap / 2, cap * 1.5, "ESC", "", 1); HudText(V2(x + kw + cap * 0.5, y), s, 36, 0.12, C_WHITE);
	PopA(o);
};
// The orb's badge, orb mode on: lit when it's ready (popping as it comes so), dark once it's thrown, ringed by what's left of a stuck one's life; its key under it.
// KTX says how it stands on every change, in serverinfo as above (qwl_orb: ready in, cooldown, 0 none 1 flying 2 stuck, its left, its life, the time told; "off").
// After the client's engine/qwl_orb_hud.c: its place and size in the HUD's units, from the right edge and up from the foot, over the classic bar's weapons.
string ob_was; float ob_at, ob_in, ob_out, ob_left, ob_life, ob_lit, ob_lit_at, ob_key, ob_key_at;
void() ObInit = { registercvar("hud_orb_pos_x", "0", 0); registercvar("hud_orb_pos_y", "-208", 0); registercvar("hud_orb_scale", "1", 0); };
void(float cx, float cy, float d, float k, float a) ObRing = { SubPic(V2(cx - d / 2, cy - d / 2), V2(d, d), "orb-ring", V2(Mod(k, 8) / 8, floor(k / 8) / 4), V2(0.125, 0.25), C_WHITE, a); };
void() OrbHud = {
	local string s; local float u, d, w, h, x, y, k, t, on;
	s = (clientstate() == 2 && !isdemo()) ? SvKey("qwl_orb") : ""; if (s != ob_was) { ob_was = s; ob_at = ui_t; tokenize(s); ob_in = stof(argv(0)); ob_out = stof(argv(2)); ob_left = stof(argv(3)); ob_life = stof(argv(4)); }
	if (s == "" || substring(s, 0, 3) == "off") { ob_lit = 0; return; }
	t = ui_t - ob_at; on = (!ob_out && ob_in <= t); if (on && !ob_lit) ob_lit_at = ui_t; ob_lit = on; if (ui_t - ob_key_at > 2 || !ob_key_at) { ob_key_at = ui_t; ob_key = KeyFor("cmd orb"); }
	u = bound(0.1, cvar("hud_orb_scale"), 8) / ui_v; d = 24 * u; s = ob_key >= 0 ? strtoupper(keynumtostring(ob_key)) : "UNBOUND"; w = LabelW(s, 5 * u, 0.05) + 3 * u; h = d * 0.89 + 5.6 * u;
	x = bound(0, CW - max(d, w) + cvar("hud_orb_pos_x") / ui_v, CW - max(d, w)) + max(d, w) / 2; y = bound(0, CH - h + cvar("hud_orb_pos_y") / ui_v, CH - h); k = y + d / 2;
	if (!on) { if (ob_out == 2 && ob_life > 0 && ob_left > t) ObRing(x, k, d, ceil((ob_left - t) / ob_life * 32) - 1, 1); SubPic(V2(x - d / 2, y), V2(d, d), "orb-hud", '0.5 0 0', '0.5 1 0', C_WHITE, 1); }
	else {
		t = 1 - Clamp01((ui_t - ob_lit_at) / 0.6); t = t * t; if (t > 0) ObRing(x, k, d * (1 + 0.6 * (1 - t)), 31, t);
		t = d * (1 + 0.2 * t); SubPic(V2(x - t / 2, k - t / 2), V2(t, t), "orb-hud", '0 0 0', '0.5 1 0', C_WHITE, 1);
	}
	y += d * 0.89; Fill(V2(x - w / 2, y), V2(w, 5.6 * u), C_S3, 1); LabelIn(V2(x - w / 2, y), V2(w, 5.6 * u), s, 5 * u, 0.05, CENTER, ob_key >= 0 ? '0.847 0.847 0.871' : C_LOSS);
};
void() CountHud = { CountThink(); if (ch_left) CountDraw(); else if (wh_total) { WarmDraw(); ReadyNames(); } };
