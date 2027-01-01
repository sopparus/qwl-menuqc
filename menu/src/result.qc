// The series over: the word, then what it did to your points. After match/qwl_match_victory.c.

// a promotion: the count held just under the line while the old tier's light is drawn in, then the blast. After qwl_match_rankup.c
// after the series: 0 the word over the game it ended in, 1 the last map's board, 2 what it did to your points, 3 the progression, 4 the word, then 2, when its end wasn't seen in its game;
// a held one going since; the word seen over its game; NEXT's: the view it came from, that far in; its clock as last heard
float af_ph, af_q0, af_skip, af_seen, af_from, af_was, af_heard;
const float SU_EY = 0.39;      // the summary's emblem: its middle this far down (of the height), this big
const float SU_EM = 210;
float ru_on, ru_from, ru_to, ru_line, ru_at, ru_blast, ru_shown, ru_say, ru_heard;      // (shown: where the count is; say: the number it's told as)
void(float m, float t) BoardDraw;        // (after.qc)
void(float t) Progress;
void(float s, float before, float after) RankCount = {
	local float frac, k, rest;
	ru_from = TierOf(before); ru_to = TierOf(after); ru_on = (after > before && ru_to > ru_from);
	if (!ru_on) { k = (after - before) * Arrive(s, 0.7, 1.3); ru_shown = before + k; ru_say = k < 0 ? before - floor(0.5 - k) : before + floor(k + 0.5); return; }
	ru_line = TierMin(ru_to); frac = Clamp01((ru_line - before) / (after - before)); ru_at = 0.7 + 1.3 * frac; ru_blast = ru_at + 0.85; rest = 1.3 * (1 - frac);
	k = s < ru_at ? Clamp01((s - 0.7) / 1.3) : s < ru_blast ? frac : frac + (1 - frac) * (rest > 0 ? OutCubic(Clamp01((s - ru_blast - 0.35) / rest)) : 1);
	ru_shown = before + (after - before) * k; ru_say = floor(ru_shown + 0.5);
	if (s < ru_at) { ru_shown = min(ru_shown, ru_line - 0.01); ru_say = min(ru_say, ru_line - 1); }
	else if (s < ru_blast) { ru_shown = ru_line - 0.01; ru_say = ru_line - 1; }
	else { ru_shown = max(ru_shown, ru_line); ru_say = max(ru_say, ru_line); }
};
float() RankHolds = {      // still to land: seen before it's left
	local float after;
	if (ss_qp || !st_known || !pl_ranked[0] || ss_end_title != "") return 0;
	after = st_elo[ss_mode]; RankCount(0, after - ss_delta, after);
	return ru_on && ui_t - af_t0 - (af_ph == 4 ? 3.25 : 0.45) < ru_blast + 1.3;
};
void(string w, float cy, float px, float track, float t0, vector c, float s) RuSlam = {      // a letter at a time, each from bigger, settling
	local float i, n, x, total, e, lw, k, o; local string ch;
	n = strlen(w); total = 0; THead(); for (i = 0; i < n; i++) total += TextW(substring(w, i, 1), px) + (i < n - 1 ? track * px : 0);
	x = CW / 2 - total / 2;
	for (i = 0; i < n; i++) {
		ch = substring(w, i, 1); THead(); lw = TextW(ch, px); e = Clamp01((s - t0 - i * 0.035) / 0.28);
		if (e > 0 && ch != " ") { k = 1 + 1.4 * (1 - OutCubic(e)); o = PushA(Clamp01(e * 2.5)); HeadIn(V2(x + lw / 2 - lw * k, cy - px * k), V2(2 * lw * k, 2 * px * k), ch, px * k, CENTER, c); PopA(o); }
		x += lw + track * px;
	}
};
void(float s) RankUnder = {      // the room's tint, its sounds
	local float ch, to, d;
	if (!ru_on) { ru_heard = s; return; }
	d = s - ru_heard;
	if (d < 0.5) { if (ru_heard < ru_at && s >= ru_at) Sound("rankup_rise"); if (ru_heard < ru_blast - 0.1 && s >= ru_blast - 0.1) Sound("rankup"); }
	ru_heard = s; if (s < ru_at) return;
	ch = Clamp01((s - ru_at) / 0.85); to = s >= ru_blast ? InOutCubic(Clamp01((s - ru_blast) / 1.6)) : 0; ui_add = 1;
	PicC(CW / 2, CH * SU_EY, CW * 1.2, CH * 1.1, "glow-white", TierRGB(ru_from), 0.18 * ch * (1 - to)); PicC(CW / 2, CH * SU_EY, CW * 1.2, CH * 1.1, "glow-white", TierRGB(ru_to), 0.22 * to); ui_add = 0;
};
void(float s, float sz) RankOver = {
	local float cx, cy, c, i, k, ph, u, rad, a, x, y, px, lit, b, e, o, ny, top; local vector oc, nc;
	if (!ru_on || s < ru_at) return;
	cx = CW / 2; cy = CH * SU_EY; oc = TierRGB(ru_from); nc = TierRGB(ru_to); c = Clamp01((s - ru_at) / 0.85); b = s - ru_blast; top = cy - sz / 2 - 30; ny = cy + sz / 2 + 12 + 20;
	ui_add = 1;
	if (b < 0) {
		px = sz * (2.6 - 1.5 * InCubic(c)); PicC(cx, cy, px, px, "ring-soft", oc, 0.25 + 0.6 * c);
		for (i = 0; i < 18; i++) {
			ph = Clamp01(c * 1.3 - 0.3 * Mod(i * 7, 18) / 18);
			for (k = 0; k < 4; k++) {
				u = Clamp01(ph - k * 0.06); if (u <= 0 || u >= 1) continue;
				rad = sz * (1.6 - 1.45 * InCubic(u)); a = PI2 * i / 18 + 2.4 * u; x = cx + rad * cos(a); y = cy + rad * sin(a); px = 11 - k * 2; lit = (1 - k * 0.22) * sin(PI2 / 2 * u);
				if (!k) PicC(x, y, px * 4, px * 4, "glow-white", oc, 0.5 * lit);
				PicC(x, y, px, px, "mote-diamond", u > 0.7 ? C_WHITE : oc, lit);
			}
		}
		ui_add = 0; o = PushA(c); LabelIn(V2(0, top - 6), V2(CW, 12), "PROMOTION", 11, 0.45, CENTER, C_DIM); PopA(o); return;
	}
	ui_add = 0;
	if (b < 0.35) { e = b / 0.35; px = sz * (1 + 0.6 * OutCubic(e)); o = PushA((1 - e) * (1 - e)); TierBadge(V2(cx - px / 2, cy - px / 2), px, ru_from, 0); PopA(o); }
	if (b < 1.22) {
		ui_add = 1; if (b < 0.5) Fill('0 0 0', V2(CW, CH), C_WHITE, 0.51 * (1 - b / 0.5) * (1 - b / 0.5));
		for (i = 0; i < 2; i++) { e = (b - i * 0.12) / 0.9; if (e <= 0 || e >= 1) continue; px = sz * (0.8 + 6 * OutCubic(e)); PicC(cx, cy, px, px, "ring-soft", i ? C_WHITE : nc, (1 - e) * (1 - e) * (i ? 0.35 : 1)); }
		k = Clamp01(b / 1.1); PicC(cx, cy, sz * 3.2, sz * 3.2, "glow-white", nc, 0.9 * (1 - k));
		for (i = 0; i < 28 && k < 1; i++) { a = PI2 * (i + 0.5 * Mod(i * 5, 3)) / 28; rad = sz * (0.9 + 0.5 * Mod(i * 7, 4)) * OutCubic(k); px = 6 + 4 * (1 - k); PicC(cx + rad * cos(a), cy + rad * sin(a), px, px, "mote-diamond", Mod(i, 3) ? nc : C_WHITE, 1 - k * k); }
	}
	ui_add = 1; PicC(cx, ny, sz * 2.6, 120, "glow-white", nc, 0.35 * Clamp01((b - 0.32) / 0.28)); ui_add = 0;
	RuSlam("RANK UP", top, 20, 0.4, ru_blast + 0.05, C_WHITE, s); RuSlam(strtoupper(TierName(ru_to)), ny, 48, 0.04, ru_blast + 0.32, nc, s);
};
void(float s, float won, vector c, float series) SummaryWord = {      // the word, the series
	local float e, o, x, y, n, i, sw, sh; local vector p, z;
	e = Arrive(s, 0.1, 0.45); o = PushA(e); x = 56 - 18 * (1 - e); y = 40;
	n = PushA(0.1); Head(V2(x, y), MatchName(), 92, C_WHITE); PopA(n);
	Head(V2(x, y + 50.6), won ? "VICTORY" : "DEFEAT", 60, c);
	if (!series) { PopA(o); return; }
	y += 124.6; n = max(1, sr_n); sw = min(96, (CW - 112 - (n - 1) * 8) / n); sh = 54 * sw / 96;      // (a long series': narrower, on screen)
	Label(V2(x, y), strcat("SERIES   ", ftos(sr_us), " - ", ftos(sr_them)), 14, 0.25, C_FG2);
	for (i = 0; i < sr_n; i++) {
		p = V2(x + i * (sw + 8), y + 22); z = V2(sw, sh);
		n = PushA(sr_win[i] ? 1 : 0.35); MapShot(p, z, sr_map[i], 8 * W); Nine(p, z, 8 * W, "rr-white", C_BLACK, 0.353);
		LabelFit(p + V2(6, sh - 6 - CapH(10)), sr_map[i], 10, 0.25, sw - 12, C_WHITE); PopA(n);
		if (sr_win[i]) { Card(p + V2(sw - 22, 4), V2(18, 18), sr_win[i] == 1 ? C_WINDEEP : C_LOSSDEEP, 1); HeadIn(p + V2(sw - 22, 4), V2(18, 18), sr_win[i] == 1 ? "W" : "L", 11.2, CENTER, C_WHITE); }
	}
	if (ss_end_title != "") { Label(V2(x, y + 92), ss_end_title, 14, 0.25, c); TBody(); TextAt(V2(x, y + 112), Fit(ss_end_body, 13, CW * 0.3), 13, C_FG); }
	PopA(o);
};

// what the series' report says of you: your QWLR over it (the demos' analysis brings it), a placement game the last of them
float su_q, su_q_for, su_q_got, su_done;
void() SuReport = {
	local float slot, d, a, p, i, j, n, sum; local string me;
	if (su_q_for != ss_id) { su_q_for = ss_id; su_q = -1; su_q_got = 0; su_done = 0; }
	if (ss_report <= 0) return;
	slot = Get(strcat("/api/matches/", ftos(ss_report)), su_q < 0 ? 8 : 3600); d = D(slot); if (!d || doc_got[slot] == su_q_got) return;
	su_q_got = doc_got[slot]; me = strtolower(me_name); a = J(J(d, "series"), "maps"); p = J(d, "players"); n = 0; sum = 0;
	for (j = 0; j < JLen(p); j++) if (strtolower(JS(JAt(p, j), "username")) == me) su_done = JF(JAt(p, j), "placement_complete");
	for (i = 0; i < max(1, JLen(a)); i++) {
		if (JLen(a)) p = J(JAt(a, i), "players");
		for (j = 0; j < JLen(p); j++) { d = JAt(p, j); if (strtolower(JS(d, "username")) == me && !Nil(J(d, "rating"))) { sum += JF(d, "rating"); n++; } }
	}
	if (n) su_q = sum / n;
};
void(float s) SuQwlr = {      // the right: it counting up in its band's colour, the band's name under it, its emblem beside it
	local float known, e, cy, ix, tr, o; local vector c;
	e = Arrive(s, 0.4, 0.45); if (e <= 0) return; known = su_q >= 0; cy = CH * 0.44; ix = CW - 148 + 18 * (1 - e); tr = ix - 16; c = known ? QwlrRGB(su_q) : C_FAINT; o = PushA(e);
	Pic(V2(ix, cy - 46), '92 92 0', "icon-qwlr", known ? 1 : 0.3); LabelIn(V2(tr - 400, cy - 44), '400 14 0', "QWLR - THIS SERIES", 12, 0.3, RIGHT, C_FG2);
	HeadIn(V2(tr - 400, cy - 28), '400 50 0', known ? Fixed(su_q * Arrive(s, 0.7, 1.3), 2) : "-", 48, RIGHT, c); LabelIn(V2(tr - 400, cy + 26), '400 14 0', known ? QwlrTier(su_q) : "PENDING", 12, 0.3, RIGHT, c); PopA(o);
};

// the left, its mirror: the runes the match earned you, once your points are counted: a charge of light, the landing, the count,
// then its light breathing. Nothing paid, nothing shown
const vector C_EMBCORE = '1 0.929 0.824';
const vector C_EMBAMBER = '1 0.745 0.451';
const vector C_EMBHALO = '0.902 0.549 0.275';
float rw_for, rw_at, rw_n, rw_bal; string rw_ev;      // in since then (the summary's clock; -1 not yet), how many, your balance after, the event that boosted it
void(float cx, float cy, float t) RuneLight = {
	local float ch, land, ring, fl, i, u, a, v, z;
	ch = Clamp01(t / 0.3); land = t - 0.3; ring = Clamp01(land / 0.55); fl = land < 0 ? 0 : 1 - Clamp01(land / 0.35); ui_add = 1;
	PicC(cx, cy, 185, 185, "glow-white", C_EMBHALO, land < 0 ? 0.5 * ch * ch : 0.34 + 0.04 * sin(ui_t * 1.7) + 0.4 * fl); PicC(cx, cy, 92, 92, "glow-white", C_EMBCORE, 0.9 * fl);
	z = 218 * OutCubic(ring); if (ring > 0 && ring < 1) PicC(cx, cy, z, z, "ring-soft", C_EMBAMBER, (1 - ring) * (1 - ring) * 0.8);
	for (i = 0; i < 16; i++) {      // embers flung out and up, slowing, going out
		v = 1.1 * (0.55 + 0.45 * Hash(i * 5)); u = land / v; if (u <= 0 || u >= 1) continue;
		a = PI2 / 2 * (0.15 + 0.7 * Hash(i * 3)); v = 84 * (1.2 + 1.6 * Hash(i * 7)) * OutCubic(u) * v; z = 3 + 4 * Hash(i * 11);
		PicC(cx + cos(a) * v * (Mod(i, 2) ? 1 : -1), cy - sin(a) * v, z, z * 2.5, "glow-white", Mix(C_EMBCORE, C_EMBAMBER, Hash(i * 13)), (1 - u) * 0.95);
	}
	ui_add = 0;
};
void(float s) SuRunes = {
	local float d, v, t, h, cx, cy, tx, o;
	if (rw_for != ss_id || s < rw_at) { if (rw_for != ss_id) { rw_n = 0; rw_ev = ""; } rw_for = ss_id; rw_at = -1; }
	if (rw_n <= 0 && ss_report > 0) {
		d = D(Get(strcat("/api/shop/reward/", ftos(ss_report)), 3)); v = JF(d, "runes"); if (v > 0 && v <= 1000000) { rw_n = v; rw_bal = Nil(J(d, "balance")) ? -1 : JF(d, "balance"); }
		v = JF(J(d, "event"), "multiplier"); if (v > 0 && v <= 100 && JS(J(d, "event"), "name") != "") rw_ev = strcat(v == floor(v) ? ftos(v) : Fixed(v, floor(v * 10) == v * 10 ? 1 : 2), "X ", strtoupper(JS(J(d, "event"), "name")));
	}
	if (rw_n <= 0) return; if (rw_at < 0) rw_at = s; t = s - max(2.45, rw_at); if (t <= 0) return;
	cx = 56 + 42 * RUNE_A; cy = CH * 0.44; tx = 74 + 84 * RUNE_A; RuneLight(cx, cy, t);
	h = 84 * (t < 0.3 ? 0.7 + 0.5 * t : 0.85 + 0.15 * OutBack(Clamp01((t - 0.3) / 0.3))); o = PushA(Arrive(t, 0, 0.3)); PicC(cx, cy, h * RUNE_A, h, "rune", C_WHITE, 1); PopA(o);
	o = PushA(Arrive(t, 0.3, 0.45)); LabelIn(V2(tx, cy - 44), '400 14 0', "RUNES EARNED", 12, 0.3, LEFT, C_FG2); HeadIn(V2(tx, cy - 28), '400 50 0', strcat("+", ftos(floor(rw_n * Arrive(t, 0.45, 1) + 0.5))), 48, LEFT, C_CREAM);
	if (rw_ev != "") LabelIn(V2(tx, cy + 26), '400 14 0', rw_ev, 12, 0.3, LEFT, C_WIN); if (rw_bal >= 0) LabelIn(V2(tx, cy + (rw_ev != "" ? 46 : 26)), '400 14 0', strcat(Thousands(rw_bal), " TOTAL"), 12, 0.3, LEFT, C_DIM); PopA(o);
};

// the foot: the way to the next tier, a badge at either end. The groove filled to where you were in your tier's colour, this
// series' part in the word's, lit along it, a light sweeping it now and then; its head marked, throwing sparks while it counts
void(vector c, float before, float after, float e, float flash) SmBar = {
	local float w, x, y, cy, ti, lo, n, a, b, at, cnt, o, i, u, v, hx, mw; local vector tc; local string str;
	if (e <= 0) return; o = PushA(e); w = CW * 0.46; x = (CW - w) / 2; y = CH * 0.79 + 18 * (1 - e); cy = y + 7; ti = TierOf(floor(ru_shown)); tc = TierRGB(ti); lo = TierMin(ti); n = ti < 6 ? TierMin(ti + 1) - lo : 0;
	a = n ? Clamp01((min(before, ru_shown) - lo) / n) : 1; b = n ? Clamp01((max(before, ru_shown) - lo) / n) : 1; at = n ? Clamp01((ru_shown - lo) / n) : 1; v = ru_say; cnt = (v != after && ss_delta);
	Pic(V2(x - 78, cy - 31), '62 62 0', strcat("tier-", TierName(ti)), 1); THead(); ttr = 0.04; str = Thousands(lo); TextAt(V2(x - 47 - TextW(str, 15) / 2, cy + 37), str, 15, C_FG2);
	if (n) { Pic(V2(x + w + 16, cy - 31), '62 62 0', strcat("tier-", TierName(ti + 1)), 1); THead(); ttr = 0.04; str = Thousands(lo + n); TextAt(V2(x + w + 47 - TextW(str, 15) / 2, cy + 37), str, 15, C_FG2); }
	Label(V2(x, y - 26), "RANK PROGRESS:  ", 14, 0.2, C_WHITE); Label(V2(x + LabelW("RANK PROGRESS:  ", 14, 0.2), y - 26), strcat(ftos(floor(at * 100 + 0.5)), "%"), 14, 0.2, c);
	LabelR(x + w, y - 26, n ? strcat(ftos(max(0, lo + n - v)), " TO ", TierName(ti + 1)) : "THE TOP TIER", 12, 0.2, C_FG2);
	Nine(V2(x, y), V2(w, 14), 7, "rr-bg", C_WHITE, 1);
	if (b > 0.001) {
		PicT(V2(x - 8, y - 9), V2(w * b + 16, 32), "glow-line", c, cnt ? 0.6 : 0.35); Clip(V2(x, y), V2(w * b, 14)); if (a > 0.001) Nine(V2(x, y), V2(w * a + 14, 14), 7, "rr-white", tc, 0.85);
		if (b > a) { hx = a > 0.001 ? x + w * a - 14 : x; Clip(V2(x + w * a, y), V2(w * (b - a), 14)); Nine(V2(hx, y), V2(x + w * b + 14 - hx, 14), 7, "rr-white", c, 0.95); ClipEnd(); }
		u = PushA(0.25); RoundPic(V2(x, y), V2(w * b + 14, 14), V2(x, y), V2(w * b + 14, 14), "ramp-x", '1 1 0.999', 7); PopA(u); ui_add = 1;
		for (i = 0; i < 2; i++) { u = ui_t / (i ? 3.7 : 2.3) + i * 0.43; u = (u - floor(u)) * 1.6 - 0.3; if (u > 0 && u < 1) PicC(x + w * b * u, cy, 70, 42, "glow-white", C_WHITE, 0.55 * sin(PI2 / 2 * u)); }
		if (flash > 0) Fill(V2(x, y), V2(w * b, 14), C_WHITE, 0.863 * flash); ui_add = 0; ClipEnd();
	}
	hx = x + w * at; ui_add = 1; PicC(hx, cy, cnt ? 90 : 60, cnt ? 56 : 42, "glow-white", c, 0.35 + 0.45 * (cnt ? 1 : 0.5 + 0.5 * sin(ui_t * 1.9)));
	for (i = 0; cnt && i < 6; i++) { u = ui_t / 0.6 + i * 0.618; u -= floor(u); PicC(hx - 26 * u, cy + sin(i * 2.1 + u * 4) * 14 * u, 5, 5, "mote-diamond", Mod(i, 2) ? C_WHITE : c, 1 - u); }
	ui_add = 0; Fill(V2(hx - 1, y - 7), '2 28 0', C_WHITE, 1); THead(); ttr = 0.04; str = Thousands(v); mw = TextW(str, 17) / 2; TextAt(V2(bound(x + mw, hx, x + w - mw) - mw, y + 27), str, 17, C_WHITE); PopA(o);
};
void(float s, float won, vector c) Summary = {
	local float e, o, x, i, n, before, after, d, k, ti, cx, cy, sz, w, by, half, right, plain;
	local vector p, z;
	local string str;
	cx = CW / 2; cy = CH * SU_EY; plain = (ss_qp || !st_known || !pl_ranked[0]);
	after = st_known ? st_elo[ss_mode] : me_elo; before = after - ss_delta;
	RankCount(s, before, after); ti = TierOf(ru_say); e = Arrive(s, 0, 0.45);
	if (plain) {      // no rating to show: what it was, then what that means
		ru_on = 0; ui_add = 1; PicT(V2(cx - SU_EM * 0.55, 0), V2(SU_EM * 1.1, cy), "light-band", C_WHITE, 0.16 * e); ui_add = 0;
		o = PushA(e); THead(); ttr = 0.04; TextIn(V2(0, cy - 36 + 18 * (1 - e)), V2(CW, 72), ss_qp ? "QUICK PLAY" : su_done ? "PLACEMENTS COMPLETE" : "PLACEMENT MATCH", 72, CENTER, C_WHITE); PopA(o);
		o = PushA(Arrive(s, 0.15, 0.45)); BodyIn(V2(0, cy + 58), V2(CW, 22), ss_qp ? "This match doesn't move your ladder rating." : su_done ? "Your rank has been decided - it's revealed as you continue." : "Your points stay hidden until your placements are done.", 18, CENTER, C_DIM); PopA(o);
	}
	else {
		RankUnder(s); d = s - ru_blast; k = (ru_on && s < ru_blast) ? Clamp01((s - ru_at) / 0.85) : 0;
		sz = SU_EM * (0.85 + 0.15 * OutBack(e)) * ((ru_on && d >= 0) ? 1 + 0.5 * (1 - OutBack(Clamp01(d / 0.45))) : 1); cx += 4 * k * k * sin(s * 70);
		ui_add = 1; PicT(V2(cx - SU_EM * 0.55, 0), V2(SU_EM * 1.1, cy), "light-band", C_WHITE, 0.16 * e); PicC(cx, cy, SU_EM * 2.6, SU_EM * 2.2, "glow-white", TierRGB(ti), 0.28 * e * (1 - 0.7 * k)); ui_add = 0;
		o = PushA(e); TierBadge(V2(cx - sz / 2, cy - sz / 2), sz, ti, 1); PopA(o);
		e = Arrive(s, 0.15, 0.45); o = PushA(e); if (!ru_on || d < 0) HeadIn(V2(0, cy + 117 + 8 * (1 - e)), V2(CW, 40), TierName(ti), 40, CENTER, C_WHITE); PopA(o);
		// the bracket under it, drawn out from the middle, dipping under the name
		e = Arrive(s, 0.25, 0.6); half = 330 * OutCubic(e); by = cy + 171; w = min(half, 210); k = 26 * Clamp01(half / 210); o = PushA(0.7 * e);
		Line(V2(cx - w, by + k), V2(cx + w, by + k), 1.5, C_DIM, 1);
		if (half > 210) for (i = -1; i < 2; i += 2) { n = 210 + 0.3 * (half - 210); Line(V2(cx + i * 210, by + k), V2(cx + i * n, by), 1.5, C_DIM, 1); Line(V2(cx + i * n, by), V2(cx + i * half, by), 1.5, C_DIM, 1); }
		PopA(o); cx = CW / 2;
		RankOver(s, SU_EM);
		// your points, top right
		e = Arrive(s, 0.3, 0.45); o = PushA(e); right = CW - 56 + 18 * (1 - e);
		LabelIn(V2(right - 400, 56), V2(400, 14), "ELO", 12, 0.3, RIGHT, C_FG2);
		str = Thousands(ru_say); HeadIn(V2(right - 400, 72), V2(400, 64), str, 64, RIGHT, C_WHITE); w = HeadW(str, 64);
		str = !ss_delta_known ? "PENDING" : ss_delta ? strcat(won ? "VICTORY   " : "DEFEAT   ", ss_delta > 0 ? "+" : "", Num(ru_say - before)) : "NO CHANGE";
		n = HeadW(str, 17) + 28; p = V2(right - w - 18 - n, 87); z = V2(n, 34);
		Fill(p, z, (ss_delta_known && ss_delta) ? (ss_delta > 0 ? C_WINDEEP : C_LOSSDEEP) : C_BOX, 1);
		HeadIn(p, z, str, 17, CENTER, (ss_delta_known && ss_delta) ? C_WHITE : C_DIM); PopA(o);
		SmBar(c, before, after, Arrive(s, 0.5, 0.45), (ru_on && d >= 0) ? 1 - Clamp01(d / 0.5) : 0);
	}
	SummaryWord(s, won, c, 1); SuQwlr(s); SuRunes(s);
	e = Arrive(s, ru_on ? ru_blast + 1.3 : 0.9, 0.45); if (e <= 0) return; o = PushA(e); cx = CW / 2;
	Button(H_REQUEUE, V2(cx - 206, CH - 66 + 18 * (1 - e)), V2(200, 46), BTN_MUTED, "REQUEUE");
	Button(H_NEXT, V2(cx + 6, CH - 66 + 18 * (1 - e)), V2(200, 46), BTN_PRIMARY, "NEXT");
	PopA(o);
};

// Called off, or gone: told once, in the brain's words (state.qc)
void() OutcomeDone = { if (oc_kind == OC_NOTICE) oc_kind = 0; else if (oc_kind && !oc_go) oc_go = ui_t; Sound("tick"); };
float(float key) OutcomeKey = {      // the verdict's read before anything under it
	if (oc_kind != OC_VERDICT || key == K_MOUSE1 || key == K_MOUSE2 || key == 96 || key == 126) return 0;
	if (ui_t - oc_at > 0.25 && (key == K_ENTER || key == 172 || key == K_SPACE || key == K_ESC)) OutcomeDone();
	return 1;
};
void() OutcomeDraw = {
	local float out, left, y, o, a; local string pen;
	if (oc_kind != OC_VERDICT) return;
	out = oc_go ? 1 - Clamp01((ui_t - oc_go) / 0.2) : 1; if (out <= 0) { oc_kind = 0; return; }
	left = max(0, (oc_ban > ui_t ? oc_ban : oc_cool) - ui_t); pen = !left ? "" : oc_ban > ui_t ? "QUEUE BAN" : "QUEUE COOLDOWN"; a = CapH(15 * W);
	o = PushA(out); dg_hold = 1; DlgBtn(H_OUTCOME, BTN_PRIMARY, "OK");
	DialogBegin(540 * W, a + (q_state == Q_SEARCH ? 14 * W + CapH(13 * W) : 0) + (left ? 76 * W : 0), oc_kick, strtoupper(oc_title), C_LOSS, Clamp01((ui_t - oc_at) / 0.25)); dg_hold = 0;
	y = dg_p_y; TBody(); TextAt(dg_p, Fit(oc_body, 15 * W, dg_z_x), 15 * W, C_FG); y += a;
	if (q_state == Q_SEARCH) { y += 14 * W; TextAt(V2(dg_p_x, y), strcat("You're back in the queue (", Clock(ui_t - q_joined), ")."), 13 * W, C_FG2); y += CapH(13 * W); }
	if (left) {
		y += 22 * W; Box(V2(dg_p_x, y), V2(dg_z_x, 54 * W), C_BOX); PicC(dg_p_x + 26 * W, y + 27 * W, 20 * W, 20 * W, "icon-schedule", C_LOSS, 1);
		LabelIn(V2(dg_p_x + 44 * W, y), V2(dg_z_x, 54 * W), strcat(pen, "  -  YOU CAN QUEUE AGAIN IN"), 10 * W, 0.3, LEFT, C_FG2);
		HeadIn(V2(dg_p_x, y), V2(dg_z_x - 18 * W, 54 * W), left >= 3600 ? strcat(ftos(floor(left / 3600)), "H ", substring(ftos(100 + Mod(floor(left / 60), 60)), 1, 2), "M") : Clock(left), 22 * W, RIGHT, C_LOSS);
	}
	DialogEnd(); PopA(o);
};
void() OutcomeNotice = {      // over the queue box, or where it would be
	local float e, o; local vector p;
	if (oc_kind != OC_NOTICE) return;
	e = OutCubic(Clamp01((ui_t - oc_at) / 0.3)); p = V2(CW / 2 - 200, qb_y - 74 + 12 * (1 - e)); o = PushA(e);
	Drop(p, '400 64 0', 18, 0.7); Box(p, '400 64 0', C_BOX); PicC(p_x + 27, p_y + 32, 22, 22, "icon-alert", C_GOLD, 1);
	Button(H_OUTCOME, p + '288 14 0', '96 36 0', BTN_MUTED, "DISMISS");
	THead(); TextAt(p + '50 14 0', Fit(strtoupper(oc_title), 15, 192), 15, C_WHITE);
	TBody(); TextAt(V2(p_x + 50, p_y + 50 - CapH(12)), Fit(oc_body, 12, 192), 12, C_FG2); PopA(o);
};

float tab_dn;      // TAB held
float(float x, float cy, float h, string k, string s, float draw) Keycap;      // (clips.qc)
float() Flying;      // (intro.qc)
void(float p) AfTo = { if (p > 1 && !mocked && clientstate() == 2 && !isdemo()) localcmd("disconnect\n"); af_from = af_ph; af_was = ui_t - af_t0; af_ph = p; af_t0 = ui_t; af_skip = 0; af_heard = 0; };      // (past its board: its game's left)
void(float t, float at, string s) AfCue = { if (!ui_inert && af_heard < at && t >= at) Sound(s); };      // (going over into the next, it's been heard)
void(float m, float t) EndBoard = {      // its last map's board on its own over it: flown over while the game's still there, else its shot
	local float o;
	if (Flying()) Fill('0 0 0', V2(CW, CH), C_BLACK, 0.55);
	else { Fill('0 0 0', V2(CW, CH), C_BLACK, 1); CoverPic('0 0 0', V2(CW, CH), HasShot(sr_map[m]) ? Shot(sr_map[m]) : "mapshot/_none", 16 / 9, 0); Fill('0 0 0', V2(CW, CH), C_BLACK, 0.62); }
	BoardDraw(m, t); Keycap(CW - 40 - Keycap(0, 0, 30, "ESC", "CONTINUE", 0), CH - 40, 30, "ESC", "CONTINUE", 1);
	o = max(1 - t / 0.4, af_skip ? (ui_t - af_skip) / 0.4 : 0); if (o > 0) Fill('0 0 0', V2(CW, CH), C_BLACK, min(1, o));
};
float() LastMap = { local float i; for (i = max(0, sr_n - 1); i > 0 && !sr_win[i]; i--) {} return i; };
void() EndTab = { if (tab_dn) { Fill('0 0 0', V2(CW, CH), C_BLACK, 0.7); BoardDraw(wt_on ? ig_map : LastMap(), 30); } };      // TAB held over its end: its board, all of it at once
void(float t, float won, vector c) SummaryView = {      // out of black, on a match's ground
	Fill('0 0 0', V2(CW, CH), '0.0784 0.0824 0.0980', 1); Backdrop(InOutCubic(Clamp01(t / 0.9))); SuReport(); AfCue(t, 0.45, "whoosh");
	if (t >= 0.45) Summary(t - 0.45, won, c); if (t < 0.8) Fill('0 0 0', V2(CW, CH), C_BLACK, 1 - OutCubic(t / 0.8));
};
void(float t, float won, vector c) VictoryView = {      // the word on the menu's ground in its greys, its sides lit; going over into the summary
	local float b, out, o, a;
	b = t - 0.35; out = 1 - InOutCubic(Clamp01((b - 2.6) / 0.5)); AfCue(t, 0.35, won ? "victory" : "defeat"); AfCue(t, 0.35, "sting_bass"); SuReport();
	Fill('0 0 0', V2(CW, CH), '0.0784 0.0824 0.0980', 1);
	if (out > 0) {
		o = PushA(out); Ground('0 0 0', '0 0 0', t * 0.4); PopA(o); a = 0.35 * OutCubic(Clamp01(t / 1.2)) * out; ui_add = 1;
		PicT('0 0 0', V2(CW * 0.32, CH), "ramp-x-r", c, a); PicT(V2(CW * 0.68, 0), V2(CW * 0.32, CH), "ramp-x", c, a); PicT('0 0 0', V2(CW * 0.16, CH), "edge-glare", c, a); PicT(V2(CW * 0.84, 0), V2(CW * 0.16, CH), "edge-glare-r", c, a); ui_add = 0;
	}
	Backdrop(InOutCubic(Clamp01((b - 2.6) / 0.9))); if (b <= 0) return;
	if (out > 0) { o = PushA(out); Sting(won, "", won ? "VICTORY" : "DEFEAT", c, b); PopA(o); }
	if (b >= 2.9) Summary(b - 2.9, won, c);
};
void() Result = {
	local float t, won, o, going;
	local vector c;
	t = StateAge(); won = Won(); c = won ? C_WIN : C_LOSS; Hit(H_BACK, '0 0 0', V2(CW, CH));
	if (af_q0 != q_state_t0) {      // its end seen in its game: the word over it. Else its board first (not played out: nothing to look back on)
		af_q0 = q_state_t0; ru_heard = 0; af_seen = (!mocked && ss_end_title == "" && clientstate() == 2 && !isdemo()); AfTo(af_seen ? 0 : (mocked || ss_end_title != "") ? 4 : 1);
	}
	t = ui_t - af_t0; going = (af_ph == 3 && t < 0.4);
	if (!af_ph) {
		AfCue(t, 0.35, won ? "victory" : "defeat"); AfCue(t, 0.35, "sting_bass"); af_heard = t;
		Fill('0 0 0', V2(CW, CH), C_BLACK, 0.5 * OutCubic(Clamp01(t / 0.5))); Sting(won, "", won ? "VICTORY" : "DEFEAT", c, t - 0.35); if (t > 5.6) Fill('0 0 0', V2(CW, CH), C_BLACK, min(1, (t - 5.6) / 0.4)); EndTab();
		if (t >= 6 || clientstate() != 2) AfTo(1); return;
	}
	if (af_ph == 1) {      // till its play of the game's in
		EndBoard(LastMap(), t);
		if (!af_skip && t >= 8 && !((ss_status != "finished" || (pg_st == PG_ASK && !pg_fail) || pg_st == PG_FETCH) && StateAge() < PG_WAIT && !mocked)) af_skip = ui_t;
		if (af_skip && ui_t - af_skip >= 0.4) { AfTo(af_seen ? 2 : 4); if (pg_st == PG_READY && !pg_seen) PotgPlay(); }
		return;
	}
	if (af_ph == 3) { Fill('0 0 0', V2(CW, CH), '0.0784 0.0824 0.0980', 1); Progress(t); }
	if (going) { o = PushA(1 - t / 0.4); ui_inert++; if (af_from == 4) VictoryView(af_was + t, won, c); else SummaryView(af_was + t, won, c); ui_inert--; PopA(o); }      // (going over it)
	else if (af_ph == 4) VictoryView(t, won, c); else if (af_ph == 2) SummaryView(t, won, c);
	af_heard = t;
};
void(float key) AfNext = {      // ENTER, ESC, NEXT: on to what's next of it
	if (!af_ph) { if (key == K_ESC) AfTo(1); return; }
	if (af_ph == 1) { if (!af_skip) af_skip = ui_t; return; }
	if (af_ph != 3) { if (RankHolds()) return; Sound("confirm"); if (key == K_ESC) { MatchDone(); menu_t0 = ui_t; } else AfTo(3); return; }
	if (key == K_ESC) { Sound("confirm"); MatchDone(); menu_t0 = ui_t; } else af_t0 = min(af_t0, ui_t - 7.9);
};
