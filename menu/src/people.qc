// What's laid over a page, after the client's qwl_side.c, qwl_news.c, qwl_friends.c, qwl_chat.c and
// qwl_notify.c: the side panels (friends, a conversation, notifications), the patch notes, the chat
// heads down the right, and the toasts.

const float P_FOK = 60;         // a friend request: taken...
const float P_FNO = 61;         // ...or not
const float P_FADD = 62;
const float P_FDEL = 63;
const float P_CHAT = 64;        // a conversation, with s (its id f)
const float P_CHATBACK = 65;
const float P_CHATSEND = 66;
const float P_CHATRETRY = 67;
const float P_CHATPUT = 68;     // its head put away
const float P_NROW = 69;
const float P_NX = 70;
const float P_TOAST = 71;
const float P_TOASTX = 72;
const float P_SMX = 73;         // the service's word, shut

float side_t0; string side_on; float side_sc, side_to, side_max; vector side_b;
float() SideT = { return min(ui_t - side_t0, PageT()) - 0.12; };
float(float i) SideIn = { return Stagger(SideT(), i, 0.04, 0.4); };
void(vector p, float d, float id, float k) CrossBtn = {
	if (Hot(id)) Nine(p, V2(d, d), 6 * W, "rr-surface-hi", C_WHITE, 1);
	Cross(p_x + d / 2, p_y + d / 2, d * 0.2, 1.6 * W, Hot(id) ? C_WHITE : C_DIM, k); Hit(id, p, V2(d, d));
};
void(string kicker, string title, string sub) SidePanel = {      // side_b: where what it holds starts; Clip on it
	local float w, x, e, o, id;
	local vector p;
	w = 500 * W; p = V2(CW - w * InOutCubic(over_k), 0); e = SideIn(0);
	Fill('0 0 0', V2(CW, CH), C_BG, 0.667 * over_k); Hit(Do(A_OVER, "", 0), '0 0 0', V2(CW, CH));
	Drop(p, V2(w, CH), 40 * W, 0.9); Hit(Do(A_NONE, "", 0), p, V2(w, CH)); Fill(p, V2(w, CH), C_S1, 1);
	Clip(p, V2(w, CH)); PicT(p - V2(160 * W, 200 * W), V2(520 * W, 400 * W), "glow-white", C_ACCENT, 0.12); ClipEnd();
	Fill(p, V2(1, CH), C_STRONG, 1);
	o = PushA(e); x = p_x + 26 * W + 24 * W * (1 - e);
	Label(V2(x, 20 * W), kicker, 9 * W, 0.45, C_HOT); tf = F_DISP; ttr = 0.04; TextAt(V2(x, 42 * W), Fit(title, 28 * W, w - 100 * W), 28 * W, C_WHITE);
	Label(V2(x, 54 * W + CapH(28 * W)), sub, 9 * W, 0.28, C_DIM);
	id = Do(A_OVER, "", 0); CrossBtn(V2(x + w - 78 * W, 26 * W), 30 * W, id, 1);
	PopA(o); side_b = V2(p_x, 104 * W);
};
void(float y, float foot) SideScrolled = {      // what it holds ended at y, scrolled as it is; its list down to foot
	side_max = max(0, y + side_sc - foot); side_to = bound(0, side_to, side_max); side_sc = Ease(side_sc, side_to, ui_dt, 14);
	if (side_sc < side_max - 1) Pic(V2(side_b_x, foot - 48 * W), V2(500 * W, 48 * W), "shade-bottom", 0.9);
};

// --- toasts

const float TOASTS = 5;
string to_face[TOASTS], to_kick[TOASTS], to_title[TOASTS], to_body[TOASTS], to_btn[TOASTS], to_arg[TOASTS]; float to_heard, to_f[TOASTS], to_left[TOASTS], to_life[TOASTS], to_k[TOASTS], to_id[TOASTS];
string nt_faces = "|tournament_match_ready:TOURNAMENT:icon-play:a:1|tournament_challenge:TOURNAMENT:icon-schedule:a:1|prac_match_ready:PRACTICE:icon-play:a:1|clan_invite_needs_approval:CLAN:icon-clans:a:1|tournament_sub_request:TOURNAMENT:icon-clans:a:1|tournament_roster_change:TOURNAMENT:icon-clans:a:0|tournament_sub_decided:TOURNAMENT:icon-clans:w:0|tournament_match_scheduled:TOURNAMENT:icon-schedule:w:0|prac_match_scheduled:PRACTICE:icon-schedule:w:0|tournament_match_cancelled:TOURNAMENT::l:0|prac_cancelled:PRACTICE::l:0|tournament_challenge_declined:TOURNAMENT::l:0|prac_challenge_declined:PRACTICE::l:0|tournament_challenge_expired:TOURNAMENT:icon-schedule:n:0|prac_challenge_expired:PRACTICE:icon-schedule:n:0|prac_aborted:PRACTICE::l:0|match_invalidated:MATCH:icon-restart:g:0|match_called_off:MATCH:icon-alert:l:0|match_forfeit:MATCH:icon-alert:g:0|achievement_granted:ACHIEVEMENT:icon-star:g:0|feedback:FEEDBACK:icon-feedback:n:0|socd_warning:FAIR PLAY:icon-flame:l:0|socd_flagged:FAIR PLAY:icon-flame:l:0|signup_needs_mapping:ADMIN:icon-profile:n:0|friend_request:FRIENDS:icon-friends:a:1|dm:MESSAGE:icon-feedback:a:1|custom_invite:CUSTOM GAME:icon-users:a:1|client_problem:PROBLEM:icon-alert:l:0|said:QWLEAGUE:icon-check:w:0|system_info:FROM QWLEAGUE:icon-bell:a:0|system_warning:FROM QWLEAGUE:icon-alert:g:0|system_critical:FROM QWLEAGUE:icon-alert:l:0|";
string nf_label, nf_icon; vector nf_tone; float nf_asks;
void(string kind) Face_ = {      // what a kind of notification looks like
	local float at;
	local string s;
	nf_label = ""; nf_icon = ""; nf_tone = C_DIM; nf_asks = 0;
	at = strstrofs(nt_faces, strcat("|", kind, ":")); if (at < 0) return;
	s = substring(nt_faces, at + strlen(kind) + 2, 60); tokenizebyseparator(s, "|"); s = argv(0); tokenizebyseparator(s, ":");
	nf_label = argv(0); nf_icon = argv(1); s = argv(2); nf_asks = stof(argv(3));
	nf_tone = s == "a" ? C_HOT : s == "w" ? C_WIN : s == "l" ? C_LOSS : s == "g" ? C_GOLD : C_DIM;
};
string tn_about, to_about[3];      // the tournament the next one's from ("" none), each one's
void(string kind, string title, string body, string btn, float f, string arg, float life) ToastN = {
	local float i;
	for (i = 2; i > 0; i--) { to_face[i] = to_face[i - 1]; to_about[i] = to_about[i - 1]; to_title[i] = to_title[i - 1]; to_body[i] = to_body[i - 1]; to_btn[i] = to_btn[i - 1]; to_arg[i] = to_arg[i - 1]; to_f[i] = to_f[i - 1]; to_left[i] = to_left[i - 1]; to_life[i] = to_life[i - 1]; to_k[i] = to_k[i - 1]; }
	to_face[0] = kind; to_about[0] = tn_about; tn_about = ""; to_title[0] = title; to_body[0] = body; to_btn[0] = btn; to_f[0] = f; to_arg[0] = arg; to_life[0] = life; to_left[0] = life; to_k[0] = 0;
	to_heard = 0;      // (heard as it's seen: not in the middle of a match)
};
void(string head, string body, float kind) Toast = { ToastN(kind == 1 ? "client_problem" : "said", head, body, "", 0, "", 7); };
void(vector p, vector z, vector fill, float lit) NoteCard = {      // the face as Face_ left it
	local vector c;
	Box(p, z, fill); if (lit) WashRight(p + V2(1, 1), z - V2(2, 2), nf_tone, 0.12, z_x * 0.5);
	c = p + V2(38 * W, 38 * W); Disc(c_x, c_y, 22 * W, lit ? nf_tone : Mix(nf_tone, C_BOX, 0.8), 1);
	if (nf_icon != "") PicC(c_x, c_y, 19 * W, 19 * W, nf_icon, lit ? C_WHITE : nf_tone, 1); else Cross(c_x, c_y, 5.8 * W, 2.2 * W, lit ? C_WHITE : nf_tone, 1);
};
float(float x, float y, string s, float k) AskBtn = {
	local float w;
	w = LabelW(s, 9.5 * W, 0.28) + 40 * W; Nine(V2(x, y), V2(w, 30 * W), 6 * W, "rr-accent", C_WHITE, 1); Nine(V2(x, y), V2(w, 30 * W), 6 * W, "rr-accent-hot", C_WHITE, k);
	LabelIn(V2(x, y), V2(w, 30 * W), s, 9.5 * W, 0.28, CENTER, C_WHITE); return w;
};
void(float id, string s) Tip;      // (wear.qc)
void() Toasts = {
	local float i, y, e, h, id, xid, hot, o, x, w, k;
	local vector p;
	y = BAR_H + 16 * W; w = 410 * W;
	if (!to_heard && to_life[0] > 0) { to_heard = 1; Sound(to_face[0] == "dm" ? "dm" : "notify"); }
	for (i = 0; i < 3; i++) {
		if (to_life[i] <= 0) continue;
		to_k[i] = Ease(to_k[i], to_left[i] > 0, ui_dt, 12); if (to_left[i] <= 0 && to_k[i] < 0.01) { to_life[i] = 0; continue; }
		e = 1 - pow(1 - to_k[i], 5); h = (to_body[i] != "" ? 61 * W : 44 * W) + (to_btn[i] != "" ? 42 * W : 0) + 32 * W; p = V2(CW - 20 * W - w + (w + 40 * W) * (1 - e), y);
		id = Do(P_TOAST, "", i); xid = Do(P_TOASTX, "", i); hot = (Hot(id) || Hot(xid)); if (!hot) to_left[i] = to_left[i] - ui_dt; k = max(HotK(id), HotK(xid));
		o = PushA(e); Drop(p, V2(w, h), 24 * W, 0.85); Face_(to_face[i]); NoteCard(p, V2(w, h), Mix(C_BOX, C_BOXHOT, k), 1); Nine(p, V2(w, h), RAD, "rim-white", nf_tone, 0.3 + 0.3 * k);
		Hit(id, p, V2(w, h)); x = p_x + 76 * W;
		LabelFit(V2(x, y + 18 * W), nf_asks ? "NEEDS YOU" : to_about[i] != "" ? to_about[i] : nf_label, 8.5 * W, 0.3, w - 126 * W, nf_tone); tf = F_DISP; ttr = 0.01; TextAt(V2(x, y + 35 * W), Fit(to_title[i], 17 * W, w - 92 * W), 17 * W, C_WHITE);
		TBody(); if (to_body[i] != "") TextAt(V2(x, y + 60 * W), Fit(to_body[i], 12.5 * W, w - 92 * W), 12.5 * W, C_FG2);
		if (to_btn[i] != "") AskBtn(x, y + (to_body[i] != "" ? 89 * W : 72 * W), to_btn[i], k);
		Fill(p + V2(12 * W, h - 3), V2((w - 24 * W) * Clamp01(to_left[i] / to_life[i]), 2), nf_tone, 0.784); CrossBtn(p + V2(w - 38 * W, 8 * W), 26 * W, xid, 0.4 + 0.6 * k); if (to_face[i] == "custom_invite") Tip(xid, "DECLINE");
		PopA(o); y += (h + 10 * W) * e;
	}
};

// --- the patch notes

float nw_seen;
float() News = { return J(D(Get("/api/changelog/all", 300)), "entries"); };
float() NewsNew = {
	local float d, a, i, n;
	d = D(Get("/api/changelog", 300)); if (!d || JF(d, "seen") >= JF(d, "version")) return 0;
	a = J(d, "entries"); n = JLen(a); return max(n, 1);
};
string(string s) Unmarked = { s = strreplace("**", "", s); s = strreplace("__", "", s); s = strreplace("~~", "", s); s = strreplace("`", "", s); return strreplace("*", "", s); };
string(string s) Strip = { while (substring(s, 0, 1) == " " || substring(s, 0, 1) == "\t") s = substring(s, 1, 4000); return s; };
float(string l) Bullet = { l = Strip(l); return (substring(l, 0, 2) == "- " || substring(l, 0, 2) == "* "); };
// an entry's text, block by block, from p; drawn or only measured. first: its first paragraph, for the card.
string nw_first;
float(string body, vector p, float w, float draw) NewsBody = {
	local float i, n, at, y, kind, lines, len, k;
	local string l, t, cur;
	y = p_y; at = 0; len = strlen(body); cur = ""; kind = 0; lines = 0; nw_first = "";
	while (at <= len) {
		n = strstrofs(body, "\n", at); if (n < 0) n = len;
		l = substring(body, at, n - at); at = n + 1; l = strreplace("\r", "", l); t = Strip(l);
		k = t == "" ? 0 : substring(t, 0, 2) == "##" ? 1 : Bullet(l) ? 2 : (cur != "" && !(kind == 3 && substring(l, 0, 1) != " ")) ? 9 : 3;
		if (k == 9) { cur = strcat(cur, " ", t); lines++; if (at <= len) continue; }
		for (i = 0; i < ((k == 1 || at > len) ? 2 : 1); i++) {
			if (cur != "") {
				if (kind == 2 && (lines == 1 && ((strlen(cur) <= 48 && strstrofs(".,:;!?", substring(cur, strlen(cur) - 1, 1)) < 0) || (substring(cur, 0, 2) == "**" && substring(cur, strlen(cur) - 2, 2) == "**")))) kind = 1;
				cur = Unmarked(cur);
				if (kind == 1) { if (y > p_y) y += 14 * W; THead(); y += Para_(V2(p_x, y), strtoupper(cur), 16 * W, w, 24 * W, C_WHITE, draw) + 12 * W; }
				else if (kind == 3) { if (draw) Fill(V2(p_x + 4 * W, y + CapH(14 * W) / 2 - 2 * W), V2(5 * W, 5 * W), C_ACCENT, 1); TBody(); y += Para_(V2(p_x + 20 * W, y), cur, 14 * W, w - 20 * W, 22 * W, C_FG, draw) + 8 * W; }
				else { TBody(); y += Para_(V2(p_x, y), cur, 14 * W, w, 22 * W, C_FG, draw) + 14 * W; }
				if (kind != 1 && nw_first == "") nw_first = cur;
				cur = "";
			}
			if (i) break;
			if (k == 1) { cur = Strip(substring(t, 2, 400)); kind = 1; lines = 9; }
			else if (k == 2) { cur = Strip(substring(t, 1, 4000)); kind = 3; lines = 1; }
			else if (k == 3) { cur = t; kind = 2; lines = 1; }
		}
	}
	return y - p_y;
};
void(float x, float cy, string s) NewPill = {
	local float w;
	w = LabelW(s, 8.5 * W, 0.3) + 14 * W; PicT(V2(x - 18 * W, cy - 19 * W), V2(w + 36 * W, 38 * W), "glow-white", C_ACCENT, 0.25 + 0.15 * sin(ui_t * 3));
	Card(V2(x, cy - 9 * W), V2(w, 18 * W), C_ACCENT, 1); LabelIn(V2(x, cy - 9 * W), V2(w, 18 * W), s, 8.5 * W, 0.3, CENTER, C_INK);
};
void(vector p, float w, float e) NewsCard = {      // the newest update, under the season's copy
	local float c, id, k, o;
	c = JAt(News(), 0); if (!c) return;
	id = Do(A_OVER, "news", 0); k = HotK(id); o = PushA(e); Grow(id, p, V2(w, 150)); Hit(id, p, V2(w, 150)); Card(p, V2(w, 150), Mix(C_S2, C_S1, k), 1);
	Label(p + V2(20, 20), "WHAT'S NEW", 11, 0.35, C_ACCENT); if (NewsNew()) NewPill(p_x + 32 + LabelW("WHAT'S NEW", 11, 0.35), p_y + 20 + CapH(11) / 2, "NEW");
	LabelR(p_x + w - 20, p_y + 20, DDateY(On(c, "published_at")), 10, 0.2, C_DIM);
	THead(); TextAt(p + V2(20, 44), Fit(strtoupper(JS(c, "title")), 22, w - 40), 22, C_WHITE);
	NewsBody(JS(c, "body"), '0 0 0', w, 0); para_lines = 2; Para(p + V2(20, 78), nw_first, 13, w - 40, 18, C_FG2);
	Label(p + V2(20 + 4 * k, 122), "READ THE PATCH NOTES  >", 10, 0.3, k > 0.5 ? C_WHITE : C_ACCENT);
	GrowEnd(); PopA(o);
};
float nw_ht[128]; string nw_ht_of;      // each update's height, once it's been laid out (for this answer, this wide)
void() NewsReader = {
	local float a, i, n, y, h, w, c, tw, s;
	local string t;
	w = min(860 * W, CW - 64 * W); h = CH - 2 * (BAR_H + 24 * W) - 148 * W;
	DialogBegin(w - 60 * W, h, "PATCH NOTES", "WHAT'S NEW", C_ACCENT, over_k); s = Get("/api/changelog/all", 300); a = J(D(s), "entries"); n = JLen(a); tw = min(680 * W, dg_z_x);
	if (!a) { Fetching(dg_p, dg_z, s, "PATCH NOTES"); over_max = 0; DialogEnd(); return; }
	Clip(dg_p, dg_z); y = dg_p_y - over_pos;
	t = strcat(ftos(D(s)), " ", ftos(tw)); if (nw_ht_of != t) { nw_ht_of = t; for (i = 0; i < 128; i++) nw_ht[i] = 0; }
	for (i = 0; i < n; i++) {
		if (i < 128 && nw_ht[i] && (y > dg_p_y + dg_z_y || y + nw_ht[i] < dg_p_y)) { y += nw_ht[i]; continue; }
		h = y; c = JAt(a, i); t = strcat(DDateY(On(c, "published_at")), "  -  UPDATE ", ftos(JF(c, "version"))); Label(V2(dg_p_x, y), t, 10 * W, 0.3, C_DIM);
		if (JF(c, "version") > nw_seen) NewPill(dg_p_x + LabelW(t, 10 * W, 0.3) + 12 * W, y + CapH(10 * W) / 2, "NEW");
		y += CapH(10 * W) + 16 * W; THead(); y += Para_(V2(dg_p_x, y), strtoupper(JS(c, "title")), 28 * W, tw, 34 * W, C_WHITE, 1) + 18 * W;
		y += NewsBody(JS(c, "body"), V2(dg_p_x, y), tw, 1) + 26 * W;
		if (i < n - 1) Fill(V2(dg_p_x, y - 4 * W), V2(dg_z_x, 1), C_WHITE, 0.055);
		y += 30 * W; if (i < 128) nw_ht[i] = y - h;
	}
	ClipEnd(); over_max = max(0, y + over_pos - dg_p_y - dg_z_y + 20 * W);
	if (over_max - over_pos > 1) PicT(dg_p + V2(0, dg_z_y - 70 * W), V2(dg_z_x, 70 * W), "ramp", C_S1, 1);
	DialogEnd();
};

// --- conversations: this session's only, as the client's are

const float CMS = 160;
float cm_peer[CMS], cm_mine[CMS], cm_st[CMS], cm_n; string cm_text[CMS], cm_when[CMS], cm_cid[CMS];      // st: 0 theirs, 1 on its way, 2 sent, 3 they're offline, 4 not sent, 5 too fast, 6 you appear offline
const float CPS = 10;
float cp_id[CPS], cp_unread[CPS], cp_away[CPS], cp_n; string cp_name[CPS], cp_toast; float cp_toasted;
float ch_peer, ch_foot; string ch_name;
float cid_n;
string() ClockHM = { return strreplace("-", ":", substring(cvar_string("qwl_now"), 11, 5)); };
string() NewCid = { cid_n++; return strcat("menu-", ftos(floor(gettime(0) * 10)), strcat("-", ftos(floor(random() * 99999)), strcat("-", ftos(cid_n)))); };
float(float id, string name) PeerAt = {      // the conversation with them, at the front
	local float i, u, a;
	for (i = 0; i < cp_n && cp_id[i] != id; i++) {}
	if (i == cp_n) { if (cp_n < CPS) cp_n++; else i--; u = 0; a = 0; } else { u = cp_unread[i]; a = cp_away[i]; }
	for (; i > 0; i--) { cp_id[i] = cp_id[i - 1]; cp_name[i] = cp_name[i - 1]; cp_unread[i] = cp_unread[i - 1]; cp_away[i] = cp_away[i - 1]; }
	cp_id[0] = id; cp_name[0] = name; cp_unread[0] = u; cp_away[0] = a; return 0;
};
float(float id) PeerUnread = { local float i; for (i = 0; i < cp_n; i++) if (cp_id[i] == id) return cp_unread[i]; return 0; };
float() UnreadAll = { local float i, n; n = 0; for (i = 0; i < cp_n; i++) n += cp_unread[i]; return n; };
float(float id) PeerHas = { local float i; for (i = 0; i < cp_n; i++) if (cp_id[i] == id) return 1; return 0; };
float(float peer, float mine, string text, float st, string cid) Msg = {
	local float i;
	if (cm_n == CMS) { for (i = 1; i < CMS; i++) { cm_peer[i - 1] = cm_peer[i]; cm_mine[i - 1] = cm_mine[i]; cm_st[i - 1] = cm_st[i]; cm_text[i - 1] = cm_text[i]; cm_when[i - 1] = cm_when[i]; cm_cid[i - 1] = cm_cid[i]; } cm_n--; }
	cm_peer[cm_n] = peer; cm_mine[cm_n] = mine; cm_text[cm_n] = text; cm_st[cm_n] = st; cm_when[cm_n] = ClockHM(); cm_cid[cm_n] = cid; cm_n++; ch_foot = 1;
	return cm_n - 1;
};
float(string cid) MsgOf = { local float i; for (i = cm_n - 1; i >= 0; i--) if (cm_cid[i] == cid) return i; return -1; };
string send_cid[8];
void(float peer, string text) ChatSay = {
	local string cid;
	text = Strip(text); if (text == "" || !peer) return;
	cid = NewCid(); PeerAt(peer, ch_name); Msg(peer, 1, text, 1, cid); send_cid[send_i] = cid;
	if (mocked) { cm_st[cm_n - 1] = 2; return; }
	Send("POST", "/api/chat/dm", strcat("{\"to\":", ftos(peer), ",\"text\":\"", Esc(text), strcat("\",\"client_id\":\"", cid, "\"}")), "", "");
};
void(float id, string name) ChatOpen = {
	ch_peer = id; ch_name = name; ch_foot = 2; if (id) { PeerAt(id, name); cp_unread[0] = 0; cp_away[0] = 0; FldFocus("chat"); FldSet("chat", ""); }
	if (over != "friends") { over = "friends"; over_t0 = ui_t; } side_t0 = ui_t; side_sc = 0; side_to = 0;
};

// --- friends

string fr_said; float fr_said_at; vector fr_said_c; float fr_arm; string fr_find, fr_q; float fr_find_at;
float() Friends = { return J(D(Get("/api/friends", 20)), "items"); };
float() FriendsOn = { local float a, i, n, k; a = Friends(); n = JLen(a); k = 0; for (i = 0; i < n; i++) k += JF(JAt(a, i), "online") != 0; return k; };
float() Asked = { return JLen(J(D(Get("/api/friends/requests", 60)), "items")); };
float(string name) FriendBy = { local float a, i, n; a = Friends(); n = JLen(a); name = strtolower(name); for (i = 0; i < n; i++) if (strtolower(JS(JAt(a, i), "username")) == name) return JAt(a, i); return 0; };
float(float id) FriendOf = { local float a, i, n; a = Friends(); n = JLen(a); for (i = 0; i < n; i++) if (JF(JAt(a, i), "user_id") == id) return JAt(a, i); return 0; };
vector fs_c;
string(string m, string kind) FrMode = {
	local float i;
	if (kind == "prac" || kind == "tournament") { if (strlen(m) > 4) m = substring(m, 0, strlen(m) - 2); return strcat(ModeUp(m), kind == "prac" ? " PRACTICE" : " TOURNAMENT"); }
	i = ModeOf(m); return strcat(i < 0 ? ModeUp(m) : ModeLabel(i), kind == "quick" ? " QUICK PLAY" : kind == "custom" ? " CUSTOM" : "");
};
string(float f) FrStatus = {
	local float i, n;
	local string s, m;
	fs_c = C_HOT;
	if (JF(f, "in_game")) return strcat("IN GAME  -  ", FrMode(JS(f, "game_mode"), JS(f, "game_kind")));
	if (JF(f, "queueing")) {
		s = "IN QUEUE"; m = JS(f, "queue_modes"); if (m == "") m = JS(f, "queue_mode"); n = tokenizebyseparator(m, ",");
		for (i = 0; i < n; i++) { tokenizebyseparator(m, ","); s = strcat(s, "  -  ", FrMode(argv(i), "queue")); }
		return s;
	}
	fs_c = !JF(f, "online") ? C_FAINT : JF(f, "away") ? C_GOLD : C_WIN; return !JF(f, "online") ? "OFFLINE" : JF(f, "away") ? "AWAY" : "ONLINE";
};
void(vector p, float d, string av, float pres) FrFace = {      // pres: -1 none, 0 off, 1 on, 2 away
	Avatar(p, V2(d, d), AvCell(av), 0, pres == 0 ? 0.55 : 1); if (pres < 0) return;
	Disc(p_x + d - 3.5 * W, p_y + d - 3.5 * W, 9 * W, C_S1, 1); Disc(p_x + d - 3.5 * W, p_y + d - 3.5 * W, 6.5 * W, pres == 1 ? C_WIN : pres == 2 ? C_GOLD : C_FAINT, 1);
};
void(vector p, float id, string icon, vector tone, float a) RoundBtn = {
	local float d, hot;
	d = 30 * W; hot = (id && Hot(id)); Nine(p, V2(d, d), d / 2, "rr-white", tone, hot ? 0.32 : 0.14); Nine(p, V2(d, d), d / 2, "rim-white", tone, hot ? 0.7 : 0.35);
	if (icon != "") PicC(p_x + d / 2, p_y + d / 2, d / 2, d / 2, icon, hot ? C_WHITE : tone, a); else Cross(p_x + d / 2, p_y + d / 2, d * 0.17, 1.8 * W, hot ? C_WHITE : tone, a);
	if (id) Hit(id, p, V2(d, d));
};
float(float x, float y, string s, float n, vector c, float i) FrSection = {
	local float e, o;
	e = SideIn(i); o = PushA(e); x += 24 * W * (1 - e); Label(V2(x, y + 14 * W), s, 9 * W, 0.32, c); Label(V2(x + LabelW(s, 9 * W, 0.32) + 8 * W, y + 14 * W), ftos(n), 9 * W, 0.32, C_FAINT); PopA(o); return y + 34 * W;
};
void() ChatPanel = {
	local float f, x, y, w, i, h, tw, most, was, tot, on, foot, id, pass, o, mw, len, e;
	local vector p;
	local string s, t;
	f = FriendOf(ch_peer); on = (f && JF(f, "online")); SidePanel("MESSAGE", ch_name, f ? FrStatus(f) : "NOT IN YOUR FRIENDS"); p = side_b; w = 452 * W; x = p_x + 24 * W; foot = CH - 92 * W;
	id = Do(P_CHATBACK, "", 0); PicT(V2(x, p_y + 18 * W), V2(12 * W, 12 * W), "icon-chevron-left", Hot(id) ? C_WHITE : C_DIM, 1); Label(V2(x + 18 * W, p_y + 24 * W - CapH(9 * W) / 2), "FRIENDS", 9 * W, 0.3, Hot(id) ? C_WHITE : C_DIM);
	Hit(id, V2(x - 6 * W, p_y + 10 * W), V2(LabelW("FRIENDS", 9 * W, 0.3) + 30 * W, 28 * W)); Fill(V2(x, p_y + 45 * W), V2(w, 1), C_WHITE, 0.03); p_y += 46 * W;
	for (i = 0; i < cp_n; i++) if (cp_id[i] == ch_peer) cp_unread[i] = 0;
	most = (w - 40 * W) * 0.78 - 28 * W; tot = 0; Clip(V2(p_x, p_y), V2(500 * W, foot - p_y)); o = PushA(SideIn(1));
	for (pass = 0; pass < 2; pass++) {
		if (pass) y = p_y + max(0, foot - p_y - tot - 12 * W) - side_sc + 6 * W;
		was = -1;
		for (i = 0; i < cm_n; i++) {
			if (cm_peer[i] != ch_peer) continue;
			e = was != cm_mine[i] ? 22 * W : 0; was = cm_mine[i]; TBody(); tw = min(TextW(cm_text[i], 13 * W), most); h = ParaH(cm_text[i], 13 * W, most + 1, 19 * W) + 22 * W;
			if (!pass) { tot += e + h + 28 * W; continue; }
			if (y + e + h + 28 * W > p_y && y < foot) {
				if (e) {
					s = cm_mine[i] ? me_name : ch_name; tf = F_DISP; ttr = 0.25; TextAt(V2(cm_mine[i] ? x + w - 40 * W - TextW(s, 10 * W) : x + 40 * W, y + 9 * W - CapH(10 * W) / 2), s, 10 * W, cm_mine[i] ? C_FG2 : C_WHITE);
					Avatar(V2(cm_mine[i] ? x + w - 30 * W : x, y + 22 * W), V2(30 * W, 30 * W), AvCell(cm_mine[i] ? me_avatar : JS(f, "avatar_id")), 0, 1);
				}
				p_x = cm_mine[i] ? x + w - 40 * W - tw - 28 * W : x + 40 * W; Nine(V2(p_x, y + e), V2(tw + 28 * W, h), 12 * W, cm_mine[i] ? "rr-white" : "rr-surface-row", !cm_mine[i] ? C_WHITE : cm_st[i] == 2 ? C_DEEP : C_S3, 1);
				Para(V2(p_x + 14 * W, y + e + 11 * W + (19 * W - CapH(13 * W)) / 2), cm_text[i], 13 * W, most + 1, 19 * W, cm_mine[i] ? C_FG : C_WHITE);
				t = cm_st[i] == 1 ? "SENDING..." : cm_st[i] == 2 ? "SENT" : cm_st[i] == 3 ? "NOT DELIVERED  -  OFFLINE" : cm_st[i] == 4 ? "NOT SENT" : cm_st[i] == 5 ? "NOT SENT  -  TOO FAST" : cm_st[i] == 6 ? "NOT SENT  -  YOU APPEAR OFFLINE" : ""; s = t == "" ? cm_when[i] : strcat(cm_when[i], "  -  ", t); mw = p_x + tw + 24 * W;
				if (!cm_mine[i]) Label(V2(p_x + 4 * W, y + e + h + 10 * W - CapH(8 * W) / 2), s, 8 * W, 0.22, C_FAINT);
				else {
					if (cm_st[i] > 2) { id = Do(P_CHATRETRY, "", i); LabelR(mw, y + e + h + 10 * W - CapH(8 * W) / 2, "RETRY", 8 * W, 0.22, Hot(id) ? C_WHITE : C_HOT); len = LabelW("RETRY", 8 * W, 0.22); Hit(id, V2(mw - len - 6 * W, y + e + h + 2 * W), V2(len + 12 * W, 18 * W)); mw -= len + 14 * W; }
					LabelR(mw, y + e + h + 10 * W - CapH(8 * W) / 2, s, 8 * W, 0.22, cm_st[i] > 2 ? C_LOSS : C_FAINT);
				}
				p_x = side_b_x;
			}
			y += e + h + 28 * W;
		}
	}
	if (tot == 0) {
		PicC(x + w / 2, p_y + 64 * W, 30 * W, 30 * W, "icon-feedback", C_FAINT, 1); THead(); s = strcat("SAY HI TO ", ch_name); TextAt(V2(x + (w - TextW(s, 16 * W)) / 2, p_y + 108 * W), s, 16 * W, C_FG2);
		TBody(); ParaMid(x + w / 2, p_y + 126 * W + CapH(16 * W), "Messages reach them while they're online, and last until you close the client.", 12.5 * W, w - 36 * W, 18 * W, 3, C_DIM);
	}
	PopA(o); ClipEnd(); side_max = max(0, tot + 12 * W - (foot - p_y));
	if (ch_foot) { side_to = side_max; if (ch_foot == 2) side_sc = side_max; ch_foot = 0; }
	side_to = bound(0, side_to, side_max); side_sc = Ease(side_sc, side_to, ui_dt, 14); if (side_sc < side_max - 1) Pic(V2(p_x, foot - 48 * W), V2(500 * W, 48 * W), "shade-bottom", 0.9);
	Fill(V2(x, foot), V2(w, 1), C_WHITE, 0.03);
	if (api_down) LabelFit(V2(x + 4 * W, foot + 15 * W - CapH(8.5 * W) / 2), "RECONNECTING  -  MESSAGES TO YOU MAY NOT ARRIVE", 8.5 * W, 0.25, w, C_LOSS);
	else if (!on) { tf = F_DISP; ttr = 0.25; TextAt(V2(x + 4 * W, foot + 15 * W - CapH(8.5 * W) / 2), Fit(strcat(ch_name, " IS OFFLINE  -  MESSAGES WON'T ARRIVE"), 8.5 * W, w), 8.5 * W, C_DIM); }
	s = Fld("chat"); len = strlen(s); fld_max = 300; Field("chat", V2(x, foot + 30 * W), V2(w - 50 * W, 42 * W), strcat("Message ", ch_name)); id = Do(P_CHATSEND, "", 0);
	Nine(V2(x + w - 42 * W, foot + 30 * W), V2(42 * W, 42 * W), 10 * W, "rr-white", !len ? C_S3 : Hot(id) ? C_HOT : C_ACCENT, 1); PicC(x + w - 21 * W, foot + 51 * W, 18 * W, 18 * W, "icon-chevron", len ? C_WHITE : C_FAINT, 1); if (len) Hit(id, V2(x + w - 42 * W, foot + 30 * W), V2(42 * W, 42 * W));
	if (len >= 240) LabelR(x + w - 54 * W, foot + 82 * W - CapH(8 * W) / 2, strcat(ftos(len), " / 300"), 8 * W, 0.25, len >= 300 ? C_LOSS : C_DIM);
};
void() FriendsPanel = {
	local float a, n, on, i, k, y, x, w, e, o, r, rn, slot, f, id, xid, cid, hot, right, armed, talk, cy, foot, q, u;
	local vector p, z;
	local string s;
	if (ch_peer) { ChatPanel(); return; }
	s = "/api/friends"; k = Get(s, 20); a = J(D(k), "items"); n = JLen(a); on = FriendsOn(); r = J(D(Get("/api/friends/requests", 60)), "items"); rn = JLen(r);
	SidePanel("SOCIAL", "FRIENDS", strcat(ftos(on), " ONLINE  -  ", ftos(n), " IN ALL")); x = side_b_x + 12 * W; w = 476 * W; y = side_b_y + 18 * W; e = SideIn(1); o = PushA(e);
	Field("find", V2(x + 12 * W + 24 * W * (1 - e), y), V2(w - 24 * W, 42 * W), "FIND A PLAYER"); s = Fld("find"); if (s != fr_q) { fr_q = s; fr_find_at = ui_t; }
	if (ui_t - fr_find_at > 0.25) fr_find = (strlen(fr_q) > 1 && Clean(fr_q, "._- ")) ? strreplace(" ", "%20", fr_q) : ""; q = 0; id = 0; if (fr_find != "") { id = Get(strcat("/api/players/search?q=", fr_find), 60); q = J(D(id), "items"); }
	if (ui_t - fr_said_at < 3.5 && fr_said_at) { tf = F_DISP; ttr = 0.25; TextAt(V2(x + 16 * W, y + 59 * W - CapH(8.5 * W) / 2), Fit(fr_said, 8.5 * W, w - 32 * W), 8.5 * W, fr_said_c); }      // (capitals as written: a name keeps its own)
	else if (strlen(fr_q) == 1) Label(V2(x + 16 * W, y + 59 * W - CapH(8.5 * W) / 2), "ONE MORE LETTER", 8.5 * W, 0.25, C_DIM);
	else if (strlen(fr_q) > 1) { if (fr_find != "" && doc_st[id] == 3) Label(V2(x + 16 * W, y + 59 * W - CapH(8.5 * W) / 2), "COULDN'T SEARCH  -  TRYING AGAIN SHORTLY", 8.5 * W, 0.25, C_LOSS); else if (!q) Label(V2(x + 16 * W, y + 59 * W - CapH(8.5 * W) / 2), "LOOKING...", 8.5 * W, 0.25, C_DIM); else if (!JLen(q)) Label(V2(x + 16 * W, y + 59 * W - CapH(8.5 * W) / 2), "NO ONE BY THAT NAME", 8.5 * W, 0.25, C_DIM); }
	PopA(o); y += 76 * W; foot = CH; Clip(V2(side_b_x, y), V2(500 * W, foot - y)); y -= side_sc; slot = 0; u = 0;
	for (i = 0; i < JLen(q) && u < 6; i++) {      // found
		s = json_get_string(JAt(q, i)); if (s == me_name) continue; e = Stagger(min(ui_t - fr_find_at, PageT()) - 0.25, u, 0.03, 0.3); o = PushA(e * min(1, over_k * 2)); u++; id = Do(A_PLAYER, s, 0); p = V2(x + 12 * W, y + 8 * W * (1 - e)); z = V2(w - 24 * W, 44 * W); cy = p_y + 22 * W;
		Nine(p, z, 8 * W, "rr-surface-row", C_WHITE, 0.7); if (Hot(id)) Nine(p, z, 8 * W, "rr-surface-row-hot", C_WHITE, 0.8); NameFit(V2(p_x + 16 * W, cy - CapH(15 * W) / 2), s, 15 * W, z_x - 118 * W, Hot(id) ? C_HOT : C_WHITE);
		Hit(id, p, V2(z_x - 50 * W, 44 * W)); RoundBtn(V2(p_x + z_x - 80 * W, cy - 15 * W), 0, "icon-profile", C_DIM, 1);
		if (FriendBy(s)) RoundBtn(V2(p_x + z_x - 42 * W, cy - 15 * W), 0, "icon-check", C_WIN, 1); else RoundBtn(V2(p_x + z_x - 42 * W, cy - 15 * W), Do(P_FADD, s, 0), "icon-plus", C_ACCENT, 1);
		PopA(o); y += 50 * W;
	}
	if (u) { Fill(V2(x + 12 * W, y + 6 * W), V2(w - 24 * W, 1), C_WHITE, 0.03); y += 18 * W; }
	if (rn) {
		y = FrSection(x + 14 * W, y, "REQUESTS", rn, C_HOT, 2);
		for (i = 0; i < rn; i++) {
			f = JAt(r, i); e = SideIn(min(slot, 10) + 3); o = PushA(e); p = V2(x + 24 * W * (1 - e), y); cy = y + 32 * W; Nine(p, V2(w, 64 * W), 10 * W, "rr-surface-row", C_WHITE, 0.9); FrFace(V2(p_x + 16 * W, cy - 22 * W), 44 * W, JS(J(f, "from"), "avatar_id"), -1);
			NameFit(V2(p_x + 76 * W, cy - 12 * W - CapH(16 * W) / 2), JS(J(f, "from"), "username"), 16 * W, w - 178 * W, C_WHITE); LabelFit(V2(p_x + 76 * W, cy + 10 * W - CapH(8.5 * W) / 2), strcat("WANTS TO BE FRIENDS  -  ", Ago(JF(f, "created_at_in"), On(f, "created_at"))), 8.5 * W, 0.25, w - 178 * W, C_HOT);
			RoundBtn(V2(p_x + w - 90 * W, cy - 15 * W), Do(P_FOK, JS(J(f, "from"), "username"), JF(f, "id")), "icon-check", C_WIN, 1); RoundBtn(V2(p_x + w - 50 * W, cy - 15 * W), Do(P_FNO, "", JF(f, "id")), "", C_LOSS, 1); PopA(o); slot++; y += 70 * W;
		}
	}
	if (!n) {
		if (!a) Fetching(V2(side_b_x, y), V2(500 * W, 250 * W), k, "FRIENDS");
		else {
			PicC(side_b_x + 250 * W, y + 52 * W, 34 * W, 34 * W, "icon-friends", C_FAINT, 1); HeadC(side_b_x + 250 * W, y + 98 * W, "NO FRIENDS YET", 18 * W, C_FG2);
			TBody(); ParaMid(side_b_x + 250 * W, y + 109 * W + CapH(18 * W), "Find a player above and add them: they'll show up here, with what they're playing.", 12.5 * W, 400 * W, 19 * W, 3, C_DIM);      // (one line is wider than the panel)
		}
		y += 250 * W;
	}
	for (k = 1; k >= 0; k--) {
		u = k ? on : n - on; if (!u) continue;
		y = FrSection(x + 14 * W, y, k ? "ONLINE" : "OFFLINE", u, k ? C_WIN : C_DIM, min(slot, 10) + 3);
		for (i = 0; i < n; i++) {
			f = JAt(a, i); if ((JF(f, "online") != 0) != k) continue;
			e = SideIn(min(slot, 10) + 4); o = PushA(e); p = V2(x + 24 * W * (1 - e), y); z = V2(w, 60 * W); cy = y + 30 * W; id = Do(A_PLAYER, JS(f, "username"), 0); xid = Do(P_FDEL, JS(f, "username"), JF(f, "user_id")); cid = Do(P_CHAT, JS(f, "username"), JF(f, "user_id")); hot = max(HotK(id), HotK(xid));
			armed = fr_arm == JF(f, "user_id"); if (armed && !Hot(xid) && ui_t - fr_said_at > 0.3) { armed = 0; fr_arm = 0; } talk = (k || PeerHas(JF(f, "user_id")));
			GrowK(Hot(id) || Hot(xid), p, z); Hit(id, p, z); Nine(p, z, 10 * W, "rr-surface-row-hot", C_WHITE, 0.85 * hot); FrFace(V2(p_x + 16 * W, cy - 22 * W), 44 * W, JS(f, "avatar_id"), !k ? 0 : JF(f, "away") ? 2 : 1); right = p_x + w - 20 * W - (armed ? 96 * W : 30 * W); u = right - p_x - 88 * W - (talk ? 38 * W : 0);
			NameFit(V2(p_x + 76 * W, cy - 11 * W - CapH(16 * W) / 2), JS(f, "username"), 16 * W, u, k ? C_WHITE : C_FG2); s = FrStatus(f); LabelFit(V2(p_x + 76 * W, cy + 11 * W - CapH(8.5 * W) / 2), s, 8.5 * W, 0.25, u, fs_c);
			if (armed) { Nine(V2(right, cy - 15 * W), V2(96 * W, 30 * W), 6 * W, "rr-white", C_LOSS, Hot(xid) ? 1 : 0.8); LabelIn(V2(right, cy - 15 * W), V2(96 * W, 30 * W), "REMOVE", 9 * W, 0.28, CENTER, C_WHITE); Hit(xid, V2(right, cy - 15 * W), V2(96 * W, 30 * W)); }
			else CrossBtn(V2(right, cy - 15 * W), 30 * W, xid, hot);
			if (talk) {
				u = PeerUnread(JF(f, "user_id")); RoundBtn(V2(right - 38 * W, cy - 15 * W), cid, "icon-feedback", u ? C_ACCENT : C_DIM, 1);
				if (u) { s = u > 9 ? "9+" : ftos(u); u = max(15 * W, LabelW(s, 8 * W, 0.3) + 8 * W); Nine(V2(right - 3 * W - u, cy - 19 * W), V2(u, 15 * W), 7.5 * W, "rr-white", C_ACCENT, 1); LabelIn(V2(right - 3 * W - u, cy - 19 * W), V2(u, 15 * W), s, 8 * W, 0.3, CENTER, C_WHITE); }
			}
			GrowEnd(); PopA(o); slot++; y += 64 * W;
		}
	}
	ClipEnd(); SideScrolled(y + 24 * W, foot);
};
float hd_k;
void() ChatHeads = {      // your conversations down the right, the latest at the foot
	local float i, n, y, id, xid, hot, d, u, f, o, w;
	local vector p; local string s;
	hd_k = Ease(hd_k, over == "friends" ? 0 : 1, ui_dt, 12); if (hd_k < 0.01) return;
	o = PushA(hd_k); d = 58 * W; y = PB - 22 - QueueBoxH(q_state == Q_IDLE ? 0 : qb_rows) - 28 * W; n = 0;
	for (i = 0; i < cp_n && n < 5; i++) {
		if (cp_away[i]) continue;
		n++; y -= 16 * W + d; p = V2(CW - 86 * W + 56 * W * (1 - OutCubic(hd_k)), y); id = Do(P_CHAT, cp_name[i], cp_id[i]); xid = Do(P_CHATPUT, "", cp_id[i]); hot = (Hot(id) || Hot(xid)); f = FriendOf(cp_id[i]); GrowK(max(HotK(id), HotK(xid)), p, V2(d, d));
		Avatar(p + V2(d * 0.06, d * 0.06), V2(d * 0.88, d * 0.88), AvCell(JS(f, "avatar_id")), 0, 1); PicT(p, V2(d, d), "avatar-ring-thick", cp_unread[i] ? C_ACCENT : hot ? C_WHITE : C_S3, 1); Hit(id, p, V2(d, d)); u = cp_unread[i];
		if (u) { s = u > 9 ? "9+" : ftos(u); w = max(20 * W, LabelW(s, 9 * W, 0.3) + 10 * W); Nine(p + V2(d - w + 4 * W, d - 18 * W), V2(w, 20 * W), 10 * W, "rr-white", C_ACCENT, 1); LabelIn(p + V2(d - w + 4 * W, d - 18 * W), V2(w, 20 * W), s, 9 * W, 0.3, CENTER, C_WHITE); }
		GrowEnd(); tf = F_DISP; ttr = 0.03; TextIn(V2(p_x - 28 * W, y + d), V2(d + 56 * W, 16 * W), Fit(cp_name[i], 10 * W, d + 28 * W), 10 * W, CENTER, hot ? C_WHITE : C_FG2);
		if (hot) { Disc(p_x + d - 6 * W, y + 6 * W, 12 * W, C_S1, 1); CrossBtn(V2(p_x + d - 18 * W, y - 6 * W), 24 * W, xid, 1); Tip(Hot(id) ? id : xid, Hot(id) ? "Open your conversation" : "Put it away (it comes back with their next message)"); }
		y -= 10 * W;
	}
	PopA(o);
};

// --- notifications

float nt_known, nt_fresh, nt_now_n;
float() Notes = { return J(D(Get("/api/notifications", 60)), "items"); };
float() Unread = { local float a, i, n, k; a = Notes(); n = JLen(a); k = 0; for (i = 0; i < n; i++) k += !JF(JAt(a, i), "read"); return k; };
string(string k, float d, string b) NoteBody_ = {
	if (JF(d, "scheduled_at")) { b = On(d, "scheduled_at"); return strcat(Weekday(stof(substring(b, 17, 1)), 0), " ", DDate(b), strcat(", ", DTime(b), "  -  your local time")); }
	if (k == "achievement_granted" && b == "") return "Added to your profile."; if (strstrofs(k, "_challenge_expired") >= 0) return ""; return b;
};
string(float n) NoteBody = { return NoteBody_(JS(n, "kind"), J(n, "data"), JS(n, "body")); };
float(float n) NoteDest = {      // where it leads: a page and pg_arg's text in nd_arg; 0 nowhere
	return 0;
};
string nd_btn; float nd_go; string nd_arg;
void(string kind, float d) NoteLeads = {      // where one leads (nd_go: a page, -1 a lobby to join, -2 friends, -3 the website, -4 a tournament's FIXTURES; 0 nowhere), its button's word
	local string slug;
	nd_go = 0; nd_btn = ""; nd_arg = ""; slug = JS(d, "tournament_slug");
	if (kind == "match_invalidated" && JF(d, "match_id")) { nd_go = SCR_MATCH; nd_arg = ftos(JF(d, "match_id")); }
	else if (kind == "achievement_granted") { nd_go = SCR_PROFILE; nd_arg = me_name; }
	else if (kind == "friend_request") nd_go = -2;
	else if (strstrofs(kind, "_match_ready") >= 0 && JF(d, "session_id")) { nd_go = -1; nd_arg = ftos(JF(d, "session_id")); nd_btn = "JOIN LOBBY"; }
	else if (kind == "clan_invite_needs_approval" || kind == "tournament_sub_request" || kind == "tournament_roster_change") { if (slug != "") { nd_go = -3; nd_arg = strcat("/tournaments/", slug, "/manage"); nd_btn = "REVIEW"; } }      // (decided in the tournament's Manage, on the website)
	else if (kind == "tournament_challenge" && slug != "") { nd_go = SCR_EVENT; nd_arg = slug; nd_btn = "RESPOND"; }
	else if (substring(kind, 0, 11) == "tournament_" && slug != "") { nd_go = -4; nd_arg = slug; nd_btn = "REVIEW"; }
	else if (substring(kind, 0, 5) == "prac_") nd_go = SCR_SCHEDULE;
};
float(float n) NoteSec = {
	local float d;
	Face_(JS(n, "kind")); if (nf_asks) return 0;
	d = Today() - DayNo(On(n, "created_at")); return d <= 0 ? 1 : d == 1 ? 2 : 3;
};
void() BellPanel = {
	local float a, i, n, sec, y, x, w, h, bh, e, o, slot, k, id, xid, hot, fresh, asks, tx, s, end, ago, kh, q;
	local vector p, z;
	local string t, b, b_;
	s = Get("/api/notifications", 60); a = J(D(s), "items"); n = JLen(a); SidePanel("INBOX", "NOTIFICATIONS", nt_fresh ? strcat(ftos(nt_fresh), " NEW  -  ", ftos(n), " IN ALL") : strcat(ftos(n), " IN ALL")); x = side_b_x + 12 * W; w = 476 * W;
	Clip(V2(side_b_x, side_b_y), V2(500 * W, CH)); y = side_b_y + 4 * W - side_sc; slot = 0;
	if (!a) Fetching(side_b, V2(500 * W, CH - side_b_y), s, "NOTIFICATIONS");
	else if (!n) {
		y = side_b_y; Box(V2(side_b_x + 214 * W, y + 40 * W), V2(72 * W, 72 * W), C_BOX); PicC(side_b_x + 250 * W, y + 76 * W, 30 * W, 30 * W, "icon-bell", C_DIM, 1); tf = F_DISP; ttr = 0.06; TextAt(V2(side_b_x + 250 * W - TextW("ALL CAUGHT UP", 22 * W) / 2, y + 140 * W), "ALL CAUGHT UP", 22 * W, C_WHITE);
		TBody(); ParaMid(side_b_x + 250 * W, y + 151 * W + CapH(22 * W), "Lobbies opening, matches booked, unlocks and news from your tournaments land here.", 12.5 * W, 400 * W, 19 * W, 3, C_DIM);
	}
	for (sec = 0; sec < 4; sec++) {
		k = 0; for (i = 0; i < n; i++) k += NoteSec(JAt(a, i)) == sec; if (!k) continue;
		e = SideIn(min(slot, 10) + 1); o = PushA(e); tf = F_DISP; ttr = 0.08; t = Part("NEEDS YOU|TODAY|YESTERDAY|EARLIER", sec); TextAt(V2(x + 2 * W + 24 * W * (1 - e), y + 24 * W - CapH(15 * W) / 2), t, 15 * W, sec ? C_WHITE : C_HOT); TextAt(V2(x + 12 * W + TextW(t, 15 * W), y + 24 * W - CapH(15 * W) / 2), ftos(k), 15 * W, C_FAINT); PopA(o); y += 44 * W; slot++;
		for (i = 0; i < n; i++) {
			p_z = JAt(a, i); if (NoteSec(p_z) != sec) continue;
			k = p_z; Face_(JS(k, "kind")); b = NoteBody(k); NoteLeads(JS(k, "kind"), J(k, "data")); asks = nf_asks; bh = b == "" ? 0 : ParaH(b, 12.5 * W, 384 * W, 17 * W); h = max(44 * W, 44 * W + bh + ((asks && nd_btn != "") ? 42 * W : 0)) + 32 * W;
			if (y + h > side_b_y && y < CH) {
				e = SideIn(min(slot, 10) + 1); o = PushA(e); p = V2(x + 24 * W * (1 - e), y); z = V2(w, h); id = Do(P_NROW, "", k); xid = Do(P_NX, "", JF(k, "id")); hot = (Hot(id) || Hot(xid)); fresh = (i < nt_now_n && !JF(k, "read") || JF(k, "id") > nt_known - nt_fresh && nt_fresh && i < nt_fresh); GrowK(hot, p, z); Hit(id, p, z); kh = max(HotK(id), HotK(xid));
				NoteCard(p, z, Mix(C_BOX, C_BOXHOT, nd_go ? kh : kh / 2), fresh || asks); tx = p_x + 76 * W; end = p_x + w - 38 * W;
				if (fresh) { end = LabelW("NEW", 8 * W, 0.25) + 14 * W; q = PushA(1 - kh); Card(V2(p_x + w - 16 * W - end, y + 13 * W), V2(end, 18 * W), C_ACCENT, 1); LabelIn(V2(p_x + w - 16 * W - end, y + 13 * W), V2(end, 18 * W), "NEW", 8 * W, 0.25, CENTER, C_WHITE); PopA(q); end = min(p_x + w - 16 * W - end, p_x + w - 38 * W); }
				t = JS(J(k, "data"), "tournament_name"); if (t == "") t = nf_label; ago = Today() - DayNo(On(k, "created_at")); b_ = strcat("  -  ", ago <= 0 ? Ago(JF(k, "created_at_in"), On(k, "created_at")) : ago == 1 ? "YESTERDAY" : ago < 7 ? strcat(ftos(ago), " DAYS AGO") : DDate(On(k, "created_at")));
				q = LabelFit(V2(tx, y + 18 * W), t, 8.5 * W, 0.3, end - 12 * W - tx - LabelW(b_, 8.5 * W, 0.25), nf_tone); Label(V2(tx + q, y + 18 * W), b_, 8.5 * W, 0.25, C_DIM);
				tf = F_DISP; ttr = 0.01; TextAt(V2(tx, y + 35 * W), Fit(JS(k, "title"), 17 * W, p_x + w - 16 * W - tx), 17 * W, (fresh || asks) ? C_WHITE : C_FG);
				if (b != "") Para(V2(tx, y + 60 * W), b, 12.5 * W, 384 * W, 17 * W, C_FG2);
				if (asks && nd_btn != "") AskBtn(tx, y + 72 * W + bh, nd_btn, kh);
				CrossBtn(V2(p_x + w - 38 * W, y + 8 * W), 26 * W, xid, kh); GrowEnd(); PopA(o);
			}
			slot++; y += h + 8 * W;
		}
	}
	ClipEnd(); SideScrolled(y + 12 * W, CH);
};
void() NotesWatch = {      // what's come since the last look, toasted
	local float a, i, n, k, top;
	a = Notes(); if (!a) return;
	n = JLen(a); top = 0; for (i = 0; i < n; i++) top = max(top, JF(JAt(a, i), "id"));
	if (nt_known && top > nt_known && over != "bell") for (i = n - 1; i >= 0; i--) {
		k = JAt(a, i); if (JF(k, "id") <= nt_known || JF(k, "read") || JS(k, "kind") == "match_called_off" || JS(k, "kind") == "match_forfeit") continue;
		NoteLeads(JS(k, "kind"), J(k, "data")); Face_(JS(k, "kind")); tn_about = JS(J(k, "data"), "tournament_name"); ToastN(JS(k, "kind"), JS(k, "title"), NoteBody(k), nf_asks ? nd_btn : "", nd_go, nd_arg, nf_asks ? 14 : 7);
	}
	nt_known = max(nt_known, top); if (!top) nt_known = max(nt_known, 1);
};

string ch_seen;
void() ChalWatch = {      // challenged in a tournament: said once each, its button to where YOUR MATCHES answers it (its event has it asked again at once)
	local float a, i, v; local string id;
	if (!me_state || mocked) return; a = J(D(Get("/api/tournaments/challenges/mine", 300)), "items");
	for (i = JLen(a) - 1; i >= 0; i--) {
		v = JAt(a, i); id = strcat("|", ftos(JF(v, "id")), "|"); if (strstrofs(ch_seen, id) >= 0) continue; ch_seen = substring(strcat(id, ch_seen), 0, 200);
		tn_about = JS(J(v, "tournament"), "name"); id = JS(J(J(v, "initiator"), "team"), "name"); if (id == "") id = JS(J(v, "initiator"), "username");
		ToastN("tournament_challenge", strcat(id, " challenged you"), NoteBody_("tournament_challenge", v, ""), "RESPOND", SCR_EVENT, JS(J(v, "tournament"), "slug"), 14);
	}
};

// --- what's pushed

void(float data) LobbySaid;      // (room.qc)
void(float d) TakeEvents = {
	local float i, n, e, v, from, me, k;
	local string t;
	n = JLen(d);
	for (i = 0; i < n; i++) {
		e = JAt(d, i); t = JS(e, "type"); v = J(e, "data");
		if (t == "dm") {
			from = JF(J(v, "from"), "id"); me = from == me_id; if (me && MsgOf(JS(v, "client_id")) >= 0) continue;
			k = me ? JF(v, "to") : from; if (!me) { PeerAt(k, JS(J(v, "from"), "name")); cp_away[0] = 0; } else if (!PeerHas(k)) continue;
			Msg(k, me, JS(v, "text"), me ? 2 : 0, JS(v, "client_id"));
			if (!me && !(over == "friends" && ch_peer == k)) { cp_unread[0] = cp_unread[0] + 1; if (ui_t - cp_toasted > 6 || cp_toast != cp_name[0]) { cp_toasted = ui_t; cp_toast = cp_name[0]; ToastN("dm", cp_name[0], JS(v, "text"), "REPLY", k, cp_name[0], 14); } }
		}
		else if (t == "lobby_chat") LobbySaid(v);
		else if (t == "friend_request") { Stale("/api/friends"); if (over != "friends") ToastN("friend_request", "Friend request", strcat(JS(J(v, "from"), "username") == "" ? "Someone" : JS(J(v, "from"), "username"), " wants to be your friend."), "REVIEW", -2, "", 14); }
		else if (substring(t, 0, 6) == "friend" || t == "presence_changed") Stale("/api/friends");
		else if (t == "system_message") Stale("/api/system-message");
		else if (t == "cap_offer") Stale("/api/queue/cap-offer");      // (offer.qc)
		else if (strstrofs(t, "custom") >= 0) { Stale("/api/custom"); if (t == "custom_removed") Toast("Custom game", JS(v, "reason") == "closed" ? "The captain closed the Custom game." : "You were removed from the Custom game.", 1); }
		else if (strstrofs(t, "clan") >= 0 || strstrofs(t, "prac") >= 0) { Stale("/api/clans"); Stale("/api/pracs"); Stale("/api/upcoming"); Stale("/api/notifications"); }
		else { Stale("/api/notifications"); Stale("/api/tournaments"); }
	}
};

// --- over it all

const float FOOT = 37;      // the strip the site's broadcast has along the foot: the pages end over it
float sm_key, sm_lv, sm_told; string sm_text;
float() SysUp = {      // up till it's shut (kept: qwl_sysmsg); a new one toasts too
	local float m, id; local string s;
	m = J(D(Get("/api/system-message", 120)), "message"); id = JF(m, "id"); sm_text = JS(m, "text"); if (id <= 0 || sm_text == "") return 0;
	s = JS(m, "level"); sm_lv = s == "critical" ? 2 : s == "warning" ? 1 : 0; sm_key = Mod(floor(id / 128), 10000) * 1000 + strlen(sm_text);      // (its id's the second it was said in: more than a float holds)
	if (cvar("qwl_sysmsg") == sm_key) return 0;
	if (me_state && sm_told != sm_key) { sm_told = sm_key; ToastN(sm_lv == 2 ? "system_critical" : sm_lv ? "system_warning" : "system_info", sm_lv == 2 ? "Critical notice" : sm_lv ? "Warning" : "Announcement", sm_text, "", 0, "", 7); }
	return 1;
};
void() SystemMessage = {
	local float y, cy, w, x, end, u, id; local vector tone; local string s;
	if (!SysUp()) return;
	y = CH - FOOT; cy = y + FOOT / 2; tone = sm_lv == 2 ? C_LOSS : sm_lv ? C_GOLD : C_ACCENT; s = sm_lv == 2 ? "CRITICAL" : sm_lv ? "WARNING" : "NOTICE"; u = sm_lv == 2 ? 0.5 + 0.5 * sin(ui_t * 2.4) : 0.5;
	Fill(V2(0, y), V2(CW, FOOT), Mix(tone, C_BG, sm_lv == 2 ? 0.72 : sm_lv ? 0.82 : 0.86), 1); Hit(1, V2(0, y), V2(CW, FOOT));
	w = LabelW(s, 10, 0.25) + 18; ui_add = 1; PicT(V2(16, cy - 24.5), V2(w + 48, 49), "glow-white", tone, 0.3 * u); ui_add = 0;
	Card(V2(40, cy - 10.5), V2(w, 21), tone, 1); LabelIn(V2(40, cy - 10.5), V2(w, 21), s, 10, 0.25, CENTER, sm_lv == 1 ? C_INK : C_WHITE);
	x = 40 + w + 14; end = CW - 54 - 13 - 12; TBody(); TextAt(V2(x, cy - CapH(13) / 2), Fit(sm_text, 13, end - x), 13, C_WHITE);
	id = Do(A_NONE, "", 0); Hit(id, V2(x, y), V2(end - x, FOOT)); Tip(id, sm_text); CrossBtn(V2(CW - 67, cy - 13), 26, Do(P_SMX, "", sm_key), 1);
};
void() PagesOver;               // (todo.qc) the later pages' own
void() InvWatch;                // (custom.qc)
void() Overlay = {
	local float up;
	InvWatch(); ChalWatch();
	up = over != "" ? 1 : 0; if (up) over_was = over;      // (!= between strings is how far apart they are, not 0 or 1)
	if (over_was == "") { if (me_state) { ChatHeads(); Toasts(); } return; }
	over_k = (over_was == "glyphs" || over_was == "suleave" || over_was == "suname" || over_was == "optfile" || over_was == "optvid") ? up : bound(0, over_k + (up ? ui_dt / 0.34 : -ui_dt / 0.24), 1);      // (SET UP's prompts are there at once)
	if (over_k <= 0) { if (!up) { over_was = ""; ch_peer = 0; } return; }
	hit_next = 0; act_n = min(act_n, 440);
	over_to = bound(0, over_to, over_max); over_pos = Ease(over_pos, over_to, ui_dt, 14);
	if (over_was == "news") NewsReader();
	else if (over_was == "friends") FriendsPanel();
	else if (over_was == "bell") BellPanel();
	else PagesOver();
};
void(string what) OverSet = {
	if (what == over) what = "";
	over = what; over_t0 = ui_t; side_t0 = ui_t; side_sc = 0; side_to = 0; over_pos = 0; over_to = 0; drop_on = ""; fr_arm = 0; Sound("tick");
	if (what != "") FldFocus("");
	if (what != "friends") ch_peer = 0; else { FldSet("find", ""); ch_peer = 0; }
	if (what == "bell") { nt_fresh = Unread(); nt_now_n = 0; if (nt_fresh) Send("POST", "/api/notifications/read", "{}", "/api/notifications", ""); }
	if (what == "news") { nw_seen = D(Get("/api/changelog", 300)) ? JF(D(Get("/api/changelog", 300)), "seen") : 99999; if (NewsNew()) Send("POST", "/api/changelog/seen", "null", "/api/changelog", ""); }
};
void(string path) OpenSite;
void(float go, string arg) Follow = {
	if (go > 0) Go(go, arg); else if (go == -2) { if (over != "friends") OverSet("friends"); } else if (go == -1) Send("POST", strcat("/api/session/", arg, "/join"), "null", "", "");
	else if (go == -3) OpenSite(arg); else if (go == -4) { Go(SCR_EVENT, arg); pg_tab[SCR_EVENT] = 2; }
};
float(float k, string s, float f) PeoplePress = {      // 1: it was theirs
	local float i;
	if (k < P_FOK || k > P_SMX) return 0;
	if (k == P_SMX) { cvar_set("qwl_sysmsg", ftos(f)); Sound("back"); return 1; }
	if (k == P_FOK) { Send("POST", strcat("/api/friends/requests/", ftos(f), "/accept"), "null", "/api/friends", strcat("YOU'RE NOW FRIENDS WITH ", s)); Sound("confirm"); }
	else if (k == P_FNO) { Send("POST", strcat("/api/friends/requests/", ftos(f), "/decline"), "null", "/api/friends", ""); Sound("back"); }
	else if (k == P_FADD) { Send("POST", "/api/friends/request", strcat("{\"username\":\"", Esc(s), "\"}"), "/api/friends", strcat("REQUEST SENT TO ", s)); Sound("tick"); }
	else if (k == P_FDEL) { if (fr_arm == f) { fr_arm = 0; Send("DELETE", strcat("/api/friends/", ftos(f)), "null", "/api/friends", ""); Sound("back"); } else { fr_arm = f; Sound("tick"); } }
	else if (k == P_CHAT) { ChatOpen(f, s); Sound("tick"); }
	else if (k == P_CHATBACK) { ch_peer = 0; side_t0 = ui_t; side_sc = 0; side_to = 0; FldFocus(""); Sound("back"); }
	else if (k == P_CHATSEND) { ChatSay(ch_peer, Fld("chat")); FldSet("chat", ""); FldFocus("chat"); Sound("tick"); }
	else if (k == P_CHATRETRY) { s = cm_text[f]; cm_peer[f] = 0; ChatSay(ch_peer, s); Sound("tick"); }
	else if (k == P_CHATPUT) { for (i = 0; i < cp_n; i++) if (cp_id[i] == f) cp_away[i] = 1; }
	else if (k == P_NROW) { NoteLeads(JS(f, "kind"), J(f, "data")); if (nd_go) { OverSet(""); Follow(nd_go, nd_arg); } }
	else if (k == P_NX) { Send("DELETE", strcat("/api/notifications/", ftos(f)), "null", "/api/notifications", ""); Sound("tick"); }
	else if (k == P_TOAST) { to_left[f] = 0; if (to_face[f] == "dm") ChatOpen(to_f[f], to_arg[f]); else if (to_face[f] == "custom_invite") { Send("POST", strcat("/api/custom/invites/", to_arg[f], "/accept"), "null", "/api/custom", ""); Go(SCR_CUSTOM, ""); } else Follow(to_f[f], to_arg[f]); }
	else { to_left[f] = 0; if (to_face[f] == "custom_invite") Send("POST", strcat("/api/custom/invites/", to_arg[f], "/decline"), "null", "/api/custom", ""); }
	return 1;
};
