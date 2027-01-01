// setup3.qc -- SET UP YOUR QUAKE's VIEW, WORLD and EFFECTS beside the live preview, VOICE, CONFIGS, and the page

string lk_sl = "r_drawviewmodel 0 1 0 1 2|fov 70 140 10 140 0|crosshairsize 0.05 3 0.05 20 2|gl_gamma 0.3 1.5 0.3 3 2|gl_contrast 1 2 1 3 2|r_explosionLight 0 1 0 1 2|r_rocketLight 0 1 0 1 2|v_damagecshift 0 1 0 1 2|v_quadcshift 0 1 0 1 2|v_contentblend 0 1 0 1 2|cl_fakeshaft 0 1 0 1 2";
string lk_pk = "crosshaircolor|r_wallcolor|r_floorcolor|r_skycolor|r_watercolor|r_lavacolor";
vector lk_h[6]; string lk_ht[6]; float pv_on, pv_t, pv_walk, pv_hole; string pv_map; vector pv_p, pv_z;
const float CHM = 64; float ch_im_n; string ch_im[CHM];

string(string v) IsNow = { return strcat(v, " ", cvar_string(v)); };
void(vector p, float h, string s) RowLab = { LabelIn(p, V2(70, h), s, 9, 0.2, LEFT, C_FG2); };
void(vector p, float w, float k) SlRow = {
	local float lo, hi, v, u, id; local string n, r; local vector t; tokenize(Part(lk_sl, k)); n = argv(0); lo = stof(argv(1)); hi = stof(argv(2)); r = strcat(argv(3), " to ", argv(4)); u = stof(argv(5)); v = cvar(n); t = p + '0 14 0'; id = Do(SU_DRAG, "", 100 + k);
	if (SuDrag(100 + k, p - '10 0 0', V2(w - 60, 34))) { v = lo + (hi - lo) * Clamp01((DragU() * (w - 60) - 10) / (w - 80)); SuSet(n, Fixed(v, u)); if (k == 8) { SuSet("v_pentcshift", Fixed(v, u)); SuSet("v_ringcshift", Fixed(v, u)); SuSet("v_suitcshift", Fixed(v, u)); } }
	lo = Clamp01((v - lo) / (hi - lo)); w -= 80; Nine(t, V2(w, 6), 3, "rr-surface-3", C_WHITE, 1); Nine(t, V2(max(6, w * lo), 6), 3, "rr-accent", C_WHITE, 1); Disc(t_x + w * lo, t_y + 3, 9, C_WHITE, 1); n = strcat(n, " ", ftos(v)); Tip(id, strcat(n, k == 8 ? "  -  and v_pentcshift, v_ringcshift, v_suitcshift with it" : k == 1 ? "  -  measured on a 4:3 screen: a wide one shows more at the sides" : ""));
	SuField(p + V2(w + 16, 0), '64 34 0', 10 + k, ftos(v)); if (su_fi != 10 + k) Tip(DYN + act_n - 1, strcat(n, "  -  anything from ", r));
};
void(vector p, float w, float h, string cv, string labs, string vals, string says) LkChips = {      // a setting's values, a chip each
	local float i, n, cw, v, id; n = Parts(labs); cw = (w - (n - 1) * 6) / n; v = cvar(cv);
	for (i = 0; i < n; i++) { id = Do(SU_VAL, strcat(cv, "|", Part(vals, i)), 0); SuChip(p + V2(i * (cw + 6), 0), V2(cw, h), id, Part(labs, i), stof(Part(vals, i)) == v); Tip(id, strcat(cv, " ", Part(vals, i), says == "" ? "" : strcat("  -  ", Part(says, i)))); }
};
void(vector p, vector z, float k, float on) LkPick = {
	local float o; local string cv, s; local vector h; cv = Part(lk_pk, k); s = cvar_string(cv); if (lk_ht[k] != s) { lk_ht[k] = s; lk_h[k] = ToHSV(RGBOf(s)); }
	o = PushA(on ? 1 : 0.3); if (!on) ui_inert = 1; h = Picker3(150 + k * 2, p, z, p + V2(0, z_y + 10), lk_h[k]); ui_inert = 0; PopA(o); if (on && (su_drag == 150 + k * 2 || su_drag == 151 + k * 2)) { lk_h[k] = h; s = RGBStr(HSV(h)); SuSet(cv, s); lk_ht[k] = s; }
};
void(vector p, vector z, string cv, string label) LkSw = { local float id; id = Do(SU_SW, cv, 0); SuSwitch(p, z, id, label, cvar(cv) != 0); Tip(id, IsNow(cv)); };
void(vector p, float w, float h, string title) LkCard = { Box(p, V2(w, h), C_BOX); Head(p + '18 18 0', title, 18, C_WHITE); };

// --- the crosshairs, as the engine draws them

vector xh_o, xh_c; float xh_u, xh_a;
void(float x, float y, float w, float h) XhDot = { drawfill(xh_o + V2(x, y) * xh_u, V2(w, h) * xh_u, xh_c, xh_a, 0); };
void(vector c, float sz, float st) XhDraw = {      // the style as the engine makes it (its grid by crosshairscale), sz across, a texel's middle on c, in the player's colour
	local float i, n, m; xh_c = RGBOf(cvar_string("crosshaircolor")); xh_a = bound(0, cvar("crosshairalpha"), 1) * ui_alpha; n = pow(2, 3 + bound(0, floor(cvar("crosshairscale")), 5)); m = n / 2 - 1; xh_u = sz * ui_v / n; xh_o = SP(c) - V2(m + 0.5, m + 0.5) * xh_u;
	if (st == 1) { QText(c - V2(sz / 2, sz / 2), sz, sz + 1, "+"); return; }
	if (st == 2) for (i = 0; i < n; i += 2) { if (i != m) XhDot(m, i, 1, 1); XhDot(i, m, 1, 1); }
	else if (st == 3) { i = floor(n / 8); XhDot(m - i, m, 2 * i + 1, 1); XhDot(m, m - i, 1, i); XhDot(m, m + 1, 1, i); }
	else if (st == 4) XhDot(m, m, 1, 1);
	else if (st == 5) { for (i = 0; i < n; i++) if (i < m - 1 || i > m + 1) { XhDot(i, i, 1, 1); XhDot(n - 1 - i, i, 1, 1); } }
	else { XhDot(m, m, 1, 1); XhDot(2, 0, n - 5, 1); XhDot(0, 2, 1, n - 5); XhDot(2, n - 2, n - 5, 1); XhDot(n - 2, 2, 1, n - 5); }
};
string xh_im; float xh_w;
float(string s) XhWide = { if (s != xh_im) { local vector v; xh_im = s; v = drawgetimagesize(strcat("crosshairs/", s, ".png")); xh_w = v_x; } return xh_w; };      // how many pixels a crosshair picture has across (asked once: it reads the file)
void(vector c, float sz, string s) XhPic = { drawpic(SP(c - V2(sz / 2, sz / 2)), strcat("crosshairs/", s, ".png"), SZ(V2(sz, sz)), RGBOf(cvar_string("crosshaircolor")), bound(0, cvar("crosshairalpha"), 1) * ui_alpha, 0); };
void() XhList = {      // the pictures there are, by name, each once
	local float h, i, n, k, m, x; local string s; ch_im_n = 0;
	for (k = 0; k < 3; k++) {
		h = search_begin(strcat("crosshairs/*.", Part("png|tga|jpg", k)), 8, 1); if (h < 0) continue; n = search_getsize(h);
		for (i = 0; i < n; i++) {
			s = search_getfilename(h, i); s = substring(s, 11, strlen(s) - 15); if (s == "" || ch_im_n >= CHM) continue;
			for (m = 0; m < ch_im_n && strcasecmp(ch_im[m], s) < 0; m++) {} if (m < ch_im_n && !strcasecmp(ch_im[m], s)) continue; for (x = ch_im_n; x > m; x--) ch_im[x] = ch_im[x - 1]; ch_im[m] = s; ch_im_n++;
		}
		search_end(h);
	}
};
void(vector p, vector z) XhGrid = {
	local float cols, n, i, k, id, st, on, tot; local vector c; local string im, s; if (ch_im_n < 0) XhList(); im = cvar_string("crosshairimage"); st = cvar("crosshair"); if (st == 6) st = 7; cols = max(1, floor((z_x + 6) / 56)); n = 7 + ch_im_n; tot = ceil(n / cols) * 56 - 6; Clip(p, z);
	for (i = 0; i < n; i++) {
		c = p + V2(Mod(i, cols) * 56, floor(i / cols) * 56 - su_whp[3]); if (c_y + 50 < p_y || c_y > p_y + z_y) continue; k = i == 6 ? 7 : i; s = i < 7 ? "" : ch_im[i - 7]; on = i < 7 ? im == "" && st == k : !strcasecmp(im, s); id = Do(SU_LOOK, s, i < 7 ? 20 + k : 30); Nine(c, '50 50 0', 8, Hot(id) ? "rr-surface-2" : "rr-surface", C_WHITE, 1); if (on) Nine(c, '50 50 0', 8, "rim-accent", C_WHITE, 1);
		if (!i) LabelIn(c, '50 50 0', "NONE", 8, 0.3, CENTER, C_DIM); else if (i < 7) XhDraw(c + '25 25 0', 18, k); else XhPic(c + '25 25 0', 18, s); Hit(id, c, '50 50 0'); Tip(id, i < 7 ? strcat("crosshair ", ftos(k), i ? "" : "  -  none") : strcat("crosshairimage ", s, "  -  crosshairs/", s));
	}
	ClipEnd(); SuWheel(3, p, z, tot - z_y); SuBar(p - '2 0 0', z, su_whp[3], tot - z_y);
};

// --- the columns: each returns where it ends

float(vector p, float w, float foot) ColView = {
	local float iw, x, r, i, ok, u, id; local vector c; x = p_x + 18; iw = w - 36; r = iw - 70; u = 30 + 16 + 34 + 16 + 94 + 18;
	LkCard(p, w, 106, "WEAPON"); RowLab(V2(x, p_y + 54), 34, "OPACITY"); SlRow(V2(x + 70, p_y + 54), r, 0); p_y += 122; LkCard(p, w, 106, "FIELD OF VIEW"); RowLab(V2(x, p_y + 54), 34, "DEGREES"); SlRow(V2(x + 70, p_y + 54), r, 1); p_y += 122;
	foot = max(foot, p_y + 54 + 50 + 16 + u); LkCard(p, w, foot - p_y, "CROSSHAIR"); RowLab(V2(x, p_y + 54), 20, "STYLE"); XhGrid(V2(x + 70, p_y + 54), V2(r, foot - u - 16 - p_y - 54)); c = V2(x, foot - u); RowLab(c, 30, "SCALE"); ok = (cvar_string("crosshairimage") == "" && cvar("crosshair") >= 2); iw = (r - 18) / 4;
	for (i = 0; i < 4; i++) { id = Do(ok ? SU_VAL : A_NONE, strcat("crosshairscale|", ftos(i)), 0); iw = (r - 18) / 4; Nine(c + V2(70 + i * (iw + 6), 0), V2(iw, 30), 8, (ok && cvar("crosshairscale") == i) ? "rr-accent" : (ok && Hot(id)) ? "rr-surface-3" : "rr-surface", C_WHITE, ok ? 1 : 0.5); LabelIn(c + V2(70 + i * (iw + 6), 0), V2(iw, 30), Part("8X8|16X16|32X32|64X64", i), 9, 0.3, CENTER, !ok ? C_DIM : cvar("crosshairscale") == i ? C_WHITE : C_FG2); Hit(id, c + V2(70 + i * (iw + 6), 0), V2(iw, 30)); Tip(id, ok ? strcat("crosshairscale ", ftos(i), "  -  a ", Part("8x8|16x16|32x32|64x64", i), " grid: each step twice as big, and sharper") : "crosshairscale: only for the built-in crosshairs (2 and up): a picture is drawn at its own size, the + is a letter. Use SIZE."); }
	c_y += 46; RowLab(c, 34, "SIZE"); SlRow(c + '70 0 0', r, 2); c_y += 50; RowLab(c, 30, "COLOUR"); LkPick(c + '70 0 0', V2(r, 72), 0, 1); return foot;
};
float(vector p, float w) ColWorld = {
	local float iw, df, pw, m, i, id; local vector c; local string s; iw = w - 36; pw = (iw - 16) / 2; df = cvar("r_drawflat");
	LkCard(p, w, 282, "TEXTURES"); c = p + '18 54 0'; SuLab(c, "DETAIL"); LkChips(c + '0 22 0', iw, 32, "gl_picmip", "SHARP|1|2|3|4|5|BLURRY", "0|1|2|3|4|5|6", "textures at full detail|textures at 1/2 of their detail|textures at 1/4 of their detail|textures at 1/8 of their detail|textures at 1/16 of their detail|textures at 1/32 of their detail|textures at 1/64 of their detail"); TBody(); TextAt(c + '0 62 0', Fit("Blurrier walls make the players stand out from them.", 11, iw), 11, C_DIM);
	SuLab(c + '0 92 0', "MIPTEX LEVEL"); LkChips(c + '0 114 0', iw, 30, "gl_miptexLevel", "0|1|2|3", "0|1|2|3", "the map's textures at full detail|the map's textures a level down (as software Quake's d_mipcap)|...two levels down|...three levels down (no effect on external 24-bit textures)"); SuLab(c + '0 158 0', "FILTERING"); s = strtoupper(cvar_string("gl_texturemode"));
	for (i = 0; i < 2; i++) { id = Do(SU_VAL, i ? "gl_texturemode|GL_NEAREST_MIPMAP_NEAREST" : "gl_texturemode|GL_LINEAR_MIPMAP_LINEAR", 0); SuChip(c + V2(i * ((iw - 6) / 2 + 6), 180), V2((iw - 6) / 2, 30), id, i ? "PIXELATED" : "SMOOTH", s == (i ? "GL_NEAREST_MIPMAP_NEAREST" : "GL_LINEAR_MIPMAP_LINEAR")); Tip(id, i ? "gl_texturemode GL_NEAREST_MIPMAP_NEAREST  -  every texel a square up close" : "gl_texturemode GL_LINEAR_MIPMAP_LINEAR  -  smooth up close and far off"); } p_y += 298;
	LkCard(p, w, 126 + (df ? 176 : 0), "FLAT COLOURS"); c = p + '18 54 0'; SuLab(c, "SURFACES"); LkChips(c + '0 22 0', iw, 32, "r_drawflat", "OFF|WALLS|FLOORS|BOTH", "0|3|2|1", "off|WALLS in a colour|FLOORS in a colour|BOTH in a colour");
	if (df) { SuLab(c + '0 68 0', "LOOK"); LkChips(c + '0 90 0', iw, 30, "r_drawflat_mode", "SHADED|TINTED|BRIGHT", "0|1|2", "The colour, lit as the map is.|The textures, tinted with the colour.|The colour at full light: the same everywhere."); SuLab(c + '0 134 0', "WALLS"); SuLab(c + V2(pw + 16, 134), "FLOORS"); LkPick(c + '0 152 0', V2(pw, 56), 1, df == 1 || df == 3); LkPick(c + V2(pw + 16, 152), V2(pw, 56), 2, df == 1 || df == 2); } p_y += 142 + (df ? 176 : 0);
	m = cvar("r_fastsky") != 0; i = cvar("r_fastturb") != 0; LkCard(p, w, 154 + (m ? 102 : 0) + (i ? 102 : 0), "SKY AND LIQUIDS"); c = p + '18 54 0'; LkSw(c, V2(iw, 36), "r_fastsky", "PLAIN SKY"); c_y += 36; if (m) { SuLab(c + '0 14 0', "SKY COLOUR"); LkPick(c + '0 32 0', V2(iw, 48), 3, 1); c_y += 102; } c_y += 10; LkSw(c, V2(iw, 36), "r_fastturb", "FLAT WATER, LAVA AND SLIME"); c_y += 36; if (i) { SuLab(c + '0 14 0', "WATER"); SuLab(c + V2(pw + 16, 14), "LAVA"); LkPick(c + '0 32 0', V2(pw, 48), 4, 1); LkPick(c + V2(pw + 16, 32), V2(pw, 48), 5, 1); } p_y += 170 + (m ? 102 : 0) + (i ? 102 : 0);
	LkCard(p, w, 198, "BRIGHTNESS"); c = p + '18 54 0'; SuLab(c + '0 10 0', "GAMMA   (LOWER: BRIGHTER)"); SlRow(c + '0 22 0', iw, 3); SuLab(c + '0 80 0', "CONTRAST"); SlRow(c + '0 92 0', iw, 4); return p_y + 198;
};
void(vector p, float w, string cv, float n) LightCols = {
	local float i, k, sw, now, id; local vector q; now = cvar(cv); sw = (w - (n - 1) * 6) / n;
	for (i = 0; i < n; i++) { q = p + V2(i * (sw + 6), 0); id = Do(SU_VAL, strcat(cv, "|", ftos(i)), 0); if (i == 8) for (k = 0; k < 8; k++) Fill(q + V2(3 + k * (sw - 6) / 8, 3), V2((sw - 6) / 8 + 0.5, 20), RGBOf(Part("255 214 140|230 40 40|50 90 255|170 60 220|60 200 70|240 220 50|50 220 230|245 245 245", k)), 1); else Fill(q + '3 3 0', V2(sw - 6, 20), RGBOf(Part("255 214 140|230 40 40|50 90 255|170 60 220|60 200 70|240 220 50|50 220 230|245 245 245", i)), 1); Nine(q, V2(sw, 26), 6, i == now ? "rim-white" : Hot(id) ? "rim-strong" : "rim-border", C_WHITE, 1); Hit(id, q, V2(sw, 26)); Tip(id, strcat(cv, " ", ftos(i), "  -  ", Part("normal|red|blue|purple|green|yellow|cyan|white|random", i))); }
};
float(vector p, float w) ColFx = {
	local float iw, a, b, i; local vector c; iw = w - 36; a = cvar("r_explosionLight") > 0; b = cvar("r_rocketLight") > 0; TBody(); TextAt(p, Fit("To see them: WALK AROUND and fire.", 11, w), 11, C_DIM); p_y += 28;
	LkCard(p, w, 244 + (a ? 62 : 0), "EXPLOSIONS AND SPLASHES"); c = p + '18 54 0'; SuLab(c, "EXPLOSIONS"); LkChips(c + '0 22 0', iw, 30, "r_explosionType", "FULL|FIRE|SPARKS|BLOB|BLOOD|NONE", "0|1|9|6|3|10", "fire and sparks|fire only|sparks only|a blob|a burst of blood|none"); SuLab(c + '0 76 0', "EXPLOSION LIGHT"); SlRow(c + '0 88 0', iw, 5); c_y += 136; if (a) { SuLab(c, "EXPLOSION LIGHT COLOUR"); LightCols(c + '0 22 0', iw, "r_explosionLightColor", 9); c_y += 62; } LkSw(c, V2(iw, 36), "r_telesplash", "TELEPORT SPLASHES"); p_y += 260 + (a ? 62 : 0);
	LkCard(p, w, 260 + (b ? 62 : 0), "ROCKETS AND GRENADES"); c = p + '18 54 0'; SuLab(c, "ROCKET TRAIL"); LkChips(c + '0 22 0', iw, 30, "r_rocketTrail", "NONE|NORMAL|THIN|SMOKE|TRACER", "0|1|12|2|7", "none|the normal rocket trail|a white line, less smoke|a grenade's smoke|an orange tracer"); SuLab(c + '0 76 0', "ROCKET LIGHT"); SlRow(c + '0 88 0', iw, 6); c_y += 136; if (b) { SuLab(c, "ROCKET LIGHT COLOUR"); LightCols(c + '0 22 0', iw, "r_rocketLightColor", 8); c_y += 62; } SuLab(c, "GRENADE TRAIL"); LkChips(c + '0 22 0', iw, 30, "r_grenadeTrail", "NONE|SMOKE|ROCKET", "0|1|2", "none|the normal grenade smoke|a rocket's trail"); p_y += 276 + (b ? 62 : 0);
	LkCard(p, w, 194, "WEAPONS"); c = p + '18 54 0'; SuLab(c, "MUZZLE FLASH"); LkChips(c + '0 22 0', iw, 30, "cl_muzzleflash", "OFF|ON|NOT MINE", "0|1|2", "no muzzle flashes|muzzle flashes|others' muzzle flashes, not yours"); SuLab(c + '0 76 0', "FAKESHAFT"); SlRow(c + '0 88 0', iw, 10); p_y += 210;
	LkCard(p, w, 240, "GLOWS"); c = p + '18 54 0'; SuLab(c, "GLOW BUBBLES"); LkChips(c + '0 22 0', iw, 30, "gl_flashblend", "OFF|BLASTS|+ ROCKETS", "0|1|2", "no glow bubbles|a glow bubble on explosions and powerup / flag carriers|...and round rockets in the air"); SuLab(c + '0 66 0', "POWERUP GLOW"); LkChips(c + '0 88 0', iw, 30, "r_powerupGlow", "OFF|ON|NOT MINE", "0|1|2", "no glow round powerup carriers|a glow round powerup carriers|a glow round others, not you"); LkSw(c + '0 132 0', V2(iw, 36), "r_lightflicker", "LIGHTS FLICKER"); p_y += 256;
	LkCard(p, w, 368, "SCREEN FLASHES"); c = p + '18 54 0'; LkSw(c, V2(iw, 36), "gl_polyblend", "FLASHES ON"); c_y += 50; for (i = 0; i < 3; i++) { SuLab(c + '0 10 0', Part("TAKING DAMAGE|POWERUPS   (QUAD, PENT, RING, SUIT)|UNDER WATER, SLIME, LAVA", i)); SlRow(c + '0 22 0', iw, 7 + i); c_y += 70; } LkSw(c, V2(iw, 36), "cl_bonusflash", "FLASH ON PICKUPS"); return p_y + 368;
};

// --- the preview: the game itself in a frame, on a private local map

float() PvMine = { return pv_on && clientstate() == 2 && !isdemo(); };
void() PvStart = {
	if (pv_on || clientstate() == 2 || q_state != Q_IDLE) return; pv_on = 1; pv_t = ui_t; if (pv_map == "") pv_map = "dm2"; localcmd(strcat("set qwl_pv_progs \"$sv_csqc_progname\"\nsv_csqc_progname qwlpreview.dat\nset qwl_pv_max $maxclients\nmaxclients 1\nmap ", pv_map, "\n"));
};
float pv_try, pv_next;
void() PvSet = {      // KTX as the preview wants it (no spawn markers, the powerups in, its practice mode), and kept so: its configs set it again with every map, its commands toggle. One at a time, 8 at most a map (it may say no)
	local float i; local string s; if (!PvMine() || !MapUp()) { pv_try = 0; return; } if (ui_t < pv_next || pv_try >= 8) return; pv_next = ui_t + 0.5;
	for (i = 0; i < 3; i++) { s = cvar_string(Part("k_spm_show|k_pow|srv_practice_mode", i)); if (Mod(cvar_type(Part("k_spm_show|k_pow|srv_practice_mode", i)), 2) && (stof(s) != 0) != (i > 0)) { localcmd(strcat("cmd ", Part("spawn_show|powerups|practice", i), "\n")); pv_try++; pv_next = ui_t + 1.5; return; } }
};
void() PvEnd = {
	if (!pv_on) return; pv_on = 0; cvar_set("qwl_pv_rect", ""); localcmd("disconnect\nsv_csqc_progname $qwl_pv_progs\nmaxclients $qwl_pv_max\n");
	if (pv_walk) { pv_walk = 0; menu_open = 0; pv_p_x = menu_t0; MenuShow(1); menu_t0 = pv_p_x; }      // (walked, as a match was found: the pointer and the keys are the menu's again)
};
void(vector p, vector z) PvDraw = {
	local float w, h, i, x, mw, id, on; local string s; local vector q, e, c; w = min(z_x, (z_y - 52) * CW / CH); h = w * CH / CW; on = (clientstate() == 2 && MapUp());
	if (!on) { Box(p, V2(w, h), C_BOX); PvStart(); LabelIn(p, V2(w, h), q_state != Q_IDLE ? "THE PREVIEW WAITS FOR YOUR MATCH" : clientstate() != 2 ? "STARTING THE PREVIEW" : "LOADING THE MAP", 9, 0.3, CENTER, C_DIM); return; }
	pv_hole = ui_t; pv_p = p + '1 1 0'; pv_z = V2(w - 2, h - 2); q = SP(pv_p); e = SZ(pv_z); s = strcat(ftos(q_x), " ", ftos(q_y), strcat(" ", ftos(e_x), " ", ftos(e_y))); if (cvar_string("qwl_pv_rect") != s) cvar_set("qwl_pv_rect", s);
	id = Do(SU_LOOK, "", 1); c = (pv_walk || Hot(id)) ? C_ACCENT : C_STRONG; Fill(p, V2(w, 2), c, 1); Fill(p + V2(0, h - 2), V2(w, 2), c, 1); Fill(p, V2(2, h), c, 1); Fill(p + V2(w - 2, 0), V2(2, h), c, 1);
	s = cvar_string("crosshairimage"); x = bound(0, cvar("crosshairsize"), 20); i = cvar("crosshair"); e = p + V2(w / 2, h / 2); c = V2(w - 4, h - 4);      // (as big for the frame as the engine has it for the screen)
	if (s != "") XhPic(e, c_x * XhWide(s) * x / (CW * ui_px), s); else if (i == 1) XhDraw(e, c_x * 8 / (CW * ui_v), 1); else if (i) XhDraw(e, c_x * pow(2, 3 + bound(0, floor(cvar("crosshairscale")), 5)) * x / 320, i);
	if (!PvMine()) return; if (!pv_walk) Hit(id, p + '2 2 0', c);
	p_y += h + 14; x = p_x + w; for (i = 4; i >= 0; i--) { s = Part("dm2|dm3|dm4|e1m2|schloss", i); mw = LabelW(s, 9, 0.2) + 32; x -= mw; id = Do(SU_LOOK, s, 2); Nine(V2(x, p_y), V2(mw, 34), 8, Hot(id) ? "rr-surface-3" : "rr-surface", C_WHITE, 1); if (s == pv_map) Nine(V2(x, p_y), V2(mw, 34), 8, "rim-accent", C_WHITE, 1); LabelIn(V2(x, p_y), V2(mw, 34), s, 9, 0.2, CENTER, s == pv_map ? C_WHITE : C_FG2); Hit(id, V2(x, p_y), V2(mw, 34)); x -= 6; }
	id = Do(SU_LOOK, "", 1); Nine(p, '200 34 0', 8, (pv_walk || Hot(id)) ? "rr-accent" : "rr-surface-3", C_WHITE, 1); LabelIn(p, '200 34 0', pv_walk ? "ESC: STOP WALKING" : "WALK AROUND", 9, 0.2, CENTER, C_WHITE); if (!pv_walk) Hit(id, p, '200 34 0');
};
void() PvGround = {      // the page's ground round the game's frame, the game left to be seen in it
	local float i; local vector a, b; a = pv_p; b = pv_p + pv_z;
	for (i = 0; i < 4; i++) { if (i == 0) Clip('0 0 0', V2(CW, a_y)); else if (i == 1) Clip(V2(0, b_y), V2(CW, CH - b_y)); else if (i == 2) Clip(V2(0, a_y), V2(a_x, b_y - a_y)); else Clip(V2(b_x, a_y), V2(CW - b_x, b_y - a_y)); Ground(gr_hue, gr_was, ui_t - gr_in); ClipEnd(); }
};
float lk_colh[3];
void(vector p, vector z, float t) SuLooks = {
	local float o, w, e, mx, i; i = 4 + t; o = PushA(HeadIn_(3, 0.05, 0.5)); w = max(300, z_x - 24 - (z_y - 52) * CW / CH); mx = lk_colh[t] - z_y; SuWheel(i, p, V2(w, z_y), mx); Clip(p, V2(w + 14, z_y)); p_y -= su_whp[i];
	e = t == 0 ? ColView(p, w, p_y + z_y) : t == 1 ? ColWorld(p, w) : ColFx(p, w); lk_colh[t] = e - p_y; p_y += su_whp[i]; ClipEnd(); SuBar(p - '2 0 0', V2(w, z_y), su_whp[i], mx); PvDraw(p + V2(w + 24, 0), V2(z_x - w - 24, z_y)); PopA(o);
};
void(string s, float f) LookPress = {
	Sound("tick"); if (f >= 20 && f < 30) { SuSet("crosshairimage", ""); SuSet("crosshair", ftos(f - 20)); } else if (f == 30) { SuSet("crosshairimage", s); if (!cvar("crosshair")) SuSet("crosshair", "2"); }
	else if (f == 2) { if (s == pv_map) return; pv_map = s; localcmd(strcat("map ", s, "\n")); } else if (f == 1 && PvMine()) { pv_walk = 1; setkeydest(0); setcursormode(0); }
};

// --- where who's talking goes over the game (voice.qc draws it): placed as the client's HUD element "voice" is, by the same
// names (hud_voice_*), in the HUD's units: from the edge or the middle it's nearest, so it holds there on another resolution

const float VH_W = 240; const float VH_H = 154;      // room for a team: four rows of 34, 6 between
const float VH_ROWS = 4;
float vh_x, vh_y, vh_w, vh_h, vh_off;      // of the screen, 0 to 1
void() VhInit = { registercvar("qwl_voice_hud", "1", 0); registercvar("qwl_voice_was", "", 0); registercvar("qwl_voice_volume", "1", 0); registercvar("hud_voice_align_x", "left", 0); registercvar("hud_voice_align_y", "center", 0); registercvar("hud_voice_pos_x", "8", 0); registercvar("hud_voice_pos_y", "-30", 0); registercvar("hud_voice_item_opacity", "1", 0); };
float(string how, float size, float screen, float off) VhAt = { local float room; room = max(0, screen - size); return bound(0, ((how == "right" || how == "bottom") ? room : how == "center" ? floor(room / 2) : 0) + off, room) / screen; };
void() VhSpot = {
	vh_w = VH_W / CW; vh_h = VH_H / CH;
	vh_x = VhAt(cvar_string("hud_voice_align_x"), ceil(VH_W * ui_v), CW * ui_v, cvar("hud_voice_pos_x")); vh_y = VhAt(cvar_string("hud_voice_align_y"), ceil(VH_H * ui_v), CH * ui_v, cvar("hud_voice_pos_y"));
};
float(float at, float size, float screen) VhAlign = {      // what it holds to: 0 the near edge, 1 the middle, 2 the far edge; vh_off: how far from there
	local float room, pos, third; room = max(0, screen - size); pos = min(floor(bound(0, at, 1) * screen + 0.5), room); third = bound(0, floor((pos + floor(size / 2)) * 3 / screen), 2);
	vh_off = pos - (third == 0 ? 0 : third == 1 ? floor(room / 2) : room); return third;
};
void(float x, float y) VhMove = {
	cvar_set("hud_voice_align_x", Part("left|center|right", VhAlign(x, ceil(VH_W * ui_v), CW * ui_v))); cvar_set("hud_voice_pos_x", ftos(vh_off));
	cvar_set("hud_voice_align_y", Part("top|center|bottom", VhAlign(y, ceil(VH_H * ui_v), CH * ui_v))); cvar_set("hud_voice_pos_y", ftos(vh_off));
};
void(vector p, float w) VhScreen = {      // a small screen, the crosshair at its middle, the rows where they'd be: its middle goes where it's dragged
	local float i, h, on; local vector z, c; z = V2(w, w * CH / CW); Card(p, z, '0.0784 0.0824 0.0980', 1);
	if (!cvar("qwl_voice_hud")) { LabelIn(p, z, "NOT SHOWN", 9, 0.3, CENTER, C_FAINT); return; }
	VhSpot(); on = SuDrag(194, p, z); if (on) { VhMove((ui_mouse_x / ui_v - p_x) / z_x - vh_w / 2, (ui_mouse_y / ui_v - p_y) / z_y - vh_h / 2); VhSpot(); }
	Fill(p + V2(z_x / 2 - 5, z_y / 2 - 0.5), '10 1 0', C_FAINT, 1); Fill(p + V2(z_x / 2 - 0.5, z_y / 2 - 5), '1 10 0', C_FAINT, 1); c = (on || Hot(DYN + act_n - 1)) ? C_HOT : C_ACCENT; h = vh_h * z_y / VH_ROWS;
	for (i = 0; i < VH_ROWS; i++) Fill(p + V2(vh_x * z_x, vh_y * z_y + i * h), V2(vh_w * z_x, h - 1), c, 1);
	TBody(); TextAt(p + V2(0, z_y + 8), Fit("Drag it where you want it.", 12, w), 12, C_DIM);
};

// --- VOICE: what ezQuake's own voice chat has

void(vector p, vector z, string label, float on, string cv, float f) VsTog = { local float id; id = Do(SU_SW, cv, f); Card(p, z, Hot(id) ? C_BOXHOT : '0.0784 0.0824 0.0980', 1); TBody(); BodyIn(p + '16 0 0', z, Fit(label, 13, z_x - 138), 13, LEFT, C_FG); OnOff(p + V2(z_x - 110, (z_y - 32) / 2), '104 32 0', on); Hit(id, p, z); };
void(vector p, vector z, string label, string about, float on, string cv, float f) VsAbout = { local float id; id = Do(SU_SW, cv, f); Card(p, z, Hot(id) ? C_BOXHOT : '0.0784 0.0824 0.0980', 1); tf = F_DISP; ttr = 0.04; TextAt(p + '16 18 0', label, 15, C_WHITE); Para(p + '16 40 0', about, 12, z_x - 150, 17, C_DIM); OnOff(p + V2(z_x - 110, (z_y - 32) / 2), '104 32 0', on); Hit(id, p, z); };
void(vector p, float w, float which, string cv, float lo, float hi, float dec, string label, string shown) VsSlide = {
	local float v; v = cvar(cv); if (SuDrag(which, p + '-10 14 0', V2(w - 64, 30))) { v = lo + (hi - lo) * Clamp01((DragU() * (w - 64) - 10) / (w - 84)); CvarPut(cv, Fixed(v, dec)); } Label(p + '0 10 0', label, 9, 0.3, C_FG2); SliderTrack(p + '0 26 0', V2(w - 84, 6), (v - lo) / (hi - lo), Hot(DYN + act_n - 1)); tf = F_DISP; ttr = 0.02; TextIn(p + '0 14 0', V2(w, 30), shown, 14, RIGHT, C_WHITE);
};
float() VoMuted; string() VoWay;      // (voice.qc)
const vector C_DISCORD = '0.3451 0.3961 0.9490';
const float VO_MIC = 258; const float VO_EARS = 259; const float VO_DISC = 260;
void(vector p, float ears, float on) VsQuick = {      // muting or deafening: what pressing it does or, while it's on, that it is, in red
	local float id; local vector c; id = Do(ears ? VO_EARS : VO_MIC, "", 0); c = on ? C_WHITE : C_FG; Nine(p, '156 44 0', 8, on ? "rr-loss-dim" : Hot(id) ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1);
	PicT(p + '16 13 0', '18 18 0', ears ? (on ? "icon-headset-off" : "icon-headset") : on ? "icon-mic-off" : "icon-mic", on ? '1 1 0.999' : c, 1); LabelIn(p + '46 0 0', '100 44 0', ears ? (on ? "DEAFENED" : "DEAFEN") : on ? "MIC MUTED" : "MUTE MIC", 10, 0.3, LEFT, c); Hit(id, p, '156 44 0');
};
void(vector p, float w, float md) VsHead = {      // at the right of the page's name: both, and how the voice stands before them
	local float x, on; local string s; p_x += w - 156; p_y += 6; VsQuick(p, 1, !cvar("cl_voip_play")); p_x -= 166; if (md || VoMuted()) VsQuick(p, 0, VoMuted());
	else { ui_inert++; VsQuick(p, 0, 0); ui_inert--; }      // (push to talk: shut till its key's held)
	on = (clientstate() == 2 && !isdemo()); s = on ? "IN GAME" : "NOT IN VOICE"; x = p_x - 28 - LabelW(s, 10, 0.3); Disc(x - 14, p_y + 22, 5, on ? C_WIN : C_FAINT, 1); LabelIn(V2(x, p_y), V2(p_x - x, 44), s, 10, 0.3, LEFT, C_FG2);
};
void(vector p, vector z, float quick) VoicePage = {
	local float o, w, i, cw, md, thr, u, x, sw, id, k, h, dt; local vector c, q, l; local string s, tk;
	md = stof(VoWay()); md = md == 1 ? 1 : md >= 2 ? 2 : 0; i = SuKeyFor("+voip"); tk = i >= 0 ? KeyName(i) : ""; if (quick) VsHead(p, z_x, md); o = PushA(HeadIn_(0, 0, 0.6)); Head(p + '0 10 0', "VOICE", 28, C_WHITE); TBody(); TextAt(p + '0 52 0', "Talk to your team without leaving the game.", 14, C_DIM); p_y += 88; z_y -= 88; w = (z_x - 20) * 0.54;
	Box(p, V2(w, z_y), C_BOX); Head(p + '24 24 0', "YOUR MIC", 18, C_WHITE); c = p + '24 60 0'; w -= 48; Label(c, "HOW YOU TALK", 9, 0.3, C_FG2); cw = (w - 20) / 3;
	for (i = 0; i < 3; i++) { q = c + V2(i * (cw + 10), 20); id = Do(SU_VAL, strcat("cl_voip_send|", ftos(i)), 0); if (i == md) Nine(q, V2(cw, 122), 8, "rr-accent", C_WHITE, 1); else Card(q, V2(cw, 122), Hot(id) ? C_BOXHOT : '0.0784 0.0824 0.0980', 1); PicT(q + '18 18 0', '34 34 0', Part("icon-push-to-talk|icon-wave|icon-open-mic", i), i == md ? '1 1 0.999' : C_HOT, 1); tf = F_DISP; ttr = 0.04; TextAt(q + '20 70 0', Part("PUSH TO TALK|VOICE ACTIVITY|OPEN MIC", i), 18, C_WHITE); TBody(); TextAt(q + '20 96 0', Fit((i == 0 && tk != "") ? strcat("Heard while you hold ", tk, ".") : Part("Heard while you hold a key.|Heard when you speak.|Heard all the time.", i), 13, cw - 40), 13, i == md ? C_WHITE : C_DIM); Hit(id, q, V2(cw, 122)); }
	c_y += 178; Label(c, "MIC LEVEL", 9, 0.3, C_FG2); if (!md) LabelIn(c - '0 4 0', V2(w, 15), tk != "" ? strcat("HOLD ", tk, " TO BE HEARD") : "NO PUSH-TO-TALK KEY YET", 9, 0.3, RIGHT, C_DIM); q = c + '0 24 0'; Card(q, V2(w, 54), '0.0784 0.0824 0.0980', 1); thr = Clamp01(cvar("cl_voip_vad_threshhold") / 100); sw = (w - 12 - 43 * 3) / 44; for (i = 0; i < 44; i++) { u = (i + 0.5) / 44; Fill(q + V2(6 + i * (sw + 3), 6), V2(sw, 42), (md == 1 && u < thr) ? '0.0627 0.0667 0.0902' : '0.1647 0.1686 0.1922', 1); }
	if (md == 1) { if (SuDrag(190, q - '0 16 0', V2(w, 78))) { thr = Clamp01((DragU() * w - 6) / (w - 12)); CvarPut("cl_voip_vad_threshhold", Num(thr * 100)); } x = q_x + 6 + (w - 12) * thr; Fill(V2(x - 1.5, q_y - 6), '3 66 0', C_WHITE, 1); Disc(x, q_y - 6, Hot(DYN + act_n - 1) ? 9 : 7, C_WHITE, 1); }
	Para(c + '0 102 0', md == 0 ? "Only what you say while you hold your push-to-talk key goes out. Bind the key under IN A MATCH." : md == 1 ? "Drag the white line: anything under it stays quiet. Set it just above your room's noise, then turn HEAR MYSELF on and talk." : "Everything your mic picks up goes out while you're in a game.", 13, w, 19, C_DIM); c_y += 164; Label(c, "TRY IT", 9, 0.3, C_FG2); VsTog(c + '0 20 0', V2((w - 12) / 2, 44), "HEAR MYSELF", cvar("cl_voip_test") != 0, "cl_voip_test", 0); VsTog(c + V2((w + 12) / 2, 20), V2((w - 12) / 2, 44), "MY MIC'S LEVEL, IN GAME", cvar("cl_voip_showmeter") != 0, "cl_voip_showmeter", 0);
	c_y += 100; Label(c, "CLEAN-UP", 9, 0.3, C_FG2); VsTog(c + '0 20 0', V2((w - 12) / 2, 44), "LOWER THE GAME WHILE I TALK", cvar("cl_voip_capturingvol") < 1, "cl_voip_capturingvol", 1); VsTog(c + V2((w + 12) / 2, 20), V2((w - 12) / 2, 44), "RECORD VOICE IN DEMOS", cvar("cl_voip_demorecord") != 0, "cl_voip_demorecord", 0); c_y += 94; VsSlide(c, w, 191, "cl_voip_bitrate", 6000, 64000, 0, "QUALITY", strcat(Num(cvar("cl_voip_bitrate") / 1000), " KBPS")); Para(c + '0 60 0', "Higher sounds clearer and uses more of your upload.", 13, w, 19, C_DIM); PopA(o);
	o = PushA(HeadIn_(1, 0.05, 0.6)); x = p_x + w + 68; w = z_x - w - 68; q = V2(x, p_y); Box(q, V2(w, 200), C_BOX); Head(q + '24 24 0', "DEVICES", 18, C_WHITE); c = q + '24 60 0'; h = (w - 72) / 2; Label(c, "MICROPHONE", 9, 0.3, C_FG2); l = c + '0 16 0'; k = cvar("s_inputdevice");
	id = Do(SU_CFG, "", 60); Card(l, V2(h, 38), Hot(id) ? '0.192 0.196 0.247' : '0.153 0.157 0.200', 1); tf = F_DISP; ttr = 0.02; TextIn(l + '15.96 0 0', V2(h, 38), k <= 0 ? "SYSTEM DEFAULT" : strcat("DEVICE ", ftos(k)), 17.48, LEFT, C_WHITE); PicT(l + V2(h - 32.68, 14.82), '16.72 8.36 0', "icon-caret-down", '1 1 0.999', 1); Hit(id, l, V2(h, 38)); Tip(id, "The next microphone. ezQuake numbers them: s_listdrivers in the console says which is which."); Label(c + V2(h + 24, 0), "PLAYS THROUGH", 9, 0.3, C_FG2); l_x += h + 24; Card(l, V2(h, 38), '0.153 0.157 0.200', 1); tf = F_DISP; ttr = 0.02; TextIn(l + '15.96 0 0', V2(h, 38), "THE GAME'S SOUND", 17.48, LEFT, C_FG2);
	VsSlide(c + '0 72 0', h, 192, "cl_voip_micamp", 0, 8, 1, "MIC GAIN", strcat("X", Fixed(cvar("cl_voip_micamp"), 1))); VsSlide(c + V2(h + 24, 72), h, 193, "cl_voip_play", 0, 2, 2, "VOLUME", strcat(Num(cvar("cl_voip_play") * 100), "%"));
	q_y += 220; Box(q, V2(w, z_y - 220), C_BOX); Head(q + '24 24 0', "IN A MATCH", 18, C_WHITE); c = q + '24 60 0'; w -= 48; VsAbout(c, V2(w, 76), "ONLY THE ONE I WATCH, IN DEMOS", "Watching a demo or QTV: hear only the team voice that went to the player you follow.", cvar("cl_voip_demo_tracked") != 0, "cl_voip_demo_tracked", 0); VsAbout(c + '0 86 0', V2(w, 76), "WHO'S TALKING, IN GAME", "Show who's talking over the game while you play.", cvar("qwl_voice_hud") != 0, "qwl_voice_hud", 0);
	c_y += 192; sw = min(210, w * 0.36); Label(c + V2(w - sw, 0), "WHERE IT SHOWS", 9, 0.3, C_FG2); VhScreen(c + V2(w - sw, 20), sw); w -= sw + 20; Label(c, "KEYS", 9, 0.3, C_FG2); c_y += 20;
	for (i = 0; i < 3; i++) { Card(c, V2(w, 44), '0.0784 0.0824 0.0980', 1); TBody(); BodyIn(c + '16 0 0', V2(w, 44), Fit(Part("PUSH TO TALK|MUTE / UNMUTE MY MIC|DEAFEN / UNDEAFEN", i), 13, w - 156 - 32 - 34), 13, LEFT, C_FG); k = SuKeyFor(Part(vo_cmds, i)); dt = (su_wait == W_VOICE && su_warg == i); id = Do(SU_CFG, "", 61 + i); l = c + V2(w - 156, 6); Nine(l, '150 32 0', 8, dt ? "rr-accent" : Hot(id) ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1); LabelIn(l, '150 32 0', dt ? "PRESS A KEY" : k >= 0 ? KeyName(k) : "UNBOUND", 9, 0.15, CENTER, (k >= 0 || dt) ? C_WHITE : C_DIM); Hit(id, l, '150 32 0'); if (dt) Tip(id, ct_tip); if (k >= 0) Unbind(l - '38 0 0', '34 32 0', 700 + i); c_y += 52; }
	if (vo_note != "") { TBody(); TextAt(c + '0 8 0', Fit(vo_note, 12, w + sw + 20), 12, C_GOLD); } PopA(o);
};

void() VoiceSettings = { VoicePage(V2(Margin(), BAR_H + 12), V2(CW - 2 * Margin(), PB - 22 - BAR_H - 12), 1); if (su_dirty || ui_t - su_at > 1) { SuKeys(); su_at = ui_t; su_dirty = 0; } sc_max = 0; };

// --- CONFIGS

const float CFS = 40; string cf_note; float cf_n; string cf_f[CFS], cf_t[CFS]; float cf_k[CFS], cf_c, cf_load, cf_lt;      // cf_k 0 config.cfg, 1 another, 2 a backup
void(string pat, float kind) CfFind = {
	local float h, i, n, j; local string s, t; h = search_begin(pat, 0, 1); if (h < 0) return; n = search_getsize(h);
	for (i = n - 1; i >= 0 && cf_n < CFS; i--) { s = search_getfilename(h, i); t = search_getfilemtime(h, i); j = 8; s = substring(s, j, strlen(s) - j - 4); if (kind == 1 && (strtolower(s) == "config" || substring(s, 0, 7) == "backup_")) continue; cf_f[cf_n] = s; cf_t[cf_n] = substring(t, 0, 16); cf_k[cf_n] = kind; cf_n++; }
	search_end(h);
};
void() CfList = { cf_n = 0; CfFind("configs/config.cfg", 0); CfFind("configs/*.cfg", 1); cf_c = cf_n; CfFind("configs/backup_*.cfg", 2); };
string(string t) CfWhen = { local float d; if (t == "") return ""; d = Today() - DayNo(t); return d == 0 ? strcat("Today ", substring(t, 11, 5)) : d == 1 ? strcat("Yesterday ", substring(t, 11, 5)) : substring(t, 0, 4) == substring(cvar_string("qwl_now"), 0, 4) ? strcat(DDate(t), " ", substring(t, 11, 5)) : DDateY(t); };
// A menu isn't let read a config (passwords in it), so the engine writes the backup: what SETUP found put back a moment, saved
// under a dated name (qwl_saved comes after it), what's new put back and saved over config.cfg.
string su_nv[SU_CVS], su_bn[SU_KEYS]; float su_kept;
void() CfBackup = {
	local float i; local string s; for (i = 0; i < su_cvn; i++) { su_nv[i] = cvar_string(su_cv[i]); if (su_nv[i] != su_was[i]) CvarPut(su_cv[i], su_was[i]); }
	SuKeys(); for (i = 1; i < SU_KEYS; i++) { su_bn[i] = su_b[i]; if (su_b[i] != su_bw[i]) setkeybind(SuKey(i), su_bw[i]); }
	su_kept = 1; s = cvar_string("qwl_now"); CfgCmd(strcat("cfg_save backup_", substring(s, 0, 4), substring(s, 5, 2), strcat(substring(s, 8, 2), "_", substring(s, 11, 2), substring(s, 14, 2), "_", ftos(floor(ui_t))))); localcmd("qwl_saved\n");
};
void() CfSaved = {
	local float i; if (!su_kept) return; su_kept = 0; for (i = 0; i < su_cvn; i++) if (cvar_string(su_cv[i]) != su_nv[i]) CvarPut(su_cv[i], su_nv[i]);
	for (i = 1; i < SU_KEYS; i++) if (su_bn[i] != su_bw[i]) setkeybind(SuKey(i), su_bn[i]); SuSet("in_raw", "1"); CfgCmd("cfg_save"); SuFound(); su_loaded = ""; cf_n = -1; su_said_at = ui_t;
};
void(string s) SuSay = { su_said = s; su_said_at = ui_t; };
void() SuSave = {
	if (su_kept) return; SuCount(); if (su_n) { SuSay("Saved. What you had before is in CONFIGS."); CfBackup(); } else { SuSet("in_raw", "1"); CfgCmd("cfg_save"); SuFound(); su_loaded = ""; cf_n = -1; SuSay("Saved."); } Sound("confirm");
};
void() SuSaveAs = {
	local string s, f; local float i, c; s = Fld("suname"); f = ""; for (i = 0; i < strlen(s); i++) { c = str2chr(s, i); if (c == 32) f = strcat(f, "_"); else if ((c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 45 || c == 95) f = strcat(f, chr2str(c)); else { Sound("back"); return; } } if (f == "") { Sound("back"); return; } f = strtolower(f); if (f == "config") f = "config_2"; for (i = 0; i < cf_n; i++) if (cf_k[i] == 1 && strtolower(cf_f[i]) == f) f = strcat(f, "_2");
	CfgCmd(strcat("cfg_save ", f)); cf_n = -1; SuSay(strcat(su_n ? "!" : "", "Saved as ", s, ", in CONFIGS. config.cfg is as it was.")); OverSet(""); Sound("confirm");
};
void(vector p, vector z, float i) CfRow = {
	local float id, x; local string s; Nine(p, z, 8, cf_k[i] == 0 ? "rr-surface-2" : "rr-surface", C_WHITE, 1); s = cf_k[i] == 0 ? "config" : cf_k[i] == 1 ? strreplace("_", " ", cf_f[i]) : strcat("Backup - ", CfWhen(cf_t[i])); BodyIn(p + '16 0 0', V2(z_x * 0.6, z_y * 0.62), s, 14, LEFT, C_WHITE);
	s = cf_k[i] == 0 ? su_n ? "What the game starts with. What's on now isn't in it: LOAD gets it back." : strcat(CfWhen(cf_t[i]), "  -  config.cfg  -  what the game starts with") : cf_k[i] == 1 ? strcat(CfWhen(cf_t[i]), "  -  ", cf_f[i], ".cfg") : ""; BodyIn(p + V2(16, z_y * 0.42), V2(z_x - 150, z_y * 0.5), Fit(s, 11, z_x - 160), 11, LEFT, C_DIM);
	x = p_x + z_x - 120; id = Do(SU_CFG, "", 100 + i); Nine(V2(x, p_y + 9), V2(110, z_y - 18), 8, Hot(id) ? "rr-surface-3" : "rr-button-dark-hot", C_WHITE, 1); LabelIn(V2(x, p_y + 9), V2(110, z_y - 18), "LOAD", 9, 0.2, CENTER, C_WHITE); Hit(id, V2(x, p_y + 9), V2(110, z_y - 18));
};
void(vector p, vector z) SuConfigs = {
	local float o, w, c, i, y, a, b; local vector l, lz; if (cf_n < 0) CfList(); o = PushA(HeadIn_(3, 0.05, 0.5)); if (cf_note != "") { TBody(); TextAt(p, Fit(cf_note, 12, z_x), 12, C_ACCENT); p_y += 26; z_y -= 26; } w = (min(z_x, 1500) - 48) / 2;
	for (c = 0; c < 2; c++) { l = p + V2(c * (w + 48), 0); Head(l, c ? "BACKUPS" : "CONFIGS", 18, C_WHITE); l_y += 40; lz = V2(w, z_y - 40); a = c ? cf_c : 0; b = c ? cf_n : cf_c; Clip(l, lz); y = l_y - su_whp[c]; for (i = a; i < b; i++) { if (y + 52 > l_y && y < l_y + lz_y) CfRow(V2(l_x, y), V2(w, 52), i); y += 60; } ClipEnd(); if (a == b) { TBody(); TextAt(l + '0 4 0', "None yet.", 13, C_DIM); } SuWheel(c, l, lz, (b - a) * 60 - 8 - lz_y); SuBar(l, lz, su_whp[c], (b - a) * 60 - 8 - lz_y); }
	PopA(o);
};
void(float i) CfLoad = {      // on in memory, config.cfg as it is
	cf_load = 3; cf_lt = ui_t; su_loaded = cf_k[i] == 0 ? "" : cf_k[i] == 1 ? cf_f[i] : strcat("Backup - ", CfWhen(cf_t[i])); localcmd(strcat("cfg_load ", cf_f[i], ".cfg\nvid_restart\n")); su_dirty = 1; cf_note = cf_k[i] == 0 ? "config.cfg is on again." : strcat(su_loaded, " is on. SAVE makes it your config.cfg; LOAD config gets yours back.");
};
void(string s, float f) CfPress = {
	Sound("tick"); if (f == 60) { CvarPut("s_inputdevice", cvar("s_inputdevice") >= 6 ? "0" : ftos(cvar("s_inputdevice") + 1)); localcmd("snd_restart\n"); return; } if (f > 60 && f < 64) { CtWait(W_VOICE, f - 61); return; } if (f >= 100 && f < 100 + CFS) CfLoad(f - 100);
};

// --- the page

string() SetupTabs = { return "PLAYER|CONTROLS|VIEW|WORLD|EFFECTS|VOICE|MATCHMAKING|CONFIGS"; };
string() SetupSubs = { return pg_tab[SCR_SETUP] == 1 ? "MOVEMENT & MOUSE|SHOOTING|TEAM MESSAGES" : ""; };
string(float k) FldVar = { if (k == 1) return "sensitivity"; if (k == 2) return "qwl_mouse_dpi"; if (k >= 10) return Word(Part(lk_sl, k - 10), 0); return ""; };
void() SuCommit = {
	local float v, k, y; k = su_fi; su_fi = 0; if (!k) return; v = stof(su_fv); y = cvar("m_yaw"); if (k == 3) { if (v > 0 && y > 0 && cvar("qwl_mouse_dpi") > 0) SuSet("sensitivity", sprintf("%.3g", 2.54 * 360 / (cvar("qwl_mouse_dpi") * v * y))); return; }
	if (k < 3) { if (v > 0) SuSet(FldVar(k), ftos(v)); return; } if (su_fv == "") return; tokenize(Part(lk_sl, k - 10)); v = bound(stof(argv(3)), v, stof(argv(4))); SuSet(FldVar(k), ftos(v)); if (k == 18) { SuSet("v_pentcshift", ftos(v)); SuSet("v_ringcshift", ftos(v)); SuSet("v_suitcshift", ftos(v)); }
};
void() SuRow = {
	local float o, x, w, fresh; local vector p; local string s; o = PushA(HeadIn_(1, 0.05, 0.5)); p = V2(CW - Margin() - 180, BAR_H + 12); Button(Do(SU_SAVE, "", 1), p, '180 44 0', BTN_PRIMARY, "SAVE"); p_x -= 212; Button(Do(SU_SAVE, "", 2), p, '200 44 0', BTN_MUTED, "SAVE AS NEW..."); fresh = (ui_t - su_said_at < 4 && su_said_at); w = 0;
	s = "Everything here is in your config."; if (fresh) { s = su_said; if (substring(s, 0, 1) == "!") { s = substring(s, 1, 200); w = 1; } } else if (su_loaded != "") { s = strcat(su_loaded, " is on, not saved as your config yet."); w = su_n; } else if (su_n) { s = strcat(ftos(su_n), su_n == 1 ? " change on, not in your config yet." : " changes on, not in your config yet."); w = 1; } x = p_x - 20; BodyIn(V2(x - 600, p_y), '600 44 0', s, 12, RIGHT, w ? C_ACCENT : C_DIM); PopA(o);
};
float su_was_on;
void() SetupPage = {
	local float t, m, y, o; local string s; local vector p, z; if (!su_live) SuFound(); t = pg_tab[SCR_SETUP]; m = Margin(); sc_max = 0; su_wh = 0; if (t != su_was_on) { su_was_on = t; cf_note = ""; if (t == SU_MATCH) MfEnter(); }
	if (fld_on == "su") su_fv = Fld("su"); else if (su_fi) SuCommit(); if (su_dirty || ui_t - su_at > 1) SuCount();
	y = t == 1 ? BAR_H + 78 : BAR_H + 34; s = Part("Your name and team, your colours, and how you see teammates and enemies.||Your weapon, your field of view and your crosshair.|Textures, flat colours, the sky and liquids, and how bright it all is.|Explosions, trails, glows and the screen's flashes.||Where you're matched and on which servers. Saved to your account, the same on the website, not in your config.|Your config, the others in your configs folder, and every setup you saved over. LOAD puts one on.", t);
	if (s != "") { o = PushA(HeadIn_(0, 0, 0.5)); TBody(); TextAt(V2(m, y), s, 14, C_FG2); PopA(o); } if (t != 1) y += 40; p = V2(m, y); z = V2(CW - 2 * m, PB - 22 - y);
	if (t == 0) SuPlayer(p, z); else if (t == 1) SuControls(p, z, pg_sub[SCR_SETUP]); else if (t == 5) VoicePage(V2(m, BAR_H + 12), V2(z_x, PB - 22 - BAR_H - 12), 0); else if (t == SU_MATCH) MatchSet(p, z); else if (t == 7) SuConfigs(p, z); else SuLooks(p, z, t - 2);
	if (cf_load) { cf_load--; if (ui_t - cf_lt < 0.4) cf_load = max(1, cf_load); }
};
void() SetupFrame = { if (scr != SCR_SETUP || pg_tab[SCR_SETUP] < 2 || pg_tab[SCR_SETUP] > 4) PvEnd(); if (pv_on) PvSet(); if (pv_on && !pv_walk && clientstate() == 2 && getkeydest() != 2) { menu_open = 0; pv_p_x = menu_t0; MenuShow(1); menu_t0 = pv_p_x; } };
void() SetupOpen = { Go(SCR_SETUP, ""); sk_n = -1; cf_note = ""; su_live = 0; su_loaded = ""; su_was_on = -1; };
void(float t) SetupAt = { SetupOpen(); pg_tab[SCR_SETUP] = t; };      // ...straight to one of its tabs, back to where it was opened from
void(float k) SuLeaveBox = {
	local float w, h; local string s; local vector p; s = strcat("You've changed ", ftos(su_n), su_n == 1 ? " setting. SAVE keeps it. TRY IT OUT IN GAME keeps it on until you close the game, without saving." : " settings. SAVE keeps them. TRY IT OUT IN GAME keeps them on until you close the game, without saving."); w = 640; h = 172 + ParaH(s, 13, w - 56, 20); p = V2((CW - w) / 2, (CH - h) / 2 + 16 * (1 - k)); Fill('0 0 0', V2(CW, CH), '0.0157 0.0157 0.0235', 0.784); Hit(Do(A_NONE, "", 0), '0 0 0', V2(CW, CH)); Box(p, V2(w, h), C_BOX); Head(p + '28 28 0', "SAVE YOUR SETUP?", 22, C_WHITE); Para(p + '28 68 0', s, 13, w - 56, 20, C_FG2); Button(Do(SU_SAVE, "", 3), p + V2(28, h - 74), '260 46 0', BTN_MUTED, "TRY IT OUT IN GAME"); Button(Do(SU_SAVE, "", 4), p + V2(w - 248, h - 74), '220 46 0', BTN_PRIMARY, "SAVE");
};
void(float k) SuNameBox = {
	local float w, h, y; local string s; local vector p; s = "What's on now, kept for good as a config in your configs folder. Your config.cfg stays as it is."; w = 640; h = 280 + ParaH(s, 13, w - 56, 20); p = V2((CW - w) / 2, (CH - h) / 2 + 16 * (1 - k)); Fill('0 0 0', V2(CW, CH), '0.0157 0.0157 0.0235', 0.784); Hit(Do(A_NONE, "", 0), '0 0 0', V2(CW, CH)); Box(p, V2(w, h), C_BOX); Head(p + '28 28 0', "SAVE AS A NEW CONFIG", 22, C_WHITE); y = 68 + Para(p + '28 68 0', s, 13, w - 56, 20, C_FG2) + 22; SuLab(p + V2(28, y), "NAME"); Field("suname", p + V2(28, y + 18), V2(w - 56, 44), "LAN, TOURNAMENT..."); TBody(); TextAt(p + V2(28, y + 72), "Allowed characters: letters, numbers, spaces, - and _", 11, C_DIM);
	Button(Do(SU_SAVE, "", 5), p + V2(28, h - 74), '160 46 0', BTN_MUTED, "CANCEL"); Button(Do(SU_SAVE, "", 6), p + V2(w - 268, h - 74), '240 46 0', BTN_PRIMARY, "SAVE AS NEW");
};
void() SuLoadBox = { local vector p; local float o; if (!cf_lt || ui_t - cf_lt > 1.2) return; o = PushA(ui_t - cf_lt < 0.75 ? 1 : 1 - (ui_t - cf_lt - 0.75) / 0.45); p = V2(CW / 2 - 210, CH / 2 - 75); Fill('0 0 0', V2(CW, CH), '0.0157 0.0157 0.0235', 0.784); Box(p, '420 150 0', C_BOX); Spinner(CW / 2, p_y + 46, 16, C_ACCENT); HeadIn(p + '0 76 0', '420 28 0', "LOADING", 18, CENTER, C_WHITE); BodyIn(p + '20 106 0', '380 20 0', su_loaded == "" ? "config" : su_loaded, 12, CENTER, C_FG2); PopA(o); };
void(float f) SavePress = {
	if (f == 1) SuSave(); else if (f == 2) { FldSet("suname", ""); OverSet("suname"); FldFocus("suname"); fld_max = 32; } else if (f == 3) { OverSet(""); su_live = 0; GoBack(); if (clientstate() == 2 && !pv_on) MenuShow(0); }      // (on into the game there is, not the preview's own)
	 else if (f == 4) { OverSet(""); SuSave(); su_live = 0; GoBack(); } else if (f == 5) OverSet(""); else SuSaveAs();
};
float(float k, string s, float f) SetupPress = {
	if (k == SU_VAL && substring(s, 0, 13) == "cl_voip_send|") cvar_set("qwl_voice_was", "");
	if (k == SU_SW) { SuSet(s, (f == 1 && s == "cl_voip_capturingvol") ? (cvar(s) < 1 ? "1" : "0.4") : cvar(s) > 0 ? "0" : "1"); Sound("tick"); } else if (k == SU_VAL) { SuSet(Part(s, 0), Part(s, 1)); Sound("tick"); } else if (k == SU_FLD) { if (su_fi) SuCommit(); su_fi = f; su_fv = s; FldSet("su", s); FldFocus("su"); fld_max = 12; Sound("tick"); }
	else if (k == SU_DRAG) { su_drag = f; sd_tw = MouseX(); } else if (k == SU_GLY) { if (f >= 307 && f <= 309) GlOpen(f - 306, s); else GlPress(s, f); } else if (k == SU_SIDE) SidePress(f); else if (k == SU_CTL) { if (f >= 700) { f = SuKeyFor(Part(vo_cmds, f - 700)); if (f >= 0) SuBind(f, ""); vo_note = ""; Sound("tick"); } else CtPress(f); }
	else if (k == SU_LOOK) LookPress(s, f); else if (k == SU_CFG) CfPress(s, f); else if (k == SU_SAVE) SavePress(f); else return 0; return 1;
};
float(float key, float chr) SetupKey = {      // before the menu's own keys: 1 it took it
	if (GlKey(key, chr)) return 1; if (scr != SCR_SETUP) { if (su_wait) su_wait = 0; return 0; }
	if (su_wait) { if (key == K_ESC) { su_wait = 0; return 1; } if (key == K_MOUSE1) { local float k, f; k = hit_now >= DYN ? act_k[hit_now - DYN] : 0; f = k ? act_f[hit_now - DYN] : 0; if ((k == SU_CTL && ((su_wait == W_ACT && f == su_warg) || (su_wait == W_ADD && f == 360 + su_warg) || (su_wait == W_KEY && f >= 400 && f < 436) || (su_wait == W_TGT && f >= 450 && f < 486))) || (k == SU_CFG && su_wait == W_VOICE && f == 61 + su_warg)) { CtTook(key); return 1; } su_wait = 0; return 0; } CtTook(key); return 1; }
	if (over == "" && su_wh && (key == 515 || key == 516)) { su_whs[su_wh - 1] += key == 515 ? -64 : 64; return 1; }
	if (over == "" && fld_on == "" && (key == K_ESC || key == K_BACK) && su_n) { OverSet("suleave"); return 1; } return 0;
};
float(string n) SetupEnter = { if (n == "su") { FldFocus(""); SuCommit(); Sound("tick"); return 1; } if (n == "suname") { SuSaveAs(); return 1; } return 0; };
float() SetupBack = { if (scr == SCR_SETUP && su_n && over != "suleave") { OverSet("suleave"); return 1; } return 0; };
void() SetupInit = { sk_n = -1; ct_open = -1; ch_im_n = -1; cf_n = -1; registercvar("qwl_mouse_dpi", "800", 0); registercvar("qwl_pv_rect", "", 0); };
