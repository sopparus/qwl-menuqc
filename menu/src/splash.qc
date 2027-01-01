// The start: the logo's pieces slammed together out of the dark, QWLeague under it; signed in, SIGNING IN and into the game;
// signed out, the logo gliding up over the sign-in form. After the client's screen/qwl_splash.c and screen/qwl_signin.c.

const float SP_LOCK = 1.1; const vector C_SHADE = '0.0157 0.0157 0.0235';
const float SG_GO = 253; const float SG_CANCEL = 254; const float SG_OUT = 255; const float SG_LOG = 256; const float SG_COPY = 257;
float sp_at, sp_logo, sp_out, sp_done, sp_heard, sp_to_form, sp_in, sp_mock;      // up since, the model playing since, going since
float lg_h, lg_cx, lg_cy, lg_yaw, lg_pitch;      // the logo's height, its middle, the camera's turn
float sg_on, sg_was, sg_shown, sg_from, sg_logo, sg_discord; string sg_hint;
string si_pass_wait;

void(float t, float skin, float add, float a) LogoModel = {
	local float f, s, late;
	if (a <= 0.01) return; f = bound(0, t * 60, 78); late = f > 63; s = lg_h * (late ? 1.45 : 2.565); m3_skin = skin; m3_add = add;
	Model3(V2(lg_cx - s / 2, lg_cy + 0.059 * lg_h - s / 2), V2(s, s), late ? "progs/qwlogo2.mdl" : "progs/qwlogo1.mdl", 58 * s / lg_h, lg_yaw - 90, lg_pitch, late ? min(f - 64 > 0 ? f - 64 : 0, 13.99) : min(f, 62.99), '0 0 -3.42', skin ? (t < SP_LOCK ? '1.05 1.05 1.05' : '1.42 1.42 1.42') : '1.79 1.79 1.79', 0, a);
	m3_skin = 0; m3_add = 0;
};
void(float t, float heat) LogoHot = { LogoModel(t, 1, 0, Clamp01(heat * 1.25)); LogoModel(t, 1, 1, pow(heat, 2.5)); };
void() LogoRest = { lg_h = CH * 0.19; lg_cx = CW / 2; lg_cy = CH * 0.2 - 0.0517 * lg_h; lg_yaw = 0; lg_pitch = 0; };
void(float s) LogoSway = { local float k; k = InOutCubic(Clamp01(s / 1.2)); lg_yaw = k * 6 * sin(s * 0.6); lg_pitch = k * 1.5 * sin(s * 0.42); };
void(float since, float slam) LogoResting = {      // the sign-in's logo: swaying where it rests; slam: its own way in
	local float s, heat, e; s = ui_t - since; LogoRest();
	if (slam && s < 0.42) { e = Clamp01(s / 0.42); e = e * e * e; lg_h *= 1 + 0.4 * (1 - e); LogoModel(9, 1, 0, e); return; }
	if (slam) { s -= 0.42; if (s < 1.4) { heat = pow(1 - s / 1.4, 1.5); LogoSway(s); ui_add = 1; PicC(lg_cx, lg_cy, lg_h * 2.6, lg_h * 2.4, "glow-white", C_HOT, 0.5 * heat); ui_add = 0; LogoModel(9, 0, 0, 1); LogoHot(9, heat); return; } }
	LogoSway(s); LogoModel(9, 0, 0, 1);
};
void(float s, float x, float y, float size, float seed, float n, float ring, float life, float lv, float speed, float sv, float grav, float drag, float px, float px1, vector c0, vector c1) SpBurst = {      // sparks thrown out, s seconds on
	local float i, l, v, a, d, e, u, r, bx, by, k;
	e = pow(2.71828, 0 - drag * s); k = (1 - e) / drag;
	for (i = 0; i < n; i++) {
		l = life + lv * (2 * Hash(seed + i * 5) - 1); if (s >= l) continue; u = s / l; v = speed + sv * (2 * Hash(seed + i * 5 + 2) - 1); bx = 1; by = 0; r = 0;
		if (ring) {      // (born on a hexagon that far out; the strikes', with none, all fly the same way, as the client's do)
			a = PI2 * (floor(Hash(seed + i * 5 + 1) * 6) / 6 - 0.25); d = Hash(seed + i * 5 + 4); bx = cos(a) * (1 - d) + cos(a + PI2 / 6) * d; by = sin(a) * (1 - d) + sin(a + PI2 / 6) * d;
			r = pow(bx * bx + by * by, 0.5); bx /= r; by /= r; r *= ring * (1 + 0.4 * Hash(seed + i * 5 + 3));
		}
		d = r + v * k; r = size * (px + (px1 - px) * u); PicC(x + bx * d * size, y + (by * d + grav / drag * (s - k)) * size, r, r, "glow-white", Mix(c0, c1, u), min(1, u * 8) * (1 - u));
	}
};
void(float t) SpLock = {
	local float s, f, heat, i, u, x, y, z, k;
	s = t - SP_LOCK; if (s < 0) return; heat = pow(1 - Clamp01(s / 1.8), 1.5); f = 1 - Clamp01(s / 0.3); u = lg_h / 58; ui_add = 1;
	if (s < 1.3) for (i = 0; i < 6; i++) {
		tokenize(Part("0 -5 .8|-6.6 4 1|6.6 4 1|0 17 .8|-20 -2 .7|20 -2 .7", i)); x = lg_cx + stof(argv(0)) * u; y = lg_cy - stof(argv(1)) * u; z = stof(argv(2)); SpBurst(s, x, y, lg_h * z, 100 * i, 16, 0, 0.55, 0.25, 1.3, 0.7, 1.1, 2.4, 0.03, 0.006, '1 0.945 0.784', '1 0.29 0.08');
		k = 1 - Clamp01(s / 0.4); if (k > 0) { PicC(x, y, lg_h * 0.5 * z, lg_h * 0.5 * z, "glow-white", C_HOT, 0.8 * k * k); PicC(x, y, lg_h * 0.16 * z, lg_h * 0.16 * z, "glow-white", C_WHITE, 0.9 * k * k); }
	}
	SpBurst(s, lg_cx, lg_cy, lg_h, 900, 56, 0.3, 0.9, 0.4, 1.9, 0.9, 0.45, 1.8, 0.026, 0.004, C_WHITE, '1 0.353 0.122');
	if (f > 0) Fill('0 0 0', V2(CW, CH), C_WHITE, 0.353 * f * f); PicC(lg_cx, lg_cy, lg_h * 2.6, lg_h * 2.4, "glow-white", C_HOT, 0.55 * heat); PicC(lg_cx, lg_cy, lg_h * 1.3, lg_h * 1.3, "glow-white", '1 0.929 0.824', 0.35 * heat * heat); ui_add = 0;
};
void(float a) SpEmbers = { Embers(V2(0, CH * 0.45), V2(CW, CH * 0.55), 22, a); };
void(float t) SpWord = {
	local float e, w, x, y, o, px;
	e = OutCubic(Clamp01((t - SP_LOCK - 0.35) / 0.6)); if (e <= 0) return; px = lg_h * 0.2; tf = F_DISP; ttr = 0.02; w = TextW("QWL", px) + 0.02 * px; tf = F_DISP; ttr = 0.02; x = lg_cx - (w + TextW("eague", px)) / 2; y = lg_cy + lg_h * 0.6 + CapH(px) * 0.6 * (1 - e);
	o = PushA(e); tf = F_DISP; ttr = 0.02; TextAt(V2(x, y), "QWL", px, C_ACCENT); tf = F_DISP; ttr = 0.02; TextAt(V2(x + w, y), "eague", px, C_WHITE); PopA(o);
};
float() SpEntering = { return api_token != "" && !sp_mock; };
void(float t) SpSigning = {
	local float e, k, cx, cy, o, d, u;
	e = OutCubic(Clamp01((t - SP_LOCK - 3.3667) / 0.35)); k = sp_in ? Clamp01((ui_t - sp_in) / 0.45) : 0; cx = CW / 2 - 23 * (1 - e); cy = CH * 0.5 - 30; o = PushA(e);
	if (k < 1) { u = PushA(1 - k); Spinner(cx, cy, 17 * (1 - 0.4 * k), C_WHITE); PopA(u); } if (k > 0) { d = 34 * 1.15 * OutBack(k); Disc(cx, cy, d / 2, C_ACCENT, 1); PicC(cx, cy, d * 0.55, d * 0.55, "icon-check", C_WHITE, 1); }
	THead(); ttr = 0.06; TextIn(V2(cx - CW / 2, cy + 35), V2(CW, 40), "SIGNING IN", 30, CENTER, C_WHITE); PopA(o);
};
void() SplashDraw = {      // over it all; sets hit_next so nothing under it's pressed
	local float t, cover, swap, o, k, s, g, oh, ox, oy, ow, op;
	if (sp_done) return; if (!sp_at) { sp_at = ui_t; sp_logo = 0; sp_out = 0; sp_in = 0; sp_heard = -2; precache_model("progs/qwlogo1.mdl"); precache_model("progs/qwlogo2.mdl"); }
	if (!sp_logo && ui_t - sp_at >= 0.2) sp_logo = ui_t; t = sp_logo ? ui_t - sp_logo : -1;
	if (SpEntering() && !sp_in && t >= SP_LOCK + 4.7167 && me_state) sp_in = ui_t;
	if (!sp_out && (ui_t - sp_at >= 10 || (SpEntering() ? (sp_in && ui_t - sp_in >= 0.8) : t >= SP_LOCK + 2))) { sp_out = ui_t; sp_to_form = (!SpEntering() || !me_state); if (sp_to_form && !sp_mock && api_token != "") scr = SCR_SIGNIN; menu_t0 = ui_t; sg_on = 0; }
	if (sp_out && ui_t - sp_out >= (sp_to_form ? 1.1 : 0.7)) { sp_done = 1; return; }
	cover = sp_out ? 1 - InOutCubic(Clamp01((ui_t - sp_out) / (sp_to_form ? 1.1 : 0.7))) : 1; hit_next = 0; swap = SpEntering() ? InOutCubic(Clamp01((t - SP_LOCK - 3) / 0.55)) : 0;
	if (sp_heard < 0 && t >= 0) Sound("splash_rise"); if (sp_heard < SP_LOCK && t >= SP_LOCK) Sound("splash_hit"); sp_heard = t;
	k = sp_to_form ? 0 : 1 - cover; lg_h = CH * 0.34 * (0.8 + 0.2 * InOutCubic(Clamp01(max(0, t) / SP_LOCK)) + 0.035 * OutCubic(Clamp01((t - SP_LOCK) / 5)) + (t >= SP_LOCK ? 0.06 * pow(1 - Clamp01((t - SP_LOCK) / 0.3), 2) : 0)) * (1 + 0.14 * k * k * k) * (1 + 0.08 * swap);
	lg_cx = CW / 2; lg_cy = CH * 0.5 - 0.0517 * lg_h; if (t >= SP_LOCK && t < SP_LOCK + 0.38) { k = 1 - (t - SP_LOCK) / 0.38; lg_cx += lg_h * 0.024 * k * k * sin(t * 97); lg_cy += lg_h * 0.024 * k * k * cos(t * 83); }
	k = InOutCubic(Clamp01(t / SP_LOCK)); s = t - SP_LOCK; g = InOutCubic(Clamp01(s / 1.2)); lg_yaw = -38 * (1 - k) + g * 6 * sin(s * 0.6); lg_pitch = 9 * (1 - k) + g * 1.5 * sin(s * 0.42 + 1);
	if (sp_out && sp_to_form) { g = InOutCubic(Clamp01((ui_t - sp_out) / 1.1)); oh = lg_h; ox = lg_cx; oy = lg_cy; ow = lg_yaw; op = lg_pitch; LogoRest(); lg_h = oh + (lg_h - oh) * g; lg_cx = ox + (lg_cx - ox) * g; lg_cy = oy + (lg_cy - oy) * g; lg_yaw = ow * (1 - g); lg_pitch = op * (1 - g); }
	o = PushA(cover); Fill('0 0 0', V2(CW, CH), C_SHADE, 1); if (t >= SP_LOCK) SpEmbers(Clamp01((t - SP_LOCK) / 1.5)); PopA(o);
	if (swap < 1) {
		o = PushA(((sp_out && sp_to_form) ? 1 : cover) * (1 - swap)); k = t < SP_LOCK ? 0 : pow(1 - Clamp01((t - SP_LOCK) / 1.8), 1.5); if (t >= 0) { LogoModel(t, t < SP_LOCK, 0, 1); if (k > 0) LogoHot(t, k); } PopA(o);
		o = PushA(cover * (1 - swap)); SpLock(t); SpWord(t); PopA(o);
	}
	o = PushA(cover); if (SpEntering() && t >= SP_LOCK + 3.3667) SpSigning(t); PopA(o);
};

// --- the sign-in: the form on the splash's ground, the logo over it

void(float x, float y, float w, string s, float px, float track, float al, vector c) SiText = { local vector p, z; tf = F_DISP; ttr = track; p = V2(x, y + px * 0.3636); z = V2(w, CapH(px)); TextIn(p, z, s, px, al, c); };
void(float x, float y, float w, string s, float px, float al, vector c) SiBody = { BodyIn(V2(x, y + px * 0.3864), V2(w, CapH(px)), s, px, al, c); };
void(string n, float x, float y, float w, string label, float secret) SiField = {
	local float id, i, from; local string s, d;
	id = Do(A_FIELD, n, 0); s = Fld(n); if (secret) { d = ""; for (i = 0; i < strlen(s); i++) d = strcat(d, "*"); s = d; }
	SiText(x, y - 14, w, label, 10, 0.3, LEFT, fld_on == n ? C_FG2 : C_DIM); from = 0; TBody(); if (fld_on == n) while (from < fld_pos && TextW(substring(s, from, fld_pos - from), 15) > w - 8) from++;
	BodyIn(V2(x, y), V2(w, 32), Fit(substring(s, from, 200), 15, w), 15, LEFT, C_WHITE); if (fld_on == n && Mod(ui_t * 2, 2) < 1) { TBody(); Fill(V2(x + 1 + TextW(substring(s, from, fld_pos - from), 15), y + 7), '1.5 18 0', C_ACCENT, 1); }
	Fill(V2(x, y + (fld_on == n ? 30 : 31)), V2(w, fld_on == n ? 2 : 1), fld_on == n ? C_ACCENT : (Hot(id) ? C_DIM : C_STRONG), 1); Hit(id, V2(x, y), V2(w, 32));
};
void(float x, float y, float w, float dis) SiProvider = {
	local float id; local vector p, z; id = Do(SG_GO, "", dis); p = V2(x, y); z = V2(w, 44); Nine(p, z, 10, dis ? "rr-discord" : "rr-white", C_WHITE, Hot(id) ? 0.88 : 1);
	PicT(p + '18 13 0', '18 18 0', dis ? "icon-discord" : "icon-google", C_WHITE, 1); tf = F_DISP; ttr = 0.14; TextIn(p, z, dis ? "CONTINUE WITH DISCORD" : "CONTINUE WITH GOOGLE", 13, CENTER, dis ? C_WHITE : C_BG); Hit(id, p, z);
};
void(float x, float y) SiBrowser = {      // the code to take to it (it can't open by itself: a press each)
	local float i, n, w;
	SiText(x, y + 30, 360, "OVER TO YOUR BROWSER", 11, 0.3, CENTER, C_ACCENT); SiText(x, y + 48, 360, sg_discord ? "FINISH WITH DISCORD." : "FINISH WITH GOOGLE.", 32, 0.02, CENTER, C_WHITE);
	if (si_state == 3) { SiText(x, y + 140, 360, "THE CODE HAS RUN OUT", 14, 0.3, CENTER, C_LOSS); Button(Do(SG_GO, "", sg_discord), V2(x + 60, y + 190), '240 44 0', BTN_PRIMARY, "NEW CODE"); }
	else if (si_state == 2) {
		SiBody(x, y + 100, 360, CanOpen() ? "Open the page and approve this code:" : "Open this address in a browser and enter the code:", 13, CENTER, C_DIM); tf = F_DISP; ttr = 0.02; TextIn(V2(x, y + 122), '360 20 0', si_url, 17, CENTER, C_HOT); n = strlen(si_code);
		for (i = 0; i < n; i++) { if (substring(si_code, i, 1) == "-") continue; w = x + 180 + (i - n / 2) * 40; Card(V2(w, y + 160), '35 50 0', C_WELL, 1); HeadIn(V2(w, y + 160), '35 50 0', substring(si_code, i, 1), 28, CENTER, C_WHITE); }
		SiBody(x, y + 228, 360, "You'll land back here automatically.", 13, CENTER, C_DIM); Button(Do(SG_COPY, "", 1), V2(x, y + 292), '174 44 0', BTN_MUTED, ui_t - si_cocopied < 2 ? "COPIED" : "COPY THE CODE"); Button(Do(SG_COPY, "", 0), V2(x + 186, y + 292), '174 44 0', BTN_PRIMARY, ui_t - si_copied < 2 ? "COPIED" : CanOpen() ? "OPEN THE BROWSER" : "COPY THE ADDRESS");
	}
	else Spinner(x + 180, y + 180, 18, C_WHITE);
	Button(Do(SG_CANCEL, "", 0), V2(x, y + 348), '360 44 0', BTN_MUTED, "CANCEL");
};
void(float x, float y) SiReconnect = {
	local float id;
	SiText(x, y + 44, 360, api_down ? "CAN'T REACH QWLEAGUE" : "COULDN'T CHECK YOUR SIGN-IN", 11, 0.3, CENTER, C_LOSS); Spinner(x + 180, y + 106, 18, C_WHITE); SiText(x, y + 142, 360, "RECONNECTING", 26, 0.04, CENTER, C_WHITE);
	TBody(); ParaMid(x + 180, y + 186, "The server didn't answer in time.", 13, 360, 18, 2, C_FG2); SiBody(x, y + 222, 360, "You're still signed in. This tries again by itself.", 12, CENTER, C_DIM);
	Button(H_RETRY, V2(x, y + 292), '360 44 0', BTN_PRIMARY, "TRY NOW"); id = Do(SG_OUT, "", 0); Hit(id, V2(x, y + 336), '360 32 0'); SiText(x, y + 346, 360, "SIGN OUT", 12, 0.2, CENTER, Hot(id) ? C_ACCENT : C_DIM);
};
float si_more;      // how much further down an error of several lines pushes what's under it
void(float x, float y) SiForm = {
	local float seg; local string err; err = sg_hint != "" ? sg_hint : old_say != "" ? "" : si_error; si_more = err != "" ? max(0, ParaH(err, 12, 480, 16) - 16) : 0;
	SiText(x, y, 360, "SIGN IN", 28, 0.06, CENTER, C_WHITE); SiProvider(x, y + 50, 360, 0); SiProvider(x, y + 104, 360, 1); tf = F_DISP; ttr = 0.3; seg = (360 - TextW("OR WITH EMAIL", 9) - 28) / 2;
	Fill(V2(x, y + 178), V2(seg, 1), C_STRONG, 1); SiText(x, y + 172, 360, "OR WITH EMAIL", 9, 0.3, CENTER, C_FAINT); Fill(V2(x + 360 - seg, y + 178), V2(seg, 1), C_STRONG, 1);
	SiField("siemail", x, y + 218, 360, "EMAIL", 0); SiField("sipass", x, y + 282, 360, "PASSWORD", 1); if (si_more) Para(V2(x, y + 324), err, 12, 480, 16, C_LOSS); else if (err != "") SiBody(x, y + 324, 360, err, 12, LEFT, C_LOSS); Button(Do(SG_LOG, "", 0), V2(x, y + 348 + si_more), '360 44 0', BTN_PRIMARY, "LOG IN");
};
void() SignInDraw = {
	local float e, o, x, y, up;
	up = !sp_done; if (!sg_was) { sg_shown = ui_t; sg_from = up; sg_logo = 0; FldFocus("siemail"); } sg_on = 1;      // (by frames, not by the clock: a slow one mustn't take the caret back from the password)
	
	Fill('0 0 0', V2(CW, CH), C_SHADE, 0.294); ui_add = 1; PicC(CW / 2, CH * 0.72, CW * 0.9, CH * 0.8, "glow-white", C_ACCENT, 0.06 + 0.01 * sin(ui_t * 1.1)); ui_add = 0; SpEmbers(1);
	if (!up) { if (!sg_logo) sg_logo = ui_t; LogoResting(sg_logo, !sg_from); }
	si_more = 0; e = OutCubic(Clamp01((ui_t - sg_shown - 0.3) / 0.6)); o = PushA(e); x = (CW - 360) / 2; y = CH * 0.2 + CH * 0.19 * 0.8966 / 2 + 30 + 22 * (1 - e);
	if (api_token != "") SiReconnect(x, y); else if (si_state == 4) { SiText(x, y + 174, 360, "SIGNING IN...", 20, 0.1, CENTER, C_DIM); Spinner(x + 180, y + 232, 14, C_WHITE); } else if (si_state) SiBrowser(x, y); else SiForm(x, y);
	SiBody(0, y + 416 + si_more, CW, "New to QWLeague? Make your account at qwleague.com", 12, CENTER, C_DIM); SystemMessage(); PopA(o);
};
void() SiLogin = {
	if (Fld("siemail") == "" || Fld("sipass") == "") { sg_hint = "enter your email and password"; FldFocus(Fld("siemail") == "" ? "siemail" : "sipass"); return; }
	sg_hint = ""; si_error = ""; si_state = 4; si_t0 = ui_t; Sound("confirm");
	if (!mocked) Post(RQ_PASS, "/api/menu/login/password", strcat("{\"identifier\":\"", Esc(Fld("siemail")), "\",\"password\":\"", Esc(Fld("sipass")), strcat("\",\"v\":", ftos(MENU_V), "}"))); FldSet("sipass", "");
};
float(float key, float chr) SignKey = {      // 1: it took it
	if (!sp_done && sp_at && menu_open) { if (key == 27) MenuShow(0); return 1; }
	if (scr != SCR_SIGNIN || key == 512 || q_state != Q_IDLE) return 0;
	if (api_token != "") { if (key == 13 || key == 172) { api_retry = 0; Sound("tick"); return 1; } return 0; }
	if (si_state) { if (key == 127) { si_state = 0; Sound("back"); return 1; } return 0; }
	if (key == 9 || key == 128 || key == 129) { FldFocus(fld_on == "siemail" ? "sipass" : "siemail"); return 1; }
	if (key == 13 || key == 172) { SiLogin(); return 1; } if (key == 27) { FldFocus(""); return 0; } if (fld_on == "") FldFocus("siemail"); sg_hint = ""; FldKey(key, chr); return 1;
};
float(float k, string s, float f) SignPress = {
	if (k == SG_GO) { sg_discord = f; Sound("confirm"); if (mocked) si_state = 2; else SignInStart(); return 1; }
	if (k == SG_CANCEL) { si_state = 0; Sound("back"); return 1; } if (k == SG_OUT) { Sound("back"); SignOut(); return 1; } if (k == SG_LOG) { SiLogin(); return 1; }
	if (k == SG_COPY) { if (f) { clipboard_set(0, si_code); si_cocopied = ui_t; } else if (!WebOpen(strcat(si_url, "?code=", si_code))) si_copied = ui_t;      // (the page fills it in; who's signed in there still approves it)
		Sound("tick"); return 1; } return 0;
};
