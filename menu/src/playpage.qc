// PLAY itself, after the client's pages/qwl_page_play.c, _dock.c and _maps.c: the modes, the picked one's
// queues and the custom game, your showcase, where you're matched along the foot, SEASON MAPS.

const float PY_MAPS = 200; const float PY_LADDER = 201; const float PY_CONT = 202; const float PY_CAP = 203; const float PY_TAB = 204; const float PY_SERVERS = 205;
const float SC_FORM = 15;

// --- a card of the mode's column: c_* say what's on it

string cd_glyph, cd_icon, cd_name, cd_sub, cd_does; vector cd_tone; float cd_quiet, cd_mine, cd_locked, cd_wait;
void(float id, vector p, vector z) PlCard = {
	local float k, bw, lit, ink, o, w, ic, x, right, ty, cap; local string s; local vector nc;
	k = cd_locked ? 0 : HotK(id); bw = z_y * 1.25; lit = cd_mine ? 1 : k; ink = lit > 0.5; if (!cd_locked) Hit(id, p, z);
	Grow(id, p, z); Clip(p + V2(bw, 0), V2(z_x - bw + 20, z_y)); Box(p, z, C_BOX); if (lit > 0.01) Card(p, z, C_WHITE, lit); ClipEnd(); Clip(p, V2(bw, z_y)); if (cd_quiet) Box(p, z, C_BOXHOT); else Card(p, z, cd_tone, 1); ClipEnd();
	if (cd_mine) PicT(p + V2(z_x - 36 * W, 14 * W), V2(20 * W, 20 * W), "icon-check", cd_tone, 1);
	if (cd_wait >= 0) {
		nc = cd_wait ? C_WIN : C_DIM; s = ftos(cd_wait); ic = 14 * W; w = 26 * W + ic + HeadW(s, 16 * W); x = p_x + z_x - (cd_mine ? 48 : 16) * W - w; Card(V2(x, p_y + 11 * W), V2(w, 26 * W), C_PILL, 1);
		PicT(V2(x + 10 * W, p_y + 17 * W), V2(ic, ic), "icon-users", nc, 1); HeadIn(V2(x + 16 * W + ic, p_y + 11 * W), V2(w, 26 * W), s, 16 * W, LEFT, nc);
	}
	nc = cd_quiet ? cd_tone : C_WHITE; if (cd_glyph != "") HeadIn(p, V2(bw, z_y), cd_glyph, 38 * W, CENTER, nc); else PicC(p_x + bw / 2, p_y + z_y / 2, 30 * W, 30 * W, cd_icon, nc, 1);
	Head(p + V2(bw + 26 * W, z_y / 2 - CapH(26 * W) - 6 * W), cd_name, 26 * W, ink ? C_INK : C_WHITE); Label(p + V2(bw + 26 * W, z_y / 2 + 8 * W), cd_sub, 12 * W, 0.2, cd_mine ? cd_tone : ink ? C_INK : C_FG2);
	if (k > 0.01) { o = PushA(k); cap = CapH(13 * W); right = p_x + z_x - 20 * W; ty = p_y + z_y - 16 * W - cap; Label(V2(right - 20 * W - LabelW(cd_does, 13 * W, 0.3), ty), cd_does, 13 * W, 0.3, C_INK); PicT(V2(right - 12 * W + 4 * W * k, ty + cap / 2 - 6 * W), V2(12 * W, 12 * W), "icon-chevron", C_INK, 1); PopA(o); }
	if (cd_locked && !cd_mine) Card(p, z, C_BG, 0.65); GrowEnd();
};
float() PlShut = { return waiting_known && !mm_enabled && !me_admin; };
void(float id, vector p, vector z, float q, float base) QueueCard = {
	cd_quiet = q >= QP; cd_tone = ModeRGB(base); cd_mine = 0; if (q_state == Q_SEARCH) cd_mine = in_q[q]; else if (q_state != Q_IDLE) cd_mine = (ss_mode == base && ss_qp == cd_quiet);
	cd_locked = (q_state != Q_IDLE && q_state != Q_SEARCH); cd_does = q_state == Q_IDLE ? "PLAY" : cd_mine ? "LEAVE" : "ADD"; cd_glyph = QGlyph(q); cd_icon = ""; cd_name = QName(q); cd_wait = waiting_known ? cd_quiet ? waiting_qp[base] : waiting_solo[base] : -1;
	if (cd_mine) cd_sub = q_state == Q_SEARCH ? "IN QUEUE" : "MATCH FOUND"; else { cd_sub = cd_quiet ? "ONE MAP  -  NO POINTS" : "BEST OF 3"; if (base != 0 && base != 1) cd_sub = strcat(cd_quiet ? "AUTO-FILLED  -  " : "SOLO  -  AUTO-FILLED  -  ", cd_sub); }
	if (q_state == Q_IDLE && PlShut()) { cd_locked = 1; cd_glyph = ""; cd_icon = "icon-pause"; cd_sub = "PAUSED"; cd_wait = -1; } PlCard(id, p, z);
};
void(vector p, vector z, float base) CustomCard = {
	cd_quiet = 0; cd_mine = 0; cd_locked = q_state != Q_IDLE; cd_does = cu_id ? "OPEN" : "CREATE"; cd_tone = CuTone(); cd_glyph = ""; cd_icon = "icon-lock"; cd_name = CuTakes(ModeId(base)) ? strcat("CUSTOM ", ModeLabel(base)) : "CUSTOM GAME";
	cd_sub = cu_id ? "YOUR LOBBY" : "PRIVATE LOBBY  -  INVITE ONLY  -  NO POINTS"; cd_wait = -1; PlCard(Do(CU_MAKE, "", base), p, z);
};
void(float id, vector p, float d, string icon, string name) ToolBtn = { Grow(id, p, V2(d, d)); Box(p, V2(d, d), C_BOX); PicC(p_x + d / 2, p_y + d / 2, 20 * W, 20 * W, icon, C_WHITE, 1); Hit(id, p, V2(d, d)); GrowEnd(); Tip(id, name); };
void(float m, float x, float bottom) LeftColumn = {
	local float w, ch, gap, y, n, id, ic, d; local vector p;
	w = 470 * W; ch = 104 * W; gap = 12 * W; d = 48 * W; y = bottom - 150 * W - 3 * (ch + gap) - d; Head(V2(x, y), ModeLabel(m), 84 * W, C_WHITE);
	n = (waiting_known && !mm_enabled); Label(V2(x, y + 98 * W), !n ? "SELECT A QUEUE" : PlShut() ? "MATCHMAKING IS PAUSED" : "PAUSED  -  ADMIN BYPASS", 15 * W, 0.3, n ? C_GOLD : ModeRGB(m)); y += 150 * W;
	QueueCard(H_CARD, V2(x, y), V2(w, ch), m, m); y += ch + gap; if (HasQP(m)) { QueueCard(H_CARD + 1, V2(x, y), V2(w, ch), m + QP, m); y += ch + gap; } CustomCard(V2(x, y), V2(w, ch), m); y += ch + gap;
	if (m == 0) { p = V2(x, y); id = Do(PO_OPEN, "", 0); ic = d - 14 * W; Grow(id, p, V2(150 * W, d)); Box(p, V2(150 * W, d), Hot(id) ? C_BOXHOT : C_BOX); SubPic(p + V2(8 * W, 7 * W), V2(ic, ic), "orb-hud", '0 0 0', '0.5 1 0', C_WHITE, 1); Label(p + V2(14 * W + ic, d / 2 - CapH(11 * W) / 2), "THE ORB", 11 * W, 0.24, C_WHITE); Hit(id, p, V2(150 * W, d)); GrowEnd(); }
	ToolBtn(Do(PY_MAPS, "", 0), V2(x + w - 2 * d - gap, y), d, "icon-map", "SEASON MAPS"); ToolBtn(Do(PY_LADDER, "", m), V2(x + w - d, y), d, "icon-ladder", strcat(ModeLabel(m), " LADDER"));
};

// --- your showcase

float sf_n, sf_streak, sf_st; float sf_m[SC_FORM];
void(float m) ScFormOf = {      // the mode's last ranked games this season, newest first
	local float s, a, i, n, g, w, un;
	sf_n = 0; sf_streak = 0; sf_st = 1; if (me_name == "" || mocked) return; i = SeasonNow(); if (!i) return;
	s = Get(strcat("/api/user/", uri_escape(me_name), "/matches?limit=20&season_id=", ftos(i), "&mode=", ModeId(m)), 60); sf_st = doc_st[s]; a = J(D(s), "items"); n = JLen(a); un = 1;
	for (i = 0; i < n && sf_n < SC_FORM; i++) { g = JAt(a, i); if (JS(g, "type") != "solo") continue; w = JF(g, "won"); if (un && (!sf_streak || (sf_streak > 0) == w)) sf_streak += w ? 1 : -1; else un = 0; sf_m[sf_n] = g; sf_n++; }
};
void(float x, float y, string v, vector c, string label) Figure = {
	local float w; w = max(HeadW(v, 28 * W), LabelW(label, 8 * W, 0.3)); HeadIn(V2(x, y), V2(w, CapH(28 * W)), v, 28 * W, CENTER, c); LabelIn(V2(x, y + CapH(28 * W) + 12 * W), V2(w, CapH(8 * W)), label, 8 * W, 0.3, CENTER, C_DIM);
};
float(float t, float at) ScIn = { return t < 0 ? 1 : OutCubic(Clamp01((t - 0.08 - at) / 0.34)); };
void(float cx, float foot, float hh, float t) ArrivalLight = {
	local float out, up, a, al, top, bot, mid, h, w, span, i, r0, r1, r2, bw, x, d, bh, y, len, sz, u, k, since;
	if (t < 0.28 || t > 2.3) return;
	out = 1 - Clamp01((t - 0.38) / 1.2); up = OutCubic(Clamp01((t - 0.28) / 0.1)); a = out * out; al = 1 - Clamp01((t - 0.38) / 2.1); al = al * al; top = foot - hh * 1.25; bot = foot + 40 * W; mid = (top + bot) / 2; w = hh * 0.38; span = hh * 0.65; k = 0.05 + 0.95 * up; top = mid - (mid - top) * k; bot = mid + (bot - mid) * k; h = bot - top; ui_add = 1;
	for (i = 0; i < 5; i++) { r0 = Hash(i * 131 + 7919); r1 = Hash(i * 131 + 15838); r2 = Hash(i * 131 + 23757); bw = i ? w * (0.2 + 0.25 * r1) : w; x = i ? cx + (Mod(i, 2) ? -1 : 1) * (w * 0.5 + w * (0.1 + 0.3 * r0)) : cx; d = fabs(x - cx) / (span / 2); bh = h * (1 - 0.55 * min(1, d)) * (1 + 0.12 * sin(t * (4 + 2 * r1) + i)); x += w * 0.08 * sin(t * (3 + 2 * r0) + i); PicT(V2(x - bw / 2, top + (h - bh) / 2 + h * 0.03 * sin(t * (5 + 3 * r1) + i)), V2(bw, bh), "light-band", C_WHITE, (i ? 0.18 + 0.14 * r2 : 0.6) * (0.6 + 0.4 * sin(t * (5 + 3 * r2) + i * 2.1)) * a); }
	PicC(cx, mid, w * 2.6, w * 2.6, "glow-white", C_WHITE, 0.14 * a);
	for (i = 0; i < 14; i++) { r0 = Hash(i * 131 + 39595); r1 = Hash(i * 131 + 47514); len = h * (0.03 + 0.05 * r1); y = top + Mod(r0 * h + t * 40 * W * (0.5 + r1), h - len); PicT(V2(cx + (r0 - 0.5) * span * 0.9 - W, y), V2(2 * W, len), "light-band", C_WHITE, (0.08 + 0.08 * r1) * al); }
	for (i = 0; i < 18; i++) { r0 = Hash(i * 131 + 63352); r1 = Hash(i * 131 + 71271); r2 = Hash(i * 131 + 79190); sz = (8 + 20 * r1) * W; u = Mod(r2 + t * (0.06 + 0.08 * r0), 1); x = cx + (r0 - 0.5) * span - sz * 0.38; y = bot - u * h - sz / 2; k = sin(u * 3.14159) * al; if (r2 > 0.5) Fill(V2(x, y), V2(sz * 0.76, sz), C_WHITE, 0.086 * k); else { d = 1; k *= 0.196; Fill(V2(x, y), V2(sz * 0.76, d), C_WHITE, k); Fill(V2(x, y + sz - d), V2(sz * 0.76, d), C_WHITE, k); Fill(V2(x, y + d), V2(d, sz - 2 * d), C_WHITE, k); Fill(V2(x + sz * 0.76 - d, y + d), V2(d, sz - 2 * d), C_WHITE, k); } }
	for (i = 0; i < 12; i++) { r0 = Hash(i * 131 + 95028); r1 = Hash(i * 131 + 102947); r2 = Hash(i * 131 + 110866); since = t - 0.28 - 0.1 * (1 + 3 * r2); if (since <= 0) continue; u = 1 - Clamp01(since / 1.6); k = Clamp01(since / 0.2) * u * u * (3 - 2 * u); y = mid + h * (0.35 - 0.5 * r1) - since * 90 * W * (0.6 + 0.8 * r0); x = cx + (r0 - 0.5) * span + 10 * W * sin(t * (2 + 2 * r1) + i); sz = (4 + 6 * r2) * W; if (!Mod(i, 3)) k *= 0.55 + 0.45 * sin(t * (14 + 8 * r1) + i); PicC(x, y, sz * 3, sz * 3, "glow-white", C_WHITE, 0.35 * k); Disc(x, y, sz / 4, C_WHITE, 0.9 * k); }
	ui_add = 0;
};
void(vector p, vector z, float top, float e, float t) ScStage = {
	local float cx, foot, hh, n, b; local vector mc;
	mc = ModeRGB(mode_pick); cx = p_x + z_x / 2; foot = p_y + z_y - 30 * W; hh = min(540 * W, foot - top); Clip(p, z); ui_add = 1; PicC(cx, p_y + z_y * 0.45, z_x * 1.5, z_y * 1.2, "glow-white", mc, 0.16); PicT(V2(p_x, foot - 2 * W), V2(z_x, 4 * W), "line-fade", C_WHITE, 0.18); PicC(cx, foot - hh * 0.45, hh * 1.3, hh * 1.2, "glow-white", mc, 0.14); PicC(cx, foot, hh * 0.7, 60 * W, "glow-white", mc, 0.35); ui_add = 0; ClipEnd();
	Clip('0 0 0', V2(CW, p_y + z_y)); b = PushA(OutCubic(Clamp01((t - 0.36) / 0.72))); Hero(cx, foot, hh, 0, mc, he_worn); PopA(b); ArrivalLight(cx, foot, hh, t); ClipEnd();
};
void(float x, float y, float m, float t) ScStanding = {      // your tier, points and place, beside your card
	local float nx, ty, py, pc, o, k, ti, g, w; local string s;
	pc = CapH(20 * W); k = ScIn(t, 0); o = PushA(k); nx = x + 120 * W + 36 * W * (1 - k); ty = y + (400 / 3 * W - (CapH(30 * W) + 66 * W + pc)) / 2 + CapH(30 * W) + 12 * W; py = ty + 54 * W; ti = TierOf(st_elo[m]); g = st_w[m] + st_l[m]; w = JF(D(Get("/api/season", 300)), "placement_games");
	if (!st_played[m] || !st_rank[m]) { Pic(V2(nx - 4 * W, ty), V2(44 * W, 44 * W), "tier-unranked", 1); Label(V2(nx + 50 * W, ty + 22 * W - CapH(15 * W) / 2), st_played[m] ? "IN PLACEMENT" : "UNRANKED", 15 * W, 0.25, C_FG2); s = !st_played[m] ? "NO RANKED GAMES IN THIS MODE YET" : strtoupper(Placement(g, w)); Label(V2(nx, py + pc / 2 - CapH(11 * W) / 2), s, 11 * W, 0.25, C_FG2); PopA(o); return; }
	TierBadge(V2(nx - 4 * W, ty), 44 * W, ti, 1); Label(V2(nx + 50 * W, ty + 22 * W - CapH(15 * W) / 2), TierName(ti), 15 * W, 0.25, TierRGB(ti)); s = Thousands(st_elo[m]); Head(V2(nx, py), s, 20 * W, C_WHITE); nx += HeadW(s, 20 * W) + 8 * W; Label(V2(nx, py + pc - CapH(9 * W)), "POINTS", 9 * W, 0.3, C_DIM); nx += LabelW("POINTS", 9 * W, 0.3) + 16 * W;
	if (st_rank[m]) { Fill(V2(nx, py - 3 * W), V2(1, pc + 6 * W), C_WHITE, 0.086); s = strcat("#", ftos(st_rank[m])); nx += 16 * W; Head(V2(nx, py), s, 20 * W, st_rank[m] == 1 ? C_TGOLD : st_rank[m] == 2 ? C_SILVER : st_rank[m] == 3 ? C_BRONZE : C_WHITE); nx += HeadW(s, 20 * W) + 8 * W; Label(V2(nx, py + pc - CapH(9 * W)), strcat(ModeLabel(m), " LADDER"), 9 * W, 0.3, C_DIM); }
	PopA(o);
};
void(float x, float y, float w, float bottom, float m, float t) ScSeason = {
	local float g, i, n, px, o, k, z, fw, won; local string s; local vector b;
	g = st_w[m] + st_l[m]; y += max(0, (bottom - y - (60 * W + CapH(9 * W) + 32 * W)) / 2);
	for (i = 0; i < 4; i++) {
		k = ScIn(t, (1 + i) * 0.035); o = PushA(k); px = x + i * w / 4 + 36 * W * (1 - k);
		if (i == 0) Figure(px, y, g ? strcat(Num(100 * st_w[m] / g), "%") : "-", C_WHITE, "WIN RATE"); if (i == 1) Figure(px, y, st_played[m] ? strcat(ftos(st_w[m]), "-", ftos(st_l[m])) : "-", C_WHITE, "RECORD"); if (i == 2) Figure(px, y, sf_streak ? strcat(sf_streak > 0 ? "W" : "L", ftos(fabs(sf_streak))) : "-", sf_streak > 0 ? C_WIN : sf_streak < 0 ? C_LOSS : C_WHITE, "STREAK");
		if (i == 3) { s = st_qwlr[m] > 0 ? Fixed(st_qwlr[m], 2) : "-"; Figure(px, y, s, st_qwlr[m] > 0 ? QwlrRGB(st_qwlr[m]) : C_WHITE, "QWLR"); fw = max(HeadW(s, 28 * W), LabelW("QWLR", 8 * W, 0.3)); QwlrIcon(px + fw + 10 * W, y + CapH(28 * W) / 2, 28 * W, st_qwlr[m] > 0 ? st_qwlr[m] : -1); } PopA(o);
	}
	y += 60 * W; n = min(sf_n, floor((w + 5 * W) / (27 * W))); k = ScIn(t, 0.175); o = PushA(k); Label(V2(x + 36 * W * (1 - k), y), n ? strcat("LAST ", ftos(n)) : "LAST GAMES", 9 * W, 0.32, C_FG2); y += CapH(9 * W) + 10 * W; if (!n) Head(V2(x + 36 * W * (1 - k), y + 11 * W - CapH(20 * W) / 2), "-", 20 * W, C_WHITE); PopA(o);
	for (i = 0; i < n; i++) { k = ScIn(t, 0.175 + i * 0.02); o = PushA(k); z = 22 * W * (0.6 + 0.4 * k); b = V2(x + i * 27 * W + 11 * W - z / 2, y + 11 * W - z / 2); won = JF(sf_m[n - 1 - i], "won"); Nine(b, V2(z, z), 3 * W, "rr-white", won ? C_WIN : C_LOSS, 1); HeadIn(b, V2(z, z), won ? "W" : "L", 12 * W, CENTER, C_BG); PopA(o); }
};
void(float x, float y, float bottom, float t) ScGames = {
	local float o, k, gh, i, j, n, g, id, d, w, won, us, them, l1, l2, tx, rx, a, l; local string s, maps, ago; local vector p, z;
	w = 270 * W; k = ScIn(t, 0.07); o = PushA(k); tx = x + 36 * W * (1 - k); Label(V2(tx, y), "LATEST GAMES", 9 * W, 0.32, C_FG2); y += CapH(9 * W) + 14 * W; if (!sf_n) Label(V2(tx, y + 4 * W), sf_st == 2 ? "NO GAMES IN THIS MODE YET" : sf_st == 3 ? "COULDN'T LOAD YOUR GAMES" : "LOADING...", 8 * W, 0.25, sf_st == 3 ? C_LOSS : C_DIM); PopA(o); gh = (bottom - y - 20 * W) / 5; z = V2(w, gh);
	for (i = 0; i < sf_n && i < 5; i++) {
		g = sf_m[i]; won = JF(g, "won"); k = ScIn(t, (3 + i) * 0.035); o = PushA(k); p = V2(x + 36 * W * (1 - k), y + i * (gh + 5 * W)); id = Do(A_MATCH, "", JF(g, "id")); tx = p_x + 18 * W; rx = p_x + w - 14 * W; l1 = p_y + gh / 2 - 8 * W; l2 = p_y + gh / 2 + 10 * W;
		Grow(id, p, z); Slip(p, z, 0); a = J(J(g, "series"), "score"); if (JLen(a) > 1) { us = json_get_float(JAt(a, 0)); them = json_get_float(JAt(a, 1)); } else { us = won; them = !won; } if (won != (us > them) && us != them) { d = us; us = them; them = d; }
		s = won ? "WON" : "LOST"; Head(V2(tx, l1 - CapH(15 * W) / 2), s, 15 * W, won ? C_WIN : C_LOSS); tx += HeadW(s, 15 * W) + 10 * W; Head(V2(tx, l1 - CapH(15 * W) / 2), strcat(ftos(us), "-", ftos(them)), 15 * W, C_WHITE); tx = p_x + 18 * W;
		a = J(g, "players"); n = JLen(a); d = 0; for (j = 0; j < n; j++) { l = JAt(a, j); if (JS(l, "username") == me_name && JF(l, "elo_before") && JF(l, "elo_after")) d = JF(l, "elo_after") - JF(l, "elo_before"); } if (d) { s = strcat(d > 0 ? "+" : "", ftos(d)); Head(V2(rx - HeadW(s, 14 * W), l1 - CapH(14 * W) / 2), s, 14 * W, d > 0 ? C_WIN : C_LOSS); }
		ago = strtoupper(Ago(JF(g, "received_at_in"), On(g, "received_at"))); d = LabelW(ago, 8 * W, 0.25); Label(V2(rx - d, l2 - CapH(8 * W) / 2), ago, 8 * W, 0.25, C_DIM); a = J(J(g, "series"), "maps"); n = min(3, JLen(a)); maps = ""; for (j = 0; j < n; j++) maps = strcat(maps, j ? "  -  " : "", JS(JAt(a, j), "map")); if (maps == "") maps = JS(g, "map"); LabelFit(V2(tx, l2 - CapH(8 * W) / 2), maps, 8 * W, 0.25, rx - d - 14 * W - tx, C_DIM);
		if (JF(g, "id") > 0) Hit(id, p, z); GrowEnd(); PopA(o);
	}
};
void(vector p, vector z, float top, float e, float t) Showcase = {
	local float x, gx, w, y, o, mt, nx, tw, out, b, ty; local string s;
	o = PushA(e); mt = ui_t - col_t0; if (ui_t - menu_t0 < 0.7) mt = ui_t - menu_t0 - 0.28; p_y += 14 * W * (1 - e); x = p_x + 324 * W; gx = p_x + z_x - 294 * W; w = gx - 24 * W - x; Box(p, z, C_BOX); Fill(p + V2(300 * W, 24 * W), V2(1, z_y - 48 * W), C_WHITE, 0.055); Fill(V2(gx - 24 * W, p_y + 24 * W), V2(1, z_y - 48 * W), C_WHITE, 0.055); ScStage(p, V2(300 * W, z_y), top, e, t);
	y = p_y + 26 * W; tw = Do(A_PLAYER, me_name, 0); Hit(tw, V2(x, p_y), V2(w, 169 * W)); PicC(x + 50 * W, y + 66.7 * W, 200 * W, 233 * W, "glow-white", TierRGB(TierOf(me_elo)), 0.22); Drop(V2(x, y), V2(100 * W, 133.3 * W), 18, 1); PCard(V2(x, y), V2(100 * W, 133.3 * W), "", me_avatar, me_cover, me_frame, 0);
	nx = x + 120 * W; ty = y + (133.3 * W - (CapH(30 * W) + 66 * W + CapH(20 * W))) / 2; tw = min(NameW(me_name, 30 * W), x + w - 30 * W - nx); NameFit(V2(nx, ty), me_name, 30 * W, tw + 1, C_WHITE); Flag(V2(nx + tw + 10 * W, ty + CapH(30 * W) / 2), 11, me_country);
	b = y; y += 155.3 * W; Fill(V2(x, y), V2(w, 1), C_WHITE, 0.055); y += 22 * W; Clip(V2(p_x + 300 * W + 1, p_y), V2(z_x - 300 * W - 1, z_y));
	if (mt < 0.14 && t > 0.7) { out = mt / 0.14; ui_inert = 1; tw = PushA((1 - out) * (1 - out)); nx = -40 * W * out * out; ScFormOf(col_prev); if (st_known) { ScStanding(x + nx, b, col_prev, -1); ScSeason(x + nx, y, w, p_y + z_y - 26 * W, col_prev, -1); } ScGames(gx + nx, p_y + 26 * W, p_y + z_y - 26 * W, -1); PopA(tw); ui_inert = 0; }
	ScFormOf(mode_pick); if (st_known) { ScStanding(x, b, mode_pick, mt); ScSeason(x, y, w, p_y + z_y - 26 * W, mode_pick, mt); } ScGames(gx, p_y + 26 * W, p_y + z_y - 26 * W, mt); ClipEnd(); PopA(o);
};

// --- where you're matched, along the foot

float dk_drag, dk_x, dk_w, dk_cap_at;
string(float i) ContId = { return i == 0 ? "eu" : i == 1 ? "na" : i == 2 ? "oce" : "sa"; };
string(float i) ContName = { return i == 0 ? "EUROPE" : i == 1 ? "N. AMERICA" : i == 2 ? "OCEANIA" : "S. AMERICA"; };
void(string cont, float cap) Matched = { Call(RQ_SETUP, "POST", "/api/me/matchmaking", strcat("{\"continent\":\"", cont, "\",\"ping_cap_ms\":", ftos(cap), "}")); if (cont != api_continent) { api_continent = cont; PingDrop(); } me_cap = cap; Sound("tick"); };
float cch_failed, cch_gx[2], cch_gw[2], cch_at[2];      // couldn't get them; the picked one's wash, gliding: PLAY's foot's, MATCHMAKING's
float(vector p, float ch, float px, string cont, float lock, float kind, float foot) ContChips = {      // the continents with servers from p, cont lit; foot: who's searching there, on the others. Where it ends (-1: none known yet)
	local float i, k, n, a, av, u, w, x, wt, id, on; local string s; local vector z;
	i = Get("/api/regions", 120); cch_failed = doc_st[i] == 3; a = J(D(i), "locations"); n = JLen(a); wt = foot ? J(D(Get("/api/queue/stats", 20)), "by_mode_continent") : 0; x = -1; w = 0; on = p_x;
	for (k = 0; k < 4; k++) { av = 0; for (u = 0; u < n; u++) if (JS(JAt(a, u), "continent") == ContId(k)) av = 1; if (!av) continue; w = LabelW(ContName(k), px, 0.2) + ch * 32 / 34; if (cont == ContId(k)) { if (ui_t - cch_at[foot] > 0.3) { cch_gx[foot] = on; cch_gw[foot] = w; } cch_at[foot] = ui_t; cch_gx[foot] = Ease(cch_gx[foot], on, ui_dt, 16); cch_gw[foot] = Ease(cch_gw[foot], w, ui_dt, 16); Nine(V2(cch_gx[foot], p_y), V2(cch_gw[foot], ch), ch * 6 / 34, "rr-accent-dim", C_WHITE, 1); } on += w + ch * 6 / 34; }
	for (k = 0; k < 4; k++) {
		av = -1; for (u = 0; u < n; u++) if (JS(JAt(a, u), "continent") == ContId(k)) av = max(av, JF(JAt(a, u), "available")); if (av < 0) continue;
		s = ContName(k); w = LabelW(s, px, 0.2) + ch * 32 / 34; z = V2(w, ch); on = cont == ContId(k); id = Do(kind, ContId(k), 0); LabelIn(p, z, s, px, 0.2, CENTER, on ? C_HOT : (!av || lock) ? C_FAINT : Hot(id) ? C_WHITE : C_FG2); if (av && !lock && !on) Hit(id, p, z);
		u = JF(J(wt, ModeId(mode_pick)), ContId(k)); if (!on && u > 0) { on = max(15 * W, HeadW(ftos(u), 10 * W) + 9 * W); Card(V2(p_x + w - on * 0.6, p_y - 6 * W), V2(on, 15 * W), C_WINDEEP, 1); HeadIn(V2(p_x + w - on * 0.6, p_y - 6 * W), V2(on, 15 * W), ftos(u), 10 * W, CENTER, C_WHITE); } x = p_x + w; p_x = x + ch * 6 / 34;
	}
	return x;
};
void(vector p, vector z, float u, float hot, float dim) CapTrack = { u = bound(0, u, 1); Nine(p, z, 3, "rr-surface-3", C_WHITE, 1); Nine(p, V2(max(6, z_x * u), z_y), 3, dim ? "rr-surface-row-hot" : "rr-accent", C_WHITE, 1); Disc(p_x + z_x * u, p_y + z_y / 2, hot ? 8 : 7, C_WHITE, 1); };
void(float x0, float x1, float e) Dock = {
	local float y, h, x, o, i, k, n, id, lock, w, cap; local string s; local vector c;
	h = 56 * W; y = PB - h; o = PushA(e); Fill(V2(0, y), V2(CW, h), C_BOX, 1); Fill(V2(0, y), V2(CW, 1), C_BOXRIM, 1); lock = q_state != Q_IDLE; x = x0; Label(V2(x, y + (h - CapH(10 * W)) / 2), "REGION", 10 * W, 0.25, C_DIM); x += LabelW("REGION", 10 * W, 0.25) + 14 * W;
	k = ContChips(V2(x, y + (h - 30 * W) / 2), 30 * W, 12 * W, api_continent, lock, PY_CONT, 1); if (k < 0) { s = cch_failed ? "COULDN'T GET THE SERVERS" : "FINDING THE SERVERS..."; Label(V2(x, y + (h - CapH(10 * W)) / 2), s, 10 * W, 0.2, cch_failed ? C_LOSS : C_FAINT); x += LabelW(s, 10 * W, 0.2); } else x = k;
	x += 26 * W; Fill(V2(x, y + 11 * W), V2(1, h - 22 * W), C_BOXRIM, 1); x += 26 * W; Label(V2(x, y + (h - CapH(10 * W)) / 2), "MAX PING", 10 * W, 0.25, C_DIM); x += LabelW("MAX PING", 10 * W, 0.25) + 14 * W;
	if (lock) dk_drag = 0; if (dk_drag) dk_cap_at = CAP_MIN + 2 * floor(Clamp01((ui_mouse_x / ui_v - dk_x) / dk_w) * (CAP_MAX - CAP_MIN) / 2 + 0.5); cap = dk_drag ? dk_cap_at : me_cap; dk_x = x; dk_w = 190 * W; id = Do(PY_CAP, "", 0); CapTrack(V2(x, y + h / 2 - 3 * W), V2(dk_w, 6 * W), (cap - CAP_MIN) / (CAP_MAX - CAP_MIN), !lock && (dk_drag || Hot(id)), lock); if (!lock) Hit(id, V2(x - 10 * W, y), V2(dk_w + 20 * W, h));
	x += dk_w + 14 * W; Head(V2(x, y + h / 2 - CapH(16 * W) / 2), ftos(cap), 16 * W, C_WHITE); Head(V2(x + HeadW(ftos(cap), 16 * W) + 4 * W, y + h / 2 + CapH(16 * W) / 2 - CapH(11 * W)), "MS", 11 * W, C_FG2); x += HeadW("250", 16 * W) + 4 * W + HeadW("MS", 11 * W) + 26 * W; Fill(V2(x, y + 11 * W), V2(1, h - 22 * W), C_BOXRIM, 1); x += 26 * W;
	w = LabelW("YOUR PING TO EACH SERVER", 10 * W, 0.15); x1 -= w; id = Do(PY_SERVERS, "", 0); Label(V2(x1, y + (h - CapH(10 * W)) / 2), "YOUR PING TO EACH SERVER", 10 * W, 0.15, Hot(id) ? C_WHITE : C_FG2); Hit(id, V2(x1 - 8 * W, y), V2(w + 16 * W, h)); w = x1 - 26 * W - x;
	PingWant(); if (w <= 0) { PopA(o); return; }
	if (ping_phase) { k = ping_phase == 1 ? 0 : ping_phase == 3 ? 1 : Clamp01((ui_t - ping_at) / (ping_whole ? 9 : 2.7)); n = y + (h - CapH(10 * W)) / 2; LabelFit(V2(x, n), "MEASURING YOUR PING...", 10 * W, 0.2, w, C_HOT); Fill(V2(x, n + CapH(10 * W) + 5 * W), V2(min(w, LabelW("MEASURING YOUR PING...", 10 * W, 0.2)) * k, 2 * W), C_ACCENT, 1); }
	else if (ping_error != "") { LabelFit(V2(x, y + (h - CapH(10 * W)) / 2), "COULDN'T MEASURE YOUR PING  -  YOU CAN'T QUEUE TILL IT WORKS", 10 * W, 0.2, w, C_LOSS); id = Do(A_NONE, "", 0); Tip(id, strtoupper(ping_error)); Hit(id, V2(x, y), V2(w, h)); }
	else {      // what the cap means; too low for any server here, that and what'd do
		i = (mocked && !mock_docs) ? 0 : JF(D(Get(strcat("/api/pings/fresh?continent=", api_continent), 300)), "best_ms"); s = "You're only matched on servers you ping at or below your max. Higher finds matches faster."; c = C_DIM;
		if (cap < i) { s = strcat("Your lowest ping to a server here is ", ftos(i), " ms, so you can't be matched at ", ftos(cap), strcat(" ms. ", lock ? "Cancel your search and raise" : "Raise", " your max ping to at least ", ftos(i), " ms.")); c = C_GOLD; }
		TBody(); if (ParaH(s, 12 * W, w, 17 * W) > h && c == C_DIM) s = "Higher finds matches faster."; if (ParaH(s, 12 * W, w, 17 * W) <= h) Para(V2(x, y + (h - ParaH(s, 12 * W, w, 17 * W)) / 2 + (17 * W - CapH(12 * W)) / 2), s, 12 * W, w, 17 * W, c);      // (a small window: what there's room for)
	}
	PopA(o);
};

// --- SEASON MAPS

float sm_tab;
void(float k) MapsBox = {
	local float s, a, n, i, rows, tw, th, gh, x, y, P, w, c; local string t; local vector p, z;
	s = Get("/api/season/maps", 600); a = J(D(s), "modes"); n = JLen(a); rows = 2; if (sm_tab < 0 && n) { sm_tab = 0; for (i = 0; i < n; i++) if (JS(JAt(a, i), "mode") == ModeId(mode_pick)) sm_tab = i; }
	for (i = 0; i < n; i++) rows = max(rows, ceil(JLen(J(JAt(a, i), "maps")) / 4)); w = 980 * W; tw = (w - 42 * W) / 4; th = tw * 9 / 16; gh = rows * th + (rows - 1) * 14 * W; i = JF(J(D(s), "season"), "number"); t = JS(J(D(s), "season"), "name"); if (!i) t = "THIS SEASON"; else if (t == "") t = strcat("SEASON ", ftos(i)); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "CLOSE"); DialogBegin(w, CapH(13 * W) + CapH(10 * W) + 98 * W + gh, "SEASON MAPS", strtoupper(t), C_ACCENT, k); x = dg_p_x; y = dg_p_y;
	TBody(); TextAt(V2(x, y), "The maps each queue plays. Every match's map vote is drawn from its queue's pool.", 13 * W, C_FG2); y += CapH(13 * W) + 26 * W; t = ""; for (i = 0; i < n; i++) t = strcat(t, i ? "|" : "", strtoupper(JS(JAt(a, i), "label"))); if (n > 1) Chips(V2(x, y), 34 * W, 12 * W, t, sm_tab, PY_TAB, ""); y += 56 * W; P = n ? J(JAt(a, sm_tab), "maps") : 0; c = JLen(P);
	if (n) { t = strcat(Count(c, "MAP", "MAPS"), " IN ROTATION"); Label(V2(x, y), t, 10 * W, 0.32, C_FG2); i = LabelW(t, 10 * W, 0.32); t = JS(JAt(a, sm_tab), "mode"); if (t == "2on2" || t == "4on4") Label(V2(x + i + 12 * W, y), strcat("-  ", t, " TEAM PLAYS THIS POOL TOO"), 10 * W, 0.3, C_DIM); } y += CapH(10 * W) + 16 * W; z = V2(tw, th); if (doc_st[s] == 3) Fetching(V2(x, y), V2(w, gh), s, "THE MAP POOLS"); else if (n && !c) LabelIn(V2(x, y), V2(w, gh), "NO MAPS HAVE BEEN CHOSEN FOR THIS SEASON YET", 11 * W, 0.2, CENTER, C_DIM);
	for (i = 0; i < (n ? c : 8); i++) { p = V2(x + Mod(i, 4) * (tw + 14 * W), y + floor(i / 4) * (th + 14 * W)); if (!n) { Card(p, z, C_BOXHOT, 1); continue; } t = json_get_string(JAt(P, i)); MapShot(p, z, t, RAD); Nine(p + V2(1, th * 0.4), V2(tw - 2, th * 0.6 - 1), RAD, "rr-shade-bottom", C_WHITE, 0.8); Nine(p + V2(10 * W, 10 * W), V2(28 * W, 18 * W), 4 * W, "rr-white", C_BLACK, 0.6); LabelIn(p + V2(10 * W, 10 * W), V2(28 * W, 18 * W), Two(i + 1), 9 * W, 0.2, CENTER, C_WHITE); ShadowLabel(p + V2(14 * W, th - 14 * W - CapH(20 * W)), t, 20 * W, 0.03, tw - 28 * W, C_WHITE, 1); }
	DialogEnd();
};

// --- the page

float pl_view;      // what PLAY showed: 1 the queues, 2 the lobby
void() PlayPage = {
	local float t, x0, x1, th, gap, cx, tw, ty, top, bar, i, e, o, st, out, v;
	v = CustomUp() ? 2 : 1; if (v != pl_view) { if (pl_view) { menu_t0 = ui_t; Sound("whoosh"); sc_to = 0; sc_pos = 0; drop_on = ""; } pl_view = v; } if (v == 2) { CustomPage(); return; } sc_max = 0;
	t = ui_t - menu_t0; x0 = 70 * W; x1 = CW - 70 * W; th = 84 * W; gap = 14 * W; cx = CW / 2; tw = (x1 - x0 - (MODES - 1) * gap) / MODES; ty = BAR_H + 28 * W; top = ty + th + 46 * W; bar = PB - 120 * W;
	for (i = 0; i < MODES; i++) { e = In(t, 0.05 + 0.05 * i, 0.35); o = PushA(e); ModeTile(i, V2(x0 + i * (tw + gap), ty - 16 * W * (1 - e)), V2(tw, th), t); PopA(o); }
	if (col_mode != mode_pick) { col_prev = col_mode; col_mode = mode_pick; col_t0 = ui_t; } Showcase(V2(cx - 150 * W, bar - 424 * W), V2(x1 - cx + 150 * W, 360 * W), top, In(t, 0.28, 0.6), t);
	e = In(t, 0.2, 0.45); o = PushA(e); st = ui_t - col_t0; x0 -= 40 * W * (1 - e); if (st < 0.12 && t > 0.7) { out = st / 0.12; ui_inert = 1; e = PushA((1 - out) * (1 - out)); LeftColumn(col_prev, x0 - 70 * W * out * out, bar - 64 * W); PopA(e); ui_inert = 0; }
	if (t < 0.7) st = 9; e = PushA(Clamp01((st - 0.07) / 0.35)); LeftColumn(mode_pick, x0 - 50 * W * (1 - OutCubic(Clamp01((st - 0.07) / 0.26))), bar - 64 * W); PopA(e); PopA(o); v = (waiting_known && !mm_enabled);
	if (alert != "" && ui_t - alert_t0 < 8) LabelIn(V2(0, bar), V2(CW, 56 * W), alert, 13 * W, 0.2, CENTER, C_LOSS); else if (q_state == Q_IDLE) LabelIn(V2(0, bar), V2(CW, 56 * W), !v ? "PICK A QUEUE TO FIND A MATCH" : PlShut() ? "MATCHMAKING IS PAUSED  -  CUSTOM GAMES STILL RUN" : "MATCHMAKING IS PAUSED  -  ADMINS CAN STILL SEARCH", 13 * W, 0.3, CENTER, v ? C_GOLD : C_DIM);
	Dock(70 * W, x1, In(t, 0.32, 0.45)); if (!po_offered && !cvar("qwl_noorb") && t > 0.6 && t < 5 && mode_pick == 0 && q_state == Q_IDLE && over == "" && !mocked) { po_offered = 1; if (cvar_string("qwl_orb_intro") != "hidden") OrbOpen(); }
};
const float SU_MATCH = 6;      // SET UP YOUR QUAKE's MATCHMAKING
void(float t) SetupAt;         // (setup3.qc)
float(float k, string s, float f) PlayPress = {
	if (k == PY_MAPS) { sm_tab = -1; OverSet("smaps"); Sound("confirm"); } else if (k == PY_LADDER) { Go(SCR_LADDER, ""); pg_tab[SCR_LADDER] = f; } else if (k == PY_CONT) Matched(s, me_cap); else if (k == PY_CAP) { dk_drag = 1; dk_cap_at = me_cap; } else if (k == PY_TAB) { sm_tab = f; Sound("tick"); } else if (k == PY_SERVERS) SetupAt(SU_MATCH); else return 0; return 1;
};
void() DockUp = { if (!dk_drag) return; dk_drag = 0; if (dk_cap_at != me_cap) Matched(api_continent, dk_cap_at); };
