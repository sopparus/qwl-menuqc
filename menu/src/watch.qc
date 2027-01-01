// Someone else's match on its QTV stream (WATCH): as its maps end, its board with the winner named, the series' score, SWITCHING MAP
// and the next map's way in; the series over, who won, its last board, its play of the game, its report. After the client's
// match/qwl_match_watch.c. When a map ends is read off the stream's own clock ("7 min left", then not): the feed's ahead of it.

float  wt_live, wt_seen, wt_t0, wt_look, wt_gen, wt_won, wt_heard, wt_real, wt_repat;      // wt_ph: 0 the game, 1 a map's views, 2 the winner, 3 the last board, 4 its play, then its report
string wt_map;
void() WtStop = { if (!wt_on) return; wt_on = 0; wt_ph = 0; pl_n = 0; sr_n = 0; ss_mode = 0; ig_t0 = 0; ar_on = 0; SideColours(); };
void(float g) WtTake = {      // the match as the feed has it
	local float a, i, k, n; local string s;
	ss_mode = ModeOf(JS(g, "mode")); ss_qp = JF(g, "quick_play"); ss_bestof = bound(1, JF(g, "bestof"), SERIES); ar_on = 0; SidesFrom(g); pl_n = 0;
	for (k = 1; k <= 2; k++) {
		a = J(g, k == 1 ? "team1" : "team2"); n = JLen(a);
		for (i = 0; i < n && pl_n < 16; i++) { pl_name[pl_n] = JS(JAt(a, i), "username"); pl_cell[pl_n] = AvatarCell(JS(JAt(a, i), "avatar_id")); pl_elo[pl_n] = JF(JAt(a, i), "elo"); pl_n++; }
		if (k == 1) pl_us = pl_n;
		s = sd_clans ? (sd_name[k] == "" ? sd_tag[k] : sd_name[k]) : (pl_n == 2 && pl_us <= 1 && n == 1) ? pl_name[k == 1 ? 0 : pl_us] : k == 1 ? "RED" : "BLUE"; wt_side[k] = s;
	}
	sc_clans = sd_clans; for (k = 1; k <= 2; k++) { sc_top[k] = sd_top[k]; sc_bot[k] = sd_bot[k]; sc_nm[k] = sd_name[k] == "" ? sd_tag[k] : sd_name[k]; sc_tag[k] = ""; } SideColours();
	a = J(g, "maps"); sr_n = min(JLen(a), SERIES);
	for (i = 0; i < sr_n; i++) { n = JAt(a, i); sr_map[i] = JS(n, "map"); sr_mid[i] = JF(n, "match_id"); sr_ff[i] = JF(n, "forfeit"); if (i < ig_map || !wt_ph) { sr_win[i] = JF(n, "winner_team"); sr_fus[i] = JF(n, "result_t1_frags"); sr_fthem[i] = JF(n, "result_t2_frags"); } }
};
void(float g) WtFrags; float() WtOver;
void() WtLook = {      // the feed again, and its match in it
	local float slot, a, i;
	slot = Get("/api/active-games", 5); if (!D(slot) || doc_got[slot] == wt_gen) return; wt_gen = doc_got[slot]; a = J(D(slot), "items");
	for (i = 0; i < JLen(a); i++) if (JF(JAt(a, i), "id") == wt_id) { WtTake(JAt(a, i)); WtFrags(JAt(a, i)); return; }
};
void() WtSum = { local float i, a, b; a = 0; b = 0; for (i = 0; i < pl_n; i++) if (i < pl_us) a += wt_fr[i]; else b += wt_fr[i]; sr_fus[ig_map] = a; sr_fthem[ig_map] = b; sr_win[ig_map] = a > b ? 1 : b > a ? 2 : 0; };
void(float g) WtFrags = {      // the points as the feed has them, a few seconds behind; the played map's own once it's in
	local float a, i, k, n, v, m; k = 0; m = wt_ph ? J(JAt(J(g, "maps"), ig_map), "player_frags") : 0;
	for (i = 1; i <= 2; i++) { a = J(g, i == 1 ? "team1" : "team2"); for (n = 0; n < JLen(a) && k < pl_n; n++) { v = J(m, ftos(JF(JAt(a, n), "user_id"))); if (v) wt_fr[k] = json_get_float(v); else if (!wt_ph && !Nil(J(JAt(a, n), "frags"))) wt_fr[k] = JF(JAt(a, n), "frags"); k++; } }
	if (wt_ph && JLen(m)) { WtSum(); if (wt_ph > 1) { WtOver(); wt_won = sr_us > sr_them ? 1 : sr_them > sr_us ? 2 : 0; } }      // (the word on who won goes by them too)
};
float() WtOver = { local float i, a, b; a = 0; b = 0; for (i = 0; i < sr_n; i++) { a += sr_win[i] == 1; b += sr_win[i] == 2; } sr_us = a; sr_them = b; return max(a, b) * 2 > ss_bestof || ig_map >= ss_bestof - 1; };
void() WtMapEnd = {
	local float i;
	for (i = 0; i < sr_n - 1 && sr_map[i] != wt_map; i++) {} for (; i < sr_n - 1 && sr_win[i] && sr_map[i + 1] == wt_map; i++) {}
	ig_map = i; WtSum(); sb_map = ""; wt_ph = (WtOver() || SvKey("qwl_epilogue") != "") ? 2 : 1; wt_at = ui_t; wt_heard = 0; md_said = 0; md_up = 0; wt_won = sr_us > sr_them ? 1 : sr_them > sr_us ? 2 : 0;
	if (wt_ph == 1) ig_t0 = ui_t; else { Stale("/api/matches"); wt_repat = 0; }
};
void(float id) WtStart = { WtStop(); if (q_state >= Q_FOUND && q_state <= Q_INGAME && !mocked) return; wt_on = 1; wt_id = id; wt_ph = 0; wt_live = 0; wt_seen = 0; wt_t0 = ui_t; wt_gen = -1; wt_map = ""; ig_t0 = 0; in_was = ""; wt_real = 1; };
void(string stream) WtStream = {      // WATCH pressed: which match that is
	local float a, i;
	a = J(D(Get("/api/active-games", 15)), "items"); for (i = 0; i < JLen(a); i++) if (StreamOf(JAt(a, i)) == stream) { WtStart(JF(JAt(a, i), "id")); return; }
};
float() WtReport = {      // the series' report, once it's in: the newest that holds its first map's, or its first player's on this map
	local float slot, a, i, k, m;
	slot = Get("/api/matches?limit=20", 4); a = J(D(slot), "items");
	for (i = 0; i < JLen(a); i++) { m = J(J(JAt(a, i), "series"), "maps"); for (k = 0; k < JLen(m); k++) if (sr_mid[0] && JF(JAt(m, k), "match_id") == sr_mid[0]) return JF(JAt(a, i), "id"); if (sr_mid[0] && JF(JAt(a, i), "id") == sr_mid[0]) return sr_mid[0]; }
	return 0;
};
void() WtDone = { local float id; id = WtReport(); if (!id) id = sr_mid[0]; WtStop(); if (clientstate() == 2 || isdemo()) localcmd("disconnect\n"); MenuShow(1); if (id) Go(SCR_MATCH, ftos(id)); };
void() WatchTick = {
	local float live; local string m;
	if (!wt_on) return;
	if (q_state >= Q_FOUND && q_state <= Q_LOBBY && !mocked) { WtStop(); return; }      // (a match of your own's what's next)
	if (mocked) { if (wt_ph == 2 && ui_t - wt_at > 6) { wt_ph = 3; wt_at = ui_t; af_skip = 0; } if (wt_ph == 3 && ui_t - wt_at > 8 && !af_skip) af_skip = ui_t; if (wt_ph == 3 && af_skip && ui_t - af_skip > 0.4) WtStop(); return; }
	if (wt_ph < 2) {
		if (clientstate() == 2) wt_seen = 1; else if (wt_seen) { WtStop(); return; } else if (ui_t - wt_t0 > 40) { WtStop(); return; }
		if (clientstate() != 2) return; WtLook(); m = cvar_string("mapname"); if (m != wt_map) { if (wt_ph == 1 && wt_map != "" && ui_t - wt_at > 1) { wt_ph = 0; wt_live = 0; } wt_map = m; }
		if (ui_t < wt_look) return; wt_look = ui_t + 0.25; live = (SvPhase() == "normal" && SvKey("qwl_epilogue") == "");      // (KTX's epilogue, its last map over: by it the series is, whatever the feed last said)
	
		if (live && !wt_ph) { if (!wt_live) wt_live = ui_t; } else if (wt_live && !live && !wt_ph) { if (ui_t - wt_live < 30) { wt_live = 0; return; } wt_live = 0; WtMapEnd(); }
		return;
	}
	if (wt_ph == 2 && ui_t - wt_at > 6) { wt_ph = 3; wt_at = ui_t; af_skip = 0; if (!menu_open) MenuShow(1); return; }
	if (wt_ph == 3) {
		if (ui_t > wt_repat) { wt_repat = ui_t + 3; WtReport(); }
		if (!af_skip && ui_t - wt_at >= 8 && !(((pg_st == PG_ASK && !pg_fail) || pg_st == PG_FETCH) && ui_t - wt_at < PG_WAIT - 6)) af_skip = ui_t;
		if (af_skip && ui_t - af_skip >= 0.4) { if (pg_st == PG_READY && !pg_seen) { wt_ph = 4; PotgPlay(); } else WtDone(); }
	}
	else if (wt_ph == 4 && !pg_play) WtDone();
};
void(float e) WtTag = { local float o; o = PushA(e); Label('40 30 0', "SPECTATING  -  QTV", 12, 0.35, C_FG2); PopA(o); };
void(float t) WtSting = {
	local vector c;
	c = wt_won ? C_WIN : C_FG; Fill('0 0 0', V2(CW, CH), C_BLACK, 0.5 * OutCubic(Clamp01(t / 0.5))); if (t > 0.35 && !wt_heard) { wt_heard = 1; if (wt_won) Sound("victory"); Sound("sting_bass"); }
	Sting(1, wt_won ? strcat(SideNm(wt_won), " ") : "", wt_won ? "WINS" : strcat("DRAW  ", ftos(sr_us), " - ", ftos(sr_them)), c, t - 0.35);
	WtTag(Arrive(t, 0, 0.4)); if (t > 5.6) Fill('0 0 0', V2(CW, CH), C_BLACK, min(1, (t - 5.6) / 0.4)); EndTab();
};
void(float m) WtShot = { Fill('0 0 0', V2(CW, CH), C_BLACK, 1); CoverPic('0 0 0', V2(CW, CH), HasShot(sr_map[m]) ? Shot(sr_map[m]) : "mapshot/_none", 16 / 9, 0); Fill('0 0 0', V2(CW, CH), C_BLACK, 0.62); };
float() WatchDraw = {      // 1: it has the screen
	local float t;
	if (!wt_on || !wt_ph) return 0; t = ui_t - wt_at;
	if (wt_ph == 1) { MapDone(); if (!ig_t0) wt_ph = 0; else if (t < MD_NEXT) WtTag(Arrive(t, 0, 0.4)); return 1; }
	if (wt_ph == 2) { if (mocked || menu_open) WtShot(ig_map); WtSting(t); return 1; }
	Hit(H_BACK, '0 0 0', V2(CW, CH)); EndBoard(ig_map, t); return 1;
};
float(float key) WatchKey = { if (!wt_on || wt_ph < 2 || wt_ph == 4) return 0; if (key != K_ESC && (wt_ph == 2 || (key != K_ENTER && key != K_SPACE && key != K_MOUSE1))) return 1; if (wt_ph == 2) wt_at = min(wt_at, ui_t - 6); else if (!af_skip) af_skip = ui_t; return 1; };
void(float over_, float next) WtMock = {      // Player 1-8, a best of three
	local float i; wt_on = 1; wt_ph = over_ ? 2 : 1; wt_at = ui_t; wt_heard = 0; ss_mode = 3; ss_qp = 0; ss_bestof = 3; ar_on = 0; pl_n = 8; pl_us = 4; sc_clans = cvar("qwl_mock_clan") > 0; wt_side[1] = sc_clans ? "Black Book" : "RED"; wt_side[2] = sc_clans ? "Slackers" : "BLUE"; if (sc_clans) { sc_nm[1] = wt_side[1]; sc_top[1] = 4; sc_bot[1] = 12; sc_nm[2] = wt_side[2]; sc_top[2] = 13; sc_bot[2] = 3; } SideColours(); sb_map = "";
	for (i = 0; i < 8; i++) { pl_name[i] = strcat("Player ", ftos(i + 1)); wt_fr[i] = stof(Part(over_ ? "58|51|44|39|47|40|33|28" : "61|55|50|46|41|40|35|32", i)); }
	sr_n = 3; sr_map[0] = "dm3"; sr_map[1] = "e1m2"; sr_map[2] = "dm2"; sr_win[0] = 1; sr_fus[0] = 212; sr_fthem[0] = 148; sr_win[1] = over_; sr_fus[1] = 192; sr_fthem[1] = 148; sr_win[2] = 0; for (i = 0; i < 3; i++) sr_mid[i] = 0;
	ss_report = 0; ig_map = over_; sr_us = 1 + over_; sr_them = 0; wt_won = 1; md_said = 0; md_up = 0; if (!over_) ig_t0 = ui_t; if (next) { in_map = "e1m2"; IntroStart(2); in_no = 1; }
};
