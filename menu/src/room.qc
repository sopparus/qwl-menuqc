// What the lobby and the room have besides the maps: how you connect, the lobby's chat, the game's
// controls, and an arranged match's own (a fixture's, a clan prac's): its veto, antilag vote, server.
// After the client's match/qwl_match_{room,chat,veto,arranged}.c.

// presses
const float RO_CHANGE = 240, RO_PICK = 241, RO_BACK = 242, LC_TAB = 243, LC_SEND = 244, VE_GO = 245;
const float AR_ANS = 246, AR_MOVE = 247, AR_LEAVE = 248, RC_CMD = 249, RC_LOBBY = 250, RC_YES = 251, AR_OPEN = 252;

// --- an arranged match, as the session has it

float(float uid) PlOf = { local float i; for (i = 0; i < pl_n; i++) if (pl_id[i] == uid) return i; return -1; };
float(string map) VeOf = { local float i; for (i = 0; i < ve_n; i++) if (ve_map[i] == map) return i; return -1; };
void() SideColours = {      // two clans that met: their names, their kits if they differ; a team game: RED or BLUE, as KTX has it; a duel: yours blue, theirs red, no names
	local float t, k, teams, kits, any; local string s;
	if (!qw_ready) { QwColours(); qw_ready = 1; }
	teams = wt_on ? pl_n > 2 : (pl_us > 1 || pl_n - pl_us > 1); kits = (sc_clans && sc_top[1] >= 0 && sc_top[2] >= 0 && sc_top[1] != sc_top[2]); cs_lad = 0;
	for (t = 1; t < 3; t++) {
		k = wt_on ? t : mocked ? 3 - t : !ss_team ? 0 : t == 2 ? 3 - ss_team : ss_team; s = "";
		if (k) {
			any = (wt_on || mocked) ? 0 : ar_name[k] != "" ? 1 : 0;
			if (sc_clans || any) s = (any && (teams || sc_clans)) ? ar_name[k] : sc_clans ? sc_nm[k] : "";
			else if (teams) { cs_lad = 1; s = k == 1 ? "RED" : "BLUE"; }
		}
		cs_nm[t] = s; cs_team[t] = (cs_lad && !wt_on && !mocked) ? strtolower(s) : (s != "" && sc_clans && !wt_on && sc_tag[k] != "") ? sc_tag[k] : s;
		if (k && kits) SideMade(t, sc_top[k], sc_bot[k]); else if (k && teams) SideMade(t, k == 1 ? 4 : 13, -1); else SideMade(t, -1, -1);
	}
};
void(float i, float c) SideClan = { sc_top[i] = Nil(J(c, "topcolor")) ? -1 : JF(c, "topcolor"); sc_bot[i] = Nil(J(c, "bottomcolor")) ? -1 : JF(c, "bottomcolor"); sc_tag[i] = JS(c, "team"); sc_nm[i] = JS(c, "name"); if (sc_nm[i] == "") sc_nm[i] = sc_tag[i]; };
void(float d) TakeArranged = {
	local float a, b, i, n, k, v;
	local string s;
	ss_custom = max(0, JF(d, "custom_lobby_id")); map_running = JF(d, "map_running");
	a = J(d, "team1_clan"); b = J(d, "team2_clan"); sc_clans = (a && b && !Nil(a) && !Nil(b)); if (sc_clans) { SideClan(1, a); SideClan(2, b); }
	ar_name[1] = JS(d, "team1_name"); ar_name[2] = JS(d, "team2_name"); SideColours();
	ar_fix = JF(d, "tournament_fixture_id"); ar_on = (ar_fix || JF(d, "prac_id"));
	if (!ar_on) { ve_n = 0; al_offered = 0; sw_n = 0; return; }
	ar_tour = JS(d, "tournament_name"); ar_slug = JS(d, "tournament_slug");
	// the veto: its pool, what each has become, whose turn it is
	a = J(d, "tournament_map_pool"); n = JLen(a); ve_n = 0;
	for (i = 0; i < n && ve_n < VETO; i++) { s = json_get_string(JAt(a, i)); if (!Clean(s, "_-")) continue; ve_map[ve_n] = s; ve_pick[ve_n] = 0; ve_ban[ve_n] = 0; ve_dec[ve_n] = 0; ve_n++; }
	a = J(d, "series_maps"); n = JLen(a);
	for (i = 0; i < n; i++) {
		b = JAt(a, i); v = VeOf(JS(b, "map")); if (v < 0) continue;
		k = JF(b, "picked_by_id"); if (!k) { ve_dec[v] = 1; continue; }
		k = PlOf(k); ve_pick[v] = k < 0 ? -1 : pl_team[k];
	}
	a = J(d, "map_bans"); n = JLen(a);
	for (i = 0; i < n; i++) { v = VeOf(JS(JAt(a, i), "map")); if (v >= 0) ve_ban[v] = JF(JAt(a, i), "team"); }
	ve_isban = JS(d, "veto_phase") == "ban"; ve_who = JS(d, "status") == "banning" ? JF(d, "current_banner_id") : 0;
	ve_t = J(d, "veto_deadline_in") ? ui_t + JF(d, "veto_deadline_in") : 0;
	// the antilag vote
	al_on = JF(d, "antilag"); al_offered = JF(d, "antilag_vote_offered"); al_open = JF(d, "antilag_vote_open");
	al_yes = JF(d, "antilag_accepted"); al_no = JF(d, "antilag_declined"); al_total = JF(d, "antilag_total"); al_by = JS(d, "antilag_proposed_by");
	for (i = 0; i < pl_n; i++) pl_al[i] = 0;
	a = J(d, "antilag_votes"); n = JLen(a);
	for (i = 0; i < n; i++) { b = JAt(a, i); k = PlOf(JF(b, "user_id")); if (k >= 0 && !Nil(J(b, "vote"))) pl_al[k] = JF(b, "vote") ? 1 : -1; }
	// the server swaps, newest first
	a = J(d, "server_swaps"); n = JLen(a); sw_n = 0;
	for (i = n - 1; i >= 0 && sw_n < SWAPS; i--) {
		b = JAt(a, i); sw_id[sw_n] = JF(b, "id"); sw_team[sw_n] = JF(b, "proposer_team"); sw_st[sw_n] = JS(b, "status");
		sw_from[sw_n] = JS(b, "from_region"); sw_to[sw_n] = JS(b, "to_region"); sw_by[sw_n] = JS(b, "proposer_username"); sw_n++;
	}
};
string() ArVersus = { return (!ar_on || ar_name[1] == "" || ar_name[2] == "") ? "" : strcat(strtoupper(ar_name[1]), "  VS  ", strtoupper(ar_name[2])); };
string() ArTitle = { return ar_tour != "" ? strtoupper(ar_tour) : strcat("PRACTICE ", ModeUp(ModeId(ss_mode))); };
float() SwPending = { local float i; for (i = 0; i < sw_n; i++) if (sw_st[i] == "pending") return i; return -1; };
float() SwapOpen = { return ss_status == "ready_check" || ss_status == "banning" || ss_status == "active"; };
string(string region) CityOf = { local string s; s = City(region); return strtoupper(s == "" ? region : s); };

// (mock) qwl_mock veto: a made-up fixture's, played out here
void() VeMockNext = {
	local float i, picked, fr, last;
	picked = 0; fr = 0; last = 0;
	for (i = 0; i < ve_n; i++) { if (ve_pick[i]) picked++; else if (!ve_ban[i]) { fr++; last = i; } }
	ve_isban = picked >= ss_bestof - 1;
	if (ve_isban && fr == 1) { ve_dec[last] = 1; if (sr_n < SERIES) { sr_map[sr_n] = ve_map[last]; sr_win[sr_n] = 0; sr_n++; } ss_status = "spawning"; ve_who = 0; drawn_t0 = ui_t; return; }
	ve_who = ve_who == 1 ? 7 : 1; ve_t = ui_t + 30; ve_mock_t = ui_t;
};
void(float i) VeMock = {
	local float side;
	side = ve_who == 1 ? 1 : 2; if (i < 0 || i >= ve_n || ve_pick[i] || ve_ban[i] || ss_status != "banning") return;
	if (ve_isban) ve_ban[i] = side; else { ve_pick[i] = side; if (sr_n < SERIES) { sr_map[sr_n] = ve_map[i]; sr_win[sr_n] = 0; sr_n++; } }
	VeMockNext();
};
void() AlMock = {
	local float i;
	al_yes = 0; al_no = 0; al_by = "";
	for (i = 0; i < pl_n; i++) { al_yes += pl_al[i] > 0; al_no += pl_al[i] < 0; if (pl_al[i] > 0 && al_by == "") al_by = pl_name[i]; }
};
void(float side) ArMock = {
	local float i;
	ar_on = 1; ar_fix = 1; ar_tour = "QWLeague Spring Cup"; ar_slug = "qwleague-spring-cup"; ss_region = "se"; ss_team = 1; ar_name[1] = "Clan 1"; ar_name[2] = "Clan 2"; ss_status = "banning"; ss_mode = 3; ss_bestof = 3;
	pl_us = 6; pl_n = 12; for (i = 0; i < 12; i++) { pl_name[i] = strcat("Player ", ftos(i + 1)); pl_id[i] = i + 1; pl_team[i] = i < 6 ? 1 : 2; pl_cap[i] = (i == 0 || i == 6); pl_al[i] = (i == 0 || i == 2 || i == 6 || i == 9) ? 1 : i == 7 ? -1 : 0; pl_cell[i] = 3 + i * 5; pl_ready[i] = 1; pl_me[i] = !i; }
	ve_n = 7; for (i = 0; i < 7; i++) { ve_map[i] = Part("dm2|dm3|e1m2|schloss|phantombase|qube|steam", i); ve_pick[i] = 0; ve_ban[i] = 0; ve_dec[i] = 0; }
	sr_n = 0; al_offered = 1; al_open = 1; al_total = 12; al_on = 0; AlMock(); if (!wh_n) { wh_n = 3; wh_region[0] = "se"; wh_city[0] = "Stockholm"; wh_cc[0] = "se"; wh_region[1] = "de"; wh_city[1] = "Berlin"; wh_cc[1] = "de"; wh_region[2] = "dk"; wh_city[2] = "Copenhagen"; wh_cc[2] = "dk"; for (i = 0; i < 3; i++) { wh_up[i] = 1; wh_cont[i] = "eu"; } }
	sw_n = 1; sw_id[0] = 1; sw_team[0] = 2; sw_st[0] = "pending"; sw_from[0] = "se"; sw_to[0] = "de"; sw_by[0] = "Player 7";
	ve_who = 7; VeMockNext(); SetState(Q_LOBBY); SideColours();
};
void(string to, float yes) SwMock = {
	local float p, i;
	p = SwPending();
	if (p >= 0) { sw_st[p] = yes ? "accepted" : sw_team[p] == 1 ? "cancelled" : "declined"; if (yes) ss_region = sw_to[p]; return; }
	if (to == "" || sw_n >= SWAPS) return;
	for (i = sw_n; i > 0; i--) { sw_id[i] = sw_id[i - 1]; sw_team[i] = sw_team[i - 1]; sw_st[i] = sw_st[i - 1]; sw_from[i] = sw_from[i - 1]; sw_to[i] = sw_to[i - 1]; sw_by[i] = sw_by[i - 1]; }
	sw_n++; sw_id[0] = sw_n; sw_team[0] = 1; sw_st[0] = "pending"; sw_from[0] = ss_region; sw_to[0] = to; sw_by[0] = pl_name[0];
};

// --- how you connect

float ro_open, ro_bx, ro_bw;
float() RoFastest = { local float i, b; b = -1; for (i = 0; i < rt_n; i++) if (rt_ms[i] >= 0 && (b < 0 || rt_ms[i] < rt_ms[b])) b = i; return b; };
float() RoAt = { local float i; for (i = 0; i < rt_n; i++) if (rt_key[i] == rt_mine) return i; return 0; };
string(float i) RoPing = { return rt_ms[i] >= 0 ? strcat(ftos(rt_ms[i]), " MS") : "PING NOT KNOWN"; };
string(float i) RoName = { return rt_key[i] == "" ? "DIRECT" : strtoupper(rt_label[i]); };
void(float e) RouteBox = {
	local float lx, w, o, id, at, ty; local vector p;
	lx = CW / 2 + 200 + 24; w = CW - 110 - lx - (ar_on ? 260 : 0); at = RoAt(); ro_bw = 0;
	if (rt_n < 2 || w < 260) { ro_open = 0; return; }
	w = min(420, w); ro_bx = lx; ro_bw = w; o = PushA(e); p = V2(lx + 40 * (1 - e), PB - 14 - 74); ty = (74 - CapH(17) - 8 - CapH(10)) / 2;
	Drop(p, V2(w, 74), 18, 0.7); Box(p, V2(w, 74), C_BOX);
	THead(); ttr = 0.04; TextAt(p + V2(17, ty), Fit("HOW YOU CONNECT", 17, w - 176), 17, C_WHITE);
	LabelFit(p + V2(17, ty + CapH(17) + 8), strcat(RoName(at), "  -  ", RoPing(at)), 10, 0.25, w - 176, at == RoFastest() ? C_WIN : C_FG2);
	id = Do(RO_CHANGE, "", 0); Button(id, p + V2(w - 147, 17), V2(130, 40), ro_open ? BTN_PRIMARY : BTN_MUTED, "CHANGE"); Tip(id, "Connect to the match's server directly, or through a proxy");
	PopA(o);
};
void() RouteList = {
	local float w, h, i, id, mine, fast, pw; local vector p, r;
	if (!ro_open || ro_bw <= 0 || rt_n < 2) { ro_open = 0; return; }
	w = max(ro_bw, 460); h = rt_n * 50 + 24; p = V2(ro_bx + ro_bw - w, PB - 14 - 74 - 10 - h); fast = RoFastest();
	Hit(Do(RO_BACK, "", 0), '0 0 0', V2(CW, CH)); Drop(p, V2(w, h), 24, 0.8); Box(p, V2(w, h), C_BOXTOP);
	for (i = 0; i < rt_n; i++) {
		r = p + V2(12, 12 + i * 50); id = Do(RO_PICK, rt_key[i], i); mine = rt_key[i] == rt_mine;
		if (mine || Hot(id)) Card(r, V2(w - 24, 50), C_BOXHOT, 1);
		if (mine) PicT(r + V2(12, 16), V2(18, 18), "icon-check", C_ACCENT, 1);
		pw = LabelW(RoPing(i), 10, 0.25); LabelIn(r, V2(w - 36, 50), RoPing(i), 10, 0.25, RIGHT, i == fast ? C_WIN : C_FG2);
		if (i == fast) LabelIn(r, V2(w - 50 - pw, 50), "FASTEST", 9, 0.25, RIGHT, C_WIN);
		HeadIn(r + V2(42, 0), V2(w / 2, 50), RoName(i), 15, LEFT, mine ? C_WHITE : C_FG); Hit(id, r, V2(w - 24, 50));
	}
};
void() RouteMock = { local float i; rt_n = 5; rt_mine = ""; for (i = 0; i < 5; i++) { rt_key[i] = Part("|x:1|r:se|x:2|x:3", i); rt_label[i] = Part("Direct|Lomma|Stockholm|Hamburg|Amsterdam", i); rt_ms[i] = stof(Part("24|19|27|33|-1", i)); } };

// --- the lobby's chat: TEAM and ALL

const float LCS = 60;
string lc_text[LCS], lc_from[LCS], lc_when[LCS], lc_cid[LCS]; float lc_side[LCS], lc_tm[LCS], lc_st[LCS], lc_n;      // st: 0 heard, 1 on its way, 2 sent, 3 SLOW, 4 FAIL
float lc_un[2], lc_all, lc_sess, lc_sc, lc_to, lc_max, lc_foot, lc_mock_n, lc_mock_at, lc_drawn, lc_on;
float() LcAll = { return lc_all || pl_us < 2; };
void(float st, string who, float side, float team, string text, string cid) LcPush = {
	local float i;
	if (lc_n == LCS) { for (i = 1; i < LCS; i++) { lc_text[i - 1] = lc_text[i]; lc_from[i - 1] = lc_from[i]; lc_when[i - 1] = lc_when[i]; lc_cid[i - 1] = lc_cid[i]; lc_side[i - 1] = lc_side[i]; lc_tm[i - 1] = lc_tm[i]; lc_st[i - 1] = lc_st[i]; } lc_n--; }
	lc_text[lc_n] = text; lc_from[lc_n] = who; lc_when[lc_n] = ClockHM(); lc_cid[lc_n] = cid; lc_side[lc_n] = side; lc_tm[lc_n] = team; lc_st[lc_n] = st; lc_n++;
	if (!st) { lc_un[team] = lc_un[team] + 1; if (ui_t - lc_drawn < 0.3) Sound("dm"); }
};
void() LcFresh = { lc_sess = ss_id; lc_n = 0; lc_un[0] = 0; lc_un[1] = 0; lc_all = 0; lc_foot = 2; lc_mock_n = 0; lc_mock_at = ui_t; FldSet("lobby", ""); };
float(string cid) LcOf = { local float i; for (i = lc_n - 1; i >= 0; i--) if (cid != "" && lc_cid[i] == cid) return i; return -1; };
void(float d) LobbySaid = {
	local float i;
	if (JF(d, "session_id") != ss_id) return; if (lc_sess != ss_id) LcFresh();
	i = LcOf(JS(d, "client_id")); if (i >= 0) { lc_st[i] = 2; return; }
	i = JF(J(d, "from"), "id"); LcPush(i == me_id ? 2 : 0, JS(J(d, "from"), "name"), JF(d, "side"), JF(d, "team") != 0, JS(d, "text"), "");
};
float(string cid, float ok, float slow) LcSent = {      // what came of a line of yours: 1 it was one
	local float i; i = LcOf(cid); if (i < 0) return 0;
	lc_st[i] = ok ? 2 : slow ? 3 : 4; return 1;
};
void() LcSay = {
	local string s, cid;
	s = Strip(Fld("lobby")); if (s == "") { FldFocus(""); return; }
	cid = NewCid(); LcPush(mocked ? 2 : 1, me_name, ss_team ? ss_team : 1, !LcAll(), s, cid); FldSet("lobby", ""); FldFocus("lobby"); lc_foot = 1; Sound("tick");
	if (mocked) return;
	send_cid[send_i] = cid;
	Send("POST", "/api/chat/lobby", strcat("{\"session_id\":", ftos(ss_id), strcat(",\"team\":", LcAll() ? "false" : "true", ",\"text\":\"", Esc(s)), strcat("\",\"client_id\":\"", cid, "\"}")), "", "");
};
void(float all) LcTab = { if (pl_us < 2 || all == lc_all) return; lc_all = all; lc_foot = 2; Sound("tick"); };
void() LcMock = {
	local float who, k, tm;
	if (pl_us < 2) while (lc_mock_n == 1 || lc_mock_n == 3 || lc_mock_n == 5) lc_mock_n++;
	if (lc_mock_n > 6 || ui_t - lc_mock_at < 5 || pl_n < 2) return;
	who = stof(Part("1|0|2|0|1|0|2", lc_mock_n)); tm = (lc_mock_n == 1 || lc_mock_n == 3); k = who ? min(pl_n - 1, pl_us + who - 1) : 1;
	LcPush(0, pl_name[k], k < pl_us ? 1 : 2, tm && k < pl_us, Part("gl hf!|I'll take quad, you hold ra|vote dm2 pls|ban e1m2, their best map :skull:|aerowalk?|sure|locked :fire:", lc_mock_n), ""); lc_mock_n++; lc_mock_at = ui_t;
};
float(vector p, float x, string s, float on, float dot, float all) LcTabAt = {
	local float w, id; id = Do(LC_TAB, "", all); THead(); ttr = 0.06; w = TextW(s, 13);
	TextAt(V2(x, p_y + 15 - CapH(13) / 2), s, 13, (on || Hot(id)) ? C_WHITE : C_DIM); if (on) Fill(V2(x, p_y + 28), V2(w, 2), C_ACCENT, 1);
	if (dot) Disc(x + w + 8, p_y + 15 - CapH(13) / 2, 3.5, C_LOSS, 1);
	if (pl_us > 1) { Hit(id, V2(x - 8, p_y), V2(w + 24, 30)); Tip(id, "Your team's chat, or everyone's (TAB)"); }
	return x + w + (dot ? 11.5 : 0);
};
void(float clear, float e) LobbyChat = {
	local float h, x, y, w, i, pass, tot, k, nw, th, id, len, all, o; local vector p, c; local string s, t;
	if (lc_sess != ss_id) LcFresh(); if (e <= 0) return; if (mocked) LcMock();
	lc_drawn = ui_t; lc_on = 1; h = bound(140, PB - 14 - clear - 12, 230); p = V2(CW / 2 - 200, PB - 14 - h + 60 * (1 - e)); o = PushA(e); all = LcAll(); w = 372;
	Drop(p, V2(400, h), 18, 0.8); Box(p, V2(400, h), C_BOX); Hit(Do(A_NONE, "", 0), p, V2(400, h));
	PicT(p + V2(14, 7), V2(18, 16), "icon-feedback", C_FG2, 1); x = p_x + 42;
	if (pl_us < 2) LcTabAt(p, x, "ALL CHAT", 1, 0, 1); else { x = LcTabAt(p, x, "TEAM", !all, all && lc_un[1], 0) + 22; LcTabAt(p, x, "ALL", all, !all && lc_un[0], 1); }
	lc_un[!all] = 0; Fill(p + V2(14, 30), V2(w, 1), C_WHITE, 0.055);
	h -= 75; p_y += 31; tot = 0; x = p_x + 14; Clip(p, V2(400, h));
	for (pass = 0; pass < 2; pass++) {
		if (pass) y = p_y + max(0, h - tot - 8) - lc_sc + 4;
		for (i = 0; i < lc_n; i++) {
			if (lc_tm[i] == all) continue;
			s = strcat(lc_from[i], ":"); TBody(); ttr = 0.02; nw = TextW(s, 11.5) + 7; em_first = nw; th = EmPara('0 0 0', lc_text[i], 11.5, w - 40, 16, C_WHITE, 0) + 5;
			if (!pass) { tot += th; continue; }
			if (y + th > p_y && y < p_y + h) {
				k = lc_st[i]; t = k == 1 ? "..." : k == 3 ? "SLOW" : k == 4 ? "FAIL" : lc_when[i]; Label(V2(x, y + 8 - CapH(7.5) / 2), t, 7.5, 0.1, k > 2 ? C_LOSS : C_FAINT);
				c = lc_side[i] != (ss_team ? ss_team : 1) ? cs_them : cs_us; TBody(); ttr = 0.02; TextAt(V2(x + 40, y + 8 - CapH(11.5) / 2), s, 11.5, c);
				em_first = nw; EmPara(V2(x + 40, y + 8 - CapH(11.5) / 2), lc_text[i], 11.5, w - 40, 16, !k ? C_WHITE : k == 2 ? C_FG : C_DIM, 1);
			}
			y += th;
		}
		if (!pass) { k = lc_max; lc_max = max(0, tot + 8 - h); if (lc_foot || (lc_max != k && lc_to >= k - 4)) lc_to = lc_max; if (lc_foot == 2) lc_sc = lc_to; lc_foot = 0; lc_to = bound(0, lc_to, lc_max); lc_sc = Ease(lc_sc, lc_to, ui_dt, 14); }
	}
	em_first = 0; ClipEnd();
	if (tot == 0) { TBody(); ParaMid(p_x + 200, p_y + (h - 18) / 2, all ? "Say hi to everyone in the lobby." : "Only your team sees this.", 12.5, 340, 18, 3, C_DIM); }
	else if (lc_sc < lc_max - 1) { len = PushA(0.8); PicT(p + V2(0, h - 28), V2(400, 28), "shade-bottom", C_WHITE, 1); PopA(len); }
	p_y += h; fld_px = 11.5; fld_max = 200; Field("lobby", p + V2(14, 6), V2(w - 46, 32), all ? "Say something to everyone..." : "Say something to your team..."); fld_px = 0;
	len = strlen(Fld("lobby")); id = Do(LC_SEND, "", 0); c = V2(p_x + 14 + w - 40, p_y + 6); Nine(c, V2(40, 32), 8, "rr-white", len ? (Hot(id) ? C_HOT : C_ACCENT) : C_S3, 1); PicT(c + '12 8 0', '16 16 0', "icon-chevron", len ? C_WHITE : C_FAINT, 1); if (len) Hit(id, c, V2(40, 32));
	PopA(o);
};

// --- the veto

float ve_clock, ve_turn;
float() VeMine = { return ss_status == "banning" && ve_who && pl_n && ve_who == pl_id[0]; };
void(vector p, vector z, float i, float e) VetoCard = {
	local float can, hk, o, mine, no, k, w, bx, id, h, cy; local vector bez, c, ip, iz; local string s;
	can = (VeMine() && !ve_pick[i] && !ve_ban[i] && !ve_dec[i]); id = can ? Do(VE_GO, ve_map[i], i) : 0; hk = can ? HotK(id) : 0; mine = ss_team; no = 0; s = ""; c = C_FG2;
	for (k = 0; k < sr_n; k++) if (sr_map[k] == ve_map[i]) no = k + 1;
	bez = ve_ban[i] ? C_BEZELBAN : ve_pick[i] > 0 ? (ve_pick[i] != mine ? cs_them : cs_us) : ve_dec[i] ? C_ACCENT : Mix(C_BEZEL, C_BEZELHOT, hk);
	if (ve_ban[i]) { c = C_LOSS; s = ve_ban[i] == mine ? "BANNED BY YOU" : "BANNED"; }
	else if (ve_dec[i]) { c = C_ACCENT; s = no ? strcat("MAP ", ftos(no), "  -  DECIDER") : "DECIDER"; }
	else if (ve_pick[i]) { c = ve_pick[i] > 0 ? bez : C_FG; s = strcat("MAP ", ftos(no), "  -  ", ve_pick[i] == mine ? "YOUR PICK" : ve_pick[i] > 0 ? "THEIR PICK" : "PICKED"); }
	p_y += 26 * (1 - e); o = PushA(e); MapCard(p, z, ve_map[i], bez, 0.55 - 0.43 * ((ve_pick[i] || ve_dec[i]) ? 1 : hk), 0); ip = p + '9.5 9.5 0'; iz = z - '19 19 0'; bx = ip_x + iz_x - 12; cy = ip_y + iz_y / 2;
	if (can) { Button(id, V2(bx - 96, cy - 15), V2(96, 30), ve_isban ? BTN_DANGER : BTN_PRIMARY, ve_isban ? "BAN" : "PICK"); bx -= 96; }
	else if (s != "") {
		w = LabelW(s, 11, 0.25); h = CapH(11);
		if (ve_ban[i]) { bx -= w; Label(V2(bx, cy - h / 2), s, 11, 0.25, c); }
		else { bx -= w + 16; Nine(V2(bx, cy - h / 2 - 8), V2(w + 16, h + 16), h / 2 + 8, "rr-white", c, 1); Label(V2(bx + 8, cy - h / 2), s, 11, 0.25, C_WHITE); }
	}
	s = Fit(strtoupper(ve_map[i]), 22, bx - ip_x - 30); HeadIn(ip + V2(18, 0), V2(bx - ip_x - 30, iz_y), s, 22, LEFT, ve_ban[i] ? C_DIM : C_WHITE);
	if (ve_ban[i]) { Fill(V2(ip_x + 14, cy - 1), V2(HeadW(s, 22) + 8, 2), C_LOSS, 1); Nine(p, z, 16, "rr-white", C_BG, 110 / 255); }
	PopA(o);
};
string() VeSay = {
	local float i;
	if (alert != "" && ui_t - alert_t0 < 6) return strtoupper(alert);
	if (ss_status != "banning") return "THE MAPS ARE SET";
	if (VeMine()) return ve_isban ? "YOUR TURN  -  BAN A MAP" : "YOUR TURN  -  PICK A MAP";
	i = PlOf(ve_who); if (i >= 0) return strcat(pl_name[i], " IS ", ve_isban ? "BANNING" : "PICKING");
	return ve_isban ? "THE OTHER SIDE IS BANNING" : "THE OTHER SIDE IS PICKING";
};
void(float foot, float e) VetoStage = {      // in the vote's place
	local float tw, nw, gap, cols, rows, cw, ch, gh, gy, o, x, y, left, i, n; local string s;
	if (mocked && ss_status == "banning" && ve_who != 1 && ui_t - ve_mock_t > 3) { for (i = ve_n - 1; i >= 0 && (ve_pick[i] || ve_ban[i]); i--) {} VeMock(i); }
	left = (ss_status == "banning" && ve_t) ? ceil(max(0, ve_t - ui_t)) : 0; if (ve_turn != ve_t) { ve_turn = ve_t; ve_clock = 0; }
	if (left != ve_clock) { if (ve_clock && left >= 1 && left <= 5 && VeMine()) Sound("clock"); ve_clock = left; }
	THead(); ttr = 0.02; tw = TextW("MAP VETO", 50); nw = HeadW("00", 50) + 18; gap = (tw + nw) / 2 + 30; n = max(pl_us, pl_n - pl_us);
	cols = ve_n > 4 ? 2 : 1; rows = max(1, ceil(ve_n / cols)); cw = min(400, (RoomGridW() - (cols - 1) * 16) / cols); ch = min(76, (RoomBandMax(gap, foot) - (rows - 1) * 8) / rows); gh = rows * ch + (rows - 1) * 8;
	RoomLayout(max(gh, SideH(n)), gap, foot); gy = ro_gy + (ro_band - gh) / 2;
	RoomFrame(ro_by - 20 * (1 - e), gap, 0, e); RoomFrame(ro_byb + 20 * (1 - e), gap, 1, e); o = PushA(e);
	if (!left) nw = 0; x = CW / 2 - (tw + nw) / 2; y = ro_by - 17 - 20 * (1 - e) - CapH(50) / 2; THead(); ttr = 0.02; TextAt(V2(x, y), "MAP VETO", 50, C_WHITE); if (left) Head(V2(x + tw + 18, y), ftos(left), 50, left <= 5 ? C_LOSS : C_ACCENT);
	if (ro_said) { s = VeSay(); tf = F_DISP; ttr = 0.3; TextIn(V2(0, ro_byb + 9 + 20 * (1 - e)), V2(CW, 16), s, 16, CENTER, (alert != "" && ui_t - alert_t0 < 6) ? C_LOSS : VeMine() ? C_HOT : C_FG2); }
	RoomSide(0, 0, pl_us, e); RoomSide(1, pl_us, pl_n - pl_us, e); PopA(o);
	for (i = 0; i < ve_n; i++) VetoCard(V2(CW / 2 - (cols * cw + (cols - 1) * 16) / 2 + floor(i / rows) * (cw + 16), gy + Mod(i, rows) * (ch + 8)), V2(cw, ch), i, e);
};

// --- an arranged match's controls, along the room's top right

float(float right, float y, float id, float kind, string label) ArBtn = { local float w; w = max(170, LabelW(label, 14.1, 0.2) + 48); Button(id, V2(right - w, y), V2(w, 44), kind, label); return right - w; };
float() AlState = { if (al_on || (al_total && al_yes == al_total)) return 3; if (al_no) return 2; return al_by != "" ? 1 : 0; };      // 0 not raised, 1 waiting, 2 declined, 3 on
float(vector p, float h, string region, float px, vector c) ServerAt = {      // p: its left, its middle's height; its width
	local float w; w = Flag(p, h, SrvCC(region)); if (w) w += h * 0.5; THead(); TextAt(V2(p_x + w, p_y - CapH(px) / 2), CityOf(region), px, c); return w + TextW(CityOf(region), px);
};
float(string region, float h, float px) ServerW = { local float w; w = FlagW(SrvCC(region), h); if (w) w += h * 0.5; THead(); return w + TextW(CityOf(region), px); };
float(float dy, float e) ArControls = {      // where they start
	local float x, y, o, any; if (!ar_on || e <= 0) return CW - 110;
	x = CW - 110; y = BAR_H + 16 + dy; o = PushA(e); any = 0;
	if (SwapOpen()) { x = ArBtn(x, y, Do(AR_OPEN, "arserv", 0), BTN_MUTED, "CHANGE SERVER") - 12; any = 1; }
	if (al_offered) { x = ArBtn(x, y, Do(AR_OPEN, "arlag", 0), BTN_MUTED, "ANTILAG VOTE") - 12; any = 1; }
	PopA(o); return any ? x + 12 : CW - 110;
};
float(float y, string kicker, string say, string to, string off, string what) ArAsk = {      // a question to you; its foot
	local float th, h, id, x, by; local vector p;
	th = CapH(12) + 12 + ParaH(say, 19, 480, 25) + (to != "" ? 12 + CapH(26) : 0); h = 40 + th + 12 + 42; p = V2(CW - 110 - 520, y);
	Hit(Do(A_NONE, "", 0), p, V2(520, h)); Drop(p, V2(520, h), 18, 0.7); Nine(p, V2(520, h), 12, "rr-white", C_S2, 1); Nine(p, V2(520, h), 12, "rim-accent", C_WHITE, 0.55 + 0.45 * (0.5 + 0.5 * sin(ui_t * 4)));
	Label(p + '20 20 0', kicker, 12, 0.3, C_HOT); Para(p + V2(20, 32 + CapH(12)), say, 19, 480, 25, C_WHITE); if (to != "") ServerAt(p + V2(20, 20 + th - CapH(26) / 2), CapH(26) * 1.25, to, 26, C_WHITE);
	by = p_y + h - 62; x = p_x + 520 - 20 - 132;
	if (off != "") { LabelFit(V2(p_x + 20, by + 21 - CapH(12) / 2), off, 12, 0.3, 200, C_DIM); Nine(V2(x, by), V2(132, 42), RAD, "rr-white", C_S3, 0.6); LabelIn(V2(x, by), V2(132, 42), "ACCEPT", 13, 0.2, CENTER, C_FAINT); }
	else { id = Do(AR_ANS, what, 1); Button(id, V2(x, by), V2(132, 42), BTN_PRIMARY, "ACCEPT"); }
	id = Do(AR_ANS, what, 0); Button(id, V2(x - 144, by), V2(132, 42), BTN_MUTED, "DECLINE"); return y + h;
};
void(float dy, float e) ArAsks = {
	local float y, o, x, k, w, vw, p; local string s; local vector c;
	if (!ar_on || e <= 0) return; o = PushA(e); y = BAR_H + 16 + dy + 44 + 22; x = CW - 110; k = CapH(12) + 10 + CapH(30) / 2;
	if (ss_region != "") { w = LabelW("SERVER", 12, 0.3); Label(V2(x - w, y), "SERVER", 12, 0.3, C_DIM); vw = ServerW(ss_region, CapH(30) * 1.25, 30); ServerAt(V2(x - vw, y + k), CapH(30) * 1.25, ss_region, 30, C_WHITE); x -= max(w, vw) + 56; }
	if (al_offered) {
		p = AlState(); s = p == 3 ? "ON" : p == 2 ? "DECLINED" : p == 1 ? strcat(ftos(al_yes), " / ", ftos(al_total)) : "NOT PROPOSED"; c = p == 3 ? C_WIN : p == 2 ? C_LOSS : p ? C_WHITE : C_DIM;
		w = LabelW("ANTILAG", 12, 0.3); Label(V2(x - w, y), "ANTILAG", 12, 0.3, C_DIM); Head(V2(x - HeadW(s, 30), y + k - CapH(30) / 2), s, 30, c);
	}
	y += CapH(12) + 10 + CapH(30) + 24; p = SwPending();
	if (p >= 0 && sw_team[p] != ss_team && SwapOpen()) y = ArAsk(y, "SERVER SWAP", strcat(sw_by[p], " wants to move the match to"), sw_to[p], map_running ? "ONCE THIS MAP ENDS" : "", "sw") + 12;
	if (al_open && al_by != "" && !pl_al[0]) ArAsk(y, "ANTILAG BUILD", strcat(al_by, " proposed playing on the antilag build. Everyone has to accept."), "", "", "al");
	PopA(o);
};
void(float e) ArLeave = { local float o; if (!ar_on || e <= 0) return; o = PushA(e); ArBtn(CW - 110 + 40 * (1 - e), ro_row + 37 - 22, Do(AR_LEAVE, "", 0), BTN_DANGER, "LEAVE LOBBY"); PopA(o); };

// ANTILAG's dialog: a tally, a meter with a voter a segment, each side's voters
void(float cx, float cy, float v) AnsDot = {
	local float r, k; r = 14 * W; k = r * 0.42;
	if (!v) { Disc(cx, cy, r, C_S3, 1); Disc(cx, cy, r - 3 * W, C_S1, 1); return; }
	Disc(cx, cy, r, v > 0 ? C_WIN : C_LOSS, 1); if (v > 0) PicC(cx, cy, k * 2.4, k * 2.4, "icon-check", C_BG, 1); else Cross(cx, cy, k, 2.5 * W, C_BG, 1);
};
void(vector p, float w, float h, float side) AlPanel = {
	local float ours, i, y, n; local vector c; ours = side == (ss_team ? ss_team : 1); c = ours ? cs_us : cs_them; Nine(p, V2(w, h), 10 * W, "rr-white", C_S2, 1);
	THead(); TextAt(p + V2(18 * W, 26 * W - CapH(20 * W) / 2), Fit(ar_name[side] == "" ? strcat("TEAM ", ftos(side)) : strtoupper(ar_name[side]), 20 * W, w - 126 * W), 20 * W, c); LabelIn(p, V2(w - 18 * W, 52 * W), ours ? "YOUR SIDE" : "THEIR SIDE", 11 * W, 0.3, RIGHT, C_DIM);
	y = p_y + 52 * W; Fill(V2(p_x, y), V2(w, 1), C_WHITE, 0.055);
	for (i = 0; i < pl_n; i++) { if (pl_team[i] != side) continue; BodyIn(V2(p_x + 18 * W, y), V2(w, 42 * W), Fit(i ? pl_name[i] : strcat(pl_name[i], " (YOU)"), 18 * W, w - 76 * W), 18 * W, LEFT, pl_al[i] ? C_FG : C_FG2); AnsDot(p_x + w - 32 * W, y + 21 * W, pl_al[i]); y += 42 * W; }
};
void(float k) AlBox = {
	local float w, st, h, ph, n, i, j, x, mw, sw, side, cw, th, my; local string l1, l2, s; local vector p;
	w = 800 * W; st = AlState(); my = pl_al[0]; l1 = "Play this match on the antilag build. Everyone in the lobby has to accept: if anyone declines or doesn't answer, it runs standard."; l2 = "";
	if (!al_open) l2 = "The first map has started: this is settled for the rest of the series."; else if (ss_status == "active") l2 = "The server is already up: if everyone accepts it restarts on the antilag build and you all reconnect. Open until the first map starts.";
	th = CapH(64 * W) + 14 * W + CapH(11 * W); n = max(pl_us, pl_n - pl_us); ph = 70 * W + n * 42 * W; h = th + 42 * W + ph + ParaH(l1, 16 * W, w, 23 * W) + 10 * W + (l2 != "" ? ParaH(l2, 16 * W, w, 23 * W) + 10 * W : 0);
	if (al_open) { DlgBtn(Do(AR_ANS, "al", 1), BTN_PRIMARY, my > 0 ? "ACCEPTED" : al_by != "" ? "ACCEPT" : "PROPOSE"); DlgBtn(Do(AR_ANS, "al", 0), BTN_MUTED, my < 0 ? "DECLINED" : "DECLINE"); }
	i = al_total - al_yes - al_no; DialogBegin(w, h, "ANTILAG BUILD", st == 3 ? "ACCEPTED BY EVERYONE" : st == 2 ? "DECLINED: IT RUNS STANDARD" : st == 1 ? strcat("WAITING ON ", ftos(i), i == 1 ? " PLAYER" : " PLAYERS") : "NOT PROPOSED YET", C_ACCENT, k); p = dg_p;
	s = strcat(" / ", ftos(al_total)); THead(); TextAt(p, ftos(al_yes), 64 * W, C_WHITE); x = p_x + TextW(ftos(al_yes), 64 * W); TextAt(V2(x, p_y), s, 64 * W, C_DIM); x += TextW(s, 64 * W) + 28 * W; j = p_y + CapH(64 * W) + 14 * W; Label(V2(p_x, j), "ACCEPTED", 11 * W, 0.3, C_DIM);
	mw = p_x + w - x; sw = al_total ? (mw - (al_total - 1) * 4 * W) / al_total : mw; n = 0;
	for (side = 0; side < 2; side++) for (i = 0; i < pl_n && n < al_total; i++) if ((i < pl_us) == !side) { Nine(V2(x + n * (sw + 4 * W), p_y + CapH(64 * W) / 2 - 6 * W), V2(sw, 12 * W), 6 * W, "rr-white", pl_al[i] > 0 ? C_WIN : pl_al[i] ? C_LOSS : C_S3, 1); n++; }
	if (al_by != "") Label(V2(x, j), strcat("RAISED BY ", strtoupper(al_by)), 11 * W, 0.3, C_DIM); LabelR(p_x + w, j, "EVERYONE HAS TO ACCEPT", 11 * W, 0.3, C_DIM);
	p_y += th + 24 * W; cw = (w - 20 * W) / 2; AlPanel(p, cw, ph, ss_team ? ss_team : 1); AlPanel(p + V2(cw + 20 * W, 0), cw, ph, ss_team == 2 ? 1 : 2);
	p_y += ph + 18 * W; p_y += Para(p, l1, 16 * W, w, 23 * W, C_FG2) + 10 * W; if (l2 != "") Para(p, l2, 16 * W, w, 23 * W, C_FG2); DialogEnd();
};
// SERVER's: where it's played, a swap proposed or answered, the ones before
void(float k) ServBox = {
	local float w, h, p, i, n, x, rows, cw, hn, id, pass, lh, top; local string s, cont, l; local vector q;
	w = 800 * W; p = SwPending(); cont = ""; n = 0; for (i = 0; i < wh_n; i++) if (wh_region[i] == ss_region) cont = wh_cont[i]; for (i = 0; i < wh_n; i++) if (wh_up[i] && wh_cont[i] == cont && wh_region[i] != ss_region) n++;
	if (p >= 0) { l = CityOf(sw_to[p]); s = sw_team[p] == ss_team ? strcat("Move to ", l, ": suggested by your side, waiting on the other team.") : strcat(sw_by[p], " suggests ", l, map_running ? ". A map is being played: you can accept once it ends." : ". Accepting moves the match as soon as the new server is up."); }
	else s = n ? "Suggest a server. The other team has to accept before anything moves." : "No other server on this continent is up right now.";
	top = 24 * W + CapH(20 * W) + 20 * W; lh = ParaH(s, 16 * W, w, 23 * W) + 10 * W; hn = 0; for (i = 0; i < sw_n && hn < 3; i++) if (sw_st[i] != "pending") hn++;
	if (p >= 0 && sw_team[p] != ss_team) { if (!map_running) DlgBtn(Do(AR_ANS, "sw", 1), BTN_PRIMARY, "ACCEPT"); DlgBtn(Do(AR_ANS, "sw", 0), BTN_MUTED, "DECLINE"); } else if (p >= 0) DlgBtn(Do(AR_ANS, "sw", 0), BTN_MUTED, "WITHDRAW");
	for (pass = 0; pass < 2; pass++) {
		if (pass) { DialogBegin(w, h, "SERVER", "SWAP THE SERVER", C_ACCENT, k); q = dg_p; Label(q, "PLAYING ON", 11 * W, 0.3, C_DIM); ServerAt(q + V2(0, 24 * W + CapH(20 * W) / 2), CapH(20 * W) * 1.25, ss_region, 20 * W, C_WHITE); Para(q + V2(0, top), s, 16 * W, w, 23 * W, C_FG2); }
		x = 0; rows = 0;
		if (p < 0 && n) for (i = 0; i < wh_n; i++) {
			if (!wh_up[i] || wh_cont[i] != cont || wh_region[i] == ss_region) continue;
			cw = ServerW(wh_region[i], CapH(13 * W) * 1.25, 13 * W) + 34 * W; if (x + cw > w) { x = 0; rows++; }
			if (pass) { id = Do(AR_MOVE, wh_region[i], 0); Button(id, dg_p + V2(x, top + lh + rows * 48 * W), V2(cw, 40 * W), BTN_MUTED, ""); ServerAt(dg_p + V2(x + 17 * W, top + lh + rows * 48 * W + 20 * W), CapH(13 * W) * 1.25, wh_region[i], 13 * W, C_FG); }
			x += cw + 8 * W;
		}
		rows = (p < 0 && n) ? (rows + 1) * 48 * W + 2 * W : 0; h = top + lh + rows + (hn ? 34 * W + hn * 42 * W : 0);
	}
	if (hn) { q = dg_p + V2(0, top + lh + rows + 10 * W); Label(q, "BEFORE", 11 * W, 0.3, C_DIM); q_y += 24 * W; TBody(); for (i = 0; i < sw_n && hn > 0; i++) { if (sw_st[i] == "pending") continue; TextAt(q, Fit(strcat(CityOf(sw_from[i]), " to ", CityOf(sw_to[i]), strcat("  -  ", sw_st[i] == "failed" ? "couldn't move" : sw_st[i], " by ", sw_by[i])), 16 * W, w), 16 * W, C_FG2); q_y += 42 * W; hn--; } }
	DialogEnd();
};

// --- the game's controls: what KTX lets you do in it

string on_name[32], on_was; float on_st[32], on_n, sv_at;      // who's on the server: asked of the client, or from its module (csqc/match.qc) by an ezQuake that doesn't tell a menu
string() WhoAsk = {
	local string s, n, k; local float i; if (!checkbuiltin(getplayerkeyvalue)) return cvar_string("qwl_who"); s = ""; if (clientstate() != 2) return s;
	for (i = 0; i < 32; i++) { n = getplayerkeyvalue(i, "name"); if (n == "") continue; k = stof(getplayerkeyvalue(i, "spectator")) ? "2" : stof(getplayerkeyvalue(i, "voipspeaking")) ? "1" : "0"; s = strcat(s, k, n, "\\"); }
	return s;
};
void() WhoRead = {
	local string s, n; local float i, a, l; s = WhoAsk(); if (s == on_was) return; on_was = s; on_n = 0; l = strlen(s);
	for (i = 0, a = 0; i < l && on_n < 32; i++) if (str2chr(s, i) == 92) { n = substring(s, a, i - a); on_st[on_n] = stof(substring(n, 0, 1)); on_name[on_n] = Strip(substring(n, 1, 64)); on_n++; a = i + 1; }
};
string() SvStatus = { return clientstate() == 2 ? SvKey("status") : ""; };
string() SvPhase = { if (ui_t >= sv_at) { sv_at = ui_t + 0.25; localcmd("set qwl_phase $matchstatus\n"); } return cvar_string("qwl_phase"); };      // standby, normal (played)
float rc_ready, rc_paused, rc_was, rc_mock;
float() GamePhase = {      // 0 not on it, 1 warmup, 2 countdown, 3 live
	local string s; if (rc_mock) return rc_mock; if (mocked || q_state != Q_INGAME || !OnServer()) return 0;
	s = SvStatus(); if (s != "") return s == "Countdown" ? 2 : strstrofs(s, "min left") >= 0 ? 3 : 1;      // (the server's word, else the client's)
	return SvPhase() == "normal" ? 3 : 1;
};
float() MinsLeft = { return rc_mock ? 7 : stof(SvStatus()); };
float() Playing = { local float i, n; WhoRead(); if (!on_n) return 99; n = 0; for (i = 0; i < on_n; i++) n += on_st[i] != 2; return n; };      // (99: not known)
string rb_lab[3], rb_cmd[3], rb_tip[3]; float rb_kind[3], rb_n;
void(string l, string cmd, string tip, float kind) RcAdd = { rb_lab[rb_n] = l; rb_cmd[rb_n] = cmd; rb_tip[rb_n] = tip; rb_kind[rb_n] = kind; rb_n++; };
void(float e, float left, float right) RoomControls = {
	local float ph, back, bw, sw, w, i, x, minw, o, id, pass; local string st, say; local vector c, p;
	ph = GamePhase(); rb_n = 0; c = C_ACCENT; st = ""; say = ""; if (ph != rc_was) { rc_was = ph; rc_ready = 0; rc_paused = 0; } if (rc_paused && ui_t - rc_paused > 120) rc_paused = 0;
	if (ph == 1) { st = "WARMUP"; say = rc_ready ? "You're ready: waiting for the rest" : "Ready up when you're set"; if (rc_ready) RcAdd("NOT READY", "break", "", BTN_MUTED); else RcAdd("READY", "ready", "", BTN_PRIMARY); }
	else if (ph == 2) { st = "STARTING"; say = "The match is about to begin"; }
	else if (ph == 3 && !rc_mock && Playing() < pl_n) { st = "PLAYER MISSING"; say = "Wait for them, play on, or call it off"; c = C_LOSS; RcAdd("PROCEED", "proceed", "Vote to play on short-handed", BTN_MUTED); RcAdd("+2 MIN", "extend", "Give the missing player two more minutes", BTN_MUTED); RcAdd("ABORT", "abort", "Call the match off: no result (early in the timeout only)", BTN_DANGER); }
	else if (ph == 3 && rc_paused) { st = "PAUSED"; say = "It resumes by itself after 2 min"; c = C_GOLD; RcAdd("UNPAUSE", "pause", "The game resumes 3 s after", BTN_PRIMARY); RcAdd("+2 MIN", "extend", "Keep it paused two more minutes", BTN_MUTED); }
	else if (ph == 3) { st = "LIVE"; say = "3 pauses a team, 2 min each"; c = C_WIN; RcAdd("PAUSE", "pause", "Pause the game for everyone (one of your team's 3)", BTN_MUTED); }
	back = ((rc_mock && ss_custom) || (ss_custom && q_state == Q_INGAME && cu_id == ss_custom && !cu_open && JF(cu_l, "is_captain"))); if ((!ph && !back) || e <= 0) return; if (st == "") { st = "CUSTOM GAME"; say = "End the round for everyone"; }
	minw = 112;
	for (pass = 0; pass < 2; pass++) { bw = back ? max(minw, LabelW("BACK TO LOBBY", 12.8, 0.2) + 40) + 10 : 0; for (i = 0; i < rb_n; i++) bw += max(minw, LabelW(rb_lab[i], 12.8, 0.2) + 40) + 10; bw -= 10; if (28 + bw <= right - left - 40) pass = 2; else minw = 0; }
	if (28 + bw > right - left - 40) return;
	TBody(); sw = TextW(say, 13); sw = min(330, max(sw, LabelW(st, 10, 0.3))); sw = min(sw, right - left - 40 - 48 - bw); if (sw < 120) sw = 0; w = 28 + max(0, bw) + (sw ? sw + 20 : 0); p = V2(right - w + 40 * (1 - e), BAR_H + 76); o = PushA(e);
	Drop(p, V2(w, 64), 18, 0.7); Box(p, V2(w, 64), C_BOX); if (sw) { i = (64 - CapH(10) - 8 - CapH(13)) / 2; LabelFit(p + V2(14, i), st, 10, 0.3, sw, c); TBody(); TextAt(p + V2(14, i + CapH(10) + 8), Fit(say, 13, sw), 13, C_FG2); }
	x = p_x + w - 14;
	if (back) { bw = max(minw, LabelW("BACK TO LOBBY", 12.8, 0.2) + 40); x -= bw; id = Do(RC_LOBBY, "", 0); Button(id, V2(x, p_y + 12), V2(bw, 40), BTN_DANGER, "BACK TO LOBBY"); Tip(id, "Shut the server down and take everyone back to the Custom game's lobby"); x -= 10; }
	for (i = rb_n - 1; i >= 0; i--) { bw = max(minw, LabelW(rb_lab[i], 12.8, 0.2) + 40); x -= bw; id = Do(RC_CMD, rb_cmd[i], i); Button(id, V2(x, p_y + 12), V2(bw, 40), rb_kind[i], rb_lab[i]); if (rb_tip[i] != "") Tip(id, rb_tip[i]); x -= 10; }
	PopA(o);
};
void(float k) BackBox = {
	local string s; s = "The match stops for everyone and you all go back to the lobby."; DlgBtn(Do(RC_YES, "", 0), BTN_DANGER, "BACK TO LOBBY"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "CANCEL");
	DialogBegin(500, ParaH(s, 17, 500, 24), "CUSTOM GAME", "BACK TO THE LOBBY?", C_LOSS, k); Para(dg_p, s, 17, 500, 24, C_FG2); DialogEnd();
};

// --- presses and keys

float(float k, string s, float f) RoomPress = {
	local float p;
	if (k < RO_CHANGE || k > AR_OPEN) return 0;
	if (k == RO_CHANGE) { ro_open = !ro_open; Sound("tick"); }
	else if (k == RO_BACK) ro_open = 0;
	else if (k == RO_PICK) { ro_open = 0; if (s != rt_mine) { rt_mine = s; if (!mocked) { RouteTake(); Act(SessionPath("route"), strcat("{\"route\":\"", Esc(s), "\"}")); } } Sound("confirm"); }
	else if (k == LC_TAB) LcTab(f);
	else if (k == LC_SEND) LcSay();
	else if (k == VE_GO) { if (VeMine()) { Sound(ve_isban ? "back" : "confirm"); if (mocked) VeMock(f); else Act(SessionPath("veto"), strcat("{\"map\":\"", s, "\"}")); } }
	else if (k == AR_OPEN) OverSet(s);
	else if (k == AR_LEAVE) { Sound("back"); if (over != "") OverSet(""); if (mocked) SetState(Q_IDLE); else { Act(SessionPath("leave"), "null"); done_id = 0; } }
	else if (k == AR_ANS) {
		p = SwPending(); Sound(f ? "confirm" : "back");
		if (s == "al") { if (mocked) { pl_al[0] = f ? 1 : -1; AlMock(); } else if (al_open) Act(SessionPath("antilag-vote"), f ? "{\"accept\":true}" : "{\"accept\":false}"); }
		else if (p >= 0) { if (mocked) SwMock("", f); else Act(SessionPath(strcat("swap/", ftos(sw_id[p]), (f && sw_team[p] != ss_team) ? "/accept" : "/decline")), "null"); }
		if (over == "arlag" || over == "arserv") OverSet("");
	}
	else if (k == AR_MOVE) { if (mocked) SwMock(s, 0); else Act(SessionPath("swap/propose"), strcat("{\"to_region\":\"", Esc(s), "\"}")); OverSet(""); Sound("confirm"); }
	else if (k == RC_CMD) { if (!mocked) localcmd(strcat("cmd ", s, "\n")); if (s == "ready") rc_ready = 1; else if (s == "break") rc_ready = 0; else if (s == "pause") rc_paused = rc_paused ? 0 : ui_t; else if (s == "extend" && rc_paused) rc_paused = ui_t; Sound("confirm"); }
	else if (k == RC_LOBBY) OverSet("cuback");
	else if (k == RC_YES) { OverSet(""); Sound("confirm"); if (mocked) SetState(Q_IDLE); else Send("POST", strcat("/api/custom/", ftos(ss_custom), "/abort"), "null", "/api/custom", ""); }
	return 1;
};
float(float key, float chr) RoomKey = {      // 1: it took it
	if (q_state != Q_LOBBY && q_state != Q_INGAME) { if (fld_on == "lobby") FldFocus(""); return 0; }
	if (over != "") { if (key == 27 && fld_on == "" && (over == "arlag" || over == "arserv" || over == "cuback" || q_state == Q_LOBBY)) { OverSet(""); return 1; } return 0; }
	if (q_state != Q_LOBBY || !lc_on) return 0;
	if (ro_open && key == 27) { ro_open = 0; return 1; }
	if (key == 515 || key == 516) { lc_to = bound(0, lc_to + (key == 515 ? -60 : 60), lc_max); return 1; }
	if (fld_on == "lobby") { if (key == 13 || key == 172) { LcSay(); return 1; } if (key == 9) { LcTab(!lc_all); return 1; } return 0; }
	if (key == 13 || key == 172) { FldFocus("lobby"); return 1; }
	return 0;
};
