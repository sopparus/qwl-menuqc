// THE ORB, after the client's pages/qwl_page_play_orb.c and its stage (qwl_page_play_orb_stage.c): what the
// orb of ranked 1on1 is, acted out on a baked arena through the eye it was drawn from.

const float PO_KEY = 190; const float PO_NEVER = 191; const float PO_STEP = 192; const float PO_OK = 193; const float PO_OPEN = 194;
const vector C_ORB = '0.659 0.831 1'; const vector C_GIB = '0.702 0.125 0.059';
const vector OS_CAM = '150 400 -250';
float os_t0, os_scene, os_step, os_k; vector os_o, os_f, os_r, os_u;      // the scene's clock, the scene, the step; the eye in the rect drawn
float po_never, po_wait, po_offered; string po_note;

float(vector a, vector b) Dot3 = { return a_x * b_x + a_y * b_y + a_z * b_z; };
vector(vector v) Norm3 = { return v * (1 / sqrt(Dot3(v, v))); };
vector(vector p) OP = {      // a point of the arena: its place on the canvas, z a unit's size there
	local float zc, s; local vector o;
	p = p - OS_CAM; zc = max(1, Dot3(p, os_f)); s = 820 / zc * os_k; o_x = os_o_x + 380 * os_k + Dot3(p, os_r) * s; o_y = os_o_y + 350 * os_k - Dot3(p, os_u) * s; o_z = s; return o;
};
float(float x, float z) OsFloor = { if (x >= 215 && x <= 400 && z >= 165 && z <= 320) return 90; if (x >= 20 && x <= 125 && z >= 205 && z <= 320) return 60; return 0; };
void(vector c, float rad, vector rgb, float frac, float al) OsRing = {
	local float i, n, an; local vector a, b;
	n = floor(32 * Clamp01(frac)); a = OP(c + V3(0, 0, rad)); for (i = 1; i <= n; i++) { an = 1.5708 - i * 0.19635; b = OP(c + V3(cos(an) * rad, 0, sin(an) * rad)); Line(a, b, max(1, 2 * a_z), rgb, al); a = b; }
};
void(vector at, float rad, vector rgb, float a) OsBlot = { local vector p, q; local float w; p = OP(at); q = OP(at + V3(rad, 0, 0)); w = fabs(q_x - p_x); PicT(V2(p_x - w, p_y - w * 0.4), V2(2 * w, w * 0.8), "glow-white", rgb, a); };
void(vector at, vector c, float a, string name) OsPlayer = {
	local vector b, t; local float w, o;
	if (a <= 0) return; b = OP(at); t = OP(at + '0 56 0'); w = 13 * b_z; o = PushA(a); OsBlot(at, 18, C_BLACK, 1); OsRing(at, 20, c, 1, 1); Nine(V2(b_x - w, t_y), V2(2 * w, b_y - t_y), w, "rr-white", c, 1); Nine(V2(b_x, t_y), V2(w, b_y - t_y), w / 2, "rr-white", C_BLACK, 0.35);
	Fill(V2(b_x - w * 0.55, t_y + w * 0.7), V2(w * 1.1, w * 0.32), C_WHITE, 1); Head(V2(b_x - HeadW(name, 20 * b_z) / 2, t_y - 8 * b_z - CapH(20 * b_z)), name, 20 * b_z, c); PopA(o);
};
void(vector at, float t) OsOrb = {
	local vector p, f, a, b; local float g, i, j, an, len, tick, s;
	p = OP(at); f = V3(at_x, OsFloor(at_x, at_z), at_z); tick = Mod(floor(t / 0.045), 997) * 64; g = 34 * p_z; ui_add = 1; OsBlot(f, 70, C_ORB, 0.5); ui_add = 0; OsBlot(f, 9, C_BLACK, 0.9); ui_add = 1; PicT(V2(p_x - g, p_y - g), V2(2 * g, 2 * g), "glow-white", C_ORB, 1);
	for (i = 0; i < 6; i++) { s = tick + i * 8; an = Hash(s) * 6.2832; len = (14 + Hash(s + 1) * 16) * p_z; a = p; for (j = 1; j <= 4; j++) { an += (Hash(s + 1 + j) - 0.5) * 0.9; b = V2(p_x + cos(an) * len * j / 4, p_y + sin(an) * len * j / 4); Line(a, b, max(1, 1.6 * p_z), C_ORB, 1); a = b; } }
	ui_add = 0; Disc(p_x, p_y, 6.5 * p_z * (0.9 + 0.2 * Hash(tick + 63)), C_WHITE, 1);
};
void(vector from, vector to) OsTrail = { local vector a, b, d; local float len, dash, i; a = OP(from); b = OP(to); dash = 6 * a_z; d = V2(b_x - a_x, b_y - a_y); len = sqrt(Dot3(d, d)); if (len < 1) return; for (i = 0; i < len; i += 2.4 * dash) Line(a + d * (i / len), a + d * (min(len, i + dash) / len), max(1, 2 * a_z), C_ORB, 0.5); };
void(vector at, float a) OsBeam = { local vector b, t; local float w, o; b = OP(at); t = OP(at + '0 150 0'); w = 16 * b_z; o = PushA(a); ui_add = 1; PicT(V2(b_x - w, t_y), V2(2 * w, b_y - t_y), "beam-up", C_ORB, 0.8); ui_add = 0; OsRing(at, 16 + (1 - a) * 30, C_ORB, 1, 1); PopA(o); };

// a scene's moment
vector om_me, om_opp, om_orb, om_from, om_b0, om_b1, om_at, om_drop;
float om_mea, om_oppa, om_on, om_trail, om_ba0, om_ba1, om_fuse, om_burst, om_gibs, om_feed, om_dropk;
vector(vector p) OsHand = { return p + '8 42 8'; };
void(float t, float fly, vector to) OsThrow = { local float k; local vector h; h = OsHand(om_me); k = Clamp01((t - 0.35) / fly); om_on = t > 0.35; om_orb = h + (to - h) * OutCubic(k); om_trail = k < 1; om_from = h; };
void(float t, float at, vector to) OsTele = { if (t < at) return; om_b0 = om_me; om_ba0 = 1 - Clamp01((t - at) / 0.6); om_me = to; om_mea = Clamp01((t - at) / 0.2); om_on = 0; om_b1 = to; om_ba1 = 1 - Clamp01((t - at) / 0.8); };
void(float t) OsMoment = {
	local float k, top; local vector h, o;
	om_mea = 1; om_oppa = 0; om_on = 0; om_trail = 0; om_ba0 = 0; om_ba1 = 0; om_fuse = -1; om_burst = -1; om_gibs = -1; om_feed = 0; om_dropk = -1;
	if (os_scene == 0) { om_me = '110 0 80'; os_step = t >= 1.6; OsThrow(t, 0.5, '330 150 319'); OsTele(t, 1.75, '330 90 296'); }
	else if (os_scene == 1) {
		os_step = 2; om_me = '350 90 215'; h = OsHand(om_me); om_on = (t > 0.35 && t < 1.2); om_from = h; om_trail = 1; o = '125 136 262'; om_orb = h + (o - h) * Clamp01((t - 0.35) / 0.9); if (t < 1.2) return;
		o = h + (o - h) * (0.85 / 0.9); k = Clamp01((t - 1.2) / 0.45); top = o_y - 42; OsTele(t, 1.2, V3(o_x, top - (top - 60) * k * k, o_z)); om_ba1 = 0; om_dropk = Clamp01((t - 1.2) / 0.5); om_drop = o - '0 20 0';
	}
	else if (os_scene == 2) { os_step = 3; om_me = '110 0 80'; om_opp = '322 90 296'; om_oppa = 1; OsThrow(t, 0.5, '330 150 319'); OsTele(t, 1.55, '326 90 296'); if (t >= 1.55) { om_oppa = 0; om_gibs = t - 1.55; om_at = om_opp; om_feed = Clamp01((t - 1.55) / 0.2) * (1 - Clamp01((t - 3.8) / 0.4)); } }
	else { os_step = 4; om_me = '150 0 70'; om_opp = '60 0 160'; om_oppa = 1; if (t < 2.75) OsThrow(t, 0.4, '72 34 204'); if (t > 0.75 && t < 2.75) { om_fuse = 1 - (t - 0.75) / 2; om_at = '72 0 184'; } if (t >= 2.75) { om_burst = Clamp01((t - 2.75) / 0.6); om_at = '72 34 204'; } }
};
void(float step) OrbPlay = { os_scene = step <= 1 ? 0 : min(step - 1, 3); os_t0 = ui_t - (step == 1 ? 1.5 : 0); };
void(vector p, vector z) OrbStage = {
	local float t, i, o, w, g, x, y, zz; local vector q, h;
	os_o = p; os_k = z_x / 760; os_f = Norm3('65 -330 450'); os_r = Norm3(V3(os_f_z, 0, 0 - os_f_x)); os_u = V3(os_f_y * os_r_z - os_f_z * os_r_y, os_f_z * os_r_x - os_f_x * os_r_z, os_f_x * os_r_y - os_f_y * os_r_x);
	if (ui_t - os_t0 > 4.2 || ui_t < os_t0) { os_scene = Mod(os_scene + 1, 4); os_t0 = ui_t; } t = ui_t - os_t0; OsMoment(t); Pic(p, z, "orb-stage", 1); Clip(p, z);
	i = (om_on && om_orb_z > om_me_z); if (i) { if (om_trail) OsTrail(om_from, om_orb); OsOrb(om_orb, t); } if (om_oppa && om_opp_z >= om_me_z) OsPlayer(om_opp, C_FG2, om_oppa, "THEM"); OsPlayer(om_me, C_ACCENT, om_mea, "YOU"); if (om_oppa && om_opp_z < om_me_z) OsPlayer(om_opp, C_FG2, om_oppa, "THEM"); if (om_on && !i) { if (om_trail) OsTrail(om_from, om_orb); OsOrb(om_orb, t); }
	if (om_ba0 > 0) OsBeam(om_b0, om_ba0); if (om_ba1 > 0) OsBeam(om_b1, om_ba1); if (om_fuse >= 0) OsRing(om_at, 24, C_ACCENT, om_fuse, 1); if (om_dropk >= 0) OsRing(om_drop, 14 + om_dropk * 26, C_ORB, 1, 1 - om_dropk);
	if (om_gibs >= 0) { o = PushA(1 - Clamp01((om_gibs - 1.2) / 0.4)); for (i = 0; i < 26; i++) { x = om_at_x + (Hash(i * 4) - 0.5) * 260 * om_gibs; zz = om_at_z + (Hash(i * 4 + 2) - 0.5) * 260 * om_gibs; y = max(OsFloor(x, zz), om_at_y + 30 + (120 + Hash(i * 4 + 1) * 220) * om_gibs - 350 * om_gibs * om_gibs); q = OP(V3(x, y, zz)); w = (3 + Hash(i * 4 + 3) * 4) * q_z; Fill(V2(q_x - w, q_y - w), V2(2 * w, 2 * w), C_GIB, 1); } PopA(o); }
	if (om_burst >= 0) { q = OP(om_at); g = (34 + om_burst * 110) * q_z; ui_add = 1; PicT(V2(q_x - g, q_y - g), V2(2 * g, 2 * g), "glow-white", C_WHITE, 1 - om_burst); ui_add = 0; OsRing(V3(om_at_x, 0, om_at_z - 6), 20 + om_burst * 90, C_ORB, 1, 1 - om_burst); OsPlayer(om_opp, C_FG2, 1, "THEM"); h = OP(om_opp + '0 72 0'); o = PushA(1 - om_burst * 0.6); Head(V2(h_x - HeadW("-72", 30 * h_z) / 2, h_y - om_burst * 24 * h_z), "-72", 30 * h_z, C_LOSS); PopA(o); }
	if (om_feed > 0) {
		TBody(); g = TextW("  was telefragged by  ", 14 * W); w = HeadW("THEM", 17 * W) + g + HeadW("YOU", 17 * W); x = p_x + z_x - 16 * W - w; y = p_y + 33 * W; o = PushA(om_feed); Nine(V2(x - 12 * W, y - 17 * W), V2(w + 24 * W, 34 * W), 6 * W, "rr-white", C_BLACK, 0.7);
		Head(V2(x, y - CapH(17 * W) / 2), "THEM", 17 * W, C_FG2); x += HeadW("THEM", 17 * W); TBody(); TextAt(V2(x, y - CapH(14 * W) / 2), "  was telefragged by  ", 14 * W, C_FG); Head(V2(x + g, y - CapH(17 * W) / 2), "YOU", 17 * W, C_ACCENT); PopA(o);
	}
	ClipEnd();
};

// --- its dialog

float(vector p, float h, string key) KeyCap = {      // p: its left, its middle
	local float w; w = max(h, LabelW(key, h * 0.4, 0.1) + 0.6 * h); p_y -= h / 2;
	Nine(p + V2(0, h * 0.1), V2(w, h), h / 4, "rr-white", '0.02 0.02 0.03', 0.9); Nine(p, V2(w, h), h / 4, "rr-white", C_BORDER, 1); Nine(p, V2(w, h), h / 4, "rim-white", C_WHITE, 0.16); LabelIn(p, V2(w, h), key, h * 0.4, 0.1, CENTER, C_WHITE); return w;
};
float(string cmd) KeyFor = { local string s; local float k; s = findkeysforcommand(cmd, 0); tokenize(s); k = stof(argv(0)); return s == "" ? -1 : k; };      // the first key a command's on, -1 none
void(vector p, float d, float on) Check = { if (on) { Nine(p, V2(d, d), RAD, "rr-accent", C_WHITE, 1); PicC(p_x + d / 2, p_y + d / 2, d * 0.62, d * 0.62, "icon-check", C_WHITE, 1); } else { Nine(p, V2(d, d), RAD, "rr-surface-3", C_WHITE, 1); Nine(p, V2(d, d), RAD, "rim-white", C_WHITE, 0.25); } };
string po_name = "THROW|TELEPORT|MID-FLIGHT|TELEFRAG|BURST";
string po_line = "Straight, through players. It sticks to the map.|Press again and you're there. Up a level in one move.|Don't wait for it to land: jump the gap.|Land where they stand and they're gone.|Left stuck 2.5 seconds, it goes off: up to 100 damage.";
void(float k) OrbBox = {
	local float w, sh, h, x, y, cx, cw, i, id, lit, key, tx; local vector p, z, c; local string s;
	w = 1180 * W; sh = 600 * W * 700 / 760; h = sh + (18 * 3 + 78 + 84 + 44) * W; k = OutCubic(k); i = PushA(k); Fill('0 0 0', V2(CW, CH), '0.0157 0.0157 0.0235', 0.8235); id = Do(PO_OK, "", 0); Hit(id, '0 0 0', V2(CW, CH)); z = V2(w, h + 60 * W); p = V2((CW - w) / 2, (CH - z_y) / 2 + 16 * W * (1 - k));
	Drop(p, z, 40 * W, 0.9); Nine(p, z, 14 * W, "rr-white", C_S1, 1); Clip(p + '3 3 0', z - '6 6 0'); PicT(p - V2(160 * W, 200 * W), V2(520 * W, 400 * W), "glow-white", C_ACCENT, 0.12); ClipEnd(); Hit(Do(A_NONE, "", 0), p, z); dg_in = i;
	x = p_x + 30 * W; y = p_y + 30 * W; w -= 60 * W; OrbStage(V2(x, y), V2(600 * W, sh)); cx = x + 636 * W; cw = w - 636 * W; tx = y + 6 * W;
	Label(V2(cx, tx), "NEW THIS SEASON  -  RANKED 1ON1", 11 * W, 0.32, C_ACCENT); tx += CapH(11 * W) + 16 * W; Head(V2(cx, tx), "THE ORB", 64 * W, C_WHITE); tx += CapH(64 * W) + 20 * W; TBody(); TextAt(V2(cx, tx), "Throw the Orb, then press again to teleport to it.", 16 * W, C_FG2); tx += CapH(16 * W) + 28 * W;
	for (i = 0; i < 5; i++) { id = Do(PO_STEP, "", i); lit = i == os_step; c = V2(cx, tx + i * 64 * W); Box(c, V2(cw, 58 * W), lit ? C_DEEP : Hot(id) ? C_BOXHOT : C_BOX); Head(c + V2(16 * W, 29 * W - CapH(15 * W) / 2), Two(i + 1), 15 * W, lit ? C_ACCENT : C_DIM); Head(c + V2(56 * W, 29 * W - (CapH(18 * W) + 9 * W + CapH(13 * W)) / 2), Part(po_name, i), 18 * W, C_WHITE); TBody(); TextAt(c + V2(56 * W, 30 * W + (CapH(18 * W) + 9 * W - CapH(13 * W)) / 2), Fit(Part(po_line, i), 13 * W, cw - 72 * W), 13 * W, C_FG2); Hit(id, c, V2(cw, 58 * W)); }
	y += sh + 18 * W; cw = (w - 20 * W) / 3; for (i = 0; i < 3; i++) { c = V2(x + i * (cw + 10 * W), y); Box(c, V2(cw, 78 * W), C_BOX); Head(c + V2(18 * W, 18 * W), Part("8 S|900 U/S|2.5 S", i), 28 * W, C_WHITE); Label(c + V2(18 * W, 60 * W - CapH(10 * W)), Part("COOLDOWN|FLIGHT SPEED|TO TELEPORT ONCE STUCK", i), 10 * W, 0.24, C_DIM); }
	y += 96 * W; Box(V2(x, y), V2(w, 84 * W), C_BOX); key = KeyFor("cmd orb"); s = po_wait ? "?" : key >= 0 ? strtoupper(keynumtostring(key)) : "UNBOUND"; tx = x + 40 * W + KeyCap(V2(x + 20 * W, y + 42 * W), 44 * W, s); cx = y + (84 * W - CapH(17 * W) - 12 * W - CapH(13 * W)) / 2;
	Head(V2(tx, cx), po_wait ? "PRESS THE KEY YOU WANT" : key >= 0 ? "YOUR ORB KEY" : "YOUR ORB HAS NO KEY YET", 17 * W, C_WHITE); cx += CapH(17 * W) + 12 * W; TBody();
	if (po_note != "") TextAt(V2(tx, cx), po_note, 13 * W, C_HOT); else { TextAt(V2(tx, cx), "Console: ", 13 * W, C_DIM); tx += TextW("Console: ", 13 * W); TextAt(V2(tx, cx), "bind e \"cmd orb\"", 13 * W, C_FG); tx += TextW("bind e \"cmd orb\"", 13 * W); TextAt(V2(tx, cx), "   or Settings > Set up your Quake > Controls", 13 * W, C_DIM); }
	id = Do(PO_KEY, "", 0); Button(id, V2(x + w - 190 * W, y + 20 * W), V2(170 * W, 44 * W), po_wait ? BTN_PRIMARY : BTN_MUTED, po_wait ? "PRESS A KEY" : "CHANGE KEY"); if (po_wait) Tip(id, "Press a key, or a mouse button here. ESC: never mind.");
	y += 102 * W; id = Do(PO_NEVER, "", 0); Check(V2(x, y + 12 * W), 20 * W, po_never); TBody(); TextAt(V2(x + 32 * W, y + 22 * W - CapH(14 * W) / 2), "Don't show this again", 14 * W, po_never ? C_WHITE : C_FG2); Hit(id, V2(x - 6 * W, y), V2(44 * W + TextW("Don't show this again", 14 * W), 44 * W)); Button(Do(PO_OK, "", 0), V2(x + w - 170 * W, y), V2(170 * W, 44 * W), BTN_PRIMARY, "GOT IT"); PopA(dg_in);
};
void() OrbOpen = { po_never = 0; po_wait = 0; po_note = ""; OrbPlay(0); OverSet("orb"); Sound("confirm"); };
void() OrbClose = { if (po_never) { cvar_set("qwl_orb_intro", "hidden"); CfgCmd("cfg_save"); } po_wait = 0; OverSet(""); Sound("back"); };
void(float k) OrbBind = {
	local string was; local float old;
	was = getkeybind(k, 0, 0); old = KeyFor("cmd orb"); po_wait = 0; po_note = ""; if (was != "" && was != "cmd orb") po_note = strcat(strtoupper(keynumtostring(k)), " was \"", was, "\": now it's the orb."); if (old >= 0 && old != k) setkeybind(old, "", 0, 0); setkeybind(k, "cmd orb", 0, 0); CfgCmd("cfg_save"); Sound("tick");
};
float(float k, string s, float f) OrbPress = {
	if (k < PO_KEY || k > PO_OPEN) return 0;
	if (k != PO_KEY) po_wait = 0;
	if (k == PO_KEY) { po_wait = !po_wait; Sound("tick"); } else if (k == PO_NEVER) { po_never = !po_never; Sound("tick"); } else if (k == PO_STEP) { OrbPlay(f); Sound("tick"); } else if (k == PO_OK) OrbClose(); else OrbOpen(); return 1;
};
float(float key) OrbKey = {      // up, it has the keys
	if (po_wait) { if (key == 27) po_wait = 0; else if (key != K_MOUSE1) OrbBind(key); return 1; }
	if (key == 27 || key == 13 || key == 172 || key == 32) { OrbClose(); return 1; } return 0;
};
