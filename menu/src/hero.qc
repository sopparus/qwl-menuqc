// hero.qc -- the warrior: baked by the original client (tools/bake.sh), breathing and looking round here, and CUSTOMIZATION's HERO view

float he_st, he_worn, he_try, he_slot;      // the helmet he wears (0 combat, 1 viking, 2 hairpiece), one tried on (-1 none), the slot open
float lk_mx, lk_my, lk_moved, lk_yaw, lk_pitch, lk_w, he_yaw, he_drag, he_touch, he_click, he_dx, he_list_t0;
vector he_over, he_overz;
const float HERO_LIFT = 0.4;      // how his head rides on a breath, of 600 (tools/bakepack.py measures it)

string(float i) HelmArt = { return i == 1 ? "viking" : i == 2 ? "hairpiece" : "combat"; };

float(float x) Smooth = { x = Clamp01(x); return x * x * (3 - 2 * x); };
float(float y, float x) ATan = {      // degrees, x > 0
	local float t, a, b; t = fabs(y) / x; a = t > 1 ? 1 / t : t; b = a * a; a *= 57.29578 * (0.999866 + b * (-0.3302995 + b * (0.180141 + b * (-0.085133 + b * 0.0208351)))); if (t > 1) a = 90 - a; return y < 0 ? -a : a;
};

// --- his idle

float(float slot, float w) HeDice = { return Hash(slot * 977 + w * 131 + 3); };
void(float x, float y, float depth) HeLookAt = {      // his eyes on the pointer for a while after it moves
	local float mx, my, ty, tp, tw;
	mx = ui_mouse_x / ui_v; my = ui_mouse_y / ui_v;
	if (fabs(mx - lk_mx) + fabs(my - lk_my) > 0.5) lk_moved = ui_t;
	lk_mx = mx; lk_my = my; ty = 0; tp = 0; tw = 0;
	if (ui_t - lk_moved < 3.5 && lk_moved) { tw = 1; ty = bound(-32, ATan(mx - x, depth), 32); tp = bound(-10, ATan(y - my, depth), 14); }
	lk_yaw = Ease(lk_yaw, ty, ui_dt, tw ? 6 : 2); lk_pitch = Ease(lk_pitch, tp, ui_dt, tw ? 6 : 2); lk_w = Ease(lk_w, tw, ui_dt, tw ? 5 : 1.2);
};
vector() HeIdle = {      // x: his head's turn, y: its nod, z: the breath
	local float p, k, slot, in, start, hold, yaw, pitch;
	p = Mod((ui_t + 1.3) / 4.6, 1); k = p < 0.4 ? Smooth(p / 0.4) : p < 0.85 ? 1 - Smooth((p - 0.4) / 0.45) : 0;
	slot = floor(ui_t / 10); in = ui_t - slot * 10; yaw = 0; pitch = 0; start = 1 + 2.5 * HeDice(slot, 1); hold = 1.4 + 1.4 * HeDice(slot, 2);
	if (HeDice(slot, 0) >= 0.3 && in >= start && in <= start + 2.3 + hold) {
		p = in < start + 1 ? Smooth(in - start) : in < start + 1 + hold ? 1 : 1 - Smooth((in - start - 1 - hold) / 1.3);
		yaw = p * (HeDice(slot, 3) < 0.5 ? -1 : 1) * (7 + 8 * HeDice(slot, 4)); pitch = p * (-2 + 5 * HeDice(slot, 5));
	}
	return V2(yaw + (lk_yaw - yaw) * lk_w, pitch + (-lk_pitch - pitch) * lk_w) + '0 0 1' * k;
};

// --- him

float(float i) HeCol17 = { return Mod(i, 17) / 17; };
void(string pic, vector p, vector z, float cx, float cy, float fx, float fy, vector c, float add) HeadMix = {      // the four nearest of the 17 x 5 heads, blended
	local float i, w, tot, x, y; local vector uv;
	tot = 0; uv = V2(1 / 17, 1 / 5);
	for (i = 0; i < 4; i++) {
		x = cx + Mod(i, 2); y = cy + floor(i / 2); w = (Mod(i, 2) ? fx : 1 - fx) * (i > 1 ? fy : 1 - fy); if (w < 0.004) continue;
		tot += w; SubPic(p, z, pic, V2(x / 17, y / 5), uv, c, add ? w : w / tot);
	}
};
void(float cx, float foot, float h, float yaw, vector light, float wear) Hero = {
	local float k, f, i, t; local vector p, z, pose, hp, hz; local string s;
	k = h / 600; s = HelmArt(wear); z = V2(300 * k, 660 * k); p = V2(cx - 150 * k, foot - 590 * k);
	yaw = yaw - 360 * floor((yaw + 180) / 360);
	if (fabs(yaw) > 3.75) { i = Mod(floor(yaw / 7.5 + 0.5) + 48, 48); SubPic(p, z, strcat("hero/turn-", s), V2(Mod(i, 12) / 12, floor(i / 12) / 4), V2(1 / 12, 0.25), C_WHITE, 1); return; }
	HeLookAt(cx, foot - h * 0.82, h * 0.9); pose = HeIdle(); f = pose_z * 7; i = min(floor(f), 6); f -= i;
	SubPic(p, z, "hero/body", V2(Mod(i, 4) / 4, floor(i / 4) / 2), '0.25 0.5 0', C_WHITE, 1); t = i + 1; if (f > 0.01) SubPic(p, z, "hero/body", V2(Mod(t, 4) / 4, floor(t / 4) / 2), '0.25 0.5 0', C_WHITE, f);
	hp = p + V2(86 * k, (20 - HERO_LIFT * pose_z) * k); hz = V2(128 * k, 128 * k); pose_x = bound(0, (pose_x + 32) / 4, 15.999); pose_y = bound(0, (10 - pose_y) / 6, 3.999);
	HeadMix(strcat("hero/head-", s), hp, hz, floor(pose_x), floor(pose_y), pose_x - floor(pose_x), pose_y - floor(pose_y), C_WHITE, 0);
	ui_add = 1;
	SubPic(p, z, "hero/body-rim", V2(Mod(i, 4) / 4, floor(i / 4) / 2), '0.25 0.5 0', light, 1 - f); if (f > 0.01) SubPic(p, z, "hero/body-rim", V2(Mod(t, 4) / 4, floor(t / 4) / 2), '0.25 0.5 0', light, f);
	HeadMix(strcat("hero/head-", s, "-rim"), hp, hz, floor(pose_x), floor(pose_y), pose_x - floor(pose_x), pose_y - floor(pose_y), light, 1);
	ui_add = 0;
};
void(float cx, float foot, float h, vector c, float a) HeroGlow = { ui_add = 1; PicC(cx, foot - h * 0.45, h * 1.3, h * 1.2, "glow-white", c, 0.14 * a); PicC(cx, foot, h * 0.7, 60 * W, "glow-white", c, 0.35 * a); ui_add = 0; };

// --- CUSTOMIZATION: HERO

const float HE_SLOT = 210;
const float HE_PART = 211;
const float HE_WEAR = 212;
const float HE_TURN = 213;

string(float s) SlotName = { return Part("HELMET|SHOULDERS|CLOAK|ARMOR|BRACERS|GLOVES|BELT|PANTS|BOOTS|TRINKET", s); };
string(float s) SlotParts = {      // the first is what he has; the rest to come (the helmets: three he has)
	if (s == 0) return "COMBAT|VIKING|HAIRPIECE|HORNED SKULL|GLADIATOR"; if (s == 1) return "STANDARD|SPIKED PAULDRONS|BONE MANTLE|IRON PLATES"; if (s == 2) return "NONE|TATTERED CLOAK|WAR BANNER|SLIPGATE ROBE"; if (s == 3) return "STANDARD|CHAINMAIL|PLATE CUIRASS|RUNE VEST"; if (s == 4) return "STANDARD|LEATHER WRAPS|STEEL VAMBRACES";
	if (s == 5) return "STANDARD|GAUNTLETS|CLAWED GRIPS"; if (s == 6) return "STANDARD|AMMO BELT|CHAMPION'S GIRDLE"; if (s == 7) return "STANDARD|CHAIN LEGGINGS|WAR KILT"; if (s == 8) return "STANDARD|IRON GREAVES|JUMP BOOTS"; return "NONE|QUAD CHARM|RING OF SHADOWS|ELDER SIGIL";
};
float(float s, float i) PartSoon = { return i >= (s ? 1 : 3); };
vector(float s) SlotSpan = {      // where on him its picture looks, from his foot to the top of his head
	if (s == 0) return '0.78 1.02 0'; if (s == 1) return '0.66 0.92 0'; if (s == 3) return '0.5 0.86 0'; if (s == 4) return '0.4 0.62 0'; if (s == 5) return '0.34 0.56 0'; if (s == 6) return '0.5 0.64 0'; if (s == 7) return '0.16 0.56 0'; if (s == 8) return '-0.02 0.28 0'; return '0 0 0';
};
void(vector p, vector z, vector a, vector az, float s, float i, float lit) PartArt = {
	local vector sp, c; local float h, k, f, cx, foot;
	sp = SlotSpan(s); Clip(p + '1 1 0', z - '2 2 0');
	if (sp_y <= sp_x) { if (PartSoon(s, i)) PicC(a_x + az_x / 2, a_y + az_y / 2, az_y * 0.42, az_y * 0.42, "icon-lock", C_FAINT, 1); ClipEnd(); return; }
	c = '1 1 1' * (0.45 + 0.55 * lit);
	if (s == 0 && i < 3) { f = Mod(floor((ui_t * 25 + i * 90) / 15 + 0.5), 24); SubPic(a, az, strcat("hero/part-", HelmArt(i)), V2(Mod(f, 6) / 6, floor(f / 6) / 4), V2(1 / 6, 0.25), c, 1); ClipEnd(); return; }
	h = az_y / (sp_y - sp_x); k = h / 600; cx = a_x + az_x / 2; foot = a_y + az_y + sp_x * h; SubPic(V2(cx - 150 * k, foot - 590 * k), V2(300 * k, 660 * k), "hero/turn-combat", '0.25 0 0', V2(1 / 12, 0.25), PartSoon(s, i) ? '0.16 0.16 0.18' : c, 1); ClipEnd();
};
void(float i) HeView = { if (he_slot != i) { he_slot = i; he_try = -1; he_list_t0 = ui_t; } };
float(float i) HeIn = { return Stagger(min(ui_t - he_list_t0, PageT()), min(i, 24), 0.03, 0.5); };
void() HeroTab = {
	local float x, right, top, bot, foot, hh, cx, e, y, bs, i, n, id, o, lr, on, show, soon, w; local vector p, z, a, r; local string s;
	x = 68; right = CW - 68; top = SUB_END + 22 * W; bot = PB - 22 * W; foot = bot - 72 * W; hh = foot - SUB_END - 14 * W; lr = x + 396 * W; cx = (lr + right - 300 * W) / 2; e = ViewIn(1, 0.03, 0.5); if (he_list_t0 < view_t0) he_list_t0 = view_t0;
	if (!he_drag && ui_t - he_touch > 4) he_yaw -= he_yaw * min(1, ui_dt * 3);
	if (he_drag) { i = MouseX(); he_yaw += (i - he_dx) * 0.45; he_dx = i; he_touch = ui_t; }
	ui_add = 1; PicC(cx, foot - hh * 0.45, hh * 1.4, hh * 1.3, "glow-white", C_ACCENT, 0.1 * e); PicC(cx, foot, hh * 1.2, 2 * W, "line-fade", C_WHITE, 0.22 * e); ui_add = 0;
	// his name, the slots, the open one's parts
	o = PushA(ViewIn(0, 0.03, 0.5)); THead(); ttr = 0.02; TextAt(V2(x, top + 8 * W * (1 - ViewIn(0, 0.03, 0.5))), "WARRIOR", 58 * W, C_WHITE); y = top + CapH(58 * W) + 14 * W; Label(V2(x + 3 * W, y), strcat(SlotName(he_slot), "  ", he_slot ? "1/" : "3/", ftos(Parts(SlotParts(he_slot)))), 12 * W, 0.3, C_FG2); PopA(o); y += CapH(12 * W) + 26 * W;
	bs = min(46 * W, (bot - y - 12 * W - 45 * W) / 10); z = V2(bs + 12 * W, 10 * bs + 57 * W); o = PushA(ViewIn(1, 0.03, 0.5)); Box(V2(x, y), z, C_BOX); PopA(o);
	for (i = 0; i < 10; i++) {
		id = Do(HE_SLOT, "", i); on = i == he_slot; p = V2(x + 6 * W, y + 6 * W + i * (bs + 5 * W)); r = V2(bs, bs); o = PushA(ViewIn(2 + i, 0.03, 0.5)); Grow(id, p, r); Box(p, r, on ? C_PICKED : Hot(id) ? C_BOXHOT : C_BOXTOP);
		PartArt(p, r, p + '4 4 0' * W, r - '8 8 0' * W, i, i ? 0 : (he_try >= 0 && he_slot == 0) ? he_try : he_worn, (on || Hot(id)) ? 1 : 0.55); if (on) Nine(p, r, RAD, "rim-accent", C_WHITE, 1); else if (Hot(id)) Nine(p, r, RAD, "rim-dim", C_WHITE, 1); Tip(id, SlotName(i)); Hit(id, p, r); GrowEnd(); PopA(o);
	}
	a = V2(x + bs + 20 * W, y); o = PushA(ViewIn(2, 0.03, 0.5)); Box(a, V2(330 * W, z_y), C_BOX); PopA(o); n = Parts(SlotParts(he_slot)); show = he_try >= 0 ? he_try : he_slot ? 0 : he_worn;
	for (i = 0; i < n; i++) {
		id = Do(HE_PART, "", i); soon = PartSoon(he_slot, i); on = i == (he_slot ? 0 : he_worn); p = a + V2(8 * W, 8 * W + i * 60 * W); r = V2(314 * W, 54 * W); o = PushA(HeIn(1 + i)); Grow(id, p, r); if (i == he_try || Hot(id)) Box(p, r, i == he_try ? C_PICKED : C_BOXHOT);
		Box(p + '6 6 0' * W, '42 42 0' * W, C_BOXTOP); PartArt(p + '6 6 0' * W, '42 42 0' * W, p + '6 6 0' * W, '42 42 0' * W, he_slot, i, (i == he_try || Hot(id) || on) ? 1 : 0.6);
		tf = F_DISP; ttr = 0.04; TextIn(p + V2(62 * W, 0), V2(210 * W, 54 * W), Fit(Part(SlotParts(he_slot), i), 15 * W, 172 * W), 15 * W, LEFT, (i == he_try || on) ? C_WHITE : Hot(id) ? C_FG : soon ? C_DIM : C_FG2);
		if (soon) { PicC(p_x + r_x - 23 * W, p_y + 27 * W, 14 * W, 14 * W, "icon-lock", C_DIM, 1); LabelIn(p, V2(r_x - 40 * W, 54 * W), "SOON", 9 * W, 0.3, RIGHT, C_FAINT); }
		if (on) { Disc(p_x + r_x - 22 * W, p_y + 27 * W, 9 * W, C_ACCENT, 1); PicC(p_x + r_x - 22 * W, p_y + 27 * W, 11.7 * W, 11.7 * W, "icon-check", C_WHITE, 1); }
		if (i == he_try) Nine(p, r, RAD, "rim-accent", C_WHITE, 1); Hit(id, p, r); GrowEnd(); PopA(o);
	}
	HeroGlow(cx, foot, hh, C_ACCENT, e); o = PushA(e); Hero(cx, foot, hh, he_yaw, C_ACCENT, (he_slot == 0 && he_try >= 0 && he_try < 3) ? he_try : he_worn); PopA(o); HitQuiet(Do(HE_TURN, "", 0), V2(cx - hh * 0.3, foot - hh), V2(hh * 0.6, hh));
	// the part on show, named on the right
	soon = PartSoon(he_slot, show); on = show != (he_slot ? 0 : he_worn); o = PushA(HeIn(2)); y = foot - hh * 0.5 - CapH(42 * W); s = Part(SlotParts(he_slot), show); THead(); ttr = 0.02; TextAt(V2(right - TextW(s, 42 * W), y + 8 * W * (1 - HeIn(2))), s, 42 * W, C_WHITE); y += CapH(42 * W) + 16 * W;
	s = SlotName(he_slot); w = LabelW(s, 10 * W, 0.3) + 28 * W; Card(V2(right - w, y), V2(w, CapH(10 * W) + 16 * W), C_S1, 1); Label(V2(right - w + 14 * W, y + 8 * W), s, 10 * W, 0.3, C_ACCENT); y += CapH(10 * W) + 38 * W;
	LabelR(right, y, soon ? "COMING SOON" : (he_slot == 2 || he_slot == 9) ? "NOTHING WORN HERE YET" : on ? "TRYING ON  -  EQUIP TO KEEP IT" : "WORN", 10.5 * W, 0.25, on ? C_FG2 : C_DIM); PopA(o);
	o = PushA(ViewIn(4, 0.03, 0.5)); p = V2(cx - 100 * W, foot + 18 * W); Button(Do((on && !soon) ? HE_WEAR : A_NONE, "", show), p, '200 42 0' * W, (on && !soon) ? BTN_PRIMARY : BTN_MUTED, soon ? "COMING SOON" : on ? "EQUIP" : "EQUIPPED"); LabelC(cx, p_y + 54 * W, "DRAG TO TURN HIM", 9 * W, 0.3, C_FAINT); PopA(o); sc_max = 0;
};
float(float k, float f) HeroPress = {
	if (k == HE_SLOT) { HeView(f); Sound("tick"); }
	else if (k == HE_PART) { he_try = he_try == f ? -1 : f; Sound("tick"); }
	else if (k == HE_WEAR) { he_worn = f; he_try = -1; cvar_set("qwl_hero", ftos(f)); Sound("confirm"); }
	else if (k == HE_TURN) { if (ui_t - he_click < 0.35) { he_yaw = 0; he_touch = -100; } else { he_drag = 1; he_dx = MouseX(); } he_click = ui_t; }
	else return 0;
	return 1;
};
