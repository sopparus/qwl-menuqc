// settings.qc -- SETTINGS: the two cards, then every option ezQuake has (opts.qc: its own pages' tables)

const float SE_CHOOSE = 214;
const float SE_ROW = 215;
const float SE_DEC = 216;
const float SE_INC = 217;
const float SE_SLIDE = 218;
const float SE_ADV = 219;
const float SE_RESET = 220;
const float SE_WEB = 221;
const float SE_FILE = 222;

const float OPP = 80;      // a page's rows at most
float op_page, op_n, op_sel, op_bind, op_edit, op_drag, op_gfx, op_dx, op_dw, op_follow, op_adv_was, op_groups;
string op_k[OPP], op_lab[OPP], op_var[OPP], op_x[OPP], op_def[OPP], op_desc[OPP], op_subs, op_file;
float op_adv[OPP], op_lo[OPP], op_hi[OPP], op_step[OPP], op_grp[OPP];
float vs_w, vs_h, vs_hz, vs_bpp, vs_full, vs_ask, ov_w, ov_h, ov_hz, ov_bpp, ov_full;      // the video settings picked, and before them

void(float t) OptLoad = {      // category t's rows, off its strings
	local float i, a, g, sub; local string s;
	if (!op_subs) { OptRows(); op_gfx = -1; }
	op_page = t; op_n = 0; a = OptFirst(t); g = -1; op_subs = ""; op_adv_was = cvar("menu_advanced"); sub = 0;
	for (i = a; i < OptFirst(t + 1) && op_n < OPP; i++) {
		tokenizebyseparator(op_row[i], "|"); if (stof(argv(1)) && !op_adv_was) continue;
		s = argv(0); if (s == "-") { g++; op_subs = strcat(op_subs, op_subs == "" ? "" : "|", strtoupper(argv(2))); continue; }
		op_k[op_n] = s; op_adv[op_n] = stof(argv(1)); op_lab[op_n] = argv(2); op_var[op_n] = argv(3); op_lo[op_n] = stof(argv(4)); op_hi[op_n] = stof(argv(5)); op_step[op_n] = stof(argv(6)); op_x[op_n] = argv(7); op_grp[op_n] = max(g, 0); op_n++;
	}
	op_groups = g + 1; op_bind = -1; op_edit = -1; op_drag = -1; op_sel = -1; if (op_subs == "") op_subs = " ";
	for (i = 0; i < op_n; i++) { op_def[i] = ""; op_desc[i] = ""; s = op_k[i]; if (s != "k" && s != "u" && s != "a") { op_def[i] = cvar_defstring(op_var[i]); op_desc[i] = cvar_description(op_var[i]); } else if (s != "k") op_desc[i] = op_x[i]; if (s == "m" || s == "e") { op_hi[i] = tokenizebyseparator(op_x[i], "^"); op_hi[i] = (s == "e" ? op_hi[i] / 2 : op_hi[i]) - 1; } }
};
string(float i, float n) OptPart = { tokenizebyseparator(op_x[i], "^"); return argv(n); };
float(string v) IsOn = { return cvar(v) != 0; };
float() GfxNow = { if (op_gfx < 0) { local float d; d = cvar("cl_deadbodyfilter"); op_gfx = d == 0 ? 3 : d == 1 ? (cvar("cl_muzzleflash") ? 1 : 3) : 0; } return op_gfx; };
void() VidNow = { vs_w = cvar("vid_width"); vs_h = cvar("vid_height"); vs_hz = cvar("vid_displayfrequency"); vs_bpp = cvar("vid_colorbits"); vs_full = cvar("vid_fullscreen"); if (!vs_w) { local vector r; r = getresolution(-1, 1); vs_w = r_x; vs_h = r_y; } };
void() VidApply = { CvarPut("vid_width", ftos(vs_w)); CvarPut("vid_height", ftos(vs_h)); CvarPut("vid_displayfrequency", ftos(vs_hz)); CvarPut("vid_colorbits", ftos(vs_bpp)); CvarPut("vid_fullscreen", ftos(vs_full)); localcmd("vid_restart\n"); };
string(float i) OptText = {      // a row's value, in words
	local string k, v, s; local float n;
	k = op_k[i]; v = op_var[i];
	if (k == "u") {
		if (v == "AutoSW") return (cvar("w_switch") > 2 || !cvar("w_switch") || cvar("b_switch") > 2 || !cvar("b_switch")) ? "on" : "off";
		if (v == "AlwaysRun") return cvar("cl_forwardspeed") > 200 ? "on" : "off";
		if (v == "InvertMouse") return cvar("m_pitch") < 0 ? "on" : "off";
		if (v == "GFXPreset") return Part("fastest|faithful|high eyecandy|eyecandy", GfxNow());
		if (v == "Fpslimit") { n = cvar("cl_maxfps"); return n == 0 ? "no limit" : n == 72 ? "72 (old std)" : n == 77 ? "77 (standard)" : "custom"; }
		if (!vs_w) VidNow();
		if (v == "Resolution") { s = strcat(ftos(vs_w), "x", ftos(vs_h)); return vs_hz ? strcat(s, "@", ftos(vs_hz), "Hz") : s; }
		if (v == "BitDepth") return vs_bpp == 32 ? "32 bit" : vs_bpp == 16 ? "16 bit" : "use desktop settings";
		return vs_full ? "on" : "off";
	}
	if (k == "c") { n = cvar(v); return n < 0 ? "off" : Part("White|Brown|Lavender|Khaki|Red|Light Brown|Peach|Light Peach|Purple|Dark Purple|Tan|Green|Yellow|Blue|Orange|Bright Red|Black", min(n, 16)); }
	if (k == "m") return OptPart(i, bound(0, floor(cvar(v)), op_hi[i]));
	s = cvar_string(v);
	if (k == "e") { for (n = 0; n <= op_hi[i]; n++) if (strtolower(OptPart(i, n * 2 + 1)) == strtolower(s)) return OptPart(i, n * 2); return "custom"; }
	return s;
};
void(string n) OptFile = { op_file = n; FldSet("optfile", ""); OverSet("optfile"); FldFocus("optfile"); };
void(string v) OptAct = {
	if (v == "CL_Autotrack_f") localcmd("autotrack\n"); else if (v == "RendererRestart") localcmd("vid_restart\n"); else if (v == "Con_ToggleConsole_f") localcmd("toggleconsole\n");
	else if (v == "VideoApplySettings") { ov_w = cvar("vid_width"); ov_h = cvar("vid_height"); ov_hz = cvar("vid_displayfrequency"); ov_bpp = cvar("vid_colorbits"); ov_full = cvar("vid_fullscreen"); if (!vs_w) VidNow(); VidApply(); vs_ask = ui_t; OverSet("optvid"); }
	else if (v == "MOpt_LoadCfg") { localcmd("cfg_load\n"); Toast("SETTINGS RELOADED", "", 0); } else if (v == "MOpt_SaveCfg") { CfgCmd("cfg_save"); Toast("SETTINGS SAVED", "", 0); } else if (v == "DefaultConfig") localcmd("cfg_reset full\n");
	else if (v == "MOpt_CfgSaveAllOn") { CvarPut("cfg_backup", "1"); CvarPut("cfg_legacy_exec", "1"); CvarPut("cfg_save_aliases", "1"); CvarPut("cfg_save_binds", "1"); CvarPut("cfg_save_cmdline", "1"); CvarPut("cfg_save_cmds", "1"); CvarPut("cfg_save_cvars", "1"); CvarPut("cfg_save_unchanged", "1"); CvarPut("cfg_save_userinfo", "2"); }
	else OptFile(v);
};
void(float i, float d) OptStep = {
	local string k, v; local float n, m; local vector r;
	k = op_k[i]; v = op_var[i];
	if (k == "b") CvarPut(v, cvar(v) ? "0" : "1");
	else if (k == "a") OptAct(v);
	else if (k == "n" || k == "m" || k == "c") { n = cvar(v) + d * (op_step[i] ? op_step[i] : 1); if (n > op_hi[i] + 0.0001) { if (k == "n") return; n = op_lo[i]; } else if (n < op_lo[i] - 0.0001) { if (k == "n") return; n = op_hi[i]; } CvarPut(v, ftos(n)); }
	else if (k == "e") { m = -1; for (n = 0; n <= op_hi[i]; n++) if (strtolower(OptPart(i, n * 2 + 1)) == strtolower(cvar_string(v))) m = n; m += d; if (m > op_hi[i]) m = 0; if (m < 0) m = op_hi[i]; CvarPut(v, OptPart(i, m * 2 + 1)); }
	else if (k == "u") {
		if (v == "AutoSW") { k = OptText(i) == "on" ? "1" : "8"; CvarPut("w_switch", k); CvarPut("b_switch", k); }
		else if (v == "AlwaysRun") { k = cvar("cl_forwardspeed") > 200 ? "200" : "400"; CvarPut("cl_forwardspeed", k); CvarPut("cl_backspeed", k); CvarPut("cl_sidespeed", k); }
		else if (v == "InvertMouse") CvarPut("m_pitch", ftos(-cvar("m_pitch")));
		else if (v == "GFXPreset") { op_gfx = Mod(GfxNow() + d + 4, 4); localcmd(strcat("exec cfg/gfx_gl_", Part("fast|faithful|higheyecandy|eyecandy", op_gfx), ".cfg\n")); }
		else if (v == "Fpslimit") { n = cvar("cl_maxfps"); m = n == 0 ? 0 : n == 72 ? 1 : n == 77 ? 2 : -1; if (m >= 0) CvarPut("cl_maxfps", Part("0|72|77", Mod(m + d + 3, 3))); }
		else if (v == "Resolution") { m = -1; for (n = 0; n < 200; n++) { r = getresolution(n, 1); if (!r_x) break; if (r_x == vs_w && r_y == vs_h) m = n; } if (n) { m = m < 0 ? (d > 0 ? 0 : n - 1) : Mod(m + d + n, n); r = getresolution(m, 1); vs_w = r_x; vs_h = r_y; vs_hz = 0; } }
		else if (v == "BitDepth") vs_bpp = d > 0 ? (vs_bpp == 0 ? 16 : vs_bpp == 16 ? 32 : 0) : (vs_bpp == 0 ? 32 : vs_bpp == 16 ? 0 : 16);
		else vs_full = !vs_full;
	}
};
void() OptEnd = { if (op_edit >= 0 && op_edit < op_n) CvarPut(op_var[op_edit], Fld("optrow")); op_edit = -1; if (fld_on == "optrow") FldFocus(""); };
void(float i) OptGo = {      // its main action
	local string k; op_sel = i; k = op_k[i];
	if (k == "k") op_bind = i; else if (k == "s") { op_edit = i; FldSet("optrow", cvar_string(op_var[i])); FldFocus("optrow"); } else if (k != "n") OptStep(i, 1);
	Sound("tick");
};
void(float i) OptReset = { local string k; k = op_k[i]; if (k == "k") { local float n, j; n = tokenize(findkeysforcommand(op_var[i])); for (j = 0; j < n; j++) { tokenize(findkeysforcommand(op_var[i])); k = argv(0); if (stof(k) >= 0 && k != "") setkeybind(stof(k), ""); } } else if (k != "u" && k != "a") CvarPut(op_var[i], op_def[i]); };

// --- its controls

void(vector p, vector z, float on) OnOff = {
	Nine(p, z, 8, "rr-surface-3", C_WHITE, 0.8); Nine(V2(on ? p_x + z_x / 2 + 2 : p_x + 3, p_y + 3), V2(z_x / 2 - 5, z_y - 6), 6, on ? "rr-accent" : "rr-button-dark-hot", C_WHITE, 1);
	LabelIn(p, V2(z_x / 2, z_y), "OFF", 9, 0.25, CENTER, on ? C_DIM : C_WHITE); LabelIn(p + V2(z_x / 2, 0), V2(z_x / 2, z_y), "ON", 9, 0.25, CENTER, on ? C_WHITE : C_DIM);
};
void(vector p, vector z, float u, float hot) SliderTrack = { u = bound(0, u, 1); Nine(p, z, 3, "rr-surface-3", C_WHITE, 1); Nine(p, V2(max(6, z_x * u), z_y), 3, "rr-accent", C_WHITE, 1); Disc(p_x + z_x * u, p_y + z_y / 2, hot ? 8 : 7, C_WHITE, 1); };
void(vector p, vector z, float i, string s, float focus, float idd, float idi) Picker = {
	Nine(p, z, 8, "rr-surface-3", C_WHITE, focus ? 0.95 : 0.7); LabelIn(p + '28 0 0', z - '56 0 0', strtoupper(s), 10, 0.15, CENTER, C_WHITE);
	Hit(idd, p, V2(z_x * 0.4, z_y)); Hit(idi, p + V2(z_x * 0.6, 0), V2(z_x * 0.4, z_y)); ChevBtn(idd, p + V2(4, z_y / 2 - 11), 22, -1); ChevBtn(idi, p + V2(z_x - 26, z_y / 2 - 11), 22, 1);
};
string(float i, float j) BindName = {      // the j-th key of row i, "" none
	local float n; n = tokenize(findkeysforcommand(op_var[i])); if (j >= n || stof(argv(j)) < 0 || argv(j) == "") return ""; return strtoupper(keynumtostring(stof(argv(j))));
};
void(vector p, vector z, float i) OptRow = {
	local float id, ii, idd, focus, w, j, x, v; local vector c, cz; local string k, s;
	id = Do(SE_ROW, "", i); idd = Do(SE_DEC, "", i); ii = Do(SE_INC, "", i); focus = i == op_sel; k = op_k[i]; c = p + V2(z_x - 314, 6); cz = V2(300, z_y - 12);
	Nine(p, z, 8, focus ? "rr-surface-row-hot" : Hot(id) ? "rr-surface-row" : "rr-surface", C_WHITE, (focus || Hot(id)) ? 1 : 0.55); BodyIn(p + '18 0 0', V2(c_x - p_x - 30, z_y), op_lab[i], 13, LEFT, focus ? C_WHITE : C_FG); Hit(id, p, z);
	if (k == "b") { OnOff(c + '168 0 0', V2(132, cz_y), IsOn(op_var[i])); Hit(ii, c + '168 0 0', V2(132, cz_y)); }
	else if (k == "n") {
		v = cvar(op_var[i]); SliderTrack(c + V2(0, cz_y / 2 - 3), V2(230, 6), (v - op_lo[i]) / (op_hi[i] - op_lo[i]), focus); tf = F_DISP; ttr = 0.02; TextIn(c, cz, op_step[i] >= 1 ? ftos(floor(v + 0.5)) : Fixed(v, 2), 13, RIGHT, C_WHITE); id = Do(SE_SLIDE, "", i); Hit(id, V2(c_x - 8, p_y), V2(246, z_y));
		if (op_drag == i) { op_dx = c_x; op_dw = 230; v = op_lo[i] + (op_hi[i] - op_lo[i]) * Clamp01((ui_mouse_x / ui_v - c_x) / 230); if (op_step[i]) v = op_lo[i] + op_step[i] * floor((v - op_lo[i]) / op_step[i] + 0.5); if (fabs(v - cvar(op_var[i])) > 0.0001) CvarPut(op_var[i], ftos(v)); }
	}
	else if (k == "m" || k == "e" || k == "u" || k == "c") { Picker(c, cz, i, OptText(i), focus, idd, ii); }
	else if (k == "a") { Nine(c + '168 0 0', V2(132, cz_y), 8, Hot(ii) ? "rr-accent-hot" : "rr-accent", C_WHITE, 1); LabelIn(c + '168 0 0', V2(132, cz_y), "RUN", 9, 0.25, CENTER, C_WHITE); Hit(ii, c + '168 0 0', V2(132, cz_y)); }
	else if (k == "k") {
		if (op_bind == i) { Nine(c + '120 0 0', V2(180, cz_y), 8, "rr-accent-dim", C_WHITE, 1); Nine(c + '120 0 0', V2(180, cz_y), 8, "rim-accent", C_WHITE, 0.55 + 0.45 * sin(ui_t * 6)); LabelIn(c + '120 0 0', V2(180, cz_y), "PRESS A KEY", 9, 0.25, CENTER, C_HOT); return; }
		x = c_x + cz_x; focus = 0;
		for (j = 1; j >= 0; j--) { s = BindName(i, j); if (s == "") continue; focus = 1; w = max(44, LabelW(s, 9, 0.12) + 22); x -= w; Nine(V2(x, c_y), V2(w, cz_y), 6, "rr-surface-3", C_WHITE, 1); Fill(V2(x + 4, c_y + cz_y - 3), V2(w - 8, 2), C_BLACK, 0.353); LabelIn(V2(x, c_y), V2(w, cz_y - 2), s, 9, 0.12, CENTER, C_WHITE); x -= 6; }
		if (!focus) LabelIn(c, cz, "UNBOUND", 9, 0.25, RIGHT, C_DIM);
	}
	else if (op_edit == i && fld_on == "optrow") Field("optrow", c, cz, "");
	else { if (op_edit == i) OptEnd(); Nine(c, cz, 8, "rr-surface", C_WHITE, 1); TBody(); s = OptText(i); BodyIn(c + '12 0 0', cz, Fit(s, 12, 276), 12, LEFT, C_WHITE); }
};
void(vector p, vector z, float i) OptHelp = {
	local float x, y, w; local string s, k;
	Nine(p, z, 16, "rr-surface-grad", C_WHITE, 1); if (i < 0 || i >= op_n) return;
	x = p_x + 24; y = p_y + 24; w = z_x - 48; k = op_k[i]; Fill(V2(x, y - 1), V2(3 * W, CapH(14 * W) + 2), C_ACCENT, 1); Label(V2(x + 13 * W, y), "ABOUT THIS SETTING", 14 * W, 0.25, C_WHITE); y += 34; HeadIn(V2(x, y), V2(w, CapH(22)), strtoupper(op_lab[i]), 22, LEFT, C_WHITE); y += 40;
	if (k != "u" && k != "a") { Label(V2(x, y), k == "k" ? "COMMAND" : "VARIABLE", 8, 0.3, C_DIM); TBody(); TextAt(V2(x, y + 16), op_var[i], 13, C_HOT); if (k != "k") { Label(V2(x + w * 0.55, y), "DEFAULT", 8, 0.3, C_DIM); TBody(); TextAt(V2(x + w * 0.55, y + 16), op_def[i], 13, C_FG); } y += 44; }
	Fill(V2(x, y), V2(w, 1), C_WHITE, 0.086); y += 18; TBody(); Para(V2(x, y), op_desc[i] == "" ? "No description for this one yet." : op_desc[i], 12, w, 19, C_FG2);
	s = k == "k" ? "ENTER  REBIND      BACKSPACE  UNBIND" : k == "s" ? "ENTER  EDIT, ENTER AGAIN TO SAVE" : k == "a" ? "ENTER  RUN" : "LEFT / RIGHT  CHANGE      BACKSPACE  DEFAULT"; Label(V2(x, p_y + z_y - 70), s, 8, 0.2, C_DIM);
	if (k != "a" && k != "k") Button(Do(SE_RESET, "", i), V2(x, p_y + z_y - 58), V2(w, 34), BTN_MUTED, "RESET TO DEFAULT");
};

// --- the two cards

void(string n) FieldEnter;
void(string path) OpenSite = { if (!WebOpen(strcat(ApiBase(), path))) Toast("LINK COPIED", "Paste it in your browser.", 0); };

void(float x, float y, float w, float t, vector c) ChBar = { Fill(V2(x + t / 2, y - t / 2), V2(max(0, w - t), t), c, 1); Disc(x + t / 2, y, t / 2, c, 1); Disc(x + w - t / 2, y, t / 2, c, 1); };
void(vector p, vector z) ChEasy = {
	local float x, w, y, mh, mw; local vector tr, lit, kn;
	x = p_x + z_x * 0.64; w = z_x * 0.44; mh = z_y * 1.1; mw = mh * 396 / 416; tr = Mix(C_S2, C_S3, 0.6); lit = Mix(C_S2, C_DIM, 0.13); kn = Mix(C_S2, C_WHITE, 0.13);
	Clip(p + '2 2 0', z - '4 4 0'); PicT(V2(p_x + z_x - mw * 0.55, p_y + (z_y - mh) / 2), V2(mw, mh), "logo-mark-white", Mix(C_S2, C_ACCENT, 0.05), 1);
	y = p_y + z_y * 0.24; ChBar(x, y, w, 12, tr); ChBar(x, y, w * 0.62, 12, lit); Disc(x + w * 0.62, y, 16, kn, 1); y += z_y * 0.17; ChBar(x, y, 76, 36, lit); Disc(x + 58, y, 13, kn, 1); ChBar(x + 96, y, w - 96, 12, tr);
	y += z_y * 0.17; ChBar(x, y, 76, 36, tr); Disc(x + 18, y, 13, kn, 1); ChBar(x + 96, y, w * 0.7 - 96, 12, tr); y += z_y * 0.17; ChBar(x, y, w, 12, tr); ChBar(x, y, w * 0.3, 12, lit); Disc(x + w * 0.3, y, 16, kn, 1); ClipEnd();
};
void(vector p, vector z) ChRaw = {
	local float i, x, y, w, g, r;
	if (op_page != 0 || !op_subs) OptLoad(0);
	x = p_x + z_x * 0.56; w = z_x * 0.62; y = p_y + 18; g = -1; r = 0; Clip(p + '2 2 0', z - '4 4 0');
	for (i = 0; i < op_n && y < p_y + z_y; i++) {
		if (op_grp[i] != g && i) { g = op_grp[i]; y += 10; LabelIn(V2(x, y), V2(w, 34), Part(op_subs, g), 11, 0.2, LEFT, Mix(C_S2, C_FG2, 0.2)); y += 34; }
		if (!Mod(r, 2)) Fill(V2(x - 10, y), V2(w + 10, 34), Mix(C_S2, C_S3, 0.25), 1); r++; BodyIn(V2(x, y), V2(w, 34), op_lab[i], 18, LEFT, Mix(C_S2, C_FG2, 0.2)); BodyIn(V2(x, y), V2(w - 12, 34), (op_k[i] == "k" || op_k[i] == "u") ? "" : op_k[i] == "b" ? (cvar(op_var[i]) ? "on" : "off") : cvar_string(op_var[i]), 18, RIGHT, Mix(C_S2, C_WHITE, 0.2)); y += 34;
	}
	ClipEnd();
};
string() SiteHost = { local string s; local float i; s = ApiBase(); i = strstrofs(s, "//"); return i >= 0 ? substring(s, i + 2, 200) : s; };
void() SetChoose = {
	local float w, x, y, i, id, o; local vector p, z; local string s;
	w = min(600, (CW - 2 * Margin() - 32) / 2); x = (CW - 2 * w - 32) / 2; y = BAR_H + (PB - BAR_H - 360) / 2; z = V2(w, 360);
	for (i = 0; i < 2; i++) {
		p = V2(x + i * (w + 32), y); id = Do(SE_CHOOSE, "", i); o = PushA(HeadIn_(1 + i, 0.06, 0.5)); Grow(id, p, z); Nine(p, z, 10, "rr-surface-2", C_WHITE, 1); if (i) ChRaw(p, z); else ChEasy(p, z);
		Label(p + '36 36 0', i ? "EVERYTHING EZQUAKE HAS" : "RECOMMENDED", 9, 0.25, i ? C_FG2 : C_ACCENT); Head(p + '36 66 0', i ? "NO, TAKE ME TO" : "SET UP YOUR QUAKE", 34, C_WHITE); Head(p + '36 112 0', i ? "THE FULL EXPERIENCE" : "QWLEAGUE STYLE!", 34, i ? C_WHITE : C_ACCENT);
		TBody(); Para(p + '36 176 0', i ? "Every setting ezQuake has, as ezQuake has them, the advanced ones too." : "Your player, your controls and how the game looks, the settings that matter, with a live preview of the game as you change them. Nothing is written to your config until you save.", 14, (w - 72) * 0.6, 22, C_FG2); Hit(id, p, z); GrowEnd(); PopA(o);
	}
	o = PushA(HeadIn_(3, 0.06, 0.5)); s = strcat("ACCOUNT SETTINGS ON ", strtoupper(SiteHost())); w = LabelW(s, 10, 0.2); i = LabelW("SIGN OUT", 10, 0.2); id = Do(SE_WEB, "", 0); x = (CW - w) / 2; Label(V2(x, y + 392), s, 10, 0.2, Hot(id) ? C_WHITE : C_FG2); Hit(id, V2(x - 12, y + 380), V2(w + 24, CapH(10) + 24)); Tip(id, "Your email, password, sign-ins and profile, on the website.");
	Label(V2((CW - i) / 2, y + 392 + CapH(10) + 26), "SIGN OUT", 10, 0.2, Hot(H_SIGNOUT) ? C_WHITE : C_DIM); Hit(H_SIGNOUT, V2((CW - i) / 2 - 12, y + 394 + CapH(10) + 14), V2(i + 24, CapH(10) + 24)); PopA(o); sc_max = 0;
};

// --- the page

string() SettingsTabs = { return se_choose ? "" : "PLAYER|GRAPHICS|VIEW|CONTROLS|MISC|SYSTEM|CONFIG|VOICE"; };
string() SettingsSubs = { local float t; if (se_choose) return ""; t = pg_tab[SCR_SETTINGS]; if (t >= 7) return ""; if (t != op_page || !op_subs) OptLoad(t); return op_subs == " " ? "" : op_subs; };
void() VoiceSettings;
void() SettingsPage = {
	local float x, y, y0, w, i, t, a, v, slot, id, g, o, show; local vector p, z;
	if (se_choose) { SetChoose(); return; }
	t = pg_tab[SCR_SETTINGS]; if (t >= 7) { VoiceSettings(); return; }
	if (t != op_page || op_adv_was != cvar("menu_advanced") || !op_subs) OptLoad(t); if (pg_sub[SCR_SETTINGS] >= op_groups) pg_sub[SCR_SETTINGS] = 0; g = pg_sub[SCR_SETTINGS];
	if (op_sel < 0 || op_grp[op_sel] != g) { op_sel = -1; for (i = op_n - 1; i >= 0; i--) if (op_grp[i] == g) op_sel = i; }
	x = Margin(); y0 = SUB_END + 22; w = min(420, (CW - 2 * x) * 0.3); p = V2(CW - x - w, y0); id = Do(SE_ADV, "", 0); o = PushA(HeadIn_(0, 0, 0.6));
	Nine(p, V2(w, 34), 8, "rr-surface-3", C_WHITE, 0.8); LabelIn(p + '14 0 0', V2(200, 34), "ADVANCED", 9, 0.2, LEFT, C_FG2); OnOff(p + V2(w - 116, 4), '112 26 0', IsOn("menu_advanced")); Hit(id, p, V2(w, 34)); PopA(o); show = op_sel;
	z = V2(CW - 2 * x - w - 24, 40); y = y0 - sc_pos; slot = 0;
	if (op_follow) { op_follow = 0; a = 0; for (i = 0; i < op_sel; i++) a += op_grp[i] == g; a *= 44; if (a < sc_to) sc_to = max(0, a - 56); else if (a + 40 > sc_to + PB - 22 - y0) sc_to = a + 48 - (PB - 22 - y0); }
	for (i = 0; i < op_n; i++) {
		if (op_grp[i] != g) continue;
		v = min(Clamp01((y - y0 + 28) / 28), Clamp01((PB - 22 - y) / 40));
		if (v > 0.01) { a = HeadIn_(2 + min(slot, 14), 0.03, 0.5); o = PushA(v * a); if (v < 0.9) ui_inert = 1; OptRow(V2(x + 30 * (1 - a), y), z, i); ui_inert = 0; PopA(o); slot++; if (ui_mouse_y / ui_v >= y && ui_mouse_y / ui_v < y + 40 && ui_mouse_x / ui_v >= x && ui_mouse_x / ui_v < x + z_x && over == "") show = i; }
		y += 44;
	}
	sc_max = max(0, y + sc_pos - (PB - 22)); Thumb(V2(x + z_x + 8, y0), V2(4, PB - 22 - y0), sc_pos, sc_max);
	a = HeadIn_(3, 0.06, 0.6); o = PushA(a); OptHelp(V2(CW - x - w + 20 * (1 - a), y0 + 48), V2(w, PB - 22 - y0 - 48), show); PopA(o);
};
void() SetupOpen;
float(float k, float f) SettingsPress = {
	if (k == SE_CHOOSE) { if (f) { se_choose = 0; ViewNew(); Sound("tick"); Sound("whoosh"); } else SetupOpen(); }
	else if (k == SE_ROW) { if (op_edit >= 0 && op_edit != f) OptEnd(); if (op_k[f] == "k" || op_k[f] == "s") OptGo(f); else op_sel = f; }
	else if (k == SE_DEC || k == SE_INC) { op_sel = f; OptStep(f, k == SE_INC ? 1 : -1); Sound("tick"); }
	else if (k == SE_SLIDE) { op_sel = f; op_drag = f; }
	else if (k == SE_ADV) { CvarPut("menu_advanced", IsOn("menu_advanced") ? "0" : "1"); Sound("tick"); }
	else if (k == SE_RESET) { OptReset(f); Sound("tick"); }
	else if (k == SE_WEB) { OpenSite("/settings"); Sound("tick"); }
	else if (k == SE_FILE) { if (f == 0) { VidNow(); OverSet(""); } else if (f == 1) { vs_w = ov_w; vs_h = ov_h; vs_hz = ov_hz; vs_bpp = ov_bpp; vs_full = ov_full; VidApply(); OverSet(""); } else FieldEnter("optfile"); Sound("tick"); }
	else return 0;
	return 1;
};
float(string n) SettingsEnter = {
	local string s;
	if (n == "optrow") { OptEnd(); Sound("tick"); return 1; }
	if (n != "optfile") return 0;
	s = Fld("optfile"); if (s == "" || !Clean(s, "._-/")) return 1;
	if (op_file == "MOpt_ExportConfig") CfgCmd(strcat("cfg_save ", s)); else localcmd(strcat(op_file == "MOpt_ImportConfig" ? "cfg_load " : "exec cfg/", s, "\n")); Toast(op_file == "MOpt_ExportConfig" ? "CONFIG EXPORTED" : op_file == "MOpt_ImportConfig" ? "CONFIG IMPORTED" : "SCRIPT RUN", s, 0); FldFocus(""); OverSet(""); return 1;
};
float(float key) SettingsKey = {      // 1: it took it
	if (scr != SCR_SETTINGS || se_choose || over != "" || pg_tab[scr] >= 7) return 0;
	if (op_bind >= 0) { if (key != K_ESC) setkeybind(key, op_var[op_bind]); op_bind = -1; Sound("tick"); return 1; }
	if (fld_on != "" || key == K_MOUSE1 || op_sel < 0) return 0;
	if (key == K_UP || key == K_DOWN) { local float i; i = op_sel + (key == K_UP ? -1 : 1); if (i >= 0 && i < op_n) if (op_grp[i] == pg_sub[scr]) op_sel = i; op_follow = 1; return 1; }
	if (key == K_LEFT || key == K_RIGHT) { OptStep(op_sel, key == K_RIGHT ? 1 : -1); Sound("tick"); return 1; }
	if (key == K_ENTER || key == 172 || key == K_SPACE) { OptGo(op_sel); return 1; }
	if (key == K_BACK || key == 148) { OptReset(op_sel); Sound("tick"); return 1; }
	return 0;
};
void(float k) OptFileBox = {
	DlgBtn(Do(SE_FILE, "", 2), BTN_PRIMARY, "GO"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "BACK"); DialogBegin(460 * W, 44 * W, "CONFIG", op_file == "MOpt_ExportConfig" ? "EXPORT CONFIG" : op_file == "MOpt_ImportConfig" ? "IMPORT CONFIG" : "LOAD SCRIPT", C_ACCENT, k); Field("optfile", dg_p, V2(dg_z_x, 40 * W), "The file's name"); DialogEnd();
};
void(float k) OptVidBox = {
	local float left; left = ceil(15 - (ui_t - vs_ask)); if (left <= 0) { SettingsPress(SE_FILE, 1); return; }
	DlgBtn(Do(SE_FILE, "", 0), BTN_PRIMARY, "KEEP"); DlgBtn(Do(SE_FILE, "", 1), BTN_MUTED, "NO"); DialogBegin(460 * W, 24 * W, "VIDEO", "KEEP THESE SETTINGS?", C_ACCENT, k); Para(dg_p, strcat("Back to the ones before in ", ftos(left), " s."), 14 * W, dg_z_x, 21 * W, C_FG2); DialogEnd();
};
