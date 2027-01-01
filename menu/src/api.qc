// The brain. A module can POST and read the answer to a request that went well, nothing else: so the
// session token goes in the body, and the brain's /api/menu answers 200 to everything
// ({ok, code, error, data}: backend/api/app/routers/menu_client.py).

const float RQ_STATE = 1;       // where the player stands: a long poll, always one out
const float RQ_NOW = 2;         // ...the same, at once
const float RQ_ME = 3;
const float RQ_CODE = 4;        // signing in: a code to show...
const float RQ_POLL = 5;        // ...approved yet?
const float RQ_ACT = 6;         // ready, vote, join ...: then RQ_NOW
const float RQ_STATS = 7;
const float RQ_GAMES = 8;
const float RQ_SETUP = 9;       // the continent set
const float RQ_FRESH = 10;      // whether the brain has any ping of yours
const float RQ_PINGS = 11;      // ...measured
const float RQ_OUT = 12;
const float RQ_PASS = 17;       // signing in by email and password
const float RQ_WHERE = 13;      // the servers' cities
const float RQ_HL = 14;         // the series' play of the game...
const float RQ_DEMO = 15;       // ...the demo it's in
const float RQ_TARGETS = 20;    // the servers to be pinged: a number a sweep, eight in turn
const float RQ_MMSAVE = 28;     // MATCHMAKING's form saved (matchset.qc)
const float RQ_REPLAY = 1000;   // a clip's or a map's, two for each one asked for: when its match began in the demo, and the demo (an older one's come late isn't taken)

const float LONG_POLL = 15;     // seconds (nginx and the engine both give up later than this)
const float MENU_V = 1;         // this menu's version, said with all it asks: raised when the brain has to tell it from the ones before

float mock_docs;        // a made-up match, but its report a real one
string api_token, api_continent;
string api_me, api_crowd;       // which of your menus the brain has this as; how many searched, as it last said it
float  crowd_at, crowd_out;     // ...when that was; whether the poll that's out waits for it to change too
string old_say, old_do, old_at; // this menu's too old for the brain: what to say, what to do, where a new one is ("" it isn't)
float  old_copied;
float  api_signed;              // when you signed in here (0: you were already)
float  api_polling, api_retry;  // the long poll's out; when to try again (it failed)
float  api_booted;
string si_code, si_url, si_device, si_error;
float  si_state;                // 0 none, 1 asked for, 2 shown, 3 gone stale
float  si_poll, si_every, si_t0;

string api_base, api_for;      // the brain's address; ...the one the kept session is from ("": it isn't said)
string(string s) ApiKnown = {  // the site, its test site or a brain on this machine: nowhere else, whatever the cvar says (a server's client code may set it)
	local string p;
	if (s == "https://dev.qwleague.com") return s;
	p = strstrofs(s, "http://127.0.0.1:") == 0 ? substring(s, 17, 200) : "";
	return (p != "" && strlen(p) < 6 && ftos(stof(p)) == p) ? s : "https://qwleague.com";
};
string() ApiBase = {           // (read once, when it's first needed)
	if (api_base == "") api_base = ApiKnown(cvar_string("qwl_api"));
	return api_base;
};
float(string s, string ok) Clean = {   // only these characters: safe in a console command
	local float i, n, c;
	n = strlen(s);
	if (!n) return 0;
	for (i = 0; i < n; i++) {
		c = str2chr(s, i);
		if ((c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)) continue;
		if (strstrofs(ok, substring(s, i, 1)) < 0) return 0;
	}
	return 1;
};
float(float node, string n) J = { return node ? json_find_object_child(node, n) : 0; };
float(float node, string n) JF = { node = J(node, n); return node ? json_get_float(node) : 0; };
string(float node, string n) JS = {
	local string s;
	node = J(node, n);
	if (!node) return "";
	s = json_get_string(node);
	return s ? s : "";
};
float(float v) Nil = { return !v || itof(json_get_value_type_raw(v)) == 6; };      // not there, or null
float(float node) JLen = { return node ? itof(json_get_length_raw(node)) : 0; };
float(float node, float i) JAt = { return json_get_child_at_index(node, ftoi(i)); };

// your pings (measured further down)
float  ping_phase, ping_at, ping_look, ping_gen;      // 0 idle, 1 its servers asked for, 2 the list refreshing, 3 being stored; since when; last looked at
float  ping_wake, ping_got, ping_bad, ping_join;      // when it was last measured, last failed (0: never); a search waits for it
string ping_on, ping_for, ping_error;                 // the continent it's of, the last good one's; why the last failed

float(float id, string path, string body) Post = {      // 0: it wasn't even sent
	if (uri_post(strcat(ApiBase(), path), id, "application/json", body)) return 1;
	api_down = 1; return 0;
};
void(float id, string method, string path, string body) Call = {
	if (api_token == "") return;
	Post(id, "/api/menu/call", strcat("{\"token\":\"", api_token, "\",\"local\":\"", cvar_string("qwl_now"), strcat("\",\"method\":\"", method,
	     strcat("\",\"path\":\"", path, "\",\"body\":", body, strcat(",\"v\":", ftos(MENU_V), "}")))));
};
float() CrowdUp = { return menu_open && scr == SCR_PLAY && q_state <= Q_SEARCH && !Unseen(); };      // (how many search is on screen)
void(string path, string body) Act = { if (!mocked) Call(RQ_ACT, "POST", path, body); api_tag = ""; };
float(float id, float hold) AskState = {      // hold: how long it may be held for something new; -s: told s seconds on
	if (api_token == "" || mocked) return 0;
	local string nap;
	nap = hold < 0 ? strcat(",\"nap\":", ftos(-hold)) : ""; hold = max(0, hold); if (hold) crowd_out = CrowdUp();
	return Post(id, "/api/menu/state", strcat("{\"token\":\"", api_token, "\",\"seen\":\"", hold ? api_tag : "",
	     strcat("\",\"me\":\"", hold ? api_me : "", "\",\"crowd\":\"", (hold && crowd_out) ? api_crowd : "", strcat("\",\"wait\":", ftos(hold), ",\"session\":", ftos(ss_id),
	     strcat(",\"v\":", ftos(MENU_V), nap, "}")))));
};
void() Poll = {
	if (api_polling || api_token == "" || mocked) return;
	api_polling = AskState(RQ_STATE, LONG_POLL); if (!api_polling) api_retry = ui_t + 3;
};

// --- signing in

void() KeepToken = {
	local float f;
	f = fopen("qwleague_menu.txt", 2);
	if (f < 0) return;
	fputs(f, strcat(api_token, "\n", ApiBase(), "\n"));
	fclose(f);
};
void() SignInStart = {
	si_state = 1; si_error = ""; si_t0 = ui_t;
	Post(RQ_CODE, "/api/menu/login/start", strcat("{\"v\":", ftos(MENU_V), "}"));
};
void() StandingAsk = {
	if (me_name == "") return;
	Call(RQ_STATS, "GET", strcat("/api/user/", uri_escape(me_name), "/stats"), "null");
	Call(RQ_GAMES, "GET", strcat("/api/user/", uri_escape(me_name), "/matches?limit=5"), "null");
};
void() SignedIn = {
	if (scr == SCR_SIGNIN) { scr = 3; menu_t0 = ui_t; }      // (HOME)
	api_tag = ""; st_heard = 0;
	Call(RQ_ME, "GET", "/api/me", "null");
	AskState(RQ_NOW, 0);
	Poll();
};
float wh_n, wh_up[40]; string wh_region[40], wh_city[40], wh_cc[40], wh_cont[40];
void(float d) TakeWhere = {
	local float a, i;
	a = J(d, "locations"); wh_n = min(JLen(a), 40);
	for (i = 0; i < wh_n; i++) { wh_region[i] = JS(JAt(a, i), "region"); wh_city[i] = JS(JAt(a, i), "city"); wh_cc[i] = JS(JAt(a, i), "country"); wh_cont[i] = JS(JAt(a, i), "continent"); wh_up[i] = JF(JAt(a, i), "available"); }
};
string(string r) SrvCC = {      // the country a server's flag is: the API says it for few of them; the id's own letters when they're a code's ("de2")
	local float i, c; local string s;
	s = " copenhagen=dk hamina=fi vilnius=lt uk=gb la=us ny=us "; i = strstrofs(s, strcat(" ", r, "=")); if (r != "" && i >= 0) return substring(s, i + strlen(r) + 2, 2);
	for (i = 0; i < wh_n; i++) if (wh_region[i] == r && wh_cc[i] != "") return strtolower(wh_cc[i]);
	s = strtolower(r); for (i = 0; i < 3; i++) { c = str2chr(s, i); if ((c >= 97 && c <= 122) != (i < 2)) return ""; } return substring(s, 0, 2);
};
string(string region) City = {
	local float i;
	for (i = 0; i < wh_n; i++) if (wh_region[i] == region) return wh_city[i];
	return "";
};
float again_st; string again_cont, again_err;      // your pings measured again, asked for by hand: 0 never, 1 on, 2 done, 3 failed; there; why
void() PingDrop = { ping_phase = 0; ping_bad = 0; ping_error = ""; if (again_st == 1) again_st = 0; };
void() SignOut = {
	if (api_token != "") Call(RQ_OUT, "POST", "/api/logout", "null");
	api_token = ""; KeepToken(); PingDrop(); ping_got = 0; ping_join = 0;
	me_state = 0; me_name = ""; st_known = 0; gm_n = 0;
	SetState(Q_IDLE); queued = 0; ss_id = 0;
	scr = SCR_SIGNIN; si_state = 0; menu_t0 = ui_t;
};

// --- pings: yours to the servers the brain names (nobody's paired without), measured when niQQe's client does: as PLAY
// shows them and before a search, if that's over an hour ago; never in a match. A menu can't ping, but ezQuake's server
// browser takes a file of addresses: only those are asked, at once, whatever masters and sources there are. Afterwards the
// browser gets its own list back. No such file, for whatever reason: its whole list then, slower.

const float PING_FRESH = 3600;
const float PING_RETRY = 30;        // PLAY's, failed: tried again after this
const float PINGS = 64;
const string PING_FILE = "qwl_pings.txt";
float  ping_n, ping_proxy[PINGS], ping_ms[PINGS]; string ping_id[PINGS], ping_ip[PINGS];
float  ping_new, ping_whole, ping_back;      // when the last answer came; the whole list's asked; when the browser's to have its own back

float() PingFresh = { return ping_got && ping_for == api_continent && ui_t - ping_got < PING_FRESH; };
void(string cont) PingSweep = {
	if (api_token == "" || mocked || cont == "" || (ping_phase && ping_on == cont)) return; if (again_st == 1 && again_cont != cont) again_st = 0;
	ping_phase = 1; ping_at = ui_t; ping_on = cont; ping_error = ""; ping_gen = Mod(ping_gen + 1, 8);
	Call(RQ_TARGETS + ping_gen, "GET", strcat("/api/pings/targets?continent=", cont), "null");
};
void() PingStart = { PingSweep(api_continent); };
void(string cont) PingAgain = { if (again_st == 1) return; again_st = 1; again_cont = cont; again_err = ""; PingSweep(cont); if (!ping_phase) again_st = 0; };      // RE-MEASURE, fresh or not
void() PingWant = {      // PLAY shows them
	if (q_state != Q_IDLE || ping_phase || PingFresh() || (clientstate() == 2 && !isdemo()) || (ping_bad && ui_t - ping_bad < PING_RETRY)) return;
	PingStart();
};
void() QueueSend;
void(string pre) Stale;      // (kit.qc)
void(string why) PingDone = {      // measured and stored, or why not
	ping_phase = 0; ping_error = why;
	if (why == "") { ping_got = ui_t; ping_for = ping_on; Stale("/api/pings/"); } else ping_bad = ui_t;
	if (again_st == 1) { again_st = why == "" ? 2 : 3; again_err = why; if (why != "" && ping_got) { ping_error = ""; ping_bad = 0; } }      // (failed: what was measured before still stands)
	if (!ping_join) return;
	if (why == "") { ping_join = 0; QueueSend(); }
	else Call(RQ_FRESH, "GET", strcat("/api/pings/fresh?continent=", api_continent), "null");      // (an older one will do)
};
void(float d) PingTargets = {
	local float a, i, k, n; local string s, f;
	ping_n = 0; f = "";
	for (k = 0; k < 2; k++) {
		a = J(d, k ? "proxies" : "targets"); n = JLen(a);
		for (i = 0; i < n && ping_n < PINGS; i++) {
			s = k ? ftos(JF(JAt(a, i), "proxy_id")) : JS(JAt(a, i), "region"); if (JS(JAt(a, i), "ip") == "" || !Clean(s, "_-")) continue;
			ping_id[ping_n] = s; ping_ip[ping_n] = JS(JAt(a, i), "ip"); ping_proxy[ping_n] = k; ping_ms[ping_n] = -1; ping_n++;
			f = strcat(f, JS(JAt(a, i), "ip"), ":", ftos(JF(JAt(a, i), "port")), "\n");
		}
	}
	if (!ping_n || ping_proxy[0]) { PingDone("No servers are up on your continent right now"); return; }
	ping_phase = 2; ping_at = ui_t; ping_look = ui_t; ping_wake = ui_t; ping_new = ui_t; ping_whole = 0;
	n = fopen(PING_FILE, 2); if (n >= 0) { fputs(n, f); fclose(n); localcmd(strcat("sb_refresh $gamedir/data/", PING_FILE, "\n")); }
	AskState(RQ_NOW, -1);      // (an answer in a while: minimised, there's no frame to look from)
};
void() PingRead = {      // what's answered since. The lowest of its three is what the browser has for a server in the end
	local float i, h, n, fa, fp, v, got, all, wait; local string a, b, r;
	ping_look = ui_t; wait = ui_t - ping_at; n = gethostcachevalue(1);
	if (!ping_whole && (wait < 0.2 || !n || n > ping_n)) {      // not ours yet
		if (wait > 1.5) { ping_whole = 1; ping_at = ui_t; ping_new = ui_t; refreshhostcache(1); }
		return;
	}
	fa = gethostcacheindexforkey("address"); fp = gethostcacheindexforkey("ping"); got = 0; all = 1;
	for (i = 0; i < ping_n; i++) {      // (any server at its address: the way there's the same)
		resethostcachemasks(); sethostcachemaskstring(0, fa, strcat(ping_ip[i], ":"), 8); resorthostcache(); n = gethostcachevalue(0);      // (8: starts with)
		for (h = 0; h < n; h++) { v = gethostcachenumber(fp, h); if (v >= 0 && v < 999 && (ping_ms[i] < 0 || v < ping_ms[i])) { ping_ms[i] = v; ping_new = ui_t; } }
		if (ping_ms[i] < 0) all = 0; else if (!ping_proxy[i]) got++;
	}
	resethostcachemasks();
	if (ping_whole ? (all ? ui_t - ping_new < 1 : wait < (got ? 9 : 20)) : (all ? ui_t - ping_new < 0.5 : wait < (got ? 2.7 : 5))) return;      // still coming in
	if (!ping_whole) ping_back = ui_t + 3;
	if (!got) { PingDone("No server answered your ping - is UDP blocked?"); return; }
	a = ""; b = "";
	for (i = 0; i < ping_n; i++) {
		if (ping_ms[i] < 0) continue;      // (the brain keeps what it had)
		r = strcat("{\"", ping_proxy[i] ? "proxy_id\":" : "region\":\"", ping_id[i], strcat(ping_proxy[i] ? "" : "\"", ",\"median_ms\":", ftos(ping_ms[i]), ",\"replies\":1,\"probes\":1}"));
		if (ping_proxy[i]) b = strcat(b, b == "" ? "" : ",", r); else a = strcat(a, a == "" ? "" : ",", r);
	}
	ping_phase = 3; Call(RQ_PINGS, "POST", "/api/pings", strcat("{\"results\":[", a, "],\"proxies\":[", b, "]}"));
};

// --- what it says, taken in

const float CAP_MIN = 10, CAP_MAX = 250;      // (the API's)
float me_cap;      // MAX PING
string me_always, me_never;      // your choice per server over it, every continent's: "|se|de2|"
float(string set, string r) SetHas = { return strstrofs(set, strcat("|", r, "|")) >= 0; };
string(string set, string r) SetDrop = { return strreplace(strcat("|", r, "|"), "|", set); };
string(float a) SetOf = { local float i, n; local string s, r; s = "|"; n = JLen(a); for (i = 0; i < n; i++) { r = json_get_string(JAt(a, i)); if (r && Clean(r, "_-") && !SetHas(s, r)) s = strcat(s, r, "|"); } return s; };
string(string set) SetJson = { return set == "|" ? "[]" : strcat("[\"", strreplace("|", "\",\"", substring(set, 1, strlen(set) - 2)), "\"]"); };
void(float d) TakeWay = {      // where you're matched, as your account has it now
	if (JS(d, "pref_continent") != "" && JS(d, "pref_continent") != api_continent) { api_continent = JS(d, "pref_continent"); PingDrop(); }
	me_cap = JF(d, "ping_cap_ms"); me_always = SetOf(J(d, "allowed_regions")); me_never = SetOf(J(d, "blocked_regions")); Stale("/api/pings/");
};
float me_ask;      // to be asked who you are again
void(float d) TakeMe = {
	me_name = JS(d, "username"); me_nick = Latin(JS(d, "ingame_nick")); me_avatar = JS(d, "avatar_id"); me_country = strtolower(JS(d, "country"));
	me_elo = JF(d, "elo"); me_id = JF(d, "id"); me_admin = JF(d, "is_admin"); me_frame = JS(d, "frame_id"); me_cover = JS(d, "cover_id"); me_title = JS(d, "title_id"); me_state = 1; me_ask = 0; me_cap = JF(d, "ping_cap_ms"); me_always = SetOf(J(d, "allowed_regions")); me_never = SetOf(J(d, "blocked_regions"));
	api_continent = JS(d, "pref_continent");
	if (api_continent == "") {      // never chosen one: the brain's guess, as the website offers it
		api_continent = JS(d, "suggested_continent");
		if (api_continent == "") api_continent = "eu";
		Call(RQ_SETUP, "POST", "/api/me/matchmaking", strcat("{\"continent\":\"", api_continent, "\",\"ping_cap_ms\":", ftos(max(38, JF(d, "ping_cap_ms"))), "}"));
	}
	StandingAsk();
	Call(RQ_WHERE, "GET", "/api/regions", "null");
};
void(float d) TakeStats = {
	local float m, i, a, b, n;
	local string s;
	a = J(d, "modes");
	for (m = 0; m < MODES; m++) {
		b = J(a, ModeId(m));
		st_elo[m] = JF(b, "elo"); st_w[m] = JF(b, "wins"); st_l[m] = JF(b, "losses"); st_rank[m] = JF(b, "rank");
		st_streak[m] = JF(b, "streak"); st_played[m] = JF(b, "played"); st_qwlr[m] = JF(b, "qwlr");
		b = J(b, "recent"); n = JLen(b); s = "";
		for (i = 0; i < n; i++) s = strcat(s, json_get_float(JAt(b, i)) ? "W" : "L");
		st_recent[m] = s;
	}
	st_known = 1;
};
void(float d) TakeGames = {
	local float a, i, j, n, g, p, team, f1, f2, k;
	a = J(d, "items"); n = min(JLen(a), GAMES);
	for (i = 0; i < n; i++) {
		g = JAt(a, i); team = 1; f1 = 0; f2 = 0;
		p = J(g, "players"); k = JLen(p);
		for (j = 0; j < k; j++) {
			if (JF(JAt(p, j), "team") == 1) f1 += JF(JAt(p, j), "frags"); else f2 += JF(JAt(p, j), "frags");
			if (JS(JAt(p, j), "username") == me_name) team = JF(JAt(p, j), "team");
		}
		gm_won[i] = JF(g, "won"); gm_mode[i] = ModeOf(JS(g, "plain_mode")); gm_map[i] = JS(g, "map");
		gm_score[i] = team == 2 ? strcat(ftos(f2), "-", ftos(f1)) : strcat(ftos(f1), "-", ftos(f2));
	}
	gm_n = n;
};
string vo_disc;                 // your team's channel on Discord, "" none (a duel, no Discord on your account, the server has none)
string(string s) DiscordUrl = {      // "discord://discord.com/channels/<server>/<channel>", two ids and nothing more, as the address the browser takes (and hands to the app)
	local float i, c, sl; if (substring(s, 0, 31) != "discord://discord.com/channels/") return ""; s = substring(s, 31, 99); sl = 0;
	for (i = 0; i < strlen(s); i++) { c = str2chr(s, i); if (c == 47 && i && !sl) sl = i; else if (c < 48 || c > 57) return ""; }
	return (sl && sl < strlen(s) - 1 && strlen(s) < 48) ? strcat("https://discord.com/channels/", s) : "";
};
float fin_id;                   // the match its end's been asked after
float done_id;                  // its result seen: an answer still on its way may tell of it again
void() MatchDone = { done_id = ss_id; ss_id = 0; api_tag = ""; SetState(Q_IDLE); AskState(RQ_NOW, 0); };
void() RouteTake = { local float i; ss_route = ""; ss_route_name = "DIRECT"; for (i = 0; i < rt_n; i++) if (rt_key[i] == rt_mine && rt_addr[i] != "") { ss_route = rt_addr[i]; ss_route_name = strtoupper(rt_label[i]); } };
void(float d) TakeArranged;     // (room.qc)
void(float d) TakeSession = {
	local float a, b, i, j, n, k, team, me, vc, vw;
	local string s, status;
	if (JF(d, "id") != ss_id) { ss_id = JF(d, "id"); MatchFresh(); oc_kind = 0; vo_disc = ""; }
	if (J(d, "my_voice_link")) vo_disc = DiscordUrl(JS(d, "my_voice_link"));      // (not every answer has it)
	status = JS(d, "status");
	ss_mode = ModeOf(JS(d, "mode")); ss_qp = JF(d, "quick_play");
	ss_bestof = bound(1, JF(d, "bestof"), SERIES); ss_fixed = JS(d, "series_format") == "fixed";
	team = JF(d, "my_team"); ss_team = team; ss_region = JS(d, "region"); me = JF(d, "my_user_id");
	// everyone, your side first, you first of it
	a = J(d, "players"); n = min(JLen(a), PLAYERS); pl_n = 0;
	for (k = 0; k < 3; k++) {
		for (i = 0; i < n; i++) {
			b = JAt(a, i);
			j = JF(b, "user_id") == me ? 0 : JF(b, "team") == team ? 1 : 2;
			if (j != k) continue;
			pl_id[pl_n] = JF(b, "user_id"); pl_team[pl_n] = JF(b, "team"); pl_cap[pl_n] = JF(b, "is_captain"); pl_name[pl_n] = JS(b, "username"); pl_elo[pl_n] = JF(b, "elo"); pl_ranked[pl_n] = JF(b, "ranked");
			pl_ready[pl_n] = JF(b, "ready"); pl_me[pl_n] = k == 0; pl_on[pl_n] = JF(b, "connected_at") != 0;
			s = JS(b, "avatar_id");
			if (pl_avatar[pl_n] != s || s == "") { pl_avatar[pl_n] = s; pl_cell[pl_n] = AvatarCell(s); }
			pl_n++;
		}
		if (k == 1) pl_us = pl_n;
	}
	t_ready_win = JF(d, "ready_window"); t_vote_win = max(1, JF(d, "vote_window"));
	if (J(d, "ready_deadline_in")) t_ready = ui_t + JF(d, "ready_deadline_in");
	if (J(d, "vote_deadline_in")) t_vote = ui_t + JF(d, "vote_deadline_in");
	t_conn = J(d, "connect_deadline_in") ? ui_t + JF(d, "connect_deadline_in") : 0;
	// the ballot
	a = J(d, "pool"); po_n = min(JLen(a), POOL); vc = J(d, "vote_counts"); vw = J(d, "vote_weights");
	for (i = 0; i < po_n; i++) {
		s = json_get_string(JAt(a, i)); po_map[i] = s;
		b = J(vc, s); po_pick[i] = JF(b, "picks"); po_ban[i] = JF(b, "bans");
		po_weight[i] = J(vw, s) ? JF(vw, s) : 1; po_mine[i] = 0;
	}
	a = J(d, "my_votes"); n = JLen(a);
	for (i = 0; i < n; i++) {
		b = JAt(a, i); s = JS(b, "map");
		for (j = 0; j < po_n; j++) if (po_map[j] == s) po_mine[j] = JS(b, "kind") == "pick" ? 1 : -1;
	}
	picks_max = JF(d, "picks_per_player"); bans_max = JF(d, "bans_per_player"); vote_sent = 0;
	ChancesMoved();
	// the series
	a = J(d, "series_maps"); sr_n = min(JLen(a), SERIES); sr_us = 0; sr_them = 0;
	for (i = 0; i < sr_n; i++) {
		b = JAt(a, i); sr_map[i] = JS(b, "map"); k = JF(b, "winner_team");
		sr_win[i] = !k ? 0 : k == team ? 1 : 2; sr_mid[i] = JF(b, "match_id"); sr_ff[i] = JF(b, "forfeit");
		if (sr_win[i] == 1) sr_us++; else if (sr_win[i] == 2) sr_them++;
		sr_fus[i] = JF(b, team == 2 ? "t2_frags" : "t1_frags"); sr_fthem[i] = JF(b, team == 2 ? "t1_frags" : "t2_frags");
	}
	if (!sr_n && JS(d, "chosen_map") != "") { sr_n = 1; sr_map[0] = JS(d, "chosen_map"); sr_win[0] = 0; }
	GeApply();
	ss_server = JS(d, "server_host");
	if (ss_server != "") ss_server = strcat(ss_server, ":", ftos(JF(d, "server_port")));
	ss_token = JS(d, "my_match_token"); ss_city = City(JS(d, "region"));
	// the way there: direct, or through the proxy picked
	a = J(d, "my_routes"); n = min(JLen(a), ROUTES); rt_n = 0; rt_mine = JS(d, "my_route");
	for (i = 0; i < n; i++) {
		b = JAt(a, i); rt_key[rt_n] = JS(b, "key"); rt_label[rt_n] = JS(b, "label"); rt_ms[rt_n] = Nil(J(b, "ms")) ? -1 : JF(b, "ms");
		rt_addr[rt_n] = JS(b, "host") == "" ? "" : strcat(JS(b, "host"), ":", ftos(JF(b, "port"))); rt_n++;
	}
	RouteTake(); TakeArranged(d);
	ss_report = JF(d, "recorded_match_id");
	ss_end_title = JS(d, "my_end_title"); ss_end_body = JS(d, "my_end_body");
	ss_delta = JF(d, "my_elo_delta"); ss_delta_known = json_get_value_type_raw(J(d, "my_elo_delta")) != json_get_value_type_raw(0);
	ss_status = status;
	if (ar_on && J(d, "my_lobby_state") && JS(d, "my_lobby_state") != "joined" && status != "finished" && status != "aborted") { ss_id = 0; SetState(queued ? Q_SEARCH : Q_IDLE); return; }      // a lobby you're not in: not held in it
	if (decl_id == ss_id && status == "ready_check") { SetState(queued ? Q_SEARCH : Q_IDLE); return; }      // (turned down: it may not have heard yet)
	if (status == "ready_check") SetState(pl_ready[0] ? Q_READY : Q_FOUND);
	else if (status == "banning") SetState(Q_LOBBY);
	else if (status == "active" && q_state == Q_OVER && ge_over && ge_id == ss_id) {}      // (over by the game's word: the brain's is on its way)
	else if (status == "spawning" || status == "active") {
		if (front_id != ss_id && !mocked) { front_id = ss_id; if (q_state != Q_INGAME && (ss_custom || ar_on)) BringToFront(); }
		if ((start_id == ss_id || been_in == ss_id) && q_state < Q_FOUND) { drawn_t0 = -1; scr = SCR_PLAY; SetState(Q_INGAME); }      // come back to it, the client just started: its room, REJOIN yours to press
		if (q_state != Q_INGAME) {      // (the draw's shown first: MatchTick goes on to the game)
			k = (q_state >= Q_FOUND && q_state <= Q_LOBBY); SetState(Q_LOBBY);
			if (!drawn_t0 && sr_n) drawn_t0 = k ? ui_t : max(0.01, ui_t - 30);      // (no vote seen here, a Custom game's round: its reveal's long gone)
		}
	}
	else {
		if (q_state != Q_OVER) {
			if (!mocked && (been_in != ss_id && start_id != ss_id)) { MatchDone(); return; }      // (over, and you've not been in its game: nothing to look back on)
			SetState(Q_OVER);
		}
		if (fin_id != ss_id) { fin_id = ss_id; StandingAsk(); }
	}
};
string() MatchName;            // (match.qc)
void(float d) OutcomeTake = {      // your match called off (d: how the brain has it), or gone from under you (0)
	local float game, you, n; local string s;
	game = q_state == Q_INGAME; you = JS(d, "my_end_fault") == "you";
	oc_cool = J(d, "my_cooldown_until_in") ? ui_t + JF(d, "my_cooldown_until_in") : 0; oc_ban = J(d, "my_queue_ban_until_in") ? ui_t + JF(d, "my_queue_ban_until_in") : 0;
	if (q_state < Q_FOUND && !(decl_id == ss_id && you && (oc_cool || oc_ban))) return;      // (turned down: told only of what it cost you)
	oc_title = JS(d, "my_end_title"); if (oc_title == "") oc_title = d ? "Match called off" : "Match no longer available";
	oc_body = JS(d, "my_end_body"); if (oc_body == "") oc_body = d ? "It couldn't go ahead." : "It isn't there any more, or it isn't yours.";
	oc_kick = MatchName(); for (n = 0; n < sr_n && sr_win[n]; n++) {}
	if (game && n < sr_n) { s = strcat("  -  MAP ", ftos(n + 1), " OF ", ftos(sr_n)); oc_kick = strcat(oc_kick, s); }
	oc_kind = (game || !d || you || oc_cool || oc_ban) ? OC_VERDICT : OC_NOTICE; oc_at = ui_t; oc_go = 0; oc_up = oc_kind == OC_VERDICT;
	Sound("back"); print("QWLeague: ", oc_title, ". ", oc_body, "\n");
};
void(float d) TakeEvents;      // (people.qc)
void() MatchTick;              // (match.qc)
void() WtStop;                  // (watch.qc)
void(float b) TakeOld = { old_say = JS(b, "say"); old_do = JS(b, "do"); old_at = JS(b, "at"); };
void(float d, float live) TakeState = {
	local float q, s, a, b, i, n;
	local string st;
	TakeEvents(J(d, "events")); if (JS(d, "me") != "") api_me = JS(d, "me");
	TakeOld(J(d, "old"));
	b = J(d, "stats"); api_crowd = JS(d, "crowd"); crowd_at = ui_t;
	if (b) {
		a = J(b, "by_mode"); s = J(J(b, "quick_play"), "by_mode");
		for (i = 0; i < MODES; i++) { waiting_solo[i] = JF(a, ModeId(i)); waiting_qp[i] = JF(s, ModeId(i)); }
		waiting_known = 1; mm_enabled = JF(b, "matchmaking_enabled");
	}
	if (JF(d, "same")) { if (Unseen()) MatchTick(); return; }      // (nothing else new: what you've done since is known here)
	q = J(d, "queue"); st = JS(q, "status");
	s = J(d, "session"); if (s && JF(s, "id")) ping_join = 0;
	if (!ping_join) { for (i = 0; i < 13; i++) in_q[i] = 0; queued = 0; }      // (a search still to be sent, its pings first: as it was asked for)
	if (st == "waiting" && !ping_join) {
		a = J(q, "modes"); n = JLen(a); s = JF(q, "quick_play");
		for (i = 0; i < n; i++) in_q[ModeOf(json_get_string(JAt(a, i))) + (s ? QP : 0)] = 1;
		a = J(q, "qp_modes"); n = JLen(a);
		for (i = 0; i < n; i++) in_q[ModeOf(json_get_string(JAt(a, i))) + QP] = 1;
		for (i = 0; i < 13; i++) queued += in_q[i];
		q_joined = J(q, "joined_at_in") ? ui_t + JF(q, "joined_at_in") : ui_t;
	}
	s = J(d, "session");
	i = JS(s, "status") == "active" ? JF(s, "id") : 0; if (!st_heard) { st_heard = 1; start_id = i; } else if (start_id != JF(s, "id")) start_id = 0;
	if (s && JF(s, "id") == done_id && (JS(s, "status") == "finished" || JS(s, "status") == "aborted")) s = 0;
	if (JF(d, "gone") && JF(d, "gone") == ss_id) { if (q_state >= Q_FOUND && q_state <= Q_INGAME) OutcomeTake(0); ss_id = 0; }
	if (s && JS(s, "status") == "aborted") { if (JF(s, "id") == ss_id) OutcomeTake(s); done_id = JF(s, "id"); ss_id = 0; s = 0; }
	if (s && JF(s, "id")) {
		if (wt_on) WtStop();
		if (st == "waiting" && JS(s, "status") != "active") { ss_id = 0; SetState(Q_SEARCH); }   // (the last one's called off, searching again)
		else TakeSession(s);
	}
	else SetState((st == "waiting" || ping_join) ? Q_SEARCH : Q_IDLE);
	api_tag = JS(d, "tag");
	if (Unseen()) MatchTick();
};
void(float any) PingNone = {      // not measured: the search goes on what the brain had of yours (any), or not at all
	local float i;
	if (!ping_join) return; ping_join = 0; if (any) { QueueSend(); return; }
	for (i = 0; i < 13; i++) in_q[i] = 0;
	queued = 0; SetState(Q_IDLE); Say(ping_error);
};
void(string data, float bytes) PotgDemo;
void(float which, string data, float bytes) ReplayAnswer;      // (clips.qc)
void(float d) PotgPick;
const float DOC_FIRST = 100;
float(float id, float tree, float ok, float d) DocAnswer;     // (pages.qc)
void(float id) DocLost;
void(float ok, float d, string err) MfSaved;     // (matchset.qc)
void(float id, float status, string data, float bytes) URI_Get_Callback = {
	local float doc, d, ok;
	TimeGoes();
	if (id >= RQ_REPLAY && id < 1000000) { ReplayAnswer(id - RQ_REPLAY, status == 0 ? data : "", bytes); return; }
	if (id == RQ_DEMO) { PotgDemo(status == 0 ? data : "", bytes); return; }
	doc = 0;
	if (status == 0 && data) doc = json_parse(data);
	ok = doc ? JF(doc, "ok") : 0;
	d = J(doc, "data");
	if (id == RQ_STATE) {
		api_polling = 0;
		if (JF(d, "over")) { api_retry = ui_t + 3; json_free(doc); return; }      // (a newer one's out: not at once again, they'd chase each other)
	}
	if (id == RQ_HL) { pg_fail = doc ? 0 : 1; if (doc) { PotgPick(doc); json_free(doc); } return; }      // (answered as it is, not wrapped)
	if (mocked && !(mock_docs && id >= 100)) { if (doc) json_free(doc); return; }
	if (!doc) {
		api_down = 1; api_retry = ui_t + 3;
		if (id == RQ_CODE || id == RQ_PASS) { si_state = 0; si_error = "Can't reach QWLeague."; si_t0 = ui_t; }
		if ((id == RQ_TARGETS + ping_gen && ping_phase == 1) || id == RQ_PINGS) PingDone("Can't reach QWLeague.");
		if (id == RQ_FRESH) PingNone(0);
		if (id == RQ_MMSAVE) MfSaved(0, 0, "Can't reach QWLeague.");
		if (id == RQ_SETUP) { me_ask = 1; Say("Can't reach QWLeague."); }      // (what's shown wasn't taken, perhaps)
		if (id == RQ_ACT) { vote_sent = 0; decl_id = 0; Say("Can't reach QWLeague."); AskState(RQ_NOW, 0); }      // (what it said may not have come through: see how it is)
		if (id >= DOC_FIRST) DocLost(id);
		return;
	}
	api_down = 0;
	if (!ok && JF(doc, "code") == 401 && id == RQ_STATE && ui_t - api_signed < LONG_POLL + 2) { json_free(doc); return; }      // (the last sign-in's, still out as this one began)
	if (!ok && JF(doc, "code") == 401 && id != RQ_POLL && id != RQ_CODE && id != RQ_PASS) {
		if (api_token != "" && id != RQ_OUT) { api_token = ""; SignOut(); si_error = "Signed out. Sign in again."; }
		json_free(doc);
		return;
	}
	if (JF(doc, "code") == 426) TakeOld(J(d, "old"));
	if (id == RQ_STATE || id == RQ_NOW) {
		if (ok) TakeState(d, id == RQ_STATE);
		else api_retry = ui_t + 3;
	}
	else if (id == RQ_CODE) {
		if (ok) {
			si_device = JS(d, "device_code"); si_code = JS(d, "user_code"); si_url = JS(d, "url");
			si_every = max(2, JF(d, "interval")); si_poll = ui_t + si_every; si_state = 2; si_t0 = ui_t;
			print("QWLeague: sign in at ", si_url, " with the code ", si_code, "\n");
		}
		else { si_state = 0; si_t0 = ui_t; si_error = JS(doc, "error"); }
	}
	else if (id == RQ_PASS) {
		if (ok) { api_token = JS(d, "token"); KeepToken(); si_state = 0; api_signed = ui_t; Sound("confirm"); SignedIn(); }
		else { si_state = 0; si_error = JF(doc, "code") == 401 ? "That email and password don't match an account." : JS(doc, "error"); }
	}
	else if (id == RQ_POLL) {
		if (!ok) { si_state = 0; si_t0 = ui_t; si_error = JS(doc, "error"); }
		else if (JS(d, "status") == "ok") { api_token = JS(d, "token"); KeepToken(); si_state = 0; api_signed = ui_t; Sound("confirm"); SignedIn(); }
		else if (JS(d, "status") == "expired") si_state = 3;
	}
	else if (id >= 1000000 || (id >= DOC_FIRST && id < DOC_FIRST + 88)) {
		if (DocAnswer(id, doc, ok, d)) return;       // (kept: a page draws from it)
	}
	else if (id == RQ_ME && ok) TakeMe(d);
	else if (id == RQ_STATS && ok) TakeStats(d);
	else if (id == RQ_GAMES && ok) TakeGames(d);
	else if (id == RQ_WHERE && ok) TakeWhere(d);
	else if (id >= RQ_TARGETS && id < RQ_TARGETS + 8) { if (id == RQ_TARGETS + ping_gen && ping_phase == 1) { if (ok) PingTargets(d); else PingDone(JS(doc, "error")); } }
	else if (id == RQ_PINGS) PingDone(ok ? "" : JS(doc, "error"));
	else if (id == RQ_FRESH) PingNone(ok && !Nil(J(d, "best_ms")));
	else if (id == RQ_MMSAVE) MfSaved(ok, d, JS(doc, "error"));
	else if (id == RQ_SETUP) { if (ok) Stale("/api/pings/"); else { Say(JS(doc, "error")); Call(RQ_ME, "GET", "/api/me", "null"); } }
	else if (id == RQ_ACT) {
		if (!ok) { decl_id = 0; Say(JS(doc, "error")); }
		vote_sent = 0;
		AskState(RQ_NOW, 0);
	}
	json_free(doc);
	if (ping_phase == 2 && Unseen()) { PingRead(); if (ping_phase == 2 && (id == RQ_NOW || ui_t - ping_wake > 2)) { ping_wake = ui_t; AskState(RQ_NOW, -1); } }
	if (id == RQ_STATE && ok) Poll();       // from here, not from a frame: it goes on with the window minimised
};

void() ApiTick = {
	if (mocked) return;
	if (!api_booted) {
		api_booted = 1;
		if (api_for != "" && api_for != ApiBase()) api_token = "";      // (another site's: not shown to this one)
		if (api_token != "") SignedIn(); else scr = SCR_SIGNIN;
	}
	if (api_token != "") {
		if (!api_polling && ui_t >= api_retry) { if (!me_state || me_ask) Call(RQ_ME, "GET", "/api/me", "null"); Poll(); api_retry = ui_t + 3; }
		if (CrowdUp() && !crowd_out && ui_t - crowd_at > 4) { crowd_at = ui_t; AskState(RQ_NOW, 0); }      // (PLAY come to with a poll out that doesn't wait for it)
		if (ping_phase == 2 && ui_t - ping_look >= (ping_whole ? 0.5 : 0.1)) PingRead();
		if (ping_back && ui_t > ping_back && !ping_phase && clientstate() != 2) { ping_back = 0; localcmd("sb_refresh\n"); }
		return;
	}
	if (scr != SCR_SIGNIN || !menu_open) return;
	if (si_state == 2 && ui_t >= si_poll) {
		si_poll = ui_t + si_every;
		Post(RQ_POLL, "/api/menu/login/poll", strcat("{\"device_code\":\"", si_device, "\"}"));
	}
};

// --- what the player does

void() QueueSend = {        // the search as in_q has it now
	local float i, solo, qp;
	local string a, b;
	a = ""; b = ""; solo = 0; qp = 0;
	for (i = 0; i < MODES; i++) {
		if (in_q[i]) { a = strcat(a, solo ? ",\"" : "\"", ModeId(i), "\""); solo++; }
		if (in_q[i + QP]) { b = strcat(b, qp ? ",\"" : "\"", ModeId(i), "\""); qp++; }
	}
	if (!solo && !qp) { Act("/api/queue/leave", "null"); return; }
	if (solo) Act("/api/queue/join", strcat("{\"modes\":[", a, "],\"quick_play_modes\":[", b, "]}"));
	else Act("/api/queue/join", strcat("{\"modes\":[", b, "],\"quick_play\":true}"));
};
float(float q) OvAsk;           // (overlap.qc) a game of yours near: asked about first
void(float q) QueueStart;
void(float q) QueueToggle = { if (q_state == Q_IDLE && OvAsk(q)) return; QueueStart(q); };
void(float q) QueueStart = {
	local float i;
	if (q_state != Q_IDLE && q_state != Q_SEARCH) return;
	in_q[q] = !in_q[q];
	queued = 0;
	for (i = 0; i < 13; i++) queued += in_q[i];
	alert = "";
	if (queued && q_state == Q_IDLE) q_joined = ui_t;
	SetState(queued ? Q_SEARCH : Q_IDLE);
	ping_join = (queued && !mocked && !PingFresh()); if (ping_join) PingStart(); else QueueSend();
};
void() QueueCancel = {
	local float i;
	for (i = 0; i < 13; i++) in_q[i] = 0;
	queued = 0; ping_join = 0;
	Sound("back");
	SetState(Q_IDLE);
	Act("/api/queue/leave", "null");
};
string(string what) SessionPath = { return strcat("/api/session/", ftos(ss_id), "/", what); };
void() Ready = {
	if (q_state != Q_FOUND) return;
	pl_ready[0] = 1;
	Sound("confirm");
	SetState(Q_READY);
	Act(SessionPath("ready"), "null");
};
void() Decline = { Sound("back"); Act(SessionPath("decline"), "null"); if (!ar_on) decl_id = ss_id; if (mocked || !ar_on) SetState(Q_IDLE); };
void(float m, float kind) Vote = {
	if (vote_sent || drawn_t0 || m >= po_n || (!mocked && VoteLeft() <= 0)) return;
	if (po_mine[m] != kind && (po_mine[m] || Mine(kind) >= (kind > 0 ? picks_max : bans_max))) return;
	Sound("tick");
	if (mocked) {
		if (po_mine[m] == kind) kind = 0;
		if (po_mine[m] > 0) po_pick[m] = po_pick[m] - 1; else if (po_mine[m] < 0) po_ban[m] = po_ban[m] - 1;
		if (kind > 0) po_pick[m] = po_pick[m] + 1; else if (kind < 0) po_ban[m] = po_ban[m] + 1;
		po_mine[m] = kind; po_weight[m] = pow(7, po_pick[m] - po_ban[m]);
		ChancesMoved();
		return;
	}
	vote_sent = 1;
	Act(SessionPath("vote"), strcat("{\"map\":\"", po_map[m], "\",\"kind\":\"", kind > 0 ? "pick" : "ban", "\"}"));
};
