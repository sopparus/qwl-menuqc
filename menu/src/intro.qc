// The way into a match's game: the map, a blast giving birth to VS, the sides coming in either side of it, then the game.
// A further map of the series: its name born of the same blast, the score so far, then the game. After qwl_match_intro.c
// Behind it the map itself, flown over: by the server's client QC (csqc/match.qc) if it has ours, else by the menu, in an ezQuake
// that draws the map for one; without either, its picture.

const float IN_MAP_AT = 0.3;       // the black going, the map cut in
float in_on;                       // 0 no; 1 the match's; 2 a further map's
float in_black, in_blk0;           // gone to black: 1 this frame still is (the server's client QC then has its way into your eyes); 2 up from it over your own view, since then
float in_t, in_heard;              // its clock (a stall loading doesn't skip it), as last heard
float in_for;                      // the match whose way in was seen
float in_no;                       // which map of the series, from 0
string in_map, in_was;             // the map; the server's as last seen

float wt_fr[PLAYERS];           // the watched players' frags
string(float t) SideNm = { return wt_on ? wt_side[t] : cs_nm[t] != "" ? cs_team[t] : pl_name[t == 2 ? pl_us : 0]; };      // a side by one name: its team's on the server, a duel's player's
string() MatchName;                // (match.qc)
void(float open) MenuShow;         // (main.qc)
const float MD_BOARD = 4.5;        // a map done: its board this long, the series' score till the next one's in
const float MD_NEXT = 9.1;
float md_said, md_up;
float ig_map, ig_t0;               // a map done, in the game: said since
float(float n) SideRows = { return CH * (n <= 2 ? 0.1 : 0.078); };

float(string map) NextOf = {       // that map's place in the series: the first of that name not played yet; -1 none
	local float i;
	for (i = 0; i < sr_n; i++) if (!sr_win[i] && sr_map[i] == map) return i;
	return -1;
};
float fly_no;
float fc_on, fc_t0, fc_room, fc_ok, fc_seen; vector fc_org, fc_ang; string fc_map;      // the menu's own camera: 1 asked for, when it set off (0 not yet), how far it glides; whether it's drawn, and was the frame before
float af_ph, af_t0;      // (result.qc)
float fly_key;
void() FlyEnd = { fc_on = 0; cvar_set("qwl_fly", ""); };
void(string m) FlyOver = {
	local string s; s = mocked ? "" : FlySpot(m); fly_no++; if (s == "") { FlyEnd(); return; }
	tokenize(s); fc_org = V3(stof(argv(0)), stof(argv(1)), stof(argv(2))); fc_ang = V3(stof(argv(3)), stof(argv(4)), 0); fc_room = stof(argv(5)); fc_map = m; fc_on = 1; fc_t0 = 0;
	cvar_set("qwl_fly", strcat(ftos(fly_no), " ", argv(0), strcat(" ", argv(1), " "), strcat(argv(2), " ", argv(3)), strcat(" ", argv(4), " ", m)));
};
void() FlyCam = {      // every frame, before anything's drawn: the map comes behind the next one
	local float t, d, p, y; local vector v;
	fc_seen = fc_ok; fc_ok = 0;
	if (!fc_on || cvar_string("qwl_flying") != "" || clientstate() != 2 || cvar_string("mapname") != fc_map || !MapUp()) return;
	if (!fc_t0) fc_t0 = ui_t; t = ui_t - fc_t0; d = fc_room > 1 ? fc_room * (1 - pow(2.718282, -14 * t / fc_room)) : 0;
	p = fc_ang_x * 0.0174533; y = fc_ang_y * 0.0174533;
	clearscene(); setproperty(11, fc_org + V3(cos(p) * cos(y), cos(p) * sin(y), 0 - sin(p)) * d); setproperty(15, fc_ang + V3(0, 1.6 * t, 0)); setproperty(19, 1); renderscene();
	v = getproperty(19); fc_ok = v_x;      // (0: an ezQuake that doesn't)
};
string fly_map;
void() FlyTick = {      // the map flown over under a map's end too, and under the last board, while its server's there
	local float k; local string m; if (in_on) { fly_key = 0; return; }
	k = (mocked || wt_on || clientstate() != 2 || isdemo()) ? 0 : ig_t0 ? ig_t0 : (q_state == Q_OVER && af_ph == 1) ? af_t0 : 0;
	if (k && !MapUp()) return; m = k ? cvar_string("mapname") : ""; if (k == fly_key && m == fly_map) return; fly_key = k; fly_map = m; if (k) FlyOver(m); else FlyEnd();      // (the next map up under it: from its own spot)
};
void(float what) IntroStart = {
	local float i;
	in_map = cvar_string("mapname"); in_was = in_map;
	i = NextOf(in_map);
	if (i < 0) { for (i = 0; i < sr_n - 1 && sr_win[i]; i++); in_map = sr_map[i]; }      // (a server not there yet)
	in_no = i; in_on = what; in_t = 0; in_heard = -1; in_for = ss_id;
	FlyOver(in_map);
	MenuShow(1);
};
float() Flying = { return cvar_string("qwl_flying") == "1" || (fc_ok && fc_seen); };
float() IntroOut = { return in_on == 2 ? 4 : 6; };
void() IntroSkip = { if (in_t < IntroOut()) in_t = IntroOut(); };
void() IntroTick = {
	local string m;
	if (in_on) {
		in_t += ui_dt;
		if (in_t < IntroOut() + 1 && (q_state == Q_INGAME || wt_on)) return;
		in_on = 0; in_black = cvar_string("qwl_flying") == "1" ? 1 : fc_ok ? 2 : 0; in_blk0 = ui_t; FlyEnd();
		if ((q_state == Q_INGAME || wt_on) && !mocked) MenuShow(clientstate() != 2);      // (its server gone meanwhile: REJOIN)
		return;
	}
	if ((q_state != Q_INGAME && !wt_on) || mocked || !(wt_on ? clientstate() == 2 : OnServer()) || join_shut) return;
	if (ig_t0 && ui_t - ig_t0 < MD_NEXT + 0.85) return;      // (its board, the score, the black: then the next map's way in)
	m = cvar_string("mapname");
	if (m == "" || m == in_was) return;
	if (in_was != "" && NextOf(m) > 0) { ig_t0 = 0; IntroStart(2); }      // the server's gone on to the next
	in_was = m;
};
void(float at, string s) InCue = { if (in_heard < at && in_t >= at) Sound(s); };
void(float at) InCueMap = {
	if (in_heard >= at || in_t < at) return;
	if (strstrofs(" aerowalk bravado dm2 dm3 dm4 dm6 e1m2 qube schloss skull steam ztndm3 ", strcat(" ", in_map, " ")) >= 0) Sound(strcat("map/", in_map));
	else Sound(strcat("mapno/map", ftos(in_no + 1)));
};

void(vector p, vector z, string s, float px, float track, float align, vector c) Shadowed = {      // over a map: a dark copy under it
	local float o;
	TLabel(track); o = PushA(0.86); TextIn(p + '2 2 0', z, s, px, align, C_BLACK); PopA(o);
	TLabel(track); TextIn(p, z, s, px, align, c);
};
void(float secs, float shade) InGround = {
	local float k, w, h, cut, o;
	cut = Clamp01((in_t - IN_MAP_AT) / 0.06); k = 1 + 0.06 * Clamp01(in_t / secs);
	Fill('0 0 0', V2(CW, CH), C_BLACK, Flying() ? 1 - cut : 1);
	if (cut <= 0) return;
	if (Flying()) { Fill('0 0 0', V2(CW, CH), C_BLACK, shade); return; }
	w = max(CW, CH * 16 / 9) * k; h = w * 9 / 16;
	PicC(CW / 2, CH / 2, w, h, HasShot(in_map) ? Shot(in_map) : "mapshot/_none", C_WHITE, cut);
	Fill('0 0 0', V2(CW, CH), C_BLACK, shade);
};
float(float m) InLand = { return 0.3 + 0.7 * OutBack(Clamp01((m - 0.11) / 0.3)); };
float(float m) InHot = { return 1 - InOutCubic(Clamp01((m - 0.3) / 0.45)); };
void(float w, float h, float a, float hot) InLight = {
	ui_add = 1;
	PicC(CW / 2, CH / 2, w, h, "glow-white", C_ACCENT, a * (0.3 + 0.08 * sin(ui_t * 2.4)));
	PicC(CW / 2, CH / 2, w, h, "glow-white", C_WHITE, a * 0.6 * hot);
	ui_add = 0;
};
void(float right, float first, float n, float e) IntroSide = {
	local float rh, h, y, x, w, i, o, sl, q;
	rh = SideRows(n); h = n * rh + (n - 1) * 4; y = (CH - h) / 2; w = CW * 0.31;
	x = right ? CW * 0.575 + 40 * (1 - e) : CW * 0.425 - w - 40 * (1 - e);
	o = PushA(e);
	if (cs_nm[right + 1] != "") {      // its name over them: a card, its kit's swatch, the name
		h = rh * 0.45; q = h * 0.46; Box(V2(x, y - 4 - h), V2(w, h), C_BOX);
		Fill(V2(x + rh * 0.1, y - 4 - h + (h - q) / 2), V2(q, q / 2), right ? cs_them : cs_us, 1); Fill(V2(x + rh * 0.1, y - 4 - h / 2), V2(q, q / 2), cs_bot[right + 1], 1);
		tf = F_DISP; ttr = 0.14; KitText(V2(x + rh * 0.1 + q + h * 0.4, y - 4 - h), V2(w - q - h, h), cs_nm[right + 1], h * 0.42, LEFT, right + 1, C_WHITE, 0);
	}
	for (i = 0; i < n; i++) {
		Box(V2(x, y), V2(w, rh), C_BOX);
		sl = rh * 0.8; q = rh * 0.1;
		Avatar(V2(x + q + sl * 0.075, y + q + sl * 0.075), V2(sl * 0.85, sl * 0.85), pl_cell[first + i], 1, 1); KitFrame(V2(x + q, y + q), sl, right + 1);
		tf = F_DISP; ttr = 0.03;
		TextIn(V2(x + rh * 1.12, y), V2(w * 0.6, rh), Fit(pl_name[first + i], rh * 0.34, w * 0.6), rh * 0.34, LEFT, C_WHITE);
		y += rh + 4;
	}
	PopA(o);
};
void(float m) IntroVS = {
	local float born, land, hot, k, w, h, a, sides, e, dy, o, y;
	sides = OutCubic(Clamp01((m - 1.12) / 0.35));
	InGround(7, 0.25 * (1 - sides));
	if (m > 0) Blast(CW / 2, CH / 2, m, CH);
	born = Clamp01((m - 0.11) / 0.3); land = InLand(m); hot = InHot(m);
	if (born > 0) {
		k = land * (1 - 0.55 * InOutCubic(Clamp01((m - 0.95) / 0.4))); w = CH * 0.42 * k; h = w * 420 / 640; a = Clamp01(born * 3);
		PicC(CW / 2, CH / 2, w * 2.8, h * 3.4, "glow-white", C_BLACK, a * 0.75);
		PicC(CW / 2 + h * 0.04, CH / 2 + h * 0.06, w, h, "vs-mark", C_BLACK, a * 0.7);
		InLight(w * 1.6, h * 1.4, a, hot);
		PicC(CW / 2, CH / 2, w, h, "vs-mark", C_WHITE, a);
		if (hot > 0) PicC(CW / 2, CH / 2, w, h, "vs-mark-white", C_WHITE, a * hot);
	}
	if (sides > 0) { IntroSide(0, 0, pl_us, sides); IntroSide(1, pl_us, pl_n - pl_us, sides); }
	e = OutCubic(Clamp01((m - 0.37) / 0.25));
	if (e > 0) {
		o = PushA(e); dy = -24 * (1 - e); y = CH * 0.1 + dy;
		Pic('0 0 0', V2(CW, CH * 0.32), "shade-top", 0.8);
		Shadowed(V2(0, y), V2(CW, 22), strcat(MatchName(), "  -  MAP ", ftos(in_no + 1), strcat(" OF ", ftos(ss_bestof ? ss_bestof : 3))), 14, 0.35, CENTER, C_ACCENT);
		Shadowed(V2(0, y + 26), V2(CW, CH * 0.09), strtoupper(in_map), CH * 0.075, 0.03, CENTER, C_WHITE);
		if (ss_city != "") {      // the server: its flag, its city
			h = CapH(16) * 1.25; w = FlagW(SrvCC(ss_region), h); if (w) w += h / 2; k = (CW - w - LabelW(ss_city, 16, 0.35)) / 2;
			if (w) Flag(V2(k, y + 43 + CH * 0.09), h, SrvCC(ss_region)); Shadowed(V2(k + w, y + 32 + CH * 0.09), V2(CW, 22), strtoupper(ss_city), 16, 0.35, LEFT, C_WHITE);
		}
		PopA(o);
	}
};
void(float m) IntroMap = {
	local float born, land, hot, a, nh, o, e, x, y, w; local string s;
	born = Clamp01((m - 0.11) / 0.3); a = Clamp01(born * 3); land = InLand(m); hot = InHot(m); nh = CH * 0.15 * land;
	InGround(5, 0.2 * a);
	if (in_t < IN_MAP_AT + 0.25) { o = PushA(1 - InOutCubic(Clamp01((in_t - IN_MAP_AT) / 0.25))); JoinBand(9, "SWITCHING MAP", ""); PopA(o); }      // (held till the map's in under it)
	if (m > 0) Blast(CW / 2, CH / 2, m, CH);
	if (born > 0) {
		o = PushA(a);
		PicC(CW / 2, CH / 2, CH * 1.8, nh * 3.8, "glow-white", C_BLACK, 0.6);
		InLight(CH * 1.5 * land, nh * 3, 1, hot);
		Shadowed(V2(0, CH / 2 - nh / 2), V2(CW, nh), strtoupper(in_map), nh, 0.03, CENTER, Mix(C_ACCENT, C_WHITE, hot));
		Shadowed(V2(0, CH / 2 - nh * 0.89), V2(CW, nh * 0.27), strcat("MAP ", ftos(in_no + 1), " OF ", ftos(ss_bestof ? ss_bestof : 3)), nh * 0.27, 0.3, CENTER, C_WHITE);
		PopA(o);
	}
	e = OutCubic(Clamp01((m - 0.5) / 0.35));
	if (e <= 0) return;
	o = PushA(e); y = CH * 0.07;
	Pic('0 0 0', V2(CW, CH * 0.32), "shade-top", 0.8);
	Shadowed(V2(110 - 30 * (1 - e), y), V2(CW / 2, 54), wt_on ? strtoupper(ModeId(ss_mode)) : MatchName(), 18, 0.3, LEFT, C_ACCENT);
	x = CW - 110 + 30 * (1 - e); s = cs_lad ? cs_nm[2] : SideNm(2); tf = F_DISP; ttr = 0.03; w = TextW(s, 28);
	KitText(V2(x - w, y), V2(w, 54), s, 28, LEFT, 2, cs_them, 0);
	x -= w + 18 + 58;
	Shadowed(V2(x - 16, y), V2(32, 54), ":", 54, 0.03, CENTER, C_WHITE);
	Shadowed(V2(x - 58, y), V2(42, 54), ftos(sr_us), 54, 0.03, RIGHT, sr_us ? C_ACCENT : C_WHITE);
	Shadowed(V2(x + 16, y), V2(42, 54), ftos(sr_them), 54, 0.03, LEFT, sr_them ? C_ACCENT : C_WHITE);
	tf = F_DISP; ttr = 0.03; KitText(V2(x - 76 - CW / 2, y), V2(CW / 2, 54), cs_lad ? cs_nm[1] : SideNm(1), 28, RIGHT, 1, cs_us, 0);
	PopA(o);
};
void() IntroDraw = {
	local float o, m, u;
	m = in_t - IN_MAP_AT;
	if (in_on == 1) { InCue(IN_MAP_AT + 0.11, "intro"); InCue(IN_MAP_AT + 0.11, "vs_bass"); InCueMap(IN_MAP_AT + 1.35); }
	else { InCue(IN_MAP_AT + 0.11, "vs_bass"); InCueMap(IN_MAP_AT + 0.9); }
	in_heard = in_t;
	Hit(H_BACK, '0 0 0', V2(CW, CH));
	o = PushA(1 - InOutCubic(Clamp01(in_t - IntroOut())));
	if (in_on == 1) IntroVS(m); else IntroMap(m);
	if (in_on == 1 && in_t < IN_MAP_AT) { u = PushA(1 - OutCubic(in_t / IN_MAP_AT)); JoinBand(9, "ENTERING GAME", ""); PopA(u); }
	PopA(o);
	if (clientstate() == 2) Fill('0 0 0', V2(CW, CH), C_BLACK, InOutCubic(Clamp01(in_t - IntroOut())));      // (out to black over a game: the way into your eyes comes out of it)
};
