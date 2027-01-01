// What every page is made of, after the client's qwl_widgets.c, qwl_ui_components.c, qwl_fetch.c and
// qwl_menu_common.c: answers kept and asked for again, things to press, tabs, dropdowns, fields,
// scrolling, dates, the small pieces the pages share.

const float W = 0.855;                 // a website pixel in canvas units (the client's WP)

// --- pages

const float SCR_HOME = 3;
const float SCR_LADDER = 4;
const float SCR_SHOP = 5;
const float SCR_CLANS = 6;
const float SCR_TOURN = 7;
const float SCR_ACTIVE = 8;
const float SCR_RECENT = 9;
const float SCR_SCHEDULE = 10;
const float SCR_CLIPS = 11;
const float SCR_PROFILE = 12;
const float SCR_MATCH = 13;
const float SCR_CLAN = 14;
const float SCR_EVENT = 15;
const float SCR_CUSTOM = 16;
const float SCR_SETUP = 17;
const float SCREENS = 18;

string pg_arg;                         // what the page is about: a player, a match's id, "4on4/slug" ...
float  pg_sub[SCREENS];                // ...and of its second row of tabs
float  pg_tab[SCREENS];                // the view of each page that's open
float  view_t0;                        // ...since when
float  part_t0;                        // ...a part of it picked anew (a mode, a filter): only that comes in again
float  go_t0;                          // the place within the tab (a clan, a tournament; else the tab itself) since when
string tip_ask, tip_on; float tip_since; vector tip_p, tip_z;      // what's under the pointer, named (TipDraw): by the pointer, or over the thing (tip_z: its size)
void(float id, string s) Tip = { if (Hot(id)) { tip_ask = s; tip_z = '0 0 0'; } };
void(float id, string s, vector p, vector z) TipAt = { if (Hot(id)) { tip_ask = s; tip_p = p; tip_z = z; } };
const float NOTE = 153.9;              // an empty panel with no button to it
const float FETCH = 290.7;             // the box an answer that isn't in gets
const float PACE = 0.35;               // what comes in takes this much of the time it's given
const float HIST = 12;
float  hist_n; float hist_scr[HIST], hist_tab[HIST]; string hist_arg[HIST];      // where a place was opened from, and the tab it was on
float  sc_to, sc_pos, sc_max;          // the page's scroll

float() PageT = { return ui_t - menu_t0 - 0.12; };
float() ViewT = { return min(ui_t - view_t0, PageT()); };
float() HeadT = { return min(ui_t - go_t0, PageT()); };
float() OpenT = { return min(ui_t - go_t0, PageT() + 1); };      // (not a moment later, as the page's own is)
float(float t, float i, float step, float dur) Stagger = { return OutCubic(Clamp01((t - i * step) / (dur * PACE))); };
float(float i, float step, float dur) HeadIn_ = { return Stagger(HeadT(), i, step, dur); };
float(float i, float step, float dur) ViewIn = { return Stagger(ViewT(), i, step, dur); };
float(float i, float step, float dur) PartIn = { return Stagger(min(ui_t - max(view_t0, part_t0), PageT()), i, step, dur); };
float() Margin = { return max(48, CW * 0.05); };
void() ViewNew = { view_t0 = ui_t; sc_to = 0; sc_pos = 0; };

// --- things to press past the fixed ids: what it does, and to what. Numbered as they're drawn.

const float DYN = 128;
float  act_n;
float  act_k[512], act_f[512];
string act_s[512];
float(float kind, string s, float f) Do = {
	if (act_n >= 512) return 0;
	act_k[act_n] = kind; act_s[act_n] = s; act_f[act_n] = f;
	act_n++;
	return DYN + act_n - 1;
};
const float A_GO = 1;           // a page (f), about s
const float A_BACK = 2;
const float A_TAB = 3;          // a view of the page
const float A_DROP = 4;         // a dropdown opened or shut
const float A_OPT = 5;          // ...one of its options picked
const float A_FIELD = 6;        // a text field, to be typed in
const float A_SCROLL = 7;       // the page scrolled: f units, or to -1 the top, -2 the foot
const float A_RETRY = 8;
const float A_URL = 9;          // an address, for the clipboard
const float A_SEND = 10;        // s: "METHOD path body-with-spaces"
const float A_WATCH = 11;       // a stream, watched here
const float A_OVER = 12;        // an overlay opened: friends, notes ...
const float A_NONE = 13;        // takes the pointer, does nothing
const float A_PLAYER = 14;      // a player's profile
const float A_REEL = 15;        // a match's maps slid along
const float A_OLD = 16;         // this menu's too old: 0 where to get a new one, for the clipboard; 1 out of ezQuake, to put it in
const float A_PAGE = 32;        // ...from here on the pages' own

string send_err;                // the last send's refusal
string over;                    // the overlay up: "", "news", "friends", "bell", "chat", "dm:<name>", "clip" ...
float  over_k, over_t0, over_to, over_pos, over_max;
string over_was;
vector pg_ground;                 // the colour a page has its ground in

// --- options the pages keep by name: what a dropdown or a row of tabs is on

const float OPTS = 40;
string opt_name[OPTS]; float opt_val[OPTS]; float opt_n;
float(string n) OptAt = {
	local float i;
	for (i = 0; i < opt_n; i++) if (opt_name[i] == n) return i;
	if (opt_n < OPTS) { opt_name[opt_n] = n; opt_val[opt_n] = 0; opt_n++; }
	return opt_n - 1;
};
float(string n) Opt = { return opt_val[OptAt(n)]; };
void(string n, float v) OptSet = { opt_val[OptAt(n)] = v; };

string(string s, float i) Part = { tokenizebyseparator(s, "|"); return argv(i); };
string(float o) SeasonName = { return JS(o, "name") != "" ? strtoupper(JS(o, "name")) : strcat("SEASON ", ftos(JF(o, "number"))); };      // (the number counts the beta's too)
float(string s) Parts = { return s == "" ? 0 : tokenizebyseparator(s, "|"); };

// --- the brain's answers, kept: asked for as a page draws, again when they're old. A key is a path.

const float DOCS = 48;
const float RQ_DOCS = 1000000;      // ...a page's: its place, and which of those that have had it
const float RQ_SEND = 180;      // ...and what's sent, eight at once
string doc_key[DOCS], doc_err[DOCS];
float  doc_tree[DOCS], doc_d[DOCS], doc_st[DOCS], doc_at[DOCS], doc_seen[DOCS], doc_in[DOCS], doc_got[DOCS];   // st: 1 on its way, 2 in, 3 failed
float  doc_old[DOCS];           // ...in, and being asked for again
string send_then[8], send_say[8], send_to[8]; float send_i, send_busy;
float  retry_at;

float doc_turn[DOCS];      // (which of the pages that have had this place: a late answer of another's isn't taken)
float clock_ok, docs_late, doc_late[DOCS];      // your clock's been read (its answers' times are told by it); what waits for that
void(string path, float slot) DocAsk = {
	doc_at[slot] = ui_t; if (!clock_ok) { doc_late[slot] = 1; docs_late = 1; return; }
	Call(RQ_DOCS + doc_turn[slot] * DOCS + slot, "GET", path, "null");
};
float(string path, float age) Get = {
	local float i, best;
	best = -1;
	for (i = 0; i < DOCS; i++) {
		if (doc_key[i] == path) {
			doc_seen[i] = ui_t;
			if (doc_old[i] || doc_st[i] == 1) { if (ui_t - doc_at[i] > 20) { doc_old[i] = 0; doc_st[i] = doc_st[i] == 1 ? 3 : doc_st[i]; doc_err[i] = "The server took too long to answer."; } }
			else if (ui_t - doc_at[i] > (doc_st[i] == 3 ? 6 : age)) { doc_old[i] = 1; DocAsk(path, i); }
			return i;
		}
		if ((doc_st[i] == 1 || doc_old[i]) && ui_t - doc_at[i] < 20) continue;
		if (best < 0 || doc_seen[i] < doc_seen[best]) best = i;
	}
	if (best < 0) best = 0;
	if (doc_tree[best]) json_free(doc_tree[best]);
	doc_turn[best] = Mod(doc_turn[best] + 1, 100); doc_tree[best] = 0; doc_d[best] = 0; doc_key[best] = path; doc_st[best] = 1; doc_old[best] = 0; doc_err[best] = "";
	doc_seen[best] = ui_t; doc_in[best] = 0; doc_got[best] = 0;
	DocAsk(path, best);
	return best;
};
void() DocsLate = { local float i; docs_late = 0; for (i = 0; i < DOCS; i++) if (doc_late[i]) { doc_late[i] = 0; DocAsk(doc_key[i], i); } };
float(float slot) D = { return doc_st[slot] == 1 ? 0 : doc_d[slot]; };
string(float c, string was) FailText = {      // why one didn't come, in the original's words (what's SENT and refused is told in the server's)
	if (c <= 0 || c == 426) return was != "" ? was : "Couldn't reach the QWLeague server.";
	if (c == 200) return "The server's answer couldn't be read. Try again in a moment.";
	if (c == 401) return "Your session has expired. Sign in again.";
	if (c == 403) return "You don't have access to this.";
	if (c == 404) return "It isn't there. It may have been removed.";
	if (c == 408 || c == 504) return "The server took too long to answer.";
	if (c == 429) return "Too many requests. Wait a moment and try again.";
	if (c == 502 || c == 503) return strcat("The QWLeague server is down right now (error ", ftos(c), ").");
	return strcat(c >= 500 ? "The server ran into a problem (error " : "The server turned the request down (error ", ftos(c), ").");
};
// it's in, taken from the answer (kept till the next one is). Its tree is ours to free.
float(float slot, float tree, float ok, float d, string err) DocTake = {
	doc_old[slot] = 0;
	if (!ok) {
		if (!doc_d[slot]) doc_st[slot] = 3;
		doc_err[slot] = err;
		return 0;
	}
	if (doc_tree[slot]) json_free(doc_tree[slot]);
	doc_tree[slot] = tree; doc_d[slot] = d;
	if (doc_st[slot] != 2) { doc_st[slot] = 2; doc_in[slot] = ui_t; }
	doc_got[slot] = ui_t;
	return 1;
};
void(string pre) Stale = {      // what begins so is asked for again as soon as it's drawn
	local float i;
	local float j, n;
	local string one;
	n = Parts(pre);
	for (j = 0; j < n; j++) { one = Part(pre, j); for (i = 0; i < DOCS; i++) if (doc_key[i] && doc_key[i] != "" && substring(doc_key[i], 0, strlen(one)) == one) doc_at[i] = -999999; }      // (older than any age asked with, however new the menu)
};
string(string s) Esc = {        // text inside a JSON string
	s = strreplace("\\", "\\\\", s); s = strreplace("\"", "\\\"", s);
	return strreplace("\n", "\\n", s);
};
void(string method, string path, string body, string then, string say) Send = {   // then: what's stale after; say: said when it went well
	send_then[send_i] = then; send_say[send_i] = say; send_to[send_i] = path; send_busy++;
	Call(RQ_SEND + send_i, method, path, body);
	send_i = Mod(send_i + 1, 8);
};
string(float a) Bool = { return a ? "true" : "false"; };

// --- toasts: what's happened, down the right

void(string head, string body, float kind) Toast;      // (people.qc) kind: 0 said, 1 bad news, 2 good

// --- dates, as the relay says them: "2026-12-22 14:30 1" (Monday 0) beside each time

string(float m, float brief) Month = {
	local string s;
	s = Part("JANUARY|FEBRUARY|MARCH|APRIL|MAY|JUNE|JULY|AUGUST|SEPTEMBER|OCTOBER|NOVEMBER|DECEMBER", m - 1);
	return brief ? substring(s, 0, 3) : s;
};
string(float d, float brief) Weekday = {
	local string s;
	s = Part("MONDAY|TUESDAY|WEDNESDAY|THURSDAY|FRIDAY|SATURDAY|SUNDAY", d);
	return brief ? substring(s, 0, 3) : s;
};
string(float n) Two = { return substring(ftos(100 + n), 1, 2); };
string(float node, string k) On = { return JS(node, strcat(k, "_on")); };
float(float slot, float node, string k) SecsIn = { return JF(node, strcat(k, "_in")) - (ui_t - doc_got[slot]); };   // seconds from now
string(string on) DDate = { return on == "" ? "" : strcat(Month(stof(substring(on, 5, 2)), 1), " ", substring(on, 8, 2)); };                       // DEC 22
string(string on) DDateY = { return on == "" ? "" : strcat(substring(on, 8, 2), " ", Month(stof(substring(on, 5, 2)), 1), strcat(" ", substring(on, 0, 4))); };   // 22 DEC 2026
string(string on) DTime = { return substring(on, 11, 5); };
string(string on) DateLong = { return on == "" ? "TBD" : strcat(DDate(on), ", ", substring(on, 0, 4)); };      // DEC 22, 2026
string(string on) DDay = { return on == "" ? "" : strcat(Weekday(stof(substring(on, 17, 1)), 0), ", ", Month(stof(substring(on, 5, 2)), 0), strcat(" ", substring(on, 8, 2))); };
string(string on) DDayB = { return on == "" ? "" : strcat(Weekday(stof(substring(on, 17, 1)), 1), " ", substring(on, 8, 2), strcat("  ", DTime(on))); };       // TUE 22  14:30
string(string on) DKey = { return substring(on, 0, 10); };
string(float in, string on) Ago = {
	local float s;
	s = -in;
	if (s < 3600) return strcat(ftos(max(1, floor(s / 60))), " MIN AGO");
	if (s < 86400) return strcat(ftos(floor(s / 3600)), " H AGO");
	if (s < 604800) return s < 172800 ? "YESTERDAY" : strcat(ftos(floor(s / 86400)), " DAYS AGO");
	return DDate(on);
};
string(float s) Until = {
	if (s < -3600) return "OVERDUE";
	if (s <= 60) return "STARTING";
	if (s < 3600) return strcat("IN ", ftos(floor(s / 60)), "M");
	if (s < 86400) return strcat("IN ", ftos(floor(s / 3600)), strcat("H ", Two(floor(Mod(s, 3600) / 60)), "M"));
	return strcat("IN ", ftos(floor(s / 86400)), strcat("D ", ftos(floor(Mod(s, 86400) / 3600)), "H"));
};
void(vector p, vector z, float pos, float mx) Thumb = {      // a list's thin marker, in the track p, z
	local float h; if (mx <= 0) return; h = z_y * z_y / (z_y + mx); Nine(p + V2(0, (z_y - h) * pos / mx), V2(z_x, h), z_x / 2, "rr-white", C_WHITE, 0.18);
};
string(float v, float dec) Fixed = { return sprintf(dec > 2 ? "%.3f" : dec == 2 ? "%.2f" : dec == 1 ? "%.1f" : "%.0f", v); };      // a figure with so many decimals
string(float n, string one, string many) Count = { return strcat(ftos(n), " ", n == 1 ? one : many); };

// --- text more

void(vector p, string s, float px, vector rgb) Name = { tf = F_DISP; ttr = 0.03; TextAt(p, s, px, rgb); };      // a player's: its case kept
float(string s, float px) NameW = { tf = F_DISP; ttr = 0.03; return TextW(s, px); };
float(vector p, string s, float px, float w, vector rgb) NameFit = {
	tf = F_DISP; ttr = 0.03; s = Fit(s, px, w); TextAt(p, s, px, rgb); return TextW(s, px);
};
float(vector p, string s, float px, float track, float w, vector rgb) LabelFit = {
	TLabel(track); s = Fit(strtoupper(s), px, w); TextAt(p, s, px, rgb); return TextW(s, px);
};
void(float p_x_, float y, string s, float px, float track, vector rgb) LabelR = { TLabel(track); s = strtoupper(s); TextAt(V2(p_x_ - TextW(s, px), y), s, px, rgb); };
void(float cx, float y, string s, float px, float track, vector rgb) LabelC = { TLabel(track); s = strtoupper(s); TextAt(V2(cx - TextW(s, px) / 2, y), s, px, rgb); };
// Words on lines lh apart, w wide at most, in the font set; drawn or only measured. Its height.
float para_lines;
float(vector p, string s, float px, float w, float lh, vector rgb, float draw) Para_ = {
	local float i, n, from, sp, c, x, y, lines, em;
	n = strlen(s); from = 0; sp = -1; x = 0; y = p_y; lines = 0; em = TPx(px);
	for (i = 0; i <= n; i++) {
		c = i < n ? str2chr(s, i) : 10;
		if (c == 10 || (x > w && sp > from)) {
			if (c == 10 && !(x > w && sp > from)) sp = i;
			lines++;
			if (draw && (!para_lines || lines <= para_lines)) TextAt(V2(p_x, y), substring(s, from, sp - from), px, rgb);
			y += lh;
			from = sp + 1;
			if (sp != i) i = sp; else sp = -1;
			x = 0; sp = -1;
			continue;
		}
		if (c == 32) sp = i;
		if (c < 32 || c > 126) c = 63;
		x += ((tf ? qwl_display_adv[c - 32] : qwl_font_adv[c - 32]) + ttr) * em;
	}
	para_lines = 0;
	return y - p_y;
};
float(vector p, string s, float px, float w, float lh, vector rgb) Para = { TBody(); return Para_(p, s, px, w, lh, rgb, 1); };
float(string s, float px, float w, float lh) ParaH = { TBody(); return Para_('0 0 0', s, px, w, lh, '0 0 0', 0); };

// --- pieces

void(vector p, vector z, vector rgb, float a, float len) Wash = { RoundPic(p, z, p, V2(len, z_y), "hwash", rgb, 0); };
void(vector p, vector z, vector rgb, float a, float len) WashLeft = {      // a colour in from a box's left edge
	local float o;
	if (a <= 0.004) return;
	o = PushA(a); RoundPic(p, z, p, V2(len, z_y), "hwash", rgb, RAD); PopA(o);
};
void(vector p, vector z, vector rgb, float a, float len) WashRight = {
	local float o;
	if (a <= 0.004) return;
	o = PushA(a); RoundPic(p, z, V2(p_x + z_x - len, p_y), V2(len, z_y), "ramp-x", rgb, RAD); PopA(o);
};
void(float id, vector p, vector z) RowBox = {      // a list's row: lit and a little bigger under the pointer, pressed. GrowEnd() after what's on it.
	Grow(id, p, z);
	Hit(id, p, z);
	Box(p, z, Hot(id) ? C_BOXHOT : C_BOX);
};
float(float id) Lit = { return Hot(id); };
void(vector p, string s, float id) PanelLink = {      // "ALL GAMES >", ending at p
	local float w;
	w = LabelW(s, 10 * W, 0.25);
	Label(p - V2(w + 16 * W, 0), s, 10 * W, 0.25, Hot(id) ? C_HOT : C_ACCENT);
	Pic(p + V2(-10 * W, CapH(10 * W) / 2 - 5 * W), V2(10 * W, 10 * W), "icon-chevron", 0.9);
	Hit(id, p - V2(w + 24 * W, 8 * W), V2(w + 24 * W, CapH(10 * W) + 16 * W));
};
void(vector p, vector z, string title, string hint) SectionTitle = {
	tf = F_DISP; ttr = 0.02; TextIn(p, z, title, 24 * W, LEFT, C_WHITE);
	if (hint != "") LabelIn(p, z, hint, 10 * W, 0.25, RIGHT, C_DIM);
};
void(vector p, vector z, string title, string hint) Panel = {      // a titled box: its title free over it
	SectionTitle(p, V2(z_x, 36 * W), title, hint);
	Box(p + V2(0, 44 * W), z - V2(0, 44 * W), C_BOX);
};
void(vector p, float w, string label, vector c, string count) GroupHead = {
	local float x, y;
	y = p_y + CapH(11 * W) / 2;
	PicT(V2(p_x - 5 * W, y - 8 * W), V2(16 * W, 16 * W), "diamond", c, 1);
	Label(p + V2(16 * W, 0), label, 11 * W, 0.25, c); x = p_x + 16 * W + LabelW(label, 11 * W, 0.25);
	if (count != "") { TBody(); TextAt(V2(x + 10 * W, p_y), count, 11 * W, C_DIM); x += 10 * W + TextW(count, 11 * W); }
	w = (p_x + w - x - 14 * W) / 2; Fill(V2(x + 14 * W, y), V2(w, 1), C_WHITE, 0.086); Fill(V2(x + 14 * W + w, y), V2(w, 1), C_WHITE, 0.03);
};
float(string cc) FlagArt = { return cc != "" && strstrofs(" at au be br de dk ee fi fr gb hu ie is it lt nl no pl pt ru se ua us ", strcat(" ", strtolower(substring(cc, 0, 2)), " ")) >= 0; };
float(string cc, float h) FlagW = { return cc == "" ? 0 : FlagArt(cc) ? h * 1.6 : LabelW(strtoupper(cc), h * 0.64, 0.3) + h * 0.73; };
void(vector a, vector b, float w, vector c, float al) Line = { if (ui_alpha * al < 0.004) return; a_z = 0; b_z = 0; drawline(max(1, w * ui_v), SP(a), SP(b), c, al * ui_alpha, ui_add); };
void(float cx, float cy, float d, float w, vector c, float a) Cross = { Line(V2(cx - d, cy - d), V2(cx + d, cy + d), w, c, a); Line(V2(cx - d, cy + d), V2(cx + d, cy - d), w, c, a); };
string(float games, float of) Placement = { return of > 0 ? strcat(ftos(bound(0, games, of)), " of ", ftos(of), " placement games played") : "Placement games under way"; };
float(vector p, float h, string cc) Flag = {      // p: its left, its middle's height
	local float w;
	if (cc == "") return 0;
	w = FlagW(cc, h);
	if (FlagArt(cc)) Pic(V2(p_x, p_y - h / 2), V2(w, h), strcat("flag-", strtolower(substring(cc, 0, 2))), 1);
	else { Nine(V2(p_x, p_y - h * 0.55), V2(w, h * 1.1), 3, "rr-surface-3", C_WHITE, 1); LabelIn(V2(p_x, p_y - h * 0.55), V2(w, h * 1.1), cc, h * 0.64, 0.3, CENTER, C_DIM); }
	return w;
};
float av_num[400], av_def[64];
void() AvatarTable = {      // "avatar-12" -> its place in the sheet
	local float i, n, k;
	local string s;
	n = tokenize(avatar_ids);
	for (i = 0; i < 400; i++) av_num[i] = -1;
	for (i = 0; i < n; i++) {
		s = argv(i);
		if (substring(s, 0, 15) == "avatar-default-") { k = stof(substring(s, 15, 3)); if (k < 64) av_def[k] = i + 1; }
		else if (substring(s, 0, 7) == "avatar-") { k = stof(substring(s, 7, 3)); if (k > 0 && k < 400) av_num[k] = i; }
	}
};
float(string id) AvCell = {
	local float k;
	if (id == "") return max(0, av_def[1] - 1);
	if (substring(id, 0, 8) == "default-") { k = stof(substring(id, 8, 3)); if (k > 0 && k < 64 && av_def[k]) return av_def[k] - 1; }
	else if (substring(id, 0, 7) == "avatar-") { k = stof(substring(id, 7, 3)); if (k > 0 && k < 400 && av_num[k] >= 0) return av_num[k]; }
	return AvatarCell(id);
};
void(vector p, float sz, string id, float square) Face = { Avatar(p, V2(sz, sz), AvCell(id), square, 1); };

// The living covers and frames (tools/streams.py's sheets), over their stills. A sheet's first drawing reads it from the disk:
// one at a time, a moment apart, the still till then. an_live: 0 only while the mouse is on it (the shop's and the wardrobe's tiles), -1 never.
float an_live, an_up[ANIMS], an_next, an_k, an_n, an_cols, an_f;
float(string name) AnimAt = {      // which cell it's at (an_k), how far to the next (an_f); 0: it doesn't move, or isn't in yet
	local float i; local string s, c; c = strcat(name, "|");
	for (i = 0; i < ANIMS && strstrofs(an_list[i], c) != 0; i++) {} if (i >= ANIMS) return 0;
	if (!an_up[i]) { if (ui_t < an_next) return 0; an_next = ui_t + 0.12; an_up[i] = 1; }
	s = an_list[i]; an_n = stof(Part(s, 1)); an_cols = stof(Part(s, 2)); an_f = Mod(ui_t / stof(Part(s, 3)), 1) * an_n; an_k = floor(an_f); an_f = an_f - an_k; return 1;
};
float(vector p, vector z) Moves = {
	local vector q, e; if (an_live) return an_live > 0;
	q = SP(p); e = SP(p + z); return ui_mouse_x >= q_x && ui_mouse_y >= q_y && ui_mouse_x < e_x && ui_mouse_y < e_y;
};
float(string id) FrameInner = { local float i; id = strcat(" ", id, " "); i = strstrofs(frame_inner, id); return i < 0 ? 0.6 : stof(substring(frame_inner, i + strlen(id), 5)); };      // its ring's inner edge, of its picture: the portrait's
void(float cx, float cy, float d, string id) FrameArt = {
	local string n; local float w; n = strcat("anim/", id);
	if (!Moves(V2(cx - d / 2, cy - d / 2), V2(d, d)) || !AnimAt(id)) { PicC(cx, cy, d, d, strcat("frames/", id), C_WHITE, 1); return; }
	w = 1 / an_cols; SubPic(V2(cx - d / 2, cy - d / 2), V2(d, d), n, V2(Mod(an_k, an_cols) * w, floor(an_k / an_cols) / ceil(an_n / an_cols)), V2(w, 1 / ceil(an_n / an_cols)), C_WHITE, 1);
};
void(vector p, vector z, string cover) CoverArt = {
	local vector az, a; local float o, k, r, i;
	r = z_x * 16 / 300; if (!Moves(p, z) || !AnimAt(strcat("cover-", cover))) { RoundPic(p, z, p, z, strcat("covers/", cover), C_WHITE, r); return; }
	az = z * 1.012;
	for (i = 0; i < 2; i++) {      // this cell, the next coming in over it
		k = Mod(an_k + i, an_n); a = p + (z - az) * 0.5; a_x -= Mod(k, an_cols) * az_x; a_y -= floor(k / an_cols) * az_y;
		o = PushA(i ? an_f : 1); RoundPic(p, z, a, V2(az_x * an_cols, az_y * ceil(an_n / an_cols)), strcat("anim/cover-", cover), C_WHITE, r); PopA(o);
	}
};
void(vector p, float sz, string id, string frame) Portrait = {      // round, its frame over it
	Face(p, sz, id, 0);
	if (substring(frame, 0, 6) == "frame-") FrameArt(p_x + sz / 2, p_y + sz / 2, sz / FrameInner(frame), frame);
};
void(vector p, vector z, string cover) Cover = { CoverArt(p, z, cover == "" ? "cover-2" : cover); };
void(vector p, vector z, float mvp) Slip = {
	Card(p, z, '0.0784 0.0824 0.0980', 1);
	if (mvp) { WashLeft(p, z, C_GOLD, 0.18, z_x * 0.6); Nine(p, z, RAD, "rim-white", C_GOLD, 0.6); }
};
const vector C_CREAM = '0.969 0.941 0.867';
vector(float r, vector other) PlaceRGB = { return r == 1 ? C_GOLD : r == 2 ? '0.831 0.847 0.871' : r == 3 ? '0.816 0.541 0.322' : other; };
const float RUNE_A = 0.7734;           // the rune's width over its height
vector(float r) QwlrRGB = { return r >= 2 ? '0.949 0.757 0.306' : r >= 1.7 ? '0.290 0.871 0.502' : r >= 1.3 ? '0.525 0.937 0.675' : r >= 0.9 ? C_FG2 : C_LOSS; };
string(float r) QwlrTier = { return r >= 2 ? "EXCEPTIONAL" : r >= 1.7 ? "GREAT" : r >= 1.3 ? "GOOD" : r >= 0.9 ? "AVERAGE" : "POOR"; };
float(float px) QwlrIconW = { return CapH(px) * 1.95; };
void(float x, float cy, float px, float rating) QwlrIcon = { local float h; h = CapH(px) * 1.5; Pic(V2(x, cy - h / 2), V2(h, h), rating >= 0 ? "icon-qwlr" : "icon-qwlr-mono", rating >= 0 ? 1 : 0.35); };
void(vector p, vector z, float rating, float px) QwlrChip = {
	local vector c;
	c = QwlrRGB(rating);
	Nine(p, z, z_y * 0.25, rating >= 2 ? "rr-surface-3" : rating >= 1.3 ? "rr-win-dim" : rating >= 0.9 ? "rr-surface-3" : "rr-loss-dim", C_WHITE, 1);
	if (rating >= 2) Nine(p, z, z_y * 0.25, "rr-white", '0.941 0.663 0.173', 0.2);
	tf = F_DISP; ttr = 0.02; TextIn(p - V2(0, z_y * 0.08), z, Fixed(rating, 2), px, CENTER, c);
	Fill(p + V2(z_y * 0.22, z_y * 0.82), V2((z_x - z_y * 0.44) * min(1, rating / 2.5), max(1, z_y * 0.09)), c, 1);
};
float(float x, float cy, float h) MvpBadge = {
	local float w;
	w = h * 1.6 + LabelW("MVP", h * 0.45, 0.2);
	Card(V2(x, cy - h / 2), V2(w, h), C_GOLD, 1);
	PicT(V2(x + h * 0.35, cy - h * 0.3), V2(h * 0.6, h * 0.6), "icon-star-fill", C_INK, 1);
	Label(V2(x + h * 1.2, cy - CapH(h * 0.45) / 2), "MVP", h * 0.45, 0.2, C_INK);
	return w;
};
float(float h) MvpW = { return h * 1.6 + LabelW("MVP", h * 0.45, 0.2); };
void(float id, vector p, vector z, float a) PickedRow = { local float o; o = PushA(a); Grow(id, p, z); Card(p, z, C_ACCENT, 1); GrowEnd(); PopA(o); };      // a rail's one picked, gliding between them
float gl_at[8], gl_seen[8];
float(float k, float to) Glide = {      // a list's filled row, easing to the one picked
	if (ui_t - gl_seen[k] > 0.3) gl_at[k] = to;
	gl_seen[k] = ui_t; gl_at[k] = Ease(gl_at[k], to, ui_dt, k == 3 ? 16 : 18);
	return gl_at[k];
};
float() PulseK = { return 0.5 + 0.5 * sin(ui_t * 4); };
float(vector p, float h) LiveBadge = {
	local float w;
	w = LabelW("LIVE", h * 0.48, 0.25) + h * 1.45;
	Nine(p, V2(w, h), h * 0.25, "rr-accent", C_WHITE, 1);
	Disc(p_x + h * 0.5, p_y + h / 2, h * 0.16, C_WHITE, 0.55 + 0.45 * PulseK());
	LabelIn(p + V2(h * 0.9, 0), V2(w - h * 0.9, h), "LIVE", h * 0.48, 0.25, LEFT, C_WHITE);
	return w;
};
float(vector p, float h, string s, vector fg, string rim) Badge = {
	local float w;
	w = LabelW(s, h * 0.45, 0.2) + h * 0.8;
	Nine(p, V2(w, h), h * 0.22, "rr-ink", C_WHITE, 0.7); Nine(p, V2(w, h), h * 0.22, rim, C_WHITE, 0.8);
	LabelIn(p, V2(w, h), s, h * 0.45, 0.2, CENTER, fg);
	return w;
};
float(float right, float cy, float px, float w, float l) Record = {      // 22 - 10, ending at right
	local float x;
	THead();
	x = right - TextW(ftos(l), px);
	TextAt(V2(x, cy - CapH(px) / 2), ftos(l), px, C_LOSS);
	x -= TextW("-", px) + px * 0.27; TextAt(V2(x, cy - CapH(px) / 2), "-", px, C_DIM);
	x -= px * 0.26 + TextW(ftos(w), px); TextAt(V2(x, cy - CapH(px) / 2), ftos(w), px, C_WIN);
	return right - x;
};
void(float x, float cy, float sz, string form) Form = {      // the last five: "WWL"
	local float i;
	local string c;
	local vector p;
	for (i = 0; i < 5; i++) {
		p = V2(x + i * sz * 1.2, cy - sz / 2); c = substring(form, i, 1);
		if (c == "") { Nine(p, V2(sz, sz), 4, "rr-surface-3", C_WHITE, 1); continue; }
		Nine(p, V2(sz, sz), 4, c == "W" ? "rr-win-dim" : "rr-loss-dim", C_WHITE, 1);
		Nine(p, V2(sz, sz), 4, c == "W" ? "rim-win-soft" : "rim-loss-soft", C_WHITE, 0.8);
		LabelIn(p, V2(sz, sz), c, sz * 0.42, 0, CENTER, c == "W" ? C_WIN : C_LOSS);
	}
};
float(float sz) FormW = { return 5.8 * sz; };
string(float a) FormOf = {      // a list of true / false, or of "W" / "L"
	local float i, n, v;
	local string s, t;
	n = min(5, JLen(a)); s = "";
	for (i = 0; i < n; i++) { v = JAt(a, i); t = json_get_string(v); s = strcat(s, (t == "W" || t == "L") ? t : json_get_float(v) ? "W" : "L"); }
	return s;
};
void(float id, vector p, vector z, string label, float kind) ButtonOff = {      // not to be pressed yet
	Nine(p, z, min(10, z_y * 0.22), "rr-button-dark", C_WHITE, 1);
	LabelIn(p, z, label, z_y * 0.32, 0.2, CENTER, C_FAINT);
};
void(float id, vector p, float d, float dir) ChevBtn = { local float k, r; k = HotK(id); r = d / 2; Disc(p_x + r, p_y + r, r, C_WHITE, (10 + 24 * k) / 255); PicC(p_x + r + dir * r * 0.1 * k, p_y + r, r * 1.24, r * 1.24, dir < 0 ? "icon-chevron-left" : "icon-chevron", k > 0.5 ? C_HOT : C_FG2, 1); Hit(id, p, V2(d, d)); };
void(vector p, vector z, float n, float a) Embers = {
	local float i, period, ph, pass, h, u, x, y, sz, k, rise;
	ui_add = 1;
	for (i = 0; i < n; i++) {
		period = 9 * (0.6 + 0.8 * Hash(i * 7 + 1)); ph = (ui_t + period * Hash(i * 13 + 2)) / period;
		pass = floor(ph); h = i * 97 + Mod(pass, 64) * 31; u = ph - pass; rise = z_y * 0.75 * (0.45 + 0.55 * Hash(h + 3));
		x = p_x + z_x * Hash(h + 4) + z_x * 0.03 * sin(ui_t * (0.6 + 0.9 * Hash(h + 5)) + i) * u;
		y = p_y + z_y + 8 - rise * u; sz = 2.5 + 4.5 * Hash(h + 6) * Hash(h + 6);
		k = sin(3.14159 * u) * (1 - u * 0.6) * (0.7 + 0.3 * sin(ui_t * (9 + 7 * Hash(h + 7)) + i * 3)) * a;
		if (k <= 0.01) continue;
		PicC(x, y, sz * 7, sz * 7, "glow-white", '1 0.541 0.235', 0.35 * k);
		PicC(x, y, sz * 1.6, sz * 1.6, "glow-white", '1 0.847 0.627', 0.9 * k);
	}
	ui_add = 0;
};

// --- waiting, failed, nothing there

float  wait_t0, wait_seen;
float(float cx, float y, string s, float px, float w, float lh, float lines, vector rgb) ParaMid = {      // in the style that's set, each line in the middle of its row; how tall
	local float n, i, k; local string l, t, u;
	n = tokenizebyseparator(s, " "); l = ""; k = 0; y += (lh - CapH(px)) / 2;
	for (i = 0; i < n; i++) {
		u = argv(i); if (u == "") continue; t = l == "" ? u : strcat(l, " ", u); if (l == "" || TextW(t, px) <= w) { l = t; continue; }
		if (k == lines - 1) { while (strlen(l) > 1 && TextW(strcat(l, "..."), px) > w) l = substring(l, 0, strlen(l) - 1); l = strcat(l, "..."); break; }
		TextAt(V2(cx - TextW(l, px) / 2, y + k * lh), l, px, rgb); k++; l = u;
	}
	if (l != "") { TextAt(V2(cx - TextW(l, px) / 2, y + k * lh), l, px, rgb); k++; }
	return k * lh;
};
float fe_again;      // TRY AGAIN pressed: the spinner a while, whatever comes back meanwhile
void(vector p, vector z, float slot, string what) Fetching = {      // an answer that isn't in, in place of what it would show
	local float w, a, o, cx, cy, slow, tw, x, id;
	local string s;
	cx = p_x + z_x / 2; cy = p_y + z_y / 2;
	if (doc_st[slot] == 3 && ui_t - fe_again > 0.9) {
		id = Do(A_RETRY, "", 0);
		s = api_down ? "CAN'T REACH QWLEAGUE" : strcat("COULDN'T LOAD ", what);
		if (z_y >= 240 * W) {      // the emblem, what failed, why, and the way to try again
			cy -= 84 * W; PicC(cx, cy, 180 * W, 180 * W, "glow-white", C_LOSS, 0.18); Disc(cx, cy, 36 * W, Mix(C_LOSS, C_BG, 0.82), 1);
			PicC(cx, cy, 36 * W, 36 * W, api_down ? "icon-offline" : "icon-alert", C_LOSS, 1); cy += 54 * W;
			LabelC(cx, cy, s, 24 * W, 0.06, C_WHITE); cy += 36 * W; TBody();
			cy += ParaMid(cx, cy, doc_err[slot] == "" ? "Something went wrong on the way." : doc_err[slot], 14 * W, min(z_x - 40 * W, 460 * W), 19 * W, 2, C_FG2);
			Button(id, V2(cx - 80 * W, cy + 14 * W), V2(160 * W, 38 * W), BTN_MUTED, "TRY AGAIN");
			LabelC(cx, cy + 62 * W, "OR WAIT: IT TRIES AGAIN BY ITSELF", 9 * W, 0.3, C_DIM);
			return;
		}
		a = (z_y >= 64 * W && doc_err[slot] != ""); if (a) cy -= 12 * W;      // a line; a second for why, when there's room
		tw = LabelW(s, 11 * W, 0.25); w = LabelW("TRY AGAIN", 11 * W, 0.25); x = cx - (tw + w + 42 * W) / 2;
		PicC(x + 8 * W, cy, 16 * W, 16 * W, api_down ? "icon-offline" : "icon-alert", C_LOSS, 1);
		LabelIn(V2(x + 24 * W, cy - 10 * W), V2(tw, 20 * W), s, 11 * W, 0.25, LEFT, C_LOSS);
		LabelIn(V2(x + 42 * W + tw, cy - 10 * W), V2(w, 20 * W), "TRY AGAIN", 11 * W, 0.25, LEFT, Hot(id) ? C_WHITE : C_ACCENT);
		Hit(id, V2(x + 34 * W + tw, cy - 14 * W), V2(w + 16 * W, 28 * W));
		if (a) { TBody(); ParaMid(cx, cy + 16 * W, doc_err[slot], 12 * W, z_x - 24 * W, 16 * W, 1, C_DIM); }
		return;
	}
	if (ui_t - wait_seen > 0.5) wait_t0 = ui_t;
	wait_seen = ui_t; w = ui_t - wait_t0; slow = w > 5;
	a = ui_t - fe_again < 0.9 ? 1 : Clamp01((w - 0.15) / 0.25);
	if (a <= 0) return;
	o = PushA(a);
	if (z_y >= 120 * W) {      // the spinner over what's coming; slow: that the server is
		cy -= (slow ? 44 : 32) * W; Spinner(cx, cy + 16 * W, 16 * W, C_WHITE);
		LabelC(cx, cy + 46 * W, strcat("LOADING ", what), 11 * W, 0.3, C_DIM);
		if (slow) { TBody(); s = "The server is slow to answer. Still trying..."; TextAt(V2(cx - TextW(s, 12.5 * W) / 2, cy + 68 * W), s, 12.5 * W, C_DIM); }
	}
	else {
		s = slow ? "STILL LOADING  -  THE SERVER IS SLOW" : strcat("LOADING ", what);
		tw = LabelW(s, 11 * W, 0.3); x = cx - (tw + 30 * W) / 2;
		Spinner(x + 10 * W, cy, 10 * W, C_WHITE); LabelIn(V2(x + 30 * W, p_y), V2(tw, z_y), s, 11 * W, 0.3, LEFT, C_DIM);
	}
	PopA(o);
};
void(vector p, vector z, string title, string line, float id, string label) EmptyPanel = {
	Nine(p, z, 14 * W, "rr-surface-grad", C_WHITE, 1);
	PicT(p + V2(z_x * 0.2, -60 * W), V2(z_x * 0.6, 300 * W), "glow-white", C_ACCENT, 0.08);
	Nine(p, z, 14 * W, "rim-border", C_WHITE, 0.8);
	THead(); TextAt(V2(p_x + (z_x - TextW(title, 30 * W)) / 2, p_y + 64 * W), title, 30 * W, C_WHITE);
	TBody(); TextAt(V2(p_x + (z_x - TextW(line, 13 * W)) / 2, p_y + 64 * W + CapH(30 * W) + 16 * W), line, 13 * W, C_DIM);
	if (label != "") Button(id, V2(p_x + z_x / 2 - 100 * W, p_y + 160 * W), V2(200 * W, 48 * W), BTN_PRIMARY, label);
};

// --- choices

float(string labels, float h) PickW = {
	local float i, n, w;
	n = Parts(labels); w = 0;
	for (i = 0; i < n; i++) { tf = F_DISP; ttr = 0.1; w += TextW(Part(labels, i), h * 0.4) + 2 * h * 0.52 + (i ? h * 0.2 : 0); }
	return w;
};
float pick_soft;      // the next row's picked one only shaded in the accent, its edge lit
float(vector p, float h, string labels, float sel, float kind, string arg) PickRow = {      // boxes, the one picked filled
	local float i, n, x, w, id;
	local string s;
	n = Parts(labels); x = p_x;
	for (i = 0; i < n; i++) {
		s = Part(labels, i); id = Do(kind, arg, i);
		tf = F_DISP; ttr = 0.1; w = TextW(s, h * 0.4) + 2 * h * 0.52;
		Grow(id, V2(x, p_y), V2(w, h));
		if (i != sel) Box(V2(x, p_y), V2(w, h), Hot(id) ? C_BOXHOT : C_BOX); else if (!pick_soft) Card(V2(x, p_y), V2(w, h), C_ACCENT, 1); else { Box(V2(x, p_y), V2(w, h), '0.1725 0.0706 0.0627'); Nine(V2(x, p_y), V2(w, h), RAD, "rim-accent", C_WHITE, 1); }
		tf = F_DISP; ttr = 0.1; TextIn(V2(x, p_y), V2(w, h), s, h * 0.4, CENTER, (i == sel || Hot(id)) ? C_WHITE : C_FG2);
		Hit(id, V2(x, p_y), V2(w, h));
		GrowEnd();
		x += w + h * 0.2;
	}
	pick_soft = 0; return x - h * 0.2 - p_x;
};
float(vector p, float h, float px, string labels, float sel, float kind, string arg) Chips = {
	local float i, n, x, w, id, pad;
	local string s;
	n = Parts(labels); x = p_x; pad = h * 32 / 34;
	for (i = 0; i < n; i++) {
		s = Part(labels, i); id = Do(kind, arg, i); w = LabelW(s, px, 0.2) + pad;
		if (i == sel) Nine(V2(x, p_y), V2(w, h), h * 6 / 34, "rr-accent-dim", C_WHITE, 1);
		LabelIn(V2(x, p_y), V2(w, h), s, px, 0.2, CENTER, i == sel ? C_HOT : Hot(id) ? C_WHITE : C_FG2);
		Hit(id, V2(x, p_y), V2(w, h));
		x += w + h * 6 / 34;
	}
	return x - h * 6 / 34 - p_x;
};

// a dropdown: its box now, its list last of all (DropsEnd), so it lies over the page
string drop_on;                 // the one open
string dr_labels; vector dr_p, dr_z; float dr_sel, dr_up;
void(string name, vector p, vector z, string labels, float sel, float light) Dropdown = {
	local float id, s, h, k;
	local vector b, bz;
	id = Do(A_DROP, name, 0);
	k = (Hot(id) || drop_on == name); s = 1 + 0.04 * Hot(id); bz = z * s; b = p - (bz - z) * 0.5; h = bz_y;
	Card(b, bz, light ? (k ? C_WHITE : '0.914 0.914 0.937') : k ? '0.192 0.196 0.247' : '0.153 0.157 0.200', 1);
	tf = F_DISP; ttr = 0.02; TextIn(b + V2(h * 0.42, 0), bz, strtoupper(Part(labels, sel)), h * 0.46, LEFT, light ? '0.078 0.082 0.106' : C_WHITE);
	PicT(b + V2(bz_x - h * 0.86, h * 0.39), V2(h * 0.44, h * 0.22), drop_on == name ? "icon-caret-up" : "icon-caret-down", light ? '0.078 0.082 0.106' : C_WHITE, 1);
	Hit(id, p, z);
	if (drop_on == name) { dr_labels = labels; dr_p = p; dr_z = z; dr_sel = sel; }
};
void() DropsEnd = {
	local float i, n, id, pad, lit, up;
	local vector p, z, o;
	if (drop_on == "" || dr_labels == "") return;
	n = Parts(dr_labels); pad = dr_z_y * 0.14;
	Hit(Do(A_DROP, drop_on, 0), '0 0 0', V2(CW, CH));
	z = V2(dr_z_x, 2 * pad + n * dr_z_y); up = dr_p_y + dr_z_y * 1.14 + z_y > CH - 8;
	p = up ? dr_p - V2(0, z_y + pad) : dr_p + V2(0, dr_z_y + pad);
	Drop(p, z, 18, 0.9);
	Card(p, z, '0.094 0.098 0.122', 1);
	id = DYN + act_n; lit = dr_sel;
	for (i = 0; i < n; i++) if (Hot(id + i)) lit = i;
	for (i = 0; i < n; i++) {
		o = p + V2(pad, pad + i * dr_z_y);
		if (i == lit) Card(o, V2(z_x - 2 * pad, dr_z_y), '0.914 0.914 0.937', 1);
		tf = F_DISP; ttr = 0.02; TextIn(o + V2(dr_z_y * 0.28, 0), V2(z_x, dr_z_y), strtoupper(Part(dr_labels, i)), dr_z_y * 0.46, LEFT, i == lit ? '0.078 0.082 0.106' : C_WHITE);
		Hit(Do(A_OPT, drop_on, i), o, V2(z_x - 2 * pad, dr_z_y));
	}
	dr_labels = "";
};

// --- text fields, by name

const float FLDS = 32;
string fld_name[FLDS], fld_text[FLDS]; float fld_n;
string fld_on; float fld_pos, fld_max;
float(string n) FldAt = {
	local float i;
	for (i = 0; i < fld_n; i++) if (fld_name[i] == n) return i;
	if (fld_n < FLDS) fld_n++;
	fld_name[fld_n - 1] = n; fld_text[fld_n - 1] = "";
	return fld_n - 1;
};
string(string n) Fld = { return fld_text[FldAt(n)]; };
void(string n, string s) FldSet = { fld_text[FldAt(n)] = s; if (fld_on == n) fld_pos = strlen(s); };
void(string n) FldFocus = { fld_max = 0; fld_on = n; fld_pos = n == "" ? 0 : strlen(Fld(n)); };
float fld_px;                   // its text this big (0: 14)
string fld_nine;                // ...its plate, the next one's ("": rr-surface-2)
void(string n, vector p, vector z, string holder) Field = {
	local float id, w, from, px;
	local string s;
	px = fld_px ? fld_px : 14; id = Do(A_FIELD, n, 0); s = Fld(n);
	Nine(p, z, RAD, fld_nine == "" ? "rr-surface-2" : fld_nine, C_WHITE, 1); fld_nine = "";
	if (fld_on == n) Nine(p - V2(1, 1), z + V2(2, 2), RAD + 1, "rim-accent", C_WHITE, 1);
	TBody();
	if (s == "") BodyIn(p + V2(14, 0), z - V2(28, 0), holder, px, LEFT, C_DIM);
	from = 0;
	while (from < fld_pos && fld_on == n && TextW(substring(s, from, fld_pos - from), px) > z_x - 32) from++;
	Clip(p + V2(12, 0), z - V2(24, 0));
	BodyIn(p + V2(14, 0), z, substring(s, from, 400), px, LEFT, C_FG);
	ClipEnd();
	if (fld_on == n && Mod(ui_t * 2, 2) < 1) { TBody(); w = TextW(substring(s, from, fld_pos - from), px); Fill(p + V2(15 + w, 9), V2(1.5, z_y - 18), C_ACCENT, 1); }
	Hit(id, p, z);
};
float(float key, float chr) FldKey = {      // typed into the field that has the keys: 1 it took it, 2 ENTER
	local string s;
	local float n;
	if (fld_on == "") return 0;
	s = Fld(fld_on); n = strlen(s);
	if (key == 27) { FldFocus(""); return 1; }
	if (key == 13 || key == 172) return 2;
	if (key == 127) { if (fld_pos > 0) { s = strcat(substring(s, 0, fld_pos - 1), substring(s, fld_pos, n)); fld_pos--; } }
	else if (key == 148) s = strcat(substring(s, 0, fld_pos), substring(s, fld_pos + 1, n));
	else if (key == 130) fld_pos = max(0, fld_pos - 1);
	else if (key == 131) fld_pos = min(n, fld_pos + 1);
	else if (key == 151) fld_pos = 0;
	else if (key == 152) fld_pos = n;
	else if (chr >= 32 && chr <= 126) { if (n < (fld_max ? fld_max : 200)) { s = strcat(substring(s, 0, fld_pos), chr2str(chr), substring(s, fld_pos, n)); fld_pos++; } }
	else return key < 500;
	fld_text[FldAt(fld_on)] = s;
	return 1;
};

// --- scrolling

void() ScrollStep = { sc_to = bound(0, sc_to, sc_max); sc_pos = Ease(sc_pos, sc_to, ui_dt, 14); if (fabs(sc_pos - sc_to) < 0.1) sc_pos = sc_to; };
void(float y) ScrollEnd = {      // the page's content ended at y, scrolled as it is
	sc_max = max(0, y + sc_pos + 20 * W - PB);
	if (sc_max > 0) Pic(V2(0, PB - 48), V2(CW, 48), "shade-bottom", 0.85);
};

// --- the dialog every overlay stands in

float  dg_in, dg_n, dg_id[3], dg_kind[3], dg_hold;      // (held: no way out of it but its buttons)
string dg_lab[3];
vector dg_p, dg_z;              // its inside
void(float id, float kind, string label) DlgBtn = { dg_id[dg_n] = id; dg_kind[dg_n] = kind; dg_lab[dg_n] = label; dg_n++; };      // before DialogBegin: from its foot's right
float(float pad) DlgFootW = { local float i, w; w = -12 * W; for (i = 0; i < dg_n; i++) w += max(120 * W, LabelW(dg_lab[i], 12 * W, 0.3) + pad) + 12 * W; return w; };      // its buttons side by side
void(float w, float h, string kicker, string title, vector tone, float k) DialogBegin = {      // DialogEnd() after
	local vector p, z;
	local float id, i, bw, x, pad;
	k = OutCubic(k); dg_in = PushA(k);
	Fill('0 0 0', V2(CW, CH), '0.0157 0.0157 0.0235', 0.8235);
	Hit(dg_hold ? 1 : Do(A_OVER, "", 0), '0 0 0', V2(CW, CH));
	pad = 56 * W; if (DlgFootW(pad) > w) { pad = max(20 * W, pad - (DlgFootW(pad) - w) / dg_n); w = max(w, DlgFootW(pad)); }      // (a small window: its smallest text is large for the box, and the buttons would stand out of it)
	z = V2(w + 60 * W, h + 148 * W + (dg_n ? 60 * W : 0)); p = V2((CW - z_x) / 2, (CH - z_y) / 2 + 16 * W * (1 - k));
	Drop(p, z, 40 * W, 0.9); Nine(p, z, 14 * W, "rr-white", C_S1, 1);
	Clip(p + '3 3 0', z - '6 6 0'); PicT(p - V2(160 * W, 200 * W), V2(520 * W, 400 * W), "glow-white", tone, 0.12); ClipEnd();
	Hit(Do(A_NONE, "", 0), p, z);
	Label(p + V2(30 * W, 26 * W), kicker, 9 * W, 0.45, tone);
	tf = F_DISP; ttr = 0.04; TextAt(p + V2(30 * W, 48 * W), Fit(title, 28 * W, w - 30 * W), 28 * W, C_WHITE);
	Fill(p + V2(30 * W, 96 * W - 1), V2(w, 1), C_WHITE, 0.055);
	if (!dg_hold) {
		id = Do(A_OVER, "", 0); x = z_x - 52 * W;
		if (Hot(id)) Nine(p + V2(x, 22 * W), V2(30 * W, 30 * W), 6 * W, "rr-surface-hi", C_WHITE, 1);
		Cross(p_x + x + 15 * W, p_y + 37 * W, 6 * W, 1.6 * W, Hot(id) ? C_WHITE : C_DIM, 1); Hit(id, p + V2(x, 22 * W), V2(30 * W, 30 * W));
	}
	x = p_x + z_x - 30 * W;
	for (i = 0; i < dg_n; i++) { bw = max(120 * W, LabelW(dg_lab[i], 12 * W, 0.3) + pad); x -= bw; Button(dg_id[i], V2(x, p_y + z_y - 68 * W), V2(bw, 38 * W), dg_kind[i], dg_lab[i]); x -= 12 * W; }
	dg_n = 0; dg_p = p + V2(30 * W, 118 * W); dg_z = V2(w, h);
};
void() DialogEnd = { PopA(dg_in); };

// --- the match's sides: QW's shirt colours, a clan's kit, a map's board

string qw_sw = "7b7b7b|533b1b|4f4f73|373707|470000|5f4707|8f4333|7f533f|573743|5f333f|6b5747|2f4337|7b6307|2f2f7f|b7330f|8b0000|000000";
string qw_br = "b8b8b8|b8833c|7e7eb8|b8b817|b80000|b88a0e|b85642|b8785b|b8748e|b8637a|b8967a|81b897|b8940a|4444b8|b8330f|b80000|8a8a8a";
vector qw_sv[17], qw_bv[17]; float qw_ready;
float(string s, float i) Hex2 = {
	local float a, b;
	a = str2chr(s, i); b = str2chr(s, i + 1);
	return ((a > 96 ? a - 87 : a - 48) * 16 + (b > 96 ? b - 87 : b - 48)) / 255;
};
vector(string s) HexRGB = { local vector v; v_x = Hex2(s, 0); v_y = Hex2(s, 2); v_z = Hex2(s, 4); return v; };
void() QwColours = { local float i; for (i = 0; i < 17; i++) { qw_sv[i] = HexRGB(Part(qw_sw, i)); qw_bv[i] = HexRGB(Part(qw_br, i)); } };
vector(float c) Swatch = { return qw_sv[bound(0, c, 16)]; };
vector(float c) Bright = { return qw_bv[bound(0, c, 16)]; };
// the two sides being drawn: their kits (-1: none), names and tags (SidesOf)
float  sd_top[3], sd_bot[3]; string sd_name[3], sd_tag[3], sd_gold[3], sd_slug[3]; float sd_clans;
void(float a, float b) SidesOf = {      // two clans' briefs, or nothing
	local float i, c;
	sd_clans = (a && b && JLen(a) != 1);
	for (i = 1; i < 3; i++) {
		c = i == 1 ? a : b;
		sd_top[i] = Nil(J(c, "topcolor")) ? -1 : JF(c, "topcolor"); sd_bot[i] = Nil(J(c, "bottomcolor")) ? -1 : JF(c, "bottomcolor");
		sd_name[i] = JS(c, "name"); sd_tag[i] = JS(c, "team"); sd_gold[i] = JS(c, "team_gold"); sd_slug[i] = JS(c, "slug");
	}
	if (sd_top[1] == sd_top[2]) { sd_top[1] = -1; sd_top[2] = -1; }
};
const vector C_T1 = '1.0000 0.4157 0.3608';      // a side's score, seats and votes: red...
const vector C_T1D = '0.6275 0.2510 0.2510';     // ...lost...
const vector C_T2 = '0.4902 0.5490 1.0000';      // ...blue...
const vector C_T2D = '0.2902 0.3373 0.6275';
vector(float t) SideRGB = { return (t < 1 || t > 2) ? '0.541 0.541 0.541' : sd_top[t] >= 0 ? Bright(sd_top[t]) : t == 1 ? C_SIDE1 : C_SIDE2; };
// your match's sides, 1 yours, 2 theirs, in what they wear in the game (SideColours, room.qc). After the client's Side_Make, MatchFx_KitFrame, MatchFx_KitText
void(float t, float top, float pants) SideMade = {
	local vector c; if (pants < 0) pants = top;
	c = top >= 0 ? Bright(top) : t == 2 ? C_SIDE1 : C_SIDE2; if (t == 2) cs_them = c; else cs_us = c;
	cs_bot[t] = top >= 0 ? Bright(pants) : c; cs_tk[t] = top == 16; cs_bk[t] = pants == 16;
};
void(vector p, float s, float t) KitFrame = {      // a portrait's frame: the shirt's colour over the pants', split across the middle
	local float r; local vector c; r = s * 0.1345; c = t == 2 ? cs_them : cs_us;
	if (c == cs_bot[t]) { Nine(p, V2(s, s), r, "rim-white-6", c, 1); return; }
	Clip(p, V2(s, s / 2)); Nine(p, V2(s, s), r, "rim-white-6", c, 1); ClipEnd();
	Clip(p + V2(0, s / 2), V2(s, s / 2)); Nine(p, V2(s, s), r, "rim-white-6", cs_bot[t], 1); ClipEnd();
};
void(vector p, vector z, string s, float px, float align, float t, vector c, float ink) KitText = {      // its name in the style set: the pants' colour under the shirt's, one colour's in c; ink: on a strip of the shirt's own, so white
	local float d, k; local vector a; a = t == 2 ? cs_them : cs_us; k = cs_tk[t]; d = bound(2, px * 0.075, 3);
	if (a == cs_bot[t] && !k) { TextIn(p, z, s, px, align, c); return; }
	if (ink) { a = C_WHITE; k = 0; }
	TextIn(p + V2(d, d), z, s, px, align, k ? C_WHITE : cs_bk[t] ? C_BLACK : cs_bot[t]);      // (a black name: white under it, whatever the pants)
	TextIn(p, z, s, px, align, k ? C_BLACK : a);
};
vector(float t) SideBox = { return (t < 1 || t > 2) ? '0.271 0.271 0.310' : sd_top[t] >= 0 ? Swatch(sd_top[t]) : t == 1 ? '0.376 0 0' : '0.212 0.212 0.573'; };
void(vector p, vector z, float r, float t) KitFill = {
	Nine(p, z, r, "rr-white", SideBox(t), 1);
	if (t < 1 || t > 2 || sd_top[t] < 0 || sd_bot[t] < 0 || sd_bot[t] == sd_top[t]) return;
	Clip(p + V2(0, z_y / 2), V2(z_x, z_y / 2)); Nine(p, z, r, "rr-white", Swatch(sd_bot[t]), 1); ClipEnd();
};
void(vector p, vector z, float t) ClanTag = {
	KitFill(p, z, 4 * W, t);
	TLabel(0.3); Gold(sd_gold[t]); TextIn(p, z, Fit(strtoupper(sd_tag[t]), 9 * W, z_x - 4), 9 * W, CENTER, C_WHITE);
};
void(vector p, vector z, float frags, float t) FragBox = { KitFill(p, z, 3 * W, t); tf = F_DISP; ttr = 0.02; TextIn(p, z, ftos(frags), z_y * 0.7, CENTER, C_WHITE); };
const float SHADE = 0.784;      // text on a picture: a dark copy a pixel under it, the client's 200 of 255
float(vector p, string s, float px, float w, vector rgb) ShadowName = {      // body type on a picture
	local float o; TBody(); s = Fit(s, px, w); o = PushA(SHADE); TextAt(p + V2(1, 1), s, px, C_BLACK); PopA(o); TextAt(p, s, px, rgb); return TextW(s, px);
};
void(vector p, string s, float px, float track, float w, vector rgb, float a) ShadowLabel = { local float o; o = PushA(SHADE); LabelFit(p + V2(1, 1), s, px, track, w, C_BLACK); PopA(o); o = PushA(a); LabelFit(p, s, px, track, w, rgb); PopA(o); };
void(vector p, vector z, string map, string title) MapTile = {
	MapShot(p, z, map, 8 * W);
	Nine(p, z, 8 * W, "rr-white", C_BLACK, 0.353);
	if (title != "") ShadowLabel(p + V2(14 * W, 12 * W), title, 10 * W, 0.3, z_x - 44 * W, C_WHITE, 0.902);
};
// a map's board: its lines put in by BoardLine, then drawn
const float BL = 16;
string bd_nm[3], bd_gold[3]; float bd_on;      // the sides' names on it, for one that's always to have them (else clans' tags alone)
string(float t) BoardTag = { return bd_on ? bd_nm[t] : sd_clans ? sd_tag[t] : ""; };
float  bl_n, bl_f[BL], bl_t[BL]; string bl_who[BL], bl_user[BL];
void() BoardNew = { bl_n = 0; };
void(string who, string user, float frags, float team) BoardLine = {      // kept by frags, the most first
	local float i;
	if (bl_n >= BL) return;
	for (i = bl_n; i > 0 && bl_f[i - 1] < frags; i--) { bl_f[i] = bl_f[i - 1]; bl_t[i] = bl_t[i - 1]; bl_who[i] = bl_who[i - 1]; bl_user[i] = bl_user[i - 1]; }
	bl_f[i] = frags; bl_t[i] = team; bl_who[i] = who; bl_user[i] = user; bl_n++;
};
float(float n, float team) BoardH = { return (team ? 54 * W : 0) + n * 20 * W; };
void(vector p, vector z, float f1, float f2, float winner, float team, float centred) Board = {
	local float x, y, bw, w, k, t, room, id, px;
	room = z_x - 70 * W; bw = z_x - 28 * W; px = 11.5 * W;
	if (winner) Disc(p_x + z_x - 16 * W, p_y + 12 * W + CapH(10 * W) / 2, 3.5 * W, SideRGB(winner), 1);
	if (centred) {
		bw = 0; TBody();
		for (k = 0; k < bl_n; k++) bw = max(bw, 38 * W + min(TextW(bl_who[k], px), room));
		if (team) for (k = 1; k < 3; k++) if (BoardTag(k) != "") bw = max(bw, 42 * W + min(room, LabelW(BoardTag(k), 9 * W, 0.3)));
	}
	x = centred ? p_x + (z_x - bw) / 2 : p_x + 14 * W;
	y = p_y + 36 * W + max(0, (z_y - 48 * W - BoardH(bl_n, team)) / 2);
	if (team) {
		for (k = 0; k < 2; k++) {
			t = (f2 > f1) ? 2 - k : 1 + k;
			FragBox(V2(x, y + 2 * W), V2(34 * W, 17 * W), t == 1 ? f1 : f2, t);
			if (BoardTag(t) != "") { w = PushA(SHADE); LabelFit(V2(x + 42 * W, y + 10 * W - CapH(9 * W) / 2) + '1 1 0', BoardTag(t), 9 * W, 0.3, room, C_BLACK); PopA(w); w = PushA(0.843); Gold(bd_on ? bd_gold[t] : sd_gold[t]); LabelFit(V2(x + 42 * W, y + 10 * W - CapH(9 * W) / 2), BoardTag(t), 9 * W, 0.3, room, C_WHITE); PopA(w); }
			y += 20 * W;
		}
		Pic(V2(x, y + 6 * W), V2(bw, 1), "line-fade", 0.7);
		y += 14 * W;
	}
	for (k = 0; k < bl_n; k++) {
		id = bl_user[k] != "" ? Do(A_PLAYER, bl_user[k], 0) : 0;
		FragBox(V2(x, y + 2 * W), V2(30 * W, 17 * W), bl_f[k], bl_t[k]);
		w = ShadowName(V2(x + 38 * W, y + 10 * W - CapH(px) / 2), bl_who[k], px, room, Hot(id) ? C_HOT : C_WHITE);
		if (id) Hit(id, V2(x + 34 * W, y), V2(w + 8 * W, 20 * W));
		y += 20 * W;
	}
};
void(vector p, vector z, float w, vector c) PanelLeft = { p += '1 1 0'; w--; Clip(p, V2(w, z_y - 2)); Nine(p, V2(w + 2 * RAD, z_y - 2), RAD - 1, "rr-white", c, 1); ClipEnd(); };      // a box's left end in a colour, square where it stops
var float sc_tr = 0.02, sc_mtr = 0.02;
void(float cx, float cy, string a, string b, string mark, float px, float mpx, float gap, vector ca, vector cb) Score = {      // two figures about a mark at cx (sc_tr, sc_mtr: their tracking)
	tf = F_DISP; ttr = sc_tr; TextAt(V2(cx - gap - TextW(a, px), cy - CapH(px) / 2), a, px, ca); TextAt(V2(cx + gap, cy - CapH(px) / 2), b, px, cb);
	ttr = sc_mtr; TextAt(V2(cx - TextW(mark, mpx) / 2, cy - CapH(mpx) / 2), mark, mpx, C_DIM); sc_tr = sc_mtr = 0.02;
};
float stg_final;      // the last one's the game that decides it
string(float o) StageText = {      // where in its event a game sits, as the site has it: a playoff round's counted from the bracket's last
	local float r, n, back; local string st, note, two;
	st = JS(o, "stage"); note = JS(o, "bracket_note"); two = JS(o, "bracket_type"); r = JF(o, "round"); n = JF(o, "playoff_rounds"); back = (n > 0 && r > 0) ? n - r : -1;
	stg_final = (note == "grand_final" || note == "grand_final_reset" || (st == "playoff" && two != "double" && note == "" && !back));
	if (note == "third_place") return "THIRD PLACE"; if (note == "grand_final") return "GRAND FINAL"; if (note == "grand_final_reset") return "GRAND FINAL RESET";
	if (note == "lower") return (n > 0 && r == 2 * (n - 1)) ? "LOWER FINAL" : r > 0 ? strcat("LOWER ROUND ", ftos(r)) : "LOWER BRACKET";
	if (two == "double" && note == "") return !back ? "UPPER FINAL" : back == 1 ? "UPPER SEMIFINAL" : r > 0 ? strcat("UPPER ROUND ", ftos(r)) : "UPPER BRACKET";
	if (st == "playoff") return !back ? "FINAL" : back == 1 ? "SEMIFINAL" : back == 2 ? "QUARTERFINAL" : r > 0 ? strcat("PLAYOFFS - ROUND ", ftos(r)) : "PLAYOFFS";
	return st != "group" ? "" : r > 0 ? strcat("GROUP - ROUND ", ftos(r)) : "GROUP STAGE";
};
string(float t) StageOf = { local string s, d; s = StageText(t); d = JS(t, "division"); return strcat(d, (d != "" && s != "") ? " - " : "", s); };      // ...its division first, where there's more than one
void(vector p, vector z, string event, string stage, float final) EventBar = {      // a tournament game's, its clans facing off if there's room
	local float x, cy, w, t, fw;
	cy = p_y + z_y / 2; x = p_x + 14 * W;
	Clip(p, z); WashLeft(p, z + V2(0, 8), C_GOLD, 0.24, z_x * 0.9); ClipEnd();
	Fill(p + V2(0, z_y - 1), V2(z_x, 1), C_WHITE, 0.055);
	Nine(V2(x, cy - 15 * W), V2(30 * W, 30 * W), 6 * W, "rr-white", C_GOLD, 1); PicC(x + 15 * W, cy, 18 * W, 18 * W, "icon-tournaments", C_BLACK, 0.85);
	x += 42 * W; tf = F_DISP; ttr = 0.04; event = Fit(strtoupper(event == "" ? "TOURNAMENT" : event), 19 * W, z_x * 0.45);
	TextAt(V2(x, cy - CapH(19 * W) / 2), event, 19 * W, C_WHITE); x += TextW(event, 19 * W) + 18 * W;
	if (stage != "") {
		w = LabelW(stage, 10.5 * W, 0.28);
		if (final) { Nine(V2(x, cy - 11 * W), V2(w + 20 * W, 22 * W), 4 * W, "rr-white", C_GOLD, 1); Label(V2(x + 10 * W, cy - CapH(10.5 * W) / 2), stage, 10.5 * W, 0.28, C_BLACK); x += 20 * W; }
		else Label(V2(x, cy - CapH(10.5 * W) / 2), stage, 10.5 * W, 0.28, C_GOLD);
		x += w + 24 * W;
	}
	if (!sd_clans) return;
	fw = HeadW(sd_name[1], 17 * W) + HeadW(sd_name[2], 17 * W) + 2 * 54 * W + LabelW("VS", 10 * W, 0.3) + 36 * W;
	if (p_x + z_x - 14 * W - fw < x) return;
	x = p_x + z_x - 14 * W - fw;
	ClanTag(V2(x, cy - 11 * W), V2(42 * W, 22 * W), 1); Head(V2(x + 54 * W, cy - CapH(17 * W) / 2), sd_name[1], 17 * W, C_WHITE);
	x += 54 * W + HeadW(sd_name[1], 17 * W) + 18 * W; Label(V2(x, cy - CapH(10 * W) / 2), "VS", 10 * W, 0.3, C_DIM); x += LabelW("VS", 10 * W, 0.3) + 18 * W;
	Head(V2(x, cy - CapH(17 * W) / 2), sd_name[2], 17 * W, C_WHITE); x += HeadW(sd_name[2], 17 * W) + 12 * W;
	ClanTag(V2(x, cy - 11 * W), V2(42 * W, 22 * W), 2);
};
void(vector p, vector z, string name, string tag, float top, float bot, float glow) Banner = {      // a clan's cloth, two wide by three tall
	local float bw, h, i, px, n;
	local string t;
	bw = min(z_x, z_y / 1.5); p = V2(p_x + (z_x - bw) / 2, p_y + (z_y - bw * 1.5) / 2); z = V2(bw, bw * 1.5);
	h = 7; n = strlen(name); for (i = 0; i < n; i++) h = Mod(h * 31 + str2chr(name, i), 4);
	if (glow > 0) PicC(p_x + z_x / 2, p_y + z_y / 2, z_x * 2.2, z_y * 1.8, "glow-white", Bright(top), glow);
	Pic(p + V2(z_x * 0.04, z_x * 0.06), z, "banner/shadow", 1); Pic(p, z, "banner/bar", 1);
	PicT(p, z, "banner/cloth", Swatch(top), 1); PicT(p, z, strcat("banner/pat", ftos(h)), Bright(bot), 0.75);
	Pic(p, z, "banner/folds", 0.9); Pic(p, z, "banner/sheen", 0.22); PicT(p, z, "banner/trim", '0.949 0.784 0.478', 0.95);
	t = ""; name = strtoupper(tag == "" ? name : tag); n = strlen(name); for (i = 0; i < n && strlen(t) < 4; i++) if (strstrofs("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", substring(name, i, 1)) >= 0) t = strcat(t, substring(name, i, 1)); px = z_x * (strlen(t) > 2 ? 0.32 : 0.4); tf = F_DISP; ttr = 0.02;
	if (TextW(t, px) > z_x * 0.66) px = px * z_x * 0.66 / TextW(t, px);
	if (px < 9) return;
	i = PushA(0.667); TextIn(p + V2(0, z_y * 0.2 + 1), V2(z_x, z_y * 0.4), t, px, CENTER, C_BLACK); PopA(i); TextIn(p + V2(0, z_y * 0.2), V2(z_x, z_y * 0.4), t, px, CENTER, C_WHITE);
};
void(float node, vector p, vector z, float glow) ClanBanner = { Banner(p, z, JS(node, "name"), JS(node, "team"), JF(node, "topcolor"), JF(node, "bottomcolor"), glow); };

// --- the reel: a long series' maps, five at a time

float reel_id[24], reel_at[24], reel_pos[24];
float(float slot, float id, float n, float focus, float shown) Reel = {      // steps it; where it stands
	if (slot >= 24) return 0;
	if (reel_id[slot] != id) { reel_id[slot] = id; reel_at[slot] = bound(0, focus >= 0 ? focus - floor(shown / 2) : 0, max(0, n - shown)); reel_pos[slot] = reel_at[slot]; }
	reel_at[slot] = bound(0, reel_at[slot], max(0, n - shown));
	reel_pos[slot] = Ease(reel_pos[slot], reel_at[slot], ui_dt, 14);
	return reel_pos[slot];
};
void(vector p, vector z, float slot, float n, float shown) ReelArrows = {
	local float d, id, more, tw, x, hot;
	local vector b;
	if (slot >= 24) return;
	for (d = -1; d < 2; d += 2) {
		more = d < 0 ? reel_at[slot] : n - reel_at[slot] - shown;
		if (more <= 0) continue;
		id = Do(A_REEL, ftos(slot), d); b = V2(d < 0 ? p_x + 10 * W : p_x + z_x - 72 * W, p_y + z_y / 2 - 17 * W);
		Box(b, V2(62 * W, 34 * W), Hot(id) ? C_S3 : C_BG);
		THead(); tw = TextW(ftos(more), 14.28 * W); x = b_x + (62 * W - tw - 21 * W) / 2; hot = HotK(id) > 0.5;
		TextIn(V2(d < 0 ? x + 21 * W : x, b_y), V2(tw, 34 * W), ftos(more), 14.28 * W, LEFT, hot ? C_WHITE : C_FG);
		PicC(d < 0 ? x + 8.5 * W : x + tw + 12.5 * W, b_y + 17 * W, 17 * W, 17 * W, d < 0 ? "icon-chevron-left" : "icon-chevron", hot ? C_HOT : C_FG, 1);
		Hit(id, b, V2(62 * W, 34 * W));
	}
};

// --- going about

float se_choose;      // SETTINGS: its two cards up first
void() Arrived = { if (scr == SCR_SETTINGS) se_choose = 1; else if (scr == SCR_LADDER) FldSet("ladder", ""); else if (scr == SCR_CLANS) FldSet("clans", ""); };      // from another page: it starts over, its search too
float sw_t0, sw_dir;      // TOURNAMENTS: from the circuit into one (1) or back (-1), and when: the view left slides off
float(float s) TabOf = { return s == SCR_CLAN ? SCR_CLANS : s == SCR_EVENT ? SCR_TOURN : s; };      // the tab a place is in: within it nothing but the place comes in
void(float s, string arg) Go = {
	local float in;
	if (s == scr && arg == pg_arg) return;
	in = (TabOf(s) == TabOf(scr) && s != SCR_PROFILE && s != SCR_MATCH);
	if (hist_n == HIST) { local float i; for (i = 1; i < HIST; i++) { hist_scr[i - 1] = hist_scr[i]; hist_arg[i - 1] = hist_arg[i]; hist_tab[i - 1] = hist_tab[i]; } hist_n--; }
	if (s != SCR_MATCH || scr != SCR_MATCH || !hist_n) { hist_scr[hist_n] = scr; hist_arg[hist_n] = pg_arg; hist_tab[hist_n] = pg_tab[scr]; hist_n++; }      // (report to report: BACK is still out of them)
	scr = s; pg_arg = arg; go_t0 = ui_t; if (!in) menu_t0 = ui_t; ViewNew(); drop_on = ""; FldFocus(""); over = ""; if (s == SCR_EVENT) { sw_t0 = ui_t; sw_dir = 1; }
	if (s != SCR_RECENT && s != SCR_LADDER && s != SCR_SHOP) { pg_tab[s] = 0; pg_sub[s] = 0; }
	Arrived(); if (in && s == SCR_CLAN) Sound("confirm"); else { Sound("tick"); if (!in) Sound("whoosh"); }
};
void() GoBack = {      // BACK and ESC in a place stepped into: a clan's to the directory, a tournament's to the circuit, the ladder's home, the rest's to where they were opened from
	local float s, was;
	s = scr == SCR_CLAN ? SCR_CLANS : scr == SCR_EVENT ? SCR_TOURN : SCR_HOME; pg_arg = "";
	if (s == SCR_CLANS || scr == SCR_SETUP) Sound("back"); if (s != SCR_CLANS) Sound("tick"); if (s == SCR_HOME) Sound("whoosh");
	if (hist_n && (scr == SCR_PROFILE || scr == SCR_MATCH || scr == SCR_SETTINGS || scr == SCR_SETUP)) { hist_n--; s = hist_scr[hist_n]; pg_arg = hist_arg[hist_n]; pg_tab[s] = hist_tab[hist_n]; if (s == SCR_SIGNIN) s = SCR_HOME; }
	was = scr; scr = s; if (TabOf(s) != TabOf(was) || s == was) menu_t0 = go_t0 = ui_t; else if (s == SCR_TOURN) { go_t0 = sw_t0 = ui_t; sw_dir = -1; }      // (the directory's search stands still)
	ViewNew(); drop_on = ""; FldFocus(""); if (was != SCR_CLAN) Arrived(); if (s == SCR_EVENT) sw_t0 = -10;
};

float pt_off;
void(float off) PointerOff = { if (off == pt_off) return; pt_off = off; if (menu_open) setcursormode(1, off ? "none" : "gfx/qwl/ui-cursor.png", '0 0 0.17'); };
void(float open) MenuShow = {
	if (open == menu_open) return;
	menu_open = open;
	setkeydest(open ? 2 : 0);
	if (open) { menu_t0 = ui_t; setcursormode(1, pt_off ? "none" : "gfx/qwl/ui-cursor.png", '0 0 0.17'); }
	else setcursormode(0);
};

