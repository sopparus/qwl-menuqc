// Where the player stands: signed in or not, searching, in a match and how far; as the brain last
// said it (api.qc fills it in), or as `qwl_mock` makes it up.

// the pages across the top
const float SCR_SIGNIN = 0;
const float SCR_PLAY = 1;
const float SCR_SETTINGS = 2;
float scr;
float menu_open;
float menu_t0;                     // the page shown since

// how far a match has come
const float Q_IDLE = 0;
const float Q_SEARCH = 1;
const float Q_FOUND = 2;           // the ready check, you not ready yet
const float Q_READY = 3;           // ...you are
const float Q_LOBBY = 4;           // the vote, and its draw
const float Q_INGAME = 5;
const float Q_OVER = 6;            // its result
float q_state, q_state_t0;
float q_joined;                    // the search began then (ui_t's clock)

// the modes, as they stand across PLAY; a queue is its mode, + QP for Quick Play's
const float MODES = 5;
const float QP = 8;
string(float m) ModeId = {
	if (m == 0) return "1on1"; if (m == 1) return "aim"; if (m == 2) return "2on2"; if (m == 3) return "4on4"; return "4on4x";
};
string(float m) ModeLabel = {
	if (m == 0) return "1ON1"; if (m == 1) return "AIM"; if (m == 2) return "2ON2"; if (m == 3) return "4ON4"; return "4ON4 X";
};
vector(float m) ModeRGB = {
	if (m == 0) return C_M1; if (m == 1) return C_MAIM; if (m == 2) return C_M2; if (m == 3) return C_M4; return C_M4X;
};
float(string id) ModeOf = {
	local float i;
	for (i = 0; i < MODES; i++) if (ModeId(i) == id) return i;
	return 0;
};
float(float m) HasQP = { return m == 0 || m == 2 || m == 3; };
float(float q) QMode = { return q >= QP ? q - QP : q; };
string(float q) QName = { return strcat(q >= QP ? "QUICK PLAY " : "RANKED ", ModeLabel(QMode(q))); };
string(float q) QGlyph = {
	q = QMode(q);
	if (q == 0) return "1V1"; if (q == 1) return "AIM"; if (q == 2) return "2V2"; return "4V4";
};

float in_q[13];                    // the queues you're in
float queued;                      // ...how many
float mode_pick;                   // the mode PLAY shows
float waiting_solo[MODES], waiting_qp[MODES], waiting_known;
float mm_enabled;

// you
string me_nick, me_name, me_avatar, me_country, me_frame, me_cover, me_title; float me_id, me_admin;
float  me_elo, me_state;           // me_state 1: known
float  st_known;                   // your standing: elo, wins, losses, place and streak a mode
float  st_elo[MODES], st_w[MODES], st_l[MODES], st_rank[MODES], st_streak[MODES], st_played[MODES], st_qwlr[MODES];
string st_recent[MODES];           // the last games, newest first: "WLLW"
const float GAMES = 5;
float  gm_n; float gm_won[GAMES], gm_mode[GAMES]; string gm_score[GAMES], gm_map[GAMES];

// the match
const float PLAYERS = 16;
const float POOL = 12;
const float SERIES = 9;            // (the server's most: a best of 9)
float  ss_id, ss_mode, ss_qp, ss_bestof, ss_fixed;      // fixed: all its maps played
string ss_status;
float  wt_on, wt_id, wt_ph, wt_at;      // a match watched (watch.qc)
string wt_side[3];
float  pl_n, pl_us;                // everyone; how many on your side (they come first)
string pl_name[PLAYERS], pl_avatar[PLAYERS];
float  pl_elo[PLAYERS], pl_ranked[PLAYERS], pl_ready[PLAYERS], pl_me[PLAYERS], pl_cell[PLAYERS], pl_on[PLAYERS];
float  po_n;
string po_map[POOL];
float  po_pick[POOL], po_ban[POOL], po_mine[POOL], po_weight[POOL], po_chance[POOL], po_pct[POOL], po_pct_t[POOL];
float  picks_max, bans_max, vote_sent;
float  sr_n, sr_us, sr_them;
string sr_map[SERIES];
float  sr_mid[SERIES], ss_report;       // the maps' reports, the series' (0: not in yet)
float  sr_win[SERIES], sr_fus[SERIES], sr_fthem[SERIES], sr_ff[SERIES];   // 1 yours, 2 theirs, 0 not played; ff: by forfeit
float  t_conn;                     // the match's server to be joined by then (0: not said)
float  away_id;                    // stepped out of the way into this match: your game or the menu meanwhile
float  t_ready, t_ready_win, t_vote, t_vote_win;           // deadlines, on ui_t's clock, and their windows
string ss_city, ss_region;
float  ss_team, ss_custom, map_running;    // your side as the server counts (1, 2); a Custom round's lobby
float  pl_id[PLAYERS], pl_team[PLAYERS], pl_cap[PLAYERS], pl_al[PLAYERS];   // al: their antilag answer (1, -1, 0 none)
vector cs_us, cs_them;             // the sides' colours: a kit's shirt's...
vector cs_bot[3]; float cs_tk[3], cs_bk[3]; string cs_nm[3], cs_team[3]; float cs_lad;      // ...its pants', whether either's black, the side's name (a duel's: none) and its team's on the server; RED and BLUE, as KTX has a ladder match's
float  sc_clans, sc_top[3], sc_bot[3]; string sc_nm[3], sc_tag[3];
const float ROUTES = 16;
float  rt_n, rt_ms[ROUTES]; string rt_key[ROUTES], rt_label[ROUTES], rt_addr[ROUTES], rt_mine;
// an arranged match's (room.qc)
const float VETO = 16; const float SWAPS = 6;
float  ar_on, ar_fix; string ar_tour, ar_slug, ar_name[3];
float  ve_n, ve_pick[VETO], ve_ban[VETO], ve_dec[VETO], ve_isban, ve_who, ve_t, ve_mock_t; string ve_map[VETO];
float  al_on, al_offered, al_open, al_yes, al_no, al_total; string al_by;
float  sw_n, sw_id[SWAPS], sw_team[SWAPS]; string sw_st[SWAPS], sw_from[SWAPS], sw_to[SWAPS], sw_by[SWAPS];
string ss_server, ss_token, ss_route, ss_route_name, ss_end_title, ss_end_body;
float  ss_delta, ss_delta_known;
// a match that didn't end as a series played out, told (result.qc): the verdict, a dialog, for one whose game was on or that cost
// you; else the notice, over the queue box. After the client's match/qwl_match_outcome.c
const float OC_VERDICT = 1;
const float OC_NOTICE = 2;
float  oc_kind, oc_at, oc_go, oc_up;      // which (0: nothing to tell); since; pressed; the menu to come up for it
float  oc_cool, oc_ban;            // your penalty, till then (0: none)
string oc_kick, oc_title, oc_body;
float  decl_id;                    // the match you've turned down
float  drawn_t0;                   // the maps came in then (0: not yet)
float  mocked;                     // made up: nothing's asked of the brain
float  front_id;                   // brought to the front for this match's start already
string alert; float alert_t0;      // the brain said no: why

// the clock: read as each frame's drawn and as each answer comes (none's drawn while the window's minimised; the answers still come).
// `time` is the wall's; gettime(0) stands still in a paused demo and runs with its speed.
float last_t, frame_t;             // real time as last read; ...as last drawn
void() TimeGoes = { local float now; now = time; ui_t += bound(0, now - last_t, 60); last_t = now; };
float() Unseen = { return time - frame_t > 2; };      // nothing's drawn: what waits to have been seen doesn't

// The player's gamma goes over the whole picture, a menu with it: black would be grey to who has it bright. So while the menu's up it's
// neutral, as in the client, and theirs again as it goes. Theirs is told by CvF and CvS to what reads settings, and kept in a file: a
// setting saved, or a client gone, while the menu was up has our neutral, known by its last decimal.
const string GM_OFF = "1.0001";
float gm_on; string gm_g, gm_c, gm_was;
string(string n) CvS = { return !gm_on ? cvar_string(n) : n == "gl_gamma" ? gm_g : n == "gl_contrast" ? gm_c : cvar_string(n); };
float(string n) CvF = { return (gm_on && (n == "gl_gamma" || n == "gl_contrast")) ? stof(CvS(n)) : cvar(n); };
void() GmLoad = {
	local float f; gm_on = 0; gm_g = "1"; gm_c = "1"; f = fopen("qwleague_gamma.txt", 0); if (f < 0) return;
	gm_g = fgets(f); gm_c = fgets(f); fclose(f); if (!stof(gm_g)) gm_g = "1"; if (!stof(gm_c)) gm_c = "1"; gm_was = strcat(gm_g, "\n", gm_c, "\n");
};
void() GmKeep = { local float f; local string s; s = strcat(gm_g, "\n", gm_c, "\n"); if (s == gm_was) return; f = fopen("qwleague_gamma.txt", 2); if (f < 0) return; fputs(f, s); fclose(f); gm_was = s; };
void(float up) Gamma = {
	local string g, c; g = cvar_string("gl_gamma"); c = cvar_string("gl_contrast");
	if (g != GM_OFF) gm_g = g; if (c != GM_OFF) gm_c = c; GmKeep();
	if (up) { gm_on = 1; if (g != GM_OFF) cvar_set("gl_gamma", GM_OFF); if (c != GM_OFF) cvar_set("gl_contrast", GM_OFF); }
	else { gm_on = 0; if (g == GM_OFF) cvar_set("gl_gamma", gm_g); if (c == GM_OFF) cvar_set("gl_contrast", gm_c); }
};
void(string s) CfgCmd = {         // a command that saves the settings: theirs in it, not ours
	localcmd(gm_on ? strcat(strcat("gl_gamma \"", gm_g, "\"; gl_contrast \"", gm_c, "\"; "), s, "; gl_gamma ", GM_OFF, strcat("; gl_contrast ", GM_OFF, "\n")) : strcat(s, "\n"));
};
void(string n, string v) CvarPut = {      // a setting of yours: some a menu's cvar_set may not touch (the voice's, your proxy), so those as if you'd typed it
	if (gm_on && n == "gl_gamma") { gm_g = v; GmKeep(); return; } if (gm_on && n == "gl_contrast") { gm_c = v; GmKeep(); return; }
	if ((n == "s_khz" || n == "s_desiredsamples" || n == "s_inputdevice" || n == "s_linearresample") && cvar_string(n) != v) { am_on = 0; am_next = ui_t + 0.3; }      // (the sound starts anew, which stops the loop)
	cvar_set(n, v); if (n == "s_linearresample") localcmd("s_restart\n");      // (taken up only then; the others see to it themselves)
	if (cvar_string(n) == v || strstrofs(v, "\"") >= 0 || strstrofs(v, "\n") >= 0) return;
	localcmd(strcat(n, " \"", v, "\"\n"));
};

void(string who) Track = {         // a demo seen through a player's eyes (one it's not seen through already)
	if (who != "" && strstrofs(who, "\"") < 0 && strstrofs(who, "\n") < 0) localcmd(strcat("track \"", who, "\"\n"));
};

// the match's server (match.qc joins it and leaves it)
float  joined, joined_id;          // its token's in your userinfo; ...which match's
string join_sv, join_via;          // where to, and the proxy it went through ("": none)
float  join_at, join_tries, join_shut, been_in;      // ...when, how many times; the menu still up on the way in; the match whose game you've been in
float  start_id, st_heard;         // the match that was on already at the brain's first word: not joined by itself
string(string k) SvKey = { return checkbuiltin(serverkey) ? serverkey(k) : ""; };      // (an ezQuake that doesn't tell a menu: "")
float(string s, string sv, string via) SvIs = { return s == sv || (via != "" && s == via); };
float() OnServer = {               // on it, let in: not still asking to be, nor on some other, nor in a demo
	local string s;
	if (!ss_id || (ss_server == "" && joined_id != ss_id) || clientstate() != 2 || isdemo() || SvKey("constate") == "disconnected") return 0;
	s = SvKey("servername"); if (s == "") return joined && joined_id == ss_id;
	return (ss_server != "" && SvIs(s, ss_server, ss_route)) || (joined_id == ss_id && SvIs(s, join_sv, join_via));
};
float() Off = {                    // on none, nor let in to one: still asking counts as off
	local string s; s = SvKey("constate"); return s == "" ? clientstate() != 2 : s == "disconnected";
};
float() MapUp = { local string s; s = SvKey("constate"); return s == "active" || (s == "" && cvar_string("mapname") != ""); };
float() InGame = {                 // on it, its map up
	return OnServer() && MapUp();
};

float() ReadyLeft = { return max(0, t_ready - ui_t); };
float() VoteLeft = { return max(0, t_vote - ui_t); };
float() Won = { return sr_us > sr_them; };

void(string kind, string title, string body, string btn, float f, string arg, float life) ToastN;      // (people.qc)
void(string s) Say = {      // the brain's no: over PLAY's bar or in the room; on another page a toast
	alert = s; alert_t0 = ui_t; if (s != "" && scr != SCR_PLAY && q_state < Q_FOUND) ToastN("client_problem", "Matchmaking failed", s, "", 0, "", 7);
};

// You're wanted here, whatever window you're in: this one to the front, and its taskbar button flashes
// if the system won't have that (QWL_Host_BringToFront).
float() CanOpen = { return checkbuiltin(openurl); };
float(string url) WebOpen = { if (CanOpen() && openurl(url)) return 1; clipboard_set(0, url); return 0; };      // in the browser, else on the clipboard (0)
void() BringToFront = { if (checkbuiltin(raisewindow)) raisewindow(); if (checkbuiltin(flashwindow)) flashwindow(); };

void() MatchClears;                // (main.qc)
string api_tag;                 // which of the brain's states this is ("" none of them: it tells all of it at the next poll)
void(float s) SetState = {
	if (s == q_state) return;
	api_tag = "";
	if (s >= Q_FOUND && s < Q_OVER && (q_state < Q_FOUND || q_state == Q_OVER) && !mocked) MatchClears();
	if (s == Q_FOUND) { Sound("ready"); BringToFront(); }
	if (s == Q_SEARCH && q_state == Q_IDLE) Sound("queue");
	if (s == Q_LOBBY && q_state != Q_LOBBY) drawn_t0 = 0;
	q_state = s;
	q_state_t0 = ui_t;
};
float() StateAge = { return ui_t - q_state_t0; };

// Each map's chance of being drawn, exactly: every set of maps' chance of being the first ones
// drawn, built from the sets a map smaller (the client's Lb_Chances).
float reach[4096];              // (a bit a map: 2^POOL)
void() Chances = {
	local float m, set, sets, p, inn, n, sum, draws, bit;
	local float bits[POOL];
	draws = max(1, ss_bestof);
	sum = 0; sets = 1;
	for (m = 0; m < po_n; m++) { bits[m] = sets; sets = sets * 2; sum += po_weight[m]; po_chance[m] = po_n <= draws ? 1 : 0; }
	if (po_n <= draws || sum <= 0) return;
	for (set = 0; set < sets; set++) reach[set] = 0;
	reach[0] = 1;
	for (set = 0; set < sets; set++) {
		p = reach[set];
		if (p <= 0) continue;
		inn = 0; n = 0;
		for (m = 0; m < po_n; m++) { bit = bits[m]; if (set & bit) { inn += po_weight[m]; n++; } }
		if (n == draws || sum - inn <= 0.000001) {
			for (m = 0; m < po_n; m++) { bit = bits[m]; if (set & bit) po_chance[m] = po_chance[m] + p; }
			continue;
		}
		for (m = 0; m < po_n; m++) {
			bit = bits[m];
			if (!(set & bit) && po_weight[m] > 0) reach[set | bit] = reach[set | bit] + p * po_weight[m] / (sum - inn);
		}
	}
};
void() ChancesMoved = {
	local float m, p;
	Chances();
	for (m = 0; m < po_n; m++) {
		p = floor(po_chance[m] * 100 + 0.5);
		if (po_pct[m] != p) { if (po_pct[m] >= 0) po_pct_t[m] = ui_t; po_pct[m] = p; }
	}
};
float(float kind) Mine = {
	local float m, n;
	n = 0;
	for (m = 0; m < po_n; m++) if (po_mine[m] == kind) n++;
	return n;
};
void() MatchFresh = {
	local float m;
	drawn_t0 = 0; ss_end_title = ""; ss_end_body = "";
	for (m = 0; m < POOL; m++) { po_pct[m] = -1; po_pct_t[m] = -9; }
};

// a map over by the game's own word (the server's client QC: csqc/match.qc), the brain's a moment behind it: whose it was, who had what
float  pg_fail;      // its play of the game couldn't be asked for: none, till it answers
float  ge_id, ge_map, ge_win, ge_over, ge_us, ge_them, ge_fr[PLAYERS]; string ge_was;
float  af_down;                 // the series' end over the game, the menu down for it
void() GeApply = {      // onto the series, till the brain has it
	if (!ge_id || ge_id != ss_id || ge_map >= sr_n || sr_win[ge_map]) return;
	sr_win[ge_map] = ge_win; if (ge_win == 1) sr_us++; else sr_them++; sr_fus[ge_map] = ge_us; sr_fthem[ge_map] = ge_them;
};

// the game you're on, as KTX has it: asked of the client's $matchstatus
const float PH_WARM = 1;
const float PH_COUNT = 2;
const float PH_LIVE = 3;
float ph_now, ph_min, ph_at;
void() PhaseTick = {
	local string s;
	if (!OnServer()) { ph_now = 0; return; }
	if (ui_t < ph_at) return;
	ph_at = ui_t + 1; s = cvar_string("qwl_ph"); localcmd("set qwl_ph \"$matchstatus\"\n");
	ph_min = stof(s); ph_now = s == "Countdown" ? PH_COUNT : strstrofs(s, "min left") >= 0 ? PH_LIVE : PH_WARM;
};

float  api_down;                   // nothing's answered lately
// off its server while the match is on, and KTX's patience with it: after the client's Queue_InGame and Match_RejoinLeft
const float LEFT_WAIT = 300;       // before its game's started: the agent's k_match_join_deadline, for the whole of the map...
const float LEFT_FORFEIT = 90;     // ...after: KTX's k_match_forfeit_deadline
float  lf_id, lf_at;               // which match; off it since (0: on it, or not been in yet)...
float  lf_unseen, lf_early;        // ...left before the client started, when isn't known; ...before its game had started
float  lf_used, lf_live;           // that much of the wait gone already on this map; its game going, as last seen
string lf_map;
string(float s) Clock;             // (ui.qc)
void() LeftTick = {
	if (lf_id != ss_id) { lf_id = ss_id; lf_at = 0; lf_used = 0; lf_live = 0; lf_map = ""; }
	if (mocked || q_state != Q_INGAME) { lf_at = 0; return; }
	if (OnServer()) {
		if (cvar_string("mapname") != lf_map) { lf_map = cvar_string("mapname"); lf_used = 0; }
		if (lf_at && lf_early && !lf_unseen) lf_used += ui_t - lf_at;
		lf_live = ph_now == PH_LIVE; lf_at = 0;
	}
	else if (!lf_at && (been_in == ss_id || start_id == ss_id)) { lf_at = ui_t; lf_early = !lf_live; lf_unseen = been_in != ss_id; }
};
const float JOIN_RETRY = 10;               // not in yet and not on the way: again this often...
const float JOIN_TRIES = 3;                // ...this many times in all, then why, and ENTER for more
float() WayIn = { return q_state == Q_INGAME && !mocked && been_in != ss_id && start_id != ss_id; };      // its server being joined, not in its game yet
string() Stalled = {
	local string w; local float n;
	if (mocked || !ss_id || q_state < Q_READY || !(q_state <= Q_LOBBY || WayIn())) return "";
	w = api_down ? "CAN'T REACH QWLEAGUE"
	  : (WayIn() && join_tries > JOIN_TRIES) ? "COULDN'T JOIN THE MATCH'S SERVER  -  ENTER TO TRY AGAIN"
	  : (q_state == Q_READY && ui_t - t_ready > 10) ? "STILL WAITING ON THE SERVER"
	  : (ss_status == "banning" && ui_t - t_vote > 15) ? "STILL WAITING FOR THE DRAW"
	  : (drawn_t0 > 0 && ss_status != "active" && ui_t - drawn_t0 > 40) ? "ITS SERVER IS TAKING A WHILE"
	  : (WayIn() && ui_t - join_at > 30 && !Off()) ? "STILL CONNECTING TO ITS SERVER" : "";
	if (w == "") return "";
	n = (ss_status == "active" && t_conn) ? max(0, t_conn - ui_t) : -1;
	return strcat(w, n >= 0 ? strcat("  -  JOIN WITHIN ", Clock(n)) : "", clientstate() == 2 ? "  -  ESC TO GO BACK TO YOUR GAME" : "  -  ESC TO WAIT IN THE MENU");
};
float() Away = { return ss_id && away_id == ss_id && (q_state >= Q_READY && (q_state <= Q_LOBBY || WayIn())); };
void(float open) MenuShow;
void() StepAway = {      // ready and waiting on the others: to the game you're in, else the menu (everyone in, you're brought back: main.qc). Past that only once it's stalled
	if (q_state != Q_READY && Stalled() == "") return;
	away_id = ss_id; Sound("back"); if (clientstate() == 2) MenuShow(0);
};
float() RejoinLeft = { return (!lf_at || lf_unseen) ? -1 : max(0, (lf_early ? LEFT_WAIT - lf_used : LEFT_FORFEIT) - (ui_t - lf_at)); };
string() RejoinSay = {
	local float n;
	n = RejoinLeft();
	if (n < 0) return "YOUR MATCH IS ON  -  REJOIN, OR YOUR TEAM MAY FORFEIT THE MAP";
	if (!n) return "TIME'S UP  -  YOUR TEAM MAY HAVE FORFEITED THE MAP";
	return strcat("YOU LEFT YOUR MATCH  -  REJOIN WITHIN ", Clock(n), " OR ", lf_early ? "IT'S CALLED OFF AS A NO-SHOW" : "YOUR TEAM FORFEITS THE MAP");
};

// keys
const float K_TAB = 9; const float K_ENTER = 13; const float K_ESC = 27; const float K_SPACE = 32; const float K_BACK = 127;
const float K_LEFT = 130; const float K_RIGHT = 131; const float K_MOUSE1 = 512; const float K_MOUSE2 = 513;
const float K_UP = 128;
const float K_DOWN = 129;

string(string s) Latin = {      // UTF-8 as JSON brings it, to a byte a letter
	local float i, n, c; local string o; n = strlen(s); o = "";
	for (i = 0; i < n; i++) { c = str2chr(s, i); if ((c == 194 || c == 195) && i + 1 < n) { i++; c = str2chr(s, i) + (c == 195 ? 64 : 0); } o = strcat(o, chr2str(c)); }
	return o;
};
