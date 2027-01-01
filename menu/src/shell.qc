// The top bar and the queue box, after the client's qwl_menu_shell.c.

const float TB_Y = 14;
const float TB_H = 56;
const float BAR_H = 70;

const float H_BACK = 1;          // a dialog's ground: takes the click
const float H_PLAY = 2;
const float H_OUTCOME = 12;
const float H_GEAR = 3;
const float H_QUEUE = 4;
const float H_READY = 5;
const float H_DECLINE = 6;
const float H_NEXT = 7;
const float H_REQUEUE = 8;
const float H_COPY = 9;
const float H_CLOSE = 10;
const float H_SIGNOUT = 11;
const float H_POTG = 13;
const float H_QUIT = 26;         // the top bar's quit...
const float H_QUITYES = 27;      // ...what it asks
const float H_AWAY = 28;         // ready, out of the ready check while the rest say so
const float H_RETRY = 14;
const float H_REPORT = 15;
const float H_TILE = 16;         // ...the modes
const float H_CARD = 24;         // ...a mode's queues
const float H_PICK = 72;         // ...the ballot (POOL each)
const float H_BAN = 84;
const float H_MAP = 96;

float nc_l, nc_r, nc_rad; var float nc_at = 10;
// the part (q, w) of a shape whose left corners are rounded by rl, its right by rr
void(vector p, vector z, vector q, vector w, vector c, float a) EndsPart = {
	local float x0, x1, e;
	x0 = max(q_x, p_x + nc_l); e = q_x + w_x; x1 = min(e, p_x + z_x - nc_r);
	if (nc_l && q_x < p_x + nc_l) { Clip(q, V2(min(e, p_x + nc_l) - q_x, w_y)); Nine(p, V2(2 * nc_l, z_y), nc_l, "rr-white", c, a); ClipEnd(); }
	if (nc_r && e > p_x + z_x - nc_r) { x0 = max(q_x, p_x + z_x - nc_r); Clip(V2(x0, q_y), V2(e - x0, w_y)); Nine(V2(p_x + z_x - 2 * nc_r, p_y), V2(2 * nc_r, z_y), nc_r, "rr-white", c, a); ClipEnd(); x0 = max(q_x, p_x + nc_l); }
	if (x1 > x0) Solid(V2(x0, q_y), V2(x1 - x0, w_y), c, a);
};
void(vector p, vector z, float id, float on) NavCell = {      // (its ends' corners: nc_l, nc_r; how long since it came: nc_at)
	local float k, g;
	k = HotK(id);
	if (on) { EndsPart(p, z, p, z, C_ACCENT, 0.3); g = z_x * OutCubic(Clamp01(min(FlashU(id) * 0.45, nc_at) / 0.24)); EndsPart(p, z, V2(p_x + (z_x - g) / 2, p_y + z_y - 3), V2(g, 3), C_ACCENT, 1); }
	else if (k > 0.01) EndsPart(p, z, p, z, C_ACCENT, 0.16 * k);
	k = FlashU(id);
	if (k < 1) { k = 1 - (1 - k) * (1 - k); EndsPart(p, z, p, z, Mix(C_WHITE, C_HOT, min(1, k * 1.6)), 1 - k); }
	Hit(id, p, z);
};
void(vector p, vector z, string n, vector rgb) PlateT = {      // a baked plate, its margin a twelfth of its height round it
	local float m, sx, sy;
	PicKind(n); m = pic_h / 12; sx = z_x / (pic_w - 2 * m); sy = z_y / (pic_h - 2 * m);
	PicT(V2(p_x - m * sx, p_y - m * sy), V2(pic_w * sx, pic_h * sy), n, rgb, 1);
};
void(vector p, vector z, string n) Plate = { PlateT(p, z, n, '1 1 1'); };

// The pages, by what they're called along the bar; an icon each; cut to what fits.
string nav_names = "LADDER|SHOP|CLANS|TOURNAMENTS|ACTIVE GAMES|RECENT GAMES|SCHEDULE|CLIPS";
string nav_brief = "LADDER|SHOP|CLANS|TOURNEYS|ACTIVE|RECENT|SCHEDULE|CLIPS";
string nav_icons = "icon-ladder|icon-shop|icon-clans|icon-tournaments|icon-active|icon-recent|icon-schedule|icon-clips";
float() LiveGames = {           // anything being played: a green dot after ACTIVE GAMES, as on the site
	return JLen(J(D(Get("/api/active-games", 15)), "items")) > 0; };
float(float i) NavScr = { return i == 0 ? SCR_LADDER : i == 1 ? SCR_SHOP : i == 2 ? SCR_CLANS : i == 3 ? SCR_TOURN : i == 4 ? SCR_ACTIVE : i == 5 ? SCR_RECENT : i == 6 ? SCR_SCHEDULE : SCR_CLIPS; };
float() NavOn = { return scr == SCR_MATCH ? SCR_RECENT : scr == SCR_CLAN ? SCR_CLANS : scr == SCR_EVENT ? SCR_TOURN : scr; };
string() TopTabs;               // (pages.qc) the page's own tabs, in the nav's place...
string() SubTabs;               // ...or on a band under the bar
float() Unread; float() UnreadAll; void(float id, string s) Tip;
float() Asked;                  // friend requests
float() FriendsOn;
float() NewsNew;

void(float cx, string icon, float sz, float n, vector rgb, string what, float w) AccountCell = {
	local float id, tw;
	local string s;
	id = Do(A_OVER, what, 0);
	NavCell(V2(cx - w / 2, TB_Y), V2(w, TB_H), id, over == what);
	PicC(cx, TB_Y + TB_H / 2, sz, sz, icon, C_WHITE, (Hot(id) || over == what) ? 1 : 0.85); if (what == "news") Tip(id, "PATCH NOTES");
	if (n <= 0) return;
	s = n > 9 ? "9+" : ftos(n); tw = max(15, LabelW(s, 8, 0.3) + 8);
	Nine(V2(cx, TB_Y + TB_H / 2 - 19), V2(tw, 15), 7.5, "rr-white", rgb, 1);
	LabelIn(V2(cx, TB_Y + TB_H / 2 - 19), V2(tw, 15), s, 8, 0.3, CENTER, C_WHITE);
};
// tabs of a page's own, from x on: Overwatch's cells, a glyph before the label, a count after it. Where they end.
string() TabIcons;              // (pages.qc) the glyphs, "" none...
float(float i) TabBadge;        // ...the counts
float(string s, float i, float px, float pad, float own) TabW = {
	local float w, n;
	tf = F_DISP; ttr = 0.06; w = TextW(s, px) + 2 * pad; if (!own && TabIcons() != "") w += CapH(px) * 2;
	n = own ? TabBadge(i) : 0; if (n > 0) w += max(CapH(px) * 1.9, LabelW(n > 99 ? "99+" : ftos(n), CapH(px) * 1.05, 0.3) + CapH(px) * 1.1) + CapH(px) * 0.8;
	return w;
};
float tab_base;      // the second row's cells: 100 on
float(float x, float y, float h, float px, float pad, string labels, float sel, float age, float own) TabCells = {
	local float i, n, w, id, e, o, c, b, bw, tx;
	local string s, ic;
	local vector rgb;
	n = Parts(labels); c = CapH(px); ic = own ? "" : TabIcons();
	for (i = 0; i < n; i++) {
		s = Part(labels, i); w = TabW(s, i, px, pad, own);
		id = Do(A_TAB, "", tab_base + i); e = OutCubic(Clamp01((age - 0.06 - i * 0.035) / 0.26)); o = PushA(e);
		nc_l = (nc_rad && !i) ? nc_rad : 0; nc_r = (nc_rad && i == n - 1) ? nc_rad : 0; nc_at = age - 0.06 - i * 0.035; NavCell(V2(x, y), V2(w, h), id, i == sel); nc_l = nc_r = 0; nc_at = 10; rgb = (i == sel || HotK(id) > 0.5) ? C_WHITE : C_FG; tx = x + pad - 14 * (1 - e);
		if (ic != "") { PicT(V2(tx, y + h / 2 - c * 0.8), V2(c * 1.6, c * 1.6), Part(ic, i), rgb, 1); tx += c * 2; }
		tf = F_DISP; ttr = 0.06; TextIn(V2(tx, y), V2(w, h), s, px, LEFT, rgb);
		b = own ? TabBadge(i) : 0;
		if (b > 0) { s = b > 99 ? "99+" : ftos(b); bw = max(c * 1.9, LabelW(s, c * 1.05, 0.3) + c * 1.1); b = x + w - pad - bw - 14 * (1 - e); Nine(V2(b, y + h / 2 - c * 0.95), V2(bw, c * 1.9), c * 0.95, "rr-white", i == sel ? C_ACCENT : C_S3, 1); LabelIn(V2(b, y + h / 2 - c * 0.95), V2(bw, c * 1.9), s, c * 1.05, 0.3, CENTER, C_WHITE); }
		PopA(o); x += w;
	}
	return x;
};
float(float from, float n, float x, float x1) NavWing = {      // where its last label ends
	local float gap, brief, tot, i, w, id, sel;
	local string s;
	gap = 40; brief = 0;
	for (;;) {
		tot = 0; tf = F_DISP; ttr = 0.06; for (i = 0; i < n; i++) tot += TextW(Part(brief ? nav_brief : nav_names, from + i), 19);
		if (tot + gap * (n - 1) <= x1 - x || n <= 1) break;
		if (gap > 22) gap -= 2; else if (!brief) { brief = 1; gap = 28; } else if (gap > 14) gap -= 2; else n--;
	}
	for (i = 0; i < n; i++) {
		s = Part(brief ? nav_brief : nav_names, from + i); tf = F_DISP; ttr = 0.06; w = TextW(s, 19); id = Do(A_GO, "", NavScr(from + i)); sel = NavOn() == NavScr(from + i);
		NavCell(V2(x - gap / 2, TB_Y), V2(w + gap, TB_H), id, sel); tf = F_DISP; ttr = 0.06; TextIn(V2(x, TB_Y), V2(w, TB_H), s, 19, LEFT, (sel || HotK(id) > 0.5) ? C_WHITE : C_FG);
		if (from + i == 4 && LiveGames()) Disc(x + w + gap / 4, TB_Y + TB_H / 2, 3, C_WIN, 0.45 + 0.55 * (0.5 + 0.5 * sin(ui_t * 4)));      // (in the gap: the labels never move for it)
		x += w + gap;
	}
	return x - gap;
};
float() Account = {      // what's yours at the bar's right end: where it begins
	local float right, id, w;
	right = CW;
	if (scr != SCR_SIGNIN) {
		NavCell(V2(CW - 50, TB_Y), V2(50, TB_H), H_QUIT, 0); PicC(CW - 25, TB_Y + TB_H / 2, 22, 22, "icon-power", C_WHITE, Hot(H_QUIT) ? 1 : 0.75); Tip(H_QUIT, "QUIT"); right -= 50;
		NavCell(V2(right - 50, TB_Y), V2(50, TB_H), H_GEAR, (scr == SCR_SETTINGS || scr == SCR_SETUP));
		PicC(right - 25, TB_Y + TB_H / 2, 22, 22, "icon-gear", C_WHITE, (Hot(H_GEAR) || (scr == SCR_SETTINGS || scr == SCR_SETUP)) ? 1 : 0.75);
		right -= 50;
	}
	if (me_state) {
		id = Do(A_PLAYER, me_name, 0);
		NavCell(V2(right - 56, TB_Y), V2(56, TB_H), id, scr == SCR_PROFILE);
		Avatar(V2(right - 48, TB_Y + 8), V2(40, 40), AvCell(me_avatar), 0, 1); right -= 56;
		AccountCell(right - 24, "icon-changelog", 22, NewsNew(), C_ACCENT, "news", 48); right -= 48;
		w = UnreadAll(); if (!w) w = Asked(); AccountCell(right - 24, "icon-friends", 24, w ? w : FriendsOn(), w ? C_ACCENT : C_WINDEEP, "friends", 48); right -= 48;      // (messages first: someone's waiting on you)
		AccountCell(right - 24, "icon-bell", 22, Unread(), C_ACCENT, "bell", 48); right -= 48;
	}
	return right;
};
float sn_w, sn_from, sn_t0; string sn_was;
void() SubNav = {      // the page's tabs on their band under the bar, easing from the last page's width to theirs
	local string s;
	local float i, n, w, u, px, pad;
	s = SubTabs();
	if (s != sn_was) { sn_from = (s == "" || sn_was == "") ? 0 : sn_w; sn_was = s; sn_t0 = ui_t; }
	if (s == "") { sn_w = 0; return; }
	n = Parts(s); w = 0;
	px = 17; pad = 26;
	for (;;) {      // many: tighter, then smaller, till they fit
		w = 0; for (i = 0; i < n; i++) w += TabW(Part(s, i), i, px, pad, 0);
		if (w <= CW - 136 || (pad <= 12 && px <= 13)) break;
		if (pad > 12) pad -= 2; else px--;
	}
	u = OutCubic(Clamp01((ui_t - sn_t0) / 0.32)); sn_w = sn_from + (w - sn_from) * u;
	Nine(V2(68, BAR_H + 12), V2(sn_w, 44), 6.16, "rr-white", '0.0353 0.0353 0.0392', 1);
	Clip(V2(68, BAR_H + 12), V2(sn_w, 44)); i = TopTabs() != ""; tab_base = i ? 100 : 0; nc_rad = 6.16; TabCells(68, BAR_H + 12, 44, px, pad, s, i ? pg_sub[scr] : pg_tab[scr], ui_t - sn_t0, 0); nc_rad = 0; tab_base = 0; ClipEnd();
};
const float SUB_END = 126;       // where a page with a sub-bar starts

// --- quitting, asked first: the top bar's button, ESC on HOME. What it does to what you're in the middle of
void(string what) OverSet;
void() QuitNow = { Gamma(0); localcmd("quit force\n"); };      // ("force": cl_confirmquit would have it ask again)
void(float k) QuitBox = {
	local string s;
	s = q_state == Q_SEARCH ? "You're searching for a match. Quitting ends the search."
	  : (q_state >= Q_FOUND && q_state <= Q_LOBBY) ? "Your match is about to start. Quitting leaves the others waiting for you."
	  : q_state == Q_INGAME ? "You're in a match. Quitting leaves it: start the game again right away to rejoin."
	  : "The game closes and you're back at your desktop.";
	DlgBtn(H_QUITYES, BTN_PRIMARY, "QUIT"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "CANCEL");
	DialogBegin(460 * W, ParaH(s, 15 * W, 460 * W, 22 * W), "QWLEAGUE", "QUIT THE GAME?", C_ACCENT, k); Para(dg_p, s, 15 * W, dg_z_x, 22 * W, C_FG2); DialogEnd();
};
float(float key) QuitKey = {      // the keys are its while it's up: ESC no, ENTER yes
	if (over != "quit" || key == K_MOUSE1 || key == K_MOUSE2 || key == 96 || key == 126) return 0;
	if (key == K_ESC || key == K_BACK) { OverSet(""); Sound("back"); } else if (key == K_ENTER || key == 172) QuitNow();
	return 1;
};

float nv_who, nv_t0;            // whose tabs the bar holds (-1: the pages'), and since when
void() TopBar = {
	local float cx, wl, wr, pulse, i, u, a, d, o, found, sc, x, id, right, own, old, by, bh, hot, here;
	local vector tp, tz, c;
	local string tabs;
	cx = CW / 2; wl = SnapU(cx - 140); wr = SnapU(cx + 140); by = SnapU(TB_Y); bh = SnapU(TB_Y + TB_H) - by;      // (the band on whole pixels: it meets the black exactly)
	tabs = TopTabs(); i = tabs != "" ? scr : -1; if (i != nv_who || !nv_t0) { nv_who = i; nv_t0 = ui_t; }
	Fill('0 0 0', V2(CW, by), C_BLACK, 1);
	if (tabs != "") {      // a page that's stepped into: its own tabs, and the way back
		Pic(V2(0, by), V2(CW, bh), "topbar-band", 1); id = Do(A_BACK, "", 0); Pic(V2(0, TB_Y), V2(68, TB_H), Hot(id) ? "topbar-home-hot" : "topbar-home", 1);
		PicC(Hot(id) ? 32 : 34, TB_Y + TB_H / 2, 22, 22, "icon-chevron-left", C_WHITE, 1); Hit(id, V2(0, TB_Y), V2(68, TB_H)); Account();
		TabCells(68, TB_Y, TB_H, 19, 20, tabs, pg_tab[scr], ui_t - nv_t0, 1); return;
	}
	pulse = 0.5 + 0.5 * sin(ui_t * 1.8); tp = V2(cx - 130, 1); tz = V2(260, 82); here = scr == SCR_PLAY; hot = Hot(H_PLAY);
	Fill(V2(wl - 1, by), V2(wr - wl + 2, bh), C_BLACK, 1);
	Pic(V2(0, by), V2(wl, bh), "topbar-band", 1); Pic(V2(wr, by), V2(CW - wr, bh), "topbar-band", 1);
	PicT(V2(wl - 240, by), V2(240, bh), "ramp-x", C_ACCENT, 0.3 + 0.06 * pulse); PicT(V2(wr, by), V2(240, bh), "ramp-x-r", C_ACCENT, 0.3 + 0.06 * pulse);
	id = Do(A_GO, "", SCR_HOME);
	if (scr == SCR_HOME) Pic(V2(0, TB_Y), V2(68, TB_H), "topbar-home", 1); else Fill(V2(0, TB_Y), V2(68, TB_H), C_ACCENT, 0.16 + 0.14 * HotK(id));
	PicC(34, TB_Y + TB_H / 2, 30.46, 32, "logo-mark-white", C_WHITE, 1); Hit(id, V2(0, TB_Y), V2(68, TB_H));
	right = Account(); old = PushA(OutCubic(Clamp01((ui_t - nv_t0) / 0.3)));
	// the pages: as many as fit left of PLAY, the rest right of it, each wing tightened by itself
	x = 0; own = 0;
	if (scr != SCR_SIGNIN) { for (i = 0; i < 8; i++) { tf = F_DISP; ttr = 0.06; x += (i ? 40 : 0) + TextW(Part(nav_names, i), 19); if (x > wl - 118) break; own++; } x = NavWing(0, own, 88, wl - 30); }
	// PLAY: its call, its plate, the word on it
	found = ((q_state >= Q_FOUND && q_state <= Q_LOBBY) || WayIn()); d = q_state == Q_FOUND ? ui_t - q_state_t0 : -1;
	if (q_state == Q_IDLE && !here && me_state) {
		for (i = 0; i < 6; i++) {
			u = Mod(ui_t / 2.6 + i / 6, 1); sc = 1 + 0.6 * u;
			PicC(cx, 42, 352 * sc, 174 * sc, "topbar-play-aura", C_WHITE, 0.75 * pow(1 - u, 1.5) * min(1, u * 4) * (hot ? 1.35 : 1));
		}
		PicC(cx, 42, 352, 174, "topbar-play-aura", C_WHITE, hot ? 0.7 : 0.5); PicC(cx, 42, 520, 240, "glow-white", C_ACCENT, 0.2 + 0.15 * pulse + (hot ? 0.15 : 0));
	}
	if (d >= 0) { u = Clamp01(d / 0.9); a = (1 - u) * (1 - u); sc = OutCubic(u); ui_add = 1; PicC(cx, 42, 260 * (1.3 + 1.4 * sc), 82 * (1.8 + 2.6 * sc), "glow-white", C_WIN, 0.9 * a + 0.125 + 0.125 * sin(ui_t * 5)); ui_add = 0; }
	if (q_state == Q_IDLE) { if (here) PlateT(tp, tz, "topbar-play", C_SUBDUED); else { Plate(tp, tz, "topbar-play"); if (hot) Plate(tp, tz, "topbar-play-hot"); } }
	else if (!found && q_state != Q_SEARCH) Plate(tp, tz, "topbar-play-hot");
	else { Plate(tp, tz, found ? "topbar-play-found" : "topbar-play-hot"); FacetDrift(tp, tz); }
	u = FlashU(H_PLAY);
	if (u < 1) {      // pressed: filled white, cooling, its light flaring round it
		a = (1 - u) * (1 - u); u = 1 - a; c = Mix(C_WHITE, C_HOT, min(1, u * 1.6)); ui_add = 1; PicC(cx, 42, 260 * (1.3 + 0.5 * u), 82 * (2 + u), "glow-white", c, 0.8 * a); ui_add = 0;
		Card(tp, tz, c, a);
	}
	if (here) {      // arriving: a flare out along the band
		u = Clamp01(PageT() / 0.7); a = (1 - u) * (1 - u);
		if (a > 0.01) { o = CW * (0.15 + 0.85 * OutCubic(u)); ui_add = 1; PicC(cx, TB_Y + TB_H, o, 28, "glow-white", C_HOT, 0.9 * a); PicC(cx, TB_Y + TB_H / 2, o * 0.7, 68, "glow-white", C_ACCENT, 0.35 * a); ui_add = 0; }
	}
	if (d >= 0) {
		u = Clamp01(d / 0.9); ui_add = 1; PicC(cx, 42, 286, 114.8, "glow-white", C_WHITE, 0.8 * (1 - u) * (1 - u)); ui_add = 0; LabelIn(tp, tz - V2(0, 4), "MATCH FOUND", 30, 0.06, CENTER, C_WHITE);
	}
	else if (found || q_state == Q_SEARCH) {      // the spinner, its light going out across the tab
		Clip(tp, tz); ui_add = 1;
		for (i = 0; i < 3; i++) { u = Mod(ui_t / 1.8 + i / 3, 1); d = 34 + 286 * OutCubic(u); PicC(cx, 42, d, d, "ring-soft", C_WHITE, 0.22 * Clamp01(u / 0.2) * (1 - u) * (1 - u)); }
		ui_add = 0; ClipEnd(); Spinner(cx, 42, 17, C_WHITE);
	}
	else if (q_state == Q_INGAME && lf_at) {      // a red dot breathing by it
		u = 0.5 + 0.5 * sin(ui_t * 7); TLabel(0.06); o = TextW("REJOIN", 34); a = cx - (o + 28) / 2;
		ui_add = 1; PicC(a + 7, 40, 42, 42, "glow-white", C_LOSS, 0.25 + 0.45 * u); ui_add = 0;
		Disc(a + 7, 40, 7 * (0.8 + 0.2 * u), C_LOSS, 1); LabelIn(V2(a + 28, tp_y), V2(o + 4, tz_y - 4), "REJOIN", 34, 0.06, LEFT, C_WHITE);
	}
	else if (q_state != Q_IDLE) LabelIn(tp, tz - V2(0, 4), q_state == Q_OVER ? "SERIES OVER" : "IN MATCH", 34, 0.06, CENTER, C_WHITE);
	else if (waiting_known && !mm_enabled) {      // an admin has paused matchmaking
		LabelIn(tp - V2(0, 9), tz - V2(0, 4), "PLAY", 46, 0.04, CENTER, C_WHITE);
		d = CapH(13); o = d * 1.7 + LabelW("PAUSED", 13, 0.3); a = cx - o / 2; u = tp_y + 39 + CapH(46) / 2 - 1; PicT(V2(a, u - d * 0.1), V2(d * 1.2, d * 1.2), "icon-pause", C_GOLD, 1); Label(V2(a + d * 1.7, u), "PAUSED", 13, 0.3, C_GOLD);
	}
	else LabelIn(tp, tz - V2(0, 4), "PLAY", 46, 0.04, CENTER, C_WHITE);
	Hit(H_PLAY, tp, tz);
	if (own < 8 && scr != SCR_SIGNIN) NavWing(own, 8 - own, wr + max(30, wl - x), right - 30);
	PopA(old);
};

// The queue, while you're in one: the time, what's happening, its button, the queues a row each.
float qb_k, qb_rows, qb_state, qb_y;      // (its top as it's drawn: the page's foot while it isn't)
void(vector p, vector z) VoBox;      // (voice.qc)
float(float rows) QueueBoxH = { return 60 + rows * 30 + (rows ? 10 : 0); };
void() QueueBox = {
	local float h, e, o, x, i, row, w, t, vo;
	local vector p, c;
	local string say;
	qb_y = PB; qb_k = Ease(qb_k, (q_state >= Q_SEARCH && q_state <= Q_INGAME), ui_dt, 12);
	if (q_state != Q_IDLE) { qb_state = q_state; qb_rows = q_state == Q_SEARCH ? queued : 1; }
	if (qb_k < 0.01) return;
	vo = (qb_state == Q_INGAME && scr != SCR_PLAY && pl_us > 1);      // (PLAY in a match has your team's voice under your side)
	e = OutCubic(qb_k); h = QueueBoxH(qb_rows) + (vo ? 64 : 0);
	p = V2(CW / 2 - 200, PB - 22 - h + 14 * (1 - e) - 54 * OutCubic(off_k)); qb_y = p_y;      // (over the offline strip, while it's up)
	o = PushA(e);
	Drop(p, V2(400, h), 18, 0.7);
	Box(p, V2(400, h), C_BOX);
	c = C_ACCENT;
	for (i = 12; i >= 0; i--) if (in_q[i]) c = ModeRGB(QMode(i));
	if (qb_state != Q_SEARCH) c = ModeRGB(ss_mode);
	t = qb_state == Q_SEARCH ? ui_t - q_joined : qb_state == Q_INGAME ? (lf_at ? RejoinLeft() : StateAge()) : qb_state == Q_FOUND ? ReadyLeft() : StateAge();
	THead(); w = TextW("00:00", 30);
	if (t >= 0) HeadIn(p + V2(20, 0), V2(100, 60), Clock(t), 30, LEFT, (lf_at && qb_state == Q_INGAME) ? C_LOSS : C_WHITE);      // (off its server: what's left to get back in)
	x = p_x + (t >= 0 ? 36 + w : 20);
	say = qb_state == Q_SEARCH ? (ping_join ? "CHECKING PING" : "SEARCHING") : (qb_state == Q_LOBBY || (qb_state == Q_INGAME && WayIn())) ? "CONNECTING" : qb_state == Q_INGAME ? (!OnServer() ? "LEFT  -  REJOIN" : ph_now == PH_WARM ? "WARMUP" : ph_now == PH_COUNT ? "COUNTDOWN" : ph_now == PH_LIVE ? strcat("LIVE  -  ", ftos(ph_min), " MIN LEFT") : "IN MATCH") : qb_state == Q_READY ? "WAITING FOR OPPONENT" : "MATCH FOUND";
	Disc(x + 3, p_y + 30 - CapH(10) / 2, 3.5, c, qb_state == Q_SEARCH ? 0.45 + 0.55 * (0.5 + 0.5 * sin(ui_t * 4.2)) : 1);
	LabelFit(V2(x + 13, p_y + 30 - CapH(10)), say, 10, 0.3, p_x + 280 - x - 13, c);
	if (qb_state == Q_SEARCH) Button(H_QUEUE, p + V2(288, 12), V2(96, 36), BTN_MUTED, "CANCEL");
	if (away_id == ss_id && ss_id && qb_state >= Q_READY) Button(H_QUEUE, p + V2(288, 12), V2(96, 36), BTN_PRIMARY, "RETURN");
	else if (qb_state == Q_INGAME) Button(H_QUEUE, p + V2(288, 12), V2(96, 36), BTN_PRIMARY, !OnServer() ? "REJOIN" : ph_now == PH_WARM ? "READY" : "RESUME");
	Fill(p + V2(20, 60), V2(360, 1), C_WHITE, 0.03);
	row = 0;
	for (i = 0; i < 13; i++) {
		if (qb_state == Q_SEARCH ? !in_q[i] : i != ss_mode + (ss_qp ? QP : 0)) continue;
		Card(p + V2(20, 65 + row * 30 + 8), V2(4, 14), ModeRGB(QMode(i)), 1);
		LabelFit(p + V2(34, 65 + row * 30 + 15 - CapH(11) / 2), qb_state == Q_SEARCH ? QName(i) : MatchName(), 11, 0.25, 346, C_WHITE);
		row++;
	}
	if (vo) VoBox(p + V2(8, h - 62), V2(384, 54));
	PopA(o);
};
