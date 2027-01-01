// A player: OVERVIEW, MATCHES, STATISTICS, MASTERY, ACHIEVEMENTS, RELICS, CLIPS; yours, CUSTOMIZATION.

const float PF_OVER = 0;
const float PF_MATCHES = 1;
const float PF_STATS = 2;
const float PF_MASTERY = 3;
const float PF_ACH = 4;
const float PF_RELICS = 5;
const float PF_CLIPS = 6;
const float PF_CUSTOM = 7;
const float OVT = 35.91;               // a section's title
const float OVD = 35.91;               // a dropdown on it
const float PM = 5;                    // the profile's modes: MODES' own, in their order
const float PP_MODE = 32;              // pressed: a mode's row
const float PP_CAT = 33;               // ...a rarity
const float PP_REL = 34;               // ...a relic (f: its place)
const float PP_RTURN = 53;             // ...the one on show, dragged round
const float PP_KIND = 35;              // ...a kind of cosmetics
const float PP_ITEM = 36;              // ...one of them, tried on
const float PP_WEAR = 37;              // ...kept
const float A_MATCH = 38;              // ...a match's report, by id
const float A_DEMO = 39;               // ...a map's demo watched: s "id|map"

string pf_who; float pf_own; float pf_mode, pf_cat, rl_sel, rl_t0, rl_yaw; float cu_try, cu_t0, cu_view; var float cu_kind = 1;
float pf_s;                            // the profile's own answer (slot)
string pf_drop;

string() ProfileTabs = { return strcat("OVERVIEW|MATCHES|STATISTICS|MASTERY|ACHIEVEMENTS|RELICS|CLIPS", (pg_arg == "" || pg_arg == me_name) ? "|CUSTOMIZATION" : ""); };
float() HeroOn = { return cvar("qwl_hero"); };      // CUSTOMIZATION's HERO, put away for now as the client has it (qwl_hero 1: there). He still stands on PLAY and in the line-ups
string() ProfileSubs = { return (HeroOn() && pg_tab[SCR_PROFILE] == PF_CUSTOM) ? "PROFILE|HERO" : ""; };
string(string tail) UserPath = { return strcat("/api/user/", uri_escape(pf_who), tail); };
float() SeasonNow = {
	local float a, i, n;
	a = J(D(Get("/api/seasons", 600)), "items"); n = JLen(a);
	for (i = 0; i < n; i++) if (JF(JAt(a, i), "active")) return JF(JAt(a, i), "id");
	return 0;
};
float(float season) PfStats = { return Get(UserPath(strcat("/stats?region=eu", season ? strcat("&season_id=", ftos(season)) : "")), 30); };
float(float season) PfSeason = { if (!season) season = SeasonNow(); return Get(UserPath(strcat("/matches?limit=40", season ? strcat("&season_id=", ftos(season)) : "")), 45); };
float(float m, string who) LineOf = {      // their line in a match
	local float a, i, n;
	a = J(m, "players"); n = JLen(a); who = strtolower(who);
	for (i = 0; i < n; i++) if (strtolower(JS(JAt(a, i), "username")) == who) return JAt(a, i);
	return 0;
};
string(string s) MapName = { return s == "" ? "?" : strtoupper(s); };

// --- the header: their card, their name and clans, their ranks

float(float node) ModeBefore = { return JF(node, "rank") ? 100000 + JF(node, "elo") : JF(node, "wins") + JF(node, "losses"); };
void(vector p, float w, float h, float d) RankedModes = {
	local float n, i, j, x, cy, em, ph, tw, head, k, best, t, ty, rw, node, placed;
	local string used, s;
	local vector c;
	head = p_y + 18 * W; Label(V2(p_x, head), "COMPETITIVE", 11 * W, 0.3, C_DIM);
	cy = (head + CapH(11 * W) + 10 * W + p_y + h - 18 * W) / 2; em = min(78 * W, 2 * (cy - head - CapH(11 * W)) - 4 * W); ph = em * 0.66; tw = 268 * W; x = p_x;
	n = 0; for (i = 0; i < PM; i++) if (JF(J(J(d, "modes"), ModeId(i)), "played")) n++;
	if (!n) {
		c = C_UNRANKED; PicT(V2(x + em / 2, cy - ph / 2), V2(tw - em / 2, ph), "hwash", c, 0.4); FacetBand(V2(x + em / 2, cy - ph / 2), V2(tw - em / 2, ph), c, 0.3, 1, 0);
		Pic(V2(x, cy - em / 2), V2(em, em), "tier-unranked", 1); ty = cy - (CapH(10.5 * W) + 9 * W + CapH(19 * W)) / 2;
		Label(V2(x + em + 10 * W, ty), "ALL MODES", 10.5 * W, 0.25, C_DIM); THead(); TextAt(V2(x + em + 10 * W, ty + CapH(10.5 * W) + 9 * W), "UNRANKED", 19 * W, C_FG2);
		x += tw + 24 * W; if (x + 160 * W > p_x + w) return;
		w = min(p_x + w - x, 380 * W); s = pf_own ? "Win your placement games in any mode to earn your first rank." : "No ranked games played this season yet.";
		TBody(); Para(V2(x, cy - (ParaH(s, 15 * W, w, 22 * W) - 22 * W + CapH(15 * W)) / 2), s, 15 * W, w, 22 * W, C_FG2);
		return;
	}
	used = "";
	for (i = 0; i < n; i++) {
		best = -1; k = 0;
		for (j = 0; j < PM; j++) { node = J(J(d, "modes"), ModeId(j)); if (JF(node, "played") && strstrofs(used, ftos(j)) < 0 && ModeBefore(node) > best) { best = ModeBefore(node); k = j; } }
		used = strcat(used, ftos(k)); node = J(J(d, "modes"), ModeId(k)); placed = (!Nil(J(node, "elo")) && !Nil(J(node, "rank"))); t = TierOf(JF(node, "elo")); c = placed ? TierRGB(t) : C_UNRANKED;
		if (x + tw > p_x + w) { THead(); TextIn(V2(x, cy - ph / 2), V2(60, ph), strcat("+", ftos(n - i)), 22 * W, LEFT, C_FG2); return; }
		PicT(V2(x + em / 2, cy - ph / 2), V2(tw - em / 2, ph), "hwash", c, 0.4); FacetBand(V2(x + em / 2, cy - ph / 2), V2(tw - em / 2, ph), c, 0.3, 1, 0);
		if (placed) TierBadge(V2(x, cy - em / 2), em, t, 1); else Pic(V2(x, cy - em / 2), V2(em, em), "tier-unranked", 1);
		rw = 0;
		if (!placed) rw = Record(x + tw - 4 * W, cy, 22 * W, JF(node, "wins"), JF(node, "losses")) + 14 * W;
		else { s = strcat("#", ftos(JF(node, "rank"))); THead(); rw = TextW(s, 26 * W); TextAt(V2(x + tw - 4 * W - rw, cy - CapH(26 * W) / 2), s, 26 * W, PlaceRGB(JF(node, "rank"), C_WHITE)); rw += 14 * W; }
		ty = cy - (CapH(10.5 * W) + 9 * W + CapH(19 * W)) / 2;
		Label(V2(x + em + 10 * W, ty), ModeLabel(k), 10.5 * W, 0.25, C_FG2);
		tf = F_DISP; ttr = 0.03; TextAt(V2(x + em + 10 * W, ty + CapH(10.5 * W) + 9 * W), Fit(placed ? strtoupper(TierName(t)) : "IN PLACEMENT", 19 * W, tw - em - 14 * W - rw), 19 * W, placed ? C_WHITE : C_FG2);
		x += tw + 14 * W;
	}
};
void(vector p, float w, float d, float e) ProfileHead = {
	local float cw, ch, bh, by, x, k, n, i, id, nw, any, ny, cx, right, mm, t;
	local string s, av, co, fr;
	local vector b, c;
	cw = 180 * W; ch = cw * 4 / 3; bh = 150 * W; by = p_y + (ch - bh) / 2; av = JS(d, "avatar_id"); co = JS(d, "cover_id"); fr = JS(d, "frame_id");
	if (pf_own) { av = me_avatar; co = me_cover; fr = me_frame; }
	Card(V2(p_x + cw / 2, by), V2(w - cw / 2, bh), C_BOX, 1);
	mm = -1; k = 0; for (i = 0; i < PM; i++) { n = J(J(d, "modes"), ModeId(i)); if (JF(n, "wins") + JF(n, "losses") > mm) { mm = JF(n, "wins") + JF(n, "losses"); k = i; } }
	n = J(J(d, "modes"), ModeId(k)); c = Nil(J(n, "rank")) ? C_UNRANKED : TierRGB(TierOf(JF(n, "elo")));
	PicT(p - V2(cw * 0.6, cw * 0.6), V2(cw * 2.2, ch + cw * 1.2), "glow-white", c, 0.3); Drop(p, V2(cw, ch), 22, 1);
	PCard(p, V2(cw, ch), "", av, co, fr, JF(d, "online"));
	x = p_x + cw + 36 * W; n = J(d, "clans"); any = JLen(n); ny = by + (bh - CapH(46 * W) - (any ? 49 * W : 0)) / 2;
	s = JS(d, "username") == "" ? pf_who : JS(d, "username"); tf = F_DISP; ttr = 0.01; nw = TextW(s, 46 * W); TextAt(V2(x, ny), s, 46 * W, C_WHITE);
	nw += 14 * W + Flag(V2(x + nw + 14 * W, ny + CapH(46 * W) / 2), 11, JS(d, "country")); cx = x;
	for (i = 0; i < 2; i++) {      // their 4on4 clan, then their 2on2
		k = 0; for (t = 0; t < any; t++) if ((JS(JAt(n, t), "mode") == "2on2") == i) k = JAt(n, t); if (!k) continue;
		b = V2(cx, ny + CapH(46 * W) + 18 * W);
		Banner(b, V2(22 * W, 31 * W), JS(k, "name"), JS(k, "team"), Nil(J(k, "topcolor")) ? 4 : JF(k, "topcolor"), Nil(J(k, "bottomcolor")) ? 13 : JF(k, "bottomcolor"), 0.2);
		tf = F_DISP; ttr = 0.02; t = TextW(JS(k, "name"), 15 * W); TextAt(b + V2(32 * W, 3 * W), JS(k, "name"), 15 * W, C_WHITE);
		Label(b + V2(32 * W, 10 * W + CapH(15 * W)), i ? "2ON2 CLAN" : "4ON4 CLAN", 10.5 * W, 0.3, C_DIM); t = max(t, LabelW("4ON4 CLAN", 10.5 * W, 0.3));
		cx += 58 * W + t;
	}
	x += max(nw, cx - x) + 40 * W; Fill(V2(x, by + 24 * W), V2(1, bh - 48 * W), C_WHITE, 0.086); x += 40 * W; right = p_x + w - 36 * W;
	if (pf_own) {
		t = LabelW("EDIT PROFILE", 10 * W, 0.2) + 36 * W; id = Do(A_URL, strcat(ApiBase(), "/settings"), 0); b = V2(right - t, by + (bh - 38 * W) / 2);
		Card(b, V2(t, 38 * W), Hot(id) ? C_S3 : C_S2, 1); LabelIn(b, V2(t, 38 * W), "EDIT PROFILE", 10 * W, 0.2, CENTER, C_WHITE); Hit(id, b, V2(t, 38 * W)); Tip(id, CanOpen() ? "Your bio, country, Twitch and account, on the website." : "Your bio, country, Twitch and account, on the website. Copies its address."); right = b_x - 16 * W;
	}
	s = JS(d, "twitch");
	if (s != "" && Clean(strtolower(s), "abcdefghijklmnopqrstuvwxyz0123456789_")) {
		t = LabelW("TWITCH", 10 * W, 0.2) + 52 * W; id = Do(A_URL, strcat("https://www.twitch.tv/", s), 0); b = V2(right - t, by + (bh - 38 * W) / 2);
		Card(b, V2(t, 38 * W), Hot(id) ? '0.749 0.58 1' : '0.569 0.275 1', 1); Pic(b + V2(12 * W, 11 * W), V2(16 * W, 16 * W), "icon-twitch", 1); LabelIn(b + V2(34 * W, 0), V2(t, 38 * W), "TWITCH", 10 * W, 0.2, LEFT, C_WHITE); Hit(id, b, V2(t, 38 * W)); Tip(id, strcat("WATCH ", strtoupper(s), " ON TWITCH")); right = b_x - 36 * W;
	}
	if (d) RankedModes(V2(x, by), right - x, bh, d);
};

// --- the points over a season

float pt_n, pt_v[44], pt_id[44], pt_won[44], pt_up; string pt_vs[44];
string(float m, float l) PtVs = {      // who they played
	local float a, i, n; local string s;
	a = J(m, "players"); n = JLen(a); s = ""; for (i = 0; i < n; i++) if (JF(JAt(a, i), "team") != JF(l, "team")) s = strcat(s, s != "" ? ", " : "", JS(JAt(a, i), "username"));
	return s;
};
void(float a, string mode) PointsOf = {      // the oldest first; the first point: where it began
	local float i, n, m, l, b;
	pt_n = 0; n = JLen(a);
	for (i = n - 1; i >= 0 && pt_n < 43; i--) {
		m = JAt(a, i); if (JS(m, "mode") != mode) continue;
		l = LineOf(m, pf_who); if (!JF(l, "ranked") || JF(l, "elo_after") <= 0) continue;
		b = JF(l, "elo_before"); if (!pt_n && b > 0) { pt_v[0] = min(b, 99999); pt_id[0] = 0; pt_n = 1; }
		pt_v[pt_n] = bound(0, JF(l, "elo_after"), 99999); pt_id[pt_n] = JF(m, "id"); pt_won[pt_n] = JF(m, "won"); pt_vs[pt_n] = PtVs(m, l); if (!pt_n) pt_up = pt_v[0] - b; pt_n++;
	}
};
void(float right, float y) PointsMoved = { local float d; if (pt_n < 2) return; d = pt_v[pt_n - 1] - pt_v[0]; LabelR(right, y, strcat(d >= 0 ? "+" : "", ftos(d)), 17 * W, 0.02, d < 0 ? C_LOSS : C_WIN); };
void(vector p, vector z, float slot, string mode, string season, float e) PointsChart = {
	local float i, lo, hi, peak, span, step, x, y, y1, u, k, d, t, grid, reach, id, hot, sz, had, a, n;
	local vector q, r;
	local string s;
	if (pt_n < 2) {
		Box(p, z, C_BOX);
		if (!D(slot)) { Fetching(p, z, slot, "MATCHES"); return; }
		a = J(D(slot), "items"); n = JLen(a); had = 0;
		for (i = 0; i < n; i++) if (JS(JAt(a, i), "mode") == mode && JS(JAt(a, i), "type") == "solo") had = 1;
		LabelIn(p, z, had ? (season == "" ? "POINTS SHOW ONCE PLACEMENT IS DONE" : "ONLY PLACEMENT GAMES THAT SEASON: NO POINTS") : season == "" ? "NOT ENOUGH RANKED MATCHES YET" : "NOT ENOUGH RANKED MATCHES THAT SEASON", 9 * W, 0.3, CENTER, C_DIM);
		return;
	}
	q = p + V2(60 * W, 30 * W); r = z - V2(76 * W, 46 * W); lo = pt_v[0]; hi = lo; peak = 0; hot = -1;
	for (i = 1; i < pt_n; i++) { lo = min(lo, pt_v[i]); hi = max(hi, pt_v[i]); if (pt_v[i] > pt_v[peak]) peak = i; }
	span = max(hi - lo + 40, 80); lo = floor((lo + hi) / 2) - floor(span / 2); step = r_x / (pt_n - 1); reach = q_x + r_x * e;
	Box(p, z, C_BOX); grid = span > 400 ? 100 : span > 160 ? 50 : 25;
	for (t = (floor(lo / grid) + 1) * grid; t < lo + span; t += grid) LabelIn(V2(p_x + 16 * W, q_y + r_y - r_y * (t - lo) / span - 5), V2(34 * W, 10), Thousands(t), 7.5 * W, 0.15, RIGHT, C_DIM);
	d = 1 / ui_px;      // the ground under the line, a pixel's column at a time (as many as stand equally high at once), fading down into the box
	for (k = 0; k < pt_n - 1; k++) {
		x = q_x + k * step; if (x >= reach) break; t = min(x + step, reach); y = q_y + r_y - r_y * (pt_v[k] - lo) / span; y1 = r_y * (pt_v[k] - pt_v[k + 1]) / span;
		if (!y1) { Fill(V2(x, y), V2(t - x, q_y + r_y - y), C_ACCENT, 0.2745); continue; }
		for (; x < t; x += u) { u = min(max(d, floor(step / fabs(y1)) * d), t - x); n = y + y1 * (x - q_x - k * step) / step; Fill(V2(x, n), V2(u, q_y + r_y - n), C_ACCENT, 0.2745); }
	}
	PicT(V2(q_x - 1, q_y), V2(r_x + 2, r_y + 1), "ramp", C_BOX, 1);
	for (t = (floor(lo / grid) + 1) * grid; t < lo + span; t += grid) Hair(V2(q_x, q_y + r_y - r_y * (t - lo) / span), r_x, C_WHITE, 0.086);
	for (t = 1; t < 7; t++) if (TierMin(t) > lo && TierMin(t) < lo + span) {
		y = q_y + r_y - r_y * (TierMin(t) - lo) / span; Hair(V2(q_x, y), r_x, TierRGB(t), 0.47); LabelR(q_x + r_x - 4 * W, y - 4 * W - CapH(7.5 * W), TierName(t), 7.5 * W, 0.25, TierRGB(t));
	}
	for (k = 0; k < pt_n - 1; k++) {      // the line, as far as it's come
		x = q_x + k * step; if (x >= reach) break; y = q_y + r_y - r_y * (pt_v[k] - lo) / span; y1 = q_y + r_y - r_y * (pt_v[k + 1] - lo) / span;
		if (x + step > reach) y1 = y + (y1 - y) * (reach - x) / step; Line(V2(x, y), V2(min(x + step, reach), y1), 2.5 * W, C_ACCENT, 1);
	}
	for (i = 0; i < pt_n; i++) {
		x = q_x + i * step; y = q_y + r_y - r_y * (pt_v[i] - lo) / span; if (!pt_id[i] || x > reach + 0.01) continue;
		id = Do(A_MATCH, "", pt_id[i]); if (Hot(id)) hot = i; sz = (Hot(id) ? 13 : i == peak ? 11 : 9) * W;
		Nine(V2(x - sz / 2, y - sz / 2), V2(sz, sz), sz / 2, "rr-white", i == peak ? C_WHITE : C_ACCENT, 1); Nine(V2(x - sz * 0.225, y - sz * 0.225), V2(sz * 0.45, sz * 0.45), sz * 0.225, "rr-white", C_BOX, 1); Hit(id, V2(x - step / 2, p_y), V2(step, z_y));
	}
	x = q_x + peak * step;
	if (x <= reach) { y = q_y + r_y - r_y * (pt_v[peak] - lo) / span; s = strcat("PEAK ", Thousands(pt_v[peak])); LabelIn(V2(bound(q_x, x - 60 * W, q_x + r_x - 120 * W), y - 12 * W - CapH(8 * W)), V2(120 * W, CapH(8 * W)), s, 8 * W, 0.25, x < q_x + 60 * W ? LEFT : x > q_x + r_x - 60 * W ? RIGHT : CENTER, C_WHITE); }
	if (hot >= 0) {
		Fill(V2(q_x + hot * step, q_y), V2(1, r_y), C_WHITE, 0.086); t = hot > 0 ? pt_v[hot] - pt_v[hot - 1] : pt_up;
		tip_ask = strcat(pt_won[hot] ? "WIN  " : "LOSS  ", t >= 0 ? "+" : "", ftos(t), strcat("  -  ", Thousands(pt_v[hot]), " POINTS", pt_vs[hot] != "" ? strcat("  -  VS ", pt_vs[hot]) : ""));
	}
};

// --- OVERVIEW

float(float x, float y, float w, float d) OvModes = {
	local float i, h, id, n, most, ry, k, th, pad, sel, e, o, bx, bw, ax;
	h = (456 * W - (PM - 1) * 6 * W) / PM; most = 1;
	for (i = 0; i < PM; i++) { n = J(J(d, "modes"), ModeId(i)); most = max(most, JF(n, "wins") + JF(n, "losses")); }
	id = DYN + act_n; for (i = 0; i < PM; i++) Do(PP_MODE, "", i);
	for (i = 0; i < PM; i++) { ry = y + i * (h + 6 * W); e = ViewIn(1 + i, 0.04, 0.5); o = PushA(e); Grow(id + i, V2(x, ry), V2(w, h)); Box(V2(x, ry), V2(w, h), Hot(id + i) ? C_BOXHOT : C_BOX); GrowEnd(); PopA(o); }
	PickedRow(id + pf_mode, V2(x, y + Glide(0, pf_mode * (h + 6 * W))), V2(w, h), ViewIn(1 + pf_mode, 0.04, 0.5));
	for (i = 0; i < PM; i++) {
		ry = y + i * (h + 6 * W); sel = i == pf_mode; k = max(1, h / (60 * W)); th = 84 * W * k; pad = (h - 60 * W) / 2; n = J(J(d, "modes"), ModeId(i)); n = JF(n, "wins") + JF(n, "losses");
		e = ViewIn(1 + i, 0.04, 0.5); o = PushA(e); Grow(id + i, V2(x, ry), V2(w, h)); ax = ry + (h - 46 * W * k) / 2;
		Card(V2(x + 8 * W, ax), V2(th, 46 * W * k), C_NIGHT, 1); ModeArt(i, V2(x + 8 * W, ax), V2(th, 46 * W * k), V2(x + 8 * W, ax), V2(th, 46 * W * k), ui_t, !sel && !Hot(id + i), 1);
		bx = x + 24 * W + th; THead(); TextAt(V2(bx, ry + pad + 13 * W), ModeLabel(i), 16 * W, (sel || Hot(id + i)) ? C_WHITE : C_FG);
		tf = F_DISP; ttr = 0.02; TextAt(V2(x + w - 14 * W - TextW(Count(n, "MATCH", "MATCHES"), 13 * W), ry + pad + 14 * W), Count(n, "MATCH", "MATCHES"), 13 * W, sel ? C_WHITE : C_FG2);
		bw = w - th - 38 * W; ax = ry + h - pad - 17 * W; Nine(V2(bx, ax), V2(bw, 6 * W), 3 * W, "rr-white", sel ? C_DEEP : C_S3, 1);
		if (n) Nine(V2(bx, ax), V2(max(6 * W, bw * n / most), 6 * W), 3 * W, "rr-white", sel ? C_WHITE : C_DIM, 1);
		Hit(id + i, V2(x, ry), V2(w, h)); GrowEnd(); PopA(o);
	}
	return y + 456 * W;
};
void(float i, vector p, vector z, float n) SeasonTile = {
	local float cy, ih, placed, t, g, q, fy, e, wr;
	local vector c;
	local string f, l, s;
	g = JF(n, "wins") + JF(n, "losses"); placed = !Nil(J(n, "rank")); t = TierOf(JF(n, "elo")); q = Nil(J(n, "qwlr")) ? -1 : JF(n, "qwlr"); wr = g ? floor(100 * JF(n, "wins") / g + 0.5) : 0; e = PartIn(1 + i, 0.06, 0.6);
	c = (!JF(n, "played") || (i == 0 && !placed)) ? C_UNRANKED : i == 0 ? TierRGB(t) : i == 1 ? C_ACCENT : C_HOT;
	Box(p, z, C_S1); Clip(p + V2(1, 1), z - V2(2, 2)); PicT(p, V2(z_x, z_x / FASP), "stage-poly", c, 0.16); if (i == 0) FacetWaves(p + V2(1, 1), z - V2(2, 2), p, z_x, c, 0);
	ih = 66 * W; cy = p_y + 52 * W; PicC(p_x + z_x / 2, cy, ih * 2.4, ih * 2, "glow-white", c, 0.22); ClipEnd();
	if (i == 0) {
		if (placed) { tf = F_DISP; ttr = 0.02; TextAt(p + V2(12 * W, 12 * W), strcat("#", ftos(JF(n, "rank"))), 18 * W, C_WHITE); TierBadge(V2(p_x + (z_x - ih) / 2, cy - ih / 2), ih, t, 1); } else Pic(V2(p_x + (z_x - ih) / 2, cy - ih / 2), V2(ih, ih), "tier-unranked", 1);
		f = placed ? Thousands(JF(n, "elo")) : "-"; l = placed ? TierName(t) : JF(n, "played") ? "IN PLACEMENT" : "UNRANKED"; s = placed ? (JF(n, "peak_elo") ? strcat("Peak ", Thousands(JF(n, "peak_elo")), " points") : "") : JF(n, "played") ? Placement(g, JF(D(Get("/api/season", 300)), "placement_games")) : "";
	}
	else if (i == 1) { PicC(p_x + z_x / 2, cy, ih * 0.86, ih * 0.86, JF(n, "played") ? "icon-qwlr" : "icon-qwlr-mono", C_WHITE, q >= 0 ? 1 : 0.35); f = q >= 0 ? Fixed(q, 2) : "-"; l = "AVERAGE QWLR"; s = q >= 0 ? QwlrTier(q) : "No rated matches yet"; }
	else { Ring(p_x + z_x / 2, cy, ih * 1.1, wr * e, JF(n, "played"), 1); f = g ? strcat(ftos(wr), "%") : "-"; l = "WIN RATE"; s = g ? strcat(ftos(JF(n, "wins")), " wins  -  ", ftos(JF(n, "losses")), " losses") : ""; }
	fy = p_y + 106 * W; fy = fy + (p_y + z_y - fy - (CapH(38 * W) + 14 * W + CapH(10.5 * W) + 10 * W + CapH(12 * W))) / 2;
	THead(); TextIn(V2(p_x, fy), V2(z_x, CapH(38 * W)), f, 38 * W, CENTER, i == 1 ? (q >= 0 ? QwlrRGB(q) : C_FAINT) : C_WHITE);
	LabelC(p_x + z_x / 2, fy + CapH(38 * W) + 14 * W, l, 10.5 * W, 0.25, c); tf = F_BODY; ttr = 0.02; TextIn(V2(p_x, fy + CapH(38 * W) + 24 * W + CapH(10.5 * W)), V2(z_x, CapH(12 * W)), s, 12 * W, CENTER, C_DIM);
};
float maps_t0;      // the maps' metric picked last: they alone come in again
float(float x, float y, float w, float top, float season) OvMaps = {
	local float s, a, n, i, j, k, b, v, used, best, g, e, o, lead, th, bx, bw, r;
	local float ord[16];
	local string f;
	s = Get(UserPath(strcat("/career?mode=", ModeId(pf_mode), "&type=solo", season ? strcat("&season_id=", ftos(season)) : "")), 60);
	o = PushA(ViewIn(0, 0, 0.5)); SectionTitle(V2(x, y), V2(w - 210 * W, OVT), "MAP COMPARISON", ""); PopA(o); y = top;
	a = J(D(s), "maps"); n = min(16, JLen(a));
	if (!n) { Box(V2(x, y), V2(w, 90 * W), C_BOX); if (!D(s)) Fetching(V2(x, y), V2(w, 90 * W), s, "MAPS"); else LabelIn(V2(x, y), V2(w, 90 * W), season ? "NO MAPS PLAYED IN THIS MODE THAT SEASON" : "NO MAPS PLAYED IN THIS MODE YET", 10 * W, 0.25, CENTER, C_DIM); return y + 90 * W; }
	for (i = 0; i < n; i++) {
		v = Opt("pmetric") ? JF(JAt(a, i), "wins") + JF(JAt(a, i), "losses") : JF(JAt(a, i), "winrate");
		for (j = i; j > 0; j--) { b = JAt(a, ord[j - 1]); if ((Opt("pmetric") ? JF(b, "wins") + JF(b, "losses") : JF(b, "winrate")) >= v) break; ord[j] = ord[j - 1]; }
		ord[j] = i;
	}
	b = JAt(a, ord[0]); lead = Opt("pmetric") ? JF(b, "wins") + JF(b, "losses") : JF(b, "winrate"); best = Opt("pmetric") ? max(1, lead) : 100; th = 84 * W;
	for (k = 0; k < min(n, 10); k++) {
		r = JAt(a, ord[k]); g = JF(r, "wins") + JF(r, "losses"); v = Opt("pmetric") ? g : JF(r, "winrate"); e = Stagger(min(ui_t - max(max(view_t0, part_t0), maps_t0), PageT()), 1 + k, 0.05, 0.5); o = PushA(e); b = x + 16 * W * (1 - e); used = (v > 0 && v >= lead);
		Box(V2(b, y), V2(w, 60 * W), C_BOX); MapShot(V2(b + 8 * W, y + 7 * W), V2(th, 46 * W), JS(r, "map"), RAD); bx = b + 24 * W + th;
		THead(); TextAt(V2(bx, y + 13 * W), MapName(JS(r, "map")), 16 * W, C_FG); f = Opt("pmetric") ? ftos(g) : strcat(ftos(v), "%"); tf = F_DISP; ttr = 0.02; TextAt(V2(b + w - 14 * W - TextW(f, 13 * W), y + 14 * W), f, 13 * W, used ? C_ACCENT : C_FG2);
		bw = w - th - 38 * W; Nine(V2(bx, y + 43 * W), V2(bw, 6 * W), 3 * W, "rr-white", C_S3, 1); if (v > 0) Nine(V2(bx, y + 43 * W), V2(max(6 * W, bw * v / best), 6 * W), 3 * W, "rr-white", used ? C_ACCENT : C_DIM, 1);
		PopA(o); y += 66 * W;
	}
	return y;
};
float(float x, float y, float w) OverviewTab = {
	local float s, d, gap, lw, rw, mw, mx, rx, top, bot, i, tw, e, o, n, ms, season, ch;
	gap = 44 * W; lw = w * 0.27; rw = w * 0.33; mw = w - lw - rw - 2 * gap; mx = x + lw + gap; rx = mx + mw + gap; top = y + OVT + 18 * W; season = SeasonPicked("pseason", 0); s = PfStats(season); d = D(s);
	if (!d) { Fetching(V2(x, top), V2(w, FETCH), s, "THE SEASON"); Dropdown("pseason", V2(x, y), V2(200 * W, OVD), LadderSeasons(), Opt("pseason"), 0); return top + FETCH; }
	bot = OvModes(x, top, lw, d); n = J(J(d, "modes"), ModeId(pf_mode));
	o = PushA(ViewIn(0, 0, 0.5)); SectionTitle(V2(mx, y), V2(mw, OVT), "SEASON STATS", ""); PopA(o); tw = (mw - 20 * W) / 3;
	for (i = 0; i < 3; i++) { e = PartIn(1 + i, 0.06, 0.6); o = PushA(e); SeasonTile(i, V2(mx + i * (tw + 10 * W) + 16 * W * (1 - e), top), V2(tw, 232 * W), n); PopA(o); }
	ch = top + 260 * W; ms = PfSeason(season); PointsOf(J(D(ms), "items"), ModeId(pf_mode)); e = PartIn(4, 0.06, 0.5); o = PushA(e);
	tf = F_DISP; ttr = 0.02; TextAt(V2(mx, ch), "POINTS OVER THE SEASON", 17 * W, C_WHITE); PointsMoved(mx + mw, ch); ch += CapH(17 * W) + 14 * W;
	PointsChart(V2(mx + 16 * W * (1 - e), ch), V2(mw, max(120 * W, top + 456 * W - ch)), ms, ModeId(pf_mode), season ? "x" : "", OutCubic(PartIn(1, 0.55, 1.1))); PopA(o);
	bot = max(bot, OvMaps(rx, y, rw, top, season));
	o = PushA(ViewIn(0, 0, 0.5)); Dropdown("pmetric", V2(rx + rw - 200 * W, y), V2(200 * W, OVD), "WIN RATE|GAMES", Opt("pmetric"), 0);
	Dropdown("pseason", V2(x, y), V2(200 * W, OVD), LadderSeasons(), Opt("pseason"), 0); PopA(o);
	return bot;
};

// --- MATCHES

void(vector p, vector z, float m) HistoryRow = {
	local float id, won, l, d, k, n, i, th, sl, g, sw, x, x1, ty, j, mx, qx, w, q, pid, us, them, a, side;
	local string s, foe, t;
	won = JF(m, "won"); l = LineOf(m, pf_who); d = JF(l, "ranked") ? JF(l, "elo_after") - JF(l, "elo_before") : 0; id = Do(A_MATCH, "", JF(m, "id")); k = bound(1, z_y / (58 * W), 1.45);
	RowBox(id, p, z); a = J(J(m, "series"), "maps"); n = bound(1, JLen(a), 3); th = z_y * 2.1; sl = z_y * 0.32; g = 3 * W; sw = (th - (n - 1) * g - sl) / n; side = JF(l, "team");
	Card(p, V2(th, z_y), C_NIGHT, 1);
	for (i = 0; i < n; i++) {      // its maps' shots, cut apart on a slant: a strip for every two pixels down
		t = JLen(a) ? JS(JAt(a, i), "map") : JS(m, "map"); t = strcat("mapshot/", HasShot(t) ? t : "_none");
		for (j = 0; j < z_y; j += 3) {
			x = p_x + i * (sw + g) + (i ? sl * (1 - j / z_y) : 0); x1 = p_x + i * (sw + g) + sw + sl * (i < n - 1 ? 1 - j / z_y : 1); us = sw + sl * ((i && i == n - 1) ? 2 : 1); q = max(z_y * 16 / 9, us);
			if (!i) { w = max(2.5 - j, j + 1.5 - z_y + 4); if (w > 0) x += 4 - sqrt(16 - min(w, 4) * min(w, 4)); }      // (the row's own corners)
			mx = p_x + i * (sw + g) + (us - q) / 2; qx = q * 9 / 16; SubPic(V2(x, p_y + j), V2(x1 - x, min(3, z_y - j)), t, V2((x - mx) / q, ((qx - z_y) / 2 + j) / qx), V2((x1 - x) / q, min(3, z_y - j) / qx), C_WHITE, 1);
		}
	}
	x = p_x + th + 16 * W * k; qx = p_x + z_x - (16 + 76 + 118) * W * k; foe = ""; j = 0; g = J(m, "players");
	for (i = 0; i < JLen(g); i++) if (JF(JAt(g, i), "team") != side) { t = JS(JAt(g, i), "username"); if (t == "") t = JS(JAt(g, i), "name"); foe = strcat(foe, j ? ", " : "", t); j++; }
	ty = p_y + (z_y - CapH(15 * W * k) - (foe != "" ? 10 * W * k + CapH(12 * W * k) : 0)) / 2;
	s = won ? "VICTORY" : "DEFEAT"; THead(); TextAt(V2(x, ty), s, 15 * W * k, won ? C_WIN : C_LOSS); w = TextW(s, 15 * W * k) + 10 * W * k;
	g = J(J(m, "series"), "score"); if (JLen(g) > 1) { us = json_get_float(JAt(g, 0)); them = json_get_float(JAt(g, 1)); } else { us = won; them = !won; }
	if ((us > them) != (won != 0)) { mx = us; us = them; them = mx; } s = strcat(ftos(us), " - ", ftos(them)); TextAt(V2(x + w, ty), s, 15 * W * k, C_WHITE); mx = x + w + TextW(s, 15 * W * k) + 14 * W * k;
	g = ty + CapH(15 * W * k) - CapH(9 * W * k); t = JS(m, "plain_mode") == "" ? JS(m, "mode") : JS(m, "plain_mode"); Label(V2(mx, g), ModeUp(t), 9 * W * k, 0.25, ModeRGB(ModeOf(JS(m, "mode")))); mx += LabelW(ModeUp(t), 9 * W * k, 0.25) + 10 * W * k;
	t = JS(m, "type"); if (t != "" && t != "solo") { Label(V2(mx, g), TypeName(t), 9 * W * k, 0.25, TypeRGB(t)); mx += LabelW(TypeName(t), 9 * W * k, 0.25) + 10 * W * k; }
	s = ""; for (i = 0; i < min(3, JLen(a)); i++) s = strcat(s, i ? "  -  " : "", strtoupper(JS(JAt(a, i), "map"))); if (s == "") s = strtoupper(JS(m, "map")); LabelFit(V2(mx, g), s, 9 * W * k, 0.25, qx - 14 * W * k - mx, C_DIM);
	g = ty + CapH(15 * W * k) + 10 * W * k; tf = F_BODY; ttr = 0.02; if (foe != "") TextAt(V2(x, g), "vs ", 12 * W * k, C_FG); w = TextW("vs ", 12 * W * k);
	if (j == 1) { pid = Do(A_PLAYER, foe, 0); TextAt(V2(x + w, g), foe, 12 * W * k, Hot(pid) ? C_HOT : C_WHITE); }
	else if (foe != "") TextAt(V2(x + w, g), Fit(foe, 12 * W * k, qx - x - w - 14 * W * k), 12 * W * k, C_FG);
	q = Nil(J(m, "qwlr")) ? -1 : JF(m, "qwlr"); QwlrBadge(qx, p_y + z_y / 2, 30 * W * k, q);
	THead(); s = d ? strcat(d > 0 ? "+" : "", ftos(d)) : "-"; TextAt(V2(p_x + z_x - 16 * W * k - TextW(s, 15 * W * k), ty), s, 15 * W * k, d > 0 ? C_WIN : d < 0 ? C_LOSS : C_DIM);
	LabelR(p_x + z_x - 16 * W * k, ty + CapH(15 * W * k) + 10 * W * k, Ago(JF(m, "received_at_in"), On(m, "received_at")), 8.5 * W * k, 0.25, C_DIM);
	Hit(id, p, z); if (j == 1) { TBody(); Hit(pid, V2(x + w - 4 * W, g - 6 * W), V2(TextW(foe, 12 * W * k) + 8 * W, CapH(12 * W * k) + 12 * W)); }
	GrowEnd();
};
float(float m) HistShown = {
	local float t;
	if (Opt("hmode") && JS(m, "mode") != ModeId(Opt("hmode") - 1)) return 0;
	t = Opt("htype"); if (t && JS(m, "type") != (t == 1 ? "solo" : t == 2 ? "team" : t == 3 ? "qp" : t == 4 ? "tourney" : "custom")) return 0;
	return !Opt("hres") || (JF(m, "won") != 0) == (Opt("hres") == 1);
};
float(float x, float y, float w) MatchesTab = {
	local float s, a, n, i, j, k, e, o, wn, ls, t, y0;
	local string day, was, c;
	y0 = y; y += OVT + 18 * W; s = Opt("hseason") ? PfSeason(SeasonPicked("hseason", 1)) : Get(UserPath("/matches?limit=50"), 45); a = J(D(s), "items"); n = JLen(a); SectionTitle(V2(x, y0), V2(w, OVT), "MATCH HISTORY", ""); k = 0; was = "";
	for (i = 0; i < n; i++) {
		if (!HistShown(JAt(a, i))) continue;
		e = ViewIn(1 + min(k, 14), 0.025, 0.5); o = PushA(e); day = DKey(On(JAt(a, i), "received_at"));
		if (day != was) {
			wn = 0; ls = 0; for (j = i; j < n && DKey(On(JAt(a, j), "received_at")) == day; j++) if (HistShown(JAt(a, j))) { if (JF(JAt(a, j), "won")) wn++; else ls++; }
			if (k) y += 10 * W; t = y + (54 * W - CapH(20 * W)) / 2;
			if (y + 54 * W > BAR_H && y < CH) { tf = F_DISP; ttr = 0.08; TextAt(V2(x + 2 * W, t), DDay(On(JAt(a, i), "received_at")), 20 * W, C_WHITE); c = strcat(ftos(ls), "L"); LabelR(x + w, t, c, 20 * W, 0.04, ls ? C_LOSS : C_FAINT); LabelR(x + w - LabelW(c, 20 * W, 0.04) - 10 * W, t, strcat(ftos(wn), "W"), 20 * W, 0.04, wn ? C_WIN : C_FAINT); }
			y += 54 * W; was = day;
		}
		if (y + 92 * W > BAR_H && y < CH) HistoryRow(V2(x, y + 10 * W * (1 - e)), V2(w, 92 * W), JAt(a, i));
		PopA(o); y += 102 * W; k++;
	}
	if (!k) { Box(V2(x, y), V2(w, 100 * W), C_BOX); if (!D(s)) Fetching(V2(x, y), V2(w, 100 * W), s, "MATCHES"); else BodyIn(V2(x, y), V2(w, 100 * W), (n || Opt("hseason")) ? "No matches for these filters yet." : "No matches yet.", 12 * W, CENTER, C_DIM); y += 100 * W; }
	o = PushA(ViewIn(0, 0, 0.5)); Dropdown("hseason", V2(x + w - 890 * W, y0), V2(200 * W, OVD), strcat("ALL SEASONS|", LadderSeasons()), Opt("hseason"), 0);
	Dropdown("hres", V2(x + w - 680 * W, y0), V2(180 * W, OVD), "ALL RESULTS|WINS|LOSSES", Opt("hres"), 0);
	Dropdown("htype", V2(x + w - 490 * W, y0), V2(240 * W, OVD), "ALL GAME TYPES|RANKED|TEAM|QUICK PLAY|TOURNAMENTS|CUSTOM", Opt("htype"), 0);
	Dropdown("hmode", V2(x + w - 240 * W, y0), V2(240 * W, OVD), "ALL MODES|1ON1|AIM|2ON2|4ON4|4ON4 X", Opt("hmode"), 0); PopA(o);
	return y;
};
