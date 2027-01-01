// After a map: its scoreboard. After the series: what it added, your career and your weapons climbing, the achievements it
// unlocked. After qwl_match_scoreboard.c, qwl_match_progress.c.

// --- a map's board, off its report (the client's told no more than the frags; not there yet: a dash)

const float SB_V = 176;                // everyone (PLAYERS), eleven figures each
const float SB_NO = -999;              // ...one not known (-1 is a score)
float sb_v[SB_V], sb_got, sb_key;
string sb_map;
float sb_ofs[11] = { 0, 1, 4, 6, 8, 7, -1, 9, 17, 18, 19 };
float sb_w[11] = { 64, 56, 96, 88, 52, 52, 52, 52, 44, 44, 44 };
float sb_cx[11];
vector(float c) SbRGB = {
	if (c == 4 || c == 9) return '1 0.353 0.290'; if (c == 5 || c == 10) return '1 0.824 0.290'; if (c == 6) return '0.369 0.827 0.420';
	if (c == 7) return '0.486 0.784 1'; if (c == 8) return '0.290 0.659 1'; return '0 0 0';
};
float(float c) SbGroup = { return c < 4 ? 0 : c < 8 ? 1 : 2; };
void(float m) BoardTake = {      // the report's map m of the series
	local float slot, d, a, i, j, k, p, id, ga, raw;
	id = sr_mid[m] > 0 ? sr_mid[m] : ss_report;
	if (sb_key != ss_id * 10 + m || sb_map != sr_map[m]) {
		sb_key = ss_id * 10 + m; sb_map = sr_map[m]; sb_got = 0; for (i = 0; i < SB_V; i++) sb_v[i] = SB_NO;
		if (pl_n == 2) { sb_v[0] = sr_fus[m]; sb_v[11] = sr_fthem[m]; } if (wt_on) for (i = 0; i < pl_n; i++) sb_v[i * 11] = wt_fr[i]; if (ge_id == ss_id && ge_map == m && !wt_on && !mocked) for (i = 0; i < pl_n; i++) sb_v[i * 11] = ge_fr[i];
	}
	if (id <= 0) return;
	slot = Get(strcat("/api/matches/", ftos(id)), 3600); d = D(slot);
	if (!d || doc_got[slot] == sb_got) return;
	sb_got = doc_got[slot]; a = J(J(d, "series"), "maps"); raw = 0; p = 0;
	for (i = JLen(a) - 1; i >= 0; i--) if (JS(JAt(a, i), "map") == sr_map[m]) { p = J(JAt(a, i), "players"); break; }
	if (!p) { p = J(d, "players"); raw = J(J(d, "raw"), "players"); }
	for (i = 0; i < min(PLAYERS, JLen(p)); i++) {
		a = JAt(p, i); k = raw ? JAt(raw, i) : 0; MrLine(83, a, k);
		for (j = 0; j < pl_n; j++) if (strtolower(pl_name[j]) == strtolower(MlWho(83))) {
			for (id = 0; id < 11; id++) if (sb_ofs[id] >= 0) sb_v[j * 11 + id] = mr_v[83 * MV + sb_ofs[id]];
			ga = J(J(k ? k : J(a, "raw"), "items"), "ga"); if (ga) sb_v[j * 11 + 6] = Took(J(k ? k : J(a, "raw"), "items"), "ga", "");
		}
	}
};
void(vector p, vector z, float i, float place, float nend, float count) SbRow = {
	local float c, x0, x1, v, side, in; local vector band, q; local string s;
	side = i >= pl_us; band = Mix(C_BOX, C_BLACK, 0.3); x0 = sb_cx[4] - 26; x1 = sb_cx[7] + 26;
	Box(p, z, C_BOX); Fill(V2(x0 - 7, p_y + 1), V2(x1 - x0 + 14, z_y - 2), band, 1); Fill(p + '1 1 0', V2(43, z_y - 2), band, 1);
	HeadIn(p, V2(44, z_y), ftos(place), z_y * 0.3, CENTER, C_WHITE);
	in = z_y * 0.1; q = p + V2(44 + in, in); in = z_y - 2 * in;
	Avatar(q + V2(in * 0.075, in * 0.075), V2(in * 0.85, in * 0.85), pl_cell[i], 1, 1); KitFrame(q, in, side + 1);
	tf = F_DISP; ttr = 0.03; TextIn(p + V2(64 + z_y, 0), V2(nend - p_x - 74 - z_y, z_y), Fit(pl_name[i], z_y * 0.36, nend - p_x - 74 - z_y), z_y * 0.36, LEFT, C_WHITE);
	for (c = 0; c < 11; c++) {
		v = sb_v[i * 11 + c]; q = V2(sb_cx[c] - sb_w[c] / 2, p_y);
		if (v < 0 && (c || v == SB_NO)) { HeadIn(q, V2(sb_w[c], z_y), "-", z_y * 0.3, CENTER, C_DIM); continue; }
		v = floor(v * count + 0.5); s = (c == 2 || c == 3) ? Thousands(v) : ftos(v);
		HeadIn(q, V2(sb_w[c], z_y), s, z_y * 0.3, CENTER, (c >= 4 && v > 0) ? SbRGB(c) : (v > 0 || c < 4) ? C_WHITE : C_DIM);
	}
};
float sb_ord[PLAYERS];      // each side's players by their frags
void() SbSort = {
	local float i, j, k; for (i = 0; i < pl_n; i++) sb_ord[i] = i;
	for (i = 1; i < pl_n; i++) { if (i == pl_us) continue; k = sb_ord[i]; for (j = i - 1; j >= (i > pl_us ? pl_us : 0) && sb_v[sb_ord[j] * 11] < sb_v[k * 11]; j--) sb_ord[j + 1] = sb_ord[j]; sb_ord[j + 1] = k; }
};
void(float m, float t) BoardDraw = {
	local float rh, bw, x, y, c, nend, sides, them, bh, e, o, k, i, at0, n0, n1, ei, win, sum, px; local vector q; local string s;
	BoardTake(m); SbSort(); them = pl_n - pl_us; sides = (pl_us > 0) + (them > 0);
	rh = max(pl_us, them) <= 1 ? 72 : 54; rh = max(30, min(rh, (CH - 224 - 36 - sides * 39 - 14) / max(1, pl_n) - 3));
	bw = min(1180, CW * 0.7); x = (CW - bw) / 2; bh = 36 + pl_n * (rh + 3) + sides * 39 + 14; y = max(112, (CH - bh) / 2 + 30);
	c = x + bw - 16; for (i = 10; i >= 0; i--) { sb_cx[i] = c - sb_w[i] / 2; c -= sb_w[i]; if (i && SbGroup(i) != SbGroup(i - 1)) c -= 14; }
	nend = c;
	e = Arrive(t, 0.05, 0.32); o = PushA(e); win = sr_win[m]; s = win == 1 ? "VICTORY" : win == 2 ? "DEFEAT" : "DRAW"; if (wt_on && win) s = strcat(SideNm(win), " TAKES THE MAP");
	LabelIn(V2(x, y - 104 - 16 * (1 - e)), V2(bw, 20), strcat("MAP ", ftos(m + 1), " OF ", ftos(max(1, ss_bestof)), strcat("  -  ", strtoupper(sr_map[m]))), 13, 0.35, LEFT, C_FG2);
	tf = F_DISP; ttr = 0.03; px = TextW(s, 44); TextIn(V2(x, y - 82 - 16 * (1 - e)), V2(bw, 56), s, px > bw ? 44 * bw / px : 44, LEFT, (wt_on && win) ? (win == 2 ? cs_them : cs_us) : win == 1 ? C_WIN : win == 2 ? C_LOSS : C_FG); PopA(o);
	e = Arrive(t, 0.15, 0.32); o = PushA(e); Fill(V2(x, y - 18 * (1 - e)), V2(bw, 36), '0.875 0.890 0.918', 1);
	for (c = 0; c < 11; c++) HeadIn(V2(sb_cx[c] - sb_w[c] / 2, y - 18 * (1 - e)), V2(sb_w[c], 36), Part("F|D|DMG|EWEP|RA|YA|GA|MH|Q|P|R", c), 15, CENTER, c < 4 ? '0.165 0.176 0.212' : Mix(SbRGB(c), '0.165 0.176 0.212', 0.25));
	PopA(o); y += 39;
	for (k = 0; k < 2; k++) {
		n0 = k ? pl_us : 0; n1 = k ? pl_n : pl_us; if (n0 >= n1) continue;
		at0 = k ? 0.55 : 0.3; e = Arrive(t, at0, 0.32); o = PushA(e); q = V2(x + (k ? 1 : -1) * 70 * (1 - e), y); sum = 0; px = 1;
		for (i = n0; i < n1; i++) { if (sb_v[i * 11] == SB_NO) px = 0; else sum += sb_v[i * 11]; }
		if (!px) sum = k ? sr_fthem[m] : sr_fus[m];
		Card(q, V2(bw, 36), cs_tk[k + 1] ? C_BLACK : Mix(k ? cs_them : cs_us, C_BLACK, 0.3), 1);
		tf = F_DISP; ttr = 0.08; KitText(q + '44 0 0', V2(sb_cx[0] - x - 44, 36), SideNm(k + 1), 18, LEFT, k + 1, C_WHITE, 1);
		HeadIn(V2(sb_cx[0] - 32, y), V2(64, 36), ftos(floor(sum * Arrive(t, at0, 0.6) + 0.5)), 18, CENTER, C_WHITE); PopA(o); y += 39;
		for (i = n0; i < n1; i++) {
			ei = Arrive(t, at0 + (i - n0 + 1) * 0.045, 0.32);
			if (ei > 0) { o = PushA(ei); SbRow(V2(x + (k ? 1 : -1) * 70 * (1 - ei), y), V2(bw, rh), sb_ord[i], i - n0 + 1, nend, Arrive(t, at0 + (i - n0 + 1) * 0.045, 0.6)); PopA(o); }
			y += rh + 3;
		}
		y += 14;
	}
};

// --- the progression

const float PR_F = 12;
string pz_order = "matches|wins|frags|damage|rl-kills|lg-kills|gl-kills|ssg-kills|sg-kills|sng-kills|ng-kills|axe-kills";
float  pz_n, pz_node[PR_F], pz_was[PR_F], pz_add[PR_F], pz_id[PR_F], pz_for, pz_heard, pz_t, pz_cues, pz_got1, pz_got2, pz_got3; string pz_why;
float(float d, float got) PrRead = {      // your families with the match counted, and what it added to each
	local float a, i, j, k, m, n, w, g, r, sum_f, sum_g; local float kills[8]; local string id;
	i = Get(strcat("/api/matches/", ftos(ss_report)), 3600); pz_why = doc_st[i] == 3 ? doc_err[i] : ""; r = D(i); if (!r) { pz_n = 0; return 0; }
	if (pz_got2 == doc_got[i] && pz_got3 == got) return 1; pz_got2 = doc_got[i]; pz_got3 = got;      // (read already)
	a = J(d, "families"); pz_n = 0; for (i = 0; i < 8; i++) kills[i] = 0; sum_f = 0; sum_g = 0;
	m = J(J(r, "series"), "maps"); n = max(1, JLen(m));
	for (i = 0; i < n; i++) {
		g = JLen(m) ? J(JAt(m, i), "players") : J(r, "players");
		for (j = 0; j < JLen(g); j++) {
			w = JAt(g, j); if (strtolower(JS(w, "username")) != strtolower(me_name)) continue;
			k = JLen(m) ? J(w, "raw") : JAt(J(J(r, "raw"), "players"), j); sum_f += JOr(J(k, "stats"), "frags", JF(w, "frags")); sum_g += JF(J(k, "dmg"), "given"); k = J(k, "weapons");
			for (w = 0; w < 8; w++) { g = J(J(k, Part("rl|lg|gl|ssg|sg|sng|ng|axe", w)), "kills"); if (g) kills[w] = kills[w] + (itof(json_get_value_type_raw(g)) == 1 ? json_get_float(g) : JOr(g, "total", JF(g, "enemy"))); }
			g = JLen(m) ? J(JAt(m, i), "players") : J(r, "players");
		}
	}
	for (i = 0; i < PR_F; i++) {
		id = Part(pz_order, i);
		for (j = 0; j < JLen(a); j++) {
			w = JAt(a, j); if (JS(w, "id") != id || !JLen(J(w, "tiers"))) continue;
			g = i == 0 ? 1 : i == 1 ? (Won() && !ss_qp) : i == 2 ? max(0, sum_f) : i == 3 ? max(0, sum_g) : max(0, kills[i - 4]);
			g = min(g, JF(w, "current")); pz_node[pz_n] = w; pz_id[pz_n] = i; pz_add[pz_n] = g; pz_was[pz_n] = JF(w, "current") - g; pz_n++; break;
		}
	}
	return 1;
};
void(float at, string s) PrCue = { if (pz_cues && pz_heard < at && pz_t >= at) SoundOver(s); };
void(float x, float y, float h, string s) PrSection = { THead(); ttr = 0.04; TextIn(V2(x, y - 30), V2(400, 20), s, 18, LEFT, C_FG2); Fill(V2(x, y), V2(1 / ui_px, h), C_FAINT, 1); };
void(float cx, float cy, float r, float pct, vector c, float lit) PrRing = {      // round the icon: discs, close enough to run together
	local float i, n, a, on;
	n = floor(PI2 * r / 1.6) + 1; on = floor(n * pct + 0.5);
	for (i = 0; i < n; i++) { a = PI2 * i / n - PI2 / 4; Disc(cx + r * cos(a), cy + r * sin(a), 2, i < on ? c : C_FAINT, 1); }
	if (lit && on) { a = PI2 * pct - PI2 / 4; ui_add = 1; PicC(cx + r * cos(a), cy + r * sin(a), 34, 34, "glow-white", c, 0.9); ui_add = 0; }
};
void(float cx, float cy, float size, vector c, float b, float seed) PrSparks = {
	local float i, a, d, px;
	if (b < 0 || b >= 1) return;
	ui_add = 1; PicC(cx, cy, size * 2.6, size * 2.6, "glow-white", c, 0.8 * (1 - b));
	for (i = 0; i < 14; i++) { a = PI2 * (i + 0.37 * Mod(i * 7 + seed, 5)) / 14; d = size * (0.5 + 1.4 * (0.6 + 0.4 * Mod(i * 3 + seed, 4) / 3) * OutCubic(b)); px = 4 + 3 * (1 - b); PicC(cx + d * cos(a), cy + d * sin(a), px, px, "mote-diamond", c, 1 - b * b); }
	ui_add = 0;
};
string(float n) PrCount = { return n >= 100000 ? Kay(n) : Thousands(n); };
void(float i, vector p, vector z, float at, float t) PrItem = {
	local float arms, n, k, v, j, tier, last, lat, goal, prev, next, pct, maxed, climb, size, cx, cy, tx, land, punch, bpx, npx, lpx, ny, nw, w, h, o, th, y, u; local vector c, lc; local string s, key;
	arms = pz_id[i] >= 4; k = at < 0 ? 1 : OutCubic(Clamp01((t - at) / 0.8)); v = pz_was[i] + pz_add[i] * k; n = J(pz_node[i], "tiers"); tier = 0; last = -1; lat = 0;
	for (j = 0; j < JLen(n); j++) {
		th = JF(JAt(n, j), "threshold"); if (v >= th) tier = j + 1;
		if (at >= 0 && th > pz_was[i] && th <= pz_was[i] + pz_add[i]) { u = at + (1 - pow(1 - Clamp01((th - pz_was[i]) / max(1, pz_add[i])), 0.3333)) * 0.8; PrCue(u, "reveal_last"); if (t >= u) { last = j; lat = u; } }
	}
	maxed = tier >= JLen(n); goal = min(tier, JLen(n) - 1); prev = tier ? JF(JAt(n, tier - 1), "threshold") : 0; next = JF(JAt(n, goal), "threshold"); pct = maxed ? 1 : Clamp01((v - prev) / max(1, next - prev));
	climb = (at >= 0 && t >= at && t < at + 0.8); c = RarityRGB(RarityOf(JS(JAt(n, goal), "rarity"))); lc = last >= 0 ? RarityRGB(RarityOf(JS(JAt(n, last), "rarity"))) : c;
	cy = p_y + z_y / 2; size = z_y * (arms ? 0.56 : 0.84); cx = p_x + size / 2; tx = p_x + size + (arms ? 16 : 22);
	land = at < 0 ? 0 : Clamp01((t - at - 0.8) / 0.3); punch = (land > 0 && land < 1) ? 1 - OutCubic(land) : 0; bpx = z_y * (arms ? 0.32 : 0.4); npx = bpx * (1 + 0.2 * punch); lpx = arms ? 10 : 11;
	if (!arms) { PrRing(cx, cy, size / 2, pct, c, climb); if (last >= 0 && t - lat < 0.9) { o = PushA(1 - (t - lat) / 0.9); PrRing(cx, cy, size / 2, 1, lc, 0); PopA(o); } }
	key = Part("matches|wins|frags|damage|rl|lg|gl|ssg|sg|sng|ng|axe", pz_id[i]); w = arms ? size * (1 + 0.12 * punch) : size * 0.725; PicC(cx, cy, w, w, strcat("mastery/", key), C_WHITE, 1);
	if (last >= 0) PrSparks(cx, cy, size, lc, (t - lat) / 0.9, i);
	// the count, its +N
	s = PrCount(floor(v + 0.5)); ny = cy - bpx * 0.95; nw = HeadW(s, npx);
	if (climb || punch > 0) { ui_add = 1; PicC(tx + nw / 2, ny + CapH(npx) / 2, nw + npx * 2, npx * 2.4, "glow-white", c, 0.45 * (climb ? 1 : punch)); ui_add = 0; }
	Head(V2(tx, ny - (npx - bpx) / 2), s, npx, C_WHITE);
	if (at >= 0 && t > at) {
		u = OutBack(Clamp01((t - at) / 0.25)); o = PushA(Clamp01(u)); s = strcat("+", PrCount(floor(v - pz_was[i] + 0.5))); h = arms ? 12 : 15; w = HeadW(s, h) + h; h = h * 1.6; y = ny + CapH(bpx) / 2 - h / 2; nw = tx + nw + 12 - 18 * (1 - u);
		Fill(V2(nw, y), V2(w, h), C_ACCENT, 1); if (land > 0) Fill(V2(nw, y), V2(w, h), C_WHITE, 0.43 * (1 - land)); HeadIn(V2(nw, y), V2(w, h), s, h / 1.6, CENTER, C_WHITE); PopA(o);
	}
	// its name, how far to go
	y = cy + z_y * 0.14; s = JS(pz_node[i], "name"); Label(V2(tx, y), s, lpx, 0.08, C_FG2); w = tx + LabelW(s, lpx, 0.08) + 10;
	if (last >= 0 && t - lat < 2.2) { o = PushA(OutCubic(Clamp01((t - lat) / 0.25))); Head(V2(w, y - 1), strcat(RarityName(RarityOf(JS(JAt(n, last), "rarity"))), " TIER!"), lpx + 2, lc); PopA(o); }
	else Label(V2(w, y), maxed ? "MASTERED" : strcat(PrCount(next - floor(v + 0.5)), " TO ", RarityName(RarityOf(JS(JAt(n, goal), "rarity")))), lpx, 0.08, c);
	if (arms) { y += lpx + 6; w = p_x + z_x - tx; Fill(V2(tx, y), V2(w, 3), '0.0784 0.0824 0.0980', 1); Fill(V2(tx, y), V2(w * pct, 3), c, 1); if (climb && pct > 0) { ui_add = 1; PicC(tx + w * pct, y + 1.5, 30, 14, "glow-white", c, 0.9); ui_add = 0; } }
	if (at >= 0) PrCue(at + 0.8, "tick");
};
void(vector p, vector z, float t, float at, float in, string why) PrAchs = {      // (in: what your families are; why they aren't)
	local float slot, d, a, i, n, w, s, e, o, x, cy, tx, r; local vector c; local string id, say;
	slot = 0; d = 0; if (in) { slot = Get(strcat("/api/session/", ftos(ss_id), "/achievements"), 3); d = D(slot); if (doc_st[slot] == 3) why = doc_err[slot]; } a = J(d, "items"); n = min(3, JLen(a)); o = PushA(Arrive(t, 0.1, 0.35)); PrSection(p_x, p_y, z_y, "ACHIEVEMENTS");
	if (!n) { say = why != "" ? why : (!d || JF(d, "pending")) ? "READING THE DEMO" : "NONE THIS MATCH"; LabelIn(p + '36 0 0', z, say, 10, 0.25, LEFT, C_DIM); }
	PopA(o); w = (z_x - 72) / max(1, n);
	for (i = 0; i < n; i++) {
		s = t - at - i * 0.45; PrCue(at + i * 0.45, "reveal"); if (s < 0) continue;
		d = JAt(a, i); r = RarityOf(JS(d, "rarity")); c = RarityRGB(r); id = JS(d, "achievement_id"); e = OutCubic(Clamp01(s / 0.35)); o = PushA(e); x = p_x + 36 + i * w - 16 * (1 - e); cy = p_y + z_y / 2; tx = x + 52;
		if (strstrofs(ach_art, strcat("|", id, "|")) >= 0) Pic(V2(x, cy - 20), '40 40 0', strcat("ach/", id), 1); else PicC(x + 20, cy, 24, 24, "diamond", c, 1);
		PrSparks(x + 20, cy, 40, c, s / 0.9, i * 5); Label(V2(tx, cy - 19), strcat(RarityName(r), " ACHIEVEMENT"), 9, 0.25, c);
		THead(); TextAt(V2(tx, cy - 6), Fit(strtoupper(JS(d, "name")), 15, w - 60), 15, C_WHITE); TBody(); TextAt(V2(tx, cy + 12), Fit(JS(d, "desc"), 11, w - 60), 11, C_FG2); PopA(o);
	}
};
void(float s, float won, vector c, float series) SummaryWord;      // (result.qc)
void(float t) Progress = {
	local float slot, d, w, x, mx, mw, y, h, rh, rows, nc, na, i, ic, ia, ec, em, o, pour, last, at, e, bx; local vector p, z; local string s;
	if (pz_for != ss_id) { pz_for = ss_id; pz_heard = -1; pz_n = 0; pz_got1 = 0; pz_got2 = 0; pz_why = ""; Stale(strcat("/api/user/", uri_escape(me_name), "/achievements")); }
	pz_t = t; pz_cues = (pz_heard >= 0 && t - pz_heard < 0.25);
	slot = 0; d = 0; s = "";
	if (ss_report > 0) { slot = Get(strcat("/api/user/", uri_escape(me_name), "/achievements"), 3600); if (!doc_old[slot]) d = D(slot); if (doc_st[slot] == 3) s = doc_err[slot]; if (d) d = PrRead(d, doc_got[slot]); if (pz_why != "" && s == "") s = pz_why; }
	if (d && !pz_got1) pz_got1 = ui_t;      // in: it's played from here
	Backdrop(1); SummaryWord(1, Won(), Won() ? C_WIN : C_LOSS, 0);
	w = min(1180, CW - 112); x = (CW - w) / 2; mx = x + w * 0.36; mw = x + w - mx; ec = Arrive(t, 0.1, 0.35); em = Arrive(t, 0.2, 0.35); nc = 0; na = 0;
	for (i = 0; i < pz_n; i++) if (pz_id[i] >= 4) na++; else nc++;
	rows = max(1, max(nc, ceil(na / 2))); y = 306; rh = bound(58, (CH - 96 - y - 22 - 30 - 56) / rows, 86); h = rows * rh;
	o = PushA(ec); PrSection(x, y + 10 * (1 - ec), h, "CAREER"); PopA(o); o = PushA(em); PrSection(mx, y + 10 * (1 - em), h, "MASTERY"); Fill(V2(x + w, y + 10 * (1 - em)), V2(1 / ui_px, h), C_FAINT, 1); PopA(o);
	at = d ? max(0.8, pz_got1 - af_t0 + 0.2) : 99;
	pour = at; last = at; PrCue(at, "rise"); ic = 0; ia = 0;
	for (i = 0; i < pz_n && d; i++) {
		if (pz_id[i] >= 4) { p = V2(mx + 36 + Mod(ia, 2) * (mw - 36) / 2, y + 10 * (1 - em) + floor(ia / 2) * rh); z = V2((mw - 72) / 2, rh); ia++; e = em; bx = 0.16; }
		else { p = V2(x + 36, y + 10 * (1 - ec) + ic * rh); z = V2(mx - x - 72, rh); ic++; e = ec; bx = 0.3; }
		at = -1; if (pz_add[i] > 0) { at = pour; last = pour + 0.8; pour += bx; }
		o = PushA(e); PrItem(i, p, z, at, t); PopA(o);
	}
	PrAchs(V2(x, y + h + 52), V2(w, 56), t, last + 0.3, d, s);
	e = Arrive(t, 0.6, 0.35); o = PushA(e); y = CH - 66 + 18 * (1 - e); LabelIn(V2(56, CH - 48), V2(CW - 112, 16), "ESC  -  MENU", 11, 0.3, RIGHT, C_DIM);
	d = (pg_st == PG_READY && !pg_seen); x = CW / 2 - (d ? 309 : 206);
	Button(H_REQUEUE, V2(x, y), '200 46 0', BTN_MUTED, "REQUEUE"); x += 212;
	if (d) { Button(H_POTG, V2(x, y), '200 46 0', BTN_MUTED, "PLAY OF THE GAME"); x += 212; }
	if (ss_report > 0) Button(H_REPORT, V2(x, y), '200 46 0', BTN_PRIMARY, "MATCH REPORT"); else ButtonOff(0, V2(x, y), '200 46 0', "MATCH REPORT", 0); PopA(o);      // (dimmed till the server's recorded it)
	pz_heard = t;
};
