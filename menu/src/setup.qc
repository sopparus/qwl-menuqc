// setup.qc -- SET UP YOUR QUAKE: what its tabs share, the glyph picker and PLAYER

const float SU_SW = 223;        // a setting turned on / off (s), f: 1 the first way round
const float SU_VAL = 224;       // a setting (s "name|value")
const float SU_FLD = 225;       // a field, typed in
const float SU_DRAG = 226;      // something dragged
const float SU_GLY = 227;       // the glyph picker's
const float SU_SIDE = 228;      // PLAYER's cards
const float SU_CTL = 229;       // CONTROLS'
const float SU_LOOK = 230;      // the preview's
const float SU_CFG = 231;       // CONFIGS'
const float SU_SAVE = 232;

string su_cvs = "name team topcolor bottomcolor skin r_teamskincolor r_enemyskincolor r_skincolormode teamskin enemyskin teamtopcolor teambottomcolor enemytopcolor enemybottomcolor r_fullbrightSkins sensitivity m_pitch cl_weaponhide cl_weaponhide_axe in_raw fov r_drawviewmodel crosshair crosshairimage crosshairsize crosshairscale crosshaircolor gl_picmip gl_miptexLevel gl_texturemode r_drawflat r_drawflat_mode r_wallcolor r_floorcolor r_fastsky r_skycolor r_fastturb r_watercolor r_lavacolor gl_gamma gl_contrast r_explosionType r_explosionLight r_explosionLightColor r_rocketTrail r_rocketLight r_rocketLightColor r_grenadeTrail gl_flashblend r_powerupGlow cl_muzzleflash r_lightflicker gl_polyblend v_damagecshift v_quadcshift v_pentcshift v_ringcshift v_suitcshift v_contentblend cl_bonusflash cl_fakeshaft r_telesplash";
const float SU_CVS = 72;
const float SU_KEYS = 272;      // the keys that can be bound: 1-255, then the mouse's
float su_cvn, su_live, su_n, su_at, su_dirty, su_leave, su_said_at, su_in_t;
string su_cv[SU_CVS], su_was[SU_CVS], su_bw[SU_KEYS], su_b[SU_KEYS], su_said, su_loaded;
float su_drag; vector su_dp, su_dz;      // what's dragged, and where it is
float su_fi; string su_fv;               // the field typed in: which, whose setting
float su_wait, su_warg;                  // a key waited for: what for

float(float i) SuKey = { return i < 256 ? i : 256 + i; };
string(float k) KeyName = { return strtoupper(keynumtostring(k)); };
void() SuKeys = { local float i; for (i = 1; i < SU_KEYS; i++) su_b[i] = getkeybind(SuKey(i)); };
void() SuCount = {      // what differs from the config
	local float i;
	SuKeys(); su_n = 0; su_at = ui_t; su_dirty = 0;
	for (i = 0; i < su_cvn; i++) if (cvar_string(su_cv[i]) != su_was[i]) su_n++;
	for (i = 1; i < SU_KEYS; i++) if (su_b[i] != su_bw[i]) su_n++;
};
void() SuFound = {
	local float i;
	su_cvn = tokenize(su_cvs); for (i = 0; i < su_cvn; i++) su_cv[i] = argv(i);
	for (i = 0; i < su_cvn; i++) su_was[i] = cvar_string(su_cv[i]);
	SuKeys(); for (i = 1; i < SU_KEYS; i++) su_bw[i] = su_b[i];
	su_live = 1; su_n = 0; su_dirty = 0; su_at = ui_t;
};
void(string n, string v) SuSet = { if (cvar_string(n) != v) { CvarPut(n, v); su_dirty = 1; } };
void(float k, string cmd) SuBind = { setkeybind(k, cmd); su_dirty = 1; };
float su_more;
float(string cmd) SuKeyFor = {      // the first key bound to it, -1 none; su_more: how many others are
	local float i, k; k = -1; su_more = -1;
	for (i = 1; i < SU_KEYS; i++) if (su_b[i] == cmd) { if (k < 0) k = SuKey(i); su_more++; }
	return k;
};
string(string s, float i) Word = { tokenize(s); return argv(i); };
vector(string s) RGBOf = { local vector v; tokenize(s); v_x = stof(argv(0)) / 255; v_y = stof(argv(1)) / 255; v_z = stof(argv(2)) / 255; return v; };
string(vector v) RGBStr = { return strcat(Num(v_x * 255), " ", Num(v_y * 255), strcat(" ", Num(v_z * 255))); };
vector(vector h) HSV = {      // hue, saturation, value (0-1)
	local float i, f, p, q, t; i = floor(h_x * 6); f = h_x * 6 - i; p = h_z * (1 - h_y); q = h_z * (1 - f * h_y); t = h_z * (1 - (1 - f) * h_y); i = Mod(i, 6);
	if (i == 0) return V3(h_z, t, p); if (i == 1) return V3(q, h_z, p); if (i == 2) return V3(p, h_z, t); if (i == 3) return V3(p, q, h_z); if (i == 4) return V3(t, p, h_z); return V3(h_z, p, q);
};
vector(vector c) ToHSV = {
	local float a, b, d; local vector h; a = max(c_x, max(c_y, c_z)); b = min(c_x, min(c_y, c_z)); d = a - b; h_z = a; h_y = a > 0 ? d / a : 0; h_x = 0;
	if (d > 0) { h_x = a == c_x ? (c_y - c_z) / d : a == c_y ? 2 + (c_z - c_x) / d : 4 + (c_x - c_y) / d; h_x = Mod(h_x / 6, 1); }
	return h;
};
float(vector p, float h, float w, string s) QText = {      // in the player's own charset
	local float i, n, x, k; local vector q; n = strlen(s); x = 0; k = ui_px / ui_v;
	for (i = 0; i < n && x + h <= w + 0.01; i++) { q = SP(p + V2(x, 0)); q_x = floor(q_x * k + 0.5) / k; q_y = floor(q_y * k + 0.5) / k; drawcharacter(q, str2chr(s, i), SZ(V2(h, h)), C_WHITE, ui_alpha, 0); x += h; }
	return x;
};

// --- the small pieces

void(vector p, string s) SuLab = { Label(p, s, 9, 0.2, C_FG2); };
void(vector p, vector z, float id, string label, float on) SuSwitch = {
	Nine(p, z, 8, Hot(id) ? "rr-surface-3" : "rr-surface", C_WHITE, 1); LabelIn(p + '14 0 0', z, label, 9, 0.2, LEFT, C_FG2);
	Nine(p + V2(z_x - 60, (z_y - 20) / 2), '48 20 0', 10, on ? "rr-accent" : "rr-button-dark-hot", C_WHITE, 1); Disc(p_x + z_x - (on ? 22 : 50), p_y + z_y / 2, 7, C_WHITE, 1); Hit(id, p, z);
};
void(vector p, vector z, float id, string label, float on) SuChip = {
	local float px, tr; px = 9; tr = 0.2; if (LabelW(label, 9, 0.2) > z_x - 8) { tr = 0.04; if (LabelW(label, 9, 0.04) > z_x - 8) px = 7; }
	Nine(p, z, 8, on ? "rr-accent" : Hot(id) ? "rr-surface-3" : "rr-surface", C_WHITE, 1); LabelIn(p, z, label, px, tr, CENTER, on ? C_WHITE : C_FG2); Hit(id, p, z);
};
float(float which, vector p, vector z) SuDrag = {      // what can be dragged: true while it is
	Hit(Do(SU_DRAG, "", which), p, z); if (su_drag == which) { su_dp = p; su_dz = z; return 1; } return 0;
};
float() DragU = { return Clamp01((ui_mouse_x / ui_v - su_dp_x) / su_dz_x); };
float() DragV = { return Clamp01((ui_mouse_y / ui_v - su_dp_y) / su_dz_y); };
void(vector p, vector z, float which, string shown) SuField = {
	local float id;
	if (su_fi == which && fld_on == "su") { if (which < 10) fld_nine = "rr-surface"; Field("su", p, z, ""); return; }
	id = Do(SU_FLD, shown, which); Nine(p, z, RAD, which > 9 ? "rr-surface-2" : "rr-surface", C_WHITE, 1); BodyIn(p + '14 0 0', z, shown, 14, LEFT, C_FG); Hit(id, p, z);
};
vector(float which, vector p, vector z, vector hue, vector h) Picker3 = {      // a square of saturation and value, the hue's bar at hue, z_x by 12: the colour as picked now
	local float i, j, cw, ch; local float o;
	cw = z_x / 24; ch = z_y / 12;
	for (j = 0; j < 12; j++) for (i = 0; i < 24; i++) Fill(p + V2(i * cw, j * ch), V2(i < 23 ? cw + 1 : cw, j < 11 ? ch + 1 : ch), HSV(V3(h_x, i / 23, 1 - j / 11)), 1);
	Disc(p_x + h_y * z_x, p_y + (1 - h_z) * z_y, 6, C_WHITE, 1); Disc(p_x + h_y * z_x, p_y + (1 - h_z) * z_y, 4, HSV(h), 1); cw = z_x / 36;
	for (i = 0; i < 36; i++) Fill(hue + V2(i * cw, 0), V2(i < 35 ? cw + 1 : cw, 12), HSV(V3(i / 36, 1, 1)), 1); Fill(hue + V2(h_x * z_x - 1.5, -3), '3 18 0', C_WHITE, 1);
	if (SuDrag(which, p, z)) { h_y = DragU(); h_z = 1 - DragV(); } if (SuDrag(which + 1, hue, V2(z_x, 12))) h_x = DragU() * 0.999;
	return h;
};
void(vector p, vector z, float pos, float mx) SuBar = { Thumb(p + V2(z_x + 8, 0), V2(4, z_y), pos, mx); };
float su_wh, su_whs[8], su_whp[8];      // lists of their own, scrolled by the wheel over them
void(float i, vector p, vector z, float mx) SuWheel = {
	local float x, y; x = ui_mouse_x / ui_v; y = ui_mouse_y / ui_v; su_whs[i] = bound(0, su_whs[i], max(0, mx)); su_whp[i] = Ease(su_whp[i], su_whs[i], ui_dt, 14);
	if (mx > 0 && x >= p_x && y >= p_y && x < p_x + z_x + 14 && y < p_y + z_y) su_wh = i + 1;
};

// --- a model of the game's in a box: side on, its middle in the box's

entity su_e; float m3_skin, m3_add;      // the model in this skin; added as light
void(vector p, vector z, string m, float hgt, float yaw, float pitch, float fr, vector at, vector rgb, float cmap, float a) Model3 = {
	local vector q, s; local float d, f, i;
	if (!su_e) su_e = spawn();
	q = SP(p); s = SZ(z); if (clip_on && (p_y < clip_p_y - 1 || p_y + z_y > clip_p_y + clip_z_y + 1)) return;
	setmodel(su_e, m); f = floor(fr); su_e.frame = f; su_e.frame2 = f + 1; su_e.lerpfrac = fr - f; su_e.colormap = cmap; su_e.colormod = rgb; su_e.alpha = a * ui_alpha; su_e.angles = V3(0, yaw, 0); su_e.origin = '0 0 0' - at; su_e.renderflags = m3_add ? 8 : 0; su_e.skin = m3_skin;
	i = yaw * 0.0174533; su_e.origin_x = 0 - (at_x * cos(i) - at_y * sin(i)); su_e.origin_y = 0 - (at_x * sin(i) + at_y * cos(i)); su_e.origin_z = 0 - at_z;
	d = 297.5; clearscene(); setproperty(7, q, s); setproperty(8, V2(2 * ATan(hgt / 2 / d * z_x / z_y, 1), 2 * ATan(hgt / 2 / d, 1))); i = pitch * 0.0174533;      // (the client's camera on it, that far off)
	setproperty(11, V3(0 - d * cos(i), 0, d * sin(i))); setproperty(15, V3(pitch, 0, 0)); addentity(su_e); renderscene();
};

// One of the game's models as the league's own camera has it: a picture at_z tall about at_x that fits the model turned any way and in any
// of its frames, its foot at at_y, cut to wide. cam: the model's middle, how far off the camera is, how far down the picture the foot comes.
// fl: seen in a floor that high instead, from under it and upside down (the engine takes a fov under 0 for that), off a little aside and up.
// The camera stands where the engine's one light falls on the model from the upper left.
float fg_yaw, fg_fr, fg_map, fg_add; vector fg_rgb;
string vo_cmds = "+voip|qwl_voice_mutetoggle|qwl_voice_deafentoggle";      // the voice's keys (voice.qc has the last two)
const float SUN = 218.9; const float SUN_C = -0.77824; const float SUN_S = -0.62796;      // (its way, that way's cosine and sine)
void(string m, vector at, float wide, vector cam, float pitch, float fl, vector off, float a) Fig = {
	local float f, d, i, u; local vector q, s, v;
	a *= ui_alpha; if (a < 0.004) return; if (!su_e) su_e = spawn();
	q = SP(V2(at_x - wide / 2, at_y - at_z * cam_z)); s = SZ(V2(wide, at_z)); f = floor(fg_fr); u = wide / at_z; u = u == 1 ? 28.0725 : 2 * ATan(0.25 * u, 1);
	setmodel(su_e, m); su_e.frame = f; su_e.frame2 = f + 1; su_e.lerpfrac = fg_fr - f; su_e.colormap = fg_map; su_e.colormod = fg_rgb; su_e.alpha = a; su_e.renderflags = fg_add ? 8 : 0; su_e.skin = 0;
	su_e.angles = V3(0, fg_yaw + SUN, 0); su_e.origin = V3(off_x * SUN_S, 0 - off_x * SUN_C, off_y); i = pitch * 0.0174533; d = cam_y * cos(i);
	v = V3(0 - d * SUN_C, 0 - d * SUN_S, cam_x + cam_y * sin(i)); if (fl) { v_z = 2 * fl - v_z; pitch = 0 - pitch; }
	clearscene(); setproperty(7, q, s); setproperty(8, V2(u, fl ? -28.0725 : 28.0725)); setproperty(11, v); setproperty(15, V3(pitch, SUN, 0)); addentity(su_e); renderscene();
};
const vector PL_CAM = '9.3533 237.397 0.8148';      // (the player's; its floor's at -28.851)

// --- the glyph picker: a name or a tag out of the player's own charset

float gl_kind, gl_ask, gl_wait; string gl_s, gl_note;      // kind: 1 name, 2 team, 3 the league name
float() GlMax = { return gl_kind == 2 ? 10 : 31; };      // (the server's: quake_names.MAX_BYTES)
float(float b, float at) GlOk = {
	if (!((b >= 14 && b <= 33) || (b >= 37 && b <= 58) || (b >= 60 && b <= 91) || (b >= 93 && b <= 159) || (b >= 161 && b <= 219) || (b >= 221 && b <= 254))) return 0;
	if (gl_kind == 2) return b != 32 && b != 34 && b != 92; if (b == 34 || b == 59 || b == 92 || b == 124) return 0; return !(b == 32 && !at);
};
void(float k, string s) GlOpen = { gl_kind = k; gl_s = substring(s, 0, GlMax()); gl_note = ""; gl_ask = 0; gl_wait = 0; OverSet("glyphs"); };
void(float b) GlAdd = { gl_note = ""; gl_ask = 0; if (strlen(gl_s) >= GlMax() || !GlOk(b, strlen(gl_s))) return; gl_s = strcat(gl_s, chr2str(b)); Sound("tick"); };
string gl_keep;
string(float b) Hex = { local float h; h = floor(b / 16); return strcat(substring("0123456789abcdef", h, 1), substring("0123456789abcdef", b - 16 * h, 1)); };
void() GlDone = {
	local float n, i; local string s; n = strlen(gl_s);
	if (n && str2chr(gl_s, n - 1) == 32) { gl_note = gl_kind == 2 ? "A tag can't end with a space." : "A name can't end with a space."; return; }
	if (gl_kind == 3) {
		if (gl_wait) return; if (!gl_ask) { gl_ask = 1; Sound("tick"); return; }
		s = ""; for (i = 0; i < n; i++) s = strcat(s, "\\u00", Hex(str2chr(gl_s, i))); gl_wait = 1; gl_keep = me_nick; me_nick = gl_s; Send("POST", "/api/me/profile", n ? strcat("{\"ingame_nick\":\"", s, "\"}") : "{\"ingame_nick\":null}", "/api/user/", ""); gl_wait = send_i ? send_i : 8; return;
	}
	SuSet(gl_kind == 1 ? "name" : "team", gl_s); Sound("confirm"); OverSet("");
};
void(vector p, vector z, float f, string label) GlBtn = { local float id; id = Do(SU_GLY, "", f); Nine(p, z, 8, Hot(id) ? "rr-surface-3" : "rr-surface", C_WHITE, 1); LabelIn(p, z, label, 9, 0.2, CENTER, C_WHITE); Hit(id, p, z); };
void(float k) GlyphBox = {
	local float w, h, x, y, i, cl, x0, id, n, u, o, b, foot, note, sl; local vector p, c; local string say, t[2];
	w = 16 * 21 + 30 + 56 + 80; x0 = w - 56; n = strlen(gl_s); t[0] = ""; t[1] = "";
	say = gl_kind == 1 ? "Your name on servers outside QWLeague, from your own charset, as your scoreboard shows it. QWLeague matches use your league name. Fakenicking is strictly prohibited and can lead to a ban." : gl_kind == 2 ? "Your team tag where a server doesn't set one for you, from your own charset. Up to 10 characters." : "Your name on every QWLeague server, saved to your account, from your own charset. Left empty, your username stands. Fakenicking is strictly prohibited and can lead to a ban.";
	if (gl_kind == 2) { b = J(D(Get(strcat("/api/user/", uri_escape(me_name), "/stats?region=eu"), 60)), "clans"); for (i = JLen(b) - 1; i >= 0; i--) if (JS(JAt(b, i), "name") != "") t[JS(JAt(b, i), "mode") == "2on2" ? 1 : 0] = JS(JAt(b, i), "team"); }
	cl = (t[0] != "" || t[1] != "") ? 46 : 0; h = ParaH(say, 12, x0, 18); h = min(CH - 40, 28 + 34 + h + 14 + 52 + 12 + cl + 32 + 14 + 16 * 21 + 30 + 14 + 30 + 44 + 28);
	p = V2((CW - w) / 2, (CH - h) / 2 + 16 * (1 - k)); Fill('0 0 0', V2(CW, CH), '0.0157 0.0157 0.0235', 0.784); Hit(Do(A_NONE, "", 0), '0 0 0', V2(CW, CH)); Box(p, V2(w, h), C_BOX);
	x = p_x + 28; y = p_y + 28; Head(V2(x, y), gl_kind == 1 ? "IN-GAME NAME" : gl_kind == 2 ? "TEAM TAG" : "LEAGUE NAME", 20, C_WHITE); y += 34; y += Para(V2(x, y), say, 12, x0, 18, C_FG2) + 14;
	Nine(V2(x, y), V2(x0, 52), 8, "rr-surface-2", C_WHITE, 1); if (n) QText(V2(x + 14, y + 12), 28, x0 - 90, gl_s); else BodyIn(V2(x + 14, y), V2(x0 - 90, 52), gl_kind == 2 ? "no tag" : "no name", 14, LEFT, C_DIM);
	BodyIn(V2(x, y), V2(x0 - 14, 52), strcat(ftos(n), "/", ftos(GlMax())), 11, RIGHT, C_DIM); y += 64;
	if (cl) { u = (t[0] != "" && t[1] != "") ? (x0 - 8) / 2 : x0; b = x; for (i = 0; i < 2; i++) if (t[i] != "") { id = Do(SU_GLY, t[i], 306); c = V2(b, y); Nine(c, V2(u, 34), 8, Hot(id) ? "rr-surface-3" : "rr-surface", C_WHITE, 1); LabelIn(c + '12 0 0', V2(u, 34), i ? "YOUR 2ON2 CLAN:" : "YOUR 4ON4 CLAN:", 8, 0.2, LEFT, C_FG2); n = 22 + LabelW(i ? "YOUR 2ON2 CLAN:" : "YOUR 4ON4 CLAN:", 8, 0.2); QText(c + V2(n, 9), 16, u - n - LabelW("USE", 8, 0.2) - 22, t[i]); LabelIn(c, V2(u - 12, 34), "USE", 8, 0.2, RIGHT, C_ACCENT); Hit(id, c, V2(u, 34)); Tip(id, "Copies your clan's tag here, as your own. Your clan's tag stays as it is: only your clan changes it, on the website."); b += u + 8; } y += cl; }
	n = strlen(gl_s); b = x + (x0 - 316) / 2; GlBtn(V2(b, y), '100 32 0', 301, "SPACE"); GlBtn(V2(b + 108, y), '100 32 0', 302, "BACK"); GlBtn(V2(b + 216, y), '100 32 0', 303, "CLEAR"); y += 46; foot = p_y + h - 72; note = foot - 30;
	u = max(8, min(21, (note - 14 - y - 30) / 16)); b = x + (x0 - 16 * u - 30) / 2;
	for (i = 0; i < 256; i++) {
		c = V2(b + Mod(i, 16) * (u + 2), y + floor(i / 16) * (u + 2)); sl = (i && n < GlMax()); if (sl) sl = GlOk(i, n); id = sl ? Do(SU_GLY, "", i) : 0; o = PushA(sl ? 1 : 0.18); Fill(c, V2(u, u), Hot(id) ? C_BOXHOT : '0.180 0.102 0.090', 1);
		if (i) QText(c + V2(u * 0.15, u * 0.15), u * 0.7, u, chr2str(i)); if (sl) Hit(id, c, V2(u, u)); PopA(o);
	}
	TBody(); if (gl_ask) TextAt(V2(x, note), gl_s == "" ? "No league name: your username stands." : "Fakenicking is prohibited and can get you banned.", 13, C_ACCENT); else if (gl_note != "") TextAt(V2(x, note), Fit(gl_note, 13, x0), 13, C_ACCENT);
	Button(Do(SU_GLY, "", 304), V2(x, foot), '140 44 0', BTN_MUTED, gl_ask ? "BACK" : "CANCEL"); Button(Do(SU_GLY, "", 305), V2(x + x0 - 200, foot), '200 44 0', BTN_PRIMARY, gl_ask ? (gl_wait ? "SAVING..." : "YES, SAVE IT") : gl_kind == 1 ? "USE NAME" : gl_kind == 2 ? "USE TAG" : "SAVE NAME");
};
void(string s, float f) GlPress = {
	local float i; if (gl_wait) return;
	if (f < 256) GlAdd(f); else if (f == 301) GlAdd(32); else if (f == 302) { gl_s = substring(gl_s, 0, max(0, strlen(gl_s) - 1)); gl_note = ""; gl_ask = 0; Sound("tick"); } else if (f == 303) { gl_s = ""; gl_note = ""; gl_ask = 0; Sound("tick"); }
	else if (f == 304) { if (gl_ask) { gl_ask = 0; Sound("back"); } else { OverSet(""); Sound("back"); } } else if (f == 305) GlDone(); else { gl_s = ""; for (i = 0; i < strlen(s); i++) GlAdd(str2chr(s, i)); }
};
float(float key, float chr) GlKey = {
	if (over != "glyphs") return 0; if (key == K_ESC) { if (gl_ask && !gl_wait) gl_ask = 0; else OverSet(""); Sound("back"); return 1; }
	if (key == K_ENTER || key == 172) { GlDone(); return 1; } if (key == K_BACK) { GlPress("", 302); return 1; } if (chr >= 32 && chr < 127 && key < 256 && !gl_wait) { GlAdd(chr); return 1; } return key < 500;
};

void(float slot, float ok) GlSent = { if (!gl_wait || slot != gl_wait - 1) return; gl_wait = 0; gl_ask = 0; if (ok) { Sound("confirm"); OverSet(""); } else { me_nick = gl_keep; gl_note = send_err; Sound("back"); } };

// --- PLAYER

const float SK_MAX = 120;
float sk_n, sk_big[SK_MAX], sk_see[2], sd_tab[2], sd_yaw[3], sd_tw; string sk[SK_MAX]; vector sd_hsv[2]; string sd_txt[2];
void() SkinList = {      // the skins there are, by name, each once (sk_big: one of them in true colour, a .png or the like)
	local float h, i, j, k, m, x; local string s; sk_n = 0;
	for (k = 0; k < 4; k++) {
		h = search_begin(strcat("skins/*.", Part("pcx|png|tga|jpg", k)), 8, 1); if (h < 0) continue; j = search_getsize(h);
		for (i = 0; i < j; i++) {
			s = search_getfilename(h, i); s = substring(s, 6, strlen(s) - 10); if (s == "") continue;
			for (m = 0; m < sk_n && strcasecmp(sk[m], s) < 0; m++) {}
			if (m < sk_n && !strcasecmp(sk[m], s)) { if (k) sk_big[m] = 1; continue; }
			if (sk_n >= SK_MAX) continue; for (x = sk_n; x > m; x--) { sk[x] = sk[x - 1]; sk_big[x] = sk_big[x - 1]; } sk[m] = s; sk_big[m] = k > 0; sk_n++;
		}
		search_end(h);
	}
};
float(string s) SkinBig = { local float i; if (cvar("gl_no24bit")) return 0; if (s == "") s = "base"; for (i = 0; i < sk_n; i++) if (!strcasecmp(sk[i], s)) return sk_big[i]; return 0; };
string(float s, string k) SideV = { return strcat(s ? "enemy" : "team", k); };
string(float s) TintV = { return s ? "r_enemyskincolor" : "r_teamskincolor"; };
float(float s, float t) SideOn = { return t == 0 ? cvar_string(SideV(s, "skin")) != "" : t == 1 ? cvar_string(TintV(s)) != "" : cvar(SideV(s, "topcolor")) >= 0; };
float(float s, float b) SideCol = { local float c; c = cvar(SideV(s, b ? "bottomcolor" : "topcolor")); if (c >= 0) return c; return s ? 4 : cvar(b ? "bottomcolor" : "topcolor"); };
void(float s, float t, float on) SideSwitch = {
	local string a, b;
	if (t == 0) { if (!on || sk_n > 0) SuSet(SideV(s, "skin"), on ? sk[0] : ""); } else if (t == 1) SuSet(TintV(s), on ? RGBStr(HSV(sd_hsv[s])) : ""); else { a = on ? ftos(SideCol(s, 0)) : "-1"; b = on ? ftos(SideCol(s, 1)) : "-1"; SuSet(SideV(s, "topcolor"), a); SuSet(SideV(s, "bottomcolor"), b); }      // (on from what its player shows already)
};
void(vector p, float w, string cv, float sel, float yes) SuCols = {
	local float i, s, id; local vector q; s = min(34, (w - 80) / 17);
	for (i = 0; i < 17; i++) { q = p + V2(i * (s + 5), 0); id = Do(SU_VAL, strcat(cv, "|", ftos(i)), 0); if (i == sel) Nine(q - '3 3 0', V2(s + 6, s + 6), 8, "rim-accent", C_WHITE, 1); else if (Hot(id)) Nine(q - '2 2 0', V2(s + 4, s + 4), 8, "rr-white", C_WHITE, 0.25); Card(q, V2(s, s), Swatch(i), 1); Hit(id, q, V2(s, s)); }
};
void(vector p, vector z, float top, float bot, string team, string name) ScoreRow = {
	Box(p, z, C_BOXHOT); Fill(p + V2(8, (z_y - 24) / 2), '40 12 0', Swatch(top), 1); Fill(p + V2(8, z_y / 2), '40 12 0', Swatch(bot), 1); QText(p + V2(60, (z_y - 12) / 2), 12, 48, team); QText(p + V2(120, (z_y - 12) / 2), 12, z_x - 216, name); LabelIn(p, z - '12 0 0', "SCOREBOARD", 8, 0.3, RIGHT, C_DIM);
};
void(vector p, vector z, float k, string s, string none) GlField = {
	local float id; id = Do(SU_GLY, s, 306 + k); Nine(p, z, 10, Hot(id) ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1); if (s != "") QText(p + V2(14, (z_y - 16) / 2), 16, z_x - 70, s); else BodyIn(p + '14 0 0', z, none, 13, LEFT, C_DIM); LabelIn(p, z - '14 0 0', "EDIT", 8, 0.2, RIGHT, C_DIM); Hit(id, p, z);
};
void(vector p, vector z, float card, vector tint, float tm, float top, float bot) Stage3 = {      // a well lit from under, a player on it, dragged to turn
	local float cx, foot, st, yaw, h, j, x; local vector l, at; local string g;
	cx = p_x + z_x / 2; foot = p_y + z_y * 0.87; st = z_y * 0.875; l = card == 2 ? C_GOLD : card ? C_T1 : C_T2; yaw = sd_yaw[card]; if (su_drag != 40 + card) yaw += 12 * sin(ui_t * 0.5); g = "glow-white";
	Card(p, z, '0.0784 0.0824 0.0980', 1); Clip(p, z); PicT(p + V2(0, z_y * 0.35), V2(z_x, z_y * 0.65), "ramp", l, 0.3); ui_add = 1; PicC(cx, foot - st / 2, st * 1.6, st * 1.5, g, l, 0.32); PicC(cx, foot, st * 1.1, st * 0.22, g, l, 0.9); ui_add = 0;
	ClipEnd(); h = z_y * 1.75; fg_yaw = -150 + yaw; fg_fr = 12 + Mod(ui_t * 2.5, 4); fg_map = 1024 + (top == 16 ? 14 : bound(0, top, 15)) * 16 + (bot == 16 ? 14 : bound(0, bot, 15)); fg_rgb = (tm == 1 ? tint * 3 : tm == 2 ? tint : C_WHITE); fg_add = 0; at = V3(cx, foot, h); g = "progs/player.mdl";
	for (j = 0; j < 5; j++) { x = 0.546; Fig(g, at, h, PL_CAM, 6, -28.851, V2(j == 1 ? 0 - x : j == 2 ? x : 0, j == 3 ? 0 - x : j == 4 ? x : 0), 0.162); }      // in the polished floor, softened: laid a few times a little apart
	Fill(V2(p_x, p_y + z_y), V2(z_x, h * 0.12), C_BOX, 1);      // (no clip on a model: the floor ends here)
	Fig(g, at, h, PL_CAM, 6, 0, '0 0 0', 1); if (tm == 3) { fg_add = 1; fg_rgb = tint * 2; Fig(g, at, h, PL_CAM, 6, 0, '0 0 0', 1); fg_add = 0; }
	if (SuDrag(40 + card, p, z)) { sd_yaw[card] += (MouseX() - sd_tw) * 0.45; } sd_tw = su_drag == 40 + card ? MouseX() : sd_tw;
};
void(vector p, vector z, string title, string line) WhoCard = { Box(p, z, C_BOX); Head(p + '20 20 0', title, 18, C_WHITE); TBody(); TextAt(p + '20 46 0', Fit(line, 11, z_x - 40), 11, C_DIM); };
void(vector p, vector z) MeCard = {
	local vector c, s; local float w, t, b, y; local string n;
	WhoCard(p, z, "YOU", "On servers outside QWLeague. League matches set your name and team for you."); c = p + V2(20, z_y - 232); w = z_x - 40; s = p + '20 66 0'; t = cvar("topcolor"); b = cvar("bottomcolor"); Stage3(s, V2(w, c_y - 16 - s_y), 2, '1 1 1', 0, t, b);
	SuLab(c, "NAME"); y = (w - 12) * 0.64; GlField(c + '0 16 0', V2(y, 40), 1, cvar_string("name"), "your name"); SuLab(c + V2(y + 12, 0), "TEAM"); GlField(c + V2(y + 12, 16), V2(w - y - 12, 40), 2, cvar_string("team"), "no tag");
	SuLab(c + '0 72 0', "TOP COLOUR"); SuCols(c + '0 88 0', w, "topcolor", t, 1); SuLab(c + '0 122 0', "BOTTOM COLOUR"); SuCols(c + '0 138 0', w, "bottomcolor", b, 1); n = cvar_string("name"); ScoreRow(c + '0 178 0', V2(w, 34), t, b, cvar_string("team"), n == "" ? "player" : n);
};
void(vector p, vector z, float s) SkinChips = {
	local float i, x, y, w, id, a; local string on; local vector q; x = 0; y = 0; on = strtolower(cvar_string(SideV(s, "skin"))); Clip(p, z);
	if (sk_see[s]) {      // the one worn brought into view
		for (i = 0; i < sk_n; i++) { w = LabelW(sk[i], 9, 0.12) + 24; if (x > 0 && x + w > z_x) { x = 0; y += 32; } if (strtolower(sk[i]) == on) { if (y < su_whs[s]) su_whs[s] = y; else if (y + 26 > su_whs[s] + z_y) su_whs[s] = y + 26 - z_y; } x += w + 6; } x = 0; y = 0; sk_see[s] = 0;
	}
	for (i = 0; i < sk_n; i++) {
		w = LabelW(sk[i], 9, 0.12) + 24; if (x > 0 && x + w > z_x) { x = 0; y += 32; } q = p + V2(x, y - su_whp[s]); a = strtolower(sk[i]) == on;
		if (q_y + 26 > p_y && q_y < p_y + z_y) { id = Do(SU_VAL, strcat(SideV(s, "skin"), "|", sk[i]), 0); Nine(q, V2(w, 26), 8, a ? "rr-accent" : Hot(id) ? "rr-surface-3" : "rr-surface", C_WHITE, 1); LabelIn(q, V2(w, 26), sk[i], 9, 0.12, CENTER, C_WHITE); Hit(id, q, V2(w, 26)); } x += w + 6;
	}
	ClipEnd(); SuWheel(s, p, z, y + 26 - z_y); SuBar(p, z, su_whp[s], y + 26 - z_y);
};
void(vector p, vector z, float s) SideCard = {
	local float w, t, i, id, on, m, cw, x, lt; local vector c, st, q, h; local string l, k;
	l = ""; for (i = 0; i < 3; i++) if (SideOn(s, i)) l = strcat(l, l == "" ? "" : "  -  ", Part("One skin for all|Tinted|Colours forced", i)); WhoCard(p, z, s ? "ENEMIES" : "TEAMMATES", l == "" ? "As each of them picked: their own skin and colours." : l);
	c = p + V2(20, z_y - 232); w = z_x - 40; st = p + '20 66 0'; h = V2(w, c_y - 16 - st_y); k = cvar_string(TintV(s)); m = cvar("r_skincolormode"); Stage3(st, h, s, RGBOf(k), k == "" ? 0 : m == 0 ? 1 : m == 4 ? 3 : 2, SideCol(s, 0), SideCol(s, 1)); t = sd_tab[s];
	if (SideOn(s, 2) && SkinBig(cvar_string(SideV(s, "skin")))) BodyIn(st + V2(12, h_y - 26), V2(w - 24, 20), "A .png skin: forced colours show on the scoreboard only.", 11, CENTER, C_DIM);
	if (SideOn(s, 0) && sk_n > 0) { LabelIn(st + '0 10 0', V2(w, 20), cvar_string(SideV(s, "skin")), 10, 0.25, CENTER, C_FG2); if (sk_n > 1) { ChevBtn(Do(SU_SIDE, "", s * 10 + 8), V2(st_x + 8, st_y + h_y / 2 - 22), 44, -1); ChevBtn(Do(SU_SIDE, "", s * 10 + 9), V2(st_x + w - 52, st_y + h_y / 2 - 22), 44, 1); } }
	Nine(c, V2(w, 32), 8, "rr-surface", C_WHITE, 1); cw = w / 3;
	for (i = 0; i < 3; i++) { id = Do(SU_SIDE, "", s * 10 + i); q = c + V2(i * cw + 3, 3); l = Part("SKIN|TINT|COLOURS", i); if (i == t || Hot(id)) Nine(q, V2(cw - 6, 26), 6, i == t ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1); LabelIn(q, V2(cw - 6, 26), l, 9, 0.2, CENTER, i == t ? C_WHITE : C_FG2); if (SideOn(s, i)) Disc(q_x + (cw - 6 + LabelW(l, 9, 0.2)) / 2 + 9, q_y + 13, 3, C_ACCENT, 1); Hit(id, q - '3 3 0', V2(cw, 32)); }
	on = SideOn(s, t); SuSwitch(c + '0 42 0', V2(w, 34), Do(SU_SIDE, "", s * 10 + 4), Part("ONE SKIN FOR ALL|TINT THEM|FORCE THEIR COLOURS", t), on); c_y += 90; lt = p_y + z_y - 20 - c_y;
	if (!on) { Para(c, Part(s ? "Off: each enemy in the skin they picked.|Off: enemies in their skins' own colours.|Off: each enemy in the colours they picked." : "Off: each teammate in the skin they picked.|Off: teammates in their skins' own colours.|Off: each teammate in the colours they picked: your team's, mostly.", t), 12, w, 18, C_DIM); return; }
	if (t == 0) { if (sk_n < 1) { Para(c, "You have no skins: put some in your qw/skins folder, or use a tint.", 12, w, 18, C_DIM); return; } SuLab(c, "SKIN"); SkinChips(c + '0 16 0', V2(w - 12, lt - 16), s); return; }
	if (t == 2) { SuLab(c, "SHIRT"); SuCols(c + '0 16 0', w, SideV(s, "topcolor"), SideCol(s, 0), 1); SuLab(c + '0 46 0', "PANTS"); SuCols(c + '0 62 0', w, SideV(s, "bottomcolor"), SideCol(s, 1), 1); l = cvar_string("team"); ScoreRow(c + V2(0, lt - 30), V2(w, 30), SideCol(s, 0), SideCol(s, 1), s ? "them" : l == "" ? "team" : l, s ? "enemy" : "teammate"); return; }
	SuLab(c, "TINT"); x = w * 0.56; if (sd_txt[s] != k) { sd_txt[s] = k; sd_hsv[s] = ToHSV(RGBOf(k)); }
	h = Picker3(50 + s * 2, c + '0 16 0', V2(x, lt - 38), c + V2(0, lt - 14), sd_hsv[s]); if (su_drag == 50 + s * 2 || su_drag == 51 + s * 2) { sd_hsv[s] = h; k = RGBStr(HSV(h)); SuSet(TintV(s), k); sd_txt[s] = k; }
	q = c + V2(x + 16, 0); w -= x + 16; Card(q, '40 40 0', RGBOf(k), 1); TBody(); TextAt(q + '52 14 0', k, 12, C_FG2); SuLab(q + '0 56 0', "HOW (BOTH CARDS)");
	for (i = 0; i < 3; i++) { id = Do(SU_VAL, strcat("r_skincolormode|", ftos(i * 2)), 0); h = q + V2(i * (w + 6) / 3, 72); Nine(h, V2((w - 12) / 3, 30), 8, m == i * 2 ? "rr-accent" : Hot(id) ? "rr-surface-3" : "rr-surface", C_WHITE, 1); LabelIn(h, V2((w - 12) / 3, 30), Part("SOLID|BLEND|ADD", i), 9, 0.2, CENTER, C_WHITE); Hit(id, h, V2((w - 12) / 3, 30));
		Tip(id, Part("The whole player in the colour: no skin detail, only the map's light shading them. The easiest to spot.|The colour times the skin turned negative: its dark parts take the colour, its light parts go dark.|The colour added to the skin: its detail stays, the player brighter in the colour, the brightest parts near white.", i)); }
};
void(vector p, vector z) SuPlayer = {
	local float e, o, w, id, x, ex, sx; local vector q, cz; local string s, n;
	if (sk_n < 0) {      // just in: each card open on what's set, else SKIN
		SkinList(); sd_hsv[0] = '0.33 1 1'; sd_hsv[1] = '0 1 1'; sd_yaw[0] = 0; sd_yaw[1] = 0; sd_yaw[2] = 0;
		for (x = 0; x < 2; x++) { sd_txt[x] = ""; for (e = 0; e < 3 && !SideOn(x, e); e++) {} sd_tab[x] = e < 3 ? e : 0; su_whs[x] = 0; su_whp[x] = 0; sk_see[x] = 1; }
	}
	if (me_state == 1) {
		o = PushA(HeadIn_(2, 0.05, 0.5)); n = me_nick; id = Do(SU_GLY, n, 309); s = "Your name on every QWLeague server. Saved to your account."; Nine(p, V2(z_x, 56), 10, Hot(id) ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1); LabelIn(p + '20 0 0', V2(z_x, 56), "LEAGUE NAME", 9, 0.2, LEFT, C_ACCENT);
		x = p_x + 38 + LabelW("LEAGUE NAME", 9, 0.2); ex = p_x + z_x - 20 - LabelW("EDIT", 8, 0.2); LabelIn(p, V2(z_x - 20, 56), "EDIT", 8, 0.2, RIGHT, C_DIM); TBody(); sx = ex - 18 - TextW(s, 12); if (sx - 18 - x < 240) sx = ex; else BodyIn(V2(sx, p_y), V2(ex - sx, 56), s, 12, LEFT, C_FG2); w = sx - 18 - x;
		if (n != "") QText(V2(x, p_y + 18), 20, w, n); else { tf = F_DISP; ttr = 0.03; TextIn(V2(x, p_y), V2(w, 56), Fit(me_name, 20, w), 20, LEFT, C_FG2); } Hit(id, p, V2(z_x, 56)); PopA(o); p_y += 74; z_y -= 74;
	}
	w = (z_x - 40) / 3; cz = V2(w, z_y - 40); o = PushA(HeadIn_(3, 0.05, 0.5)); SuLab(p + '0 10 0', "HOW OTHERS SEE YOU"); MeCard(p + '0 40 0', cz); PopA(o);
	o = PushA(HeadIn_(4, 0.05, 0.5)); SuLab(p + V2(w + 20, 10), "HOW YOU SEE THE OTHERS"); SuSwitch(p + V2(z_x - 230, 0), '230 30 0', Do(SU_SW, "r_fullbrightSkins", 0), "FULLBRIGHT SKINS", cvar("r_fullbrightSkins") > 0); SideCard(p + V2(w + 20, 40), cz, 0); SideCard(p + V2(2 * w + 40, 40), cz, 1); PopA(o);
};
void(float f) SidePress = {
	local float s, i, k; s = floor(f / 10); f = Mod(f, 10); Sound("tick");
	if (f < 3) { sd_tab[s] = f; return; } if (f == 4) { SideSwitch(s, sd_tab[s], !SideOn(s, sd_tab[s])); return; }
	k = 0; for (i = 0; i < sk_n; i++) if (strtolower(sk[i]) == strtolower(cvar_string(SideV(s, "skin")))) k = i; k = Mod(k + (f == 9 ? 1 : -1), sk_n); SuSet(SideV(s, "skin"), sk[k]); sk_see[s] = 1;
};
