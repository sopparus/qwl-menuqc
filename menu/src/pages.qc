// Which page is up: its tabs, its drawing, what's pressed on it; the answers handed to who asked.

string() TabIcons = { return scr == SCR_SHOP ? "icon-shop-featured|icon-shop-covers|icon-shop-frames|icon-shop-avatars|icon-shop-legacy" : ""; };
float(float i) TabBadge = { return (scr == SCR_PROFILE && i == PF_CLIPS) ? pf_clips : (scr == SCR_MATCH && Part(MatchTabs(), i) == "COMMENTS") ? mr_said : 0; };
string() TopTabs = {      // a place stepped into: its tabs take the bar over
	if (scr == SCR_LADDER) return "1ON1|AIM|2ON2|4ON4|4ON4 X";
	if (scr == SCR_PROFILE) return ProfileTabs();
	if (scr == SCR_MATCH) return MatchTabs();
	if (scr == SCR_CLAN) return ClanTabs();
	if (scr == SCR_EVENT) return EventTabs();
	if (scr == SCR_SETTINGS) return SettingsTabs();
	if (scr == SCR_SETUP) return SetupTabs();
	return "";
};
string() SubTabs = {      // a main page's views, on the band under the bar
	if (scr == SCR_RECENT) return "ALL MODES|1ON1|AIM|2ON2|4ON4|4ON4 X";
	if (scr == SCR_SCHEDULE) return "ALL|TOURNAMENTS|PRACTICE";
	if (scr == SCR_SHOP) return "STORE|COVERS|FRAMES|AVATARS|LEGACY";
	if (scr == SCR_CLANS) return "4ON4|2ON2";
	if (scr == SCR_TOURN) return "UPCOMING & LIVE|COMPLETED";
	if (scr == SCR_CLIPS) return "ALL MODES|1ON1|AIM|2ON2|4ON4|4ON4 X";
	if (scr == SCR_PROFILE) return ProfileSubs();
	if (scr == SCR_EVENT) return EventSubs();
	if (scr == SCR_SETTINGS) return SettingsSubs();
	if (scr == SCR_SETUP) return SetupSubs();
	return "";
};
void() PageDraw = {
	if (scr == SCR_HOME) HomePage();
	else if (scr == SCR_LADDER) LadderPage();
	else if (scr == SCR_SHOP) ShopPage();
	else if (scr == SCR_CLANS) ClansPage();
	else if (scr == SCR_TOURN || scr == SCR_EVENT) TourSwitch();
	else if (scr == SCR_ACTIVE) ActivePage();
	else if (scr == SCR_RECENT) RecentPage();
	else if (scr == SCR_SCHEDULE) SchedulePage();
	else if (scr == SCR_CLIPS) ClipsPage();
	else if (scr == SCR_PROFILE) ProfilePage();
	else if (scr == SCR_MATCH) MatchPage();
	else if (scr == SCR_CLAN) ClanPage();
	else if (scr == SCR_CUSTOM) CustomPage();
	else if (scr == SCR_SETUP) SetupPage();
	else SettingsPage();
};
// Ahead of time, as the client has it: every tab's answer once you're in, one after the other while nothing else is on its way; and what the
// pointer rests on before it's pressed, a tab, a player, a tournament.
string(float s) TabPath = {
	if (s == SCR_LADDER) return LadderPath(); if (s == SCR_CLANS) return ClansPath(); if (s == SCR_CLIPS) return ClipsPath(); if (s == SCR_RECENT) return RecentPath();
	return s == SCR_TOURN ? "/api/tournaments?limit=100&offset=0" : s == SCR_SCHEDULE ? "/api/upcoming" : s == SCR_ACTIVE ? "/api/active-games" : "";
};
string(string who) StatsPath = { return who == "" ? "" : strcat("/api/user/", uri_escape(who), "/stats?region=eu"); };
float ah_i, ah_hot; var float ah_at = -1;
void() Ahead = {
	local float i, k, f; local string s;
	if (me_state != 1 || scr == SCR_SIGNIN || mocked) return;
	if (ah_i < 7) {
		for (i = 0; i < DOCS; i++) if (doc_st[i] == 1) return;
		s = TabPath(stof(Part(strcat(ftos(SCR_LADDER), "|", ftos(SCR_CLANS), "|", strcat(ftos(SCR_TOURN), "|", ftos(SCR_ACTIVE), "|", strcat(ftos(SCR_RECENT), "|", ftos(SCR_SCHEDULE), "|", ftos(SCR_CLIPS)))), ah_i))); ah_i++; Get(s, 45); return;
	}
	if (hit_now != ah_hot) { ah_hot = hit_now; ah_at = ui_t + 0.06; return; }      // (not all it's swept across)
	if (hit_now < DYN || ah_at < 0 || ui_t < ah_at) return;
	ah_at = ui_t + 5; k = act_k[hit_now - DYN]; s = act_s[hit_now - DYN]; f = act_f[hit_now - DYN];
	s = k == A_PLAYER ? StatsPath(s) : k != A_GO ? "" : f == SCR_PROFILE ? StatsPath(s == "" ? me_name : s) : f == SCR_EVENT ? (s == "" ? "" : strcat("/api/tournaments/", s)) : TabPath(f);
	if (s != "") Get(s, 45);
};
void() SubGround = {      // what has scrolled up under the tabs fades out towards the bar: the ground over it, less and less of it down. (Nothing's there at rest, but TOURNAMENTS' art)
	local float i, u, y, o, h;
	if (SubTabs() == "" || (sc_pos < 0.5 && scr != SCR_TOURN)) return;
	for (i = -1; i < 16; i++) {
		u = i < 0 ? 1 : 1 - (i + 0.5) / 16; o = PushA(u * u * (3 - 2 * u)); y = i < 0 ? BAR_H : BAR_H + 12 + i * 4.25; h = i < 0 ? 12 : 4.25;
		Clip(V2(0, y), V2(CW, h)); if (i < 0) Fill(V2(0, y), V2(CW, h), C_SEAM, 1); GroundCells(gr_hue, gr_was, ui_t - gr_in, y, y + h); GroundStage(he_st); ClipEnd(); PopA(o);
	}
};

void(string name) DropChanged = {
	drop_on = "";
	if (name == "pmetric") maps_t0 = ui_t; else if (name == "smode" || name == "stype" || name == "afilt") part_t0 = ui_t;      // only what's of it comes in again, the page left where it's scrolled to
	else if (name == "pseason" || name == "sseason") { pf_all = 0; if (name == "sseason") { pf_all = !Opt(name); OptSet("pseason", max(0, Opt(name) - 1)); } view_t0 = ui_t; }
	else ViewNew();
	if (name == "rtype" || name == "rregion") rc_off = 0;
	if (name == "lseason" || name == "lregion") st_page = 0;
	PagesOpt(name);
};
void(float id) DynPress = {
	local float k, f;
	local string s;
	k = act_k[id - DYN]; s = act_s[id - DYN]; f = act_f[id - DYN];
	if (k != A_DROP && k != A_OPT) drop_on = "";
	if (k != A_FIELD && k != P_CHATSEND && k != LC_SEND && !(k == LC_TAB && fld_on == "lobby")) FldFocus("");
	if (k == A_GO) Go(f, s);
	else if (k == A_PLAYER) { if (s != "") Go(SCR_PROFILE, s); }
	else if (k == A_BACK) { if (!SetupBack()) GoBack(); }
	else if (k == A_TAB && f >= 100) { if (pg_sub[scr] != f - 100) { pg_sub[scr] = f - 100; ViewNew(); Sound("tick"); } }
	else if (k == A_TAB) { if (pg_tab[scr] != f) { pg_tab[scr] = f; rc_off = 0; st_page = 0; sch_picked = 0; ViewNew(); PagesTab(); Sound("tick"); } }
	else if (k == A_DROP) { drop_on = drop_on == s ? "" : s; Sound("tick"); }
	else if (k == A_OPT) { if (Opt(s) != f || (s == "pseason" && pf_all)) { OptSet(s, f); DropChanged(s); Sound("tick"); } else if (s != "rtype" && s != "rregion" && s != "csort") Sound("tick"); drop_on = ""; }
	else if (k == A_FIELD) FldFocus(s);
	else if (k == A_SCROLL) { if (f < -10001) sc_to = sc_max; else if (f < -10000) sc_to = 0; else sc_to += f; }
	else if (k == A_RETRY) { for (f = 0; f < DOCS; f++) if (doc_st[f] == 3) { doc_st[f] = 1; doc_at[f] = -99; doc_old[f] = 0; DocAsk(doc_key[f], f); } fe_again = ui_t; Sound("tick"); }
	else if (k == A_URL) { if (!WebOpen(s)) Toast("Copied", s, 2); }
	else if (k == A_WATCH) { if (s != "") { Sound("confirm"); WtStream(s); localcmd(strcat("qtvplay ", s, "\n")); MenuShow(0); } else Sound("back"); }
	else if (k == A_OVER) OverSet(s);
	else if (k == A_OLD) { if (f) { Gamma(0); localcmd("quit\n"); } else { if (!WebOpen(old_at)) old_copied = ui_t; Sound("tick"); } }
	else if (k == A_NONE) return;
	else if (k == A_REEL) { reel_at[stof(s)] = reel_at[stof(s)] + f; Sound("tick"); }
	else if (k == P_LSORT) { if (st_by == f) st_least = !st_least; else { st_by = f; st_least = (f == 0 && !sh_cat); } st_catn = sh_cat; st_page = 0; Sound("tick"); }
	else if (k == P_LCAT) { if (st_catn != f) { st_catn = f; st_by = f ? 0 : 2; st_least = 0; st_page = 0; ViewNew(); } Sound("tick"); }
	else if (k == P_LVIEW) { if (Opt("lview") != f) { OptSet("lview", f); ViewNew(); } Sound("tick"); }
	else if (k == P_LPAGE) { st_page = f; sc_to = 0; sc_pos = 0; Sound("tick"); }
	else if (k == P_LGOME) { if (ld_me >= 0) { sc_to = ld_me - ld_win / 2 + 29; Sound("tick"); } }      // (in the middle of the window; not on it: nothing to go to)
	else if (k == P_LPLAY) { mode_pick = f; Go(SCR_PLAY, ""); }
	else if (k == P_RPAGE) { rc_off = max(0, rc_off + f); ViewNew(); Sound("tick"); }
	else if (k == P_REMPTY) { pg_tab[SCR_RECENT] = 0; OptSet("rtype", 0); OptSet("rregion", 0); rc_off = 0; ViewNew(); Sound("tick"); }
	else if (k == P_SDAY) { sch_day = f; sch_picked = 1; view_t0 = ui_t; Sound("tick"); }
	else if (!PeoplePress(k, s, f)) PagesPress(k, s, f);
};

// an answer to something a page asked for or sent
string(float i) SendOf = {      // what one was about, over why it failed
	local string p; p = send_to[i]; if (substring(p, 0, 5) != "/api/") return ""; p = substring(p, 5, 7);
	return p == "session" ? "Lobby" : p == "queue/c" ? "Ping cap offer" : substring(p, 0, 6) == "custom" ? "Custom game" : p == "tournam" ? "Tournament" : (substring(p, 0, 5) == "clans" || substring(p, 0, 5) == "pracs") ? "Clan" : substring(p, 0, 5) == "clips" ? "Clip" : "That didn't work";
};
float(float id, float tree, float ok, float d) DocAnswer = {
	local float i, m;
	local string e;
	if (id >= RQ_DOCS) { i = Mod(id - RQ_DOCS, DOCS); return floor((id - RQ_DOCS) / DOCS) == doc_turn[i] ? DocTake(i, tree, ok, d, FailText(JF(tree, "code"), JS(tree, "error"))) : 0; }
	i = id - RQ_SEND; e = JS(tree, "error"); send_busy = max(0, send_busy - 1);
	if (send_cid[i] != "") {      // a message of yours
		if (LcSent(send_cid[i], ok, JF(tree, "code") == 429)) { send_cid[i] = ""; return 0; } m = MsgOf(send_cid[i]); send_cid[i] = "";
		if (m >= 0) cm_st[m] = !ok ? (JF(tree, "code") == 429 ? 5 : JF(tree, "code") == 409 ? 6 : 4) : JS(d, "status") == "offline" ? 3 : 2;
		return 0;
	}
	if (send_then[i] != "" && ok) Stale(send_then[i]);
	if (send_then[i] == "/api/friends") { if (send_say[i] != "" || !ok) { fr_said = ok ? send_say[i] : e; fr_said_at = ui_t; fr_said_c = ok ? C_WIN : C_LOSS; } }
	else if (WaDone(send_to[i], ok, JF(tree, "code"), e)) {}
	else if (!ok) Toast(SendOf(i), e, 1);
	else if (send_say[i] != "") Toast(send_say[i], "", 2);
	send_err = e; PagesSent(i, ok, d);
	return 0;
};
void(float id) DocLost = {
	local float i;
	if (id >= RQ_DOCS) { i = Mod(id - RQ_DOCS, DOCS); if (floor((id - RQ_DOCS) / DOCS) != doc_turn[i]) return; doc_old[i] = 0; doc_at[i] = ui_t; if (doc_st[i] == 1) { doc_st[i] = 3; doc_err[i] = "Couldn't reach the QWLeague server. Check your connection."; } return; }
	i = id - RQ_SEND; send_busy = max(0, send_busy - 1);
	if (send_cid[i] != "") { if (LcSent(send_cid[i], 0, 0)) { send_cid[i] = ""; return; } id = MsgOf(send_cid[i]); send_cid[i] = ""; if (id >= 0) cm_st[id] = 4; return; }
	send_err = "Couldn't reach the QWLeague server. Check your connection.";
	if (send_then[i] == "/api/friends") { fr_said = send_err; fr_said_at = ui_t; fr_said_c = C_LOSS; } else if (!WaDone(send_to[i], 0, 0, send_err)) Toast(SendOf(i), send_err, 1);
	PagesSent(i, 0, 0);
};
float(float key) PageKey = {      // the page's own keys: 1 it was one
	local float d;
	d = key == 515 ? -120 : key == 516 ? 120 : key == 128 ? -60 : key == 129 ? 60 : key == 150 ? -600 : key == 149 ? 600 : 0;
	if (over != "") {
		if (PagesOverKey(key)) return 1;
		if (d) { over_to += d; side_to += d; }
		else if (key == 151 && over == "news") over_to = 0;
		else if (key == 27) { if (ch_peer) { ch_peer = 0; FldFocus(""); side_t0 = ui_t; } else OverSet(""); }
		return key < 512 || d;
	}
	if (scr == SCR_PLAY && q_state != Q_IDLE) return 0;
	if (key == 27 && drop_on != "") { drop_on = ""; return 1; }
	if (key == 27 && PagesEsc()) return 1;
	if (d && scr == SCR_PLAY && CustomUp()) { if (key < 515 || !CustomWheel(d)) sc_to += d; return 1; }
	if (d) { if (scr != SCR_PLAY) { sc_to += d; return 1; } return 0; }
	if (key == 151 && scr != SCR_PLAY) { sc_to = 0; return 1; }
	if (key == 152 && scr != SCR_PLAY) { sc_to = sc_max; return 1; }
	if ((key == 27 || key == 127) && (TopTabs() != "" || scr == SCR_SETTINGS || scr == SCR_CLANS || scr == SCR_TOURN)) { GoBack(); return 1; }
	return 0;
};
