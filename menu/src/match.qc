// A match, from found to its last map: the ready check, the vote, the draw, the way in and the room
// while it's on. After the client's match/qwl_match_{ready,lobby,reveal,room,series}.c.

float rm_open, rm_t0, rm_in, rm_k;       // the ready band: up, since when, everyone in since when, how much of it
float rm_ready_t[PLAYERS];
string spec_was; float left_t;             // your own `spectator`, the match's over it; the token taken out then
float clock_was;
float ent_t0;                            // ENTERING GAME since

string(string mode) ModeUp;
string() FoundSub = {      // what it is, under its name
	local string s; s = ss_bestof > 1 ? strcat("BEST OF ", ftos(ss_bestof)) : "ONE MAP"; if (ar_on) return strcat(ModeUp(ModeId(ss_mode)), "  -  ", s);
	if (ss_qp) return ss_mode > 1 ? "AUTO-FILLED  -  ONE MAP  -  NO POINTS" : "ONE MAP  -  NO POINTS"; return ss_mode > 1 ? strcat("SOLO  -  AUTO-FILLED  -  ", s) : s;
};
string() ArTitle; string() ArVersus;
string() MatchName = { if (ar_on) return ArTitle(); return QName(ss_mode + (ss_qp ? QP : 0)); };

void(float cx, float cy, float s, float i, float on, vector c, float t) ReadySlot = {
	local float pop, k, cs;
	if (on && !rm_ready_t[i]) rm_ready_t[i] = ui_t;
	if (!on) rm_ready_t[i] = 0;
	pop = on ? 1 - Clamp01((ui_t - rm_ready_t[i]) / 0.35) : 0;
	s = s * (1 + 0.18 * pop * pop); k = s * 0.904;
	if (!i) Avatar(V2(cx - k / 2, cy - k / 2), V2(k, k), AvatarCell(me_avatar), 0, 1);
	else PicC(cx, cy, k, k, "avatar-anon", C_WHITE, 1);
	if (pop > 0) Disc(cx, cy, s / 2, C_WHITE, 0.78 * pop * pop);
	PicC(cx, cy, s, s, "avatar-ring-thick", on ? c : C_S3, 1);
	if (on) {
		cs = s * 0.36; cx += s / 2 - cs * 0.35; cy += s / 2 - cs * 0.35;
		Disc(cx, cy, cs / 2, c, 1);
		PicC(cx, cy, cs * 0.6, cs * 0.6, "icon-check", C_WHITE, 1);
	}
};
void(float t, float in, vector c) ReadyCards = {
	local float top, x0, y, o, left, lit, i, a, last, bump, n, side, sz, gap, mid, row, cl, rw, ready;
	local vector p, z;
	o = PushA(in); x0 = CW / 2 - 23 * (1 - in);
	top = CH / 2 - (24 + CapH(48) + 34 + 190) / 2;
	Clip(band_p, band_z);
	LabelIn(V2(x0 - CW / 2, top), V2(CW, CapH(12)), MatchName(), 12, 0.35, CENTER, c);
	THead(); ttr = 0.02; TextIn(V2(x0 - CW / 2, top + 24), V2(CW, CapH(48)), ArVersus() == "" ? "MATCH FOUND" : ArVersus(), ArVersus() == "" ? 48 : 36, CENTER, C_WHITE);
	y = top + 58 + CapH(48);
	// the mode
	p = V2(x0 - 115 - 14 - 320, y); z = V2(320, 190);
	Card(p, z, C_MCARD, 1);
	ModeArt(ss_mode, p, z, p + V2(80, 0), V2(240, 190), t - 0.3, t < 0.3, 1);
	Clip(p + V2(0, 128), V2(320, 62)); Card(p, z, C_MCARD, 0.88); ClipEnd();
	Clip(band_p, band_z);
	Head(p + V2(18, 148), Fit(MatchName(), 18, 284), 18, C_WHITE);
	Label(p + V2(18, 170), FoundSub(), 9, 0.25, C_FG2);
	Head(p + V2(18, 18), QGlyph(ss_mode), 30, C_WHITE);
	// the clock
	p = V2(x0 - 115, y); z = V2(230, 190);
	Card(p, z, C_MCARD, 1);
	left = ReadyLeft(); lit = ceil(Clamp01(left / max(1, t_ready_win)) * 40); last = left <= 5;
	for (i = 0; i < 40; i++) {
		a = PI2 * i / 40 - PI2 / 4;
		Disc(x0 + 64 * cos(a), y + 85 + 64 * sin(a), 2.6, i < lit ? (last ? C_ACCENT : c) : C_S3, 1);
	}
	bump = (last ? 0.22 : 0.08) * pow(left - floor(left), 8);
	HeadIn(V2(p_x, y + 60), V2(230, 50), ftos(ceil(left)), 58 * (1 + bump), CENTER, last ? C_ACCENT : C_WHITE);
	LabelIn(V2(p_x, y + 160), V2(230, CapH(10)), q_state == Q_FOUND ? "SECONDS TO READY UP" : "WAITING FOR PLAYERS", 10, 0.3, CENTER, C_DIM);
	// the players
	p = V2(x0 + 129, y); z = V2(320, 190);
	Card(p, z, C_MCARD, 1);
	LabelIn(p + V2(0, 20), V2(320, CapH(10)), "PLAYERS READY", 10, 0.3, CENTER, C_DIM);
	n = max(2, pl_n); side = n / 2; mid = y + 93; ready = 0;
	sz = side <= 1 ? 66 : side == 2 ? 50 : 38; gap = side <= 1 ? 52 : 10;
	for (i = 0; i < n; i++) ready += pl_ready[i] != 0;
	for (i = 0; i < n; i++) {      // (you, then as many of the others as are ready: who, nobody's told)
		row = side <= 1 ? 0 : floor(i / side); cl = side <= 1 ? i : Mod(i, side); a = side <= 1 ? n : side;
		rw = a * sz + (a - 1) * gap;
		ReadySlot(p_x + (320 - rw) / 2 + cl * (sz + gap) + sz / 2, side <= 1 ? mid : mid - sz / 2 - 4 + row * (sz + 8), sz, i, i ? i <= ready - (pl_ready[0] != 0) : pl_ready[0], c, t);
	}
	if (side <= 1) HeadIn(V2(p_x, mid - 10), V2(320, 20), "VS", 16, CENTER, C_DIM);
	HeadIn(p + V2(0, 154), V2(320, CapH(18)), strcat(ftos(ready), " / ", ftos(n)), 18, CENTER, C_WHITE);
	clip_on = 0; clip_n = 0; ClipSet();
	PopA(o);
};
void(float in) ReadyButton = {
	local float o, k, w;
	local vector p, z;
	if (in <= 0) return;
	o = PushA(in); z = V2(260, 52); p = strip_p + (strip_z - z) * 0.5 - V2(23 * (1 - in), 0);
	if (q_state == Q_FOUND) {
		Button(H_DECLINE, p + V2(280, 7), V2(170, 38), ar_on ? BTN_DANGER : BTN_MUTED, ar_on ? "LEAVE LOBBY" : "DECLINE");
		Grow(H_READY, p, z);
		Card(p, z, Hot(H_READY) ? C_WHITE : C_FG, 1);
		HeadIn(p, z, "READY", 22, CENTER, C_INK);
		Hit(H_READY, p, z); GrowEnd();
	}
	else {
		Card(p, z, C_S3, 1); w = HeadW("YOU'RE READY", 18);
		PicT(p + V2((260 - w - 26) / 2, 18), V2(16, 16), "icon-check", C_WIN, 1);
		HeadIn(p + V2((260 - w - 26) / 2 + 26, 0), V2(w, 52), "YOU'RE READY", 18, LEFT, C_FG2);
		Button(H_AWAY, p + V2(280, 7), V2(170, 38), BTN_MUTED, clientstate() == 2 ? "BACK TO GAME" : "MINIMIZE");
	}
	PopA(o);
};

// (room.qc)
string lk_1, lk_2; float lk_tint;
void(float foot, float e) VetoStage;
void(float e) RouteBox; void() RouteList; void(float clear, float e) LobbyChat;
float(float dy, float e) ArControls; void(float dy, float e) ArAsks; void(float e) ArLeave;
void(float e, float left, float right) RoomControls; float() GamePhase; float() MinsLeft;
void() Overlay;                 // (people.qc)
void(string name) LockSplit; string lk_1, lk_2, lk_n;      // (tourn.qc)
vector(string slug) TourHue;

// --- the room both the vote and the game are in

float ro_by, ro_gy, ro_byb, ro_band, ro_row, ro_modew, ro_said;
float(float n) SideFace = { return n <= 1 ? 104 : n == 2 ? 92 : n == 3 ? 80 : n == 4 ? 72 : n == 5 ? 60 : n == 6 ? 52 : n == 7 ? 46 : 40; };
float(float n) SideName = { return n <= 1 ? 32 : n == 2 ? 30 : n == 3 ? 28 : n == 4 ? 26 : n == 5 ? 24 : n == 6 ? 22 : n == 7 ? 21 : 20; };
float(float n) SideGap = { return n < 5 ? 20 : n == 5 ? 14 : n == 6 ? 12 : n == 7 ? 10 : 8; };
float(float n) SideH = { return n < 1 ? 0 : n * SideFace(n) + (n - 1) * SideGap(n); };
void(vector p, vector z, float th, vector c) Rim = {        // a square's edge, th thick, its corners its own
	Nine(p, z, max(RAD, th * 3), "lb-frame-band", c, 1);
};
void(vector p, float fs, float i) VoFace;      // (voice.qc)
void(float e) VoiceBar;
void(float right, float first, float n, float e) RoomSide = {
	local float fs, ns, i, y, x, ty, tx, w, in;
	local string s;
	fs = SideFace(n); ns = SideName(n); in = fs * 0.075;
	for (i = 0; i < n; i++) {
		y = ro_gy + (ro_band - SideH(n)) / 2 + i * (fs + SideGap(n));
		x = right ? CW - 110 - fs + 40 * (1 - e) : 110 - 40 * (1 - e);
		Avatar(V2(x + in, y + in), V2(fs - 2 * in, fs - 2 * in), pl_cell[first + i], 1, 1); KitFrame(V2(x, y), fs, right + 1); if (!right) VoFace(V2(x, y), fs, first + i);
		ty = y + (fs - CapH(ns) - ((!ar_on || pl_cap[first + i]) ? ns * 0.3 + CapH(ns * 0.62) : 0)) / 2;
		tf = F_DISP; ttr = 0.03; s = Fit(pl_name[first + i], ns, 300); w = TextW(s, ns);
		tx = right ? x - 20 - w : x + fs + 20;
		TextAt(V2(tx, ty), s, ns, C_WHITE);
		ty += CapH(ns) + ns * 0.3;
		if (ar_on) { if (pl_cap[first + i]) { w = HeadW("CAPTAIN", ns * 0.62); Head(V2(right ? x - 20 - w : x + fs + 20, ty), "CAPTAIN", ns * 0.62, C_HOT); } }
		else if (pl_ranked[first + i]) {
			s = Thousands(pl_elo[first + i]); w = HeadW(s, ns * 0.62);
			tx = right ? x - 20 - w - 6 - HeadW("ELO", ns * 0.62) : x + fs + 20;
			Head(V2(tx, ty), s, ns * 0.62, TierRGB(TierOf(pl_elo[first + i])));
			Head(V2(tx + w + 6, ty), "ELO", ns * 0.62, C_FG2);
		}
		else { w = HeadW("IN PLACEMENT", ns * 0.62); Head(V2(right ? x - 20 - w : x + fs + 20, ty), "IN PLACEMENT", ns * 0.62, C_FG2); }
	}
};
// The title's frame: either side a line in from the edge, stepping at 45 degrees (its corners round) to run to the title; at the edge a tab on it
void(float by, float gap, float below, float k) RoomFrame = {
	local float f, yu, yl, s, y, y0, y1, row, w, i, j, u, v, cut, l;
	local vector c, n, p0, p1, p2, a, b, q, d1, d2;
	f = below ? -1 : 1; yu = by - f * 17; yl = by + f * 41; row = 1 / ui_px;
	for (s = -1; s <= 1; s += 2) {
		c = Mix(s < 0 ? cs_us : cs_them, C_BG, 0.45); n = Mix(C_BG, c, k);
		p0 = V2(s < 0 ? 0 : CW, yl); p1 = V2(CW / 2 + s * (gap + 174 + 58), yl); p2 = V2(CW / 2 + s * (gap + 174), yu); a = p0;
		for (i = 0; i < 2; i++) {
			d1 = p1 - p0; d2 = p2 - p1; l = sqrt(d1_x * d1_x + d1_y * d1_y); v = sqrt(d2_x * d2_x + d2_y * d2_y); cut = min(10, min(l, v) / 2);
			b = p1 - d1 * (cut / l); q = p1 + d2 * (cut / v); Line(a, b, 2, n, 1 / max(0.001, ui_alpha)); a = b;
			for (j = 1; j <= 6; j++) { u = j / 6; v = 1 - u; d1 = b * (v * v) + p1 * (2 * u * v) + q * (u * u); Line(a, d1, 2, n, 1 / max(0.001, ui_alpha)); a = d1; }
			p0 = p1; p1 = p2; p2 = V2(CW / 2 + s * (gap - 10), yu);
		}
		Line(a, p1, 2, n, 1 / max(0.001, ui_alpha));
		y0 = floor((below ? yl : yl - 9) * ui_px + 0.5) / ui_px; y1 = floor((below ? yl + 9 : yl) * ui_px + 0.5) / ui_px;
		for (y = y0; y < y1 - row / 2; y += row) { w = 94 - (below ? y - y0 : y1 - y - row); Fill(V2(s < 0 ? 0 : CW - w, y), V2(w, row), c, k); }
	}
};
float(float gap, float modefoot) RoomTop = {
	return max(BAR_H + 52, modefoot + 36 + (110 + ro_modew + 8 > CW / 2 - gap - 232 ? 17 : -41));      // (a long title's bend comes in under the mode)
};
float() RoomFoot = { return PB - 22 - QueueBoxH(1) - 14; };      // over the queue box
float(float gap, float modefoot) RoomBandMax = { return RoomFoot() - 17 - 10 - RoomTop(gap, modefoot) - 2 * (41 + 14); };      // the tallest there's room for
void(float band, float gap, float modefoot) RoomLayout = {
	local float top, room, clear, lift, now;
	top = RoomTop(gap, modefoot); room = RoomFoot() - 17 - 10 - top - band;
	clear = bound(14, room / 2 - 41, 40);
	ro_band = band; ro_by = top + max(0, room - 2 * (41 + clear)) / 2;
	ro_gy = ro_by + 41 + clear; ro_byb = ro_gy + band + clear + 41;
	now = RoomFoot() - 54 * OutCubic(off_k); lift = max(0, ro_gy + band + clear - now);      // (the queue box is lifted while there's no way to the brain)
	 ro_by -= lift; ro_gy -= lift; ro_byb -= lift;
	ro_row = RoomFoot() + 14; ro_said = ro_byb + 27 <= now;
};
// The maps' column at most as wide as fits between the sides' names
float(float first, float n) SideReach = {
	local float i, w, ns; if (n < 1) return 0; ns = SideName(n); w = 0;
	for (i = first; i < first + n; i++) { tf = F_DISP; ttr = 0.03; w = max(w, min(300, TextW(pl_name[i], ns))); w = max(w, ar_on ? HeadW("CAPTAIN", ns * 0.62) : !pl_ranked[i] ? HeadW("IN PLACEMENT", ns * 0.62) : HeadW(Thousands(pl_elo[i]), ns * 0.62) + 6 + HeadW("ELO", ns * 0.62)); }
	return 110 + SideFace(n) + 20 + w;
};
float() RoomGridW = { return min(1080, CW - 2 * (max(SideReach(0, pl_us), SideReach(pl_us, pl_n - pl_us)) + 48)); };
float(string s, float px) DigitsW = { local float i, w; w = 0; for (i = 0; i < 10; i++) w = max(w, HeadW(ftos(i), px)); return w * strlen(s); };      // figures each in the widest's room: what's beside them holds still
void(vector p, string s, float px, vector c) Digits = { local float i, w; local string d; w = DigitsW("0", px); for (i = 0; i < strlen(s); i++) { d = substring(s, i, 1); Head(V2(p_x + i * w + (w - HeadW(d, px)) / 2, p_y), d, px, c); } };
float(float gap, string s) FootGap = { return ro_said ? bound(gap, LabelW(s, 16, 0.3) / 2 + 24, max(gap, CW / 2 - 260)) : gap; };      // the lower frame's, open round what's said in it
float(float t) OutQuint;
// A tournament's name as a match's title (the fork's MatchFx_TourTitle): a strobe of its light off the screen's left edge, a blade
// of light opening into the words, white-hot and cooling, their glow breathing; then now and then a shine through them.
const float TT_STRIPS = 28;
float tt_x, tt_y, tt_cap, tt_w; vector tt_hue; string tt_s; float tt_px;
void(string n, float cells, float cols, float secs, vector p, vector z, vector c, float a) TtSheet = {      // a living sheet's cell, the next coming in over it
	local float f, k, i, r; r = ceil(cells / cols); f = Mod(ui_t / secs, 1) * cells; k = floor(f); f -= k;
	for (i = 0; i < 2; i++) { SubPic(p, z, n, V2(Mod(k, cols) / cols, floor(k / cols) / r), V2(1 / cols, 1 / r), c, a * (i ? f : 1 - f)); k = Mod(k + 1, cells); }
};
void(float top, float bot, float reach) TtStrobe = {
	local float j, sh, k; local vector p, z, pale; if (reach < 1) return;
	p = V2(0, top); z = V2(reach * 1.1, bot - top); pale = Mix(tt_hue, C_WHITE, 0.6); sh = (bot - top) / 20; ui_add = 1;
	for (j = 0; j < 20; j++) {
		k = Clamp01(min(j + 0.5, 19.5 - j) / 5); k = k * k * (3 - 2 * k); Clip(V2(0, top + j * sh), V2(reach, sh));
		TtSheet("edgelive-white-beams", 48, 8, 12, p, z, tt_hue, 0.6 * k); TtSheet("edgelive-white-shine", 70, 10, 10, p, z, pale, 0.5 * k); ClipEnd();
	}
	ui_add = 0;
};
void(float k) TtGlow = {
	local float r, d, a, rr, o; o = PushA(min(1, 0.028 * k)); ui_add = 1;
	for (r = 0; r < 5; r++) for (d = 0; d < 12; d++) {
		rr = tt_cap * (r == 0 ? 0.02 : r == 1 ? 0.045 : r == 2 ? 0.075 : r == 3 ? 0.11 : 0.16); a = (d + 0.5 * (r & 1)) * PI2 / 12;
		TextAt(V2(tt_x + rr * cos(a), tt_y + rr * sin(a)), tt_s, tt_px, tt_hue);
	}
	ui_add = 0; PopA(o);
};
void(float heat) TtFace = {
	local float j, k, sh, top, bot; sh = tt_cap / TT_STRIPS;
	for (j = 0; j < TT_STRIPS; j++) {
		k = (j + 0.5) / TT_STRIPS; top = tt_y + j * sh; bot = top + sh; if (j == 0) top -= tt_cap; if (j == TT_STRIPS - 1) bot += tt_cap;
		Clip(V2(tt_x - tt_cap, top), V2(tt_w + 2 * tt_cap, bot - top)); TextAt(V2(tt_x, tt_y), tt_s, tt_px, Mix(C_WHITE, tt_hue, (0.1 + 0.34 * k * k) * (1 - heat))); ClipEnd();
	}
};
void(float u) TtShine = {
	local float j, bw, lean, sh, cx, k; if (u <= 0 || u >= 1) return;
	bw = tt_cap * 0.7; lean = tt_cap * 0.55; sh = tt_cap / TT_STRIPS; k = sin(u * PI2 / 2); cx = tt_x - bw - lean + (tt_w + 2 * (bw + lean)) * InOutCubic(u);
	for (j = 0; j < TT_STRIPS; j++) { Clip(V2(cx + lean * (0.5 - (j + 0.5) / TT_STRIPS) - bw / 2, tt_y + j * sh), V2(bw, sh)); TextAt(V2(tt_x, tt_y), tt_s, tt_px, C_WHITE); ClipEnd(); }
	cx += lean / 2; if (cx < tt_x || cx > tt_x + tt_w) return;
	ui_add = 1; PicC(cx, tt_y, tt_cap * 2.2 * k, tt_cap * 2.2 * k, "fuse-flare", tt_hue, k); PicC(cx, tt_y, tt_cap * 0.8 * k, tt_cap * 0.8 * k, "fuse-flare", C_WHITE, k); ui_add = 0;
};
float(vector p, float big, float t) TourTitle = {      // where it ends; tt_w how wide
	local float o, e, y, u, k, heat, cy, len, hh, sl; tt_hue = TourHue(ar_slug); LockSplit(ar_tour); y = p_y; tt_x = p_x; tt_px = big; tt_cap = CapH(big);
	if (lk_n != "") { o = PushA(18 / 255 * OutQuint(Clamp01((t - 0.22) / 0.6))); THead(); TextAt(V2(p_x - big * 0.2, y - big * 0.9), lk_n, big * 3.2, tt_hue); PopA(o); }
	if (lk_1 != "") { e = OutCubic(Clamp01((t - 0.05) / 0.5)); o = PushA(e); Label(V2(p_x, y), lk_1, big * 0.3, 0.55 + 0.9 * (1 - e), tt_hue); PopA(o); y += CapH(big * 0.3) + big * 0.32; }
	THead(); tt_s = lk_2; tt_y = y; tt_w = TextW(tt_s, big); cy = y + tt_cap / 2;
	TtStrobe(cy - tt_cap * 0.65, cy + tt_cap * 0.65, (p_x + tt_w * 1.5) * OutCubic(Clamp01((t - 0.11) / 0.45)));
	u = OutCubic(Clamp01(t / 0.25)); e = OutCubic(Clamp01((t - 0.22) / 0.32)); heat = 1 - Clamp01((t - 0.22) / 0.8); k = 1 - e * e; len = tt_w * u;
	if (k > 0.01 && u > 0) {
		ui_add = 1; PicT(V2(tt_x - tt_cap * 0.3, cy - tt_cap * 0.35), V2(len + tt_cap * 0.6, tt_cap * 0.7), "glow-line", tt_hue, k); PicT(V2(tt_x, cy - tt_cap * (0.05 + 0.5 * e)), V2(len, tt_cap * (0.1 + e)), "glow-line", C_WHITE, k);
		PicC(tt_x, cy, tt_cap * 3, tt_cap * 3, "fuse-flare", tt_hue, k); PicC(tt_x + len, cy, tt_cap * 3.5, tt_cap * 3.5, "fuse-flare", tt_hue, k); PicC(tt_x + len, cy, tt_cap * 1.2, tt_cap * 1.2, "fuse-flare", C_WHITE, k); ui_add = 0;
	}
	if (e > 0) {
		sl = floor(ui_t / 4.5); u = heat > 0 ? 0 : (ui_t - sl * 4.5 - Hash(sl) * 2) / 0.9; hh = tt_cap * e;
		THead(); Clip(V2(tt_x - tt_cap, cy - hh), V2(tt_w + 2 * tt_cap, 2 * hh));
		TtGlow(0.85 + 0.15 * (0.6 * sin(ui_t * 1.3) + 0.4 * sin(ui_t * 2.9 + 1)) + 1.5 * heat + ((u > 0 && u < 1) ? 0.7 * sin(u * PI2 / 2) : 0)); TtFace(heat); TtShine(u); ClipEnd();
	}
	return y + tt_cap;
};
float(float e, float dy) RoomMode = {
	local float o, x, y;
	o = PushA(e); x = 110 - 30 * (1 - e); y = BAR_H + 16 + dy;
	THead(); ttr = 0.02;
	if (ar_on && ar_fix && ar_tour != "") { y = TourTitle(V2(x, y), 64, StateAge()) + 16; ro_modew = tt_w - 12; }
	else { TextAt(V2(x, y), Fit(MatchName(), 54, 900), 54, C_FG); ro_modew = min(900, TextW(MatchName(), 54)); y += CapH(54) + 16; }
	Label(V2(x + 3, y), FoundSub(), 14, 0.3, C_FG2); ro_modew = max(ro_modew, 3 + LabelW(FoundSub(), 14, 0.3));
	PopA(o);
	return y + CapH(14);
};
void(float e) RoomGround = { SideEdge(0, e); SideEdge(1, e); };

void(vector p, vector z, string map, vector bezel, float dim, float bright) MapCard = {
	local vector ip, iz;
	ip = p + '9.5 9.5 0'; iz = z - '19 19 0';
	Card(ip, iz, C_BOX, 1);
	MapShot(ip, iz, map, 6);
	Card(ip, iz, C_BOX, dim);
	Nine(p, z, 16, "lb-frame-dark", C_WHITE, 1);
	Nine(p, z, 16, "lb-frame-band", bezel, 1);
};
void(float id, vector p, float pick, float n, float mine, float can) VoteButton = {
	local vector z, ink;
	z = V2(52, 30); ink = mine ? C_WHITE : C_INK;
	if (can) Grow(id, p, z);
	Card(p, z, mine ? (pick ? C_WIN : C_LOSS) : !can ? C_VOFF : Hot(id) ? C_WHITE : C_VBTN, 1);
	PicT(p + V2(7, 9), V2(12, 12), pick ? "icon-chevron-up" : "icon-chevron-down", ink, 1);
	HeadIn(p + V2(22, 0), V2(26, 30), ftos(n), 14, CENTER, ink);
	if (can) { Hit(id, p, z); GrowEnd(); }
};
void(float m, vector p, vector z, float e, float open) VoteCard = {
	local float o, hk, mp, mb, bx, my, even, w, u, k;
	local vector bez, c;
	local string s;
	mp = po_mine[m] > 0; mb = po_mine[m] < 0;
	hk = open ? max(HotK(H_MAP + m), max(HotK(H_PICK + m), HotK(H_BAN + m))) : 0;
	bez = !open ? C_BEZEL : mp ? C_WHITE : mb ? C_BEZELBAN : Mix(C_BEZEL, C_BEZELHOT, hk);
	p_y += 26 * (1 - e); o = PushA(e);
	MapCard(p, z, po_map[m], bez, 0.55 - 0.43 * hk, 0);
	if (open) Hit(H_MAP + m, p, z);
	my = p_y + z_y / 2; bx = p_x + z_x - 9.5 - 12 - 110;
	HeadIn(V2(p_x + 27.5, p_y), V2(100, z_y), Fit(strtoupper(po_map[m]), 22, bx - p_x - 107), 22, LEFT, C_WHITE);
	even = min(1, max(1, ss_bestof) / max(1, po_n));
	c = po_chance[m] > even * 1.25 ? C_WIN : po_chance[m] < even * 0.75 ? C_LOSS : C_WHITE;
	s = strcat(ftos(max(0, po_pct[m])), "%"); w = HeadW(s, 26); u = Clamp01((ui_t - po_pct_t[m]) / 0.14); k = 1 + 0.3 * sin(PI2 / 2 * u);
	ScaleAt(V2(bx - 14 - w / 2, my), k);
	HeadIn(V2(bx - 14 - w, p_y), V2(w, z_y), s, 26, LEFT, c);
	GrowEnd();
	VoteButton(H_PICK + m, V2(bx, my - 15), 1, po_pick[m], mp, open && (mp || (!mb && Mine(1) < picks_max)));
	VoteButton(H_BAN + m, V2(bx + 58, my - 15), 0, po_ban[m], mb, open && (mb || (!mp && Mine(-1) < bans_max)));
	if (!open) Nine(p, z, 16, "rr-white", C_BG, 110 / 255);
	PopA(o);
};

float(float k, float n) LandAt = {
	local float at;
	if (k == n - 1) return max(n > 1 ? LandAt(k - 1, n) + 1 : 0, 2.69);
	at = 1;
	if (k > 0) at += 0.53;
	if (k > 1) at += 0.27;
	if (k > 2) at += 0.26 * (k - 2);
	return at;
};
float() JoinAt = { return LandAt(sr_n - 1, sr_n) + 2.7; };
float rv_was;
void(float u, float at, string s) Cue = { if (rv_was < at && u >= at && u - rv_was < 0.5) Sound(s); };

void(vector p, vector z, float a, float last, float sd) LandLight = {
	local float cx, cy, k, core, d, i, on, x, w, h, thin, born, life, q, off, shot, fade, u, sx, sy, sz, tt;
	cx = p_x + z_x / 2; cy = p_y + z_y / 2; k = last ? 1.6 : 1;
	core = 1 - Clamp01(a / (0.45 * k)); d = core * core; sd = sd * 97;
	ui_add = 1;
	PicC(cx, cy, z_x * 1.8 * k, z_y * 2.6, "glow-white", C_ACCENT, 0.6 * d + 0.13 * (0.85 + 0.15 * sin(ui_t * 1.3 + sd / 97 * 2.1)));
	for (i = 0; i < 5; i++) {
		on = 0.5 + 0.5 * sin(ui_t * (0.5 + 0.7 * Hash(sd + i * 31)) + 6.28 * Hash(sd + i * 29));
		x = cx + (Hash(sd + i * 37) - 0.5) * z_x * 0.8; h = CH * (0.18 + 0.14 * on); w = z_x * (0.12 + 0.15 * Hash(sd + i * 41));
		u = 0.14 * OutCubic(Clamp01((a - 0.3) / 0.6)) * (0.3 + 0.7 * on);
		PicT(V2(x - w / 2, cy - h), V2(w, h), "beam-up", C_HOT, u);
		PicT(V2(x - w / 2, cy), V2(w, h * 0.8), "beam-down", C_HOT, u);
	}
	if (a < 2) for (i = 0; i < 28 * k; i++) {
		h = Hash(sd + i * 3); thin = Hash(sd + i * 5) < 0.4; born = 0.07 * Hash(sd + i * 7);
		life = (thin ? 0.35 + 0.3 * h : 0.6 + 0.5 * h) * k; q = (a - born) / life;
		if (q < 0 || q >= 1) continue;
		off = Hash(sd + i * 11) - 0.5; x = cx + off * fabs(off) * 1.5 * z_x * k;
		w = (thin ? 5 + 9 * Hash(sd + i * 13) : 28 + 70 * Hash(sd + i * 13)) * (z_x / 300) * k;
		shot = OutCubic(Clamp01((a - born) / 0.16)); fade = (1 - q) * (1 - q);
		h = CH * (0.4 + 0.6 * Hash(sd + i * 17)) * shot;
		PicT(V2(x - w / 2, cy - h), V2(w, h), "beam-up", thin ? Mix(C_DHOT, C_WHITE, fade) : Mix(C_HOT, C_WARM, 0.4 * fade), 0.75 * fade * (thin ? 1 : 0.55));
		h = CH * (0.3 + 0.55 * Hash(sd + i * 19)) * shot;
		PicT(V2(x - w / 2, cy), V2(w, h), "beam-down", thin ? Mix(C_DHOT, C_WHITE, fade) : Mix(C_HOT, C_WARM, 0.4 * fade), 0.75 * fade * (thin ? 1 : 0.55));
	}
	if (d > 0) {
		w = z_x * 0.5 * k * (1 + 0.4 * d);
		PicC(cx, cy, w, CH * 1.24, "light-band", C_HOT, 0.8 * d);
		PicC(cx, cy, w * 0.2, CH, "light-band", C_WHITE, 0.9 * d);
	}
	if (last && a < 0.6) {
		u = OutCubic(a / 0.6);
		PicC(CW / 2, cy, CW * 1.6, CH * 1.6, "glow-white", C_HOT, 0.45 * d);
		PicC(cx, cy, z_x * 3.2 * u, z_x * 3.2 * u, "ring-soft", C_HOT, (1 - u) * (1 - u) * 0.7);
	}
	if (a < 2) for (i = 0; i < 26 * k; i++) {
		born = 0.25 * Hash(sd + i * 23); life = 0.7 + 0.7 * Hash(sd + i * 43); u = (a - born) / life; tt = a - born;
		if (u <= 0 || u >= 1) continue;
		sx = cx + (Hash(sd + i * 47) - 0.5) * z_x * 1.1 + z_x * 0.06 * sin(tt * (5 + 4 * Hash(sd + i * 53)) + 6.28 * Hash(sd + i * 59));
		sy = cy + (Hash(sd + i * 61) - 0.3) * z_y * 0.6 - tt * z_y * (0.5 + 0.9 * Hash(sd + i * 67));
		sz = (3 + 5 * Hash(sd + i * 71)) * (z_x / 300);
		PicC(sx, sy, sz * 1.4, sz * 2.2, "glow-white", u < 0.25 ? C_DHOT : C_EMBER, (1 - u) * min(1, u * 10));
	}
	ui_add = 0;
};
void(float u) Reveal = {
	local float n, k, cw, ch, x0, y, in, warm, last, e, a, o, dec, pop, fl;
	local vector p, z, s, sz;
	local string tag;
	n = sr_n;
	if (u < 0 || n < 1) return;
	in = OutCubic(Clamp01(u / 0.3)); last = LandAt(n - 1, n);
	Cue(u, 0.15, "rise"); Cue(u, 0.15, "vote_hit");
	for (k = 0; k < n - 1; k++) Cue(u, LandAt(k, n), "reveal");
	Cue(u, last - 0.14, "reveal_last");
	cw = min(CH * 0.36, (CW * 0.8 - (n - 1) * 40) / n); ch = cw * 9 / 16;
	x0 = CW / 2 - (n * cw + (n - 1) * 40) / 2; y = CH / 2 - ch / 2;
	Fill('0 0 0', V2(CW, CH), C_BG, in);
	warm = 0.42 * (u < last ? pow(Clamp01((u - 0.15) / 2.4), 1.5) : 1 - 0.45 * OutCubic(Clamp01((u - last) / 0.8)));
	ui_add = 1;
	PicC(CW / 2, CH * 0.8, CW * 1.3, CH * 1.1, "glow-white", C_DEEP, warm);
	PicC(x0 - 70 - cw * 0.3, CH / 2, cw * 0.8, CH, "light-band", C_DEEP, warm * 0.55 * (0.82 + 0.18 * sin(ui_t * 0.7)));
	PicC(CW - x0 + 70 + cw * 0.3, CH / 2, cw * 0.8, CH, "light-band", C_DEEP, warm * 0.55 * (0.82 + 0.18 * sin(ui_t * 0.93 + 2.4)));
	ui_add = 0;
	e = Arrive(u, 0, 0.3); o = PushA(e);
	HeadIn(V2(0, y - 143 - 20 * (1 - e)), V2(CW, 50), "VOTE RESULTS", 50, CENTER, C_WHITE);
	LabelIn(V2(0, y - 80 - 20 * (1 - e)), V2(CW, 16), n > 1 ? strcat("BEST OF ", ftos(n), "  -  IN PLAY ORDER") : "ONE MAP", 12, 0.3, CENTER, C_FG2);
	PopA(o);
	for (k = 0; k < n; k++) {
		p = V2(x0 + k * (cw + 40), y); z = V2(cw, ch); a = u - LandAt(k, n); e = Arrive(u, 0.15 + k * 0.06, 0.25);
		dec = (n > 1 && k == n - 1); tag = dec ? "DECIDER" : strcat("MAP ", ftos(k + 1));
		if (e <= 0) continue;
		if (a < 0) {
			o = PushA(e); sz = z * (0.92 + 0.08 * e); s = p + (z - sz) * 0.5;
			Card(s, sz, C_STRIP, 1); Nine(s, sz, 6, "rim-white-6", Mix(C_FG2, C_BG, 0.55), 1);
			LabelIn(s, sz, tag, 13, 0.32, CENTER, Mix(C_FG2, C_BG, 0.55));
			PopA(o); continue;
		}
		LandLight(p, z, a, k == n - 1, k + 1);
		pop = 1 + 0.12 * (k == n - 1 ? 1.6 : 1) * (1 - OutCubic(Clamp01(a / 0.3))); fl = 1 - OutCubic(Clamp01(a / 0.35));
		sz = z * pop; s = p + (z - sz) * 0.5;
		Card(s, sz, C_BOX, 1); MapShot(s, sz, sr_map[k], 6);
		o = PushA(0.8); RoundPic(s, sz, s + V2(0, sz_y * 0.58), V2(sz_x, sz_y * 0.42), "ramp", C_BLACK, 6); PopA(o);
		LabelIn(s + V2(0, sz_y - 30), V2(sz_x, 14), tag, 13, 0.32, CENTER, dec ? C_HOT : C_WHITE);
		if (fl > 0) Nine(s, sz, 6, "rr-white", C_WHITE, fl);
		Nine(s, sz, 6, "rim-white-6", Mix(C_WHITE, C_ACCENT, OutCubic(Clamp01(a / 0.5))), 1);
		e = Arrive(a, 0.1, 0.25); o = PushA(e);
		HeadIn(V2(p_x - 40, p_y + z_y + 18 + 8 * (1 - e)), V2(z_x + 80, CapH(30)), sr_map[k], 30, CENTER, C_WHITE);
		PopA(o);
	}
};

var float lb_heard = -1;
void(float t) Lobby = {
	local float e, foot, tw, nw, gap, cols, rows, cw, ch, gh, gy, i, left, open, o, x, y, dt, rt, u, n;
	local string say, why;
	e = Arrive(t, 0.3, 0.35); left = VoteLeft(); open = (!drawn_t0 && left > 0 && !ui_inert);
	RoomGround(e);
	foot = RoomMode(e, 0);
	n = max(pl_us, pl_n - pl_us);
	if (ar_on) { VetoStage(foot, e); ro_row = CH - 14 - 74; ArControls(0, e); ArLeave(e); } else {
	THead(); ttr = 0.02; tw = TextW("VOTE FOR YOUR MAPS", 50); nw = DigitsW("00", 50) + 18; gap = (tw + nw) / 2 + 30;
	cols = po_n > 4 ? 2 : 1; rows = max(1, ceil(po_n / cols));
	cw = min(400, (RoomGridW() - (cols - 1) * 16) / cols);
	ch = min(76, (RoomBandMax(gap, foot) - (rows - 1) * 8) / rows);
	gh = rows * ch + (rows - 1) * 8;
	RoomLayout(max(gh, SideH(n)), gap, foot); gy = ro_gy + (ro_band - gh) / 2;
	why = (alert != "" && ui_t - alert_t0 < 6) ? alert : drawn_t0 ? "" : Stalled();
	RoomFrame(ro_by - 20 * (1 - e), gap, 0, e); RoomFrame(ro_byb + 20 * (1 - e), FootGap(gap, why), 1, e);
	o = PushA(e);
	x = CW / 2 - (tw + (drawn_t0 ? 0 : nw)) / 2; y = ro_by - 17 - 20 * (1 - e) - CapH(50) / 2;
	THead(); ttr = 0.02; TextAt(V2(x, y), "VOTE FOR YOUR MAPS", 50, C_WHITE);
	i = ceil(left);
	if (!drawn_t0) {
		u = (i <= 5 && i > 0) ? 1 - Clamp01((i - left) / 0.35) : 0;      // (the last of them tick, flashing white)
		Digits(V2(x + tw + 18, y), ftos(i), 50, Mix(C_ACCENT, C_WHITE, u));
		if (i != clock_was && i <= 5 && i > 0) Sound("clock");
		clock_was = i;
		Fuse(CW / 2 - gap, ro_by - 6 - 20 * (1 - e), -1, Clamp01(left / t_vote_win));
		Fuse(CW / 2 + gap, ro_by - 6 - 20 * (1 - e), 1, Clamp01(left / t_vote_win));
	}
	say = why != "" ? why : (drawn_t0 || left <= 0) ? "THE VOTE IS CLOSED"
	    : strcat("PICKS LEFT ", ftos(picks_max - Mine(1)), "  -  BANS LEFT ", ftos(bans_max - Mine(-1)));
	if (ro_said) LabelIn(V2(0, ro_byb + 17 - 8 + 20 * (1 - e)), V2(CW, 16), say, 16, 0.3, CENTER, why != "" ? C_LOSS : C_FG2);
	RoomSide(0, 0, pl_us, e); RoomSide(1, pl_us, pl_n - pl_us, e);
	PopA(o);
	for (i = 0; i < po_n; i++)
		VoteCard(i, V2(CW / 2 - (cols * cw + (cols - 1) * 16) / 2 + floor(i / rows) * (cw + 16), gy + Mod(i, rows) * (ch + 8)), V2(cw, ch), e, open);
	}
	ro_row = CH - 14 - 74; VoiceBar(e); RouteBox(e); LobbyChat(ro_said ? ro_byb + 27 : ro_gy + ro_band, e); ArAsks(0, e);
	if (!ss_custom) {
		PhaseBand(t - 0.3, 3.1, ar_on ? "MAP VETO" : "VOTE FOR YOUR MAPS", C_PHASE); if (!drawn_t0) am_vote = ui_t;
		if (lb_heard < 0 || t < lb_heard) lb_heard = t < 0.3 ? 0 : t;      // (first seen part way in: what it has passed isn't heard)
		if (lb_heard < 0.55 && t >= 0.55) Sound("vote_hit"); if (!ar_on && lb_heard < 1.2 && t >= 1.2) Sound("voice_vote"); lb_heard = t;      // (the announcer says vote)
	}
	if (!drawn_t0) { rv_was = -1; ent_t0 = 0; RouteList(); Overlay(); return; }
	dt = ui_t - drawn_t0; rt = dt - 2.1;
	Reveal(rt); rv_was = rt;
	PhaseBand(dt, 2.4, ss_custom ? "CUSTOM GAME" : ar_on ? "MAPS SET" : "VOTE CLOSED", C_DEEP);
	if (rt >= JoinAt()) {
		if (!ent_t0) { ent_t0 = ui_t; Sound("enter"); }
		JoinBand(ui_t - ent_t0, "ENTERING GAME", Stalled());
	}
};

string() OvLine;                // (overlap.qc)
void() ReadyModal = {
	local float up, t, ec, grow, out, slim, in, btn, sh, h, o, fade, e;
	local vector c;
	up = ((q_state == Q_FOUND && StateAge() > 0.5) || ((q_state == Q_READY || q_state == Q_LOBBY) && away_id != ss_id));
	if (up && !rm_open) { rm_t0 = q_state == Q_FOUND ? ui_t : ui_t - 9; rm_in = q_state == Q_LOBBY ? q_state_t0 - 0.9 : 0; if (q_state != Q_FOUND) rm_k = 1; }
	if (q_state == Q_LOBBY && !rm_in) rm_in = ui_t;
	if (!up && rm_in) { rm_k = 0; rm_in = 0; }
	rm_open = up; rm_k = Ease(rm_k, up, ui_dt, up ? 30 : 9);
	if (rm_k < 0.01) return;
	t = ui_t - rm_t0; ec = rm_in ? ui_t - rm_in : -1; c = ModeRGB(ss_mode);
	o = PushA(rm_k);
	Hit(H_BACK, '0 0 0', V2(CW, CH));
	Fill('0 0 0', V2(CW, CH), C_BG, 0.95 * OutCubic(Clamp01(t / 0.45)));
	if (ec >= 0) Backdrop(OutCubic(Clamp01(ec / 0.45)));
	grow = OutCubic(Clamp01(t / 0.16)); out = ec >= 0 ? 1 - Clamp01(ec / 0.12) : 1; slim = ec >= 0 ? InOutCubic(Clamp01((ec - 0.1) / 0.28)) : 0;
	if (ec > 0.9) {      // the lobby, the band it came in on fading over it
		Lobby(ec - 0.9);
		fade = 1 - OutCubic(Clamp01((ec - 0.9) / 0.3));
		if (fade > 0) { e = PushA(fade); ModalBand(CH / 2 + 14, 168, 28); Entering("ENTERING LOBBY", 0); PopA(e); }
		PopA(o);
		return;
	}
	in = Arrive(t, 0.2, 0.13) * out; btn = Arrive(t, 0.32, 0.13) * out;
	sh = 84 * grow; sh += (28 - sh) * slim; h = 400 * grow; h += (140 - h) * slim; h += sh;
	if (h >= 1) {
		ModalBand(CH / 2 + sh / 2, h, sh);
		if (out > 0) { e = CW * Clamp01(ReadyLeft() / max(1, t_ready_win)); Fill(V2(CW / 2 - e / 2, strip_p_y - 4), V2(e, 4), c, out); }
		if (in > 0) ReadyCards(t, in, c);
		if (ec < 0) ReadyButton(btn);
		if (q_state == Q_READY) LabelIn(V2(0, strip_p_y + strip_z_y + 14), V2(CW, 16), Stalled(), 11, 0.3, CENTER, C_LOSS);      // (waited out, and still on)
		if (ec < 0 && btn > 0 && (q_state == Q_FOUND || Stalled() == "")) { e = PushA(btn); BodyIn(V2(0, strip_p_y + strip_z_y + 14), V2(CW, 16), OvLine(), 15, CENTER, C_GOLD); PopA(e); }      // (an official game of yours near)
		if (ec >= 0.3) { e = PushA(OutCubic(Clamp01((ec - 0.3) / 0.2))); Entering("ENTERING LOBBY", 0); PopA(e); }
	}
	PopA(o);
};

// in the match: the series so far, over the page
float fr_us, fr_them; string fr_say;
float() RoomFrags = {      // the frags on the map being played, as the feed has them (a few seconds behind): 1 if it has; not while it's warming up
	local float a, i, k, n, g, v, known;
	fr_us = 0; fr_them = 0; fr_say = ""; i = GamePhase(); if (mocked || (i && i != 3)) return 0;
	a = J(D(Get("/api/active-games", 5)), "items"); g = 0; known = 0;
	for (i = 0; i < JLen(a) && !g; i++) if (JF(JAt(a, i), "id") == ss_id) g = JAt(a, i);
	if (!g) return 0;
	fr_say = JS(g, "live_status");
	for (k = 1; k <= 2; k++) {
		a = J(g, k == 1 ? "team1" : "team2"); n = JLen(a);
		for (i = 0; i < n; i++) { v = J(JAt(a, i), "frags"); if (!v || Nil(v)) continue; known = 1; if (k == ss_team) fr_us += json_get_float(v); else fr_them += json_get_float(v); }
	}
	return known;
};
float(float x, float cy, float px, float a, float b) Figures = {      // a pair, yours first, its right end at x: its left
	local string s; local float w;
	s = strcat(ftos(a), "  -  ", ftos(b)); w = HeadW(s, px); Head(V2(x - w, cy - CapH(px) / 2), s, px, C_WHITE); return x - w;
};
void(vector p, vector z, float m, float live, float known, string clock, float e) SeriesCard = {      // a map of it: how it went, how it's going, or what's to come
	local float won, on, k, pad, o, cy, ty, x, h, fr; local vector c; local string s;
	won = m < sr_n ? sr_win[m] : 0; on = (m == live && !won); k = z_y / 72; pad = 9.5 + 18 * k; c = on ? C_WHITE : C_FG2;
	p_y += 26 * (1 - e); o = PushA(e);
	MapCard(p, z, m < sr_n ? sr_map[m] : "", won == 1 ? cs_us : won == 2 ? cs_them : on ? C_WHITE : C_BEZEL, on ? 0.12 : 0.55, 0);
	cy = p_y + z_y / 2; h = CapH(11 * k); ty = cy - (h + 7 * k + CapH(22 * k)) / 2;
	s = strcat("MAP ", ftos(m + 1)); Label(V2(p_x + pad, ty), s, 11 * k, 0.3, c);
	Head(V2(p_x + pad, ty + h + 7 * k), (m < sr_n && sr_map[m] != "") ? sr_map[m] : "NOT DRAWN YET", 22 * k, C_WHITE);
	fr = p_x + z_x - pad;
	if (on) {
		x = p_x + pad + LabelW(s, 11 * k, 0.3) + 12 * k; x += LiveBadge(V2(x, ty + h / 2 - 8 * k), 16 * k) + 10 * k;
		if (known) fr = Figures(fr, cy, 26 * k, fr_us, fr_them) - 16 * k;
		if (clock != "") LabelFit(V2(x, ty), clock, 11 * k, 0.3, fr - x, C_WHITE);
	}
	else {
		if (won && (sr_fus[m] || sr_fthem[m])) fr = Figures(fr, cy, 26 * k, sr_fus[m], sr_fthem[m]) - 16 * k;
		s = won ? (won == 1 ? "WON" : "LOST") : (!ss_fixed && max(sr_us, sr_them) > ss_bestof / 2) ? "NOT NEEDED" : (!ss_fixed && ss_bestof > 1 && m == ss_bestof - 1) ? "DECIDER" : "TO COME";
		Label(V2(fr - LabelW(s, 13 * k, 0.25), cy - CapH(13 * k) / 2), s, 13 * k, 0.25, won == 1 ? C_WIN : won ? C_LOSS : C_DIM);
		if (!won) Nine(p, z, 16, "rr-white", C_BG, 110 / 255);
	}
	PopA(o);
};
void() Room = {
	local float t, e, foot, tw, gap, n, sides, ch, gh, gy, cw, i, o, x, y, live, first, ink, ph, known;
	local string us, them, s, clock;
	t = ui_t - menu_t0;
	Backdrop(1);
	e = Arrive(t, 0, 0.35); RoomGround(e);
	foot = RoomMode(e, 60); RoomControls(Arrive(t, 0.06, 0.35), 110 + ro_modew, ArControls(60, e) - 10);
	us = ftos(sr_us); them = ftos(sr_them); ph = GamePhase(); known = RoomFrags();
	for (live = 0; live < sr_n - 1 && sr_win[live]; live++) {}      // the first not taken yet
	clock = ph == 3 ? strcat(ftos(MinsLeft()), " MIN LEFT") : ph == 1 ? "WARMUP" : ph == 2 ? "STARTING" : fr_say;
	THead(); ttr = 0.02; tw = TextW("SERIES", 50) + 26 + HeadW(us, 50) + 18 + HeadW("-", 50) + 18 + HeadW(them, 50); gap = tw / 2 + 30;
	// a long series: five of its maps, those round the one that's on
	n = bound(1, max(sr_n, ss_bestof), SERIES); first = bound(0, live - 2, max(0, n - 5)); n = min(5, n - first);
	sides = SideH(max(pl_us, pl_n - pl_us));
	ch = min(bound(72, (sides - (n - 1) * 8) / n, 116), (RoomBandMax(gap, foot) - (n - 1) * 8) / n); gh = n * ch + (n - 1) * 8;
	RoomLayout(max(gh, sides), gap, foot);
	e = Arrive(t, 0.06, 0.35); o = PushA(e);
	ink = (!lf_at && !(alert != "" && ui_t - alert_t0 < 6));
	s = lf_at ? RejoinSay() : !ink ? alert : ph == 1 ? "WARMUP  -  READY UP WHEN YOU'RE SET" : ph == 2 ? "THE MATCH IS STARTING" : strcat("MAP ", ftos(live + 1), " OF ", ftos(ss_bestof), strcat("  -  ", live < sr_n ? strtoupper(sr_map[live]) : "ON NOW"));
	RoomFrame(ro_by - 20 * (1 - e), gap, 0, e); RoomFrame(ro_byb + 20 * (1 - e), FootGap(gap, s), 1, e);
	y = ro_by - 17 - CapH(50) / 2 - 20 * (1 - e); x = CW / 2 - tw / 2;
	THead(); ttr = 0.02; TextAt(V2(x, y), "SERIES", 50, C_WHITE); x += TextW("SERIES", 50) + 26;
	Head(V2(x, y), us, 50, cs_us); x += HeadW(us, 50) + 18;
	Head(V2(x, y), "-", 50, C_DIM); x += HeadW("-", 50) + 18;
	Head(V2(x, y), them, 50, cs_them);
	RoomSide(0, 0, pl_us, e); RoomSide(1, pl_us, pl_n - pl_us, e);
	PopA(o);
	cw = min(600, RoomGridW()); gy = ro_gy + (ro_band - gh) / 2;
	for (i = 0; i < n; i++) SeriesCard(V2(CW / 2 - cw / 2, gy + i * (ch + 8)), V2(cw, ch), first + i, live, known, clock, Arrive(t, 0.06 * (2 + i), 0.35));
	if (ro_said) {
		e = Arrive(t, 0.06 * (2 + n), 0.35); o = PushA(e);
		LabelIn(V2(0, ro_byb + 9 + 20 * (1 - e)), V2(CW, 16), s, 16, 0.3, CENTER, ink ? C_FG2 : C_LOSS);
		PopA(o);
	}
	e = Arrive(t, 0.06, 0.35); VoiceBar(e); ArLeave(e); ArAsks(60, Arrive(t, 0, 0.35));
};

void(float m, float t) BoardDraw;      // (after.qc)

// The series after a map (the client's Series_Draw): each side's light growing in from its edge of the screen, the shirt's colour above,
// the pants' below, triangles flying in it (a black kit's: dark instead); then the map's winner's score going up in a blast.
float se_turn;
float(float id, float now, float secs) SeFlow = { local float at; at = now / secs + Hash(id); se_turn = id * 31 + Mod(floor(at), 97) * 131; return at - floor(at); };      // how far along its way in; a number for this time round
void(float x, float y, float w, float h, vector c, float black, float a) SeLit = { if (black) { ui_add = 0; PicC(x, y, w, h, "glow-white", C_BLACK, a * 1.3); ui_add = 1; } else PicC(x, y, w, h, "glow-white", c, a); };
void(float t, float grow, float k) SeGlow = {
	local float right, now, reach, edge, x, i, id, ph, a, y, bk, mx, big, v, way, sz, tn; local vector top, bot, c;
	right = t == 2; now = ui_t + (right ? 4.3 : 0); reach = CW * (0.34 + 0.16 * grow); edge = right ? CW : 0; x = right ? CW - reach * 0.1 : reach * 0.1; top = right ? cs_them : cs_us; bot = cs_bot[t];
	ui_add = 1;
	SeLit(edge, CH * 0.24, reach * 2.6, CH * 1.3, top, cs_tk[t], 0.75 * k); SeLit(edge, CH * 0.76, reach * 2.6, CH * 1.3, bot, cs_bk[t], 0.75 * k);
	SeLit(x, CH * (0.24 + 0.08 * sin(now * 1.1)), reach * 2, CH * 0.8, top, cs_tk[t], 0.4 * k); SeLit(x, CH * (0.76 + 0.08 * sin(now * 0.9 + 2.1)), reach * 2, CH * 0.8, bot, cs_bk[t], 0.4 * k);
	for (i = 0; i < 4; i++) {
		id = 5000 + i * 13 + right * 1000; ph = SeFlow(id, now, 5 + 3 * Hash(id + 1)); a = min(1, ph / 0.2) * (1 - ph); y = CH * ((Mod(i, 2) ? 0.54 : 0.08) + 0.38 * Hash(se_turn + 2));
		SeLit(right ? CW - reach * ph : reach * ph, y, reach, CH * (0.35 + 0.3 * Hash(se_turn + 3)), Mod(i, 2) ? bot : top, Mod(i, 2) ? cs_bk[t] : cs_tk[t], 0.3 * a * k);
	}
	if (!cs_tk[t] || !cs_bk[t]) PicT(V2(right ? CW - reach * 0.25 : 0, 0), V2(reach * 0.25, CH), right ? "edge-glare-r" : "edge-glare", Mix(cs_tk[t] ? bot : cs_bk[t] ? top : Mix(top, bot, 0.5), C_WHITE, 0.4), 0.3 * k);
	for (i = 0; i < 36; i++) {      // one in five large, outlined and slow, the rest small, bright and fast
		id = i * 7 + right * 1000; big = !Mod(i, 5); v = big ? 30 + 25 * Hash(id + 5) : 130 + 200 * Hash(id + 5); way = CW * 0.5 * (big ? 0.8 : 0.6 + 0.4 * Hash(id + 6));
		ph = SeFlow(id, ui_t, way / v); a = min(1, ph / 0.1) * pow(1 - ph, 1.3) * k; sz = big ? 34 + 24 * Hash(se_turn + 3) : 12 + 9 * Hash(se_turn + 3); tn = Hash(se_turn + 7);
		x = right ? CW - way * ph : way * ph; y = CH * (0.04 + 0.92 * Hash(se_turn + 4)); mx = Clamp01((y / CH - 0.38) / 0.24); bk = mx < 0.5 ? cs_tk[t] : cs_bk[t];
		c = bk ? C_BLACK : cs_tk[t] ? bot : cs_bk[t] ? top : Mix(top, bot, mx); if (bk) ui_add = 0;
		if (big) PicSpin(x, y, sz, "spin-tri", tn, c, (bk ? 0.8 : 0.5) * a); else PicSpin(x, y, sz * 1.322, "spin-facet", tn, bk ? c : Mix(c, C_WHITE, 0.35), 0.95 * a);
		ui_add = 1;
	}
	ui_add = 0;
};
void(float t) SeriesDraw = {
	local float e, o, i, k, x, cy, won, roll, was, u, hot, grow, right, inner, room, px, w; local vector nc; local string s;
	if (!md_up && t > 0) { md_up = 1; Sound("series_up"); }
	o = PushA(Clamp01(t / 0.4)); e = Arrive(t, 0.15, 0.32); cy = CH * 0.52; roll = Clamp01((t - 1.5) / 0.3); hot = 1 - InOutCubic(Clamp01((t - 1.5) / 0.7)); grow = Clamp01((t - 0.15) / 3.6);
	for (k = 1; k < 3; k++) SeGlow(k, grow, (0.12 + 0.88 * grow * grow * (3 - 2 * grow)) * e * (sr_win[ig_map] == k ? 1 + 0.5 * Arrive(t, 1.5, 0.7) : 1));
	LabelIn(V2(0, cy - 206), V2(CW, 30.8), strcat("MAP ", ftos(ig_map + 1), " OF ", ftos(max(1, ss_bestof)), strcat("  -  ", strtoupper(sr_map[ig_map]), sr_ff[ig_map] ? "  -  BY FORFEIT" : "")), 22, 0.35, CENTER, C_FG2);
	i = PushA(e);
	for (k = 1; k < 3; k++) {
		right = k == 2; won = sr_win[ig_map] == k; was = (right ? sr_them : sr_us) - (won ? 1 : 0); x = CW / 2 + (right ? 1 : -1) * (125 + 60 * (1 - e)); nc = was > 0 ? C_ACCENT : C_WHITE;
		s = SideNm(k); inner = HeadW(ftos(won ? was + 1 : was), 200) / 2 + 70; inner = right ? x + inner : x - inner; room = right ? CW - 40 - inner : inner - 40;
		if (room > 0) { tf = F_DISP; ttr = 0.03; w = TextW(s, 64); px = w > room ? max(25.6, 64 * room / w) : 64; KitText(V2(right ? inner : 40, cy - 120), V2(room, 240), s, px, right ? LEFT : RIGHT, k, right ? cs_them : cs_us, 0); }
		x -= 112.5;
		if (won && roll > 0) {      // rolling up: the old away above, the new up from below, white-hot
			u = OutCubic(roll); Clip(V2(x, cy - 120), V2(225, 240));
			w = PushA(1 - u); HeadIn(V2(x, cy - 120 - 220 * u), V2(225, 240), ftos(was), 200, CENTER, nc); PopA(w);
			HeadIn(V2(x, cy - 120 + 220 * (1 - u)), V2(225, 240), ftos(was + 1), 200, CENTER, Mix(C_ACCENT, C_WHITE, hot)); ClipEnd();
		}
		else HeadIn(V2(x, cy - 120), V2(225, 240), ftos(was), 200, CENTER, roll > 0 ? Mix(nc, C_BG, 0.35) : nc);
		if (won && t > 1.4) {
			PopA(i); Blast(x + 112.5, cy, t - 1.4, CH * 0.6);
			if (hot > 0) { ui_add = 1; PicC(x + 112.5, cy, 480, 400, "glow-white", right ? cs_them : cs_us, hot * 0.5); ui_add = 0; }
			PushA(e);
		}
	}
	HeadIn(V2(CW / 2 - 40, cy - 120), V2(80, 240), ":", 200, CENTER, C_DIM);
	PopA(i); PopA(o);
};
void() MdEnd = { ig_t0 = 0; if (!wt_on && !mocked) MenuShow(clientstate() != 2); };
// over the game, a map done: its board, the series as it stands, then the switch to the next
void() MapDone = {
	local float t, e, o, bo;
	t = ui_t - ig_t0;
	if (!ig_t0 || t > 55) { MdEnd(); return; }
	if (t < MD_NEXT + 0.45) {
		bo = 1 - Clamp01((t - MD_BOARD) / 0.4); if (!mocked && !wt_on && !MapUp()) CoverPic('0 0 0', V2(CW, CH), HasShot(sr_map[ig_map]) ? Shot(sr_map[ig_map]) : "mapshot/_none", 16 / 9, 0);      // (the next one loading: its shot, not a blink of black)
		Fill('0 0 0', V2(CW, CH), C_BLACK, 0.62 * OutCubic(Clamp01(t / 0.4))); if (bo < 1) Backdrop(1 - bo);
		if (bo > 0) { o = PushA(bo); BoardDraw(ig_map, t); PopA(o); }
		if (t >= MD_BOARD) SeriesDraw(t - MD_BOARD);
		if (!wt_on) {
			e = Arrive(t, 0.15, 0.32); o = PushA(e); LabelIn(V2(CW - 460, 40), '400 18 0', strcat("MAP ", ftos(ig_map + 2), " OF ", ftos(max(1, ss_bestof)), " IN"), 12, 0.3, RIGHT, C_FG2);
			HeadIn(V2(CW - 460, 62), '400 56 0', ftos(ceil(max(0, MD_NEXT - t))), 52, RIGHT, C_WHITE); PopA(o);
		}
	}
	if (t >= MD_NEXT) { if (!md_said) { md_said = 1; Sound("enter"); } JoinBand(t - MD_NEXT, "SWITCHING MAP", ""); }
};

// --- the way in and out

// The token its server's KTX lets you in by is in your userinfo while that's where you are or are headed, and between servers while the
// match is on: any other server would be told it. After the client's Server_Join, Server_Forget and Server_JoinWhenDrawn.

void() Join = {
	local string own, cmd;
	if (mocked || ss_status != "active" || ss_server == "" || ss_token == "") return;
	if (!Clean(ss_server, ".-:") || !Clean(ss_token, "._-")) { Say("The match's server can't be joined."); return; }
	join_via = (join_tries || !Clean(ss_route, ".-:")) ? "" : ss_route;      // (through a proxy the once: it may be what's in the way)
	own = cvar_string("cl_proxyaddr"); if (strstrofs(own, "\"") >= 0) own = "";
	if (!joined && left_t != ui_t) spec_was = cvar_string("spectator");
	joined = 1; joined_id = ss_id; join_sv = ss_server; join_at = ui_t; join_tries++; join_shut = 1;
	cmd = strcat("setinfo qwleague_token \"", ss_token, "\"; setinfo qwl 2; spectator 0; cl_proxyaddr \"", join_via, "\"; connect ", ss_server, strcat("; cl_proxyaddr \"", own, "\""));      // (the connect reads the proxy there and then: your own's back in the same breath)
	if (cvar("cl_portpingprobe_enable") && (join_via != "" || join_tries > 1)) cmd = strcat("cl_portpingprobe_enable 0; ", cmd, "; cl_portpingprobe_enable 1");      // (its probing connects later, the proxy gone by then)
	localcmd(strcat(cmd, "\n"));
};
void() Leave = {
	joined = 0; left_t = ui_t;
	localcmd(strcat("setinfo qwleague_token \"\"; setinfo qwl \"\"; spectator \"", Clean(spec_was, "") ? spec_was : "", "\"\n"));
};
void() JoinTick = {
	if (mocked || (joined && ui_t - join_at < 0.3)) return;      // (a connect just asked for: not run yet)
	if (OnServer()) {
		if (!joined && q_state == Q_INGAME) { joined = 1; joined_id = ss_id; join_sv = ss_server; join_via = ss_route; spec_was = ""; }      // (the menu loaded again in its game)
		if (InGame()) been_in = ss_id;
	}
	else if (joined && (clientstate() == 2 ? isdemo() || !SvIs(SvKey("servername"), join_sv, join_via) : (joined_id != ss_id || q_state < Q_LOBBY || q_state == Q_OVER))) Leave();
	if (!Off() || q_state != Q_INGAME || !joined || joined_id != ss_id || been_in == ss_id || ui_t - join_at < JOIN_RETRY) return;
	if (join_tries < JOIN_TRIES) Join(); else join_tries = JOIN_TRIES + 1;      // (given up on: Stalled says so)
};
float sr_seen, sr_seen_id;
string(string s) Strip;            // (people.qc)
void(float m) MapOver = { ig_map = m; ig_t0 = ui_t; md_said = 0; md_up = 0; MenuShow(1); };
void() GameEnd = {      // a map over, as the game tells it: who took it, and the series on or over with it, there and then
	local string s, m, n, tm, mine; local float i, j, l, w, k, p, f, us, them, pass;
	s = cvar_string("qwl_end"); if (s == ge_was) return; ge_was = s; if (s == "" || mocked || q_state != Q_INGAME || !OnServer()) return;
	l = strlen(s); i = strstrofs(s, "\\"); if (i < 0) return; m = substring(s, 0, i); k = NextOf(m); if (k < 0) return; w = i; mine = ""; us = 0; them = 0; for (p = 0; p < PLAYERS; p++) ge_fr[p] = 0;
	for (pass = 0; pass < 2; pass++) for (i = w; i < l - 1;) {      // (your team first: who isn't in the session, a bot, goes by theirs)
		j = strstrofs(s, "\\", i + 1); f = stof(substring(s, i + 1, j - i - 1)); i = j; j = strstrofs(s, "\\", i + 1); tm = substring(s, i + 1, j - i - 1); i = j; j = strstrofs(s, "\\", i + 1); if (j < 0) j = l; n = strtolower(Strip(substring(s, i + 1, j - i - 1))); i = j;
		for (p = 0; p < pl_n && strtolower(pl_name[p]) != n; p++) {}
		if (!pass) { if (!p) mine = tm; continue; }
		if (p < pl_n) ge_fr[p] = f; if (p < pl_us || (p >= pl_n && pl_n > 2 && tm != "" && tm == mine)) us += f; else them += f;
	}
	if (us == them) return;      // (level: the brain's to say)
	ge_id = ss_id; ge_map = k; ge_win = us > them ? 1 : 2; ge_us = us; ge_them = them; GeApply(); j = max(sr_n, ss_bestof); f = floor(j / 2) + 1;
	ge_over = ((!ss_fixed && (sr_us >= f || sr_them >= f)) || k + 1 >= j); if (ge_over) SetState(Q_OVER); else { in_on = 0; MapOver(k); }      // (over the way in too, were it still on)
};
void() MatchTick = {
	local float i, n;
	JoinTick();
	if (drawn_t0 > 0 && q_state == Q_LOBBY && ((ent_t0 && ui_t - ent_t0 > 1) || (!mocked && (Unseen() || ui_t - drawn_t0 > 30)))) {      // the draw shown (or not to be), its server up: in
		if (ss_server != "" && ss_token != "" && ss_status == "active") { SetState(Q_INGAME); join_tries = 0; Join(); if (Unseen()) BringToFront(); }
		else if (mocked && ui_t - ent_t0 > 6) SetState(Q_INGAME);
	}
	n = 0;
	for (i = 0; i < sr_n; i++) if (sr_win[i]) n++;
	if (sr_seen_id != ss_id) { sr_seen_id = ss_id; sr_seen = n; }
	GameEnd(); if (ge_id == ss_id && ig_t0 && ig_map == ge_map) sr_seen = max(sr_seen, ge_map + 1);
	if (n > sr_seen) {
		sr_seen = n;
		if (q_state == Q_INGAME && !in_on && OnServer() && n < max(sr_n, 2)) MapOver(n - 1);
	}
	if (ig_t0 && !mocked && !wt_on && (!OnServer() || q_state == Q_OVER)) { ig_t0 = 0; scr = SCR_PLAY; MenuShow(1); }      // its server gone under it: the switch would wait on it for ever
};
