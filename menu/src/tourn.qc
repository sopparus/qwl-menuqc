// TOURNAMENTS: the circuit, and one tournament (INFORMATION, STANDINGS, FIXTURES, PLAYOFFS,
// STATISTICS, TEAMS) with its challenges. After qwl_page_tourn*.c.

const float TP_DIV = 150; const float TP_SDIV = 151; const float TP_ROUND = 152; const float TP_REGION = 153;
const float TP_DIVCARD = 154;
const float TP_CHAL = 155;             // CHALLENGE (s: fixture|them)...
const float TP_ANS = 156;              // ...answered (s: its path, f: 1 yes)...
const float TP_SEND = 157;             // ...sent
const float TP_STAND = 158;
const float TP_OFF = 159;              // CANCEL MATCH (s: path|them|when)
const float FIX_H = 112; const float FIX_GAP = 14;

float  ev_s, ev_d, ev_fs, ev_f, ev_n, ev_my, ev_on, ev_po, ev_div, ev_sdiv, ev_round, ev_tab, ev_fold, tr_region, tc_fix;
string ev_slug, tc_vs;

float(string s) TourOn = { return s == "active" || s == "group_stage" || s == "playoffs" || s == "in_progress"; };
float(string s) FixDone = { return s == "completed" || s == "finished" || s == "forfeit"; };
vector(string slug) TourHue = {      // djb2, its 32 bits in two halves
	local float hi, lo, c, i;
	hi = 0; lo = 5381;
	for (i = 0; i < strlen(slug); i++) { lo = lo * 33 + str2chr(slug, i); c = floor(lo / 65536); lo -= c * 65536; hi = Mod(hi * 33 + c, 65536); }
	i = Mod(hi * 4 + lo, 6);
	return i == 0 ? '1 0.290 0.149' : i == 1 ? '0.231 0.663 1' : i == 2 ? '0.216 0.839 0.478' : i == 3 ? '0.659 0.333 0.969' : i == 4 ? '0.961 0.698 0.102' : '0.878 0.141 0.369';
};
string(string id) RegionName = { local float i; for (i = 0; i < Parts(continent_ids); i++) if (Part(continent_ids, i) == id) return Part(continents, i); return strtoupper(id); };
string(float t) TourWhat = { return strcat(strcat(ModeUp(JS(t, "mode")), "   -   ", RegionName(JS(t, "region")), "   -   "), ftos(JF(t, "team_count")), " TEAMS   -   BO", ftos(max(1, JF(t, "bestof_group"))), " / BO", ftos(max(1, JF(t, "bestof_playoff")))); };
string(float t) TourDates = {
	local string a, b;
	a = On(t, "starts_at"); b = On(t, "ends_at");
	if (a == "") return "DATES TO BE SET";
	if (b == "") return strcat("FROM ", DDate(a), ", ", substring(a, 0, 4));
	return strcat(DDate(a), " - ", DDate(b), ", ", substring(b, 0, 4));
};
string tc_says;
float(float slot, float t) TourCountsTo = {      // seconds left to what's next, 0 none; tc_says what
	local string s;
	s = JS(t, "status"); tc_says = "";
	if (TourOn(s)) { tc_says = "TOURNAMENT ENDS IN"; return On(t, "ends_at") == "" ? 0 : max(0, SecsIn(slot, t, "ends_at")); }
	if (s != "signup") return 0;
	if (On(t, "signup_closes_at") != "") { tc_says = "SIGNUP CLOSES IN"; return max(0, SecsIn(slot, t, "signup_closes_at")); }
	tc_says = "STARTS IN"; return On(t, "starts_at") == "" ? 0 : max(0, SecsIn(slot, t, "starts_at"));
};
string(string s) StatusSay = { return TourOn(s) ? "IN PROGRESS" : s == "signup" ? "SIGNUP OPEN" : s == "completed" ? "COMPLETED" : strtoupper(strreplace("_", " ", s)); };
float(float h, string s) StatusW = { return LabelW(StatusSay(s), h * 0.42, 0.25) + h * 1.6; };
float(vector p, float h, string s) StatusPill = {
	local float w; local vector c;
	c = TourOn(s) ? C_WIN : s == "signup" ? C_GOLD : C_DIM; w = StatusW(h, s);
	Nine(p, V2(w, h), h / 2, "rr-ink", C_WHITE, 0.75); Nine(p, V2(w, h), h / 2, "rim-white", c, 0.45);
	Disc(p_x + h * 0.55, p_y + h / 2, h * 0.14, c, TourOn(s) ? 0.55 + 0.45 * PulseK() : 1);
	LabelIn(p + V2(h * 0.9, 0), V2(w, h), StatusSay(s), h * 0.42, 0.25, LEFT, c);
	return w;
};

// --- the key art, the name's lockup, the countdown

void(float top, float h, vector hue, float e) TourBand = {
	local float sc, px, py;
	px = (ui_mouse_x / ui_v / CW - 0.5) * -26 * W; py = (ui_mouse_y / ui_v / CH - 0.5) * -10 * W;
	sc = max(CW / 1920, h / 860) * 1.06 * (1 + 0.07 * (1 - e));
	PicC(CW / 2 + px, top + h / 2 + py, 1920 * sc, 860 * sc, "tourn/stage-color", C_WHITE, e);
	PicT(V2(CW * 0.15, top - h * 0.3), V2(CW * 0.7, h * 1.2), "glow-white", hue, 0.10 * e);
};
string lk_1, lk_2, lk_n; float lk_tint;      // its first words in its colour
float(string w) LockMark = { return w == "-" || w == "|"; };
void(string name) LockSplit = {
	local float n, i, cut; local string u, w;
	u = strtoupper(name); n = tokenizebyseparator(u, " "); lk_1 = ""; lk_2 = ""; lk_n = ""; cut = n >= 3 ? n - 2 : n == 2 ? 1 : 0;
	for (i = 0; i < n; i++) {
		w = argv(i); if (w == "" || ((i == cut - 1 || i == cut) && LockMark(w))) continue;
		if (i < cut) lk_1 = lk_1 == "" ? w : strcat(lk_1, " ", w); else lk_2 = lk_2 == "" ? w : strcat(lk_2, " ", w);
	}
	if (n) { w = argv(n - 1); i = str2chr(w, 0); if (i >= 48 && i <= 57 && strlen(w) < 3) lk_n = Two(stof(w)); }
};
float(vector p, float w, string name, vector hue, float big, float t, float mid) Lockup = {      // where it ends
	local float stamp, kick, o, y, cap, fl;
	local vector g, z;
	stamp = OutQuint(Clamp01((t - 0.25) / 0.45)); kick = Clamp01((t - 0.15) / 0.4); LockSplit(name); y = p_y; z = V2(w, 0);
	if (lk_n != "") { THead(); o = PushA(18 * stamp / 255); TextIn(V2(mid ? p_x : p_x - big * 0.2, y - big * 0.9), V2(w, CapH(big * 3.2)), lk_n, big * 3.2, mid ? CENTER : LEFT, hue); PopA(o); }
	if (lk_1 != "") { o = PushA(kick); LabelIn(V2(p_x, y), V2(w, CapH(big * 0.3)), lk_1, big * 0.3, 0.55, mid ? CENTER : LEFT, lk_tint ? hue : C_FG2); PopA(o); y += CapH(big * 0.3) + big * 0.32; }
	o = PushA(stamp); fl = (stamp > 0 && stamp < 1) ? 1 - stamp : 0; cap = CapH(big);
	g = V2(mid ? p_x + w / 2 - big * 6 : p_x - big, y - big * 0.8); PicT(g, V2(big * (mid ? 12 : 9), cap + big * 1.6), "glow-white", hue, 0.10 + 0.35 * fl);
	THead(); TextIn(V2(p_x, y - 14 * W * (1 - stamp)), V2(w, cap), lk_2, big, mid ? CENTER : LEFT, C_WHITE); PopA(o);
	return y + cap;
};
float ct_last[8], ct_prev[8], ct_at[8]; string ct_of[2];
void(float set, string of, float cx, float y, float left, float tw, float th) CountTiles = {
	local float i, k, v, gap, x, u, fh; local vector p, f; local string l;
	gap = tw * 0.16; x = cx - (4 * tw + 3 * gap) / 2; left = max(0, floor(left)); fh = th * 0.7;
	if (ct_of[set] != of) { ct_of[set] = of; for (i = 0; i < 4; i++) ct_last[set * 4 + i] = -1; }
	for (i = 0; i < 4; i++) {
		k = set * 4 + i; v = i == 0 ? floor(left / 86400) : i == 1 ? Mod(floor(left / 3600), 24) : i == 2 ? Mod(floor(left / 60), 60) : Mod(left, 60);
		if (v != ct_last[k]) { ct_prev[k] = ct_last[k] < 0 ? v : ct_last[k]; ct_last[k] = v; ct_at[k] = ui_t; }
		u = OutQuint(Clamp01((ui_t - ct_at[k]) / 0.35)); p = V2(x + i * (tw + gap), y); f = p + V2(0, th * 0.06);
		l = Part("DAYS|HOURS|MINUTES|SECONDS", i); TLabel(0.3); if (TextW(l, th * 0.12) > tw * 0.92) { TLabel(0.12); if (TextW(l, th * 0.12) > tw * 0.92) l = Part("DAYS|HRS|MIN|SEC", i); }
		gap = ttr;
		Nine(p, V2(tw, th), th * 0.14, "rr-ink", C_WHITE, 0.78); Nine(p, V2(tw, th), th * 0.14, i == 3 ? "rim-accent" : "rim-strong", C_WHITE, i == 3 ? 0.6 : 1);
		Clip(f, V2(tw, fh)); tf = F_DISP; ttr = 0.02;
		if (u < 1) TextIn(f + V2(0, fh * u), V2(tw, fh), ct_prev[k] < 100 ? Two(ct_prev[k]) : ftos(ct_prev[k]), th * 0.5, CENTER, i == 3 ? C_HOT : C_WHITE);
		TextIn(f - V2(0, fh * (1 - u)), V2(tw, fh), v < 100 ? Two(v) : ftos(v), th * 0.5, CENTER, i == 3 ? C_HOT : C_WHITE); ClipEnd();
		Fill(p + V2(th * 0.14, th * 0.42), V2(tw - th * 0.28, 1), C_BLACK, 0.43);
		LabelIn(p + V2(0, th * 0.73), V2(tw, CapH(th * 0.12)), l, th * 0.12, gap, CENTER, C_DIM);
		gap = tw * 0.16; if (i < 3) { tf = F_DISP; ttr = 0; TextIn(p + V2(tw, th * 0.06), V2(gap, fh), ":", th * 0.34, CENTER, C_FAINT); }
	}
};

// --- a side of a fixture

float(float t) TsSolo = { return JS(J(t, "player"), "username") != "" && JS(J(t, "clan"), "team") == ""; };
string(float t) TsName = { local string s; s = JS(J(t, "clan"), "name"); return s == "" ? JS(J(t, "player"), "username") : s; };
float(float t) TsMine = { return ev_my && t && JF(t, "id") == ev_my; };
void(vector p, vector z, float t, float glow) TsBanner = { local float c; c = J(t, "clan"); Banner(p, z, JS(c, "name"), JS(c, "team"), JF(c, "topcolor"), JF(c, "bottomcolor"), glow); };
float(float h, float t) TsBadgeW = { return TsSolo(t) ? h * 0.84 : h * 2 / 3; };
void(float x, float cy, float h, float t) TsBadge = {
	local float w; w = TsBadgeW(h, t);
	if (TsSolo(t)) Face(V2(x, cy - w / 2), w, JS(J(t, "player"), "avatar_id"), 0); else TsBanner(V2(x, cy - h / 2), V2(w, h), t, 0);
};
float(string s, float px, float room, float least) FitPx = { local float w; w = TextW(s, px); return (w > room && w > 0) ? px * max(least, room / w) : px; };
void(float x, float cy, float maxw, float t, float won, float px) TSide = {      // tile and name
	local float tile; local string s;
	tile = px * 1.9; s = TsName(t);
	if (s != "") { if (TsSolo(t)) Face(V2(x, cy - tile / 2), tile, JS(J(t, "player"), "avatar_id"), 0); else TsBanner(V2(x + tile * 0.06, cy - tile / 2), V2(tile * 0.88, tile), t, 0); }
	TBody(); TextAt(V2(x + tile + px * 0.8, cy - CapH(px) / 2), Fit(s == "" ? "TBD" : s, px, maxw - tile - px), px, s == "" ? C_FAINT : won ? C_WHITE : C_FG2);
};
void(vector b, vector bz, vector p, vector z, vector c, float a) CellShade = {      // part b of the cell p at a row's right end
	local float y0, y1;
	y0 = max(b_y, p_y + 1); y1 = min(b_y + bz_y, p_y + z_y - 1); Clip(V2(b_x, y0), V2(bz_x - 1, y1 - y0));
	Nine(V2(p_x - 2 * RAD, p_y + 1), V2(z_x + 2 * RAD - 1, z_y - 2), RAD - 1, "rr-white", c, a); ClipEnd();
};
void(float id, vector b, vector bz, vector p, vector z, float lit, string icon, string label) CellBtn = {      // lit: 1 the one to press, 2 dark till it's hot, 3 the schedule's
	local float k, ic, gap, lw, x, ty, px; local vector f, ink; local string s;
	px = (lit == 3 ? 14 : 19) * W; k = HotK(id); f = lit ? C_ACCENT : C_S3; ink = (lit == 3 && k <= 0.5) ? C_HOT : (k > 0.5 || lit) ? C_WHITE : C_FG2; ic = icon == "" ? 0 : px * 0.8; gap = icon == "" ? 0 : px * 0.57;
	x = lit == 1 ? 0.82 : lit == 2 ? 0 : lit == 3 ? 0.16 : 0.12; CellShade(b, bz, p, z, f, x + (1 - x) * k); Solid(b, V2(2, bz_y), f, 1);
	THead(); ttr = 0.1; s = Fit(label, px, bz_x - 2 * px - ic - gap); lw = TextW(s, px); x = b_x + (bz_x - ic - gap - lw) / 2; ty = b_y + (bz_y - CapH(px)) / 2;
	if (icon != "") PicT(V2(x, ty + (CapH(px) - ic) / 2), V2(ic, ic), icon, ink, 1);
	THead(); ttr = 0.1; TextAt(V2(x + ic + gap, ty), s, px, ink); Hit(id, b, bz);
};
void(vector p, vector z, string s) CellWord = { CellShade(p, z, p, z, C_BLACK, 0.3); THead(); ttr = 0.06; TextIn(p, z, s, 17 * W, CENTER, C_FG2); };

// --- what a fixture offers you

const float TA_NONE = 0; const float TA_START = 1; const float TA_SENT = 2; const float TA_RESPOND = 3; const float TA_SCHED = 4; const float TA_JOIN = 5; const float TA_IN = 6;
float(float f) FixMine = { return TsMine(J(f, "team1")) ? 1 : TsMine(J(f, "team2")) ? 2 : 0; };
float(float f) FixChal = { local float c; local string s; c = J(f, "challenge"); s = JS(c, "status"); return (s == "pending" || s == "accepted") ? c : 0; };
float(float f) FixAct = {
	local float m, c; local string s;
	m = FixMine(f); s = JS(f, "status"); if (!ev_on || !JF(f, "id")) return TA_NONE;
	if (s == "live") { if (!m || JF(f, "session_id") <= 0 || JS(f, "session_status") == "finished" || JS(f, "session_status") == "aborted") return TA_NONE; return ss_id == JF(f, "session_id") ? TA_IN : TA_JOIN; }
	if (s != "pending") return TA_NONE;
	c = FixChal(f); if (c && JS(c, "status") == "accepted") return TA_SCHED;
	if (!m) return TA_NONE;
	if (!c) return TA_START;
	return JF(c, "initiator_team_id") == ev_my ? TA_SENT : TA_RESPOND;
};
float lv_swap;
float(string a, string b) FixLive = {      // the game on now between them; lv_swap: they're the other way about
	local float n, i, g, t; local string x, y;
	t = J(D(Get("/api/active-games", 15)), "items"); n = JLen(t); a = strtolower(a); b = strtolower(b);
	for (i = 0; i < n; i++) {
		g = JAt(t, i); lv_swap = J(g, "tournament"); if (Nil(lv_swap) || !J(lv_swap, "clan1")) { x = strtolower(JS(JAt(J(g, "team1"), 0), "username")); y = strtolower(JS(JAt(J(g, "team2"), 0), "username")); }
		else { x = strtolower(JS(J(lv_swap, "clan1"), "name")); y = strtolower(JS(J(lv_swap, "clan2"), "name")); }
		if (x == "" || y == "") continue;
		if (x == a && y == b) { lv_swap = 0; return g; }
		if (x == b && y == a) { lv_swap = 1; return g; }
	}
	lv_swap = 0; return 0;
};
string fs_1, fs_2; vector fs_c;
void(float f, float g) FixState = {      // how it stands, in two lines
	local float a, m, maps; local string s;
	a = FixAct(f); m = FixMine(f); maps = JF(f, "t1_map_wins") + JF(f, "t2_map_wins"); s = JS(f, "status");
	fs_c = m ? C_WHITE : C_FG2; fs_1 = m ? "YOUR MATCH" : "NOT SCHEDULED"; fs_2 = On(f, "deadline") == "" ? "NO DATE YET" : strcat("PLAY BY ", DDate(On(f, "deadline")));
	if (FixDone(s)) { fs_c = C_FG2; fs_1 = s == "forfeit" ? "FORFEIT" : "FINAL"; fs_2 = (maps && s != "forfeit") ? strcat(ftos(maps), maps == 1 ? " MAP PLAYED" : " MAPS PLAYED") : ""; }
	else if (s == "live") { fs_c = Mix(C_ACCENT, C_HOT, PulseK()); fs_1 = "LIVE NOW"; fs_2 = g ? strcat("MAP ", ftos(JF(g, "map_index") + 1), "  -  ", strtoupper(JS(g, "current_map"))) : a == TA_JOIN ? "THE LOBBY IS OPEN" : a == TA_IN ? "YOU'RE IN THE LOBBY" : ""; }
	else if (FixChal(f)) {
		if (a == TA_SCHED && !m) fs_1 = "SCHEDULED"; else if (a == TA_SENT) fs_1 = "WAITING ON THEM"; else if (a == TA_RESPOND) fs_1 = "YOU'RE CHALLENGED";
		if (a) fs_2 = strtoupper(KoWhen(On(J(f, "challenge"), "scheduled_at")));
	}
};
void(vector p, vector z, float t, float left, float dim) FixSide = {      // its emblem toward the score
	local float bw, room, px, nw, x, cy; local string s;
	s = TsName(t); bw = s == "" ? 0 : TsBadgeW(80 * W, t); cy = p_y + z_y / 2; room = z_x - bw - 23 * W; if (s == "") s = "TBD"; if (!TsSolo(t)) s = strtoupper(s); THead(); ttr = 0.02; px = FitPx(s, 37 * W, room, 0.6); s = Fit(s, px, room); nw = TextW(s, px);
	if (bw) TsBadge(left ? p_x + z_x - bw : p_x, cy, 80 * W, t);
	x = left ? p_x + z_x - bw - 23 * W - nw : p_x + bw + 23 * W; THead(); ttr = 0.02; TextAt(V2(x, cy - CapH(px) / 2), s, px, s == "TBD" ? C_FAINT : dim ? C_DIM : C_WHITE);
};
void(vector p, vector z, float f, float g) FixCell = {
	local float a, c; local string base, them, q; local vector h;
	a = FixAct(f); if (a == TA_SCHED && !FixMine(f)) a = TA_NONE; c = J(f, "challenge"); h = V2(z_x, z_y / 2);
	base = strcat("/api/tournaments/", ev_slug, "/fixtures/", ftos(JF(f, "id")), "/challenge"); them = TsName(J(f, FixMine(f) == 1 ? "team2" : "team1")); if (them == "") them = "THEM"; q = strcat(base, "s/", ftos(JF(c, "id")), "/");
	if (a == TA_START) CellBtn(Do(TP_CHAL, strcat(base, "|", them), 0), p, z, p, z, 1, "", "CHALLENGE");
	else if (a == TA_SENT) CellBtn(Do(TP_ANS, strcat(q, "decline"), 0), p, z, p, z, 0, "", "WITHDRAW");
	else if (a == TA_JOIN) CellBtn(Do(CP_JOIN, ftos(JF(f, "session_id")), 0), p, z, p, z, 1, "", "JOIN LOBBY");
	else if (a == TA_SCHED) CellBtn(Do(TP_OFF, strcat(q, "cancel|", them, "|", On(c, "scheduled_at")), 0), p, z, p, z, 0, "", "CANCEL MATCH");
	else if (a == TA_IN) CellWord(p, z, "IN THE LOBBY");
	else if (a == TA_RESPOND) { CellBtn(Do(TP_ANS, strcat(q, "accept"), 1), p, h, p, z, 1, "", "ACCEPT"); CellBtn(Do(TP_ANS, strcat(q, "decline"), 0), p + V2(0, z_y / 2), h, p, z, 0, "", "DECLINE"); }
	else if (g && StreamOf(g) != "") CellBtn(Do(A_WATCH, StreamOf(g), 0), p, z, p, z, 1, "icon-play", "WATCH");
	else { CellShade(p, z, p, z, C_BLACK, 0.3); if (JF(f, "match_id") > 0) CellBtn(Do(A_GO, ftos(JF(f, "match_id")), SCR_MATCH), p, z, p, z, 2, "", "MATCH REPORT"); }
};
void(vector p, vector z, float f) FixRow = {
	local float g, sw, over_, mine, opens, id, cx, cy, room, a, b, w; local string s;
	s = JS(f, "status"); g = s == "live" ? FixLive(TsName(J(f, "team1")), TsName(J(f, "team2"))) : 0; sw = lv_swap; w = JF(f, "winner_team_id"); over_ = (FixDone(s) && w); mine = FixMine(f); opens = JF(f, "match_id") > 0; id = 0;
	if (opens) { id = Do(A_GO, ftos(JF(f, "match_id")), SCR_MATCH); Hit(id, p, z); Grow(id, p, z); }
	cx = p_x + 236 * W + (z_x - 458 * W) / 2; cy = p_y + z_y / 2; room = (z_x - 648 * W) / 2 - 10 * W;
	Box(p, z, mine ? '0.180 0.102 0.090' : (id && Hot(id)) ? C_BOXHOT : C_BOX); FixState(f, g);
	THead(); ttr = 0.04; TextAt(V2(p_x + 30 * W, fs_2 == "" ? cy - CapH(22 * W) / 2 : cy - CapH(22 * W) - 6 * W), Fit(fs_1, 22 * W, 196 * W), 22 * W, fs_c); TextAt(V2(p_x + 30 * W, cy + 6 * W), Fit(fs_2, 17 * W, 196 * W), 17 * W, C_DIM);
	FixSide(V2(cx - 95 * W - room, p_y), V2(room, z_y), J(f, "team1"), 1, over_ && w != JF(J(f, "team1"), "id")); FixSide(V2(cx + 95 * W, p_y), V2(room, z_y), J(f, "team2"), 0, over_ && w != JF(J(f, "team2"), "id"));
	if (g || FixDone(s) || s == "live") {
		a = JF(f, "t1_map_wins"); b = JF(f, "t2_map_wins"); if (g) { a = json_get_float(JAt(J(g, "series_score"), sw ? 1 : 0)); b = json_get_float(JAt(J(g, "series_score"), sw ? 0 : 1)); }
		Score(cx, cy, ftos(a), ftos(b), "-", 54 * W, 40 * W, 16 * W, a >= b ? C_WHITE : C_FG2, b >= a ? C_WHITE : C_FG2);
	}
	else { THead(); TextIn(V2(cx - 95 * W, p_y), V2(190 * W, z_y), "VS", 35 * W, CENTER, C_DIM); }
	FixCell(V2(p_x + z_x - 222 * W, p_y), V2(222 * W, z_y), f, g);
	if (mine) Nine(p, z, RAD, "rim-accent", C_WHITE, 1);
	if (opens) GrowEnd();
};

// --- the circuit

float(float s, float t, float x0, float y, float w) TourHero = {
	local float h, top, cx, ly, t0, e, o, b, left; local vector hue; local string st;
	h = 560 * W; top = y - 26 * W; cx = x0 + w / 2; t0 = OpenT(); hue = TourHue(JS(t, "slug")); st = JS(t, "status"); e = HeadIn_(0, 0, 0.8); o = PushA(e);
	TourBand(top, h, hue, 1); PicT(V2(cx - 110 * W, top + h * 0.42), V2(220 * W, h * 0.5), "relic-beam", hue, 0.35 + 0.15 * sin(ui_t * 1.6)); Embers(V2(0, top), V2(CW, h), 34, 1);
	Hit(Do(A_GO, JS(t, "slug"), SCR_EVENT), V2(x0, top + 30 * W), V2(w, h - 60 * W)); ly = top + 70 * W;
	LabelIn(V2(x0, ly), V2(w, CapH(10 * W)), strcat(TourOn(st) ? "LIVE NOW  -  " : st == "signup" ? "SIGNUP OPEN  -  " : "", "QWLEAGUE PRESENTS"), 10 * W, 0.6, CENTER, hue); ly += 40 * W;
	ly = Lockup(V2(x0, ly), w, JS(t, "name"), hue, 84 * W, t0, 1) + 28 * W;
	LabelIn(V2(x0, ly), V2(w, CapH(10 * W)), TourWhat(t), 10 * W, 0.35, CENTER, C_FG2); ly += 30 * W;
	StatusPill(V2(cx - (LabelW(StatusSay(st), 9 * W, 0.3) + 35.2 * W) / 2, ly), 22 * W, st); ly += 44 * W;
	left = TourCountsTo(s, t);
	if (left > 0) { e = OutQuint(Clamp01((t0 - 0.5) / 0.6)); b = PushA(e); LabelIn(V2(x0, ly), V2(w, CapH(8 * W)), tc_says, 8 * W, 0.45, CENTER, C_DIM); CountTiles(0, JS(t, "slug"), cx, ly + 18 * W + 12 * W * (1 - e), left, 82 * W, 86 * W); PopA(b); ly += 132 * W; }
	e = OutQuint(Clamp01((t0 - 0.65) / 0.6)); b = PushA(e); ly += 10 * W * (1 - e);
	Button(Do(A_GO, JS(t, "slug"), SCR_EVENT), V2(cx - 210 * W, ly), V2(204 * W, 46 * W), BTN_PRIMARY, "VIEW TOURNAMENT"); Button(Do(TP_STAND, JS(t, "slug"), 0), V2(cx + 6 * W, ly), V2(204 * W, 46 * W), BTN_MUTED, "STANDINGS");
	PopA(b); PopA(o); return top + h;
};
float(float t, float x0, float y, float w) Spotlight = {      // the match to watch
	local float a, n, i, f, g, h, e, o, cx, cy, sl, live, vs; local vector hue; local string s;
	a = J(D(Get(strcat("/api/tournaments/", JS(t, "slug"), "/fixtures?stage=all"), 45)), "items"); n = JLen(a); f = 0;
	for (i = 0; i < n && !f; i++) if (JS(JAt(a, i), "status") == "live") f = JAt(a, i);
	for (i = 0; i < n && !f; i++) { g = JAt(a, i); if (JS(g, "status") == "pending" && TsName(J(g, "team1")) != "" && TsName(J(g, "team2")) != "") f = g; }
	if (!f) return y;
	h = 220 * W; e = HeadIn_(0, 0, 0.8); o = PushA(e); cx = x0 + w / 2; cy = y + 112 * W; sl = 60 * W * (1 - e); live = JS(f, "status") == "live"; hue = TourHue(JS(t, "slug")); a = J(f, "team1"); g = J(f, "team2");
	Fill(V2(0, y), V2(CW, h), '0.0235 0.0235 0.0392', 0.784); Clip(V2(0, y), V2(CW, h)); PicT(V2(CW * -0.1, y - h * 0.5), V2(CW * 0.55, h * 2), "glow-white", Bright(JF(J(a, "clan"), "topcolor")), 0.14); PicT(V2(CW * 0.55, y - h * 0.5), V2(CW * 0.55, h * 2), "glow-white", Bright(JF(J(g, "clan"), "topcolor")), 0.14); ClipEnd();
	Fill(V2(0, y), V2(CW, 1), C_WHITE, 0.055); Fill(V2(0, y + h - 1), V2(CW, 1), C_WHITE, 0.055); s = live ? "LIVE NOW" : "MATCH SPOTLIGHT";
	if (live) Disc(cx - LabelW(s, 9 * W, 0.5) / 2 - 12 * W, y + 30 * W, 4 * W, C_WIN, 0.55 + 0.45 * PulseK());
	LabelIn(V2(x0, y + 24 * W), V2(w, CapH(9 * W)), s, 9 * W, 0.5, CENTER, live ? C_WIN : hue);
	TsBanner(V2(cx - 250 * W - sl, cy - 54 * W), V2(96 * W, 108 * W), a, 0.22); TsBanner(V2(cx + 154 * W + sl, cy - 54 * W), V2(96 * W, 108 * W), g, 0.22);
	s = strtoupper(TsName(a)); THead(); TextAt(V2(cx - 272 * W - sl - TextW(s, 28 * W), cy - CapH(28 * W) / 2), s, 28 * W, C_WHITE); TextAt(V2(cx + 272 * W + sl, cy - CapH(28 * W) / 2), strtoupper(TsName(g)), 28 * W, C_WHITE);
	if (live) Score(cx, cy, ftos(JF(f, "t1_map_wins")), ftos(JF(f, "t2_map_wins")), ":", 52 * W, 30 * W, 24 * W, C_WHITE, C_WHITE);
	else { vs = OutQuint(Clamp01((ui_t - go_t0 - 0.6) / 0.5)); PicT(V2(cx - 90 * W, cy - 50 * W), V2(180 * W, 100 * W), "glow-white", hue, 0.2 * vs); i = PushA(vs); THead(); TextIn(V2(cx - 80 * W, cy - 34 * W - 12 * W * (1 - vs)), V2(160 * W, 68 * W), "VS", 40 * W, CENTER, C_WHITE); PopA(i); }
	LabelIn(V2(x0, y + h - 34 * W), V2(w, CapH(8 * W)), strcat("ROUND ", ftos(JF(f, "round")), (On(f, "deadline") != "" && !live) ? strcat("   -   PLAY BY ", DDate(On(f, "deadline"))) : ""), 8 * W, 0.3, CENTER, C_DIM);
	PopA(o); return y + h;
};
void(vector p, vector z, float t, float e) TourCard = {
	local float id, k, o, x, y, iw; local vector hue;
	id = Do(A_GO, JS(t, "slug"), SCR_EVENT); k = HotK(id); hue = TourHue(JS(t, "slug")); o = PushA(e); p_y += 16 * W * (1 - e); Grow(id, p, z); LockSplit(JS(t, "name"));
	PicT(p - V2(z_x * 0.3, z_y * 0.2), V2(z_x * 1.6, z_y * 1.4), "glow-white", hue, 0.05 + 0.14 * k); Nine(p, z, 14 * W, "rr-bg", C_WHITE, 1);
	PicT(p, z, "tourn/poster-mono", hue, 0.75 + 0.25 * k); PicT(p, z, "tourn/poster-mono", C_WHITE, 0.06);
	if (lk_n != "") { x = PushA(0.1); THead(); TextIn(p + V2(0, 20 * W), V2(z_x, CapH(z_x * 0.62)), lk_n, z_x * 0.62, CENTER, hue); PopA(x); }
	Nine(p, z, 14 * W, "rim-strong", C_WHITE, 1 - k); Nine(p, z, 14 * W, "rim-white", hue, 0.8 * k); Hit(id, p, z); StatusPill(p + V2(16 * W, 16 * W), 20 * W, JS(t, "status"));
	x = p_x + 20 * W; y = p_y + z_y - 150 * W; iw = z_x - 40 * W;
	if (lk_1 != "") LabelFit(V2(x, y), lk_1, 8.5 * W, 0.4, iw, C_FG2);
	THead(); TextAt(V2(x, y + 18 * W), Fit(lk_2, 26 * W, iw), 26 * W, C_WHITE); Label(V2(x, y + 58 * W), strcat(ModeUp(JS(t, "mode")), "  -  ", RegionName(JS(t, "region"))), 8 * W, 0.3, hue); TBody(); TextAt(V2(x, y + 78 * W), TourDates(t), 11 * W, C_DIM);
	Fill(V2(x, y + 102 * W), V2(iw, 1), C_WHITE, 0.055); Label(V2(x, y + 116 * W), strcat(ftos(JF(t, "team_count")), " TEAMS   -   ", ftos(JF(t, "division_count")), " DIV   -   BO", ftos(max(1, JF(t, "bestof_group")))), 8 * W, 0.12, C_FG2);
	PicT(V2(p_x + z_x - 34 * W + 6 * W * k, y + 112 * W), V2(14 * W, 14 * W), "icon-chevron", k > 0.5 ? hue : C_DIM, 1); PopA(o); GrowEnd();
};
void() TournPage = {
	local float w, x, y, s, a, n, i, t, ft, k, gap, cw, ch, o, old; local string st;
	w = min(1328 * W, CW - 2 * Margin()); x = (CW - w) / 2; y = SUB_END + 22 * W - sc_pos; old = pg_tab[SCR_TOURN];
	s = Get("/api/tournaments?limit=100&offset=0", 60); a = J(D(s), "items"); n = JLen(a);
	if (!a) { Fetching(V2(x, y), V2(w, FETCH), s, "TOURNAMENTS"); sc_max = 0; return; }
	ft = 0; for (i = 0; i < n && !ft; i++) if (TourOn(JS(JAt(a, i), "status"))) ft = JAt(a, i);
	for (i = 0; i < n && !ft; i++) if (JS(JAt(a, i), "status") == "signup") ft = JAt(a, i);
	if (ft) { y = TourHero(s, ft, x, y, w); y = Spotlight(ft, x, y, w) + 48 * W; }
	o = PushA(HeadIn_(0, 0, 0.6)); Label(V2(x, y - 22 * W), "THE CIRCUIT", 9 * W, 0.5, C_ACCENT); THead(); TextAt(V2(x, y + 6 * W), old ? "COMPLETED" : "UPCOMING & LIVE", 17 * W, C_WHITE); Fill(V2(x, y + 37 * W), V2(w, 1), C_WHITE, 0.055);
	st = "ALL|EU|NA|OCE|SA"; k = 0; for (i = 0; i < 5; i++) k += LabelW(Part(st, i), 8.5 * W, 0.2) + 28 * W * 32 / 34 + (i ? 28 * W * 6 / 34 : 0);
	Chips(V2(x + w - k, y), 28 * W, 8.5 * W, st, tr_region, TP_REGION, ""); PopA(o); y += 60 * W;
	gap = 18 * W; cw = (w - 3 * gap) / 4; ch = cw * 760 / 600; k = 0;
	for (i = 0; i < n; i++) {
		t = JAt(a, i); if ((JS(t, "status") == "completed") != old || (tr_region && JS(t, "region") != Part("eu|na|oce|sa", tr_region - 1))) continue;
		TourCard(V2(x + Mod(k, 4) * (cw + gap), y + floor(k / 4) * (ch + gap)), V2(cw, ch), t, ViewIn(min(k, 8), 0.07, 0.7)); k++;
	}
	if (!k) { o = PushA(ViewIn(0, 0, 0.7)); ch = tr_region ? 260 * W : NOTE; EmptyPanel(V2(x, y), V2(w, ch), old ? "NO COMPLETED TOURNAMENTS" : "NOTHING UPCOMING", tr_region ? "Nothing in this region yet." : "New tournaments open for signup here.", tr_region ? Do(TP_REGION, "", 0) : 0, tr_region ? "ALL REGIONS" : ""); PopA(o); y += ch; }
	else y += ceil(k / 4) * (ch + gap);
	ScrollEnd(y + 20 * W);
};

// --- one tournament: INFORMATION

float(float x, float y, float w) Yours = {      // YOUR MATCHES
	local float i, f, k, o, e;
	k = 0; for (i = 0; i < ev_n; i++) { f = JAt(ev_f, i); if (FixMine(f) && FixAct(f)) k++; }
	if (!k) return y;
	f = J(J(D(Get(strcat("/api/tournaments/", ev_slug, "/mine"), 60)), "team"), "clan"); GroupHead(V2(x, y), w, "YOUR MATCHES", C_ACCENT, strtoupper(JS(f, "name"))); y += 30 * W; k = 0;
	for (i = 0; i < ev_n; i++) { f = JAt(ev_f, i); if (!FixMine(f) || !FixAct(f)) continue; e = ViewIn(1 + min(k, 10), 0.04, 0.55); o = PushA(e); FixRow(V2(x, y + 10 * W * (1 - e)), V2(w, FIX_H * W), f); PopA(o); k++; y += (FIX_H + FIX_GAP) * W; }
	return y + 10 * W;
};
float(float x, float y, float w, string title, string none, string says, float done, float at) FixPanel = {
	local float n, k, i, f, o, h, cy, ry, step, win, live; local vector p; local float pick[5];
	n = 0; step = done ? -1 : 1;
	for (i = done ? ev_n - 1 : 0; i >= 0 && i < ev_n && n < 5; i += step) { f = JAt(ev_f, i); if (done ? FixDone(JS(f, "status")) : (JS(f, "status") == "pending" || JS(f, "status") == "live")) { pick[n] = f; n++; } }
	h = 66 * W + (n ? n * 84 * W : 96 * W); o = PushA(ViewIn(at, 0.08, 0.6)); Panel(V2(x, y), V2(w, h), title, "");
	if (!n) { LabelIn(V2(x, y + 76 * W), V2(w, CapH(14 * W)), none, 14 * W, 0.2, CENTER, C_FG2); BodyIn(V2(x, y + 106 * W), V2(w, CapH(15 * W)), says, 15 * W, CENTER, C_DIM); }
	for (k = 0; k < n; k++) {
		f = pick[k]; p = V2(x + 20 * W, y + 58 * W + k * 84 * W); cy = p_y + 42 * W; if (k) Fill(p, V2(w - 40 * W, 1), C_WHITE, 0.031); win = done ? JF(f, "winner_team_id") : 0;
		TSide(p_x, cy - 18 * W, w - 110 * W, J(f, "team1"), win && win == JF(J(f, "team1"), "id"), 20 * W); TSide(p_x, cy + 18 * W, w - 110 * W, J(f, "team2"), win && win == JF(J(f, "team2"), "id"), 20 * W);
		if (done) for (i = 0; i < 2; i++) { ry = cy + (i ? 18 : -18) * W; THead(); TextIn(V2(p_x, ry - 20), V2(w - 44 * W, 40), ftos(JF(f, i ? "t2_map_wins" : "t1_map_wins")), 24 * W, RIGHT, (win && win == JF(J(f, i ? "team2" : "team1"), "id")) ? C_WIN : C_DIM); }
		else { live = JS(f, "status") == "live"; LabelIn(p, V2(w - 44 * W, 84 * W), live ? "LIVE" : On(f, "deadline") == "" ? "TBD" : DDate(On(f, "deadline")), 14 * W, 0.3, RIGHT, live ? C_HOT : C_DIM); }
	}
	PopA(o); return y + h + 18 * W;
};
float(float x, float y, float w) InfoTab = {
	local float lw, ry, i, o, n, pl, tot, c, h, id, k, cw, m, mw, y0; local string s, v; local vector p;
	y = Yours(x, y, w); y0 = y; lw = w - 490 * W; pl = 0; tot = 0; for (i = 0; i < ev_n; i++) { c = JAt(ev_f, i); if (JS(c, "stage") == "group") { tot++; pl += FixDone(JS(c, "status")); } }
	n = JLen(J(ev_d, "divisions")); m = JLen(J(ev_d, "map_pool")); o = PushA(ViewIn(1, 0, 0.6)); Nine(V2(x, y), V2(lw, 108 * W), 12 * W, "rr-surface-grad", C_WHITE, 1); Nine(V2(x, y), V2(lw, 108 * W), 12 * W, "rim-border", C_WHITE, 0.8); cw = (lw - 96 * W) / 4;
	for (i = 0; i < 4; i++) {
		p = V2(x + 24 * W + i * (cw + 16 * W), y + 20 * W); v = i == 0 ? ftos(JF(ev_d, "team_count")) : i == 1 ? ftos(n) : i == 2 ? ftos(m) : strcat(ftos(pl), "/", ftos(tot)); if (i) Fill(p + V2(-8 * W, 6 * W), V2(1, 56 * W), C_WHITE, 0.055);
		THead(); TextAt(p + V2(8 * W, 4 * W), v, 48 * W, (i == 3 && ev_on) ? C_HOT : C_WHITE); Label(p + V2(8 * W, 20 * W + CapH(48 * W)), i == 0 ? "TEAMS" : i == 1 ? (n == 1 ? "DIVISION" : "DIVISIONS") : i == 2 ? "MAPS IN POOL" : "MATCHES PLAYED", 12.5 * W, 0.2, C_DIM);
	}
	PopA(o); y += 126 * W; o = PushA(ViewIn(2, 0, 0.6)); Panel(V2(x, y), V2(lw, 260 * W), "OVERVIEW", ""); cw = (lw - 64 * W) / 3;
	for (i = 0; i < 6; i++) {
		p = V2(x + 20 * W + Mod(i, 3) * (cw + 12 * W), y + 66 * W + floor(i / 3) * 93 * W); s = i == 0 ? RegionName(JS(ev_d, "region")) : i == 1 ? ModeUp(JS(ev_d, "mode")) : i == 2 ? DateLong(On(ev_d, "starts_at")) : i == 3 ? DateLong(On(ev_d, "ends_at")) : i == 4 ? ftos(JF(ev_d, "team_count")) : strcat(ftos(n), n == 1 ? " DIVISION" : " DIVISIONS", "  -  BO", ftos(max(1, JF(ev_d, "bestof_group"))));
		Nine(p, V2(cw, 81 * W), 8 * W, "rr-surface", C_WHITE, 1); Label(p + V2(16 * W, 17 * W), Part("REGION|MODE|STARTS|ENDS|TEAMS|FORMAT", i), 12.5 * W, 0.2, C_ACCENT); THead(); ttr = 0.02; TextAt(p + V2(16 * W, 42 * W), Fit(s, 24 * W, cw - 32 * W), 24 * W, C_WHITE);
	}
	PopA(o); y += 278 * W;
	if (m) {
		o = PushA(ViewIn(3, 0, 0.6)); Panel(V2(x, y), V2(lw, 204 * W), "MAP POOL", strcat(ftos(m), " MAPS")); mw = (lw - 40 * W - (m - 1) * 10 * W) / m;
		for (i = 0; i < m; i++) { p = V2(x + 20 * W + i * (mw + 10 * W), y + 66 * W); s = json_get_string(JAt(J(ev_d, "map_pool"), i)); k = PushA(ViewIn(4 + i, 0.05, 0.5)); MapShot(p, V2(mw, 120 * W), s, 8 * W); PicT(p + V2(0, 60 * W), V2(mw, 60 * W), "ramp", C_BLACK, 0.7); Nine(p, V2(mw, 120 * W), 8 * W, "rim-strong", C_WHITE, 0.9); THead(); TextAt(p + V2(10 * W, 93 * W), Fit(s, 20 * W, mw - 20 * W), 20 * W, C_WHITE); PopA(k); }
		PopA(o); y += 222 * W;
	}
	if (n) {
		h = 68 * W + ceil(n / 2) * 100 * W; o = PushA(ViewIn(5, 0, 0.6)); Panel(V2(x, y), V2(lw, h), "DIVISIONS", ""); cw = (lw - 52 * W) / 2;
		for (i = 0; i < n; i++) {
			c = JAt(J(ev_d, "divisions"), i); id = Do(TP_DIVCARD, "", i); k = HotK(id); p = V2(x + 20 * W + Mod(i, 2) * (cw + 12 * W), y + 66 * W + floor(i / 2) * 100 * W); m = JF(JAt(J(c, "playoff_trees"), 0), "seed_end");
			Nine(p, V2(cw, 88 * W), 10 * W, k > 0.5 ? "rr-surface-hi" : "rr-surface", C_WHITE, 1); Nine(p, V2(cw, 88 * W), 10 * W, k > 0.5 ? "rim-accent" : "rim-border", C_WHITE, 0.8); Nine(p + V2(16 * W, 16 * W), V2(56 * W, 56 * W), 8 * W, "rr-accent-dim", C_WHITE, 1);
			THead(); TextIn(p + V2(16 * W, 16 * W), V2(56 * W, 56 * W), Two(JF(c, "ordinal")), 26 * W, CENTER, C_HOT); TextAt(p + V2(88 * W, 22 * W), Fit(strtoupper(JS(c, "name")), 26 * W, cw - 210 * W), 26 * W, C_WHITE);
			TBody(); TextAt(p + V2(88 * W, 52 * W), strcat(ftos(JF(c, "team_count")), " teams", m ? strcat("  -  top ", ftos(m), " to playoffs") : ""), 15 * W, C_DIM); LabelIn(p, V2(cw - 16 * W, 88 * W), "STANDINGS", 12.5 * W, 0.3, RIGHT, k > 0.5 ? C_HOT : C_DIM); Hit(id, p, V2(cw, 88 * W));
		}
		PopA(o); y += h + 18 * W;
	}
	s = JS(ev_d, "rules_md"); h = (s == "" ? 114 : 240) * W; o = PushA(ViewIn(6, 0, 0.6)); Panel(V2(x, y), V2(lw, h), "RULES", ""); Clip(V2(x + 20 * W, y + 60 * W), V2(lw - 40 * W, h - 72 * W)); Para(V2(x + 20 * W, y + 68 * W), s == "" ? "No rules posted yet." : s, 15 * W, lw - 40 * W, 23 * W, s == "" ? C_DIM : C_FG2); ClipEnd(); PopA(o);
	y += h; ry = FixPanel(x + lw + 20 * W, y0, 470 * W, "SCHEDULED", "NOTHING SCHEDULED", "Kickoffs appear once two clans agree on one.", 0, 2);
	ry = FixPanel(x + lw + 20 * W, ry, 470 * W, "RECENT RESULTS", "NO RESULTS YET", "Finished matches land here.", 1, 3);
	return max(y, ry);
};

// --- STANDINGS, FIXTURES

string() DivNames = { local float a, i, n; local string s; a = J(ev_d, "divisions"); n = JLen(a); s = ""; for (i = 0; i < n; i++) s = strcat(s, i ? "|" : "", JS(JAt(a, i), "name")); return strtoupper(s); };
float(float x, float y) DivPick = { local string s; s = DivNames(); if (Parts(s) < 2) return y; PickRow(V2(x, y), 44 * W, s, ev_div, TP_DIV, ""); return y + 62 * W; };
float() DivNow = { ev_div = bound(0, ev_div, max(0, JLen(J(ev_d, "divisions")) - 1)); return JAt(J(ev_d, "divisions"), ev_div); };
string(float team) FormOfTeam = {
	local float last, k, i, f, r, bf, br; local string s;
	last = 999; s = "";
	for (k = 0; k < 5; k++) {
		bf = 0; br = 0;
		for (i = 0; i < ev_n; i++) { f = JAt(ev_f, i); r = JF(f, "round"); if (r < last && r > br && JS(f, "stage") == "group" && FixDone(JS(f, "status")) && (JF(J(f, "team1"), "id") == team || JF(J(f, "team2"), "id") == team)) { bf = f; br = r; } }
		if (!bf) break;
		last = br; r = JF(bf, "winner_team_id"); s = strcat(r == team ? "W" : r ? "L" : "-", s);
	}
	return s;
};
string fm_key, fm_s[64], key_;
string(float i, float team, string key) TeamForm = { local float k; if (fm_key != key) { fm_key = key; for (k = 0; k < 64; k++) fm_s[k] = "?"; } if (i > 63) return ""; if (fm_s[i] == "?") fm_s[i] = FormOfTeam(team); return fm_s[i]; };
string(float v) Signed = { return v < 0 ? ftos(v) : strcat("+", ftos(v)); };
vector(float v) SignRGB = { return v > 0 ? C_WIN : v < 0 ? C_LOSS : C_FG2; };
const string sd_w = "0|90|220|340|450|570|740";
float(float x, float y, float w) StandTab = {
	local float dv, s, a, n, i, r, t, e, o, cols, cut, rank, maps, frags, any, me, id, cy, k, nx, room, px, top, c0, c1; local vector p, z; local string key;
	if (!JLen(J(ev_d, "divisions"))) { EmptyPanel(V2(x, y), V2(w, NOTE), "NO STANDINGS YET", "They appear once the teams are drawn into divisions.", 0, ""); return y + NOTE; }
	dv = DivNow(); y = DivPick(x, y); s = Get(strcat("/api/tournaments/", ev_slug, "/divisions/", ftos(JF(dv, "id")), "/standings"), 45); a = J(D(s), "standings"); n = JLen(a);
	if (!a) { Fetching(V2(x, y), V2(w, FETCH), s, "STANDINGS"); return y + FETCH; }
	if (!n) { EmptyPanel(V2(x, y), V2(w, NOTE), "NO TEAMS HERE YET", "The division's teams appear here once they're drawn.", 0, ""); return y + NOTE; }
	cut = JF(JAt(J(dv, "playoff_trees"), 0), "seed_end"); cols = min(865 * W, w * 0.56); key = strcat(ev_slug, "/", ftos(ev_div), "/", ftos(doc_got[ev_fs])); c0 = x + w - cols; o = PushA(ViewIn(1, 0, 0.55));
	LabelIn(V2(x, y), V2(80 * W, CapH(13.5 * W)), "#", 13.5 * W, 0.18, CENTER, C_DIM); Label(V2(x + 178 * W, y), TsSolo(J(JAt(a, 0), "team")) ? "PLAYER" : "CLAN", 13.5 * W, 0.18, C_DIM);
	for (k = 0; k < 6; k++) { px = stof(Part(sd_w, k)); c1 = stof(Part(sd_w, k + 1)); LabelIn(V2(c0 + cols * px / 740, y), V2(cols * (c1 - px) / 740, CapH(13.5 * W)), Part("PLAYED|W - L|MAPS|DIFF|FRAGS|LAST 5", k), 13.5 * W, 0.18, CENTER, C_DIM); }
	PopA(o); y += 30 * W; z = V2(w, 72 * W);
	for (i = 0; i < n; i++) {
		r = JAt(a, i); t = J(r, "team"); e = ViewIn(2 + min(i, 12), 0.04, 0.5); o = PushA(e);
		if (i && i == cut) { key_ = strcat("TOP ", ftos(cut), " GO TO THE PLAYOFFS"); LabelIn(V2(x, y), V2(w, 40 * W), key_, 15 * W, 0.26, CENTER, C_HOT); k = (w - LabelW(key_, 15 * W, 0.26) - 38 * W) / 2; Fill(V2(x, y + 20 * W - 1), V2(k, 2), C_ACCENT, 1); Fill(V2(x + w - k, y + 20 * W - 1), V2(k, 2), C_ACCENT, 1); y += 47 * W; }
		p = V2(x + 40 * W * (1 - e), y); rank = JF(r, "rank"); if (!rank) rank = i + 1; me = TsMine(t); maps = JF(r, "map_wins") - JF(r, "map_losses"); frags = JF(r, "frags_for") - JF(r, "frags_against"); any = (JF(r, "frags_for") || JF(r, "frags_against")); id = TsSolo(t) ? Do(A_PLAYER, TsName(t), 0) : 0;
		if (id) Grow(id, p, z); cy = p_y + 36 * W; Box(p, z, me ? '0.180 0.102 0.090' : (id && Hot(id)) ? C_BOXHOT : C_BOX);
		PanelLeft(p, z, 80 * W, PlaceRGB(rank, C_FG)); THead(); TextIn(p, V2(80 * W, z_y), ftos(rank), 35 * W, CENTER, C_INK);
		TsBadge(p_x + 84 * W + (86 * W - TsBadgeW(58 * W, t)) / 2, cy, 58 * W, t); nx = p_x + 178 * W; room = p_x + w - cols - nx - 12 * W; key_ = TsSolo(t) ? TsName(t) : strtoupper(TsName(t)); THead(); ttr = 0.02; px = FitPx(key_, 30 * W, room, 0.6); top = p_y + (z_y - CapH(px) - 11 * W - CapH(12.5 * W)) / 2;
		TextAt(V2(nx, top), Fit(key_, px, room), px, C_WHITE); Label(V2(nx, top + CapH(px) + 11 * W), me ? "YOUR TEAM" : JF(t, "seed") ? strcat("SEED ", ftos(JF(t, "seed"))) : "", 12.5 * W, 0.26, me ? C_HOT : C_DIM);
		c0 = p_x + w - cols;
		for (k = 0; k < 6; k++) {
			px = c0 + cols * stof(Part(sd_w, k)) / 740; c1 = c0 + cols * stof(Part(sd_w, k + 1)) / 740 - px; key_ = k == 0 ? ftos(JF(r, "played")) : k == 2 ? strcat(ftos(JF(r, "map_wins")), " - ", ftos(JF(r, "map_losses"))) : k == 3 ? Signed(maps) : k == 4 ? (any ? Signed(frags) : "-") : "";
			if (k == 1) { THead(); room = TextW(ftos(JF(r, "wins")), 28 * W) + TextW(ftos(JF(r, "losses")), 28 * W) + TextW("-", 28 * W) + 28 * W * 0.53; Record(px + (c1 + room) / 2, cy, 28 * W, JF(r, "wins"), JF(r, "losses")); }
			else if (k == 5) { room = min(26 * W, (c1 - 16 * W) / FormW(1)); Form(px + (c1 - FormW(room)) / 2, cy, room, TeamForm(i, JF(t, "id"), key)); }
			else { THead(); TextIn(V2(px, p_y), V2(c1, z_y), key_, 24 * W, CENTER, k == 3 ? SignRGB(maps) : k == 4 ? (any ? SignRGB(frags) : C_FAINT) : C_FG); }
		}
		if (me) Nine(p, z, RAD, "rim-accent", C_WHITE, 1);
		if (id) { Hit(id, p, z); GrowEnd(); }
		PopA(o); y += 79 * W;
	}
	TBody(); TextAt(V2(x, y + 12 * W), "Ranked by wins, then map difference, head-to-head and frag difference.", 14 * W, C_DIM); return y + 30 * W;
};
float rd_n[65], rd_pl[65], rd_lv[65], rd_g; string rd_by[65];
float(float x, float y, float w) FixTab = {
	local float dv, i, f, r, last, now, shown, first, tw, id, o, k, e, on; local vector p; local string s, d;
	dv = JF(DivNow(), "id"); y = DivPick(x, y); if (!ev_f) { Fetching(V2(x, y), V2(w, FETCH), ev_fs, "FIXTURES"); return y + FETCH; }
	for (i = 0; i < 65; i++) { rd_n[i] = 0; rd_pl[i] = 0; rd_lv[i] = 0; rd_by[i] = ""; } last = 0;
	for (i = 0; i < ev_n; i++) {
		f = JAt(ev_f, i); r = JF(f, "round"); if (JS(f, "stage") != "group" || (dv && JF(f, "division_id") != dv) || r < 1 || r > 64) continue;
		rd_n[r]++; s = JS(f, "status"); if (FixDone(s)) rd_pl[r]++; if (s == "live") rd_lv[r]++; d = On(f, "deadline"); if (d != "") rd_by[r] = d; last = max(last, r);
	}
	o = PushA(ViewIn(1, 0, 0.55)); if (!last) { EmptyPanel(V2(x, y), V2(w, NOTE), "NO FIXTURES YET", "The group stage's fixtures appear here once they're drawn.", 0, ""); PopA(o); return y + NOTE; }
	now = ev_round; if (now < 1 || now > last) { now = last; for (r = last; r >= 1; r--) if (rd_pl[r] < rd_n[r]) now = r; }
	shown = min(last, 12); first = bound(1, now - 6, last - shown + 1); tw = min((w - 9 * W * (shown - 1)) / shown, 260 * W); y += 6 * W;
	for (i = 0; i < shown; i++) { p = V2(x + i * (tw + 9 * W), y); id = Do(TP_ROUND, "", first + i); Grow(id, p, V2(tw, 84 * W)); Box(p, V2(tw, 84 * W), Mix(C_BOX, C_BOXHOT, HotK(id))); Hit(id, p, V2(tw, 84 * W)); GrowEnd(); }
	r = (now - first) * (tw + 9 * W); rd_g = rd_g < 0 ? r : Ease(rd_g, r, ui_dt, 16); Card(V2(x + rd_g - 3 * W, y - 6 * W), V2(tw + 6 * W, 96 * W), C_ACCENT, 1);
	for (i = 0; i < shown; i++) {
		r = first + i; p = V2(x + i * (tw + 9 * W), y); on = r == now; id = Do(TP_ROUND, "", r); s = strcat("ROUND ", ftos(r)); THead(); k = FitPx(s, 29 * W, tw - 12 * W, 0.6); e = p_y + (84 * W - CapH(k) - 12 * W - CapH(12.5 * W)) / 2;
		TextIn(V2(p_x, e), V2(tw, CapH(k)), s, k, CENTER, (on || Hot(id)) ? C_WHITE : rd_pl[r] == rd_n[r] ? C_FG2 : C_FG); s = rd_lv[r] ? "LIVE NOW" : rd_pl[r] == rd_n[r] ? "ALL PLAYED" : rd_pl[r] ? strcat(ftos(rd_pl[r]), " OF ", ftos(rd_n[r]), " PLAYED") : rd_by[r] != "" ? strcat("BY ", DDate(rd_by[r])) : Count(rd_n[r], "MATCH", "MATCHES");
		LabelIn(V2(p_x, e + CapH(k) + 12 * W), V2(tw, CapH(12.5 * W)), s, 12.5 * W, 0.16, CENTER, on ? C_WHITE : rd_lv[r] ? C_HOT : C_DIM);
	}
	PopA(o); y += 110 * W; k = 0;
	for (i = 0; i < ev_n; i++) { f = JAt(ev_f, i); if (JS(f, "stage") != "group" || JF(f, "round") != now || (dv && JF(f, "division_id") != dv)) continue; e = ViewIn(2 + min(k, 10), 0.05, 0.55); o = PushA(e); FixRow(V2(x, y + 12 * W * (1 - e)), V2(w, FIX_H * W), f); PopA(o); k++; y += (FIX_H + FIX_GAP) * W; }
	return y;
};

// --- PLAYOFFS, STATISTICS, TEAMS

float(float x, float y, float w) PlayTab = {
	local float dv, s, t, a, nr, h, colw, boxw, top, rd, i, n, slot, next, bx, by, e, o, m, sd, fin, won, any, ry, wi, k, nx, c0; local vector c, hue, b; local string l;
	if (!JLen(J(ev_d, "divisions"))) return y;
	dv = DivNow(); y = DivPick(x, y); s = Get(strcat("/api/tournaments/", ev_slug, "/divisions/", ftos(JF(dv, "id")), "/bracket"), 45); t = JAt(J(D(s), "trees"), 0); a = J(t, "rounds"); nr = JLen(a);
	if (!D(s)) { Fetching(V2(x, y), V2(w, FETCH), s, "THE BRACKET"); return y + FETCH; }
	if (!nr) { EmptyPanel(V2(x, y), V2(w, NOTE), "NO PLAYOFFS YET", "The bracket appears once the group stage is done.", 0, ""); return y + NOTE; }
	colw = (w - 260 * W) / nr; boxw = min(470 * W, colw - 56 * W); h = max(max(1, JLen(JAt(a, 0))) * 152 * W, 260 * W); top = y + 60 * W; l = strtoupper(JS(t, "name")); Label(V2(x, y), l == "" ? "PLAYOFFS" : l, 12.5 * W, 0.3, C_ACCENT);
	for (rd = 0; rd < nr; rd++) { i = nr - rd; THead(); ttr = 0.08; TextAt(V2(x + rd * colw, y + 24 * W), i == 1 ? "FINAL" : i == 2 ? "SEMIFINALS" : i == 3 ? "QUARTERFINALS" : strcat("ROUND ", ftos(rd + 1)), 24 * W, C_FG2); }
	hue = TourHue(ev_slug); wi = 0;
	for (rd = 0; rd < nr; rd++) {
		n = JLen(JAt(a, rd)); slot = h / max(1, n); bx = x + rd * colw;
		for (i = 0; i < n; i++) {
			m = JAt(JAt(a, rd), i); by = top + slot * i + (slot - 120 * W) / 2; e = ViewIn(1 + rd * 2 + i, 0.05, 0.6); o = PushA(e); fin = FixDone(JS(m, "status")); any = (fin || JS(m, "status") == "live"); won = JF(m, "winner_team_id");
			if (rd + 1 < nr) {
				next = h / max(1, JLen(JAt(a, rd + 1))); ry = top + next * floor(i / 2) + next / 2; k = fin ? 2.5 : 1.5; nx = (bx + boxw + bx + colw) / 2; c = fin ? hue : C_WHITE; e = PushA(fin ? 0.86 : 0.157);
				Fill(V2(bx + boxw, by + 60 * W), V2(nx - bx - boxw, k), c, 1); Fill(V2(nx, min(by + 60 * W, ry)), V2(k, fabs(ry - by - 60 * W)), c, 1); Fill(V2(nx, ry), V2(bx + colw - nx, k), c, 1); PopA(e); e = ViewIn(1 + rd * 2 + i, 0.05, 0.6);
			}
			b = V2(bx + 14 * W * (1 - e), by); Box(b, V2(boxw, 120 * W), FixMine(m) ? '0.180 0.102 0.090' : C_BOX);
			for (k = 0; k < 2; k++) {
				sd = J(m, k ? "team2" : "team1"); ry = b_y + k * 60 * W; if (k) Fill(V2(b_x, ry), V2(boxw, 1), C_WHITE, 0.031); c0 = (fin && won && won == JF(sd, "id"));
				TSide(b_x + 12 * W, ry + 30 * W, boxw - 64 * W, sd, c0, 25 * W); THead(); TextIn(V2(b_x, ry), V2(boxw - 16 * W, 60 * W), any ? ftos(JF(m, k ? "t2_map_wins" : "t1_map_wins")) : "-", 32 * W, RIGHT, c0 ? C_WIN : C_DIM);
				if (rd == nr - 1 && !i && c0) wi = sd;
			}
			PopA(o);
		}
	}
	o = PushA(ViewIn(2 + nr * 2, 0.05, 0.8)); b = V2(x + nr * colw + 20 * W, top + h / 2 - 110 * W); s = 220 * W; c0 = b_x + 110 * W; PicT(b - V2(80 * W, 80 * W), V2(380 * W, 380 * W), "glow-white", C_GOLD, wi ? 0.2 : 0.06);
	if (wi) PicT(V2(c0 - 70 * W, b_y - 160 * W), V2(140 * W, 260 * W), "relic-beam", C_GOLD, 0.45 + 0.15 * sin(ui_t * 1.5));
	Nine(b, V2(s, s), 14 * W, "rr-ink", C_WHITE, 0.85); Nine(b, V2(s, s), 14 * W, "rim-white", C_GOLD, wi ? 0.6 : 0.2); LabelIn(b + V2(0, 22 * W), V2(s, CapH(13 * W)), "CHAMPION", 13 * W, 0.4, CENTER, C_GOLD);
	if (!wi) { THead(); TextIn(b + V2(0, 96 * W), V2(s, CapH(26 * W)), "?", 26 * W, CENTER, C_FAINT); BodyIn(b + V2(0, 150 * W), V2(s, CapH(15 * W)), "To be decided", 15 * W, CENTER, C_DIM); }
	else {
		l = TsName(wi); sd = J(wi, "clan"); Banner(V2(c0 - 40 * W, b_y + 46 * W), V2(80 * W, 90 * W), l, JS(sd, "team"), JF(sd, "topcolor"), JF(sd, "bottomcolor"), 0.3);
		l = strtoupper(l); THead(); k = FitPx(l, 27 * W, 200 * W, 0.6); TextIn(b + V2(10 * W, 150 * W), V2(200 * W, CapH(k)), Fit(l, k, 200 * W), k, CENTER, C_WHITE); PicT(V2(c0 - 8 * W, b_y + 186 * W), V2(16 * W, 16 * W), "icon-star-fill", C_GOLD, 1);
	}
	PopA(o); return top + h + 20 * W;
};
float(float x, float y, float w) StatTab = {
	local float n, cw, cx, u, dv; local string s, c;
	s = DivNames(); n = Parts(s); c = "GENERAL|WEAPON CONTROL|ITEM CONTROL"; cw = PickW(c, 44 * W); cx = x; dv = 0; if (n < 2) ev_sdiv = 0; ev_sdiv = bound(0, ev_sdiv, n);
	if (n > 1) { u = PickRow(V2(x, y), 44 * W, strcat("ALL|", s), ev_sdiv, TP_SDIV, ""); if (u + 30 * W + cw > w) y += 54 * W; else cx = x + w - cw; if (ev_sdiv) dv = JF(JAt(J(ev_d, "divisions"), ev_sdiv - 1), "id"); }
	pick_soft = n > 1; PickRow(V2(cx, y), 44 * W, c, st_catn, P_LCAT, ""); return StatsTable(x, y + 62 * W, w, strcat("/api/tournaments/", ev_slug, "/leaderboard?division_id=", ftos(dv)), 1);
};
float(float t) TeamH = { return TsSolo(t) ? 103 * W : 103 * W + 23 * W + max(1, ceil(JLen(J(t, "roster")) / 3)) * 70 * W + 7 * W; };
void(vector p, vector z, float t, float st) TeamCard = {
	local float solo, me, id, i, n, nx, room, cw, px, top, r, hid, cap, y; local string s, d; local vector q;
	solo = TsSolo(t); me = TsMine(t); id = solo ? Do(A_PLAYER, TsName(t), 0) : 0; if (id) Grow(id, p, z); Box(p, z, me ? '0.180 0.102 0.090' : C_BOX);
	if (!me) { Clip(p + '1 1 0', V2(z_x - 2, 103 * W - 1)); Card(p + '1 1 0', V2(z_x - 2, solo ? 103 * W - 2 : 103 * W - 1 + 2 * RAD), (id && Hot(id)) ? C_BOXHOT : Mix(C_BOX, C_BOXHOT, 0.5), 1); ClipEnd(); }
	TsBadge(p_x + 23 * W, p_y + 51.5 * W, 80 * W, t); nx = p_x + 44 * W + TsBadgeW(80 * W, t); room = p_x + z_x - 120 * W - nx; s = solo ? TsName(t) : strtoupper(TsName(t)); THead(); ttr = 0.02; px = FitPx(s, 40 * W, room, 0.55); top = p_y + (103 * W - CapH(px) - 13 * W - CapH(14 * W)) / 2;
	TextAt(V2(nx, top), Fit(s, px, room), px, C_WHITE); d = ""; n = JLen(J(ev_d, "divisions")); for (i = 0; i < n; i++) { r = JAt(J(ev_d, "divisions"), i); if (JF(r, "id") == JF(t, "division_id")) d = JS(r, "name"); }
	s = JF(t, "seed") ? strcat("SEED ", ftos(JF(t, "seed"))) : ""; LabelFit(V2(nx, top + CapH(px) + 13 * W), strcat(s, (s != "" && d != "") ? "  -  " : "", d), 14 * W, 0.26, room, C_DIM);
	n = JLen(st); for (i = 0; i < n; i++) { r = JAt(st, i); if (JF(r, "team_id") == JF(t, "id")) { Record(p_x + z_x - 23 * W, p_y + 51.5 * W, 31 * W, JF(r, "wins"), JF(r, "losses")); break; } }
	if (!solo) {
		n = JLen(J(t, "roster")); cw = (z_x - 46 * W) / 3; cap = JF(J(t, "clan"), "captain_id"); y = p_y + 126 * W; if (!n) BodyIn(V2(p_x + 23 * W, y), V2(z_x, 54 * W), "No players named yet.", 15 * W, LEFT, C_DIM);
		for (i = 0; i < n; i++) {
			r = JAt(J(t, "roster"), i); s = JS(r, "username"); hid = Do(A_PLAYER, s, 0); q = V2(p_x + 23 * W + Mod(i, 3) * cw, y + floor(i / 3) * 70 * W); room = cw - 74 * W; me = (cap && JF(r, "user_id") == cap); THead(); ttr = 0.02; px = FitPx(s, 27 * W, room, 0.6); top = q_y + (54 * W - CapH(px) - (me ? 9 * W + CapH(11.5 * W) : 0)) / 2;
			Face(q, 54 * W, JS(r, "avatar_id"), 0); Name(V2(q_x + 68 * W, top), Fit(s, px, room), px, Hot(hid) ? C_HOT : C_WHITE); if (me) Label(V2(q_x + 68 * W, top + CapH(px) + 9 * W), "CAPTAIN", 11.5 * W, 0.2, C_GOLD); Hit(hid, q, V2(cw, 54 * W));
		}
	}
	if (TsMine(t)) Nine(p, z, RAD, "rim-accent", C_WHITE, 1);
	if (id) { Hit(id, p, z); GrowEnd(); }
};
float(float x, float y, float w) TeamTab = {
	local float s, a, n, i, t, drawn, dv, st, k, cw, h, o, e, prev, ph;
	s = Get(strcat("/api/tournaments/", ev_slug, "/teams"), 60); a = J(D(s), "items"); n = JLen(a); if (!a) { Fetching(V2(x, y), V2(w, FETCH), s, "TEAMS"); return y + FETCH; }
	drawn = 0; dv = 0; st = 0; for (i = 0; i < n; i++) if (JF(JAt(a, i), "division_id")) drawn = 1;
	if (drawn && JLen(J(ev_d, "divisions"))) { dv = JF(DivNow(), "id"); y = DivPick(x, y); st = J(D(Get(strcat("/api/tournaments/", ev_slug, "/divisions/", ftos(dv), "/standings"), 45)), "standings"); }
	k = 0; cw = (w - 16 * W) / 2; prev = 0;
	for (i = 0; i <= n; i++) {
		t = i < n ? JAt(a, i) : 0; if (t && dv && JF(t, "division_id") != dv) continue;
		if (t && !prev) { prev = t; continue; }
		if (!prev) continue;
		h = TeamH(prev); if (t) h = max(h, TeamH(t)); e = ViewIn(1 + min(k, 12), 0.04, 0.6); o = PushA(e); ph = y + 12 * W * (1 - e);
		if (y < CH && y + h > 0) { TeamCard(V2(x, ph), V2(cw, h), prev, st); if (t) TeamCard(V2(x + cw + 16 * W, ph), V2(cw, h), t, st); }
		PopA(o); y += h + 16 * W; k += 2; prev = 0;
	}
	if (!k) { EmptyPanel(V2(x, y), V2(w, NOTE), "NO TEAMS YET", "They appear here as they sign up.", 0, ""); return y + NOTE; }
	return y;
};

// --- its frame

void(float x, float y, float w) PhaseTrack = {
	local float i, pl, tot, po, pd, cur, pw, now, past, fill; local string st, s; local vector p, z;
	st = JS(ev_d, "status"); pl = 0; tot = 0; po = 0; pd = 0; for (i = 0; i < ev_n; i++) { now = JAt(ev_f, i); past = FixDone(JS(now, "status")); if (JS(now, "stage") == "group") { tot++; pl += past; } else { po++; pd += past; } }
	cur = st == "completed" ? 4 : st == "signup" ? 0 : (po || st == "playoffs") ? 2 : 1; pw = (w - 18 * W) / 4; z = V2(pw, 96 * W);
	for (i = 0; i < 4; i++) {
		p = V2(x + i * (pw + 6 * W), y); past = i < cur; now = i == cur; fill = 0;
		if (i == 0) s = past ? "Closed" : On(ev_d, "signup_closes_at") != "" ? strcat("Closes ", DDate(On(ev_d, "signup_closes_at"))) : "Open";
		else if (i == 1) { s = tot ? strcat(ftos(pl), " of ", ftos(tot), " played") : "Draw pending"; fill = tot ? pl / tot : 0; }
		else if (i == 2) { s = po ? strcat(ftos(pd), " of ", ftos(po), " played") : "After the groups"; fill = po ? pd / po : 0; }
		else s = st == "completed" ? "Crowned" : On(ev_d, "ends_at") != "" ? DDate(On(ev_d, "ends_at")) : "TBD";
		Box(p, z, now ? C_BOXHOT : C_BOX);
		if (now) { if (fill > 0) Card(p, V2(max(8 * W, pw * fill), z_y), C_ACCENT, 0.18); Fill(p + V2(0, 93 * W), V2(pw, 3 * W), C_ACCENT, 1); PicT(p + V2(0, 60 * W), V2(pw, 70 * W), "glow-white", C_ACCENT, 0.25); }
		else if (past) Fill(p + V2(0, 93 * W), V2(pw, 3 * W), C_ACCENT, 0.51);
		Label(p + V2(18 * W, 14 * W), Two(i + 1), 10 * W, 0.3, now ? C_HOT : C_FAINT); if (past) PicT(p + V2(pw - 36 * W, 12 * W), V2(22 * W, 22 * W), "icon-check", C_ACCENT, 1); else if (now) Disc(p_x + pw - 25 * W, p_y + 23 * W, 5 * W + 1.5 * W * (2 * PulseK() - 1), C_HOT, 1);
		THead(); TextAt(p + V2(18 * W, 34 * W), Part("REGISTRATION|GROUP STAGE|PLAYOFFS|CHAMPION", i), 22 * W, now ? C_WHITE : past ? C_FG2 : C_DIM); TBody(); TextAt(p + V2(18 * W, 66 * W), s, 13 * W, now ? C_FG2 : C_DIM);
	}
};
float(float x, float y, float w) EventHead = {
	local float top, e, o, h, k, full, y0, y1, b, ly, px, left, tw, cx, cy; local vector hue; local string s;
	top = y - 26 * W; e = HeadIn_(0, 0, 0.8); o = PushA(e); ev_fold = Ease(ev_fold, pg_tab[SCR_EVENT] == 0, ui_dt, 9); k = ev_fold; h = (137 + 293 * k) * W; full = Clamp01(k * 2 - 1); hue = TourHue(ev_slug);
	TourBand(top, 1250 * W, hue, 1); y0 = top + h * 0.5; y1 = top + h + 90 * W; Fill(V2(0, top), V2(CW, CH - top), '0.0235 0.0235 0.0392', 0.43); PicT(V2(0, y0), V2(CW, y1 - y0), "ramp", '0.0235 0.0235 0.0392', 0.72); if (y1 < CH) Fill(V2(0, max(0, y1)), V2(CW, CH - max(0, y1)), '0.0235 0.0235 0.0392', 0.72);
	PicT(V2(x - 260 * W, top - 40 * W), V2(w * 0.75 + 260 * W, h + 60 * W), "glow-white", C_BLACK, 0.85); PicT(V2(x + w - 380 * W, top + 60 * W), V2(520 * W, 260 * W), "glow-white", C_BLACK, 0.7); Embers(V2(0, top), V2(CW, h), 20, 1); ly = top + 56 * W;
	if (full > 0) { b = PushA(full); StatusPill(V2(x, ly), 22 * W, JS(ev_d, "status")); ly = Lockup(V2(x, ly + 46 * W), w * 0.62, JS(ev_d, "name"), hue, (44 + 18 * k) * W, OpenT(), 0) + 24 * W; Label(V2(x, ly), TourWhat(ev_d), 13.5 * W, 0.3, C_FG2); TBody(); TextAt(V2(x, ly + 26 * W), TourDates(ev_d), 16 * W, C_DIM); PopA(b); }
	else { b = PushA(Clamp01(1 - k * 2)); ly = top + 34 * W; StatusPill(V2(x, ly), 22 * W, JS(ev_d, "status")); ly += 37 * W; s = strtoupper(JS(ev_d, "name")); THead(); ttr = 0.02; px = FitPx(s, 61 * W, w * 0.66, 0.5); TextAt(V2(x, ly + (CapH(61 * W) - CapH(px)) / 2), s, px, C_WHITE); Label(V2(x, ly + CapH(61 * W) + 15 * W), TourWhat(ev_d), 13.5 * W, 0.28, C_FG2); PopA(b); }
	left = TourCountsTo(ev_s, ev_d); if (left > 0) { tw = 68 * W; cx = x + w - (4 * tw + 3 * tw * 0.16) / 2; cy = top + (42 + 108 * k) * W; LabelIn(V2(cx - 200 * W, cy - 4 * W), V2(400 * W, CapH(12 * W)), tc_says, 12 * W, 0.3, CENTER, C_DIM); CountTiles(1, ev_slug, cx, cy + 18 * W, left, tw, 68 * W); }
	if (full > 0) { b = PushA(OutCubic(full)); Clip(V2(0, top), V2(CW, h)); PhaseTrack(x, top + 324 * W, w); ClipEnd(); PopA(b); }
	PopA(o); return top + h + 10 * W;
};
string() EventTabs = { return "INFORMATION|STANDINGS|FIXTURES|PLAYOFFS|STATISTICS|TEAMS"; };
string() EventSubs = { return ""; };
void() EventPage = {
	local float x, y, w, i, n, t, u;
	if (ev_slug != pg_arg) { ev_slug = pg_arg; ev_div = 0; ev_sdiv = 0; ev_round = 0; ev_tab = 0; ev_fold = pg_tab[SCR_EVENT] == 0; rd_g = -1; }
	x = Margin(); w = CW - 2 * x; y = BAR_H + 26 * W - sc_pos; ev_s = Get(strcat("/api/tournaments/", ev_slug), 45); ev_d = D(ev_s);
	if (!ev_d) { i = PushA(0.4); TourBand(y - 26 * W, 430 * W, TourHue(ev_slug), 1); PopA(i); Fetching(V2(x, y), V2(w, FETCH), ev_s, "THE TOURNAMENT"); sc_max = 0; return; }
	ev_my = JF(J(D(Get(strcat("/api/tournaments/", ev_slug, "/mine"), 60)), "team"), "id"); ev_fs = Get(strcat("/api/tournaments/", ev_slug, "/fixtures?stage=all"), 30); ev_f = J(D(ev_fs), "items"); ev_n = JLen(ev_f); ev_on = TourOn(JS(ev_d, "status")); ev_po = JS(ev_d, "status") == "completed";
	n = JLen(J(ev_d, "divisions")); for (i = 0; i < n; i++) if (JLen(J(JAt(J(ev_d, "divisions"), i), "playoff_trees"))) ev_po = 1;
	if (pg_tab[SCR_EVENT] == 3 && !ev_po) pg_tab[SCR_EVENT] = ev_tab;      // no bracket yet
	t = ev_tab = pg_tab[SCR_EVENT]; y = EventHead(x, y, w) + 24 * W;
	if (t == 0) y = InfoTab(x, y, w); else if (t == 1) y = StandTab(x, y, w); else if (t == 2) y = FixTab(x, y, w); else if (t == 3) y = PlayTab(x, y, w); else if (t == 4) y = StatTab(x, y, w); else y = TeamTab(x, y, w);
	ScrollEnd(y + 20 * W);
};
void() TourSwitch = {      // the circuit or one of them; from the one to the other what's left slides off, as it was, under a sweep of light
	local float u, o, vt, gt, sp, sm, st; local string pa;
	u = InOutCubic(Clamp01((ui_t - sw_t0) / 0.6));
	if (u < 1) {
		o = PushA(1 - u); vt = view_t0; gt = go_t0; sp = sc_pos; sm = sc_max; st = sc_to; pa = pg_arg; view_t0 = go_t0 = ui_t - 10; sc_pos = 0; ui_inert = 1; ui_ox = -sw_dir * 80 * W * u;
		if (sw_dir > 0) TournPage(); else if (ev_slug != "") { pg_arg = ev_slug; EventPage(); }
		PopA(o); view_t0 = vt; go_t0 = gt; sc_pos = sp; sc_max = sm; sc_to = st; pg_arg = pa; ui_inert = 0;
	}
	ui_ox = sw_dir * 120 * W * (1 - u); if (scr == SCR_EVENT) EventPage(); else TournPage(); ui_ox = 0;
	if (u < 1) PicT(V2(sw_dir > 0 ? CW * (1.6 * u - 0.3) : CW * (1.3 - 1.6 * u), BAR_H - 6 * W), V2(CW * 0.3, 16 * W), "glow-line", TourHue(ev_slug), 0.8 * sin(u * 3.14159));
};

// --- the dialogs, the presses

void(float k) TourChal = {
	local float y;
	DlgBtn(Do(TP_SEND, "", 0), BTN_PRIMARY, "SEND CHALLENGE"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "CANCEL"); DialogBegin(560 * W, 204 * W, "CHALLENGE", strcat("VS ", strtoupper(tc_vs)), C_ACCENT, k); y = dg_p_y;
	Label(dg_p, "KICKOFF", 8 * W, 0.3, C_DIM); y += 18 * W; y += KoPicker(V2(dg_p_x, y), dg_z_x) + 14 * W; Label(V2(dg_p_x, y), strcat("YOUR LOCAL TIME  -  ", Until(KoIn())), 8 * W, 0.3, C_DIM);
	Para(V2(dg_p_x, y + 26 * W), strcat(tc_vs, " has to accept this time. The lobby opens 15 minutes before kickoff."), 12 * W, dg_z_x, 17 * W, C_FG2); DialogEnd();
};
void(float k) TourOff = {
	DlgBtn(Do(CP_OFFGO, "", 0), BTN_DANGER, "CANCEL MATCH"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "NEVER MIND"); DialogBegin(560 * W, 96 * W, "CANCEL THE MATCH", strcat("VS ", strtoupper(off_who)), C_LOSS, k);
	Para(dg_p, strcat("Scheduled for ", KoWhen(off_on), ". Both teams are told, with your reason; a new challenge is needed to play it."), 12 * W, dg_z_x, 17 * W, C_FG2); Field("reason", dg_p + V2(0, 48 * W), V2(dg_z_x, 40 * W), "WHY? (BOTH TEAMS SEE THIS)"); DialogEnd();
};
void() ChalSend = { Send("POST", off_path, strcat("{\"scheduled_on\":\"", substring(KoOn(), 0, 16), "\"}"), "/api/tournaments|/api/upcoming", ""); OverSet(""); Sound("confirm"); };
float(float k, string s, float f) TournPress = {
	if (k == TP_DIV) { if (ev_div != f) { ev_div = f; ev_round = 0; rd_g = -1; view_t0 = ui_t; } Sound("tick"); }
	else if (k == TP_SDIV) { ev_sdiv = f; st_page = 0; view_t0 = ui_t; Sound("tick"); }
	else if (k == TP_ROUND) { ev_round = f; Sound("tick"); }
	else if (k == TP_REGION) { tr_region = f; view_t0 = ui_t; Sound("tick"); }
	else if (k == TP_DIVCARD) { ev_div = f; ev_round = 0; rd_g = -1; pg_tab[SCR_EVENT] = 1; ViewNew(); Sound("tick"); }
	else if (k == TP_STAND) { Go(SCR_EVENT, s); pg_tab[SCR_EVENT] = 1; }
	else if (k == TP_CHAL) { off_path = Part(s, 0); tc_vs = Part(s, 1); KoFirst(); OverSet("tchal"); Sound("confirm"); }
	else if (k == TP_ANS) { Send("POST", s, "null", "/api/tournaments|/api/upcoming|/api/notifications", ""); Sound(f ? "confirm" : "back"); }
	else if (k == TP_OFF) { off_path = Part(s, 0); off_who = Part(s, 1); off_on = Part(s, 2); OverSet("toff"); FldSet("reason", ""); FldFocus("reason"); }
	else if (k == TP_SEND) ChalSend();
	else return 0;
	return 1;
};
