// A match's report: the verdict and the score, then SUMMARY, MAP BY MAP, OVERALL. After qwl_page_match*.c.

const float MP_WATCH = 80;             // pressed: a map's replay (f: which)...
const float MP_MAP = 81;               // ...a map, for its place in MAP BY MAP
const float MC_COLS = 20;              // the table's columns
const float MC_QWLR = 0; const float MC_EFF = 1; const float MC_F = 2; const float MC_D = 3; const float MC_S = 4; const float MC_TK = 5;
const float MC_GVN = 6; const float MC_TKN = 7; const float MC_EW = 8; const float MC_YA = 9; const float MC_RA = 10; const float MC_MH = 11;
const float MC_SG = 12; const float MC_LG = 13; const float MC_RLT = 14; const float MC_RLK = 15; const float MC_RLD = 16; const float MC_Q = 17; const float MC_P = 18; const float MC_R = 19;
string mc_label = "QWLR|EFF|F|D|S|TK|GVN|TKN|EW|YA|RA|MH|SG|LG|RL-T|RL-K|RL-D|Q|P|R";
string mc_group = "RATING|COMBAT|DAMAGE|ARMOR & HEALTH|WEAPONS|POWERUPS";
string mc_star = " 1 2 6 8 9 10 11 12 13 14 15 17 18 19 ";
float(float c) McGroup = { return c < 1 ? 0 : c < 6 ? 1 : c < 9 ? 2 : c < 12 ? 3 : c < 17 ? 4 : 5; };
vector(float c) McRGB = {              // '0 0 0': none of its own
	if (c == MC_QWLR) return C_HOT; if (c == MC_YA) return '0.961 0.773 0.259'; if (c == MC_RA) return '1 0.302 0.302'; if (c == MC_MH) return '0.416 0.659 1';
	if (c == MC_RLT) return '0.216 0.843 0.902'; if (c == MC_RLK) return '0.910 0.475 0.976'; if (c == MC_RLD) return '0.655 0.545 0.980';
	if (c == MC_Q) return '0.290 0.639 1'; if (c == MC_P) return '1 0.180 0.263'; if (c == MC_R) return '0.902 0.706 0.302'; return '0 0 0';
};
const vector C_PLATE = '0.1255 0.1255 0.1529';
const vector C_SLOT = '0.0784 0.0824 0.0980';

// --- the report read: a line a player a map, then one a player for the whole of it, then the sides'
const float MR_P = 8;                  // a map's players, at most...
const float MR_PS = 16;                // ...and a series': subs swap in between its maps
const float MR_M = 10;                 // nine maps, and all of them together (MR_ALL)
const float MR_ALL = 9;
const float MR_SIDE = 88;              // the sides' lines: +1, +2 the series'; +3 one being drawn
const float MR_LINES = 92;
const float MV = 20;                   // figures a line, summed as they are: frags deaths suicides tk given taken ew ya ra mh sg_h sg_a lg_h lg_a rl_t rl_k rl_d q p r
float  mr_v[1840];
string ml_name[92], ml_user[92], ml_av[92], ml_cov[92], ml_fr[92]; float ml_team[92], ml_rat[92], ml_was[92], ml_now[92], ml_rk[92], ml_pl[92];
string mm_map[10], mm_mvp[10]; float mm_n[10], mm_demo[10], mm_id[10], mm_win[10], mm_t1[10], mm_t2[10], mm_dur[10];
float  mr_id, mr_got, mr_maps, mr_un_n, mr_team, mr_win, mr_s1, mr_s2, mr_bo, mr_fixed, mr_ff, mr_goto;
string mr_un[9], mr_tn[3], mr_tg[3]; string mr_mode;
float  mr_potm;                        // the players of the match (a list in the answer)

float(float n, string a, string b) Took = {
	local float v;
	v = J(n, a); if (!v && b != "") v = J(n, b);
	if (!v) return 0;
	return itof(json_get_value_type_raw(v)) == 1 ? json_get_float(v) : JF(v, "took");
};
float(float o, string k, float was) JOr = { return Nil(J(o, k)) ? was : JF(o, k); };
void(float l) MrZero = { local float i; for (i = 0; i < MV; i++) mr_v[l * MV + i] = 0; ml_rat[l] = -1; ml_team[l] = 0; ml_was[l] = 0; ml_now[l] = 0; ml_rk[l] = 0; ml_pl[l] = 0; ml_name[l] = ""; ml_user[l] = ""; };
void(float to, float l) MrAdd = { local float i; for (i = 0; i < MV; i++) mr_v[to * MV + i] = mr_v[to * MV + i] + mr_v[l * MV + i]; };
void(float l, float p, float raw) MrLine = {
	local float st, dg, it, w, a, o;
	MrZero(l); o = l * MV;
	ml_name[l] = JS(p, "name"); ml_user[l] = JS(p, "username"); ml_av[l] = JS(p, "avatar_id"); ml_cov[l] = JS(p, "cover_id"); ml_fr[l] = JS(p, "frame_id");
	a = JF(p, "team"); ml_team[l] = (a == 1 || a == 2) ? a : 0; ml_rat[l] = Nil(J(p, "rating")) ? -1 : JF(p, "rating");
	ml_was[l] = JF(p, "elo_before"); ml_now[l] = JF(p, "elo_after"); ml_rk[l] = JOr(p, "ranked", 1); ml_pl[l] = JF(p, "placement_complete");
	mr_v[o] = JF(p, "frags"); mr_v[o + 1] = JF(p, "deaths");
	if (!raw) raw = J(p, "raw");
	if (Nil(raw)) return;
	st = J(raw, "stats"); dg = J(raw, "dmg"); it = J(raw, "items"); w = J(raw, "weapons");
	mr_v[o] = JOr(st, "frags", mr_v[o]); mr_v[o + 1] = JOr(st, "deaths", mr_v[o + 1]); mr_v[o + 2] = JF(st, "suicides"); mr_v[o + 3] = JF(st, "tk");
	mr_v[o + 4] = JF(dg, "given"); mr_v[o + 5] = JF(dg, "taken"); mr_v[o + 6] = JF(dg, "enemy-weapons");
	mr_v[o + 7] = Took(it, "ya", ""); mr_v[o + 8] = Took(it, "ra", ""); mr_v[o + 9] = Took(it, "mh", "health_100");
	a = J(J(w, "sg"), "acc"); mr_v[o + 10] = JF(a, "hits"); mr_v[o + 11] = JF(a, "attacks"); a = J(J(w, "lg"), "acc"); mr_v[o + 12] = JF(a, "hits"); mr_v[o + 13] = JF(a, "attacks");
	w = J(w, "rl"); a = J(w, "kills"); mr_v[o + 14] = JF(J(w, "pickups"), "taken"); mr_v[o + 15] = !a ? 0 : itof(json_get_value_type_raw(a)) == 1 ? json_get_float(a) : JOr(a, "total", JF(a, "enemy")); mr_v[o + 16] = JF(w, "deaths");
	mr_v[o + 17] = Took(it, "q", "quad"); mr_v[o + 18] = Took(it, "p", "pent"); mr_v[o + 19] = Took(it, "r", "ring");
};
string(float l) MlWho = { return ml_user[l] != "" ? ml_user[l] : ml_name[l]; };
float(float l) MlMe = { return ml_user[l] != "" && strtolower(ml_user[l]) == strtolower(me_name); };
void(float d) MrRead = {
	local float s, a, i, j, k, m, n, r, l, q, t1, t2;
	local float rn[16];
	s = J(d, "series"); if (Nil(s)) s = 0;
	mr_mode = JS(d, "mode"); mr_tn[1] = ""; mr_tn[2] = ""; mr_tg[1] = ""; mr_tg[2] = ""; mr_un_n = 0; mr_potm = 0; mr_ff = 0; mr_fixed = 0; mr_bo = 1; t1 = 0; t2 = 0;
	a = J(d, "players"); r = J(J(d, "raw"), "players"); n = min(s ? MR_PS : MR_P, JLen(a)); mm_n[MR_ALL] = 0; mm_dur[MR_ALL] = 0;
	// the report's own list first, where the series' goes: whose points moved, the sides' names
	for (i = 0; i < n; i++) {
		MrLine(i, JAt(a, i), r ? JAt(r, i) : 0); k = ml_team[i]; t1 += k == 1; t2 += k == 2;
		if (k && mr_tn[k] == "" && r) { mr_tn[k] = JS(JAt(r, i), "team"); mr_tg[k] = JS(JAt(r, i), "team_gold"); }
	}
	mr_team = (t1 > 1 || t2 > 1); mm_n[0] = n;
	if (!s) {
		mr_maps = 1; mm_map[0] = JS(d, "map"); mm_demo[0] = JS(d, "hub_demo_download_url") != "" ? 1 : 0; mm_id[0] = JF(d, "id"); mm_dur[0] = JF(d, "duration"); mm_mvp[0] = ""; t1 = 0; t2 = 0;
		for (i = 0; i < n; i++) { if (ml_team[i] == 1) t1 += mr_v[i * MV]; if (ml_team[i] == 2) t2 += mr_v[i * MV]; }
		mm_t1[0] = t1; mm_t2[0] = t2; mr_win = t1 == t2 ? 0 : t1 > t2 ? 1 : 2; mm_win[0] = mr_win; mr_s1 = t1; mr_s2 = t2;
	}
	else {
		for (i = 0; i < n; i++) { ml_name[MR_ALL * MR_P + i] = MlWho(i); ml_was[MR_ALL * MR_P + i] = ml_was[i]; ml_now[MR_ALL * MR_P + i] = ml_now[i]; ml_rk[MR_ALL * MR_P + i] = ml_rk[i]; ml_pl[MR_ALL * MR_P + i] = ml_pl[i]; ml_av[MR_ALL * MR_P + i] = ml_av[i]; }
		mr_bo = JF(s, "bestof"); mr_fixed = JS(s, "series_format") == "fixed"; mr_s1 = json_get_float(JAt(J(s, "score"), 0)); mr_s2 = json_get_float(JAt(J(s, "score"), 1)); mr_win = JF(s, "winner_team"); mr_ff = JF(s, "forfeit");
		a = J(s, "maps"); mr_maps = min(9, JLen(a));
		for (m = 0; m < mr_maps; m++) {
			r = JAt(a, m); mm_map[m] = JS(r, "map"); mm_demo[m] = JS(r, "hub_demo_download_url") != "" ? 1 : 0; mm_id[m] = JF(r, "match_id"); mm_dur[m] = JF(r, "duration"); mm_win[m] = JF(r, "winner_team"); mm_t1[m] = JF(r, "result_t1_frags"); mm_t2[m] = JF(r, "result_t2_frags");
			q = JAt(J(r, "mvp"), 0); mm_mvp[m] = !q ? "" : JS(q, "username") != "" ? JS(q, "username") : JS(q, "name");
			q = J(r, "players"); mm_n[m] = min(MR_P, JLen(q)); for (i = 0; i < mm_n[m]; i++) MrLine(m * MR_P + i, JAt(q, i), 0);
		}
		a = J(s, "unplayed"); mr_un_n = min(9, JLen(a)); for (i = 0; i < mr_un_n; i++) mr_un[i] = json_get_string(JAt(a, i));
		mr_potm = J(s, "player_of_match"); if (!JLen(mr_potm)) mr_potm = 0;
	}
	// everyone over the maps: summed, their rating the mean
	local string nm[16]; local float w0[16], w1[16], rk[16], pl[16]; local string av[16];
	for (i = 0; i < n; i++) { l = s ? MR_ALL * MR_P + i : i; nm[i] = strtolower(s ? ml_name[l] : MlWho(l)); w0[i] = ml_was[l]; w1[i] = ml_now[l]; rk[i] = ml_rk[l]; pl[i] = ml_pl[l]; av[i] = ml_av[l]; }
	for (i = 1; i < 3; i++) { MrZero(MR_SIDE + i); ml_team[MR_SIDE + i] = i; }
	for (i = 0; i < MR_PS; i++) { MrZero(MR_ALL * MR_P + i); rn[i] = 0; }
	k = 0;
	for (m = 0; m < mr_maps; m++) {
		mm_dur[MR_ALL] = mm_dur[MR_ALL] + mm_dur[m];
		for (i = 0; i < mm_n[m]; i++) {
			l = m * MR_P + i; if (ml_team[l]) MrAdd(MR_SIDE + ml_team[l], l);
			for (j = 0; j < k && strtolower(MlWho(MR_ALL * MR_P + j)) != strtolower(MlWho(l)); j++) {}
			if (j >= MR_PS) continue;
			q = MR_ALL * MR_P + j;
			if (j == k) { k++; ml_name[q] = ml_name[l]; ml_user[q] = ml_user[l]; ml_av[q] = ml_av[l]; ml_cov[q] = ml_cov[l]; ml_fr[q] = ml_fr[l]; ml_team[q] = ml_team[l]; }
			MrAdd(q, l); if (ml_rat[l] >= 0) { ml_rat[q] = (max(0, ml_rat[q]) * rn[j] + ml_rat[l]) / (rn[j] + 1); rn[j] = rn[j] + 1; }
		}
	}
	mm_n[MR_ALL] = k;
	for (j = 0; j < k; j++) { q = MR_ALL * MR_P + j; for (i = 0; i < n; i++) if (nm[i] == strtolower(MlWho(q))) { ml_was[q] = w0[i]; ml_now[q] = w1[i]; ml_rk[q] = rk[i]; ml_pl[q] = pl[i]; if (ml_av[q] == "") ml_av[q] = av[i]; } }
};
float(float l, float c) MrStat = {
	local float o;
	o = l * MV;
	if (c == MC_QWLR) return ml_rat[l];
	if (c == MC_EFF) return mr_v[o] + mr_v[o + 1] > 0 ? 100 * mr_v[o] / (mr_v[o] + mr_v[o + 1]) : 0;
	if (c <= MC_MH) return mr_v[o + c - 2];
	if (c == MC_SG) return mr_v[o + 11] ? 100 * mr_v[o + 10] / mr_v[o + 11] : 0;
	if (c == MC_LG) return mr_v[o + 13] ? 100 * mr_v[o + 12] / mr_v[o + 13] : 0;
	return mr_v[o + c];
};
string(float l, float c) MrFmt = {
	local float v;
	v = MrStat(l, c);
	if (c == MC_QWLR) return v >= 0 ? Fixed(v, 2) : "-";
	if (c == MC_EFF) return strcat(Fixed(v, 1), "%");
	if (c >= MC_GVN && c <= MC_EW) return Kay(v);
	if (c == MC_SG) return mr_v[l * MV + 11] ? strcat(ftos(floor(v + 0.5)), "%") : "-";
	if (c == MC_LG) return mr_v[l * MV + 13] ? strcat(ftos(floor(v + 0.5)), "%") : "-";
	return ftos(v);
};
string(float t) MrTeamLabel = { return (sd_clans && sd_tag[t] != "") ? strtoupper(sd_tag[t]) : mr_tn[t] != "" ? strtoupper(mr_tn[t]) : strcat("TEAM ", ftos(t)); };
void(float t) MrTeamGold = { Gold((sd_clans && sd_tag[t] != "") ? sd_gold[t] : mr_tg[t]); };
void(float t) MrSideGold = { if (mr_team) MrTeamGold(t); };      // (a duel's are its players')
string(float t) MrSideLabel = {
	local float i;
	if (!mr_team) for (i = 0; i < mm_n[MR_ALL]; i++) if (ml_team[MR_ALL * MR_P + i] == t) return MlWho(MR_ALL * MR_P + i);
	return MrTeamLabel(t);
};
float(vector p, string s, string user, float px, float w, vector rgb) MrName = {      // opens their profile
	local float id;
	tf = F_DISP; ttr = 0.02; s = Fit(s, px, w); w = TextW(s, px); id = user != "" ? Do(A_PLAYER, user, 0) : 0;
	if (Hot(id)) { rgb = C_HOT; Fill(p + V2(0, CapH(px) + 3), V2(w, 1), C_HOT, 1); }
	TextAt(p, s, px, rgb); if (id) Hit(id, p - V2(4, 4), V2(w + 8, CapH(px) + 8));
	return w;
};
float(float x, float y, float w, string t, string hint) MrHeading = { SectionTitle(V2(x, y), V2(w, 30 * W), t, hint); return y + 40 * W; };

// --- the head: the verdict, the sides and the score

float(float x0, float w, float d, float y) MrHero = {
	local float my, i, o, mid, fw, w1, w2, wa, wb, wc, gap, x, room, px, vh, top, myy, sl, oo, m, bh;
	local string v, what, n1, n2;
	local vector c, c1, c2;
	my = 0; bh = 150 * W; for (i = 0; i < mm_n[MR_ALL]; i++) if (MlMe(MR_ALL * MR_P + i)) my = ml_team[MR_ALL * MR_P + i];
	o = PushA(HeadIn_(0, 0, 0.8)); mid = y + bh / 2; px = 60 * W; n1 = MrSideLabel(1); n2 = MrSideLabel(2);
	if (!mr_win) { v = "DRAW"; c = C_FG2; } else if (my) { v = mr_win == my ? "VICTORY" : "DEFEAT"; c = mr_win == my ? C_WIN : C_LOSS; } else { v = strcat(mr_win == 1 ? n1 : n2, " WINS"); c = SideRGB(mr_win); px = 46 * W; }
	what = strcat(JF(d, "quick_play") ? "QUICK PLAY " : "", strtoupper(mr_mode == "4on4x" ? "4ON4 X" : mr_mode), mr_bo > 1 ? strcat("   -   ", SeriesLen(mr_bo, mr_fixed ? "fixed" : "")) : "", strcat("   -   ", Clock(mm_dur[MR_ALL]), "   -   ", DDate(On(d, "received_at")), "  ", DTime(On(d, "received_at"))), JF(d, "test_match") ? "   -   TEST MATCH" : mr_ff ? "   -   FORFEIT" : "");
	Fill(V2(0, y), V2(CW, bh), C_NIGHT, 1); fw = CW * 0.45; FacetBand(V2(0, y), V2(fw, bh), C_FG2, 0.06, 1, 220 * W); FacetBand(V2(CW - fw, y), V2(fw, bh), C_FG2, 0.06, -1, 220 * W);
	Clip(V2(0, y), V2(CW, bh)); oo = PushA(0.35); m = ModeOf(mr_mode); ModeArt(m, V2(0, y), V2(CW, bh), V2(x0 + w * 0.5, y - bh * 0.55), V2(w * 0.5, bh * 2.6), 99, 1, 1); PopA(oo);
	PicT(V2(0, y + bh - 50 * W), V2(CW, 50 * W), "ramp", C_BG, 0.85); ClipEnd();
	tf = F_DISP; ttr = 0; wa = TextW(ftos(mr_s1), 54 * W); wb = TextW(ftos(mr_s2), 54 * W); ttr = 0.03; wc = TextW(":", 26 * W); gap = 20 * W; ttr = 0.15; w1 = min(TextW(n1, 18 * W), 220 * W); w2 = min(TextW(n2, 18 * W), 220 * W);
	x = x0 + w / 2 - (w1 + w2 + 44 * W + wa + wb + wc + 2 * gap) / 2; room = x - 40 * W - x0; ttr = 0.02; fw = TextW(v, px); if (fw > room) px = px * max(0.6, room / fw);
	vh = CapH(px); top = mid - (vh + 16 * W + CapH(10 * W)) / 2; myy = max(top + vh + 16 * W, mid + CapH(54 * W) / 2 + 6 * W); sl = 24 * W * (1 - OutQuint(HeadIn_(1, 0, 0.8)));
	if (mr_win && !my) MrSideGold(mr_win); TextAt(V2(x0 - sl, top), Fit(v, px, room), px, c); LabelFit(V2(x0 - sl, myy), what, 10 * W, 0.25, w, C_FG2);
	oo = PushA(OutQuint(HeadIn_(2, 0, 0.7))); c1 = SideRGB(1); c2 = SideRGB(2); tf = F_DISP; ttr = 0.15; MrSideGold(1); TextAt(V2(x, mid - CapH(18 * W) / 2), Fit(n1, 18 * W, 220 * W), 18 * W, c1); x += w1 + 22 * W + wa + gap;
	n1 = ""; sc_tr = 0; sc_mtr = 0.03; Score(x + wc / 2, mid, ftos(mr_s1), ftos(mr_s2), ":", 54 * W, 26 * W, gap + wc / 2, sd_top[1] < 0 ? (mr_win == 2 ? C_T1D : C_T1) : mr_win == 2 ? Mix(c1, C_BG, 0.45) : c1, sd_top[2] < 0 ? (mr_win == 1 ? C_T2D : C_T2) : mr_win == 1 ? Mix(c2, C_BG, 0.45) : c2);
	x += wc + gap + wb + 22 * W; tf = F_DISP; ttr = 0.15; MrSideGold(2); TextAt(V2(x, mid - CapH(18 * W) / 2), Fit(n2, 18 * W, 220 * W), 18 * W, c2); PopA(oo); PopA(o);
	return y + bh;
};

// --- a map's shot, its board on it

float(float m) MrMapKey = { local float i, l; BoardNew(); for (i = 0; i < mm_n[m]; i++) { l = m * MR_P + i; BoardLine(MlWho(l), ml_user[l], mr_v[l * MV], ml_team[l]); } return 0; };
float(float m, float w) MrShotH = { return max(w * 9 / 16, 60 * W + BoardH(mm_n[m], mr_team)); };
void(vector p, vector z, float m, float named) MrShot = { local float m_; MapTile(p, z, mm_map[m], named ? strtoupper(mm_map[m]) : ""); MrMapKey(m); bd_on = 1; for (m_ = 1; m_ < 3; m_++) { bd_nm[m_] = MrTeamLabel(m_); bd_gold[m_] = (sd_clans && sd_tag[m_] != "") ? sd_gold[m_] : mr_tg[m_]; } Board(p, z, mm_t1[m], mm_t2[m], mm_win[m], mr_team, 1); bd_on = 0; };

// --- SUMMARY

void(float x, float cy, float w, float l) MsRank = {      // their rank as the game left it
	local float was, ti, d, lo, hi, f0, f1, tx, top, r, dw;
	local vector tc, bp, bz;
	local string s;
	was = TierOf(ml_was[l]); ti = TierOf(ml_now[l]); d = ml_now[l] - ml_was[l]; lo = TierMin(ti); hi = ti < 6 ? TierMin(ti + 1) : lo + 200; tc = TierRGB(ti);
	tx = x + 72 * W; top = cy - 14 * W; r = x + w; bp = V2(tx, cy + 12 * W); bz = V2(r - tx, 6 * W); f0 = Clamp01((min(ml_was[l], ml_now[l]) - lo) / (hi - lo)); f1 = Clamp01((max(ml_was[l], ml_now[l]) - lo) / (hi - lo));
	TierBadge(V2(x, cy - 29 * W), 58 * W, ti, 0); s = ftos(ml_now[l]); tf = F_DISP; ttr = 0.02; TextAt(V2(tx, top - CapH(22 * W) / 2), s, 22 * W, C_WHITE); dw = TextW(s, 22 * W); Label(V2(tx + dw + 10 * W, top - CapH(9.5 * W) / 2), TierName(ti), 9.5 * W, 0.25, tc);
	s = d > 0 ? strcat("+", ftos(d)) : ftos(d); tf = F_DISP; ttr = 0.02; dw = TextW(s, 22 * W); TextAt(V2(r - dw, top - CapH(22 * W) / 2), s, 22 * W, d > 0 ? C_WIN : d < 0 ? C_LOSS : C_DIM);
	if (was != ti) { LabelR(r - dw - 12 * W, top - CapH(8 * W) / 2, ti > was ? "PROMOTED" : "DEMOTED", 8 * W, 0.25, ti > was ? C_WIN : C_LOSS); if (d > 0) f0 = 0; else f1 = 1; }
	Nine(bp, bz, 3 * W, "rr-white", C_GROOVE, 1); BarPart(bp, bz, 3 * W, 0, f0, tc, 1); BarPart(bp, bz, 3 * W, f0, f1, d >= 0 ? C_WIN : C_LOSS, d >= 0 ? 1 : 0.45);
};
string(float l, float qp) MsUnrated = { return qp ? "QUICK PLAY" : (!ml_was[l] || !ml_now[l]) ? "UNRANKED GAME" : ml_pl[l] ? "PLACEMENTS COMPLETE" : "PLACEMENT GAME"; };
float mr_by[16];
float(float t) MrSort = {      // a side's by rating, the best first
	local float i, j, n, l;
	n = 0;
	for (i = 0; i < mm_n[MR_ALL]; i++) { l = MR_ALL * MR_P + i; if (ml_team[l] != t) continue; for (j = n; j > 0 && ml_rat[mr_by[j - 1]] < ml_rat[l]; j--) mr_by[j] = mr_by[j - 1]; mr_by[j] = l; n++; }
	return n;
};
float(float x0, float y, float w, float qp) MsPlayers = {
	local float e, o, cw, t, n, i, l, bot, sy, bx, px, mvp, id, hot, av, nx, cy, ny, nw, rx, oo, lw;
	local vector p, z, s, sz, c;
	local string side;
	e = ViewIn(0, 0, 0.6); o = PushA(e); y += 12 * W * (1 - e); cw = (w - 16 * W) / 2; bot = y; px = 18 * W;
	for (t = 1; t < 3; t++) {
		n = MrSort(t); side = MrSideLabel(t); p = V2(x0 + (t - 1) * (cw + 16 * W), y); z = V2(cw, 66 * W + n * 88 * W); Box(p, z, C_BOX);
		tf = F_DISP; ttr = 0.12; side = Fit(side, px, cw - 48 * W); nw = TextW(side, px);
		if (mr_win == t) { WashLeft(p, z, SideRGB(t), 0.10, cw * 0.6); Badge(V2(p_x + 36 * W + nw, p_y + 22 * W + CapH(px) / 2 - 10 * W), 20 * W, "WINNER", C_WIN, "rim-win-soft"); }
		tf = F_DISP; ttr = 0.12; MrSideGold(t); TextAt(p + V2(24 * W, 22 * W), side, px, SideRGB(t)); sy = p_y + 58 * W;
		for (i = 0; i < n; i++) {
			l = mr_by[i]; mvp = (mr_team && mr_potm && ml_user[l] != "" && strtolower(ml_user[l]) == strtolower(JS(JAt(mr_potm, 0), "username"))); id = ml_user[l] != "" ? Do(A_PLAYER, ml_user[l], 0) : 0; hot = Hot(id);
			s = V2(p_x + 8 * W, sy); sz = V2(cw - 16 * W, 80 * W); av = 64 * W; nx = s_x + 24 * W + av; cy = s_y + 40 * W; ny = cy - 10 * W; rx = s_x + sz_x - 350 * W; oo = PushA(ViewIn(1 + i + (t - 1) * 4, 0.04, 0.5));
			Slip(s, sz, mvp); Face(V2(s_x + 8 * W, cy - av / 2), av, ml_av[l], 0); c = hot ? C_HOT : mvp ? C_GOLD : MlMe(l) ? C_ACCENT : C_WHITE;
			nw = NameFit(V2(nx, ny - CapH(19 * W) / 2), MlWho(l), 19 * W, rx - 24 * W - nx - (mvp ? MvpW(20 * W) + 12 * W : 0), c); if (mvp) MvpBadge(nx + nw + 12 * W, ny, 20 * W);
			Label(V2(nx, cy + 14 * W - CapH(8.5 * W) / 2), "QWL RATING", 8.5 * W, 0.25, C_DIM); lw = nx + LabelW("QWL RATING", 8.5 * W, 0.25) + 10 * W; QwlrIcon(lw, cy + 14 * W, 15 * W, ml_rat[l]);
			tf = F_DISP; ttr = 0.02; TextAt(V2(lw + QwlrIconW(15 * W), cy + 14 * W - CapH(15 * W) / 2), MrFmt(l, MC_QWLR), 15 * W, ml_rat[l] >= 0 ? QwlrRGB(ml_rat[l]) : C_FAINT);
			Fill(V2(rx - 20 * W, s_y + 14 * W), V2(1, 52 * W), C_WHITE, 0.031);
			if (ml_was[l] && ml_now[l] && ml_rk[l]) MsRank(rx, cy, 330 * W, l); else LabelIn(V2(rx, s_y), V2(330 * W, 80 * W), MsUnrated(l, qp), 10 * W, 0.3, CENTER, C_FAINT);
			if (id) Hit(id, V2(nx - 4 * W, s_y), V2(nw + 8 * W, 40 * W)); PopA(oo); sy += 88 * W;
		}
		bot = max(bot, p_y + z_y);
	}
	PopA(o); return bot;
};
void(vector c, vector z, float k) MsPlayed = {
	local float id;
	local vector b, bz;
	b = c + V2(0, z_y + 10 * W); bz = V2(z_x, 36 * W); id = mr_maps > 1 ? Do(MP_MAP, "", k) : 0;
	if (id) Hit(id, c, z); MrShot(c, z, k, 1); if (Hot(id)) Nine(c, z, 8 * W, "rim-white", C_WHITE, 0.5);
	if (mm_demo[k]) Button(Do(MP_WATCH, "", k), b, bz, BTN_PRIMARY, "WATCH REPLAY"); else { Box(b, bz, C_BOX); LabelIn(b, bz, "NO DEMO KEPT", 10 * W, 0.3, CENTER, C_FAINT); }
};
float(float x0, float y, float w, float d) MrSummary = {
	local float i, k, n, tw, h, e, o;
	local vector c;
	y = MrHeading(x0, y, w, "THE PLAYERS", "RANKS AS THE GAME LEFT THEM"); y = MsPlayers(x0, y, w, JF(d, "quick_play")) + 36 * W;
	y = MrHeading(x0, y, w, mr_maps == 1 ? "THE MAP" : "THE MAPS", strcat(Clock(mm_dur[MR_ALL]), " PLAYED")); tw = (w - 24 * W) / 3; n = mr_maps + mr_un_n;
	for (i = 0; i < n; i += 3) {
		h = tw * 9 / 16; for (k = i; k < i + 3 && k < mr_maps; k++) h = max(h, MrShotH(k, tw));
		for (k = i; k < i + 3 && k < n; k++) {
			e = ViewIn(9 + k, 0.06, 0.5); o = PushA(e); c = V2(x0 + (k - i) * (tw + 12 * W), y + 10 * W * (1 - e));
			if (k < mr_maps) MsPlayed(c, V2(tw, h), k); else { MapTile(c, V2(tw, h), mr_un[k - mr_maps], strtoupper(mr_un[k - mr_maps])); Nine(c, V2(tw, h), 8 * W, "rr-white", C_BLACK, 0.5); LabelIn(c, V2(tw, h), "NOT PLAYED", 12 * W, 0.3, CENTER, C_FG2); }
			PopA(o);
		}
		y += h + (i < mr_maps ? 46 * W : 0) + 12 * W;
	}
	return y - 12 * W + 40 * W;
};

// --- the table

float mt_at[21], mt_best[20], mt_tie[20];
void(float x, float cy) MrStar = { PicT(V2(x, cy - 5 * W), V2(10 * W, 10 * W), "icon-star-fill", C_GOLD, 1); };
float(float m) MrTableH = { return 58 * W + (mm_n[m] + (mr_team ? 2 : 0)) * 36 * W; };
void(vector p, float l, float rule, float n) MrRow = {      // a player's; the width in mt_at
	local float id, c, v, cx, cy, lead, tw, w;
	local vector rgb, own;
	local string s;
	w = mt_at[20]; id = Do(A_NONE, "", 0); cy = p_y + 18 * W;
	if (ml_team[l]) Fill(p, V2(w, 36 * W), SideRGB(ml_team[l]), 0.055); if (Hot(id)) Fill(p, V2(w, 36 * W), C_WHITE, 0.031); Hit(id, p, V2(w, 36 * W)); if (rule) Fill(p, V2(w, 1), C_WHITE, 0.031);
	if (MlMe(l)) Fill(p, V2(3 * W, 36 * W), C_ACCENT, 1); MrName(V2(p_x + (mr_team ? 35 : 17) * W, cy - CapH(13 * W) / 2), MlWho(l), ml_user[l], 13 * W, 156 * W, MlMe(l) ? C_ACCENT : C_WHITE);
	for (c = 0; c < MC_COLS; c++) {
		v = MrStat(l, c); cx = p_x + (mt_at[c] + mt_at[c + 1]) / 2; s = MrFmt(l, c); own = McRGB(c); lead = (strstrofs(mc_star, strcat(" ", ftos(c), " ")) >= 0 && !mt_tie[c] && v == mt_best[c] && n > 1);
		if (c == MC_QWLR) { if (ml_rat[l] < 0) { BodyIn(V2(cx - 24 * W, p_y), V2(48 * W, 36 * W), "-", 12 * W, CENTER, C_FAINT); continue; } QwlrChip(V2(cx - 24 * W, cy - 11 * W), V2(48 * W, 22 * W), v, 11.5 * W); if (v == mt_best[c] && n > 1) MrStar(cx + 27 * W, cy); continue; }
		if (c == MC_F) { FragBox(V2(cx - 15 * W, cy - 11 * W), V2(30 * W, 22 * W), v, ml_team[l]); if (lead) MrStar(cx + 18 * W, cy); continue; }
		rgb = lead ? (own_x ? own : C_HOT) : v <= 0 ? C_FAINT : own_x ? own * 0.8 : C_FG2;
		TBody(); tw = TextW(s, 12 * W); TextAt(V2(cx - tw / 2, cy - CapH(12 * W) / 2), s, 12 * W, rgb); if (lead) MrStar(cx + tw / 2 + 3 * W, cy);
	}
};
float(float x, float y, float w, float m) MrTable = {      // over what it stands on
	local float c, g0, i, j, k, n, t, l, v, lo, any, row, o, sm, cx, gx;
	local float ord[16];
	local vector p;
	n = mm_n[m]; sm = 0; for (c = 0; c < MC_COLS; c++) sm += c == MC_QWLR ? 1.7 : c == MC_F ? 1.15 : 1; mt_at[0] = 200 * W; for (c = 0; c < MC_COLS; c++) mt_at[c + 1] = mt_at[c] + (w - 200 * W) * (c == MC_QWLR ? 1.7 : c == MC_F ? 1.15 : 1) / sm;
	any = 0; for (i = 0; i < n; i++) { l = m * MR_P + i; if (ml_rat[l] >= 0) any = 1; for (j = i; j > 0; j--) { k = ord[j - 1]; if (mr_v[k * MV] > mr_v[l * MV] || (mr_v[k * MV] == mr_v[l * MV] && mr_v[k * MV + 1] <= mr_v[l * MV + 1])) break; ord[j] = k; } ord[j] = l; }
	for (c = 0; c < MC_COLS; c++) { lo = 999999; mt_best[c] = -999999; for (i = 0; i < n; i++) { v = MrStat(ord[i], c); mt_best[c] = max(mt_best[c], v); lo = min(lo, v); } mt_tie[c] = (lo == mt_best[c] || mt_best[c] <= 0); }
	Label(V2(x + 18 * W, y + 30 * W), mr_team ? "TEAM / PLAYER" : "PLAYER", 8 * W, 0.12, C_DIM); g0 = 0;
	for (c = 0; c <= MC_COLS; c++) if (c == MC_COLS || McGroup(c) != McGroup(g0)) { gx = x + mt_at[g0]; LabelC(x + (mt_at[g0] + mt_at[c]) / 2, y + 10 * W, Part(mc_group, McGroup(g0)), 7.5 * W, 0.3, C_DIM); Fill(V2(gx, y), V2(1, MrTableH(m)), C_WHITE, 0.031); g0 = c; }
	for (c = 0; c < MC_COLS; c++) {
		p = McRGB(c); if (!p_x) p = C_DIM; cx = x + (mt_at[c] + mt_at[c + 1]) / 2;
		if (c == MC_QWLR) { v = QwlrIconW(8 * W); cx = cx - (v + LabelW("QWLR", 8 * W, 0.12)) / 2; QwlrIcon(cx, y + 30 * W + CapH(8 * W) / 2, 8 * W, any ? 1 : -1); Label(V2(cx + v, y + 30 * W), "QWLR", 8 * W, 0.12, any ? p : C_FAINT); continue; }
		LabelC(cx, y + 30 * W, Part(mc_label, c), 8 * W, 0.12, p);
	}
	Fill(V2(x, y + 52 * W - 1), V2(w, 1), C_WHITE, 0.055); y += 52 * W; row = 0; mt_at[20] = mt_at[20] - 2;
	for (t = 1; t < (mr_team ? 3 : 2); t++) {
		if (mr_team) {
			l = MR_SIDE + 3; MrZero(l); k = 0; v = 0; for (i = 0; i < n; i++) if (ml_team[ord[i]] == t) { MrAdd(l, ord[i]); if (ml_rat[ord[i]] >= 0) { v += ml_rat[ord[i]]; k++; } } ml_rat[l] = k ? v / k : -1;
			o = PushA(ViewIn(8 + row, 0.03, 0.5)); row++; p = V2(x + 1, y); Fill(p, V2(w - 2, 36 * W), SideBox(t), 0.275); Fill(p, V2(3 * W, 36 * W), SideRGB(t), 1); Fill(p + V2(17 * W, 13 * W), V2(10 * W, 10 * W), SideRGB(t), 1); THead(); MrTeamGold(t); TextAt(p + V2(35 * W, 18 * W - CapH(13 * W) / 2), Fit(MrTeamLabel(t), 13 * W, 158 * W), 13 * W, C_WHITE);
			for (c = 0; c < MC_COLS; c++) if (c || ml_rat[l] >= 0) { tf = F_DISP; ttr = 0.02; TextIn(V2(p_x + mt_at[c], y), V2(mt_at[c + 1] - mt_at[c], 36 * W), MrFmt(l, c), 12 * W, CENTER, c ? C_FG : QwlrRGB(ml_rat[l])); }
			PopA(o); y += 36 * W;
		}
		k = 0; for (i = 0; i < n; i++) { if (mr_team && ml_team[ord[i]] != t) continue; o = PushA(ViewIn(8 + row, 0.03, 0.5)); row++; MrRow(V2(x + 1, y), ord[i], k > 0, n); PopA(o); k++; y += 36 * W; }
	}
	return y + 6 * W;
};

// --- MAP BY MAP

float mt_top[3];
float(float m) MrTop3 = {      // its best by rating, the rated only
	local float i, j, n, l;
	n = 0;
	for (i = 0; i < mm_n[m]; i++) { l = m * MR_P + i; if (ml_rat[l] < 0) continue; if (n < 3) { j = n; n++; } else if (ml_rat[l] > ml_rat[mt_top[2]]) j = 2; else continue; for (; j > 0 && ml_rat[mt_top[j - 1]] < ml_rat[l]; j--) mt_top[j] = mt_top[j - 1]; mt_top[j] = l; }
	return n;
};
void(vector p, vector z, float l, float place, float mvp) MrTopRow = {
	local float id, hot, x, cy, av, rx, k, iw, o;
	local string s;
	id = ml_user[l] != "" ? Do(A_PLAYER, ml_user[l], 0) : 0; hot = Hot(id); cy = p_y + z_y / 2; av = z_y - 20 * W; o = l * MV; rx = p_x + z_x - 16 * W - 560 * W;
	Nine(p, z, 10 * W, "rr-surface-2", C_WHITE, 1); Nine(p, z, 10 * W, hot ? "rim-accent" : "rim-border", C_WHITE, hot ? 0.7 : 0.9); Face(V2(p_x + 16 * W, cy - av / 2), av, ml_av[l], 0); x = p_x + 30 * W + av;
	Label(V2(x, cy - 15 * W), mvp ? "MAP MVP" : place == 1 ? "1ST" : place == 2 ? "2ND" : "3RD", 8 * W, 0.3, PlaceRGB(place, C_FG2)); NameFit(V2(x, cy - 1 * W), MlWho(l), 19 * W, min(220 * W, rx - 20 * W - x), hot ? C_HOT : C_WHITE);
	for (k = 0; k < 7; k++) {
		s = k == 0 ? MrFmt(l, MC_QWLR) : k == 1 ? MrFmt(l, MC_F) : k == 2 ? Fixed(mr_v[o] / max(1, mr_v[o + 1]), 2) : k == 3 ? MrFmt(l, MC_EFF) : k == 4 ? MrFmt(l, MC_GVN) : k == 5 ? MrFmt(l, MC_LG) : MrFmt(l, MC_RLK);
		if (k) Fill(V2(rx, cy - 14 * W), V2(1, 28 * W), C_WHITE, 0.031); tf = F_DISP; ttr = 0.02;
		if (!k) { iw = QwlrIconW(17 * W); x = rx + (80 * W - iw - TextW(s, 17 * W)) / 2; QwlrIcon(x, cy - 16 * W + CapH(17 * W) / 2, 17 * W, ml_rat[l]); tf = F_DISP; ttr = 0.02; TextAt(V2(x + iw, cy - 16 * W), s, 17 * W, QwlrRGB(ml_rat[l])); }
		else TextAt(V2(rx + (80 * W - TextW(s, 17 * W)) / 2, cy - 16 * W), s, 17 * W, C_WHITE);
		LabelC(rx + 40 * W, cy + 6 * W, Part("QWLR|FRAGS|K/D|EFF|DMG|LG|RL KILLS", k), 7 * W, 0.2, C_FAINT); rx += 80 * W;
	}
	if (id) Hit(id, p, z);
};
float(float m) MrCardH = { return max(86 * W + MrTop3(m) * 76 * W, MrShotH(m, 340 * W) + 16 * W); };
float(float m) MrMapH = { return 40 * W + MrCardH(m) + MrTableH(m); };
void(vector p, vector z, string map, vector tone) MrCardGround = {
	Nine(p, z, 12 * W, "rr-surface-grad", C_WHITE, 1); Clip(p + '1 1 0', z - '2 2 0'); if (tone_x) PicT(p + V2(z_x * 0.55, -z_y * 0.6), V2(z_x * 0.6, z_y * 2.2), "glow-white", tone, 0.1);
	THead(); TextAt(V2(p_x + z_x - 10 * W - TextW(strtoupper(map), 110 * W), p_y + z_y - 96 * W), strtoupper(map), 110 * W, Mix(C_BOX, C_WHITE, 0.03)); ClipEnd();
};
void(float rx, float cy, float m) MrMapScore = {
	local float n1, n2, a, b, bw, bx;
	local string s1, s2;
	s1 = MrSideLabel(1); s2 = MrSideLabel(2); TBody(); n1 = TextW(s1, 12.5 * W); n2 = TextW(s2, 12.5 * W); tf = F_DISP; ttr = 0.02; a = TextW(ftos(mm_t1[m]), 24 * W); b = TextW(ftos(mm_t2[m]), 24 * W); bw = a + b + 46 * W; bx = rx - n2 - 14 * W - bw;
	TBody(); MrSideGold(2); TextAt(V2(rx - n2, cy - CapH(12.5 * W) / 2), s2, 12.5 * W, C_FG2); MrSideGold(1); TextAt(V2(bx - 14 * W - n1, cy - CapH(12.5 * W) / 2), s1, 12.5 * W, C_FG2); Nine(V2(bx, cy - 20 * W), V2(bw, 40 * W), 8 * W, "rr-ink", C_WHITE, 0.8); Nine(V2(bx, cy - 20 * W), V2(bw, 40 * W), 8 * W, "rim-strong", C_WHITE, 1);
	Score(bx + 23 * W + a, cy, ftos(mm_t1[m]), ftos(mm_t2[m]), ":", 24 * W, 16 * W, 9 * W, mm_win[m] == 1 ? C_WIN : C_FG2, mm_win[m] == 2 ? C_WIN : C_FG2);
};
float(float x0, float y, float w, float m, float e) MrMap = {
	local float o, n, k, x, rx, ch;
	local vector r, a;
	o = PushA(e); MrHeading(x0, y, w, strcat("GAME ", ftos(m + 1), " OF ", ftos(mr_maps + mr_un_n)), ""); if (mm_demo[m]) Button(Do(MP_WATCH, "", m), V2(x0 + w - 150 * W, y), V2(150 * W, 30 * W), BTN_PRIMARY, "WATCH REPLAY");
	ch = MrCardH(m); r = V2(x0, y + 40 * W + 14 * W * (1 - e)); a = r + V2(8 * W, 8 * W); x = a_x + 370 * W; rx = r_x + w - 24 * W; Nine(r, V2(w, ch + MrTableH(m)), 12 * W, "rr-surface-2", C_WHITE, 1);
	Clip(r, V2(w, ch)); MrCardGround(r, V2(w, ch + 20), mm_map[m], SideRGB(mm_win[m])); ClipEnd(); Nine(r, V2(w, ch + MrTableH(m)), 12 * W, "rim-border", C_WHITE, 0.8); Fill(r + V2(1, ch - 1), V2(w - 2, 1), C_WHITE, 0.055);
	MrShot(a, V2(340 * W, ch - 16 * W), m, 0); Head(V2(x, r_y + 28 * W), mm_map[m], 34 * W, C_WHITE); MrMapScore(rx, r_y + 46 * W, m); n = MrTop3(m);
	for (k = 0; k < n; k++) MrTopRow(V2(x, r_y + 74 * W + k * 76 * W), V2(rx - x, 68 * W), mt_top[k], k + 1, !k && mr_team && (mm_mvp[m] == "" || strtolower(MlWho(mt_top[k])) == strtolower(mm_mvp[m])));
	y = MrTable(r_x, r_y + ch, w, m); PopA(o); return y;
};
float(float x0, float y, float w, float k, float e) MrUnplayed = {
	local float o, h;
	local vector r;
	o = PushA(e); MrHeading(x0, y, w, strcat("GAME ", ftos(mr_maps + k + 1), " OF ", ftos(mr_maps + mr_un_n)), "NOT PLAYED"); h = 340 * W * 9 / 16 + 16 * W; r = V2(x0, y + 40 * W + 14 * W * (1 - e)); MrCardGround(r, V2(w, h), mr_un[k], '0 0 0'); Nine(r, V2(w, h), 12 * W, "rim-border", C_WHITE, 0.8);
	MapTile(r + V2(8 * W, 8 * W), V2(340 * W, h - 16 * W), mr_un[k], ""); Head(r + V2(378 * W, 28 * W), mr_un[k], 34 * W, C_FG2); Label(r + V2(378 * W, 76 * W), strcat("THE SERIES WAS DECIDED ", ftos(max(mr_s1, mr_s2)), "-", ftos(min(mr_s1, mr_s2)), " BEFORE IT"), 11 * W, 0.3, C_DIM); PopA(o); return r_y + h;
};

// --- OVERALL

void(float x, float y, float w, float a, string leads) MtFigures = {
	local float i, e, o, lead, tw;
	local string s;
	local vector t, z;
	tw = (w - 24 * W) / 4; z = V2(tw, 56 * W);
	for (i = 0; i < 8; i++) {
		s = i == 0 ? ftos(JF(a, "frags")) : i == 1 ? ftos(JF(a, "deaths")) : i == 2 ? Fixed(JF(a, "frags") / max(1, JF(a, "deaths")), 2) : i == 3 ? strcat(ftos(floor(JF(a, "efficiency") * 100 + 0.5)), "%") : i == 4 ? Kay(JF(a, "damage_given")) : i == 5 ? strcat(ftos(floor(JF(a, "lg_accuracy") * 100 + 0.5)), "%") : i == 6 ? ftos(JF(a, "rl_kills")) : ftos(JF(a, "ra"));
		lead = strstrofs(leads, strcat(" ", Part("frags|deaths|kd|efficiency|damage_given|lg_accuracy|rl_kills|ra", i), " ")) >= 0; e = ViewIn(1 + i, 0.04, 0.5); o = PushA(e); t = V2(x + Mod(i, 4) * (tw + 8 * W), y + floor(i / 4) * 64 * W + 6 * W * (1 - e));
		Nine(t, z, 6 * W, "rr-surface-2", C_WHITE, 0.95); Nine(t, z, 6 * W, lead ? "rim-white" : "rim-border", lead ? C_GOLD : C_WHITE, lead ? 0.55 : 0.7); Label(t + V2(10 * W, 11 * W), Part("FRAGS|DEATHS|K/D|EFFICIENCY|DAMAGE|LG ACCURACY|ROCKET KILLS|RED ARMORS", i), 7 * W, 0.2, lead ? C_GOLD : C_FAINT);
		if (lead) PicT(t + V2(tw - 19 * W, 8 * W), V2(10 * W, 10 * W), "icon-star-fill", C_GOLD, 1); THead(); TextAt(t + V2(10 * W, 27 * W), s, 21 * W, C_WHITE); PopA(o);
	}
	if (leads != " ") { PicT(V2(x, y + 124 * W), V2(9 * W, 9 * W), "icon-star-fill", C_GOLD, 1); Label(V2(x + 13 * W, y + 126 * W), "BEST IN THE LOBBY", 6.5 * W, 0.22, C_FAINT); }
};
string(float a) AwWho = { return JS(a, "username") != "" ? JS(a, "username") : JS(a, "name"); };
float(float x0, float y, float w) MtAward = {
	local float n, mw, e, o, x, rx, a, id, i, ch, my, cy, nx, rt, oo, iw, q;
	local vector r, z, c, cz;
	local string l, s;
	n = min(4, JLen(mr_potm)); mw = n > 1 ? 288 * W : 0; a = JAt(mr_potm, 0); e = ViewIn(0, 0, 0.7); o = PushA(e); r = V2(x0, y + 12 * W * (1 - e)); z = V2(w - mw - (mw ? 14 * W : 0), 296 * W);
	Nine(r, z, 14 * W, "rr-surface-grad", C_WHITE, 1); Clip(r + '1 1 0', z - '2 2 0'); PicT(r + V2(-z_x * 0.15, -z_y * 0.9), V2(z_x * 0.7, z_y * 2.6), "glow-white", C_GOLD, 0.1); PicT(r + V2(z_x * 0.5, z_y * 0.2), V2(z_x * 0.7, z_y * 1.4), "glow-white", C_GOLD, 0.07);
	THead(); oo = PushA(0.063); TextAt(V2(r_x + z_x - 6 * W - TextW("MVP", 150 * W), r_y + z_y - 118 * W), "MVP", 150 * W, C_GOLDWEB); PopA(oo); ClipEnd(); Nine(r, z, 14 * W, "rim-white", C_GOLD, 0.55);
	c = r + V2(32 * W, 41 * W); cz = V2(160 * W, 214 * W); PCard(c, cz, AwWho(a), JS(a, "avatar_id"), JS(a, "cover_id"), JS(a, "frame_id"), 0); if (JS(a, "username") != "") { id = Do(A_PLAYER, JS(a, "username"), 0); if (Hot(id)) Nine(c, cz, 12 * W, "rim-accent", C_WHITE, 0.9); Hit(id, c, cz); }
	x = c_x + 188 * W; rx = r_x + z_x - 32 * W; TLabel(0.42); TextAt(V2(x, r_y + 30 * W), "PLAYER OF THE MATCH", 14 * W, C_GOLD); MrName(V2(x, r_y + 66 * W), AwWho(a), JS(a, "username"), 54 * W, rx - x - 205 * W, C_WHITE);
	if (!Nil(J(a, "rating"))) { rt = JF(a, "rating"); s = Fixed(rt, 2); LabelR(rx, r_y + 46 * W, "QWL RATING", 7 * W, 0.25, C_FAINT); tf = F_DISP; ttr = 0.02; iw = TextW(s, 38 * W); TextAt(V2(rx - iw, r_y + 62 * W), s, 38 * W, QwlrRGB(rt)); QwlrIcon(rx - iw - QwlrIconW(38 * W), r_y + 62 * W + CapH(38 * W) / 2, 38 * W, rt); LabelR(rx, r_y + 71 * W + CapH(38 * W), QwlrTier(rt), 8.5 * W, 0.22, QwlrRGB(rt)); }
	q = J(a, "leads"); l = " "; for (i = 0; i < JLen(q); i++) l = strcat(l, json_get_string(JAt(q, i)), " "); MtFigures(x, r_y + 146 * W, rx - x, a, l);
	if (n > 1) {
		x = r_x + z_x + 14 * W; Label(V2(x, r_y), "HONOURABLE MENTIONS", 7.5 * W, 0.3, C_DIM); my = r_y + 22 * W; ch = min(86 * W, (z_y - 22 * W - (n - 2) * 8 * W) / (n - 1));
		for (i = 1; i < n; i++) {
			a = JAt(mr_potm, i); e = ViewIn(2 + i, 0.06, 0.6); oo = PushA(e); c = V2(x + 10 * W * (1 - e), my + (i - 1) * (ch + 8 * W)); cz = V2(mw, ch); cy = c_y + ch / 2; Nine(c, cz, 10 * W, "rr-surface-grad", C_WHITE, 1); Nine(c, cz, 10 * W, "rim-border", C_WHITE, 0.9);
			Portrait(V2(c_x + 14 * W, cy - 20 * W), 40 * W, JS(a, "avatar_id"), JS(a, "frame_id")); s = strcat("#", ftos(i + 1)); nx = c_x + 66 * W; Head(V2(nx, cy - 14 * W), s, 14 * W, C_ACCENT); nx += HeadW(s, 14 * W) + 7 * W; MrName(V2(nx, cy - 14 * W), AwWho(a), JS(a, "username"), 14 * W, c_x + mw - nx - 92 * W, C_WHITE);
			TBody(); TextAt(V2(c_x + 66 * W, cy + 6 * W), strcat(ftos(JF(a, "frags")), " frags  -  ", ftos(floor(JF(a, "efficiency") * 100 + 0.5)), "%  -  ", Kay(JF(a, "damage_given")), " dmg"), 10 * W, C_DIM);
			if (!Nil(J(a, "rating"))) { rt = JF(a, "rating"); s = Fixed(rt, 2); tf = F_DISP; ttr = 0.02; iw = TextW(s, 18 * W); TextAt(V2(c_x + mw - 16 * W - iw, cy - CapH(18 * W) / 2), s, 18 * W, QwlrRGB(rt)); QwlrIcon(c_x + mw - 16 * W - iw - QwlrIconW(18 * W), cy, 18 * W, rt); } PopA(oo);
		}
	}
	PopA(o); return r_y + z_y;
};
void(vector p, vector z, float k, float e) MtRow = {      // a figure, side against side
	local float col, a, b, tot, sp, g, y;
	local vector ca, cb, bp, bz;
	col = stof(Part("2|1|6|8|13|12|15|10|9|11|17|18", k)); a = MrStat(MR_SIDE + 1, col); b = MrStat(MR_SIDE + 2, col); tot = a + b; ca = SideRGB(1); cb = SideRGB(2); bp = p + V2(96 * W, z_y - 18 * W); bz = V2(z_x - 192 * W, 8 * W); y = bp_y + 4 * W - CapH(20 * W) / 2;
	LabelC(p_x + z_x / 2, p_y + 10 * W, Part("FRAGS|EFFICIENCY|DAMAGE GIVEN|ENEMY WEAPON DAMAGE|LG ACCURACY|SG ACCURACY|ROCKET KILLS|RED ARMORS|YELLOW ARMORS|MEGA HEALTHS|QUADS|PENTS", k), 9 * W, 0.25, C_FG2);
	tf = F_DISP; ttr = 0.02; TextAt(V2(p_x, y), MrFmt(MR_SIDE + 1, col), 20 * W, tot <= 0 ? C_DIM : a >= b ? ca : C_FG2); TextAt(V2(p_x + z_x - TextW(MrFmt(MR_SIDE + 2, col), 20 * W), y), MrFmt(MR_SIDE + 2, col), 20 * W, tot <= 0 ? C_DIM : b >= a ? cb : C_FG2);
	Card(bp, bz, C_SLOT, 1); if (tot <= 0) return; sp = a / tot; g = OutCubic(e); BarPart(bp, bz, 3 * W, 0, sp * g, ca, a >= b ? 1 : 0.45); BarPart(bp, bz, 3 * W, 1 - (1 - sp) * g, 1, cb, b >= a ? 1 : 0.45);
};
float(float x0, float y, float w) MtCompare = {
	local float cw, k, e, o, h;
	h = 84 * W + 6 * 54 * W; cw = (w - 112 * W) / 2; Box(V2(x0, y), V2(w, h), C_BOX); tf = F_DISP; ttr = 0.12; MrSideGold(1); TextAt(V2(x0 + 28 * W, y + 26 * W), Fit(MrSideLabel(1), 18 * W, w / 3), 18 * W, SideRGB(1)); k = min(TextW(MrSideLabel(2), 18 * W), w / 3 - 28 * W); MrSideGold(2); TextAt(V2(x0 + w - 28 * W - k, y + 26 * W), Fit(MrSideLabel(2), 18 * W, w / 3 - 27 * W), 18 * W, SideRGB(2));
	LabelC(x0 + w / 2, y + 28 * W, mr_team ? "TEAM COMPARISON" : "HEAD TO HEAD", 10 * W, 0.3, C_DIM); Hair(V2(x0 + 28 * W, y + 60 * W), w - 56 * W, C_WHITE, 0.031); Fill(V2(x0 + w / 2, y + 76 * W), V2(1, 308 * W), C_WHITE, 0.031);
	for (k = 0; k < 12; k++) { e = ViewIn(1 + k, 0.03, 0.6); o = PushA(e); MtRow(V2(x0 + 28 * W + floor(k / 6) * (cw + 56 * W), y + 64 * W + Mod(k, 6) * 54 * W), V2(cw, 54 * W), k, e); PopA(o); }
	return y + h;
};
float(float x0, float y, float w) MrOverall = {
	local float e, o;
	if (mr_team && mr_potm) y = MtAward(x0, y, w) + 36 * W;
	y = MrHeading(x0, y, w, mr_maps > 1 ? "THE SERIES" : "THE MAP", strcat(mr_maps > 1 ? strcat(ftos(mr_maps), " MAPS  -  ") : "", Clock(mm_dur[MR_ALL]), " PLAYED")); y = MtCompare(x0, y, w) + 40 * W; y = MrHeading(x0, y, w, "EVERY PLAYER", mr_maps > 1 ? "THE WHOLE SERIES" : "");
	e = ViewIn(13, 0, 0.7); o = PushA(e); y += 10 * W * (1 - e); Nine(V2(x0, y), V2(w, MrTableH(MR_ALL)), 12 * W, "rr-surface-2", C_WHITE, 1); Nine(V2(x0, y), V2(w, MrTableH(MR_ALL)), 12 * W, "rim-border", C_WHITE, 0.7); y = MrTable(x0, y, w, MR_ALL); PopA(o);
	return y + 40 * W;
};

float(float x, float y, float w) MrComments;      // (comments.qc)
float(float id) MrSaid;
string() MatchTabs = { return (mr_maps > 1 && mr_id == stof(pg_arg)) ? "SUMMARY|MAP BY MAP|OVERALL|COMMENTS" : "SUMMARY|OVERALL|COMMENTS"; };
void() MatchPage = {
	local float s, d, x0, w, y, i, id, a;
	local string t;
	w = 1328 * W; x0 = (CW - w) / 2; id = stof(pg_arg); s = Get(strcat("/api/matches/", ftos(id)), 120); d = D(s); y = BAR_H - sc_pos;
	if (!d) { mr_id = 0; Box(V2(x0, y + 42 * W), V2(w, FETCH), C_BOX); Fetching(V2(x0, y + 42 * W), V2(w, FETCH), s, "THE MATCH REPORT"); return; }
	a = J(d, "tournament"); if (Nil(a)) a = J(d, "prac"); if (Nil(a)) a = 0; SidesOf(a ? J(a, "clan1") : 0, a ? J(a, "clan2") : 0);
	if (mr_id != id || mr_got != doc_got[s]) { mr_id = id; mr_got = doc_got[s]; MrRead(d); } mr_said = MrSaid(id);
	t = Part(MatchTabs(), pg_tab[SCR_MATCH]); y = MrHero(x0, w, d, y) + 28 * W;
	if (t == "SUMMARY") y = MrSummary(x0, y, w, d);
	else if (t == "OVERALL") y = MrOverall(x0, y, w);
	else if (t == "COMMENTS") y = MrComments(x0, y, w);
	else for (i = 0; i < mr_maps + mr_un_n; i++) {
		if (mr_goto == i + 1) { sc_max = 99999; sc_to = max(0, sc_pos + y - BAR_H - 16 * W); mr_goto = 0; }
		if (y > CH + 40 * W || (i < mr_maps && y + MrMapH(i) < 0)) y += i < mr_maps ? MrMapH(i) : 207 * W + 40 * W; else y = i < mr_maps ? MrMap(x0, y, w, i, ViewIn(i * 2, 0.08, 0.7)) : MrUnplayed(x0, y, w, i - mr_maps, ViewIn(i * 2, 0.08, 0.7));
		y += 40 * W;
	}
	ScrollEnd(y - 10 * W);
};
void(float m) MrWatch = {      // through your own eyes when you played it, else its MVP's
	local float i, l, pov;
	pov = -1;
	for (i = 0; i < mm_n[m] && pov < 0; i++) if (MlMe(m * MR_P + i)) pov = m * MR_P + i;
	for (i = 0; i < mm_n[m] && pov < 0; i++) { l = m * MR_P + i; if (mm_mvp[m] != "" && strtolower(MlWho(l)) == strtolower(mm_mvp[m])) pov = l; }
	ReplayPlay(0, mm_id[m], strcat(mm_map[m], "  -  game ", ftos(m + 1)), mm_map[m], mr_mode, ml_name[max(pov, m * MR_P)], 0, mm_dur[m] ? mm_dur[m] : 600);
};
float(float k, string s, float f) ReportPress = {
	if (k == MP_WATCH) MrWatch(f);
	else if (k == MP_MAP) { pg_tab[SCR_MATCH] = 1; ViewNew(); mr_goto = f + 1; Sound("tick"); }
	else return 0;
	return 1;
};
