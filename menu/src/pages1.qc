// HOME, LADDER (its rankings and statistics), ACTIVE GAMES, RECENT GAMES, SCHEDULE: after the client's
// qwl_page_home.c, _ladder.c, _stats.c, _active.c, _recent.c and _schedule.c, drawn straight from the
// brain's answers.

const float P_LSORT = 40;      // the statistics' column
const float P_LCAT = 41;
const float P_LVIEW = 42;
const float P_LPAGE = 43;
const float P_LGOME = 44;
const float P_LPLAY = 45;
const float P_RPAGE = 46;
const float P_REMPTY = 47;
const float P_SDAY = 48;
const float P_SKIND = 49;

string continents = "EUROPE|NORTH AMERICA|OCEANIA|SOUTH AMERICA";
string continent_ids = "eu|na|oce|sa";
string(string mode) ModeUp = { return mode == "4on4x" ? "4ON4 X" : mode == "2on2at" ? "2ON2 TEAM" : mode == "4on4at" ? "4ON4 TEAM" : strtoupper(mode); };

// --- HOME

string(float slot, float node, string k) SoonOn = {
	local float s;
	s = SecsIn(slot, node, k);
	return s < 21600 ? Until(s) : DDayB(On(node, k));
};
void(vector p, vector z, string art, float mode, string tag, float live, string title, string sub, string right, float id) HomeTile = {
	local float k, aw, ah, rw, tw, s;
	local vector ap;
	k = HotK(id); rw = 0;
	if (right != "") { THead(); rw = max(64, TextW(right, 22) + 16); }
	Grow(id, p, z); Hit(id, p, z);
	Card(p, z, '0.082 0.090 0.114', 1);
	if (mode < 0) {
		aw = max(z_x, z_y * 16 / 9) * (1 + 0.05 * k); ah = aw * 9 / 16; ap = V2(p_x + (z_x - aw) / 2, p_y + (z_y - ah) / 2);
		RoundPic(p, z, ap, V2(aw, ah), art, Mix('0.604 0.604 0.635', C_WHITE, k), RAD);
	}
	else ModeArt(mode, p, z, p + V2(z_x * 0.35, 0), V2(z_x * 0.65, z_y), ui_t, !Hot(id), 1);
	PicT(p + V2(0, z_y * 0.3), V2(z_x, z_y * 0.7), "ramp", C_BLACK, 0.92);
	if (live) LiveBadge(p + V2(12, 12), 16);
	else if (tag != "") { tw = LabelW(tag, 8, 0.25) + 16; Nine(p + V2(12, 12), V2(tw, 16), 5, "rr-accent", C_WHITE, 1); LabelIn(p + V2(12, 12), V2(tw, 16), tag, 8, 0.25, CENTER, C_WHITE); }
	tf = F_DISP; ttr = 0.02; TextAt(V2(p_x + 14, p_y + z_y - 34 - CapH(19)), Fit(title, 19, z_x - 28 - rw), 19, C_WHITE);
	LabelFit(V2(p_x + 14, p_y + z_y - 22), sub, 9, 0.2, z_x - 28, C_FG2);
	if (right != "") { THead(); TextIn(V2(p_x, p_y + z_y - 36 - CapH(22)), V2(z_x - 14, CapH(22) + 4), right, 22, RIGHT, C_WHITE); }
	Fill(p + V2(0, z_y - 3), V2(z_x * k, 3), C_ACCENT, 1);
	GrowEnd();
};
void(vector p, float w, string label, float n, string all, float id) HomeHead = {
	Label(p, label, 12, 0.3, C_WHITE);
	if (n) Label(p + V2(LabelW(label, 12, 0.3) + 10, 0), ftos(n), 12, 0.3, C_ACCENT);
	PanelLink(p + V2(w, 1), all, id);
	Pic(p + V2(0, CapH(12) + 10), V2(w, 2), "line-fade", 0.55);
};
string(float m, float s) UpName = {      // an upcoming game's side; a draft's: its captain
	local string n;
	if (JS(m, "type") == "draft") n = JS(JAt(J(m, "captains"), s - 1), "username"); else { m = J(m, s == 1 ? "side1" : "side2"); n = JS(J(m, "clan"), "name"); if (n == "") n = JS(J(m, "player"), "username"); }
	return n == "" ? "TBD" : n;
};
float(float s, float g) UpAhead = { return JS(g, "status") == "live" || (JS(g, "status") == "upcoming" && SecsIn(s, g, "scheduled_at") > -60); };
string(float g) LiveTitle = {
	local float a, b, t;
	t = J(g, "tournament"); if (!t || !J(t, "clan1")) t = J(g, "prac");
	if (t && JS(J(t, "clan1"), "name") != "") return strcat(JS(J(t, "clan1"), "team"), "  VS  ", JS(J(t, "clan2"), "team"));
	a = J(g, "team1"); b = J(g, "team2");
	if (JLen(a) == 1 && JLen(b) == 1) return strcat(JS(JAt(a, 0), "username"), "  VS  ", JS(JAt(b, 0), "username"));
	return strcat(ModeUp(JS(g, "mode")), "  -  ", ftos(JLen(a) + JLen(b)), " PLAYERS");
};
void(vector p, float w, float e) NewsCard;      // (people.qc)
void() HomePage = {
	local float m, x, y, w, h, e, o, i, n, pw, s, a, g, id, b, se, live, tn, k;
	local vector p, z, v;
	local string t, u;
	m = max(48, CW * 0.06);
	Fill('0 0 0', V2(CW, CH), C_BLACK, 1);
	w = max(CW, CH * 1672 / 941) * 0.68; h = w * 941 / 1672;
	PicC(CW / 2, CH / 2, w, h, "home-bg", C_WHITE, OutCubic(Clamp01(PageT() / 0.55)));
	PicT('0 0 0', V2(CW * 0.5, CH), "hwash", C_BLACK, 0.7);
	Embers('0 0 0', V2(CW, CH), 56, Arrive(PageT(), 0.1, 0.55));
	y = BAR_H + 70;
	for (i = 0; i < 4; i++) {
		e = Arrive(PageT(), 0.15 + i * 0.08, 0.55); o = PushA(e); x = m - 36 * (1 - e);
		if (i == 0) { Label(V2(x, y), "NEW SEASON  -  NOW LIVE", 13, 0.35, C_ACCENT); y += 28; }
		if (i == 1) { tf = F_DISP; ttr = 0.02; TextAt(V2(x, y), "FIRE AT WILL", 64, C_WHITE); y += CapH(64) + 20; }
		if (i == 2) { Label(V2(x, y), "SEASON 2", 26, 0.08, C_ACCENT); y += CapH(26) + 22; }
		if (i == 3) {
			Fill(V2(x, y), V2(56, 3), C_ACCENT, 1);
			y += 18 + Para(V2(x, y + 18), "A fresh ranked ladder in 1on1, 2on2 and 4on4. New maps join the pool, the vote decides what's played, and every match earns runes toward this season's covers, frames and avatars. Climb before it ends.", 15, min(480, CW * 0.4), 22, C_FG);
		}
		PopA(o);
	}
	e = Arrive(PageT(), 0.47, 0.55);
	NewsCard(V2(m - 36 * (1 - e), y + 40), min(480, CW * 0.4), e);
	// what's on, down the right
	pw = min(400, CW * 0.3); e = Arrive(PageT(), 0.1, 0.55); o = PushA(e);
	p = V2(CW - pw + 40 * (1 - e), BAR_H); z = V2(pw, PB - BAR_H);
	PicT(p - V2(180, 0), V2(180, z_y), "edge-glare-r", '0.043 0.043 0.055', 1);
	Fill(p, z, '0.043 0.043 0.055', 1); Fill(p, V2(1, z_y), C_WHITE, 0.055);
	Clip(p + V2(1, 0), z);
	v = p + V2(24, 24 - sc_pos); w = pw - 48;
	s = Get("/api/active-games", 15); a = J(D(s), "items"); n = JLen(a); se = Arrive(PageT(), 0.2, 0.55); b = PushA(se);
	HomeHead(v + V2(20 * (1 - se), 0), w, "LIVE NOW", n, "ALL GAMES", Do(A_GO, "", SCR_ACTIVE)); v_y += 30;
	if (!a) { Fetching(v, V2(w, 60), s, "GAMES"); v_y += 60; }
	else if (!n) { BodyIn(v, V2(w, 40), "No games on right now.", 12, LEFT, C_DIM); v_y += 40; }
	for (i = 0; i < min(n, 3); i++) {
		g = JAt(a, i); id = Do(A_GO, "", SCR_ACTIVE); t = JS(g, "current_map"); u = JS(g, "live_status");
		HomeTile(v, V2(w, 100), HasShot(t) ? Shot(t) : "mapshot/_none", -1, "", 1, LiveTitle(g), strcat(ModeUp(JS(g, "mode")), "  -  ", t, u != "" ? strcat("  -  ", u) : ""),
		         strcat(ftos(json_get_float(JAt(J(g, "series_score"), 0))), " - ", ftos(json_get_float(JAt(J(g, "series_score"), 1)))), id);
		v_y += 110;
	}
	v_y += 26 - (n ? 10 : 0); PopA(b);
	s = Get("/api/tournaments?limit=20&offset=0", 60); a = J(D(s), "items"); n = JLen(a); se = Arrive(PageT(), 0.3, 0.55); b = PushA(se); tn = 0;
	for (i = 0; i < n; i++) if (JS(JAt(a, i), "status") != "completed") tn++;
	HomeHead(v + V2(20 * (1 - se), 0), w, "TOURNAMENTS", min(tn, 4), "ALL", Do(A_GO, "", SCR_TOURN)); v_y += 30;
	if (!a) { Fetching(v, V2(w, 60), s, "TOURNAMENTS"); v_y += 60; }
	else if (!tn) { BodyIn(v, V2(w, 40), "No tournaments coming up.", 12, LEFT, C_DIM); v_y += 40; }
	k = 0;
	for (live = 1; live >= 0; live--) for (i = 0; i < n && k < 4; i++) {
		g = JAt(a, i); t = JS(g, "status");
		if (t == "completed" || (t == "active") != live) continue;
		k++; id = Do(A_GO, JS(g, "slug"), SCR_EVENT);
		u = live ? "IN PROGRESS" : (t == "signup" && JF(g, "signup_closes_at")) ? strcat("SIGNUP CLOSES ", SoonOn(s, g, "signup_closes_at")) : JF(g, "starts_at") ? strcat("STARTS ", SoonOn(s, g, "starts_at")) : "COMING UP";
		HomeTile(v, V2(w, 88), "", ModeOf(JS(g, "mode")), t == "signup" ? "SIGN UP" : "", live, strtoupper(JS(g, "name")), strcat(ModeUp(JS(g, "mode")), "  -  ", u), JF(g, "team_count") ? strcat(ftos(JF(g, "team_count")), " TEAMS") : "", id);
		v_y += 98;
	}
	v_y += 26 - (k ? 10 : 0); PopA(b);
	s = Get("/api/upcoming", 60); a = J(D(s), "items"); n = JLen(a); se = Arrive(PageT(), 0.4, 0.55); b = PushA(se); k = 0;
	for (i = 0; i < n; i++) k += UpAhead(s, JAt(a, i));
	HomeHead(v + V2(20 * (1 - se), 0), w, "UPCOMING", min(k, 7), "SCHEDULE", Do(A_GO, "", SCR_SCHEDULE)); v_y += 30; k = 0;
	for (i = 0; i < n && k < 7; i++) {
		g = JAt(a, i); if (!UpAhead(s, g)) continue;
		k++; id = Do(A_GO, "", SCR_SCHEDULE); live = JS(g, "status") == "live";
		Grow(id, v, V2(w, 46)); Hit(id, v, V2(w, 46)); Box(v, V2(w, 46), Mix(C_BOX, C_BOXHOT, HotK(id))); if (live) WashLeft(v, V2(w, 46), C_ACCENT, 0.08, w * 0.5);
		tf = F_DISP; ttr = 0.02; t = strtoupper(strcat(UpName(g, 1), "  VS  ", UpName(g, 2))); TextAt(v + V2(16, 10), Fit(t, 13, w - 32), 13, C_WHITE);
		LabelFit(v + V2(16, 36 - CapH(8)), strcat(live ? "LIVE" : SoonOn(s, g, "scheduled_at"), "  -  ", JS(g, "type") == "prac" ? strcat(ModeUp(JS(g, "mode")), " PRACTICE") : JS(J(g, "tournament"), "name")), 8, 0.2, w - 32, live ? C_ACCENT : C_FG2);
		GrowEnd(); v_y += 52;
	}
	if (!a) { Fetching(v, V2(w, 60), s, "MATCHES"); v_y += 60; }
	else if (!k) { BodyIn(v, V2(w, 40), "Nothing booked yet.", 12, LEFT, C_DIM); v_y += 40; }
	PopA(b); ClipEnd();
	sc_max = max(0, v_y + sc_pos + 24 - PB);
	if (sc_max - sc_pos > 1) PicT(p + V2(1, z_y - 60), V2(z_x, 60), "ramp", '0.043 0.043 0.055', 1);
	PopA(o);
};

// --- LADDER

float ld_mode, ld_win, ld_me;
var float st_by = 2; float st_least, st_page, st_catn;      // (the efficiency, the most first)
float se_off;      // none's on: CURRENT stands first of them
string() LadderSeasons = {      // the dropdown's: the one on now, then the old ones
	local float a, i, n;
	local string s;
	a = J(D(Get("/api/seasons", 600)), "items"); n = JLen(a); s = ""; se_off = n > 0;
	for (i = 0; i < n; i++) { s = strcat(s, i ? "|" : "", strcat("SEASON ", ftos(JF(JAt(a, i), "number")))); if (JF(JAt(a, i), "active")) se_off = 0; }
	if (se_off) return strcat("CURRENT|", s);
	i = JF(J(D(Get("/api/season", 300)), "season"), "number"); return s != "" ? s : i ? strcat("SEASON ", ftos(i)) : "SEASON";
};
float(string opt, float from) SeasonPicked = {      // the id picked in a dropdown of them, the first at `from`; 0 the one on now
	local float a, i;
	LadderSeasons(); i = Opt(opt) - from - se_off; if (i < 0) return 0;
	a = JAt(J(D(Get("/api/seasons", 600)), "items"), i);
	return (!a || JF(a, "active")) ? 0 : JF(a, "id");
};
float() LadderSeason = { return SeasonPicked("lseason", 0); };
void(float id, vector p, vector z, float r, float rank, float me) LadderRow = {
	local float cy, x1, x2, x3, x4, t, x, w, g, ranked, top;
	local vector pc, tc;
	local string s;
	ranked = JF(r, "ranked"); t = TierOf(JF(r, "elo")); tc = ranked ? TierRGB(t) : C_SUBDUED;
	pc = !ranked ? C_FG : rank == 1 ? C_GOLD : rank == 2 ? '0.831 0.847 0.871' : rank == 3 ? '0.816 0.541 0.322' : C_FG;
	Grow(id, p, z);
	x = p_x + z_x; p_x = SnapU(p_x); z_x = SnapU(x) - p_x; x = p_y + z_y; p_y = SnapU(p_y); z_y = SnapU(x) - p_y;      // (on whole pixels, its pieces with it)
	x1 = SnapU(p_x + 66); x2 = SnapU(x1 + 176); x3 = SnapU(x2 + z_y); x4 = SnapU(x3 + 380); cy = p_y + z_y / 2;
	Box(p, z, me ? '0.180 0.102 0.090' : Hot(id) ? C_BOXHOT : C_BOX);
	Card(p, V2(x1 - p_x, z_y), pc, 1); x = SnapU(p_x + 4); Fill(V2(x, p_y), V2(x1 - x, z_y), pc, 1);
	THead(); TextIn(p, V2(x1 - p_x, z_y), ranked ? ftos(rank) : "?", rank >= 100 ? 22 : 28, CENTER, C_INK);
	if (ranked) TierBadge(V2(x1 + 14, cy - 18), 36, t, 0); else Pic(V2(x1 + 14, cy - 18), V2(36, 36), "tier-unranked", 1);
	THead(); TextIn(V2(x1 + 60, p_y), V2(x2 - x1 - 74, z_y), ranked ? Thousands(JF(r, "elo")) : "-", 21, RIGHT, ranked ? C_WHITE : C_DIM);
	Face(V2(x2, p_y), z_y, JS(r, "avatar_id"), 0);
	top = cy - (CapH(17) + 9 + CapH(9)) / 2; s = JS(r, "username"); tf = F_DISP; ttr = 0.02; TextAt(V2(x3 + 16, top), s, 17, C_WHITE);
	w = TextW(s, 17) + 7; w += Flag(V2(x3 + 16 + w, top + CapH(17) / 2), 11, JS(r, "country"));
	if (me) { x = x3 + 22 + w; Nine(V2(x, top + CapH(17) / 2 - 6.5), V2(LabelW("YOU", 7, 0.12) + 10, 13), 3, "rr-accent", C_WHITE, 1); LabelIn(V2(x, top + CapH(17) / 2 - 6.5), V2(LabelW("YOU", 7, 0.12) + 10, 13), "YOU", 7, 0.12, CENTER, C_WHITE); }
	Label(V2(x3 + 16, top + CapH(17) + 9), ranked ? TierName(t) : "IN PLACEMENT", 9, 0.3, tc);
	x = p_x + z_x - 18 - FormW(20); Form(x, cy, 20, FormOf(J(r, "form")));
	g = JF(r, "wins") + JF(r, "losses"); x -= 40;
	THead(); TextIn(V2(x - 240, p_y), V2(240, z_y), strcat(ftos(g ? floor(100 * JF(r, "wins") / g + 0.5) : 0), "% WIN RATE"), 15, RIGHT, C_WHITE);
	x -= 200; Record(x, cy, 15, JF(r, "wins"), JF(r, "losses"));
	x -= 120; THead(); TextIn(V2(x - 240, p_y), V2(240, z_y), strcat(ftos(JF(r, "matches")), " GAMES PLAYED"), 15, RIGHT, C_WHITE);
	if (me) Nine(p, z, RAD, "rim-accent", C_WHITE, 1);
	Hit(id, p, z);
	GrowEnd();
};
string st_keys0 = "rank|rating|efficiency|avg_frags|kd|best_spree|best_quad_run|matches";
string st_keys1 = "rl_taken|rl_enemy_kills|rl_dropped|rl_xfer|lg_taken|lg_enemy_kills|lg_dropped|lg_xfer";
string st_keys2 = "item_ra|item_ya|item_ga|item_mh|item_quad|item_pent|item_ring";
string(float c) StatKeys = { return c == 0 ? st_keys0 : c == 1 ? st_keys1 : st_keys2; };
string(float c) StatHeads = { return c == 0 ? "RANK|QWLR|EFF %|AVG FRAGS|K/D|FRAGSTREAK|QUAD SPREE|MATCHES" : c == 1 ? "TAKEN|KILLS|DROPPED|TRANSFERS|TAKEN|KILLS|DROPPED|TRANSFERS" : "items/red-armor|items/yellow-armor|items/green-armor|items/mega-health|items/quad|items/pent|items/ring"; };
float(float node, string k) StatOf = {      // a row's figure: some lie a level or two down
	local string a;
	a = substring(k, 0, 3);
	if (substring(k, 0, 5) == "item_") return J(J(node, "items"), substring(k, 5, 9));
	if (a == "rl_" || a == "lg_") return J(J(J(node, "control"), substring(k, 0, 2)), substring(k, 3, 20));
	return J(node, k);
};
string(string k, float node) StatSay = {      // ...as it's said
	local float v;
	v = StatOf(node, k); if (Nil(v)) return k == "rank" ? "?" : "-";
	v = json_get_float(v);
	if (k == "rank") return strcat("#", ftos(v));
	if (k == "efficiency") return strcat(ftos(floor(v + 0.5)), "%");
	return Fixed(v, (k == "rating" || k == "kd") ? 2 : (k == "best_spree" || k == "best_quad_run" || k == "matches") ? 0 : 1);
};
string(string path, string key, float least, float page) StatPath = { return strcat(path, "&sort=", key, strcat("&order=", least ? "asc" : "desc", strcat("&limit=25&offset=", ftos(page * 25)))); };
string sh_path; float sh_ok, sh_cat, sh_by, sh_least, sh_page, sh_d;      // the board on show: the last one in, till the one asked for is, its leaders with it (sorting it doesn't blink it)
string(float c) StatLeads = { return c == 0 ? "efficiency|avg_frags|kd|best_spree" : c == 1 ? "rl_taken|rl_enemy_kills|lg_taken|lg_enemy_kills" : "item_ra|item_mh|item_quad|item_pent"; };
void(string path, float tourn) StatsFollow = {
	local float s, i, k, ok; local string l;
	if (path != sh_path) { sh_path = path; sh_ok = 0; }
	if (tourn && !st_catn && !st_by) { st_by = 2; st_least = 0; }      // (a tournament has no ranks)
	s = Get(StatPath(path, Part(StatKeys(st_catn), st_by), st_least, st_page), 60); ok = D(s) != 0; l = StatLeads(st_catn);
	for (i = 0; i < 4; i++) { k = Get(StatPath(path, Part(l, i), 0, 0), 60); if (!D(k) && doc_st[k] != 3) ok = 0; }
	if (sh_ok) for (k = 0; k < 3; k++) if (k != st_catn) { l = StatLeads(k); for (i = 0; i < 4; i++) Get(StatPath(path, Part(l, i), 0, 0), 60); }      // (the other categories': picking one waits on its page alone)
	if (!ok && !(doc_st[s] == 3 && !D(s))) return;
	if (!sh_ok && ok) view_t0 = max(view_t0, ui_t);
	sh_ok = ok; sh_cat = st_catn; sh_by = st_by; sh_least = st_least; sh_page = st_page;
};
float(float x, float y, float w, string path, float tourn) StatsTable = {      // the leaders, then the table; path up to its sort. Where it ends.
	local float s, a, i, k, n, nc, cw, cx, id, r, cy, best, v, h, row, o, e, x0, tx, skip, total, place, px, ry;
	local string keys, heads, key, t, lk, ln;
	StatsFollow(path, tourn);
	if (!sh_ok) { sh_d = 0; Fetching(V2(x, y), V2(w, FETCH), Get(StatPath(path, Part(StatKeys(st_catn), st_by), st_least, st_page), 60), "STATISTICS"); return y + FETCH; }
	keys = StatKeys(sh_cat); heads = StatHeads(sh_cat); nc = Parts(keys); skip = (tourn && !sh_cat); s = Get(StatPath(path, Part(keys, sh_by), sh_least, sh_page), 60); if (D(s)) sh_d = D(s); a = J(sh_d, "items"); n = JLen(a); total = JF(sh_d, "total");
	if (!n) { st_page = 0; o = PushA(ViewIn(1, 0, 0.55)); EmptyPanel(V2(x, y), V2(w, NOTE), "NO STATISTICS YET", tourn ? "They appear here once the first match has been played." : strcat("A player is listed after ", ftos(max(1, JF(sh_d, "min_maps"))), " maps played in the season."), 0, ""); PopA(o); return y + NOTE; }
	lk = StatLeads(sh_cat);
	ln = sh_cat == 0 ? "MOST EFFICIENT|TOP FRAGGER|BEST K/D|LONGEST STREAK" : sh_cat == 1 ? "RL TAKEN|RL KILLS|LG TAKEN|LG KILLS" : "RED ARMOR|MEGA HEALTH|QUAD DAMAGE|PENTAGRAM";
	h = 96 * W; cw = (w - 3 * 14 * W) / 4;
	for (i = 0; i < 4; i++) {
		key = Part(lk, i); r = JAt(J(D(Get(StatPath(path, key, 0, 0), 60)), "items"), 0); if (r && Nil(StatOf(r, key))) r = 0; e = ViewIn(i, 0.05, 0.55); o = PushA(e);
		cx = x + i * (cw + 14 * W); row = y + 14 * W * (1 - e); id = r ? Do(A_PLAYER, JS(r, "username"), 0) : 0;
		if (id) Grow(id, V2(cx, row), V2(cw, h)); Box(V2(cx, row), V2(cw, h), (id && Hot(id)) ? C_BOXHOT : C_BOX);
		if (r) Face(V2(cx + 16 * W, row + 16 * W), 64 * W, JS(r, "avatar_id"), 0); else Disc(cx + 48 * W, row + 48 * W, 32 * W, C_S3, 1);
		tx = cx + 96 * W; px = cx + cw - tx - 12 * W; ry = row + (h - CapH(12 * W) - CapH(34 * W) - CapH(20 * W) - 22 * W) / 2; LabelFit(V2(tx, ry), Part(ln, i), 12 * W, 0.16, px, C_DIM); ry += CapH(12 * W) + 11 * W;
		THead(); TextAt(V2(tx, ry), r ? StatSay(key, r) : "-", 34 * W, C_WHITE); ry += CapH(34 * W) + 11 * W;
		if (r) { NameFit(V2(tx, ry), JS(r, "username"), 20 * W, px, C_FG2); Hit(id, V2(cx, row), V2(cw, h)); GrowEnd(); } PopA(o);
	}
	y += h + 22 * W;
	// the headings: the families over them; each sorts
	o = PushA(ViewIn(2, 0.05, 0.55)); cw = min(131 * W, w * 0.64 / (nc - skip)); x0 = x + w - 8 * W - (nc - skip) * cw;
	t = sh_cat == 0 ? "LADDER:1|RATING:1|COMBAT:3|RECORDS:2|GAMES:1" : sh_cat == 1 ? "ROCKET LAUNCHER  -  A MAP:4|LIGHTNING GUN  -  A MAP:4" : "ARMOR & HEALTH  -  A MAP:4|POWERUPS  -  A MAP:3";
	cx = x0;
	for (i = skip; i < Parts(t); i++) {
		key = Part(t, i); k = strlen(key); v = stof(substring(key, k - 1, 1));
		LabelIn(V2(cx, y), V2(v * cw, 24 * W), substring(key, 0, k - 2), 12 * W, 0.2, CENTER, C_FAINT);
		if (i > skip) Fill(V2(cx, y + 4 * W), V2(1, 52 * W), C_WHITE, 0.055);
		cx += v * cw;
	}
	y += 24 * W;
	LabelIn(V2(x, y), V2(70 * W, 38 * W), "#", 13.5 * W, 0.06, CENTER, C_DIM); LabelIn(V2(x + 136 * W, y), V2(120 * W, 38 * W), "PLAYER", 13.5 * W, 0.06, LEFT, C_DIM);
	if (tourn) LabelIn(V2(x0 - 240 * W, y), V2(120 * W, 38 * W), "TEAM", 13.5 * W, 0.06, LEFT, C_DIM);
	for (i = skip; i < nc; i++) {
		cx = x0 + (i - skip) * cw; id = Do(P_LSORT, "", i); t = Part(heads, i); k = (sh_cat == st_catn && i == st_by); px = 13.5 * W;
		if (sh_cat == 2) { h = 33 * W * (1 + 0.1 * HotK(id)); v = h * stof(Part("1.34|1.34|1.34|1.02|0.72|0.95|0.96", i)); PicC(cx + cw / 2, y + 19 * W, v, h, t, C_WHITE, 1); TipAt(id, Part("RED ARMOR|YELLOW ARMOR|GREEN ARMOR|MEGA HEALTH|QUAD DAMAGE|PENTAGRAM|RING", i), V2(cx, y), V2(cw, 38 * W)); }
		else {
			tx = (!sh_cat && i == 1) ? QwlrIconW(px) : 0; v = min(LabelW(t, px, 0.06), cw - 30 * W - tx); if (tx) QwlrIcon(cx + (cw - v - tx) / 2, y + 19 * W, px, 1);
			LabelFit(V2(cx + (cw - v - tx) / 2 + tx, y + 19 * W - CapH(px) / 2), t, px, 0.06, v + 1, k ? C_HOT : Hot(id) ? C_WHITE : C_DIM); v += tx;
		}
		if (k) PicT(V2(cx + cw / 2 + v / 2 + 5 * W, y + 16.25 * W), V2(11 * W, 5.5 * W), st_least ? "icon-caret-up" : "icon-caret-down", C_HOT, 1);
		Hit(id, V2(cx, y), V2(cw, 38 * W));
	}
	PopA(o); y += 38 * W; h = 52 * W;
	for (row = 0; row < n; row++) {
		if (y > CH || y + h < 0) { y += h + 6 * W; continue; }
		r = JAt(a, row); id = Do(A_PLAYER, JS(r, "username"), 0); e = ViewIn(3 + min(row, 12), 0.035, 0.5); o = PushA(e); place = sh_page * 25 + row + 1;
		tx = JS(r, "username") == me_name; ry = SnapU(y + 10 * W * (1 - e)); cy = ry + h / 2;
		Grow(id, V2(x, ry), V2(w, h)); Box(V2(x, ry), V2(w, h), tx ? '0.180 0.102 0.090' : Hot(id) ? C_BOXHOT : C_BOX);
		if (sh_cat == st_catn && st_by >= skip) Fill(V2(x0 + (st_by - skip) * cw, ry + 1), V2(cw, h - 2), '0.200 0.141 0.122', 1);
		PanelLeft(V2(x, ry), V2(w, h), 70 * W, st_least ? C_FG : PlaceRGB(place, C_FG));
		THead(); TextIn(V2(x, ry), V2(70 * W, h), ftos(place), (place >= 1000 ? 18 : 24) * W, CENTER, C_INK);
		Face(V2(x + 84 * W, cy - 18 * W), 36 * W, JS(r, "avatar_id"), 0);
		v = NameFit(V2(x + 136 * W, cy - CapH(24 * W) / 2), JS(r, "username"), 24 * W, (tourn ? x0 - 240 * W : x0) - x - 186 * W, C_WHITE);
		Flag(V2(x + 148 * W + v, cy), 15 * W, JS(r, "country"));
		if (tourn) { t = strtoupper(JS(r, "team_name")); THead(); TextAt(V2(x0 - 240 * W, cy - CapH(18 * W) / 2), t == "" ? "-" : Fit(t, 18 * W, 224 * W), 18 * W, C_FG2); }
		for (i = skip; i < nc; i++) {
			key = Part(keys, i); t = StatSay(key, r); v = json_get_float(StatOf(r, key)); best = 0;
			if (t != "-" && t != "?" && n > 1 && key != "rank" && key != "rl_dropped" && key != "lg_dropped" && v > 0) { best = 1; for (k = 0; k < n; k++) if (json_get_float(StatOf(JAt(a, k), key)) > v) { best = 0; k = n; } }
			THead(); TextIn(V2(x0 + (i - skip) * cw, ry), V2(cw, h), t, 20 * W, CENTER, (t == "-" || t == "?") ? C_FAINT : key == "rating" ? QwlrRGB(v) : best ? C_HOT : C_FG);
			if (best) { THead(); PicT(V2(x0 + (i - skip + 0.5) * cw + TextW(t, 20 * W) / 2 + 5 * W, cy - 6.5 * W), V2(13 * W, 13 * W), "icon-star-fill", C_GOLD, 1); }
		}
		if (tx) Nine(V2(x, ry), V2(w, h), RAD, "rim-accent", C_WHITE, 1);
		Hit(id, V2(x, ry), V2(w, h)); GrowEnd(); PopA(o);
		y += h + 6 * W;
	}
	y += 10 * W;
	if (total > 25) {
		LabelIn(V2(x, y), V2(w / 2, 42 * W), strcat(ftos(sh_page * 25 + 1), " - ", ftos(sh_page * 25 + n), strcat(" OF ", Thousands(total), " PLAYERS")), 12 * W, 0.2, LEFT, C_DIM);
		if (sh_page > 0) Button(Do(P_LPAGE, "", sh_page - 1), V2(x + w - 248 * W, y), V2(120 * W, 42 * W), BTN_MUTED, "PREV");
		if (sh_page * 25 + n < total) Button(Do(P_LPAGE, "", sh_page + 1), V2(x + w - 120 * W, y), V2(120 * W, 42 * W), BTN_MUTED, "NEXT");
		y += 42 * W;
	}
	return y;
};
string() LadderPath = { local float season; season = LadderSeason(); return strcat("/api/leaderboard?mode=", ModeId(pg_tab[SCR_LADDER]), "&region=", strcat(Part(continent_ids, Opt("lregion")), season ? strcat("&season_id=", ftos(season)) : "", "&limit=200")); };
void() LadderPage = {
	local float m, w, y, fy, s, a, n, i, d, season, x, o, e, id, lh, ry, shown, me, left, span;
	local string region, t, q, mode;
	m = Margin(); w = CW - 2 * m; ld_mode = pg_tab[SCR_LADDER]; mode = ModeId(ld_mode); region = Part(continent_ids, Opt("lregion")); season = LadderSeason();
	s = Get(LadderPath(), 45); d = D(s); a = J(d, "items"); n = JLen(a);
	o = PushA(HeadIn_(0, 0, 0.6)); y = BAR_H + 26;
	i = J(D(Get("/api/season", 300)), "season");
	t = Part(LadderSeasons(), Opt("lseason")); if (!season) t = JF(i, "number") ? strcat("SEASON ", ftos(JF(i, "number"))) : D(Get("/api/season", 300)) ? "OFF SEASON" : "SEASON";
	Label(V2(m, y), strcat(t, "  -  ", Part(continents, Opt("lregion"))), 12, 0.3, C_ACCENT); y += CapH(12) + 14;
	if (!season && JF(i, "ends_at")) {
		left = SecsIn(Get("/api/season", 300), i, "ends_at"); span = left - SecsIn(Get("/api/season", 300), i, "starts_at"); e = span > 0 ? Clamp01(1 - left / span) : 1;
		LabelR(m + w, y + 6, left <= 0 ? "ENDING NOW" : left <= 172800 ? strcat("ENDS IN ", Count(ceil(left / 3600), "HOUR", "HOURS")) : strcat("ENDS IN ", Count(ceil(left / 86400), "DAY", "DAYS")), 11, 0.3, C_WHITE);
		Fill(V2(m + w - 280, y + 30), V2(280, 5), C_S3, 1); Fill(V2(m + w - 280, y + 30), V2(280 * e, 5), C_ACCENT, 1);
	}
	tf = F_DISP; ttr = 0.02; TextAt(V2(m, y), strcat(ModeLabel(ld_mode), Opt("lview") ? " STATISTICS" : " LADDER"), 56, C_WHITE); y += CapH(56) + 14;
	if (Opt("lview")) { i = sh_ok ? sh_d : 0; t = i ? strcat(JF(i, "total") == 1 ? "1 PLAYER" : strcat(Thousands(JF(i, "total")), " PLAYERS"), "  -  AT LEAST ", ftos(JF(i, "min_maps")), " MAPS PLAYED") : ""; }
	else t = doc_st[s] == 3 ? "STANDINGS UNAVAILABLE" : !d ? "LOADING..." : strcat("TOP ", ftos(n), "  -  ", strcat(Thousands(JF(d, "total")), " RANKED", season ? "  -  FINAL STANDINGS" : ""));
	Label(V2(m, y), t, 11, 0.3, C_DIM); y += CapH(11) + 26; PopA(o);
	o = PushA(HeadIn_(1, 0.06, 0.6)); fy = y;
	x = m + PickRow(V2(m, y), 40, "RANKINGS|STATISTICS", Opt("lview"), P_LVIEW, "") + 22;
	if (!Opt("lview")) Field("ladder", V2(x, y), V2(340, 40), "SEARCH A PLAYER");
	else { if (x + PickW("GENERAL|WEAPON CONTROL|ITEM CONTROL", 40) > m + w - 424) { x = m; y += 52; } pick_soft = 1; PickRow(V2(x, y), 40, "GENERAL|WEAPON CONTROL|ITEM CONTROL", st_catn, P_LCAT, ""); }
	PopA(o); y += 58;
	if (Opt("lview")) {
		ld_win = PB - y; Clip(V2(m - 12, y - 2), V2(w + 24, ld_win + 2));
		e = StatsTable(m, y - sc_pos, w, strcat("/api/stats/players?mode=", mode, "&region=", strcat(region, season ? strcat("&season_id=", ftos(season)) : "")), 0);
		ClipEnd(); sc_max = max(0, e + sc_pos + 24 * W - PB);
	}
	else {
		ld_win = PB - 76 - y; lh = 64; ld_me = -1; q = strtolower(Fld("ladder"));
		if (!d) {
			if (doc_st[s] == 3) Fetching(V2(m, y), V2(w, min(ld_win, FETCH)), s, "THE LADDER");
			else for (i = 0; i < 6; i++) {
				e = ViewIn(i, 0.045, 0.5); o = PushA(e); x = m + 40 * (1 - e); ry = y + i * lh;
				Box(V2(x, ry), V2(w, 58), C_BOX); Card(V2(x, ry), V2(66, 58), C_S3, 1); Nine(V2(x + 316, ry + 17), V2(150, 10), 4, "rr-surface-3", C_WHITE, 1); Nine(V2(x + 316, ry + 33), V2(90, 8), 3, "rr-surface-3", C_WHITE, 1);
				left = ui_t * 0.8 - i * 0.08; left -= 1.4 * floor(left / 1.4); if (left < 1) Pic(V2(x - 200 + (w + 400) * left, ry), V2(200, 58), "glow-line", 0.12);
				PopA(o);
			}
			sc_max = 0;
		}
		else if (!n) {
			e = ViewIn(0, 0, 0.6); o = PushA(e); ry = y + 20 * (1 - e); lh = min(ld_win, 300); Box(V2(m, ry), V2(w, lh), C_BOX);
			i = PushA(0.32); ModeArt(ld_mode, V2(m, ry), V2(w, lh), V2(m + w * 0.4, ry), V2(w * 0.6, lh), ui_t, 1, 1); PopA(i);
			Label(V2(m + 56, ry + lh / 2 - 82), strcat(ModeLabel(ld_mode), "  LADDER"), 11, 0.35, ModeRGB(ld_mode));
			tf = F_DISP; ttr = 0.02; TextAt(V2(m + 56, ry + lh / 2 - 56), season ? "NO ONE FINISHED THIS SEASON HERE" : "NO ONE ON THIS LADDER YET", 34, C_WHITE);
			TBody(); TextAt(V2(m + 56, ry + lh / 2 - 14), season ? "No one was ranked on this ladder when the season ended." : strcat("Win your first ranked ", mode, " match to take the top spot."), 13, C_FG2);
			if (!season) Button(Do(P_LPLAY, "", ld_mode), V2(m + 56, ry + lh / 2 + 28), V2(240, 46), BTN_PRIMARY, strcat("PLAY ", ModeLabel(ld_mode)));
			PopA(o); sc_max = 0;
		}
		else {
			Clip(V2(m - 12, y), V2(w + 24, ld_win)); shown = 0;
			for (i = 0; i < n; i++) {
				t = JS(JAt(a, i), "username"); if (q != "" && strstrofs(strtolower(t), q) < 0) continue;
				ry = y - sc_pos + shown * lh; me = t == me_name; if (me) ld_me = shown * lh; shown++;
				if (ry + 58 < y || ry > y + ld_win) continue;
				e = ViewIn(min(shown - 1, 12), 0.05, 0.6); o = PushA(e);
				LadderRow(Do(A_PLAYER, t, 0), V2(m + 48 * (1 - e), ry), V2(w, 58), JAt(a, i), i + 1, me); PopA(o);
			}
			ClipEnd(); sc_max = max(0, shown * lh - 6 - ld_win);
			if (!shown) { e = ViewIn(0, 0, 0.6); o = PushA(e); ry = y + 20 * (1 - e); Box(V2(m, ry), V2(w, 120), C_BOX); HeadC(CW / 2, ry + 36, "NO ONE BY THAT NAME", 16, C_FG); TBody(); t = strcat("No one on this ladder's top ", ftos(n), " holds \"", Fld("ladder"), "\"."); TextAt(V2(CW / 2 - TextW(t, 11) / 2, ry + 64), t, 11, C_DIM); PopA(o); }
			o = PushA(ViewIn(4, 0.05, 0.6)); x = CW / 2 - (170 + 14 + 4 * 44 + 40) / 2; ry = PB - 58;
			Button(Do(P_LGOME, "", 0), V2(x, ry), V2(170, 40), BTN_MUTED, "GO TO ME"); x += 184;
			for (i = 0; i < 4; i++) {
				id = Do(A_SCROLL, "", i == 0 ? -10001 : i == 1 ? -ld_win : i == 2 ? ld_win : -10002);
				Button(id, V2(x, ry), V2(44, 40), BTN_MUTED, ""); e = i == 0 ? 3 : i == 3 ? -3 : 0;
				PicC(x + 22 + e, ry + 20, 16, 16, i > 1 ? "icon-chevron" : "icon-chevron-left", C_WHITE, 1);
				if (e) Fill(V2(x + 22 + (e > 0 ? -8 : 6), ry + 13), V2(2, 14), C_WHITE, 1);
				x += 52 + (i == 1 ? 16 : 0);
			}
			PopA(o);
		}
	}
	o = PushA(HeadIn_(1, 0.06, 0.6));
	Dropdown("lseason", V2(m + w - 412, fy), V2(180, 40), LadderSeasons(), Opt("lseason"), 1);
	Dropdown("lregion", V2(m + w - 220, fy), V2(220, 40), continents, Opt("lregion"), 1);
	PopA(o);
};

// --- ACTIVE GAMES

string(float bestof, string fmt) SeriesLen = { return bestof <= 1 ? "" : strcat(fmt == "fixed" ? "GAME OF " : "BEST OF ", ftos(bestof)); };
void(float g) SidesFrom = {      // the clans of a match, if it's an arranged one
	local float t;
	t = J(g, "tournament"); if (!t || !J(t, "clan1")) t = J(g, "prac");
	SidesOf(J(t, "clan1"), J(t, "clan2"));
	if (sd_name[1] == "" && sd_name[2] == "") sd_clans = 0;
};
string(float g) StreamOf = {
	local float id;
	id = JF(g, "qtv_stream_id");
	return (!Clean(JS(g, "qtv_host"), ".-") || !J(g, "qtv_stream_id") || !id) ? "" : strcat(ftos(id), "@", JS(g, "qtv_host"), strcat(":", ftos(JF(g, "qtv_port") ? JF(g, "qtv_port") : 28000)));
};
float(float g, float t) SideFrags = {
	local float a, i, n, f;
	a = J(g, t == 1 ? "team1" : "team2"); n = JLen(a); f = 0;
	for (i = 0; i < n; i++) f += JF(JAt(a, i), "frags");
	return f;
};
void(float g, float live, float mi, float maps) LiveBoard = {      // the map in progress, or one that's played
	local float a, i, n, t, q, f, u;
	BoardNew(); u = live ? 0 : J(JAt(maps, mi), "player_frags");
	for (t = 1; t < 3; t++) {
		a = J(g, t == 1 ? "team1" : "team2"); n = JLen(a);
		for (i = 0; i < n; i++) { q = JAt(a, i); f = live ? J(q, "frags") : J(u, ftos(JF(q, "user_id"))); if (!Nil(f)) BoardLine(JS(q, "username"), JS(q, "username"), json_get_float(f), t); }      // (only those there's a figure for)
	}
};
float(float p) LadderElo = { return (Nil(J(p, "ranked")) || JF(p, "ranked")) ? JF(p, "elo") : 0; };      // (none in their placement games: not told)
float(vector p, float w, float g, float t) LiveSide = {      // a side: its name and series score, its players. Its height.
	local float a, n, i, k, cy, x, sc, sw, id, bs, end, pe, was, best;
	local string s;
	sc = json_get_float(JAt(J(g, "series_score"), t - 1)); s = ftos(sc); cy = p_y + 17 * W;
	tf = F_DISP; ttr = 0.02; sw = TextW(s, 28 * W); TextAt(V2(p_x + w - sw, cy - CapH(28 * W) / 2), s, 28 * W, sc > json_get_float(JAt(J(g, "series_score"), 2 - t)) ? C_WHITE : C_DIM);
	x = p_x; if (sd_clans) { ClanTag(V2(x, cy - 11 * W), V2(40 * W, 22 * W), t); x += 50 * W; }
	tf = F_DISP; ttr = 0.06; TextAt(V2(x, cy - CapH(18 * W) / 2), Fit(sd_clans ? sd_name[t] : t == 1 ? "RED" : "BLUE", 18 * W, p_x + w - 16 * W - sw - x), 18 * W, JF(g, "tournament_fixture_id") ? C_WHITE : SideRGB(t));
	a = J(g, t == 1 ? "team1" : "team2"); n = JLen(a); p_y += 40 * W; was = 99999;
	for (k = 0; k < n; k++) {      // the most points first
		best = -1;
		for (i = 0; i < n; i++) { pe = LadderElo(JAt(a, i)) - i * 0.01; if (pe < was && (best < 0 || pe > LadderElo(JAt(a, best)) - best * 0.01)) best = i; }
		if (best < 0) best = k; was = LadderElo(JAt(a, best)) - best * 0.01; i = JAt(a, best);
		Slip(p, V2(w, 34 * W), 0); id = Do(A_PLAYER, JS(i, "username"), 0); cy = p_y + 17 * W; end = p_x + w - 12 * W;
		Face(p + V2(4 * W, 4 * W), 26 * W, JS(i, "avatar_id"), 0);
		if (!J(g, "tournament") || !JF(g, "tournament_fixture_id")) {
			pe = LadderElo(i); s = pe ? ftos(pe) : "-"; tf = F_DISP; ttr = 0.02; sw = TextW(s, 14 * W); TextAt(V2(end - sw, cy - CapH(14 * W) / 2), s, 14 * W, TierRGB(TierOf(pe)));
			bs = 18 * W; if (pe) Pic(V2(end - sw - 8 * W - bs, cy - bs / 2), V2(bs, bs), strcat("tier-", TierName(TierOf(pe))), 1); end -= sw + bs;
		}
		THead(); s = Fit(strtoupper(JS(i, "username")), 14 * W, end - p_x - 56 * W); TextAt(V2(p_x + 40 * W, cy - CapH(14 * W) / 2), s, 14 * W, Hot(id) ? C_HOT : C_WHITE); Hit(id, V2(p_x + 36 * W, p_y), V2(TextW(s, 14 * W) + 8 * W, 34 * W));
		p_y += 38 * W;
	}
	return 46 * W + n * 38 * W;
};
float row_ids[24], row_k[24];      // a row with names on it: how many ids it took last time, how lit it is
float(float slot, float id) RowOn = {      // it's pointed at, or one of its names is
	local float on; if (slot >= 24) return Hot(id);
	on = (Hot(id) || (hit_now > id && hit_now < id + row_ids[slot] && act_k[hit_now - DYN] == A_PLAYER)); row_k[slot] = Ease(row_k[slot], on, ui_dt, 16); return on;
};
void(float slot, float id) RowIds = { if (slot < 24) row_ids[slot] = DYN + act_n - id; };
void(float i, vector p, vector z, float g) ActiveRow = {
	local float id, x, y, n, k, mw, gap, shown, pos, mi, maps, bestof, cy, t, tw, e, dur, w, ic, np;
	local vector c, cz, sp, sz;
	local string s, st, mode;
	np = JLen(J(g, "team1")) + JLen(J(g, "team2")); st = StreamOf(g); id = Do(A_WATCH, st, 0); SidesFrom(g); t = J(g, "tournament"); if (!JF(g, "tournament_fixture_id")) t = 0;
	GrowK(RowOn(i, id), p, z); Hit(id, p, z); Box(p, z, C_BOX); WashLeft(p, z, t ? C_GOLD : C_ACCENT, 0.06, z_x * 0.4);
	if (t) { s = StageOf(t); n = sd_clans; sd_clans = 0; EventBar(p, V2(z_x, 48 * W), JS(t, "name"), s, stg_final); sd_clans = n; p_y += 48 * W; z_y -= 48 * W; }      // (the sides under it name the clans)
	x = p_x + 14 * W; y = p_y + 14 * W; cy = y + 4 * W + CapH(19 * W) / 2; mode = JS(g, "mode");
	if (!t && Nil(J(g, "prac")) && !JF(g, "custom_lobby_id")) {      // Quick Play's, the team ladder's: said (the solo ladder's the rule)
		s = JF(g, "quick_play") ? "QUICK PLAY" : (mode == "2on2at" || mode == "4on4at") ? "TEAM" : "";
		if (s != "") { Label(V2(x, cy - CapH(9 * W) / 2), s, 9 * W, 0.3, s == "TEAM" ? '0.690 0.420 1' : '0.231 0.616 1'); x += LabelW(s, 9 * W, 0.3) + 12 * W; if (s == "TEAM") mode = substring(mode, 0, 4); }
	}
	tf = F_DISP; ttr = 0.08; s = strcat(ModeUp(mode), Nil(J(g, "prac")) ? "" : " PRACTICE"); TextAt(V2(x, cy - CapH(19 * W) / 2), s, 19 * W, ModeRGB(ModeOf(mode))); x += TextW(s, 19 * W) + 12 * W;
	bestof = JF(g, "bestof"); s = SeriesLen(bestof, JS(g, "series_format")); dur = (-JF(g, "started_at_in") + (ui_t - doc_got[Get("/api/active-games", 8)])) / 60;
	s = strcat(s, s != "" ? "  -  " : "", (JF(g, "started_at") && dur > -1) ? strcat(ftos(max(0, floor(dur))), " MIN  -  ") : "", strtoupper(JS(g, "region")));
	Label(V2(x, cy - CapH(8.5 * W) / 2), s, 8.5 * W, 0.25, C_DIM);
	y += 32 * W; y += LiveSide(V2(p_x + 14 * W, y), 380 * W, g, 1) + 10 * W; LiveSide(V2(p_x + 14 * W, y), 380 * W, g, 2);
	// its maps
	maps = J(g, "maps"); mi = JF(g, "current_map_index"); n = bound(1, max(max(bestof, JLen(maps)), mi + 1), SERIES); shown = min(n, 5); gap = 8 * W;
	sp = p + V2(408 * W, 14 * W); sz = V2(z_x - 422 * W, z_y - 28 * W); mw = (sz_x - gap * (shown - 1)) / shown; pos = Reel(i, JF(g, "id"), n, mi, shown);
	Clip(sp, sz);
	for (k = 0; k < n; k++) {
		if (k - pos <= -1 || k - pos >= shown) continue;
		c = sp + V2((k - pos) * (mw + gap), 0); cz = V2(mw, sz_y); s = JS(JAt(maps, k), "map");
		if (k == mi) {
			s = JS(g, "current_map"); MapTile(c, cz, s, ""); tw = LiveBadge(c + V2(12 * W, 8 * W), 18 * W);
			mode = JS(g, "live_status"); if (mode == "") mode = "STARTING"; w = LabelW(mode, 9 * W, 0.25);
			ShadowLabel(c + V2(22 * W + tw, 12 * W), s == "" ? "WARMING UP" : s, 10 * W, 0.3, mw - tw - w - 48 * W, C_WHITE, 0.902);
			ShadowLabel(c + V2(mw - 14 * W - w, 13 * W), mode, 9 * W, 0.25, w + 2, C_WHITE, 0.784);
			LiveBoard(g, 1, k, maps); Board(c, cz, SideFrags(g, 1), SideFrags(g, 2), 0, np > 2, 1);
			Nine(c, cz, 8 * W, "rim-white", C_ACCENT, 0.5 + 0.3 * PulseK());
			e = OutCubic(i < 24 ? row_k[i] : HotK(id));
			if (e > 0.01) {      // WATCH LIVE over it, smaller on a narrow card
				Nine(c, cz, 8 * W, "rr-white", C_BLACK, 0.72 * e); w = PushA(e); s = st != "" ? "WATCH LIVE" : "NO BROADCAST"; tf = F_DISP; ttr = 0.06; x = 26 * W; ic = st != "" ? 0.8 * x + 14 * W : 0; tw = TextW(s, x) + ic; if (tw > mw - 40 * W) x *= (mw - 40 * W) / tw;
				ic = st != "" ? 0.8 * x + 14 * W : 0; y = c_x + (mw - TextW(s, x) - ic) / 2 - 23 * (1 - e);
				if (st != "") PicT(V2(y, c_y + sz_y / 2 - 0.4 * x), V2(0.8 * x, 0.8 * x), "icon-play", C_ACCENT, 1);
				TextAt(V2(y + ic, c_y + (sz_y - CapH(x)) / 2), s, x, st != "" ? C_WHITE : C_DIM); PopA(w);
			}
		}
		else if (JF(JAt(maps, k), "winner_team")) { MapTile(c, cz, s, s); LiveBoard(g, 0, k, maps); Board(c, cz, JF(JAt(maps, k), "result_t1_frags"), JF(JAt(maps, k), "result_t2_frags"), JF(JAt(maps, k), "winner_team"), np > 2, 1); }
		else { w = PushA(0.35); MapTile(c, cz, s, s == "" ? strcat("MAP ", ftos(k + 1)) : s); PopA(w); LabelIn(c, cz, "TO COME", 8.5 * W, 0.3, CENTER, C_DIM); }
	}
	ClipEnd(); ReelArrows(sp, sz, i, n, shown); RowIds(i, id);
	GrowEnd();
};
void() ActivePage = {
	local float x, w, y, s, a, n, i, o, e, h, g, k;
	x = Margin(); w = CW - 2 * x; y = BAR_H + 30 * W - sc_pos; s = Get("/api/active-games", 8); a = J(D(s), "items"); n = JLen(a);
	e = HeadIn_(0, 0, 0.6); o = PushA(e);
	Label(V2(x, y + 8 * W), "LIVE NOW", 9 * W, 0.45, C_ACCENT); THead(); TextAt(V2(x, y + 26 * W + 10 * (1 - e)), "ACTIVE GAMES", 40 * W, C_WHITE);
	TBody(); TextAt(V2(x, y + 78 * W), "The series being played right now. Watch any of them live, right here.", 13 * W, C_DIM);
	if (n) { THead(); TextIn(V2(x, y + 28 * W), V2(w, CapH(30 * W)), ftos(n), 30 * W, RIGHT, C_WHITE); LabelR(x + w, y + 36 * W + CapH(30 * W), n == 1 ? "GAME LIVE" : "GAMES LIVE", 8.5 * W, 0.3, C_DIM); THead(); Disc(x + w - TextW(ftos(n), 30 * W) - 12, y + 28 * W + CapH(30 * W) / 2, 3.4, C_ACCENT, 0.55 + 0.45 * PulseK()); }
	PopA(o); y += 120 * W; sc_max = 0;
	if (!a) { Fetching(V2(x, y), V2(w, FETCH), s, "LIVE GAMES"); return; }
	if (!n) { o = PushA(HeadIn_(1, 0, 0.6)); EmptyPanel(V2(x, y), V2(w, 260 * W), "NO GAMES RUNNING", "Nobody's mid-match right now. Queue up and be the first on the board.", Do(A_GO, "", SCR_PLAY), "FIND A MATCH"); PopA(o); return; }
	for (i = 0; i < n; i++) {
		g = JAt(a, i); k = JLen(J(g, "team1")) + JLen(J(g, "team2")); h = max(250 * W, max(162 * W + k * 38 * W, 88 * W + BoardH(k, k > 2))) + (JF(g, "tournament_fixture_id") ? 48 * W : 0);
		if (y + h > BAR_H && y < CH) { e = ViewIn(min(i, 8), 0.06, 0.55); o = PushA(e); ActiveRow(i, V2(x, y + 14 * W * (1 - e)), V2(w, h), g); PopA(o); }
		y += h + 14 * W;
	}
	ScrollEnd(y);
};

// --- RECENT GAMES

float rc_off;
void(float right, float cy, float n) CommentCount = {
	local float w;
	w = LabelW(ftos(n), 10.5 * W, 0.1); Label(V2(right - w, cy - CapH(10.5 * W) / 2), ftos(n), 10.5 * W, 0.1, C_FG2);
	PicC(right - w - 6 * W - 7.5 * W, cy, 15 * W, 15 * W, "icon-feedback", C_FG2, 1);
};
float pr_n; float pr_node[16]; float pr_rate[16];
void(float a) PlayersByRating = {
	local float i, j, n, r, p;
	n = min(JLen(a), 16); pr_n = 0;
	for (i = 0; i < n; i++) {
		p = JAt(a, i); r = !Nil(J(p, "rating")) ? JF(p, "rating") : -1;
		for (j = pr_n; j > 0 && (pr_rate[j - 1] < r || (pr_rate[j - 1] == r && JF(pr_node[j - 1], "frags") < JF(p, "frags"))); j--) { pr_node[j] = pr_node[j - 1]; pr_rate[j] = pr_rate[j - 1]; }
		pr_node[j] = p; pr_rate[j] = r; pr_n++;
	}
};
void(vector p, vector z, string potm) RatedPlayers = {      // everyone by their rating, on slips; two columns past four
	local float cols, per, cw, i, y, x, lh, av, sh, id, mvp, rw, iw, nw, cy;
	local string s, who;
	Label(p, "QWL RATING", 10 * W, 0.3, C_FG2);
	cols = pr_n > 4 ? 2 : 1; per = ceil(pr_n / cols); cw = (z_x - (cols - 1) * 16 * W) / cols; lh = min(52 * W, (z_y - 26 * W) / max(1, per));
	for (i = 0; i < pr_n; i++) {
		x = p_x + floor(i / per) * (cw + 16 * W); y = p_y + 26 * W + Mod(i, per) * lh; cy = y + lh / 2; sh = lh - 6 * W; av = sh - 8 * W;
		who = JS(pr_node[i], "username"); id = who != "" ? Do(A_PLAYER, who, 0) : 0; if (who == "") who = JS(pr_node[i], "name"); mvp = (potm != "" && who == potm);
		Slip(V2(x, y + 3 * W), V2(cw, sh), mvp); Face(V2(x + 4 * W, cy - av / 2), av, JS(pr_node[i], "avatar_id"), 0);
		s = pr_rate[i] >= 0 ? Fixed(pr_rate[i], 2) : "-"; THead(); rw = TextW(s, av * 0.56); iw = QwlrIconW(av * 0.56);
		TextAt(V2(x + cw - 16 * W - rw, cy - CapH(av * 0.56) / 2), s, av * 0.56, pr_rate[i] >= 0 ? QwlrRGB(pr_rate[i]) : C_FAINT); QwlrIcon(x + cw - 16 * W - rw - iw, cy, av * 0.56, pr_rate[i]);
		nw = cw - av - 34 * W - rw - iw - (mvp ? MvpW(22 * W) + 24 * W : 16 * W); THead(); s = Fit(strtoupper(who), av * 0.5, nw); nw = TextW(s, av * 0.5); TextAt(V2(x + av + 18 * W, cy - CapH(av * 0.5) / 2), s, av * 0.5, Hot(id) ? C_HOT : mvp ? C_GOLD : C_WHITE);
		if (mvp) MvpBadge(x + av + 30 * W + nw, cy, 22 * W);
		if (id) Hit(id, V2(x + av + 14 * W, cy - av / 2), V2(nw + 8 * W, av));
	}
};
float(float m) FeedMaps = { local float a; a = J(m, "games"); if (!a) a = J(m, "maps"); return a; };
void(float gi, float m) FeedBoard = {
	local float a, i, n, p;
	BoardNew(); a = J(gi, "players"); if (!a) a = J(m, "players"); n = JLen(a);
	for (i = 0; i < n; i++) { p = JAt(a, i); BoardLine(JS(p, "username") != "" ? JS(p, "username") : JS(p, "name"), JS(p, "username"), JF(p, "frags"), JF(p, "team")); }
};
float ts_1, ts_2, ts_w;
void(float gi) MapTotals = {      // a played map's sides' frags, and who took it
	local float i;
	ts_1 = 0; ts_2 = 0;
	if (!Nil(J(gi, "result_t1_frags"))) { ts_1 = JF(gi, "result_t1_frags"); ts_2 = JF(gi, "result_t2_frags"); }
	else for (i = 0; i < bl_n; i++) if (bl_t[i] == 1) ts_1 += bl_f[i]; else ts_2 += bl_f[i];
	ts_w = JF(gi, "winner_team"); if (!ts_w) ts_w = ts_1 > ts_2 ? 1 : ts_2 > ts_1 ? 2 : 0;
};
void(float slot, vector p, vector z, float m) RecentRow = {
	local float id, x, k, n, maps, un, un_n, shown, pos, mw, mh, w, sa, sb, t, qp, bestof, o, gi, ser;
	local vector c;
	local string mode, what, s;
	id = Do(A_GO, ftos(JF(m, "id")), SCR_MATCH); SidesFrom(m); t = JF(m, "tournament_fixture_id") ? J(m, "tournament") : 0; qp = JF(m, "quick_play"); mode = JS(m, "plain_mode"); if (mode == "") mode = JS(m, "mode");
	ser = J(m, "series"); maps = FeedMaps(ser ? ser : m); n = max(1, JLen(maps)); bestof = JF(ser ? ser : m, "bestof"); un = J(ser ? ser : m, "unplayed"); un_n = JLen(un);
	GrowK(RowOn(slot, id), p, z); Hit(id, p, z); Box(p, z, C_BOX);
	if (t) { WashLeft(p, z, C_GOLD, 0.05 + 0.05 * row_k[slot], z_x * 0.6); s = StageOf(t); EventBar(p, V2(z_x, 48 * W), JS(t, "name"), s, stg_final); p_y += 48 * W; z_y -= 48 * W; }
	mh = z_y - 32 * W; tf = F_DISP; ttr = 0.08; TextAt(p + V2(16 * W, 22 * W), ModeUp(mode), 20 * W, ModeRGB(ModeOf(mode)));
	what = SeriesLen(bestof, JS(ser ? ser : m, "series_format")); if (JF(m, "prac_id")) what = "PRACTICE"; else if (qp) what = "QUICK PLAY"; if (JF(ser ? ser : m, "forfeit")) what = strcat(what, "  -  FORFEIT");
	LabelFit(p + V2(16 * W, 31 * W + CapH(20 * W)), what, 8.5 * W, 0.25, 160 * W, t ? C_GOLD : qp ? '0.231 0.616 1' : C_DIM);
	if (ser && J(ser, "score")) { sa = json_get_float(JAt(J(ser, "score"), 0)); sb = json_get_float(JAt(J(ser, "score"), 1)); }
	else { sa = 0; sb = 0; for (k = 0; k < n; k++) { gi = maps ? JAt(maps, k) : m; FeedBoard(gi, m); MapTotals(gi); sa += ts_w == 1; sb += ts_w == 2; } }
	sc_tr = 0; sc_mtr = 0.03; Score(p_x + 98 * W, p_y + z_y / 2 + 20 * W, ftos(sa), ftos(sb), "-", 58 * W, 30 * W, 16 * W, SideRGB(1), SideRGB(2));
	x = p_x + 196 * W; Fill(V2(x, p_y + 16 * W), V2(1, mh), C_WHITE, 0.03); x += 16 * W;
	n += un_n; n = min(max(n, bestof), max(3, n)); shown = min(n, 5); mw = 250 * W; pos = Reel(slot, JF(m, "id"), n, -1, shown);
	Clip(V2(x, p_y + 16 * W), V2(shown * 260 * W - 10 * W, mh));
	for (k = 0; k < n; k++) {
		if (k - pos <= -1 || k - pos >= shown) continue;
		c = V2(x + (k - pos) * 260 * W, p_y + 16 * W);
		if (k < max(1, JLen(maps))) { gi = maps ? JAt(maps, k) : m; s = JS(gi, "map"); FeedBoard(gi, m); MapTotals(gi); MapTile(c, V2(mw, mh), s, s); Board(c, V2(mw, mh), ts_1, ts_2, ts_w, bl_n > 2, 0); }
		else { s = k - JLen(maps) < un_n ? json_get_string(JAt(un, k - JLen(maps))) : ""; o = PushA(0.35); MapTile(c, V2(mw, mh), s, s == "" ? strcat("MAP ", ftos(k + 1)) : s); PopA(o); LabelIn(c, V2(mw, mh), "NOT PLAYED", 8.5 * W, 0.3, CENTER, C_DIM); }
	}
	ClipEnd(); ReelArrows(V2(x, p_y + 16 * W), V2(shown * 260 * W - 10 * W, mh), slot, n, shown);
	x += max(3, shown) * 260 * W - 10 * W + 16 * W; Fill(V2(x, p_y + 16 * W), V2(1, mh), C_WHITE, 0.03);
	PlayersByRating(J(m, "players"));
	RatedPlayers(V2(x + 20 * W, p_y + 18 * W), V2(p_x + z_x - x - 36 * W, mh), JS(J(m, "player_of_match"), "username"));
	s = Ago(JF(m, "received_at_in"), On(m, "received_at")); LabelR(p_x + z_x - 16 * W, p_y + 18 * W, s, 10 * W, 0.2, C_DIM);
	if (JF(m, "comment_count")) CommentCount(p_x + z_x - 34 * W - LabelW(s, 10 * W, 0.2), p_y + 18 * W + CapH(10 * W) / 2, JF(m, "comment_count"));
	RowIds(slot, id); GrowEnd();
};
string() RecentPath = {
	local string s;
	s = "/api/matches?limit=20&offset=";
	s = strcat(s, ftos(rc_off), pg_tab[SCR_RECENT] ? strcat("&mode=", ModeId(pg_tab[SCR_RECENT] - 1)) : "", Opt("rregion") ? strcat("&region=", Part(continent_ids, Opt("rregion") - 1)) : "");
	return strcat(s, Opt("rtype") ? strcat("&type=", Part("solo|quickplay|tournament", Opt("rtype") - 1)) : "");
};
float(float m) RecentH = {
	local float maps, n, i, h, ser, p;
	ser = J(m, "series"); maps = FeedMaps(ser ? ser : m); n = JLen(maps); h = 0; p = JLen(J(m, "players"));
	for (i = 0; i < n; i++) h = max(h, BoardH(max(p, JLen(J(JAt(maps, i), "players"))), p > 2));
	if (!n) h = BoardH(p, p > 2);
	return max(176 * W, 84 * W + h) + (JF(m, "tournament_fixture_id") ? 48 * W : 0);
};
void() RecentPage = {
	local float x, w, y, s, a, n, i, j, o, e, h, tot, fy;
	local string day, was;
	x = 68; w = CW - 136; y = SUB_END + 22 * W - sc_pos; fy = y; s = Get(RecentPath(), 30); a = J(D(s), "items"); n = JLen(a); tot = JF(D(s), "total");
	o = PushA(HeadIn_(0, 0, 0.6)); h = y + 20 - CapH(24 * W) / 2; e = x; tf = F_DISP; ttr = 0.06;
	if (Opt("rtype")) { was = Part("SOLO|QUICK PLAY|TOURNAMENT", Opt("rtype") - 1); TextAt(V2(e, h), was, 24 * W, Opt("rtype") == 2 ? '0.231 0.616 1' : Opt("rtype") == 3 ? C_GOLD : '0.690 0.420 1'); e += TextW(was, 24 * W) + 12 * W; }
	was = pg_tab[SCR_RECENT] ? ModeLabel(pg_tab[SCR_RECENT] - 1) : "ALL MODES"; TextAt(V2(e, h), was, 24 * W, C_WHITE); e += TextW(was, 24 * W) + 20 * W;
	if (a) { TextAt(V2(e, h), ftos(tot), 24 * W, C_ACCENT); e += TextW(ftos(tot), 24 * W) + 8 * W; Label(V2(e, h + CapH(24 * W) - CapH(10 * W)), tot == 1 ? "MATCH" : "MATCHES", 10 * W, 0.3, C_DIM); }
	PopA(o); y += 66 * W; sc_max = 0;
	if (!a) Fetching(V2(x, y), V2(w, FETCH), s, "MATCHES");
	else if (!n) {
		o = PushA(HeadIn_(1, 0, 0.6)); if (pg_tab[SCR_RECENT] || Opt("rtype") || Opt("rregion")) EmptyPanel(V2(x, y), V2(w, 260 * W), "NO MATCHES HERE", "Nothing's been played for these filters yet.", Do(P_REMPTY, "", 0), "SHOW ALL MATCHES");
		else EmptyPanel(V2(x, y), V2(w, 260 * W), "NO MATCHES YET", "Nobody's finished a match yet. Queue up and yours lands here first.", Do(A_GO, "", SCR_PLAY), "FIND A MATCH");
		PopA(o);
	}
	else {
		was = "";
		for (i = 0; i < n; i++) {
			e = ViewIn(min(i, 10), 0.05, 0.55); o = PushA(e); day = DKey(On(JAt(a, i), "received_at"));
			if (day != was) {
				if (i) y += 10 * W; tot = 0; for (j = i; j < n && DKey(On(JAt(a, j), "received_at")) == day; j++) tot++;
				h = y + (54 * W - CapH(20 * W)) / 2; tf = F_DISP; ttr = 0.08; TextAt(V2(x + 2 * W, h), DDay(On(JAt(a, i), "received_at")), 20 * W, C_WHITE);
				LabelR(x + w, h, Count(tot, "GAME", "GAMES"), 20 * W, 0.04, C_FG2); y += 54 * W; was = day;
			}
			h = RecentH(JAt(a, i)); if (y + h > BAR_H && y < CH) RecentRow(i, V2(x, y + 14 * W * (1 - e)), V2(w, h), JAt(a, i));
			PopA(o); y += h + 12 * W;
		}
		tot = JF(D(s), "total"); y += 16 * W;
		if (tot > 20 || rc_off) {
			Label(V2(x, y + 12 * W), strcat("SHOWING ", ftos(rc_off + 1), "-", strcat(ftos(rc_off + n), " OF ", ftos(tot), " MATCHES")), 8.5 * W, 0.3, C_DIM);
			o = PushA(rc_off > 0 ? 1 : 0.3); Button(rc_off > 0 ? Do(P_RPAGE, "", -20) : 0, V2(x + w - 228 * W, y), V2(110 * W, 36 * W), BTN_MUTED, "PREV"); PopA(o);
			o = PushA(rc_off + n < tot ? 1 : 0.3); Button(rc_off + n < tot ? Do(P_RPAGE, "", 20) : 0, V2(x + w - 110 * W, y), V2(110 * W, 36 * W), BTN_MUTED, "NEXT"); PopA(o);
			y += 56 * W;
		}
		ScrollEnd(y - 20 * W);
	}
	o = PushA(HeadIn_(0, 0, 0.6)); Dropdown("rtype", V2(x + w - 452, fy), V2(220, 40), "ALL GAME TYPES|SOLO LADDER|QUICK PLAY|TOURNAMENTS", Opt("rtype"), 0);
	Dropdown("rregion", V2(x + w - 220, fy), V2(220, 40), "ALL REGIONS|EU|NA|OCE|SA", Opt("rregion"), 0); PopA(o);
};

// --- SCHEDULE

float sch_day, sch_picked, day_n[8], day_gold[8], day_live[8];
float(string on) DayNo = {      // a date as a count of days
	local float y, m, d, a;
	y = stof(substring(on, 0, 4)); m = stof(substring(on, 5, 2)); d = stof(substring(on, 8, 2));
	if (m < 3) { m += 12; y--; }
	a = 365 * (y - 2000) + floor((y - 2000) / 4) + floor((153 * (m - 3) + 2) / 5) + d;
	return a;
};
float() Today = { return DayNo(cvar_string("qwl_now")); };
string(float no) DateOf = {      // the day `no` days from today, as a date the others read
	local float d, m, y, len, wd;
	local string s;
	s = cvar_string("qwl_now"); y = stof(substring(s, 0, 4)); m = stof(substring(s, 5, 2)); d = stof(substring(s, 8, 2)) + no;
	for (;;) { len = m == 2 ? (Mod(y, 4) ? 28 : 29) : (m == 4 || m == 6 || m == 9 || m == 11) ? 30 : 31; if (d <= len) break; d -= len; m++; if (m > 12) { m = 1; y++; } }
	wd = Mod(Today() + no + 1, 7);
	return strcat(ftos(y), "-", Two(m), strcat("-", Two(d), " 12:00 ", ftos(wd)));
};
float(float m) SchShown = { return pg_tab[SCR_SCHEDULE] == 0 || (pg_tab[SCR_SCHEDULE] == 2) == (JS(m, "type") == "prac"); };
float(float m) SchDay = { return bound(0, DayNo(On(m, "scheduled_at")) - Today(), 7); };
void(float m) SchSides = { SidesOf(J(J(m, "side1"), "clan"), J(J(m, "side2"), "clan")); };
string(float m) SchWhat = { return JS(m, "type") == "prac" ? strcat(ModeUp(JS(m, "mode")), " PRACTICE") : strcat(JS(J(m, "tournament"), "name"), JS(m, "division") != "" ? "  -  " : "", JS(m, "division")); };
string(float m) SchDetail = { local string s; s = JS(m, "type") == "draft" ? "DRAFT CEREMONY" : JS(m, "type") == "official" ? StageText(m) : ""; return s != "" ? s : SeriesLen(JF(m, "bestof"), JS(m, "series_format")); };
void(vector p, vector z, float m, float s, float glow) SchBanner = {
	local float top;
	local string n;
	n = UpName(m, s); top = sd_top[s] >= 0 ? sd_top[s] : s == 1 ? 4 : 13;
	Banner(p, z, n, sd_tag[s] != "" ? sd_tag[s] : substring(n, 0, 1), top, sd_top[s] >= 0 ? sd_bot[s] : top, glow);
};
float(float m) LiveOf = {      // the live game this is
	local float a, i, n;
	a = J(D(Get("/api/active-games", 15)), "items"); n = JLen(a);
	for (i = 0; i < n; i++) if (JF(m, "fixture_id") && JF(JAt(a, i), "tournament_fixture_id") == JF(m, "fixture_id") || JF(m, "prac_id") && JF(JAt(a, i), "prac_id") == JF(m, "prac_id")) return JAt(a, i);
	return 0;
};
string(float m) Casters = {
	local float a, i, n;
	local string s;
	a = J(m, "casters"); n = JLen(a); s = "";
	for (i = 0; i < n; i++) s = strcat(s, i ? ", " : "", JS(JAt(a, i), "username"));
	return s;
};
void(vector p, vector z, float id, vector c, string icon, string label) SchPill = {
	PicT(p - V2(30 * W, 24 * W), z + V2(60 * W, 48 * W), "glow-white", c, 0.15 + 0.2 * HotK(id));
	Nine(p, z, z_y / 2, "rr-white", c, 0.85 + 0.15 * HotK(id)); if (HotK(id) > 0.01) Nine(p, z, z_y / 2, "rr-white", C_WHITE, 0.12 * HotK(id)); PicC(p_x + 30 * W, p_y + z_y / 2, 12 * W, 12 * W, icon, C_WHITE, 1);
	LabelIn(p + V2(44 * W, 0), z, label, 10.5 * W, 0.3, LEFT, C_WHITE); Hit(id, p, z);
};
void(float cx, float cy, float a, float b, float px, float track, float gap) SchScore = {      // the leader white; the mark between is its caller's
	tf = F_DISP; ttr = track; TextAt(V2(cx - gap - TextW(ftos(a), px), cy - CapH(px) / 2), ftos(a), px, a >= b ? C_WHITE : C_FG2); TextAt(V2(cx + gap, cy - CapH(px) / 2), ftos(b), px, b >= a ? C_WHITE : C_FG2);
};
void(vector p, vector z, float slot, float m, float e) SchHero = {
	local float cx, cy, i, live, g, bh, bw, bx, room, t, left, n, x;
	local string s, name;
	p_y += 12 * (1 - e); cx = p_x + z_x / 2; cy = p_y + 122 * W; live = JS(m, "status") == "live"; SchSides(m); g = live ? LiveOf(m) : 0;
	Hit(Do(P_SDAY, "", SchDay(m)), p, z);
	for (i = 1; i < 3; i++) PicC(p_x + z_x * (i == 1 ? 0.24 : 0.76), cy, 880 * W, 480 * W, "glow-white", SideRGB(i), 0.22);
	if (live) PicC(cx, p_y + 50 * W, 480 * W, 240 * W, "glow-white", C_ACCENT, 0.1 + 0.06 * PulseK());
	Pic(p + V2(0, z_y - 1), V2(z_x, 1), "line-fade", 0.5);
	for (i = 1; i < 3; i++) {
		bh = 132 * W; bw = bh / 1.5; bx = i == 1 ? cx - 200 * W - bw : cx + 200 * W; room = z_x / 2 - 270 * W - bw; name = strtoupper(UpName(m, i));
		SchBanner(V2(bx, cy - bh / 2), V2(bw, bh), m, i, 0.25); THead(); name = Fit(name, 40 * W, room); n = JF(J(m, i == 1 ? "side1" : "side2"), "seed"); t = cy - CapH(40 * W) / 2 - (n ? 8 * W : 0); TextAt(V2(i == 1 ? bx - 34 * W - TextW(name, 40 * W) : bx + bw + 34 * W, t), name, 40 * W, C_WHITE);
		if (n) { s = strcat("SEED ", ftos(n)); t += CapH(40 * W) + 12 * W; if (i == 1) LabelR(bx - 34 * W, t, s, 9 * W, 0.3, C_DIM); else Label(V2(bx + bw + 34 * W, t), s, 9 * W, 0.3, C_DIM); }
	}
	if (live) Disc(cx - LabelW("LIVE", 11 * W, 0.5) / 2 - 14 * W, p_y + 20 * W + CapH(11 * W) / 2, 4.5 * W, C_ACCENT, 0.51 + 0.49 * PulseK());
	LabelC(cx, p_y + 20 * W, live ? "LIVE" : "NEXT UP", 11 * W, 0.5, live ? C_HOT : C_FG2); s = SchDetail(m); LabelC(cx, p_y + 42 * W, strcat(SchWhat(m), s != "" ? "  -  " : "", s), 9.5 * W, 0.3, JS(m, "type") == "prac" ? C_DIM : C_GOLD);
	if (g) {
		left = json_get_float(JAt(J(g, "series_score"), 0)); t = json_get_float(JAt(J(g, "series_score"), 1)); SchScore(cx, cy, left, t, 84 * W, 0.02, 36 * W); ttr = 0; TextAt(V2(cx - TextW(":", 56 * W) / 2, cy - CapH(56 * W) / 2 - 4 * W), ":", 56 * W, C_FAINT);
		n = max(JF(g, "bestof"), JLen(J(g, "maps"))); bx = cx - (n * 34 - 6) * W / 2;
		for (i = 0; i < n && i < 9; i++) { x = JF(JAt(J(g, "maps"), i), "winner_team"); Nine(V2(bx + i * 34 * W, cy + 50 * W), V2(28 * W, 4 * W), 2 * W, "rr-white", x ? SideRGB(x) : i == JF(g, "current_map_index") ? C_HOT : C_WHITE, x ? 1 : i == JF(g, "current_map_index") ? 0.45 + 0.55 * PulseK() : 0.14); }
	}
	else {
		left = SecsIn(slot, m, "scheduled_at"); t = fabs(left);
		s = (live || left < 0) ? strcat(ftos(floor(t / 60)), ":", Two(floor(Mod(t, 60)))) : left < 86400 ? strcat(Two(floor(t / 3600)), ":", Two(floor(Mod(t, 3600) / 60)), strcat(":", Two(floor(Mod(t, 60))))) : strcat(ftos(floor(t / 86400)), "D ", Two(floor(Mod(t, 86400) / 3600)), "H");
		tf = F_DISP; ttr = 0.02; TextAt(V2(cx - TextW(s, 84 * W) / 2, cy - CapH(84 * W) / 2), s, 84 * W, C_WHITE);
	}
	s = Casters(m);
	if (g) LabelC(cx, cy + 66 * W, strcat("MAP ", ftos(JF(g, "current_map_index") + 1), "  -  ", JS(g, "current_map") == "" ? "?" : JS(g, "current_map"), JS(g, "live_status") != "" ? "  -  " : "", JS(g, "live_status")), 10 * W, 0.28, C_FG);
	else LabelC(cx, cy + 58 * W, live ? "IN PROGRESS" : s != "" ? strcat(Weekday(stof(substring(On(m, "scheduled_at"), 17, 1)), 1), " ", DDate(On(m, "scheduled_at")), strcat("  ", DTime(On(m, "scheduled_at")), "  -  CAST BY ", s)) : strcat(strreplace(",", "", DDay(On(m, "scheduled_at"))), "  ", DTime(On(m, "scheduled_at"))), 10 * W, 0.28, C_DIM);
	if (g && StreamOf(g) != "") { n = LabelW("WATCH LIVE", 10.5 * W, 0.3) + 64 * W; x = cx - n / 2; SchPill(V2(x, cy + 94 * W), V2(n, 36 * W), Do(A_WATCH, StreamOf(g), 0), C_ACCENT, "icon-play", "WATCH LIVE"); }
};
void(vector b, vector bz, vector p, vector z, vector c, float a) CellShade;      // (tourn.qc)
void(float id, vector b, vector bz, vector p, vector z, float lit, string icon, string label) CellBtn;
void(vector p, vector z, float slot, float m) SchRow = {
	local float cx, cy, live, g, i, bh, bw, bx, w, left, h, cw, o, id, a, b;
	local string s, name;
	live = JS(m, "status") == "live"; SchSides(m); g = live ? LiveOf(m) : 0; cx = p_x + 14 * W + (z_x - 204 * W) / 2; cy = p_y + z_y / 2; o = PushA(JS(m, "status") == "finished" ? 0.6 : 1);
	id = (g && StreamOf(g) != "") ? Do(A_WATCH, StreamOf(g), 0) : 0; if (id) Grow(id, p, z); a = json_get_float(JAt(J(g, "series_score"), 0)); b = json_get_float(JAt(J(g, "series_score"), 1));
	Box(p, z, id ? Mix(C_BOX, C_BOXHOT, HotK(id)) : C_BOX); CellShade(p + V2(z_x - 190 * W, 0), V2(190 * W, z_y), p + V2(z_x - 190 * W, 0), V2(190 * W, z_y), C_BLACK, 0.31); PanelLeft(p, z, 14 * W, JS(m, "type") == "prac" ? C_ACCENT : C_GOLD);
	left = SecsIn(slot, m, "scheduled_at"); tf = F_DISP; ttr = 0.03; TextAt(V2(p_x + 44 * W, cy - CapH(17 * W) - 4 * W), strcat(Weekday(stof(substring(On(m, "scheduled_at"), 17, 1)), 1), ", ", DDate(On(m, "scheduled_at"))), 17 * W, C_DIM);
	s = live ? "LIVE NOW" : JS(m, "status") == "finished" ? "PLAYED" : Until(left); w = PushA(live ? 0.588 + 0.412 * PulseK() : 1); TextAt(V2(p_x + 44 * W, cy + 5 * W), s, 16 * W, s == "OVERDUE" ? C_LOSS : JS(m, "status") == "finished" ? C_DIM : C_HOT); PopA(w);
	for (i = 1; i < 3; i++) {
		bh = z_y * 0.64; bw = bh / 1.5; bx = i == 1 ? cx - 125 * W - bw : cx + 125 * W; name = strtoupper(UpName(m, i));
		SchBanner(V2(bx, cy - bh / 2), V2(bw, bh), m, i, id ? 0.12 * HotK(id) : 0); THead(); name = Fit(name, 24 * W, 260 * W); TextAt(V2(i == 1 ? bx - 20 * W - TextW(name, 24 * W) : bx + bw + 20 * W, cy - CapH(24 * W) / 2), name, 24 * W, (g && (i == 1 ? a < b : b < a)) ? C_FG2 : C_WHITE);
	}
	if (g) { SchScore(cx, cy, a, b, 34 * W, 0.04, 14 * W); THead(); TextAt(V2(cx - TextW("-", 30 * W) / 2, cy - CapH(30 * W) / 2), "-", 30 * W, C_DIM); }
	else { s = DTime(On(m, "scheduled_at")); tf = F_DISP; ttr = 0.04; TextAt(V2(cx - TextW(s, 34 * W) / 2, cy - CapH(34 * W) / 2), s, 34 * W, JS(m, "status") == "finished" ? C_DIM : C_WHITE); }
	s = SchDetail(m); if (s != "") { TLabel(0.25); s = Fit(strtoupper(s), 8.5 * W, 234 * W); LabelC(cx, p_y + 10 * W, s, 8.5 * W, 0.25, C_FG); }
	s = strtoupper(SchWhat(m)); h = 18 * W; cw = h * 0.375; w = LabelW(s, 8 * W, 0.25) + 2 * cw + 18 * W;
	PicT(V2(cx - w / 2, p_y + z_y - h), V2(cw, h), "slant-cap-r", C_BG, 1); Solid(V2(cx - w / 2 + cw, p_y + z_y - h), V2(w - 2 * cw, h), C_BG, 1); PicT(V2(cx + w / 2 - cw, p_y + z_y - h), V2(cw, h), "slant-cap-v", C_BG, 1);
	LabelIn(V2(cx - w / 2, p_y + z_y - h), V2(w, h), s, 8 * W, 0.25, CENTER, JS(m, "type") == "prac" ? C_FG2 : C_GOLD);
	bx = p_x + z_x - 190 * W; s = Casters(m);
	if (id) { CellBtn(id, V2(bx, p_y), V2(190 * W, z_y), V2(bx, p_y), V2(190 * W, z_y), 3, "icon-play", "WATCH"); GrowEnd(); }
	else if (s != "") { LabelC(bx + 95 * W, cy - 16 * W, "CAST BY", 7.5 * W, 0.32, C_DIM); THead(); s = Fit(s, 12 * W, 162 * W); TextAt(V2(bx + (190 * W - TextW(s, 12 * W)) / 2, cy + 3 * W), s, 12 * W, C_FG); }
	PopA(o);
};
void() SchedulePage = {
	local float x, w, y, s, a, n, i, m, d, any, hero, o, e, tw, id, k, slot, sel;
	local vector p;
	local string t;
	w = 1328 * W; x = (CW - w) / 2; y = SUB_END + 22 * W - sc_pos; s = Get("/api/upcoming", 30); a = J(D(s), "items"); n = JLen(a); sc_max = 0;
	if (!a) { Fetching(V2(x, y), V2(w, FETCH), s, "THE SCHEDULE"); return; }
	any = 0; hero = -1; for (i = 0; i < 8; i++) { day_n[i] = 0; day_gold[i] = 0; day_live[i] = 0; }
	for (i = 0; i < n; i++) {
		m = JAt(a, i); if (!SchShown(m)) continue; any++; d = SchDay(m); day_n[d] = day_n[d] + 1; if (JS(m, "type") != "prac") day_gold[d] = 1; if (JS(m, "status") == "live") { day_live[d] = 1; if (hero < 0) hero = i; }
	}
	if (hero < 0) for (i = 0; i < n && hero < 0; i++) if (SchShown(JAt(a, i)) && JS(JAt(a, i), "status") == "upcoming" && SecsIn(s, JAt(a, i), "scheduled_at") > -60) hero = i;
	if (!any) {
		o = PushA(ViewIn(0, 0, 0.55)); if (pg_tab[SCR_SCHEDULE] && n) EmptyPanel(V2(x, y), V2(w, 260 * W), pg_tab[SCR_SCHEDULE] == 1 ? "NO TOURNAMENT GAMES SCHEDULED" : "NO PRACTICES SCHEDULED", "There are other games coming up, though.", Do(A_TAB, "", 0), "SHOW ALL GAMES");
		else EmptyPanel(V2(x, y), V2(w, 260 * W), "NOTHING SCHEDULED", "Tournament games and clan practices show up here once they're booked.", Do(A_GO, "", SCR_PLAY), "FIND A MATCH");
		PopA(o); return;
	}
	if (!sch_picked) for (sch_day = 0; sch_day < 7 && !day_n[sch_day]; sch_day++) {}
	if (hero >= 0) { SchHero(V2(x, y), V2(w, 272 * W), s, JAt(a, hero), HeadIn_(0, 0, 0.7)); y += 300 * W; }
	e = HeadIn_(1, 0, 0.6); o = PushA(e); tw = (w - 7 * 8 * W) / 8;
	d = DYN + act_n;
	for (i = 0; i < 8; i++) {      // the days' boxes, a line under those with a tournament's game...
		id = Do(P_SDAY, "", i); p = V2(x + i * (tw + 8 * W), y + 10 * W * (1 - e)); Grow(id, p, V2(tw, 90 * W));
		Box(p, V2(tw, 90 * W), Mix(C_BOX, C_BOXHOT, HotK(id))); if (day_gold[i]) Fill(p + V2(16 * W, 90 * W - 2), V2(tw - 32 * W, 2), C_GOLD, 0.784);
		Hit(id, p, V2(tw, 90 * W)); GrowEnd();
	}
	p = V2(x + Glide(3, sch_day) * (tw + 8 * W), y + 10 * W * (1 - e));      // ...the one picked, sliding there...
	PicC(p_x + tw / 2, p_y + 45 * W, tw * 2 + 16 * W, 233.2 * W, "glow-white", C_ACCENT, 0.3); Card(p - V2(4 * W, 8 * W), V2(tw + 8 * W, 106 * W), C_ACCENT, 1);
	for (i = 0; i < 8; i++) {      // ...and their words
		sel = i == sch_day; id = d + i; p = V2(x + i * (tw + 8 * W), y + 10 * W * (1 - e)); Grow(id, p, V2(tw, 90 * W)); t = DateOf(i);
		LabelC(p_x + tw / 2, p_y + 12 * W, i == 0 ? "TODAY" : i == 7 ? "LATER" : Weekday(stof(substring(t, 17, 1)), 1), 10.5 * W, 0.32, sel ? C_WHITE : i == 0 ? C_HOT : day_n[i] ? C_FG2 : C_FAINT);
		tf = F_DISP; ttr = 0.02; t = strcat(ftos(stof(substring(t, 8, 2))), i == 7 ? "+" : ""); TextAt(V2(p_x + (tw - TextW(t, 38 * W)) / 2, p_y + 28 * W), t, 38 * W, (sel || Hot(id)) ? C_WHITE : day_n[i] ? C_FG : C_FAINT);
		k = PushA(sel ? (day_live[i] ? 0.627 + 0.373 * PulseK() : 0.863) : day_live[i] ? 0.176 + 0.824 * PulseK() : 1);
		LabelC(p_x + tw / 2, p_y + 71 * W, !day_n[i] ? "-" : day_live[i] ? "LIVE NOW" : Count(day_n[i], "GAME", "GAMES"), 9 * W, 0.28, sel ? C_WHITE : day_live[i] ? C_WIN : day_gold[i] ? C_GOLD : C_DIM);
		PopA(k); GrowEnd();
	}
	PopA(o); y += 114 * W; d = y + (54 * W - CapH(20 * W)) / 2;
	tf = F_DISP; ttr = 0.08; t = DateOf(sch_day); TextAt(V2(x + 2 * W, d), sch_day == 7 ? strcat("LATER  -  FROM ", Month(stof(substring(t, 5, 2)), 0), " ", substring(t, 8, 2)) : DDay(t), 20 * W, C_WHITE); LabelR(x + w, d, Count(day_n[sch_day], "GAME", "GAMES"), 20 * W, 0.04, day_n[sch_day] ? C_FG2 : C_FAINT);
	y += 62 * W; slot = 0;
	for (i = 0; i < n; i++) {
		m = JAt(a, i); if (!SchShown(m) || SchDay(m) != sch_day) continue;
		e = ViewIn(min(slot, 10) + 2, 0.05, 0.55); o = PushA(e); if (y + 80 > BAR_H && y < CH) SchRow(V2(x, y + 10 * W * (1 - e)), V2(w, 92 * W), s, m); PopA(o); slot++; y += 108 * W;
	}
	if (!slot) { o = PushA(ViewIn(2, 0, 0.55)); EmptyPanel(V2(x, y), V2(w, 180 * W), sch_day == 7 ? "NOTHING BOOKED FURTHER OUT" : "NOTHING ON THIS DAY", "Tournament games and clan practices land here as they're booked.", 0, ""); PopA(o); y += 180 * W; }
	ScrollEnd(y);
};
