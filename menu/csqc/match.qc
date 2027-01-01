// match.qc -- what a QWLeague server's client QC does for the menu: the flyover over the map before the match, and KTX's
// warmup and countdown said to the menu instead of printed. In a real server this goes into KTX's own client QC.
//   qwl_fly   the menu's: "<n> x y z pitch yaw" fly from there; "" let go: down into the player's eyes
//   qwl_flying  ours: "1" while the camera's up (the menu then draws no picture of its own), "2" on the way down
//   qwl_end   ours: a map over: its name, then everyone's frags, team and name, each ended by a backslash ("" it isn't)
//   qwl_tab   ours: "1" while your +showscores is held in a series' slowed end (KTX's epilogue): the menu's board, not the game's
//   qwl_who   ours: who's on it: 0, 1 talking or 2 spectating and their name, each ended by a backslash (no name has one; a line break ezQuake won't have set)
//   qwl_cprint  ours: "c <seconds>" a countdown's, "w <ready> <total> <seconds>" the warmup's, and a number after to tell them apart
// Never once the map's being played: the camera is the server's to give, and it gives none then.
#pragma flag enable lo
#pragma flag enable iffloat
#pragma forcecrc 5927
entity self, other, world;
float time;
vector v_forward, v_right, v_up;
float trace_allsolid, trace_startsolid, trace_fraction;
void end_sys_globals;
.float modelindex;
.vector origin;
void end_sys_fields;
float intermission;      // (the engine tells)

void(vector a) makevectors = #1;
void(vector a, vector b, float nomonst, entity e) traceline = #16;
string(float f) ftos = #26;
float(string s) stof = #81;
void(string n, string v) cvar_set = #72;
string(string n) cvar_string = #448;
float(string s) tokenize = #441;
string(float n) argv = #442;
float(string s) strlen = #114;
string(string s, ...) strzone = #118;
void(string s) strunzone = #119;
string(string a, string b, ...) strcat = #115;
string(string s, float at, float n) substring = #116;
float(string s, float at) str2chr = #222;
string(float c, ...) chr2str = #223;
float(float prop, ...) setproperty = #303;
__variant(float prop) getproperty = #309;
void() clearscene = #300;
void(float mask) addentities = #301;
void() renderscene = #304;
string(string k) serverkey = #354;
string(float slot, string k) getplayerkeyvalue = #348;
float(float a) floor = #37;
float(float a) fabs = #43;
void(vector p, vector z, vector c, float a, float f) drawfill = #323;
float(float a, float b) pow = #97;
void(float k) setsensitivityscaler = #346;
string(float key) getkeybind = #342;

float fly_t0, fly_on, fly_room, land_t0, cp_n;
float end_t0, end_slow, tab_on, tab_said;
const float WORD_SECS = 6;      // VICTORY / DEFEAT over the game this long, the mouse slowed with it
string fly_was;
vector fly_org, fly_ang;

float(float u) Ease = { if (u < 0) u = 0; if (u > 1) u = 1; return u < 0.5 ? 4 * u * u * u : 1 - pow(-2 * u + 2, 3) / 2; };
float(float a, float b, float k) LerpAng = { float d; d = b - a + 540; d = d - 360 * floor(d / 360) - 180; return a + d * k; };
vector(vector a, vector b, float k) LerpAngs = { vector o; o_x = LerpAng(a_x, b_x, k); o_y = LerpAng(a_y, b_y, k); o_z = LerpAng(a_z, b_z, k); return o; };
float(vector v) Len = { return pow(v_x * v_x + v_y * v_y + v_z * v_z, 0.5); };
vector(vector eye, vector want) Off = { vector d; float k; d = want - eye; traceline(eye, want, 1, world); k = trace_fraction - 12 / (Len(d) > 1 ? Len(d) : 1); return eye + d * (k > 0 ? k : 0); };
float(string s) Playing = { float i; for (i = 0; i < strlen(s) - 7; i++) if (substring(s, i, 8) == "min left") return 1; return 0; };

float(float w, float h, float menu) Fly = {      // 1: the camera's ours this frame
	string s; float t, u, d; vector org, ang, eye, eang, a, b, aa, ba, flat;
	s = cvar_string("qwl_fly");
	if (!end_t0 && Playing(serverkey("status"))) { if (fly_on) { fly_on = 0; land_t0 = 0; cvar_set("qwl_flying", ""); } return 0; }
	if (s != fly_was) {
		fly_was = s;
		if (s != "" && tokenize(s) >= 6 && (argv(6) == "" || argv(6) == serverkey("map"))) {
			fly_org_x = stof(argv(1)); fly_org_y = stof(argv(2)); fly_org_z = stof(argv(3)); fly_ang_x = stof(argv(4)); fly_ang_y = stof(argv(5)); fly_ang_z = 0;
			fly_on = 1; fly_t0 = time; land_t0 = 0; makevectors(fly_ang); traceline(fly_org, fly_org + v_forward * 188, 1, world); fly_room = trace_fraction * 188 - 48; if (fly_room < 0) fly_room = 0;
			cvar_set("qwl_flying", "1");
		}
		else if (fly_on) { fly_on = 0; land_t0 = time; cvar_set("qwl_flying", "2"); }
	}
	if (!fly_on && !land_t0) return 0;
	clearscene(); eye = getproperty(11); eang = getproperty(15);
	if (fly_on) {
		t = time - fly_t0; d = fly_room > 1 ? fly_room * (1 - pow(2.718282, -14 * t / fly_room)) : 0; makevectors(fly_ang); org = fly_org + v_forward * d; ang = fly_ang; ang_y = ang_y + 1.6 * t;
	}
	else {
		u = (time - land_t0) / 2.2; if (u >= 1) { land_t0 = 0; cvar_set("qwl_flying", ""); return 0; }
		flat = '0 0 0'; flat_y = eang_y; makevectors(flat); a = Off(eye, eye + '0 0 150'); aa = flat; aa_x = 75; b = Off(eye, eye - v_forward * 110 + '0 0 48'); ba = flat; ba_x = 20;
		if (u < 0.5) { d = Ease(u / 0.5); org = a + (b - a) * d; ang = LerpAngs(aa, ba, d); } else { d = Ease((u - 0.5) / 0.5); org = b + (eye - b) * d; ang = LerpAngs(ba, eang, d); }
	}
	setproperty(11, org); setproperty(15, ang); setproperty(19, 1); setproperty(20, 0); setproperty(21, 0); addentities(1); renderscene();
	if (land_t0 && time - land_t0 < 0.45) { flat_x = w; flat_y = h; flat_z = 0; drawfill('0 0 0', flat, '0 0 0', 1 - (time - land_t0) / 0.45, 0); }
	return 1;
};

void(float api, string engine, float ver) CSQC_Init = { fly_was = cvar_string("qwl_fly"); fly_was = ""; cvar_set("qwl_flying", ""); cvar_set("qwl_cprint", ""); cvar_set("qwl_who", ""); cvar_set("qwl_end", ""); cvar_set("qwl_tab", ""); };
void(float on) Board;
void() CSQC_Shutdown = { Board(0); cvar_set("qwl_end", ""); cvar_set("qwl_tab", ""); cvar_set("qwl_who", ""); cvar_set("qwl_left", ""); cvar_set("qwl_flying", ""); cvar_set("qwl_cprint", ""); };
string pl_was; float pl_next;
void() Who = {      // who's on it, for the menu (a menu can't ask): 0, 1 talking or 2 spectating, their name
	float i; string n, o; if (time < pl_next && time > pl_next - 1) return; pl_next = time + 0.15; o = "";
	if (cvar_string("qwl_ours") == "1") for (i = 0; i < 32; i++) { n = getplayerkeyvalue(i, "name"); if (n != "") o = strcat(o, stof(getplayerkeyvalue(i, "spectator")) ? "2" : stof(getplayerkeyvalue(i, "voipspeaking")) ? "1" : "0", n, "\\"); }
	if (o != pl_was) { if (pl_was != "") strunzone(pl_was); pl_was = strzone(o); cvar_set("qwl_who", o); } n = serverkey("status"); if (cvar_string("qwl_left") != n) cvar_set("qwl_left", n);
};
float sb_off; string sb_was, sf_was;
void(float on) Board = {      // ezQuake's own scoreboard off the screen's side while the menu's end is up: at an intermission, and over the dead, nothing else hides it
	if (on == sb_off) return; sb_off = on;
	if (on) { if (sb_was != "") { strunzone(sb_was); strunzone(sf_was); } sb_was = strzone(cvar_string("scr_scoreboard_posx")); sf_was = strzone(cvar_string("scr_scoreboard_fadescreen")); cvar_set("scr_scoreboard_posx", "20000"); cvar_set("scr_scoreboard_fadescreen", "0"); }
	else { cvar_set("scr_scoreboard_posx", sb_was); cvar_set("scr_scoreboard_fadescreen", sf_was); }
};
void() End = {      // a map over: the intermission, or a series' last few seconds slowed before it. The frags as they stood
	float i; string n, o;
	end_slow = (serverkey("qwl_epilogue") != "") ? 1 : 0;
	if (cvar_string("qwl_ours") != "1" || !(intermission || end_slow)) { if (end_t0) { end_t0 = 0; tab_said = 0; cvar_set("qwl_tab", ""); cvar_set("qwl_end", ""); setsensitivityscaler(1); Board(0); } return; }
	if (!end_t0) {
		Board(1); end_t0 = time; o = strcat(serverkey("map"), "\\");
		for (i = 0; i < 32; i++) { n = getplayerkeyvalue(i, "name"); if (n != "" && !stof(getplayerkeyvalue(i, "spectator"))) o = strcat(o, getplayerkeyvalue(i, "frags"), "\\", strcat(getplayerkeyvalue(i, "team"), "\\", n, "\\")); }
		cvar_set("qwl_end", o);
	}
	i = (end_slow && time - end_t0 < WORD_SECS) ? 1 : 0; setsensitivityscaler(i ? 0.3 : 1);
	if (tab_on && i) { if (!tab_said) { tab_said = 1; cvar_set("qwl_tab", "1"); } } else if (tab_said) { tab_said = 0; cvar_set("qwl_tab", ""); }
};
float(float type, float key, float chr, float dev) CSQC_InputEvent = { if (type < 2 && getkeybind(key) == "+showscores") tab_on = 1 - type; return 0; };      // (held: its HUD goes as ever, its board's the menu's)
void(float w, float h, float menu) CSQC_UpdateView = {
	Who(); End();
	if (Fly(w, h, menu)) return;
	clearscene(); setproperty(19, 1); setproperty(20, 1); setproperty(21, 1); addentities(7); renderscene();
};
string(string s) Plain = {      // KTX's text in small ASCII, its gold digits plain, a run of gaps one space
	float i, n, c, gap; string o; o = ""; n = strlen(s); gap = 0;
	for (i = 0; i < n && i < 200; i++) {
		c = str2chr(s, i); c = c - 128 * floor(c / 128);
		if (c >= 18 && c <= 27) c = c + 30; if (c >= 65 && c <= 90) c = c + 32;
		if (c <= 32) { gap = 1; continue; } if (gap && o != "") o = strcat(o, " "); gap = 0; if (c != 34) o = strcat(o, chr2str(c));
	}
	return o;
};
float(string s) CSQC_Parse_CenterPrint = {
	string p, t; float i, n, r, m, tot;
	if (cvar_string("qwl_ours") != "1") return 0;      // the menu isn't here to say it
	p = Plain(s); cp_n = cp_n + 1;
	if (substring(p, 0, 10) == "countdown:") { r = stof(substring(p, 10, 5)); if (r < 1) return 0; cvar_set("qwl_cprint", strcat("c ", ftos(r), " ", ftos(cp_n))); return 1; }
	if (substring(p, 0, 6) != "warmup") return 0;
	n = tokenize(p); r = -1; m = -1; tot = 0;
	for (i = 1; i < n; i++) { if (argv(i) == "/") { r = stof(argv(i - 1)); tot = stof(argv(i + 1)); } if (argv(i) == "in" && argv(i - 1) == "starts") { t = argv(i + 1); for (m = 0; m < strlen(t) && substring(t, m, 1) != ":"; m++) {} m = stof(substring(t, 0, m)) * 60 + stof(substring(t, m + 1, 2)); } }
	if (r < 0 || m < 0 || tot < 1) return 0;
	cvar_set("qwl_cprint", strcat("w ", ftos(r), " ", strcat(ftos(tot), " ", ftos(m), strcat(" ", ftos(cp_n))))); return 1;
};
