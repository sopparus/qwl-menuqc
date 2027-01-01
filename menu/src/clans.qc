// CLANS: the directory, and a clan's page (ROSTER, SCHEDULED, PAST GAMES, ACHIEVEMENTS), the
// practice match between yours and theirs. After qwl_page_clans.c, _clan.c, _clan_games.c, _clan_prac.c.

const float CP_ASK = 110;              // pressed: something to be made sure of (s: which, f: who)...
const float CP_YES = 111;              // ...yes...
const float CP_INVITE = 112; const float CP_INVX = 113;
const float CP_KIND = 114; const float CP_MORE = 115;     // PAST GAMES: which, more of them
const float CP_CHAL = 116;             // CHALLENGE TO PRAC...
const float CP_ANSWER = 117;           // ...ACCEPT (s) / DECLINE / WITHDRAW prac f...
const float CP_OFF = 118;              // ...call one off (s: its path, f: seconds away)...
const float CP_OFFGO = 119;
const float CP_BEST = 120; const float CP_FMT = 121; const float CP_REG = 122; const float CP_POOL = 123; const float CP_MAP = 124; const float CP_SEND = 125;
const float P_KO = 126;                // a kickoff's steppers (f 0..3)
const float CP_JOIN = 127;             // a lobby joined (s)

float(float t, float at, float dur) ClIn = { return OutQuint(Clamp01((t - at) / dur)); };
string(string cc) Country = {
	local float i;
	i = strstrofs("SE FI NO DK PL RU NL DE EU FR GB UA BE IS EE", strtoupper(cc));
	return (i < 0 || cc == "") ? strtoupper(cc) : Part("Sweden|Finland|Norway|Denmark|Poland|Russia|Netherlands|Germany|Europe|France|United Kingdom|Ukraine|Belgium|Iceland|Estonia", i / 3);
};

// --- a kickoff being picked: a day and a quarter of an hour, by the player's own clock

float ko_day, ko_q;
float() NowMin = { local string s; s = cvar_string("qwl_now"); return stof(substring(s, 11, 2)) * 60 + stof(substring(s, 14, 2)); };
void() KoClamp = {
	local float t, lo, hi;
	t = ko_day * 96 + ko_q; lo = ceil(NowMin() / 15) + 1; hi = floor(NowMin() / 15) + 30 * 96; t = bound(lo, t, hi); ko_day = floor(t / 96); ko_q = t - ko_day * 96;
};
void() KoFirst = { local float t; t = ceil((NowMin() + 60) / 15); ko_day = floor(t / 96); ko_q = t - ko_day * 96; };
string() KoTime = { return strcat(Two(floor(ko_q / 4)), ":", Two(Mod(ko_q, 4) * 15)); };
string() KoOn = { local string s; s = DateOf(ko_day); return strcat(substring(s, 0, 11), KoTime(), substring(s, 16, 4)); };
float() KoIn = { return ko_day * 86400 + ko_q * 900 - NowMin() * 60; };
void(float f) KoStep = { if (f < 2) ko_day += f ? 1 : -1; else { ko_q += f == 3 ? 1 : -1; if (ko_q < 0) { ko_q = 95; ko_day--; } if (ko_q > 95) { ko_q = 0; ko_day++; } } KoClamp(); };
float(vector p, float w) KoPicker = {      // its height
	local float i, h, d;
	local string s, v;
	h = 46 * W; d = h - 12 * W; s = KoOn();
	for (i = 0; i < 2; i++) { v = i ? KoTime() : strcat(Weekday(stof(substring(s, 17, 1)), 0), " ", substring(s, 8, 2), strcat(" ", Month(stof(substring(s, 5, 2)), 0))); Nine(p, V2(w, h), 8 * W, "rr-bg", C_WHITE, 1); ChevBtn(Do(P_KO, "", i * 2), p + V2(6 * W, 6 * W), d, -1); ChevBtn(Do(P_KO, "", i * 2 + 1), p + V2(w - h + 6 * W, 6 * W), d, 1); THead(); TextIn(p, V2(w, h), i ? v : strtoupper(v), 20 * W, CENTER, C_WHITE); p_y += 56 * W; }
	return 102 * W;
};

// --- the directory

void(float cx, float y, string s, float px, float track, float w, float lh, float lines) ParaC = { TLabel(track); ParaMid(cx, y, strtoupper(s), px, w, lh, lines, C_FG2); };      // small capitals in the middle, so many lines
vector(float c, float k) KitLit = { return c >= 16 ? Swatch(16) : Mix(Swatch(c), Bright(c), 0.6 + 0.4 * k); };
void(vector p, vector z, float c, float mine) ClanCard = {
	local float id, k, hh, sl, cut, px, tw, y, w, n, x;
	local vector sh, pa;
	local string s;
	id = Do(A_GO, strcat(JS(c, "mode"), "/", JS(c, "slug")), SCR_CLAN); k = HotK(id); Grow(id, p, z); hh = floor(z_y * 0.5); sh = KitLit(JF(c, "topcolor"), k); pa = KitLit(JF(c, "bottomcolor"), k);
	Clip(p + V2(0, hh), z - V2(0, hh)); Nine(p, z, 12, "rr-white", C_BOX, 1); ClipEnd();
	sl = z_x * 0.24; cut = p_x + (z_x - sl) / 2; Clip(p, V2(z_x, hh)); Nine(p, V2(z_x, hh + 24), 12, "rr-white", sh, 1); ClipEnd(); Clip(V2(cut + sl, p_y), V2(p_x + z_x - cut - sl, hh)); Nine(p, V2(z_x, hh + 24), 12, "rr-white", pa, 1); ClipEnd(); PicT(V2(cut, p_y), V2(sl, hh), "slant-cap-r", pa, 1); PicT(p, V2(z_x, hh), "ramp", C_BLACK, 0.3);
	px = floor(hh * 0.36); s = strtoupper(JS(c, "team")); tf = F_DISP; ttr = 0.04; s = Fit(s, px, z_x * 0.78); tw = TextW(s, px); x = p_x + (z_x - tw) / 2; y = p_y + (hh - CapH(px)) / 2; n = PushA(SHADE); TextAt(V2(x + 1, y + 1), s, px, C_BLACK); PopA(n); TextAt(V2(x, y), s, px, C_WHITE);
	y = p_y + hh + 9; x = p_x + z_x / 2 - 11; Nine(V2(x, y - 5), V2(22, 10), 5, "rr-white", Swatch(JF(c, "topcolor")), 1); Nine(V2(x + 11, y - 5), V2(11, 10), 5, "rr-white", Swatch(JF(c, "bottomcolor")), 1); Fill(V2(x + 11, y - 5), V2(5, 10), Swatch(JF(c, "bottomcolor")), 1);
	y += 17; s = strtoupper(JS(c, "name")); THead(); x = p_x + (z_x - min(TextW(s, 24), z_x - 36)) / 2; ttr = 0.01; TextAt(V2(x, y), Fit(s, 24, z_x - 36), 24, C_WHITE); y += CapH(24) + 14; n = min(2, floor((p_y + z_y - 38 - y) / 15)); s = JS(c, "tagline"); if (n > 0) ParaC(p_x + z_x / 2, y, s == "" ? "No description yet." : s, 9, 0.12, z_x - 40, 15, n);
	y = p_y + z_y - 32; Fill(V2(p_x + 14, y), V2(z_x - 28, 1), C_WHITE, 0.055); LabelIn(V2(p_x + 18, y), V2(z_x, 32), strcat(ftos(JF(c, "member_count")), " MEMBERS"), 9, 0.2, LEFT, C_DIM); if (JF(c, "online_count")) LabelIn(V2(p_x, y), V2(z_x - 44, 32), strcat(ftos(JF(c, "online_count")), " ONLINE"), 9, 0.2, RIGHT, C_WIN); Flag(V2(p_x + z_x - 34, y + 16), 11, JS(c, "country"));
	Nine(p, z, 12, "rim-white", C_BOXRIM, 1); if (mine) Nine(p, z, 12, "rim-accent", C_WHITE, 0.55); Hit(id, p, z); GrowEnd();
};
string cl_find;
string() ClansPath = { return strcat("/api/clans?mode=", pg_tab[SCR_CLANS] ? "2on2" : "4on4"); };
void() ClansPage = {
	local float w, x, top, o, s, a, n, i, m, c, cols, cw, ch, y0, y, e, mine, lt;
	local string mode, q;
	local vector r;
	w = min(1500, CW - 2 * Margin()); x = (CW - w) / 2; top = SUB_END + 22; mode = pg_tab[SCR_CLANS] ? "2on2" : "4on4"; lt = ViewT(); s = Get(ClansPath(), 60); a = J(D(s), "items"); n = JLen(a);
	o = PushA(HeadIn_(0, 0, 0.6)); Field("clans", V2(x, top), V2(340, 40), "SEARCH A CLAN"); PopA(o); q = strtolower(Fld("clans")); if (q != cl_find) { cl_find = q; sc_to = 0; sc_pos = 0; }
	y0 = top + 58; cols = max(3, floor((w + 18) / 188)); cw = (w - 18 * (cols - 1)) / cols; ch = cw * 1.62; Clip(V2(x - 12, y0 - 8), V2(w + 24, PB - y0 + 8)); m = 0;
	if (doc_st[s] == 3 && !n) Fetching(V2(x, y0), V2(w, FETCH), s, "CLANS");
	else if (doc_st[s] != 2 && !n) for (i = 0; i < 6; i++) Nine(V2(x + Mod(i, cols) * (cw + 18), y0 + floor(i / cols) * (ch + 18)), V2(cw, ch), 12, "rr-surface-grad", C_WHITE, 0.5 * (1 - i / 8));
	for (i = 0; i < n; i++) {
		c = JAt(a, i); if (q != "" && strstrofs(strtolower(JS(c, "name")), q) < 0 && strstrofs(strtolower(JS(c, "team")), q) < 0) continue;
		r = V2(x + Mod(m, cols) * (cw + 18), y0 - sc_pos + floor(m / cols) * (ch + 18)); m++; if (r_y + ch < y0 - 8 || r_y > PB) continue;
		mine = 0; for (y = JLen(J(c, "members_brief")) - 1; y >= 0; y--) if (JS(JAt(J(c, "members_brief"), y), "username") == me_name) mine = 1;
		e = ClIn(lt, 0.05 + 0.04 * min(m, 12), 0.55); o = PushA(e); ClanCard(r + V2(0, 26 * (1 - e)), V2(cw, ch), c, mine); PopA(o);
	}
	ClipEnd(); if (doc_st[s] == 2 && !m) EmptyPanel(V2(x, y0), V2(w, NOTE), q != "" ? "NO CLAN BY THAT NAME" : "NO CLANS HERE YET", q != "" ? strcat("No ", mode, strcat(" clan's name or tag holds \"", Fld("clans"), "\".")) : strcat("No ", mode, " clan has been made yet."), 0, "");
	ScrollEnd(y0 - sc_pos + ceil(m / cols) * (ch + 18));
};

// --- a clan's page

float cl_s, cl_d, cl_id, cl_run, cl_in, cl_kind, cl_limit, cl_mine; string cl_mode, cl_was;
string() ClanTabs = { return "ROSTER|SCHEDULED|PAST GAMES|ACHIEVEMENTS"; };
float() ClanNeed = { return cl_mode == "2on2" ? 2 : 4; };
float(float x, float y, float w, string t, string hint, float e) ClanSec = { local float o; o = PushA(e); SectionTitle(V2(x - 20 * (1 - e), y), V2(w, SEC), t, hint); PopA(o); return y + SEC + 10 * W; };
void(vector h, vector z, float x0, float w, float t) ClanBand = {
	local float e, o, k, sc, x, base, nw, i, n, on, lit, cw;
	local vector cc, to;
	local string s, l;
	e = ClIn(t, 0, 0.5); cc = Bright(JF(cl_d, "topcolor")); o = PushA(e); Fill(h, z, '0.0784 0.0824 0.1098', 1); PicT(h, V2(z_x * 0.6, z_y), "hwash", cc, 0.32); PicT(h + V2(0, z_y * 0.4), V2(z_x, z_y * 0.6), "ramp", C_BLACK, 0.35); Fill(h + V2(0, z_y - 3), V2(z_x, 3), cc, 1); PopA(o);
	k = Clamp01((t - 0.18) / 0.5); e = OutBack(k); sc = 1 + 0.12 * (1 - e); to = V2(x0 + 59, h_y + 14 - 16 * (1 - e) + 88.5); o = PushA(OutCubic(k)); Banner(to - V2(59 * sc, 88.5 * sc), V2(118 * sc, 177 * sc), JS(cl_d, "name"), JS(cl_d, "team"), JF(cl_d, "topcolor"), JF(cl_d, "bottomcolor"), 0.3 * OutCubic(k)); PopA(o);
	n = JLen(J(cl_d, "members")); on = JF(cl_d, "online_count"); e = ClIn(t, 0.35, 0.6); o = PushA(e); x = x0 + 146 + 30 * (1 - e); base = h_y + 112; s = strtoupper(JS(cl_d, "name")); THead(); ttr = 0; s = Fit(s, 54, w * 0.45); nw = TextW(s, 54); TextAt(V2(x, base - CapH(54)), s, 54, C_WHITE);
	k = PushA(0.7); tf = F_DISP; ttr = 0.02; Gold(JS(cl_d, "team_gold")); TextAt(V2(x + nw + 14, base - CapH(29.7)), Fit(strtoupper(JS(cl_d, "team")), 29.7, w * 0.3), 29.7, cc); PopA(k); for (i = 0; i < 24; i++) { lit = (n > 0 && i < floor(on / n * 24 + 0.5)); Fill(V2(x + i * 14, base + 14), V2(11, 4), lit ? C_GOLD : '0.2275 0.2392 0.2824', 1); } Label(V2(x, base + 28), strcat(ftos(on), "  /  ", ftos(n), "  MEMBERS ONLINE"), 10, 0.2, C_FG2); PopA(o);
	for (i = 0; i < 4; i++) {
		e = ClIn(t, 0.5 + 0.07 * i, 0.55); o = PushA(e); x = x0 + w - 300 + Mod(i, 2) * 150; base = h_y + (z_y - 136) / 2 + floor(i / 2) * 68 + 10 * (1 - e); l = i == 0 ? "MEMBERS" : i == 1 ? "ONLINE" : i == 2 ? "FOUNDED" : strcat(cl_mode, " LINEUP"); s = On(cl_d, "created_at");
		s = i == 0 ? ftos(n) : i == 1 ? ftos(on) : i == 2 ? (s == "" ? "-" : strcat(Month(stof(substring(s, 5, 2)), 1), " ", substring(s, 0, 4))) : n >= ClanNeed() ? "READY" : strcat(ftos(n), " / ", ftos(ClanNeed()));
		HeadIn(V2(x, base + 8), V2(150, 37.4), s, 26, CENTER, (i == 1 && on) ? C_WIN : (i == 3 && n >= ClanNeed()) ? C_HOT : C_WHITE); LabelIn(V2(x, base + 41.4), V2(150, 20.4), l, 9, 0.3, CENTER, C_FG); if (i < 2) Fill(V2(x + 12, base + 67), V2(126, 1), C_WHITE, 0.086); if (!Mod(i, 2)) Fill(V2(x + 150, base + 12), V2(1, 44), C_WHITE, 0.086); PopA(o);
	}
};
float(float x, float y, float w, string s, float e) ClanWords = {
	local float h, o;
	h = ParaH(s, 12, w - 40, 19) + 40; o = PushA(e); x += 20 * (1 - e); Box(V2(x, y), V2(w, h), C_BOX); Para(V2(x + 20, y + 20), s, 12, w - 40, 19, C_FG2); PopA(o); return y + h;
};
float(float x, float y, float w, float t) ClanMembers = {
	local float a, n, i, m, on, cols, cw, ch, rh, pl, e, o, id, pass, y0;
	local vector p;
	a = J(cl_d, "members"); n = JLen(a); cols = max(1, floor((w + 14 * W) / (174 * W))); cw = (w - 14 * W * (cols - 1)) / cols; ch = cw * 4 / 3; rh = ch + (cl_run ? 32 * W : 0) + 14 * W; on = JF(cl_d, "online_count"); y = ClanSec(x, y, w, "MEMBERS", strcat(ftos(n), "  -  ", ftos(on), " ONLINE"), ClIn(t, 0.55, 0.5)); pl = 0;
	for (pass = 1; pass >= 0; pass--) for (i = 0; i < n; i++) {
		m = JAt(a, i); if (JF(m, "online") != pass) continue;
		e = ClIn(t, 0.65 + 0.05 * pl, 0.45); p = V2(x + Mod(pl, cols) * (cw + 14 * W), y + floor(pl / cols) * rh + 20 * (1 - e)); pl++; if (e <= 0.001) continue;
		o = PushA(e); id = Do(A_PLAYER, JS(m, "username"), 0); Grow(id, p, V2(cw, ch)); PCard(p, V2(cw, ch), JS(m, "username"), JS(m, "avatar_id"), JS(m, "cover_id"), JS(m, "frame_id"), pass); if (Hot(id)) Nine(p, V2(cw, ch), cw * 16 / 300, "rim-accent", C_WHITE, 0.9); Hit(id, p, V2(cw, ch)); GrowEnd();
		if (cl_run && JF(m, "user_id") != JF(cl_d, "captain_id")) { y0 = (cw - 6 * W) / 2; Button(Do(CP_ASK, strcat("captain|", JS(m, "username")), JF(m, "user_id")), p + V2(0, ch + 6 * W), V2(y0, 26 * W), BTN_MUTED, "CAPTAIN"); Button(Do(CP_ASK, strcat("kick|", JS(m, "username")), JF(m, "user_id")), p + V2(y0 + 6 * W, ch + 6 * W), V2(y0, 26 * W), BTN_DANGER, "REMOVE"); }
		PopA(o);
	}
	return y + ceil(n / cols) * rh;
};
float(float x, float y, float w, float t) ClanInvite = {
	local float e, o, s, a, n, i, v;
	local string st;
	e = ClIn(t, 0.9, 0.5); y = ClanSec(x, y, w, "INVITE A PLAYER", "THEY ACCEPT FROM THEIR INBOX", e); if (cl_mode == "2on2" && JLen(J(cl_d, "members")) >= 2) return ClanWords(x, y, w, "A 2on2 clan is the two of you: there's no room for a third.", e);
	o = PushA(e); Field("clinv", V2(x, y), V2(w - 136 * W, 40 * W), "THEIR NAME"); Button(Do(CP_INVITE, "", 0), V2(x + w - 130 * W, y), V2(130 * W, 40 * W), BTN_PRIMARY, "INVITE"); y += 52 * W; s = Get(strcat("/api/clans/", ftos(cl_id), "/invites"), 30); a = J(D(s), "items"); n = JLen(a);
	for (i = 0; i < n; i++) { v = JAt(a, i); st = JS(v, "status"); Box(V2(x, y), V2(w, 40 * W), C_BOX); TBody(); TextAt(V2(x + 14 * W, y + 20 * W - CapH(14 * W) / 2), Fit(JS(v, "username"), 14 * W, w * 0.4), 14 * W, C_FG); LabelIn(V2(x + w * 0.42, y), V2(w * 0.36, 40 * W), st == "awaiting_approval" ? "WAITING ON AN ADMIN (A TOURNAMENT'S ON)" : st == "declined" ? "AN ADMIN SAID NO" : "WAITING ON THEM", 9 * W, 0.25, LEFT, C_DIM); Button(Do(CP_INVX, "", JF(v, "id")), V2(x + w - 116 * W, y + 6 * W), V2(110 * W, 28 * W), BTN_MUTED, st == "declined" ? "CLEAR" : "CANCEL"); y += 46 * W; }
	PopA(o); return y;
};
float(float x, float y, float w, float t) ClanRoster = {
	local float lw, l, r, e, o, rx, rw, i, a;
	local string cap, s;
	lw = w * 0.58; l = ClanMembers(x, y, lw, t); rx = x + lw + 28; rw = w - lw - 28; s = On(cl_d, "created_at"); r = ClanSec(rx, y, rw, "ABOUT", s == "" ? "" : strcat("FOUNDED ", Month(stof(substring(s, 5, 2)), 1), " ", substring(s, 0, 4)), ClIn(t, 0.65, 0.5)); s = JS(cl_d, "info"); r = ClanWords(rx, r, rw, s == "" ? "No description yet." : s, ClIn(t, 0.75, 0.5)); a = J(cl_d, "members"); cap = "-"; for (i = JLen(a) - 1; i >= 0; i--) if (JF(JAt(a, i), "user_id") == JF(cl_d, "captain_id")) cap = JS(JAt(a, i), "username");
	r = ClanSec(rx, r + 28 * W, rw, "AT A GLANCE", "", ClIn(t, 0.8, 0.5)); s = strcat(strtoupper(cl_mode), " clan from ", Country(JS(cl_d, "country")), ", captained by ", cap, ". ", ftos(JLen(a)), " members, "); s = strcat(s, ftos(JF(cl_d, "online_count")), " online now; the ", strtoupper(cl_mode), " lineup is ", JLen(a) >= ClanNeed() ? "ready." : "not full yet."); r = ClanWords(rx, r, rw, s, ClIn(t, 0.85, 0.5)); e = ClIn(t, 0.9, 0.5);
	if (cl_run) l = ClanInvite(x, l + 28 * W, lw, t);
	if (cl_in) { l = ClanSec(x, l + 28 * W, lw, "LEAVE THE CLAN", "", e); l = ClanWords(x, l, lw, cl_run ? "Leaving hands the captaincy to the longest-standing member. Disbanding ends the clan for everyone." : "You can be invited back later.", e) + 12 * W; o = PushA(e); Button(Do(CP_ASK, "leave|", 0), V2(x, l), V2(180 * W, 40 * W), BTN_MUTED, "LEAVE CLAN"); if (cl_run) Button(Do(CP_ASK, "disband|", 0), V2(x + 192 * W, l), V2(180 * W, 40 * W), BTN_DANGER, "DISBAND"); PopA(o); l += 40 * W; }
	return max(l, r);
};

// a row's other side: their cloth, their name (to their page), what it was under it
void(vector r, float x, float foe, string sub) ClanFoe = {
	local float id, ty, sl;
	local string n;
	n = strtoupper(JS(foe, "name")); if (n == "") n = "A CLAN"; sl = JS(foe, "slug") != "" ? 1 : 0; Banner(V2(x, r_y + 6 * W), V2(36 * W, r_z - 12 * W), JS(foe, "name"), JS(foe, "team"), JF(foe, "topcolor"), JF(foe, "bottomcolor"), 0); x += 50 * W; ty = r_y + (r_z - CapH(17 * W) - 10 * W - CapH(10 * W)) / 2; id = Do(sl ? A_GO : A_NONE, strcat(cl_mode, "/", JS(foe, "slug")), SCR_CLAN);
	THead(); TextAt(V2(x, ty), n, 17 * W, (Hot(id) && sl) ? C_HOT : C_WHITE); if (sl) Hit(id, V2(x, ty - 4 * W), V2(TextW(n, 17 * W), CapH(17 * W) + 8 * W)); Label(V2(x, ty + CapH(17 * W) + 10 * W), sub, 10 * W, 0.2, C_DIM);
};
const float CG_H = 72; const float CG_GAP = 6;
float(float x, float y, float w, float t) ClanGames = {
	local float e, o, s, a, n, i, g, id, won, lost, h, res, m;
	local string sub, on, st;
	local vector r;
	e = ClIn(t, 0.35, 0.5); o = PushA(e); s = Get(strcat("/api/clans/", ftos(cl_id), "/games?type=", cl_kind ? "prac" : "official", "&limit=", ftos(cl_limit), "&offset=0"), 60); a = J(D(s), "items"); n = JLen(a); won = 0; lost = 0; h = CG_H * W; for (i = 0; i < n; i++) { st = JS(JAt(a, i), "result"); won += st == "win"; lost += st == "loss"; }
	Chips(V2(x, y), 34 * W, 11 * W, "OFFICIAL|PRACS", cl_kind, CP_KIND, ""); PopA(o); y = ClanSec(x, y + (34 + 2 * CG_GAP) * W, w, cl_kind ? "PRACTICE MATCHES" : "TOURNAMENT GAMES", n ? strcat(ftos(won), "W  -  ", ftos(lost), "L  OF THE LAST ", ftos(n)) : "", e) - 4 * W;
	if (doc_st[s] != 2 && !n) { Fetching(V2(x, y), V2(w, FETCH), s, "GAMES"); return y + FETCH; }
	if (!n) { EmptyPanel(V2(x, y), V2(w, NOTE), cl_kind ? "NO PRACTICE MATCHES PLAYED" : "NO TOURNAMENT GAMES PLAYED", cl_kind ? "Challenge another clan from their page, or wait for one to challenge you." : "Its played tournament fixtures show here.", 0, ""); return y + NOTE; }
	o = PushA(e);
	for (i = 0; i < n; i++) {
		g = JAt(a, i); m = JF(g, "match_id"); st = JS(g, "result"); res = st == "win" ? 1 : st == "loss" ? -1 : 0; r = V2(x, y); st = JS(g, "status"); on = On(g, JF(g, "prac_id") ? "scheduled_at" : "played_at"); on = on != "" ? DDateY(on) : st == "forfeit" ? "FORFEIT" : "RESULT RECORDED"; sub = JS(J(g, "tournament"), "name"); sub = JF(g, "prac_id") ? strcat("PRACTICE", st == "aborted" ? ", ENDED EARLY" : "", "  -  ", on) : JS(g, "division") != "" ? strcat(sub, "  -  ", JS(g, "division"), "  -  ", on) : strcat(sub, "  -  ", on);
		if (m) { id = Do(A_GO, ftos(m), SCR_MATCH); RowBox(id, r, V2(w, h)); } else Box(r, V2(w, h), C_BOX);
		Nine(r + V2(8 * W, 8 * W), V2(54 * W, h - 16 * W), 8 * W, "rr-white", res > 0 ? C_WIN : res < 0 ? C_LOSS : C_S3, 1); HeadIn(r + V2(8 * W, 8 * W), V2(54 * W, h - 16 * W), res > 0 ? "W" : res < 0 ? "L" : "-", 26 * W, CENTER, C_WHITE); r_z = h; ClanFoe(r, x + 76 * W, J(g, "opponent"), sub); HeadIn(V2(x + w - 124 * W, y), V2(110 * W, h), strcat(ftos(JF(g, "map_wins")), " - ", ftos(JF(g, "map_losses"))), 24 * W, RIGHT, res > 0 ? C_WIN : res < 0 ? C_LOSS : C_FG); if (m) GrowEnd(); y += h + CG_GAP * W;
	}
	if (n < JF(D(s), "total") && cl_limit < 100) { Button(Do(CP_MORE, "", 0), V2(x + w / 2 - 110 * W, y + CG_GAP * W), V2(220 * W, 40 * W), BTN_MUTED, "SHOW MORE"); y += 52 * W; }
	PopA(o); return y;
};
float(float x, float y, float w, float t) ClanNext = {
	local float e, o, s, a, n, i, g, h, rt, pr;
	local string sub, on, l, tn;
	local vector r, b;
	e = ClIn(t, 0.35, 0.5); s = Get(strcat("/api/clans/", ftos(cl_id), "/upcoming"), 30); a = J(D(s), "items"); n = JLen(a); h = CG_H * W; y = ClanSec(x, y, w, "SCHEDULED", n ? strcat(ftos(n), " TO PLAY") : "", e) - 4 * W;
	if (doc_st[s] != 2 && !n) { Fetching(V2(x, y), V2(w, FETCH), s, "WHAT'S SCHEDULED"); return y + FETCH; }
	if (!n) { EmptyPanel(V2(x, y), V2(w, NOTE), "NOTHING SCHEDULED", "Accepted practice matches and tournament challenges show up here.", 0, ""); return y + NOTE; }
	o = PushA(e);
	for (i = 0; i < n; i++) {
		g = JAt(a, i); pr = JS(g, "type") == "prac"; if (!pr && JS(g, "type") != "official") continue;
		on = On(g, "scheduled_at"); tn = JS(J(g, "tournament"), "name"); l = JF(g, "bestof") ? strcat(JS(g, "series_format") == "fixed" ? "GAME OF " : "BEST OF ", ftos(JF(g, "bestof"))) : ""; sub = JS(g, "stage"); sub = pr ? strcat("PRACTICE", l != "" ? "  -  " : "", l) : (sub != "" && sub != "group") ? strcat(tn, "  -  ", sub) : JS(g, "division") != "" ? strcat(tn, "  -  ", JS(g, "division")) : tn;
		r = V2(x, y); Box(r, V2(w, h), C_BOX); b = r + V2(8 * W, 8 * W); Nine(b, V2(54 * W, h - 16 * W), 8 * W, "rr-white", C_S3, 1); HeadIn(b + V2(0, 6 * W), V2(54 * W, (h - 16 * W) / 2), substring(on, 8, 2), 22 * W, CENTER, C_WHITE); LabelC(b_x + 27 * W, b_y + (h - 16 * W) * 0.55, strcat(Month(stof(substring(on, 5, 2)), 1), "  ", DTime(on)), 9 * W, 0.2, C_FG2); r_z = h; ClanFoe(r, x + 76 * W, J(g, "opponent"), sub); rt = x + w - 14 * W;
		if (JF(g, "can_cancel")) { Button(Do(CP_OFF, strcat(pr ? strcat("/api/pracs/", ftos(JF(g, "prac_id")), "/cancel") : strcat("/api/tournaments/", JS(J(g, "tournament"), "slug"), "/fixtures/", ftos(JF(g, "fixture_id")), "/challenges/", ftos(JF(g, "challenge_id")), "/cancel"), "|", JS(J(g, "opponent"), "name"), "|", on), 0), V2(rt - 110 * W, y + (h - 34 * W) / 2), V2(110 * W, 34 * W), BTN_MUTED, "CANCEL"); rt -= 124 * W; }
		LabelIn(V2(x, y), V2(rt - x, h), Until(SecsIn(s, g, "scheduled_at")), 10 * W, 0.2, RIGHT, C_FG2); y += h + CG_GAP * W;
	}
	PopA(o); return y;
};

// --- the practice match between two clans: how it stands, in the band; the challenge; the call-off

string cl_strip_path; 
string(string on) KoWhen = { return on == "" ? "" : strcat(Weekday(stof(substring(on, 17, 1)), 1), " ", substring(on, 8, 2), strcat(" ", Month(stof(substring(on, 5, 2)), 1), "  ", DTime(on))); };
void(float right, float y) PracStrip = {
	local float s, p;
	local string st, say, l, w;
	if (!cl_mine || cl_mine == cl_id) return;
	s = Get(strcat("/api/clans/", ftos(cl_id), "/prac-state"), 20); if (doc_st[s] != 2) return;
	p = J(D(s), "prac"); st = Nil(p) ? "" : JS(p, "status"); l = strcat(JS(p, "series_format") == "fixed" ? "GAME OF " : "BEST OF ", ftos(JF(p, "bestof"))); w = KoWhen(On(p, "scheduled_at")); right -= 170 * W;
	if (st == "live") { if (JF(p, "session_id")) Button(Do(CP_JOIN, ftos(JF(p, "session_id")), 0), V2(right, y), V2(170 * W, 38 * W), BTN_PRIMARY, "JOIN LOBBY"); say = "YOUR PRACTICE MATCH IS ON"; }
	else if (st == "accepted") { Button(Do(CP_OFF, strcat("/api/pracs/", ftos(JF(p, "id")), "/cancel|", JS(cl_d, "name"), "|", On(p, "scheduled_at")), 0), V2(right, y), V2(170 * W, 38 * W), BTN_MUTED, "CANCEL PRAC"); say = strcat("PRAC SCHEDULED  -  ", w, "  -  ", l); }
	else if (st == "pending" && JF(J(p, "clan1"), "id") == cl_mine) { Button(Do(CP_ANSWER, "decline", JF(p, "id")), V2(right, y), V2(170 * W, 38 * W), BTN_MUTED, "WITHDRAW"); say = strcat("CHALLENGE SENT FOR ", w, "  -  WAITING ON THEM"); }
	else if (st == "pending") { Button(Do(CP_ANSWER, "accept", JF(p, "id")), V2(right, y), V2(170 * W, 38 * W), BTN_PRIMARY, "ACCEPT"); Button(Do(CP_ANSWER, "decline", JF(p, "id")), V2(right - 178 * W, y), V2(170 * W, 38 * W), BTN_MUTED, "DECLINE"); say = strcat("THEY CHALLENGE YOU  -  ", w, "  -  ", l); }
	else { Button(Do(CP_CHAL, "", 0), V2(right, y), V2(170 * W, 38 * W), BTN_PRIMARY, "CHALLENGE TO PRAC"); say = "A PRACTICE MATCH"; }
	LabelIn(V2(right - 600, y - 28 * W), V2(600 + 170 * W, 20 * W), say, 11 * W, 0.2, RIGHT, C_FG);
};
void() ClanPage = {
	local float w, x, t, y, h, i, a, m;
	if (cl_was != pg_arg) { cl_was = pg_arg; cl_kind = 0; cl_limit = 20; FldSet("clinv", ""); }
	cl_mode = argv(tokenizebyseparator(pg_arg, "/") - 2); cl_s = Get(strcat("/api/clans/", pg_arg), 60); cl_d = D(cl_s); w = min(1500, CW - 2 * Margin()); x = (CW - w) / 2; t = HeadT(); y = BAR_H - sc_pos;
	if (!cl_d) { Fetching(V2(x, BAR_H + 40), V2(w, 260), cl_s, "THE CLAN"); return; }
	cl_id = JF(cl_d, "id"); cl_run = JF(cl_d, "captain_id") == me_id; cl_in = 0; a = J(cl_d, "members"); for (i = JLen(a) - 1; i >= 0; i--) if (JF(JAt(a, i), "user_id") == me_id) cl_in = 1;
	cl_mine = 0; a = J(D(Get("/api/clans/mine", 60)), "memberships"); for (i = JLen(a) - 1; i >= 0; i--) { m = J(JAt(a, i), "clan"); if (JS(m, "mode") == cl_mode) cl_mine = JF(m, "id"); }
	pg_ground = Bright(JF(cl_d, "topcolor")); h = 210; ClanBand(V2(0, y), V2(CW, h), x, w, t); PracStrip(x + w - 328, y + h / 2 - 19 * W + 14 * W); y += h + 20; i = pg_tab[SCR_CLAN];
	if (i == 1) y = ClanNext(x, y, w, t); else if (i == 2) y = ClanGames(x, y, w, t); else if (i == 3) { y = ClanSec(x, y, w, "ACHIEVEMENTS", "", ClIn(t, 0.35, 0.5)); a = PushA(ClIn(t, 0.35, 0.5)); EmptyPanel(V2(x, y), V2(w, NOTE), "CLAN ACHIEVEMENTS", "Trophies, streaks and season milestones the whole clan earns together will unlock here. Until then, each member's own are on their profile.", 0, ""); PopA(a); y += NOTE; } else y = ClanRoster(x, y, w, t);
	ScrollEnd(y);
};

// the dialogs

string ask_what, ask_name, off_path, off_who, off_on; float ask_id;
void(float k) ClanAsk = {
	local string s, y;
	local float good;
	good = ask_what == "captain"; s = ask_what == "kick" ? strcat("Remove ", ask_name, " from the clan?") : good ? strcat("Make ", ask_name, " the captain? You stay in the clan as a member.") : ask_what == "leave" ? "Leave the clan?" : "Disband the clan? It ends for everyone in it."; y = ask_what == "kick" ? "REMOVE" : good ? "MAKE CAPTAIN" : ask_what == "leave" ? "LEAVE" : "DISBAND";
	DlgBtn(Do(CP_YES, "", 0), good ? BTN_PRIMARY : BTN_DANGER, y); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "CANCEL"); DialogBegin(460 * W, ParaH(s, 14 * W, 460 * W, 21 * W), "CLAN", strtoupper(JS(cl_d, "name")), good ? C_ACCENT : C_LOSS, k); Para(dg_p, s, 14 * W, dg_z_x, 21 * W, C_FG2); DialogEnd();
};
void(float k) CallOff = {
	DlgBtn(Do(CP_OFFGO, "", 0), BTN_DANGER, "CALL IT OFF"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "BACK"); DialogBegin(460 * W, 96 * W, "CALL OFF", "CANCEL THE MATCH", C_LOSS, k); Para(dg_p, strcat("Against ", off_who == "" ? "them" : off_who, ", ", KoWhen(off_on), ". Both clans are told, with your reason."), 12 * W, dg_z_x, 17 * W, C_FG2); Field("reason", dg_p + V2(0, 48 * W), V2(dg_z_x, 40 * W), "WHY? (BOTH CLANS SEE THIS)"); DialogEnd();
};
const float MAPS = 96;
float ch_pick[MAPS], ch_n, ch_seed, ch_best, ch_clinch, ch_reg; string ch_map[MAPS];
float(float arr, string m) InList = { local float i; for (i = JLen(arr) - 1; i >= 0; i--) if (json_get_string(JAt(arr, i)) == m) return 1; return 0; };
void() ChalOpen = { ch_seed = 0; ch_n = 0; ch_best = 3; ch_clinch = 0; ch_reg = 0; KoFirst(); OverSet("prac"); };
void(float x, float y, string labels, float sel, float kind) CpChips = { local float i, n, w; local string s; n = Parts(labels); for (i = 0; i < n; i++) { s = Part(labels, i); TLabel(0.2); w = TextW(s, 11 * W) + 40 * W; Button(Do(kind, "", i), V2(x, y), V2(w, 36 * W), i == sel ? BTN_PRIMARY : BTN_MUTED, s); x += w + 8 * W; } };
void(vector p, vector z, string map, float in, float id) PickShot = {      // a map to take in or leave out
	Grow(id, p, z); MapShot(p, z, map, 8 * W); if (!in) Nine(p, z, 8 * W, "rr-white", C_BOX, 0.62 - 0.25 * HotK(id)); ShadowLabel(p + V2(10 * W, z_y - 10 * W - CapH(13 * W)), map, 13 * W, 0.03, z_x - 20 * W, in ? C_WHITE : C_FG2, 1);
	if (in) { Nine(p, z, 8 * W, "rim-accent", C_WHITE, 1); Disc(p_x + z_x - 17 * W, p_y + 17 * W, 11 * W, C_ACCENT, 1); PicC(p_x + z_x - 17 * W, p_y + 17 * W, 13 * W, 13 * W, "icon-check", C_WHITE, 1); } Hit(id, p, z); GrowEnd();
};
void(float k) PracBox = {
	local float s, i, j, d, x, y, mw, cw, h, n, pr, sel, same, a, th;
	local string l;
	s = Get(strcat("/api/clans/", ftos(cl_id), "/prac-map-options"), 300); d = D(s);
	if (d && !ch_seed) { ch_seed = 1; a = J(d, "maps"); ch_n = min(MAPS, JLen(a)); for (i = 0; i < ch_n; i++) { ch_map[i] = json_get_string(JAt(a, i)); ch_pick[i] = InList(J(d, "default"), ch_map[i]); } }
	mw = 1120 * W - 460 * W; cw = (mw - 40 * W) / 5; th = 3 * 74 * W + 22 * W + 128 * W; h = max(th, 74 * W + ceil(ch_n / 5) * (cw * 9 / 16 + 10 * W)); DlgBtn(Do(CP_SEND, "", 0), BTN_PRIMARY, "SEND CHALLENGE"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "BACK"); DialogBegin(1120 * W, h, "PRACTICE MATCH", strcat("CHALLENGE ", strtoupper(JS(cl_d, "name"))), C_ACCENT, k); x = dg_p_x; y = dg_p_y;
	Label(V2(x, y), "SERIES", 9 * W, 0.3, C_DIM); CpChips(x, y + 22 * W, "BEST OF 3|BEST OF 5", ch_best == 5, CP_BEST); y += 74 * W; Label(V2(x, y), "FORMAT", 9 * W, 0.3, C_DIM); CpChips(x, y + 22 * W, "ALL MAPS PLAYED|FIRST TO CLINCH", ch_clinch, CP_FMT); y += 74 * W; Label(V2(x, y), strcat("SERVERS IN  -  ", Part("EUROPE|NORTH AMERICA|OCEANIA|SOUTH AMERICA", ch_reg)), 9 * W, 0.3, C_DIM); CpChips(x, y + 22 * W, "EU|NA|OCE|SA", ch_reg, CP_REG); y += 74 * W; Label(V2(x, y), "KICKOFF", 9 * W, 0.3, C_DIM); y += 22 * W + KoPicker(V2(x, y + 22 * W), 420 * W); Label(V2(x, y + 8 * W), strcat("YOUR LOCAL TIME  -  ", Until(KoIn())), 9 * W, 0.3, C_DIM);
	x += 460 * W; y = dg_p_y; n = 0; for (i = 0; i < ch_n; i++) n += ch_pick[i]; Label(V2(x, y), strcat("MAPS  -  ", ftos(n), " IN  -  AT LEAST ", ftos(ch_best)), 9 * W, 0.3, C_DIM); pr = J(d, "presets"); l = ""; sel = -1;
	for (j = 0; j < JLen(pr); j++) { a = JAt(pr, j); l = strcat(l, l == "" ? "" : "|", strtoupper(JS(a, "label")), " POOL"); same = 1; for (i = 0; i < ch_n; i++) if (InList(J(a, "maps"), ch_map[i]) != ch_pick[i]) same = 0; if (same && sel < 0) sel = j; }
	CpChips(x, y + 22 * W, l, sel, CP_POOL); y += 74 * W; if (!d) Fetching(V2(x, y), V2(mw, 120 * W), s, "THE MAPS"); for (i = 0; i < ch_n; i++) PickShot(V2(x + Mod(i, 5) * (cw + 10 * W), y + floor(i / 5) * (cw * 9 / 16 + 10 * W)), V2(cw, cw * 9 / 16), ch_map[i], ch_pick[i], Do(CP_MAP, "", i));
	DialogEnd();
};
const string CL_STALE = "/api/clans|/api/pracs|/api/upcoming";
void() ClanInviteGo = { if (Fld("clinv") == "") return; Send("POST", strcat("/api/clans/", ftos(cl_id), "/invite"), strcat("{\"username\":\"", Esc(Fld("clinv")), "\"}"), CL_STALE, ""); FldSet("clinv", ""); FldFocus(""); Sound("confirm"); };
void() ClanYes = {
	local string p;
	p = strcat("/api/clans/", ftos(cl_id), "/", ask_what == "captain" ? "transfer" : ask_what); Send("POST", p, ask_id ? strcat("{\"user_id\":", ftos(ask_id), "}") : "null", CL_STALE, ""); OverSet(""); Sound("confirm");
};
void() CallOffGo = { if (Fld("reason") == "") { Sound("back"); return; } Send("POST", off_path, strcat("{\"reason\":\"", Esc(Fld("reason")), "\"}"), "/api/clans|/api/pracs|/api/upcoming|/api/tournaments", ""); OverSet(""); Sound("confirm"); };
void() PracSend = {
	local string s;
	local float i, n;
	s = ""; n = 0; for (i = 0; i < ch_n; i++) if (ch_pick[i]) { s = strcat(s, n ? "," : "", "\"", ch_map[i], "\""); n++; }
	if (n < ch_best) { Toast("Clan", "Pick at least as many maps as the series plays.", 1); return; }
	s = strcat("\"scheduled_on\":\"", substring(KoOn(), 0, 16), "\",\"map_pool\":[", s, "]}"); s = strcat("{\"bestof\":", ftos(ch_best), ",\"series_format\":\"", ch_clinch ? "bestof" : "fixed", "\",\"region\":\"", Part("eu|na|oce|sa", ch_reg), "\",", s);
	Send("POST", strcat("/api/clans/", ftos(cl_id), "/prac-challenges"), s, CL_STALE, ""); OverSet(""); Sound("confirm");
};
void(string s) CallOffAsk = { off_path = Part(s, 0); off_who = Part(s, 1); off_on = Part(s, 2); OverSet("off"); FldSet("reason", ""); FldFocus("reason"); };
float(float k, string s, float f) ClansPress = {
	local float i, a;
	if (k == P_KO) { KoStep(f); Sound("tick"); }
	else if (k == CP_ASK) { ask_what = Part(s, 0); ask_name = Part(s, 1); ask_id = f; OverSet("clan"); }
	else if (k == CP_YES) ClanYes();
	else if (k == CP_INVITE) ClanInviteGo();
	else if (k == CP_INVX) { Send("POST", strcat("/api/clans/", ftos(cl_id), "/invites/", ftos(f), "/cancel"), "null", CL_STALE, ""); Sound("back"); }
	else if (k == CP_KIND) { cl_kind = f; cl_limit = 20; Sound("tick"); }
	else if (k == CP_MORE) { cl_limit = min(100, cl_limit + 20); Sound("tick"); }
	else if (k == CP_CHAL) ChalOpen();
	else if (k == CP_ANSWER) { Send("POST", strcat("/api/pracs/", ftos(f), "/", s), "null", CL_STALE, ""); Sound(s == "accept" ? "confirm" : "back"); }
	else if (k == CP_OFF) CallOffAsk(s);
	else if (k == CP_OFFGO) CallOffGo();
	else if (k == CP_BEST) { ch_best = f ? 5 : 3; Sound("tick"); }
	else if (k == CP_FMT) { ch_clinch = f; Sound("tick"); }
	else if (k == CP_REG) { ch_reg = f; Sound("tick"); }
	else if (k == CP_POOL) { a = J(JAt(J(D(Get(strcat("/api/clans/", ftos(cl_id), "/prac-map-options"), 300)), "presets"), f), "maps"); for (i = 0; i < ch_n; i++) ch_pick[i] = InList(a, ch_map[i]); Sound("tick"); }
	else if (k == CP_MAP) { ch_pick[f] = !ch_pick[f]; Sound("tick"); }
	else if (k == CP_SEND) PracSend();
	else if (k == CP_JOIN) { Follow(-1, s); Sound("confirm"); }
	else return 0;
	return 1;
};
