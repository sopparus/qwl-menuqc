// setup2.qc -- SET UP YOUR QUAKE's CONTROLS: movement and mouse, shooting, team messages

string ct_cmd = "+forward|+back|+moveleft|+moveright|+jump|weapon 7;+jump;+attack;wait;-jump;wait;-attack|cmd orb|tp_msgreport|tp_msgtook|tp_msgsafe|tp_msghelp|tp_msgcoming|tp_msglost";
string ct_lab = "FORWARD|BACK|LEFT|RIGHT|JUMP|ROCKET JUMP|ORB|REPORT|TOOK|SAFE|HELP|COMING|LOST";
string ct_weap = "Axe|Shotgun|Super shotgun|Nailgun|Super nailgun|Grenade launcher|Rocket launcher|Lightning gun";
string ct_mdl = "v_axe|v_shot|g_shot|g_nail|g_nail2|g_rock|g_rock2|g_light";
const float W_ACT = 1; const float W_ADD = 2; const float W_KEY = 3; const float W_TGT = 4; const float W_VOICE = 5;
string ct_tip = "Press a key, or click here with the mouse button you want. ESC, or a click anywhere else: never mind.";
string ct_note, vo_note; float ct_help, ct_open;
const float RWS = 12;
float cr_n[3], cr_key[36], cr_tgt[36]; string cr_w[36];

void(float k, string cmd) CtBind = { local string was; was = getkeybind(k); ct_note = (was != "" && was != cmd) ? strcat(KeyName(k), " was \"", was, "\": now this.") : ""; SuBind(k, cmd); };
string(string s, float from) WeapsOf = { local float i, n, v; local string o; n = tokenize(s); o = ""; for (i = from; i < n; i++) { v = stof(argv(i)); if (v >= 1 && v <= 8) o = strcat(o, ftos(v)); } return o; };
string(string w) FireCmd = { local float i; local string s; s = "+fire"; for (i = 0; i < strlen(w); i++) s = strcat(s, " ", substring(w, i, 1)); return s; };
void(float l, float k, float t, string w) CtWrite = {
	if (l == 0) SuBind(k, FireCmd(w)); else if (l == 1) SuBind(k, strcat("bind ", keynumtostring(t), " ", FireCmd(w))); else SuBind(k, strcat("weapon ", w == "" ? "7" : substring(w, 0, 1)));
};
void() CtRead = {      // SHOOTING's keys, off the binds as they are; a list (a ;) is someone's own script
	local float i, l, t, j; local string b, w, c; cr_n[0] = 0; cr_n[1] = 0; cr_n[2] = 0;
	for (i = 1; i < SU_KEYS; i++) {
		b = su_b[i]; if (b == "") continue; if (strstrofs(b, ";") >= 0) continue; tokenize(b); c = strtolower(argv(0)); t = -1; w = "";
		if (c == "+fire" || c == "+fire_ar") { l = 0; w = WeapsOf(b, 1); }
		else if (c == "bind") { l = 1; c = argv(1); if (substring(argv(2), 0, 5) != "+fire") continue; t = stringtokeynum(c); if (t < 0) continue; w = WeapsOf(b, 3); }
		else if (c == "weapon" || c == "impulse") { l = 2; w = WeapsOf(b, 1); } else continue;
		if (w == "" || cr_n[l] >= RWS) continue; j = l * RWS + cr_n[l]; cr_key[j] = SuKey(i); cr_tgt[j] = t; cr_w[j] = w; cr_n[l]++;
	}
};
void(float w, float arg) CtWait = { su_wait = w; su_warg = arg; };
void(float key) CtTook = {
	local float w, a, i, old; local string s; w = su_wait; a = su_warg; su_wait = 0; Sound("tick");
	if (w == W_ACT) { s = Part(ct_cmd, a); old = SuKeyFor(s); if (old >= 0 && old != key) SuBind(old, ""); CtBind(key, s); }
	else if (w == W_ADD) CtBind(key, a == 0 ? "+fire 7" : a == 1 ? "bind mouse2 +fire 8 3 2 1" : "weapon 7");
	else if (w == W_KEY) { if (key == a) return; s = getkeybind(a); CtBind(key, s); SuBind(a, ""); }
	else if (w == W_TGT) { s = keynumtostring(key); if (s == "" || substring(s, 0, 1) == "<" || strstrofs(s, ";") >= 0 || strstrofs(s, "\"") >= 0 || strstrofs(s, " ") >= 0) { ct_note = strcat(KeyName(key), " can't be the key a switch rebinds: pick another."); return; } for (i = RWS; i < RWS + cr_n[1]; i++) if (cr_key[i] == a) CtWrite(1, a, key, cr_w[i]); }
	else if (w == W_VOICE) { s = Part(vo_cmds, a); old = SuKeyFor(s); if (old >= 0 && old != key) SuBind(old, ""); CtBind(key, s); vo_note = ct_note == "" ? "" : strcat(substring(ct_note, 0, strlen(ct_note) - 5), Part("PUSH TO TALK|MUTE / UNMUTE MY MIC|DEAFEN / UNDEAFEN", a), "."); ct_note = ""; }
	SuCount(); CtRead();
};
void(vector p, vector z, float f) Unbind = { local float id; id = Do(SU_CTL, "", f); PicC(p_x + z_x / 2, p_y + z_y / 2, 16, 16, "icon-trash", C_WHITE, Hot(id) ? 1 : 0.5); Hit(id, p, z); Tip(id, "Unbind"); };
void(vector p, vector z, float a, string label) SuCap = {
	local float id, key, more, w, hot, px; local string n; local vector c, cz;
	id = Do(SU_CTL, "", a); key = SuKeyFor(Part(ct_cmd, a)); more = su_more; w = (su_wait == W_ACT && su_warg == a); hot = (Hot(id) || Hot(id + 1)); c = p + V2(0, (hot && !w) ? 2 : 0); cz = z - '0 6 0';
	n = w ? "PRESS A KEY" : key >= 0 ? KeyName(key) : "UNBOUND"; px = HeadW(n, 24) > z_x - 20 ? 15 : 24; Nine(p + '0 6 0', cz, 10, w ? "rr-accent-dim" : "rr-bg", C_WHITE, 1); Nine(c, cz, 10, w ? "rr-accent" : hot ? "rr-surface-hi" : "rr-surface", C_WHITE, 1);
	HeadIn(c, cz - V2(0, label != "" ? 22 : 0), n, px, CENTER, (w || key >= 0) ? C_WHITE : C_DIM); if (label != "") LabelIn(c + V2(0, cz_y - 28), V2(z_x, 20), label, 8, 0.2, CENTER, w ? C_WHITE : C_FG2);
	if (more > 0 && !w) { TBody(); TextAt(c + '10 8 0', strcat("+", ftos(more)), 10, C_DIM); } Hit(id, p, z); if (key >= 0 && hot && !w) Unbind(c + V2(z_x - 30, 4), '26 26 0', 100 + a); if (w) Tip(id, ct_tip);
};
vector(vector p, vector z, string title, string line) CtCard = { Box(p, z, C_BOX); Head(p + '20 20 0', title, 18, C_WHITE); if (line != "") { TBody(); TextAt(p + '20 46 0', line, 11, C_DIM); return p + '20 76 0'; } return p + '20 58 0'; };
float() Cm360 = { local float s, y, d; s = cvar("sensitivity"); y = cvar("m_yaw"); d = cvar("qwl_mouse_dpi"); return (s > 0 && y > 0 && d > 0) ? 2.54 * 360 / (d * s * y) : 0; };
void(vector p, vector z) CtMove = {
	local float w, x, y, v, h, id; local vector c, q;
	w = (z_x - 20) / 2; c = CtCard(p, V2(w, z_y), "MOVEMENT", "Click a key, then press the one you want on it."); x = p_x + (w - 408) / 2; h = z_y - 96; y = c_y + (h - 324) / 2;
	SuCap(V2(x + 140, y), '128 100 0', 0, "FORWARD"); SuCap(V2(x + 280, y), '128 100 0', 6, "ORB"); y += 112; SuCap(V2(x, y), '128 100 0', 2, "LEFT"); SuCap(V2(x + 140, y), '128 100 0', 1, "BACK"); SuCap(V2(x + 280, y), '128 100 0', 3, "RIGHT"); y += 112; SuCap(V2(x, y), '268 100 0', 4, "JUMP"); SuCap(V2(x + 280, y), '128 100 0', 5, "ROCKET JUMP");
	p_x += w + 20; c = CtCard(p, V2(w, z_y), "MOUSE", "How fast your mouse turns you."); w -= 40; v = cvar("sensitivity"); SuLab(c, "SENSITIVITY"); q = c + '0 40 0';
	if (SuDrag(60, q - '12 18 0', V2(w - 116, 44))) { v = 0.5 + 19.5 * Clamp01((DragU() * (w - 116) - 12) / (w - 140)); SuSet("sensitivity", Fixed(v, 2)); }
	v = Clamp01((v - 0.5) / 19.5); Nine(q, V2(w - 140, 8), 4, "rr-surface", C_WHITE, 1); Nine(q, V2(max(8, (w - 140) * v), 8), 4, "rr-accent", C_WHITE, 1); Disc(q_x + (w - 140) * v, q_y + 4, 11, C_WHITE, 1); SuField(c + V2(w - 120, 22), '120 44 0', 1, cvar_string("sensitivity"));
	h = (w - 16) / 2; SuLab(c + '0 100 0', "MOUSE DPI"); SuField(c + '0 120 0', V2(h, 44), 2, ftos(cvar("qwl_mouse_dpi"))); SuLab(c + V2(h + 16, 100), "CM FOR A FULL TURN"); SuField(c + V2(h + 16, 120), V2(h, 44), 3, Fixed(Cm360(), 1));
	Para(c + '0 176 0', "Give your mouse's DPI and how far you want to move it for a full turn: the sensitivity follows. Or set the sensitivity: the turn follows.", 12, w, 18, C_DIM); SuSwitch(V2(c_x, p_y + z_y - 60), V2(w, 40), Do(SU_CTL, "", 200), "INVERT MOUSE", cvar("m_pitch") < 0);
};

// --- SHOOTING

string ct_cam = "-5.029 253.919 0.7749 1.5|-9.029 119.745 0.5529 1.9|31.569 105.881 0.6166 1|30.318 77.274 0.6569 1.05|31.98 121.568 0.6249 1.1|28.564 77.449 0.6209 1|30.471 115.004 0.6095 1|30.151 93.128 0.6265 1.05";      // each one's camera (Fig), and how much bigger it's shown
void(vector p, vector z, float w, float lit, float hot, float wide) Weapon3 = {      // a weapon side on in p, z: lit, else a dark shape of it; hot, turning; cut to wide (0: not)
	local float h, k; local vector c; if (clip_on && (p_y < clip_p_y - 1 || p_y + z_y > clip_p_y + clip_z_y + 1)) return;
	tokenize(Part(ct_cam, w - 1)); c = V3(stof(argv(0)), stof(argv(1)), stof(argv(2))); h = min(z_x * 0.9, z_y * 1.6); k = p_y + z_y / 2 + h * 0.2; h = min(h * stof(argv(3)), CH); if (!wide || wide > h) wide = h;
	fg_yaw = -90 + (hot ? Mod(ui_t * 90, 360) : 0); fg_fr = 0; fg_map = 0; fg_add = 0; fg_rgb = (lit ? C_WHITE : hot ? C_DIM * 0.35 : C_S3 * 0.35); Fig(strcat("progs/", Part(ct_mdl, w - 1), ".mdl"), V3(p_x + z_x / 2, k, h), wide, c, 15, 0, '0 0 0', 1);
};
float(float t) Clash = { local float i; if (t < 0) return 0; if (getkeybind(t) == "") return 0; for (i = 0; i < cr_n[0]; i++) if (cr_key[i] == t) return 0; return 1; };
void(vector p, vector z, float sl) KeyTile = {
	local float id, l, on, n, w; local vector c, a; l = floor(sl / RWS); id = Do(SU_CTL, "", 300 + sl); on = ct_open == sl; c = z - '0 4 0'; w = stof(substring(cr_w[sl], 0, 1)); n = l == 2 ? 1 : strlen(cr_w[sl]);
	Nine(p + '0 4 0', c, 8, "rr-bg", C_WHITE, 1); Nine(p, c, 8, on ? "rr-surface-3" : Hot(id) ? "rr-surface-2" : "rr-surface", C_WHITE, 1); if (on) Nine(p - '1 1 0', c + '2 2 0', 8, "rim-accent", C_WHITE, 1); HeadIn(p + '4 4 0', V2(z_x - 8, 24), KeyName(cr_key[sl]), 15, CENTER, C_WHITE);
	a = p + '8 30 0'; if (l == 1) { LabelIn(V2(p_x, a_y - 2), V2(z_x, 12), strcat("SETS ", KeyName(cr_tgt[sl])), 7, 0.15, CENTER, C_DIM); a_y += 12; } Weapon3(a, V2(z_x - 16, p_y + c_y - 6 - a_y), w, 1, 0, 0); if (n > 1) BodyIn(p + V2(0, c_y - 18), V2(z_x - 6, 14), strcat("+", ftos(n - 1)), 10, RIGHT, C_DIM); Hit(id, p, z);
};
string(float l) ListHelp = {
	return l == 0 ? "A fire key shoots. It tries its weapons in order and fires the first one you have, with ammo: MOUSE1 set to rocket launcher, then lightning gun, fires rockets when you have them, else the lightning gun."
	: l == 1 ? "A switch key changes what another key fires. Bind Q to set MOUSE2 to the rocket launcher, and after you press Q, MOUSE2 fires rockets until another switch key changes it. One fire button, and your other keys pick what it fires."
	: "A select key only takes a weapon out, without firing it: press 7 and you're holding the rocket launcher, then fire it with your fire key.";
};
void(vector p, vector z) KeyList = {
	local float cols, tw, th, tot, l, i, y, id, w, wt; local vector lz, t; local string s;
	lz = z - '0 56 0';
	for (cols = 4; cols <= 8; cols++) { tw = (lz_x - (cols - 1) * 8) / cols; th = min(84, tw * 0.8); tot = 0; for (l = 0; l < 3; l++) tot += 48 + floor((cr_n[l] + cols) / cols) * (th + 8); if (tot <= lz_y) break; } if (cols > 8) cols = 8;
	Clip(p - '3 3 0', lz + '6 6 0'); y = p_y - su_whp[2];
	for (l = 0; l < 3; l++) {
		s = Part("FIRE|SWITCH|SELECT", l); HeadIn(V2(p_x, y), '200 28 0', s, 17, LEFT, C_WHITE); w = p_x + HeadW(s, 17) + 20; id = Do(SU_CTL, "", 350 + l); Disc(w, y + 14, 10, (Hot(id) || ct_help == l + 1) ? C_FG2 : C_DIM, 1); BodyIn(V2(w - 10, y + 4), '20 20 0', "?", 12, CENTER, C_BOX); Hit(id, V2(w - 10, y + 4), '20 20 0'); if (Hot(id) || ct_help == l + 1) { tip_ask = ListHelp(l); tip_p = V2(w - 10, y + 4); tip_z = '20 20 0'; } y += 34;
		for (i = 0; i <= cr_n[l]; i++) {
			t = V2(p_x + Mod(i, cols) * (tw + 8), y + floor(i / cols) * (th + 8)); if (i < cr_n[l]) { KeyTile(t, V2(tw, th), l * RWS + i); continue; }
			id = Do(SU_CTL, "", 360 + l); wt = (su_wait == W_ADD && su_warg == l); Nine(t, V2(tw, th - 4), 8, wt ? "rr-accent" : Hot(id) ? "rr-surface-hi" : "rr-surface", C_WHITE, 1); HeadIn(t, V2(tw, th - 4), wt ? "PRESS A KEY" : "+", wt ? 12 : 26, CENTER, (wt || Hot(id)) ? C_WHITE : C_DIM); Hit(id, t, V2(tw, th)); Tip(id, wt ? ct_tip : strcat("Add a ", Part("fire|switch|select", l), " key"));
		}
		y += floor((cr_n[l] + cols) / cols) * (th + 8) + 14;
	}
	ClipEnd(); SuWheel(2, p, lz, tot - lz_y); SuBar(p - '2 0 0', lz, su_whp[2], tot - lz_y); y = p_y + z_y - 40; Nine(V2(p_x, y), V2(z_x, 40), 8, "rr-surface", C_WHITE, 1); LabelIn(V2(p_x + 14, y), '200 40 0', "BACK TO SHOTGUN", 9, 0.2, LEFT, C_FG2); w = p_x + z_x - 6;
	for (i = 2; i >= 0; i--) { th = i == 2 ? 112 : i ? 84 : 76; w -= th; id = Do(SU_CTL, "", 210 + i); tot = cvar("cl_weaponhide") == i; Nine(V2(w, y + 5), V2(th, 30), 8, tot ? "rr-accent" : Hot(id) ? "rr-surface-3" : "rr-surface", C_WHITE, 1); LabelIn(V2(w, y + 5), V2(th, 30), Part("NEVER|ALWAYS|ONLY IN 4ON4", i), 9, 0.18, CENTER, tot ? C_WHITE : C_FG2); Hit(id, V2(w, y + 5), V2(th, 30)); Tip(id, i == 2 ? "Only on deathmatch 1 servers, which is 4on4: there you drop the weapon you hold when you die. Duels and 2on2 are deathmatch 3." : "After firing, whether you switch back to the shotgun."); w -= 4; }
};
void(vector p, vector z, float sl) KeyEdit = {
	local float l, k, w, id, x, cy, i, wn, at, hot, tw, th; local string s; local vector g, t;
	l = floor(sl / RWS); k = cr_key[sl]; w = (su_wait == W_KEY && su_warg == k); id = Do(SU_CTL, "", 400 + sl); Nine(p + '0 5 0', '150 56 0', 10, w ? "rr-accent-dim" : "rr-bg", C_WHITE, 1); Nine(p, '150 56 0', 10, w ? "rr-accent" : Hot(id) ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1); HeadIn(p, '150 56 0', w ? "PRESS A KEY" : KeyName(k), w ? 14 : 22, CENTER, C_WHITE); Hit(id, p, '150 56 0'); Tip(id, w ? ct_tip : "Click, then press another key for it.");
	x = p_x + 168; cy = p_y + 28;
	if (l == 1) { Head(V2(x, cy - 8), "SETS", 15, C_FG2); x += HeadW("SETS", 15) + 12; w = su_wait == W_TGT; id = Do(SU_CTL, "", 450 + sl); t = V2(x, cy - 20); Nine(t, '110 40 0', 8, w ? "rr-accent" : Hot(id) ? "rr-surface-3" : "rr-surface-2", C_WHITE, 1); LabelIn(t, '110 40 0', w ? "PRESS A KEY" : KeyName(cr_tgt[sl]), 9, 0.15, CENTER, C_WHITE); if (w) Tip(id, ct_tip); if (Clash(cr_tgt[sl])) Disc(x + 104, cy - 14, 4, C_GOLD, 1); Hit(id, t, '110 40 0'); Head(V2(x + 122, cy - 8), "TO FIRE", 15, C_FG2); }
	else { s = ""; if (!l) for (i = RWS; i < RWS + cr_n[1]; i++) if (cr_tgt[i] == k) s = strcat(s, s == "" ? "" : ", ", KeyName(cr_key[i])); Head(V2(x, cy - 8), l == 2 ? "TAKES OUT" : s == "" ? "FIRES" : strcat("FIRES  -  CHANGED BY ", s), 15, C_FG2); }
	Button(Do(SU_CTL, "", 500 + sl), V2(p_x + z_x - 120, p_y + 8), '120 40 0', BTN_MUTED, "REMOVE"); BodyIn(V2(p_x, p_y + z_y - 18), V2(z_x, 18), l == 2 ? "Click the weapon it takes out." : "Click weapons in the order it tries them. Again to take one out.", 12, CENTER, C_DIM);
	g = p + '0 76 0'; tw = (z_x - 36) / 4; th = (z_y - 106 - 12) / 2;
	for (i = 0; i < 8; i++) {
		wn = 8 - i; t = g + V2(Mod(i, 4) * (tw + 12), floor(i / 4) * (th + 12)); at = strstrofs(cr_w[sl], ftos(wn)); if (l == 2 && at > 0) at = -1; id = Do(SU_CTL, "", 550 + wn); hot = Hot(id);
		Nine(t, V2(tw, th), 10, at >= 0 ? (hot ? "rr-surface-3" : "rr-surface-2") : hot ? "rr-surface-hi" : "rr-surface", C_WHITE, 1); if (at >= 0) Nine(t - '1 1 0', V2(tw + 2, th + 2), 10, "rim-accent", C_WHITE, 1); Weapon3(t + '12 10 0', V2(tw - 24, th - 44), wn, at >= 0, hot, tw - 4); LabelIn(t + V2(0, th - 32), V2(tw, 22), Part(ct_weap, wn - 1), 9, 0.2, CENTER, at >= 0 ? C_WHITE : C_DIM);
		if (at >= 0 && l != 2) { Disc(t_x + 20, t_y + 20, 11, C_ACCENT, 1); HeadIn(t + '9 9 0', '22 22 0', ftos(at + 1), 13, CENTER, C_WHITE); } Hit(id, g + V2(Mod(i, 4) * z_x / 4, floor(i / 4) * (z_y - 106) / 2), V2(z_x / 4, (z_y - 106) / 2));
	}
};
void(vector p, vector z) CtShoot = {
	local float w, l; local vector c, e; if (ct_open >= 0) { l = floor(ct_open / RWS); if (Mod(ct_open, RWS) >= cr_n[l]) ct_open = -1; } if (ct_open < 0) for (l = 2; l >= 0; l--) if (cr_n[l]) ct_open = l * RWS;
	w = (z_x - 20) / 2; c = CtCard(p, V2(w, z_y), "YOUR KEYS", ""); KeyList(c, V2(w - 40, z_y - 78)); e = p + V2(w + 20, 0); l = floor(ct_open / RWS); c = CtCard(e, V2(w, z_y), ct_open < 0 ? "NO KEYS YET" : Part("FIRE KEY|SWITCH KEY|SELECT KEY", l), "");
	if (ct_open >= 0) KeyEdit(c, V2(w - 40, z_y - 78), ct_open); else BodyIn(c, V2(w - 40, z_y - 78), "Add a fire key on the left: the key you shoot with.", 13, CENTER, C_DIM);
};
void(vector p, vector z) CtTeam = {
	local float a, w, h, x, kh; local vector t, in, v, c; local string word;
	w = (z_x - 40) / 3; h = (z_y - 20) / 2;
	for (a = 0; a < 6; a++) {
		t = p + V2(Mod(a, 3) * (w + 20), floor(a / 3) * (h + 20)); in = t + '24 24 0'; word = Part("||safe|help|coming|lost", a); c = a == 2 ? '0.2902 0.8706 0.5020' : a == 3 ? C_GOLD : a == 5 ? C_LOSS : C_WHITE; Box(t, V2(w, h), C_BOX); Head(in, Part(ct_lab, 7 + a), 30, c); TBody(); TextAt(in + '0 42 0', Part("Where you are, what you have.|The item you just picked up.|No enemy where you are.|Enemies here: come.|On your way.|Died here, or lost it.", a), 13, C_DIM);
		kh = min(112, h - 122); SuCap(V2(in_x, in_y + 74 + (h - 122 - kh) / 2), V2(150, kh), 7 + a, ""); v = V2(in_x + 166, in_y + 74 + (h - 174) / 2 + 6); SuLab(v + '2 -18 0', "EXAMPLE"); Nine(v, V2(w - 214, 52), 10, "rr-bg", C_WHITE, 1); Clip(v, V2(w - 214, 52)); x = v_x + 14;
		BodyIn(V2(x, v_y), '400 52 0', "Player 1: ", 14, LEFT, C_T2); TBody(); x += TextW("Player 1: ", 14); BodyIn(V2(x, v_y), '400 52 0', word, 14, LEFT, c); TBody(); x += TextW(word, 14); BodyIn(V2(x, v_y), '400 52 0', Part("ra:150/100 rl:12 [quad]|took ra [ra]| [quad] ra/rl| [quad] 2| [ya]| [quad]", a), 14, LEFT, C_WHITE); ClipEnd();
	}
};
void(vector p, vector z, float t) SuControls = {
	local float o; o = PushA(HeadIn_(3, 0.05, 0.5)); if (ct_note != "") { TBody(); TextAt(p, Fit(ct_note, 12, z_x), 12, C_DIM); } p_y += 28; z_y -= 28; CtRead(); if (t == 0) CtMove(p, z); else if (t == 1) CtShoot(p, z); else CtTeam(p, z); PopA(o);
};
void(float f) CtPress = {
	local float l, at, w; local string s; ct_help = 0; Sound("tick");
	if (f < 13) { CtWait(W_ACT, f); return; }
	if (f >= 100 && f < 113) { l = SuKeyFor(Part(ct_cmd, f - 100)); if (l >= 0) SuBind(l, ""); }
	else if (f == 200) SuSet("m_pitch", ftos(0 - cvar("m_pitch"))); else if (f >= 210 && f < 213) { SuSet("cl_weaponhide", ftos(f - 210)); SuSet("cl_weaponhide_axe", "0"); }
	else if (f >= 300 && f < 336) ct_open = f - 300; else if (f >= 350 && f < 353) ct_help = f - 349; else if (f >= 360 && f < 363) { CtWait(W_ADD, f - 360); return; }
	else if (f >= 400 && f < 436) { CtWait(W_KEY, cr_key[f - 400]); return; } else if (f >= 450 && f < 486) { CtWait(W_TGT, cr_key[f - 450]); return; } else if (f >= 500 && f < 536) SuBind(cr_key[f - 500], "");
	else if (f > 550 && f < 559 && ct_open >= 0) {
		l = floor(ct_open / RWS); w = f - 550; s = cr_w[ct_open]; at = strstrofs(s, ftos(w)); if (l == 2) s = ftos(w); else if (at >= 0) { if (strlen(s) > 1) s = strcat(substring(s, 0, at), substring(s, at + 1, 9)); } else s = strcat(s, ftos(w)); CtWrite(l, cr_key[ct_open], cr_tgt[ct_open], s);
	}
	SuCount(); CtRead();
};
