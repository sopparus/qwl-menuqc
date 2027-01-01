// PLAY's custom game, after the client's pages/qwl_page_play_custom.c and qwl_page_play_series.c: a private
// lobby that outlives its rounds. While you're in one (and no match is on) PLAY is the lobby.

const float CU_GO = 170;               // pressed: the head's buttons (s: leave, start, close, abort, yes)...
const float CU_SEAT = 171;             // ...a player moved (s: where, f: who)...
const float CU_KICK = 172; const float CU_CAPT = 173; const float CU_REVOKE = 174; const float CU_INV = 175;
const float CU_FLIP = 176;             // ...antilag, orb mode (s)...
const float CU_ADD = 177;              // ...a map from the pool (s)...
const float CU_OUT = 178; const float CU_MOVE = 179;      // ...taken out (f), moved (s: -1 1, f)...
const float CU_BAN = 180;              // ...an aim map's weapon (s: the bit, f)
const float CU_MAKE = 181;             // CUSTOM GAME on PLAY (f: the mode it's on)
const float CU_LIST = 182;             // the invites' list under the pointer (the wheel's)
const float CUM = 24;                  // players in a lobby at most
const float CUMAPS = 9;

float cu_l, cu_slot, cu_id, cu_mine, cu_open, cu_n, cu_size, cu_want, cu_beat, cu_abort_at, cu_shown;
float cu_uid[CUM]; string cu_seat[CUM], cu_nm[CUM], cu_av[CUM];
string cu_mode, cu_ask;                // the mode; the question up (close, abort)
string cu_maps;                        // the maps as shown, "dm3|dm2"
float cu_bans[CUMAPS];                 // their weapon bans, bits: 16 GL, 64 LG
float cu_edit, cu_edit_at;             // changed here and not answered yet, since when
string cu_gk[CUMAPS]; float cu_gx[CUMAPS], cu_gy[CUMAPS], cu_gn;      // the cards, gliding
string cu_q, cu_typed; float cu_typed_at, cu_isc, cu_ito, cu_imax, cu_ilist;
const float CU_PAD_ = 24;

vector() CuTone = { return RarityRGB(0); };
string(string m) CuModeName = { return m == "aim" ? "AIM" : strtoupper(m); };
string(float m) CuModeId = { return m == 0 ? "1on1" : m == 1 ? "2on2" : m == 2 ? "4on4" : "aim"; };
float(string m) CuTakes = { return m == "1on1" || m == "2on2" || m == "4on4" || m == "aim"; };
string(string rest) CuPath = { return strcat("/api/custom/", ftos(cu_id), rest); };
void(string body) CuPatch = { Send("PATCH", CuPath(""), body, "/api/custom", ""); };
void(string rest, string body) CuPost = { Send("POST", CuPath(rest), body, "/api/custom", ""); };

float cu_look;
void() CustomRead = {      // the lobby you're in, if you are: once a frame, the menu closed once a second (its beat goes on)
	local float i, a, m, b, was;
	local string s;
	was = cu_id; cu_l = 0;
	if (!menu_open && (!cu_id || ui_t < cu_look)) return; cu_look = ui_t + 1;
	if (!me_state || mocked) { cu_id = 0; return; }
	cu_slot = Get("/api/custom/mine", cu_id ? 4 : 20); if (D(cu_slot)) cu_l = J(D(cu_slot), "lobby");
	if (!cu_l || Nil(cu_l)) { cu_l = 0; cu_id = 0; if (was) { cu_ask = ""; cu_edit = 0; } return; }
	cu_id = JF(cu_l, "id"); cu_open = JS(cu_l, "status") == "open"; cu_mode = JS(cu_l, "mode"); cu_size = bound(1, JF(cu_l, "team_size"), 8); cu_mine = (cu_open && JF(cu_l, "is_captain"));
	a = J(cu_l, "members"); cu_n = min(CUM, JLen(a));
	for (i = 0; i < cu_n; i++) { m = JAt(a, i); cu_uid[i] = JF(m, "user_id"); cu_seat[i] = JS(m, "seat"); cu_nm[i] = JS(m, "username"); cu_av[i] = JS(m, "avatar_id"); }
	if (cu_edit && !send_busy && doc_got[cu_slot] > cu_edit_at) cu_edit = 0;
	if (send_busy) cu_edit_at = ui_t;
	if (!cu_edit) {
		a = J(cu_l, "map_list"); b = J(cu_l, "map_bans"); m = min(CUMAPS, JLen(a)); s = "";
		for (i = 0; i < m; i++) { s = strcat(s, i ? "|" : "", json_get_string(JAt(a, i))); cu_bans[i] = JF(b, json_get_string(JAt(a, i))); }
		cu_maps = s;
	}
	if (cu_open && ui_t > cu_beat) { cu_beat = ui_t + 60; CuPost("/heartbeat", "null"); }
	if (cu_want && cu_mine) { if (CuModeId(cu_want - 1) != cu_mode) CuPatch(strcat("{\"mode\":\"", CuModeId(cu_want - 1), "\"}")); cu_want = 0; }
	if (cu_open) cu_abort_at = 0; else if (!cu_abort_at) cu_abort_at = ui_t;
	if (cu_ask == "abort" && cu_open) { cu_ask = ""; if (over == "cuask") OverSet(""); }
};
string iv_seen;
void() InvWatch = {        // asked to someone's custom game: said once each while you're in none of your own, the newest on top (it stays open when that's run out)
	local float a, i, v;
	local string id;
	if (!me_state || mocked) return;
	a = J(D(Get("/api/custom/invites/pending", 120)), "items");      // (the event of one has it asked again at once)
	for (i = JLen(a) - 1; i >= 0; i--) {
		v = JAt(a, i); id = ftos(JF(v, "id")); if (strstrofs(iv_seen, strcat("|", id, "|")) >= 0) continue;
		iv_seen = substring(strcat("|", id, iv_seen == "" ? "|" : iv_seen), 0, 200); if (cu_id) continue;
		ToastN("custom_invite", strcat(JS(J(v, "from"), "username") == "" ? "Someone" : JS(J(v, "from"), "username"), " invited you"), strcat("A Custom game - ", CuModeName(JS(v, "mode")), ". Private, unranked."), "ACCEPT", 0, id, 45);
	}
};
float() CustomUp = { return cu_id && q_state == Q_IDLE; };
float(string seat) CuSeated = { local float i, n; n = 0; for (i = 0; i < cu_n; i++) n += cu_seat[i] == seat; return n; };
float() CuCaptain = { local float i, c; c = JF(cu_l, "captain_id"); for (i = 0; i < cu_n; i++) if (cu_uid[i] == c) return i; return -1; };
float(float i) CuMe = { return cu_nm[i] == me_name; };

// --- the pieces

void(float x, float y, string s) CuLabel = { Label(V2(x, y), s, 9.6 * W, 0.22, C_FAINT); };
void(float x, float y, string s) CuTitle = { Label(V2(x, y), s, 14 * W, 0.2, C_FG2); };
void(float id, vector p, float r, string icon, string tip, vector ink) CuAct = {
	Grow(id, p, V2(r, r)); Card(p, V2(r, r), C_S3, 1); if (Hot(id)) Card(p, V2(r, r), C_WHITE, 0.118); PicC(p_x + r / 2, p_y + r / 2, r / 2, r / 2, icon, ink, 1); Hit(id, p, V2(r, r)); GrowEnd(); Tip(id, tip);
};
float(float i) CuIn = { return OutCubic(Clamp01((ui_t - menu_t0 - 0.04 - 0.07 * i) / 0.45)); };

// --- the head

float(float right, float cy) CuPill = {
	local float w, h, x;
	w = 36 * W + LabelW("ROUND IN PROGRESS", 11 * W, 0.12); h = 30 * W; x = right - w;
	Nine(V2(x, cy - h / 2), V2(w, h), h / 2, "rr-white", Mix(C_BG, C_WIN, 0.12), 1); Nine(V2(x, cy - h / 2), V2(w, h), h / 2, "rim-white", C_WIN, 0.4);
	Disc(x + 16 * W, cy, 4 * W, C_WIN, 0.55 + 0.45 * PulseK()); Label(V2(x + 26 * W, cy - CapH(11 * W) / 2), "ROUND IN PROGRESS", 11 * W, 0.12, C_WIN);
	return x;
};
void(vector p, float w) CuHead = {
	local float x, ty, sy, by, h, n, i, id, k, c; local string s;
	x = p_x + w; ty = p_y + 26 * W; sy = ty + CapH(60 * W) + 16 * W; h = 48 * W; by = (p_y + sy + CapH(10.9 * W)) / 2 - h / 2; n = Parts(cu_maps);
	PicT(p + V2(0, W), V2(13 * W, 13 * W), "icon-lock", CuTone(), 1); Label(p + V2(20 * W, 3 * W), "CUSTOM GAME  -  INVITE ONLY", 10 * W, 0.3, CuTone()); Head(V2(p_x, ty), CuModeName(cu_mode), 60 * W, C_WHITE);
	k = p_x;
	for (i = 0; i < 4; i++) {
		if (i == 0) s = JS(cu_l, "series_format") == "bestof" ? n ? strcat("BEST OF ", ftos(n)) : "BEST OF  -  NO MAPS YET" : n ? strcat("PLAY ALL ", ftos(n)) : "PLAY ALL  -  NO MAPS YET";
		else if (i == 1) s = City(JS(cu_l, "region")); else if (i == 2) s = JF(cu_l, "antilag") ? "ANTILAG" : ""; else s = JF(cu_l, "orb") ? "ORB MODE" : "";
		if (s == "") continue;
		if (i) { Disc(k + 6 * W, sy + CapH(10.9 * W) / 2, 2 * W, C_FAINT, 1); k += 12 * W; }
		Label(V2(k, sy), s, 10.9 * W, 0.22, C_DIM); k += LabelW(s, 10.9 * W, 0.22) + 6 * W;
	}
	if (!cu_open) {
		if (JF(cu_l, "is_captain")) { x -= 200 * W; id = Do(CU_GO, "askabort", 0); Button(id, V2(x, by), V2(200 * W, h), BTN_DANGER, "ABORT ROUND"); Tip(id, "END THE ROUND AND TAKE EVERYONE BACK TO THE LOBBY"); x -= 12 * W; }
		x = CuPill(x, by + h / 2) - 12 * W;
	}
	else if (cu_mine) {
		x -= 170 * W; s = JS(cu_l, "start_blocker");
		if (s != "") { id = Do(A_NONE, "", 0); ButtonOff(id, V2(x, by), V2(170 * W, h), "PLAY", 0); Hit(id, V2(x, by), V2(170 * W, h)); Tip(id, strtoupper(s)); } else Button(Do(CU_GO, "start", 0), V2(x, by), V2(170 * W, h), BTN_PRIMARY, "PLAY");
		x -= 182 * W; id = Do(CU_GO, "askclose", 0); Button(id, V2(x, by), V2(170 * W, h), BTN_DANGER, "CLOSE LOBBY"); Tip(id, "EVERYONE IS SENT OUT AND OPEN INVITES ARE CANCELLED"); x -= 12 * W;
	}
	else { c = CuCaptain(); if (c >= 0) { s = strcat("Waiting for ", cu_nm[c], " to start the round."); TBody(); x -= TextW(s, 14 * W); TextAt(V2(x, by + h / 2 - CapH(14 * W) / 2), s, 14 * W, C_DIM); x -= 20 * W; } }
	x -= 130 * W; id = Do(CU_GO, "leave", 0); Button(id, V2(x, by), V2(130 * W, h), BTN_MUTED, "LEAVE");
	Tip(id, !cu_open ? "THE ROUND KEEPS GOING WITHOUT YOU IN THE LOBBY" : (cu_mine && cu_n > 1) ? "THE CAPTAIN ARMBAND PASSES TO SOMEONE ELSE" : "YOU CAN COME BACK ONLY IF THE CAPTAIN INVITES YOU AGAIN");
};

// --- the teams

void(vector p, vector z) CuDots = {
	local float x, y, fx, fy, t;
	t = 80 * W; fx = z_x * 0.22; fy = z_y * 0.22; Clip(p, z);
	for (y = p_y; y < p_y + z_y; y += t) for (x = p_x; x < p_x + z_x; x += t) PicT(V2(x, y), V2(t, t), "dot-tile", C_WHITE, 0.08);
	PicT(p, V2(fx, z_y), "ramp-x-r", C_BOX, 1); PicT(p + V2(z_x - fx, 0), V2(fx, z_y), "ramp-x", C_BOX, 1); PicT(p, V2(z_x, fy), "ramp-down", C_BOX, 1); PicT(p + V2(0, z_y - fy), V2(z_x, fy), "ramp", C_BOX, 1); ClipEnd();
};
void(vector p, vector z, float i, float right) CuSlot = {
	local float me, cap, cy, x, id, a, n, pw, on, ab, k; local vector tc, c; local string who;
	me = CuMe(i); cap = cu_uid[i] == JF(cu_l, "captain_id"); tc = right ? C_T2 : C_T1; cy = p_y + z_y / 2; x = p_x + 82 * W; ab = 28 * W; who = ftos(cu_uid[i]);
	Nine(p, z, 12 * W, "rr-white", C_S1, 1); WashLeft(p, z, tc, 0.14, z_x * 0.7); Nine(p, z, 12 * W, "rim-white", Mix(C_BORDER, tc, 0.35), 1);
	Face(V2(p_x + 12 * W, cy - 28 * W), 56 * W, cu_av[i], 0);
	tf = F_DISP; ttr = 0.04; TextAt(V2(x, (cap || me) ? cy - CapH(18 * W) - 4 * W : cy - CapH(18 * W) / 2), Fit(cu_nm[i], 18 * W, p_x + z_x - x - 12 * W), 18 * W, C_WHITE);
	if (cap) Label(V2(x, cy + 7 * W), "CAPTAIN", 9.6 * W, 0.2, CuTone()); else if (me) { TBody(); TextAt(V2(x, cy + 7 * W), "You", 11.2 * W, C_FAINT); }
	if (!cu_mine) return;
	id = Do(A_NONE, "", 0); Hit(id, p, z); a = DYN + act_n; n = me ? 2 : 4; on = Hot(id);
	for (k = 0; k < n; k++) on = (on || Hot(a + k));
	Do(CU_SEAT, strcat(right ? "team1|" : "team2|", who), 0); Do(CU_SEAT, strcat("bench|", who), 0); if (!me) { Do(CU_CAPT, "", cu_uid[i]); Do(CU_KICK, "", cu_uid[i]); }
	if (!on) return;
	pw = n * ab + (n - 1) * 4 * W + 8 * W; c = V2(p_x + z_x - 8 * W - pw, cy - ab / 2 - 4 * W); Drop(c, V2(pw, ab + 8 * W), 14 * W, 0.6); Nine(c, V2(pw, ab + 8 * W), 8 * W, "rr-white", C_S2, 1); c += V2(4 * W, 4 * W);
	CuAct(a, c, ab, right ? "icon-chevron-left" : "icon-chevron", right ? "MOVE TO TEAM 1" : "MOVE TO TEAM 2", C_FG2); c_x += ab + 4 * W; CuAct(a + 1, c, ab, "icon-chevron-up", "MOVE TO THE BENCH", C_FG2); if (me) return;
	c_x += ab + 4 * W; CuAct(a + 2, c, ab, "icon-star", "MAKE CAPTAIN", C_FG2); c_x += ab + 4 * W; CuAct(a + 3, c, ab, "icon-trash", "REMOVE FROM THE LOBBY", C_LOSS);
};
void(vector p, float w, float right) CuTeam = {
	local float i, n, y; local string seat; local vector z;
	seat = right ? "team2" : "team1"; y = p_y + 32 * W; z = V2(w, 80 * W); n = 0;
	Label(p + V2(4 * W, 0), right ? "TEAM 2" : "TEAM 1", 16 * W, 0.2, right ? C_T2 : C_T1); LabelR(p_x + w - 4 * W, p_y + 2 * W, strcat(ftos(CuSeated(seat)), "/", ftos(cu_size)), 12 * W, 0.3, C_FAINT);
	for (i = 0; i < cu_n; i++) if (cu_seat[i] == seat) { CuSlot(V2(p_x, y), z, i, right); y += 88 * W; n++; }
	for (; n < cu_size; n++) {
		Nine(V2(p_x, y), z, 12 * W, "rr-white", '0.0784 0.0824 0.0980', 1); Nine(V2(p_x, y), z, 12 * W, "rim-white", C_STRONG, 0.7);
		BodyIn(V2(p_x, y), z, !cu_mine ? "Open slot" : CuSeated("bench") ? "Move a player here" : "Invite someone to fill this slot", 12 * W, CENTER, C_FAINT); y += 88 * W;
	}
};
float(float x, float y, string name, string tag, vector tc, float inv, float extra) CuChip = {
	local float w, h;
	h = 34 * W; w = 14 * W + HeadW(name, 14 * W) + (tag != "" ? 8 * W + LabelW(tag, 8.8 * W, 0.2) : 0) + 12 * W + extra;
	if (!inv) Nine(V2(x, y), V2(w, h), h / 2, "rr-white", C_S2, 1); Nine(V2(x, y), V2(w, h), h / 2, "rim-white", C_BORDER, inv ? 0.8 : 1);
	THead(); TextAt(V2(x + 14 * W, y + h / 2 - CapH(14 * W) / 2), name, 14 * W, inv ? C_DIM : C_WHITE); if (tag != "") { THead(); Label(V2(x + 22 * W + TextW(name, 14 * W), y + h / 2 - CapH(8.8 * W) / 2), tag, 8.8 * W, 0.2, tc); }
	return w;
};
float(float x, float cy, float right, float uid) CuSeatBtn = {
	local float w, h, full, id; local string s; local vector c;
	s = right ? "TEAM 2" : "TEAM 1"; full = CuSeated(right ? "team2" : "team1") >= cu_size; c = full ? C_FAINT : right ? C_T2 : C_T1; h = 22 * W; w = LabelW(s, 9.6 * W, 0.12) + 16 * W; id = Do(CU_SEAT, strcat(right ? "team2|" : "team1|", ftos(uid)), 0);
	Nine(V2(x, cy - h / 2), V2(w, h), h / 2, "rim-white", full ? C_BORDER : c, (!full && Hot(id)) ? 1 : 0.6); LabelIn(V2(x, cy - h / 2), V2(w, h), s, 9.6 * W, 0.12, CENTER, c); if (!full) Hit(id, V2(x, cy - h / 2), V2(w, h));
	return w;
};
float() CuWaitH = { local float n; n = CuSeated("bench") + JLen(J(cu_l, "invites")); return n ? (36 + (1 + floor((n - 1) / 3)) * 42) * W : 0; };
void(vector p, vector z) CuWaiting = {
	local float x, y, i, a, n, v, extra, w, bx, me;
	if (z_y <= 0) return;
	Nine(p, z, 12 * W, "rim-white", C_BORDER, 0.6); CuLabel(p_x + 12 * W, p_y + 12 * W, "WAITING TO PLAY"); x = p_x + 12 * W; y = p_y + 32 * W;
	for (i = 0; i < cu_n; i++) {
		if (cu_seat[i] != "bench") continue;
		me = CuMe(i); extra = cu_mine ? 150 * W + (me ? 0 : 28 * W) : 0; if (x + 240 * W + extra > p_x + z_x && x > p_x + 12 * W) { x = p_x + 12 * W; y += 42 * W; }
		w = CuChip(x, y, cu_nm[i], cu_uid[i] == JF(cu_l, "captain_id") ? "CAPTAIN" : "", CuTone(), 0, extra);
		if (cu_mine) { bx = x + w - 8 * W - extra; bx += CuSeatBtn(bx, y + 17 * W, 0, cu_uid[i]) + 6 * W; bx += CuSeatBtn(bx, y + 17 * W, 1, cu_uid[i]) + 6 * W; if (!me) CuAct(Do(CU_KICK, "", cu_uid[i]), V2(bx, y + 5 * W), 24 * W, "icon-trash", "REMOVE FROM THE LOBBY", C_LOSS); }
		x += w + 8 * W;
	}
	a = J(cu_l, "invites"); n = JLen(a);
	for (i = 0; i < n; i++) {
		v = JAt(a, i); extra = JF(cu_l, "is_captain") ? 28 * W : 0; if (x + 200 * W > p_x + z_x && x > p_x + 12 * W) { x = p_x + 12 * W; y += 42 * W; }
		w = CuChip(x, y, JS(v, "username"), "INVITED", C_FAINT, 1, extra); if (extra) CuAct(Do(CU_REVOKE, "", JF(v, "id")), V2(x + w - 32 * W, y + 5 * W), 24 * W, "icon-trash", "CANCEL THE INVITE", C_LOSS); x += w + 8 * W;
	}
};
float() CuTeamsH = { local float w; w = CuWaitH(); return 32 * W + cu_size * 88 * W + (w ? 24 * W + w : 0); };
void(vector p, vector z) CuTeams = {
	local float iw, tw, x, y, th;
	iw = min(896 * W, z_x - 64 * W); tw = (iw - 128 * W) / 2; x = p_x + (z_x - iw) / 2; y = p_y + (z_y - CuTeamsH()) / 2; th = 32 * W + cu_size * 88 * W;
	Box(p, z, C_BOX); CuDots(p + '1 1 0', z - '2 2 0'); tf = F_DISP; ttr = 0.08; TextIn(V2(x + tw + 32 * W, y + 32 * W), V2(64 * W, th - 32 * W), "VS", 36 * W, CENTER, C_FAINT);
	CuWaiting(V2(x, y + th + 16 * W), V2(iw, CuWaitH())); CuTeam(V2(x, y), tw, 0); CuTeam(V2(x + tw + 128 * W, y), tw, 1);
};

// --- the settings, the invites

void(vector p, vector z, string what, float on, string label) CuToggle = {
	local float id; local vector b;
	id = Do(CU_FLIP, what, on); b = p + V2(12 * W, z_y / 2 - 8 * W);
	Nine(p, z, 8 * W, "rr-white", on ? Mix(C_BOX, C_WIN, 0.06) : Mix(C_BOX, C_BG, 0.3), 1); Nine(p, z, 8 * W, "rim-white", on ? C_WIN : C_BORDER, on ? 0.5 : Hot(id) ? 1 : 0.6);
	if (on) { Nine(b, V2(16 * W, 16 * W), 4 * W, "rr-white", C_WIN, 1); PicT(b + V2(3 * W, 3 * W), V2(10 * W, 10 * W), "icon-check", C_BG, 1); } else Nine(b, V2(16 * W, 16 * W), 4 * W, "rim-white", C_STRONG, 1);
	TBody(); TextAt(V2(p_x + 40 * W, p_y + z_y / 2 - CapH(14 * W) / 2), label, 14 * W, on ? C_FG : C_DIM); if (cu_mine) Hit(id, p, z);
};
float() CuSetH = { return (68 + 3 * 86 + 52 + (JF(cu_l, "antilag_available") ? 52 : 0)) * W; };
void(vector p, vector z) CuSettings = {
	local float y, iw, a, n, i, v, sel, i0; local string s, c; local vector r;
	Box(p, z, C_BOX); p += V2(24 * W, 24 * W); iw = z_x - 48 * W; r = V2(iw, 44 * W); CuTitle(p_x, p_y + 2 * W, "SETTINGS"); y = p_y + 40 * W; i0 = ui_inert; if (!cu_mine) ui_inert = 1;
	CuLabel(p_x, y, "MODE"); for (sel = 0; sel < 3 && CuModeId(sel) != cu_mode; sel++) {} Dropdown("cumode", V2(p_x, y + 22 * W), r, "1ON1|2ON2|4ON4|AIM", sel, 0); y += 66 * W; CuToggle(V2(p_x, y + 8 * W), r, "orb", JF(cu_l, "orb"), "Orb mode"); y += 72 * W;
	CuLabel(p_x, y, "SERVER"); a = J(cu_l, "servers"); n = JLen(a); s = ""; sel = 0;
	for (i = 0; i < n; i++) { v = JAt(a, i); c = City(JS(v, "region")); if (c == "") c = strtoupper(JS(v, "region")); if (!Nil(J(v, "ping"))) c = strcat(c, "  -  ", ftos(JF(v, "ping")), " MS"); if (!JF(v, "available")) c = strcat(c, "  -  OFFLINE"); else if (JF(cu_l, "antilag") && !JF(v, "antilag")) c = strcat(c, "  -  NO ANTILAG"); s = strcat(s, i ? "|" : "", strtoupper(c)); if (JS(v, "region") == JS(cu_l, "region")) sel = i; }
	if (n) Dropdown("cuserver", V2(p_x, y + 22 * W), r, s, sel, 0); y += 66 * W; if (JF(cu_l, "antilag_available")) { CuToggle(V2(p_x, y + 8 * W), r, "antilag", JF(cu_l, "antilag"), "Antilag"); y += 52 * W; } y += 20 * W;
	CuLabel(p_x, y, "SERIES"); Dropdown("cufmt", V2(p_x, y + 22 * W), r, "BEST OF  -  MOST MAPS WINS|PLAY ALL  -  EVERY MAP PLAYED", JS(cu_l, "series_format") == "bestof" ? 0 : 1, 0); ui_inert = i0;
};
void(vector p, vector z) CuInvite = {
	local float y, iw, lh, i, n, a, c, ry, cy, x, nw, h, s; local string t; local vector q;
	Box(p, z, C_BOX); q = p + V2(24 * W, 24 * W); iw = z_x - 48 * W; CuTitle(q_x, q_y + 2 * W, "INVITE PLAYERS"); Field("cufind", q + V2(0, 36 * W), V2(iw, 40 * W), "Search any player");
	if (Fld("cufind") != cu_typed) { cu_typed = Fld("cufind"); cu_typed_at = ui_t; } if (cu_typed != cu_q && ui_t - cu_typed_at > 0.25) { cu_q = cu_typed; cu_ito = 0; cu_isc = 0; }
	y = q_y + 88 * W; lh = p_y + z_y - 24 * W - y; s = Get(CuPath(strcat("/invite-candidates?q=", uri_escape(cu_q))), 15); a = J(D(s), "items"); n = JLen(a); TBody();
	if (!n) { TextAt(V2(q_x + 6 * W, y + 8 * W), !D(s) ? "Looking..." : cu_q != "" ? "No players found." : "Type a name - your friends show here first.", 12 * W, C_FAINT); cu_imax = 0; return; }
	h = 46 * W; cu_imax = max(0, n * h - 2 * W - lh); cu_ito = bound(0, cu_ito, cu_imax); cu_isc = Ease(cu_isc, cu_ito, ui_dt, 14); cu_ilist = Do(CU_LIST, "", 0); Hit(cu_ilist, V2(q_x, y), V2(iw, lh)); Clip(V2(q_x, y), V2(iw, lh)); if (cu_imax > 0) iw -= 10 * W;
	for (i = 0; i < n; i++) {
		ry = y + i * h - cu_isc; if (ry + h < y || ry > y + lh) continue;
		c = JAt(a, i); cy = ry + 22 * W; x = q_x + 48 * W; Face(V2(q_x + 6 * W, cy - 16 * W), 32 * W, JS(c, "avatar_id"), 0); if (JF(c, "online")) { Disc(q_x + 33.2 * W, cy + 11.2 * W, 6 * W, C_BOX, 1); Disc(q_x + 33.2 * W, cy + 11.2 * W, 4 * W, C_WIN, 1); }
		t = JS(c, "username"); TBody(); nw = min(TextW(t, 14 * W), q_x + iw - 100 * W - x); TextAt(V2(x, cy - CapH(14 * W) / 2), Fit(t, 14 * W, nw + 1), 14 * W, JF(c, "available") ? C_FG : C_FAINT); if (JF(c, "friend")) { TBody(); TextAt(V2(x + nw + 4 * W, cy - CapH(12 * W) / 2), " -  friend", 12 * W, C_FAINT); }
		if (JF(c, "available")) Button(Do(CU_INV, "", JF(c, "id") ? JF(c, "id") : JF(c, "user_id")), V2(q_x + iw - 84 * W, cy - 15 * W), V2(80 * W, 30 * W), BTN_MUTED, "INVITE");
		else { t = JS(c, "reason"); t = t == "member" ? "Here" : t == "in_lobby" ? "In a lobby" : t == "in_match" ? "In match" : t == "invited" ? "Invited" : ""; BodyIn(V2(q_x, ry), V2(iw - 8 * W, 44 * W), t, 12 * W, RIGHT, C_FAINT); }
	}
	ClipEnd(); if (cu_imax > 0) Nine(V2(q_x + iw + 6 * W, y + (lh - lh * lh / (lh + cu_imax)) * cu_isc / cu_imax), V2(4 * W, lh * lh / (lh + cu_imax)), 2 * W, "rr-white", C_WHITE, 0.25);
};

// --- the series: its maps in order, the pool under them

float cg_w;      // a cell's width, as CuCols left it
float(float w, float least, float gap) CuCols = { local float n; n = max(1, floor((w + gap) / (least + gap))); cg_w = (w - gap * (n - 1)) / n; return n; };
void(vector p, vector z, string map, float r, float dim) CuShot = { MapShot(p, z, map, r); if (dim) Nine(p, z, r, "rr-white", C_BLACK, dim); Nine(p + V2(1, z_y * 0.3), V2(z_x - 2, z_y * 0.7 - 1), r, "rr-shade-bottom", C_WHITE, 0.95); };
void(vector p, float w, string t, string line, vector c) CuRowHead = { CuTitle(p_x, p_y + 2 * W, t); LabelR(p_x + w, p_y + 3 * W, line, 9.9 * W, 0.2, c); };
void(vector p, vector z, float i, float bit, string what) CuWeapon = {
	local float w, cx, cy, id, no;
	no = Mod(floor(cu_bans[i] / bit), 2); w = HeadW(what, 18 * W); cx = p_x + z_x / 2; cy = p_y + z_y / 2; Head(V2(cx - w / 2, cy - CapH(18 * W) / 2), what, 18 * W, no ? C_FAINT : C_WHITE); Disc(cx + w / 2 + 3 * W, cy - CapH(18 * W) / 2 - W, 6 * W, C_BG, 1); Disc(cx + w / 2 + 3 * W, cy - CapH(18 * W) / 2 - W, 4 * W, no ? C_LOSS : C_WIN, 1);
	if (cu_mine) { id = Do(CU_BAN, ftos(bit), i); Hit(id, V2(cx - w / 2 - 8 * W, cy - 16 * W), V2(w + 16 * W, 32 * W)); Tip(id, strcat(what, no ? ": BANNED  -  PRESS TO ALLOW" : ": ALLOWED  -  PRESS TO BAN")); }
};
void(vector p, float cw, float ch, float i, float n) CuCard = {
	local vector z, q; local string m; local float id, k, can, x, on, a;
	z = V2(cw, cw * 10 / 16); m = Part(cu_maps, i); Nine(p, V2(cw, ch), 12 * W, "rr-white", C_S1, 1); CuShot(p, z, m, 12 * W, 0.15);
	k = PushA(SHADE); Head(p + V2(10 * W + 1, 8 * W + 1), ftos(i + 1), 30 * W, C_BLACK); PopA(k); Head(p + V2(10 * W, 8 * W), ftos(i + 1), 30 * W, C_WHITE); ShadowLabel(p + V2(12 * W, z_y - 10 * W - CapH(16 * W)), m, 16 * W, 0.06, cw - 24 * W - (cu_mine ? 68 * W : 0), C_WHITE, 1);
	if (cu_mode == "aim") { Fill(p + V2(8 * W, z_y), V2(cw - 16 * W, 1), C_WHITE, 0.031); CuWeapon(p + V2(cw / 6, z_y), V2(cw / 3, 52 * W), i, 16, "GL"); CuWeapon(p + V2(cw / 2, z_y), V2(cw / 3, 52 * W), i, 64, "LG"); }
	Nine(p, V2(cw, ch), 12 * W, "rim-white-thick", C_WHITE, 0.08); if (!cu_mine) return;
	id = Do(A_NONE, "", 0); Hit(id, p, z); a = DYN + act_n; Do(CU_OUT, "", i); Do(CU_MOVE, "-1", i); Do(CU_MOVE, "1", i); on = (Hot(id) || Hot(a) || Hot(a + 1) || Hot(a + 2));
	if (n > 1) {
		q = p + V2(cw - 68 * W, z_y - 34 * W); Nine(q, V2(60 * W, 26 * W), 13 * W, "rr-white", C_BG, 1);
		for (k = 0; k < 2; k++) {
			can = k ? i < n - 1 : i > 0; x = q_x + k * 30 * W; id = a + 1 + k; if (can && Hot(id)) { Clip(V2(x, q_y), V2(30 * W, 26 * W)); Nine(q, V2(60 * W, 26 * W), 13 * W, "rr-white", C_S3, 1); ClipEnd(); }
			PicC(x + 15 * W, q_y + 13 * W, 11 * W, 11 * W, k ? "icon-chevron" : "icon-chevron-left", !can ? C_FAINT : Hot(id) ? C_WHITE : C_FG2, 1); if (can) { Hit(id, V2(x, q_y), V2(30 * W, 26 * W)); Tip(id, k ? "PLAY LATER" : "PLAY EARLIER"); }
		}
		Fill(q + V2(30 * W, 6 * W), V2(1, 14 * W), C_WHITE, 0.055); Nine(q, V2(60 * W, 26 * W), 13 * W, "rim-white", C_WHITE, 0.1);
	}
	if (!on) return;
	Disc(p_x + cw - 20 * W, p_y + 20 * W, 14 * W, C_BG, 1); CrossBtn(p + V2(cw - 34 * W, 6 * W), 28 * W, a, 1); Tip(a, "TAKE OUT OF THE SERIES");
};
void(float n, float cols, float sx, float sy) CuGlide = {      // each kept by its map and which time it's listed
	local float i, j, k, nth, tx, ty, wn; local string key; local string wk[CUMAPS]; local float wx[CUMAPS], wy[CUMAPS];
	wn = cu_gn; for (i = 0; i < wn; i++) { wk[i] = cu_gk[i]; wx[i] = cu_gx[i]; wy[i] = cu_gy[i]; }
	for (i = 0; i < n; i++) {
		tx = Mod(i, cols) * sx; ty = floor(i / cols) * sy; nth = 0; key = Part(cu_maps, i); for (j = 0; j < i; j++) nth += Part(cu_maps, j) == key;
		key = strcat(key, "#", ftos(nth)); cu_gk[i] = key; cu_gx[i] = tx; cu_gy[i] = ty; for (k = 0; k < wn; k++) if (wk[k] == key) { cu_gx[i] = Ease(wx[k], tx, ui_dt, 16); cu_gy[i] = Ease(wy[k], ty, ui_dt, 16); k = wn; }
	}
	cu_gn = n;
};
float() CuPoolSlot = { return Get(strcat("/api/custom/map-options?mode=", cu_mode), 300); };
float(float cw) CuCardH = { return cw * 10 / 16 + (cu_mode == "aim" ? 52 * W : 0); };
float(float w) CuSeriesH = {
	local float iw, cols, n, items, rows, h, pn;
	iw = w - 48 * W; cols = CuCols(iw, 168 * W, 12 * W); n = Parts(cu_maps); items = n + (cu_mine && n < CUMAPS); rows = ceil(items / cols); h = 84 * W + (rows ? rows * (CuCardH(cg_w) + 12 * W) - 12 * W : 64 * W); if (!cu_mine) return h;
	pn = JLen(J(D(CuPoolSlot()), "maps")); if (!pn) return h;
	cols = CuCols(iw, 136 * W, 8 * W); return h + 68 * W + ceil(pn / cols) * (cg_w * 10 / 16 + 8 * W) - 8 * W;
};
void(vector p, vector z, string map, float n) CuTile = {
	local float id, hot, full, j, places, px, w;
	id = Do(CU_ADD, map, 0); hot = Hot(id); full = n >= CUMAPS; places = 0; for (j = 0; j < n; j++) places += Part(cu_maps, j) == map;
	Grow(id, p, z); CuShot(p, z, map, 8 * W, full ? 0.7 : places ? 0.3 : hot ? 0.2 : 0.55); px = p_x + 6 * W;
	for (j = 0; j < n; j++) { if (Part(cu_maps, j) != map) continue; w = max(20 * W, HeadW(ftos(j + 1), 9.6 * W) + 8 * W); Nine(V2(px, p_y + 6 * W), V2(w, 20 * W), 10 * W, "rr-white", C_WIN, 1); HeadIn(V2(px, p_y + 6 * W), V2(w, 20 * W), ftos(j + 1), 9.6 * W, CENTER, C_BLACK); px += w + 4 * W; }
	if (hot && !full) { Disc(p_x + z_x - 16 * W, p_y + 16 * W, 10 * W, C_BG, 1); PicC(p_x + z_x - 16 * W, p_y + 16 * W, 10 * W, 10 * W, "icon-plus", C_WHITE, 1); }
	ShadowLabel(p + V2(8 * W, z_y - 8 * W - CapH(12 * W)), map, 12 * W, 0.06, z_x - 16 * W, C_WHITE, 1); if (places) Nine(p, z, 8 * W, "rim-white-thick", C_WIN, 0.6); else if (hot && !full) Nine(p, z, 8 * W, "rim-white-thick", C_WHITE, 0.2);
	if (!full) Hit(id, p, z); GrowEnd();
};
void(vector p, vector z) CuSeries = {
	local float n, items, cols, cw, ch, y, i, a, pn, tw, th, bad; local vector q; local string s;
	Box(p, z, C_BOX); q = p + V2(24 * W, 24 * W); z_x -= 48 * W; n = Parts(cu_maps); items = n + (cu_mine && n < CUMAPS); bad = (JS(cu_l, "series_format") == "bestof" && n && !Mod(n, 2)); s = strcat(ftos(n), " / 9 MAPS");
	CuRowHead(q, z_x, "SERIES", bad ? strcat("BEST OF NEEDS AN ODD NUMBER OF MAPS  -  ", s) : s, bad ? C_LOSS : C_FAINT); y = q_y + 36 * W; cols = CuCols(z_x, 168 * W, 12 * W); cw = cg_w; ch = CuCardH(cw);
	if (!items) { Nine(V2(q_x, y), V2(z_x, 64 * W), 12 * W, "rim-white-thick", C_WHITE, 0.1); BodyIn(V2(q_x, y), V2(z_x, 64 * W), "The captain hasn't picked any maps yet.", 13 * W, CENTER, C_FAINT); return; }
	if (n < items) { a = q_x + Mod(n, cols) * (cw + 12 * W); th = y + floor(n / cols) * (ch + 12 * W); Nine(V2(a, th), V2(cw, cw * 10 / 16), 12 * W, "rim-white-thick", C_WHITE, 0.1); HeadIn(V2(a, th + cw * 5 / 16 - 20 * W), V2(cw, CapH(30 * W)), ftos(n + 1), 30 * W, CENTER, C_FAINT); LabelIn(V2(a, th + cw * 5 / 16 - 10 * W + CapH(30 * W)), V2(cw, CapH(8.8 * W)), "PICK FROM THE POOL", 8.8 * W, 0.22, CENTER, C_FAINT); }
	CuGlide(n, cols, cw + 12 * W, ch + 12 * W); for (i = n - 1; i >= 0; i--) CuCard(V2(q_x + cu_gx[i], y + cu_gy[i]), cw, ch, i, n);
	y += ceil(items / cols) * (ch + 12 * W) - 12 * W + 32 * W; a = J(D(CuPoolSlot()), "maps"); pn = JLen(a); if (!cu_mine || !pn) return;
	CuRowHead(V2(q_x, y), z_x, "MAP POOL", n >= CUMAPS ? "SERIES FULL" : "CLICK TO ADD", C_FAINT); y += 36 * W; cols = CuCols(z_x, 136 * W, 8 * W); tw = cg_w; th = tw * 10 / 16;
	for (i = 0; i < pn; i++) CuTile(V2(q_x + Mod(i, cols) * (tw + 8 * W), y + floor(i / cols) * (th + 8 * W)), V2(tw, th), json_get_string(JAt(a, i)), n);
};

void() CustomPage = {
	local float x0, x1, lw, top, y, e, o, sh, teams, left, seth, iy, ih, foot;
	x0 = 70 * W; x1 = CW - 70 * W; lw = x1 - x0 - 408 * W; top = BAR_H + 24 * W; foot = PB; Clip(V2(0, top - 10 * W), V2(CW, PB - top + 10 * W)); y = top - sc_pos;
	e = CuIn(0); o = PushA(e); CuHead(V2(x0 - 40 * W * (1 - e), y), x1 - x0); PopA(o); y += 136 * W; sh = CuSeriesH(lw); teams = max(max(288 * W, CuTeamsH() + 64 * W), foot - 24 * W - (top + 136 * W) - 24 * W - sh); left = y + teams + 24 * W + sh; seth = CuSetH(); iy = y + seth + 20 * W; ih = max(320 * W, left - iy);
	e = CuIn(1); o = PushA(e); CuTeams(V2(x0, y + 26 * W * (1 - e)), V2(lw, teams)); PopA(o); e = CuIn(3); o = PushA(e); CuSeries(V2(x0, y + teams + 24 * W + 26 * W * (1 - e)), V2(lw, sh)); PopA(o);
	if (JF(cu_l, "is_captain")) { e = CuIn(4); o = PushA(e); CuInvite(V2(x1 - 384 * W + 40 * W * (1 - e), iy), V2(384 * W, ih)); PopA(o); }
	e = CuIn(2); o = PushA(e); CuSettings(V2(x1 - 384 * W + 40 * W * (1 - e), y), V2(384 * W, seth)); PopA(o); ClipEnd(); ScrollEnd(max(left, JF(cu_l, "is_captain") ? iy + ih : y + seth) + 4 * W);
};
void(float k) CuAsk = {
	local float ab; local string s;
	ab = cu_ask == "abort"; s = ab ? "The round ends for everyone, and you're all taken back to the lobby." : "Everyone is sent out of the lobby and its open invites are cancelled.";
	DlgBtn(Do(CU_GO, "yes", 0), BTN_DANGER, ab ? "ABORT ROUND" : "CLOSE LOBBY"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "CANCEL"); DialogBegin(460 * W, ParaH(s, 14 * W, 460 * W, 21 * W), "CUSTOM GAME", ab ? "ABORT THE ROUND?" : "CLOSE THE LOBBY?", C_LOSS, k);
	Para(dg_p, s, 14 * W, dg_z_x, 21 * W, C_FG2); DialogEnd();
};

// --- what's pressed

void() CuSendMaps = {
	local string s; local float i, n;
	n = Parts(cu_maps); s = ""; for (i = 0; i < n; i++) s = strcat(s, i ? ",\"" : "\"", Part(cu_maps, i), "\"");
	CuPatch(strcat("{\"map_list\":[", s, "]}")); cu_edit = 1; cu_edit_at = ui_t;
};
void(float i, float by) CuShift = {      // map i to where `by` says: out (0), or past its neighbour
	local string s, m; local float n, j, k, b;
	n = Parts(cu_maps); s = ""; if (by && (i + by < 0 || i + by >= n)) return;
	if (by) { b = cu_bans[i]; cu_bans[i] = cu_bans[i + by]; cu_bans[i + by] = b; } else for (j = i; j < n - 1; j++) cu_bans[j] = cu_bans[j + 1];
	for (j = 0; j < n; j++) { k = j; if (!by && j == i) continue; if (by) { if (j == i) k = i + by; else if (j == i + by) k = i; } m = Part(cu_maps, k); s = strcat(s, s == "" ? "" : "|", m); }
	cu_maps = s; CuSendMaps();
};
string(string s, string k) CuWho = { return strcat("{\"user_id\":", s, k); };
float(float k, string s, float f) CustomPress = {
	local float i, n; local string a, m;
	if (k < CU_GO || k > CU_LIST) return 0;
	if (k == CU_MAKE) { if (q_state != Q_IDLE) return 1; Sound("tick"); if (cu_id) return 1; cu_want = CuTakes(ModeId(f)) ? 1 : 0; for (i = 0; i < 4; i++) if (CuModeId(i) == ModeId(f)) cu_want = i + 1; Send("POST", "/api/custom", "{\"region\":null}", "/api/custom", ""); return 1; }
	if (!cu_id) return 1;
	if (k == CU_GO) {
		if (s == "askclose") { cu_ask = "close"; OverSet("cuask"); return 1; } if (s == "askabort") { if (ui_t - cu_abort_at < 1) return 1; cu_ask = "abort"; OverSet("cuask"); return 1; }
		if (send_busy) return 1; if (s == "leave") { CuPost("/leave", "null"); Sound("back"); } if (s == "start") { CuPost("/start", "null"); Sound("confirm"); } if (s == "yes") { OverSet(""); CuPost(cu_ask == "abort" ? "/abort" : "/close", "null"); Sound("back"); } return 1;
	}
	Sound("tick");
	if (k == CU_SEAT) { a = Part(s, 0); m = Part(s, 1); CuPost("/seat", strcat(CuWho(m, ",\"seat\":\""), a, "\"}")); }
	else if (k == CU_KICK) CuPost("/kick", CuWho(ftos(f), "}")); else if (k == CU_CAPT) CuPost("/captain", CuWho(ftos(f), "}")); else if (k == CU_INV) CuPost("/invites", CuWho(ftos(f), "}"));
	else if (k == CU_REVOKE) Send("DELETE", CuPath(strcat("/invites/", ftos(f))), "null", "/api/custom", ""); else if (k == CU_FLIP) CuPatch(strcat("{\"", s, "\":", Bool(!f), "}"));
	else if (k == CU_ADD) { n = Parts(cu_maps); if (n < CUMAPS) { cu_bans[n] = 0; cu_maps = strcat(cu_maps, n ? "|" : "", s); CuSendMaps(); } }
	else if (k == CU_OUT) CuShift(f, 0); else if (k == CU_MOVE) CuShift(f, stof(s));
	else if (k == CU_BAN) {
		n = Parts(cu_maps); m = Part(cu_maps, f); i = stof(s); i = cu_bans[f] + (Mod(floor(cu_bans[f] / i), 2) ? 0 - i : i); a = ""; for (k = 0; k < n; k++) if (Part(cu_maps, k) == m) cu_bans[k] = i;
		for (k = 0; k < n; k++) { m = Part(cu_maps, k); if (strstrofs(a, strcat("\"", m, "\"")) < 0) a = strcat(a, a == "" ? "\"" : ",\"", m, "\":", ftos(cu_bans[k])); } CuPatch(strcat("{\"map_bans\":{", a, "}}")); cu_edit = 1; cu_edit_at = ui_t;
	}
	return 1;
};
float(string n) CustomOpt = {      // a dropdown's option picked
	local float v; v = Opt(n);
	if (n == "cumode") { cu_edit = 0; CuPatch(strcat("{\"mode\":\"", CuModeId(v), "\"}")); } else if (n == "cuserver") CuPatch(strcat("{\"region\":\"", JS(JAt(J(cu_l, "servers"), v), "region"), "\"}")); else if (n == "cufmt") CuPatch(strcat("{\"series_format\":\"", v ? "fixed" : "bestof", "\"}")); else return 0;
	return 1;
};
float(float d) CustomWheel = { if (!CustomUp() || cu_imax <= 0 || !Hot(cu_ilist)) return 0; cu_ito += d / 2; return 1; };
