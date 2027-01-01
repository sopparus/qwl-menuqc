// SHOP: covers, frames and avatars for your card, bought with Runes. After qwl_page_shop.c and
// qwl_page_shop_store.c. Runes themselves are never bought here.

const float SP_ITEM = 100;             // pressed: an item, to the showroom (f)...
const float SP_CAT = 101;              // ...a kind's tile...
const float SP_TIER = 102;             // ...a tier's chip...
const float SP_ACT = 103;              // ...BUY / EQUIP on item f...
const float SP_STEP = 104;             // ...the showroom's arrows
const vector C_AMBER = '1 0.745 0.451'; const vector C_CORE = '1 0.929 0.824'; const vector C_HALO = '0.902 0.549 0.275'; const vector C_PSTAGE = '0.098 0.094 0.125';

// what an item is, a bit each: what a list wants is a sum of them
const float SC_PREM = 1; const float SC_LIVE = 2; const float SC_STAT = 4; const float SC_NEWF = 8; const float SC_OLDF = 16; const float SC_LIVE1 = 32; const float SC_AV = 64; const float SC_LEG = 128; const float SC_STAT1 = 256; const float SC_EVT = 512;      // (an earlier season's premium ones: none, they've left the shop)
float it_cat[ITEMS], sf_n, sf_i[32], sp_ready, sp_tier, sp_show, sp_conf, sp_sel;
void() ShopReady = {
	local float i;
	OwnedRead(); if (sp_ready) return;
	sp_ready = 1; sp_show = -1; sp_sel = -1;
	for (i = 5; i < ITEMS; i++) it_cat[i] = it_kind[i] == K_AVATAR ? SC_AV : it_kind[i] == K_FRAME ? (it_sea[i] == SHOP_SEASON ? SC_NEWF : SC_OLDF) : !it_sea[i] ? SC_LEG : it_evt[i] ? SC_EVT : it_sea[i] == SHOP_SEASON ? (it_tier[i] == "premium" ? SC_PREM : it_tier[i] == "living" ? SC_LIVE : SC_STAT) : it_tier[i] == "premium" ? 0 : it_tier[i] == "living" ? SC_LIVE1 : SC_STAT1;
	local float j; sf_n = 0; for (i = 5; i < ITEMS && sf_n < 32; i++) if (it_feat[i] >= 0 && it_cat[i]) { for (j = sf_n; j > 0 && it_feat[sf_i[j - 1]] > it_feat[i]; j--) sf_i[j] = sf_i[j - 1]; sf_i[j] = i; sf_n++; }      // the featured, in their order
};
float ls_n, ls_i[ITEMS], ls_own;
void(float want, float most) ShopPick = {      // into ls_i: the featured first, then as they come
	local float i, j;
	ls_n = 0; for (i = 0; i < sf_n; i++) { j = sf_i[i]; if (it_cat[j] & want) { ls_i[ls_n] = j; ls_n++; } }
	for (i = 5; i < ITEMS && ls_n < most; i++) if ((it_cat[i] & want) && it_feat[i] < 0) { ls_i[ls_n] = i; ls_n++; }
	ls_n = min(ls_n, most);
};
void(float want, float add) ShopOrder = {      // the grid's: the dearest first, else as they come
	local float i, j, at;
	if (!add) ls_n = 0; at = ls_n;
	for (i = 5; i < ITEMS && ls_n < ITEMS; i++) if (it_cat[i] & want) { for (j = ls_n; j > at && it_price[ls_i[j - 1]] < it_price[i]; j--) ls_i[j] = ls_i[j - 1]; ls_i[j] = i; ls_n++; }
};
float(float want) ShopCount = { local float i, n; n = 0; ls_own = 0; for (i = 5; i < ITEMS; i++) if (it_cat[i] & want) { n++; if (it_own[i]) ls_own++; } return n; };
string(float t, float what) ShopCat = {      // a kind's page: 0 its title, 1 what's in it, 2 its unit
	if (what == 0) return Part("PROFILE COVERS|AVATAR FRAMES|AVATARS|LEGACY COVERS", t);
	if (what == 1) return Part("The art behind your card. Static, living and premium.|A ring round your portrait, most of them alive.|The face on your card.|The beta-era set, kept for those who were there.", t);
	return Part("covers|frames|avatars|covers", t);
};
float(float t) CatWant = { return t == 0 ? SC_PREM + SC_LIVE + SC_STAT + SC_LIVE1 + SC_STAT1 + SC_EVT : t == 1 ? SC_NEWF + SC_OLDF : t == 2 ? SC_AV : SC_LEG; };
float(float t, float k) TierWant = { return t == 0 ? (k == 0 ? SC_LIVE : k == 1 ? SC_STAT : k == 2 ? SC_LIVE1 : k == 3 ? SC_STAT1 : SC_EVT) : t == 1 ? (k ? SC_OLDF : SC_NEWF) : t == 2 ? SC_AV : SC_LEG; };
float(float t) TierN = { return t == 0 ? 5 : t == 1 ? 2 : 1; };
string(float t) TierNames = { return t == 0 ? "SEASON 2 LIVING|SEASON 2|SEASON 1 LIVING|SEASON 1|EVENTS" : t == 1 ? "SEASON 2|SEASON 1" : ""; };
float(float i) ShopTabOf = { return it_kind[i] == K_FRAME ? 1 : it_kind[i] == K_AVATAR ? 2 : it_sea[i] ? 0 : 3; };

void(float x, float y, float s, float worn) OwnedTag = {
	local float w;
	local string l;
	l = worn ? "EQUIPPED" : "OWNED"; w = LabelW(l, 8.5 * s, 0.14) + 26 * s; Nine(V2(x, y), V2(w, 20 * s), 6 * s, "rr-white", worn ? C_WIN : C_BG, 1); PicT(V2(x + 6 * s, y + 5 * s), V2(10 * s, 10 * s), "icon-check", worn ? C_BG : C_WIN, 1); Label(V2(x + 20 * s, y + 10 * s - CapH(8.5 * s) / 2), l, 8.5 * s, 0.14, worn ? C_BG : C_WIN);
};
void(float cx, float y, float s, float k) PreviewTag = {
	local float w, o, x;
	if (k < 0.01) return;
	w = LabelW("PREVIEW", 8.5 * s, 0.14) + 32 * s; x = cx - w / 2; o = PushA(k); Nine(V2(x, y), V2(w, 20 * s), 6 * s, "rr-white", C_BG, 1); Nine(V2(x, y), V2(w, 20 * s), 6 * s, "rim-white", C_WHITE, 0.15); PicT(V2(x + 8 * s, y + 4 * s), V2(12 * s, 12 * s), "icon-eye", C_WHITE, 1); Label(V2(x + 24 * s, y + 10 * s - CapH(8.5 * s) / 2), "PREVIEW", 8.5 * s, 0.14, C_WHITE); PopA(o);
};
void(float x, float cy, float h, string n, float px, vector c) RuneSum = { Pic(V2(x, cy - h / 2), V2(h * RUNE_A, h), "rune", 1); tf = F_DISP; ttr = 0.01; TextAt(V2(x + h * RUNE_A + h * 0.4, cy - CapH(px) / 2), n, px, c); };
void(float right, float y) Wallet = {      // your Runes, embers off them
	local float w, x, cx, cy, br, hs, i, life, u, n, seed, k, age, ex, ey, sz, al;
	local string s;
	local vector p;
	s = rune_n >= 0 ? Thousands(rune_n) : "-"; tf = F_DISP; ttr = 0.01; w = 48 + 30 * RUNE_A + TextW(s, 20); x = right - w; p = V2(x, y); cx = x + 16 + 15 * RUNE_A; cy = y + 24; br = sin(ui_t * 2.1); hs = 102 * (1 + 0.04 * br);
	Nine(p, V2(w, 48), 10, "rr-button-dark", C_WHITE, 1); Clip(p, V2(w, 48)); PicT(V2(cx - 80, y - 30), V2(160, 108), "glow-white", C_HALO, 0.2 + 0.04 * br); ClipEnd(); Nine(p, V2(w, 48), 10, "rim-white", C_AMBER, 0.2); PicC(cx, cy, hs, hs, "glow-white", C_HALO, 0.24 + 0.05 * br);
	for (i = 0; i < 6; i++) {
		life = 1 + 0.8 * Hash(i * 7 + 1); u = (ui_t + 5 * Hash(i * 13 + 5)) / life; n = floor(u); seed = i * 97 + Mod(n, 512) * 13; k = u - n; age = k * life;
		ex = cx + (Hash(seed) - 0.5) * 21 + (Hash(seed + 2) - 0.5) * 9 * age + 0.9 * sin(age * 4 + 6.28 * Hash(seed + 6)); ey = cy + (Hash(seed + 1) * 0.65 - 0.2) * 30 - (7 + 9 * Hash(seed + 3)) * 1.5 * age; sz = (1 + 1.4 * Hash(seed + 4)) * 1.5; al = pow(1 - k, 1.5) * 0.6;
		PicC(ex, ey, 6 * sz, 6 * sz, "glow-white", Mix(C_CORE, C_AMBER, Hash(seed + 5)), al); PicC(ex, ey, 2 * sz, 2 * sz, "glow-white", C_CORE, al);
	}
	PicC(cx, cy, 30 * RUNE_A, 30, "rune", C_WHITE, 1); tf = F_DISP; ttr = 0.01; TextAt(V2(x + 28 + 30 * RUNE_A, cy - CapH(20) / 2), s, 20, rune_n >= 0 ? C_CREAM : C_DIM);
};

// --- the vault: the season's premium covers, everything in it alive on its own clock

float vn_n;
float(float id, float every, float len) VaultNow = {      // now and then: how far along 0..1, or -1
	local float per, u, at;
	per = every * (0.75 + 0.5 * Hash(id * 5 + 1)); u = (ui_t + 37 * Hash(id * 11 + 3)) / per; vn_n = Mod(floor(u), 997); if (Hash(vn_n * 31 + id * 7) < 0.3) return -1;
	at = (u - floor(u)) * per - Hash(vn_n * 13 + id) * (per - len); return (at >= 0 && at < len) ? at / len : -1;
};
void(float x, float y, float d, float u) VaultGlint = { local float a; a = sin(u * 3.14159); d = d * (0.6 + 0.4 * a); PicC(x, y, d, d, "fuse-flare", C_CORE, a * 0.9); };
void(vector p, vector z, vector q, vector s) ShopFacetsIn = { local float fw, t; fw = z_x * 0.42; t = z_y * FASP; Clip(q, s); FacetBand(p, V2(fw, z_y), C_BRASS, 0.2, 1, t); FacetBand(V2(p_x + z_x - fw, p_y), V2(fw, z_y), C_BRASS, 0.2, -1, t); ClipEnd(); };
void(vector p, vector z, float r) ShopFacets = {      // edge to edge, its round corners followed in slices (a clip is square)
	local float i, in, w, h; w = z_x - 2 * r; h = r / 4; ShopFacetsIn(p, z, p + V2(r, 0), V2(w, z_y)); ShopFacetsIn(p, z, p + V2(0, r), V2(r, z_y - 2 * r)); ShopFacetsIn(p, z, p + V2(z_x - r, r), V2(r, z_y - 2 * r));
	for (i = 0; i < 4; i++) { in = r - sqrt(max(0, r * r - (r - i * h) * (r - i * h))); ShopFacetsIn(p, z, p + V2(in, i * h), V2(r - in, h)); ShopFacetsIn(p, z, p + V2(z_x - r, i * h), V2(r - in, h)); ShopFacetsIn(p, z, p + V2(in, z_y - (i + 1) * h), V2(r - in, h)); ShopFacetsIn(p, z, p + V2(z_x - r, z_y - (i + 1) * h), V2(r - in, h)); }
};
void(vector p, vector z) VaultPlate = {
	local float i, x, y, life, u, n, k, sz, a, cx, cy;
	Drop(p, z, 28, 0.65); Nine(p, z, 16, "rr-white", C_PCARD, 1); ShopFacets(p, z, 16); Clip(p, z); ui_add = 1;
	x = p_x + z_x * (0.62 + 0.1 * sin(ui_t / 7.3)); y = p_y + z_y * (0.4 + 0.15 * sin(ui_t / 5.1 + 1.7)); PicC(x, y, z_x * 0.8, z_y * 2, "glow-white", C_BRASS, 0.1); x = p_x + z_x * (0.2 + 0.08 * sin(ui_t / 9.7 + 4.1)); y = p_y + z_y * (0.7 + 0.12 * sin(ui_t / 6.3 + 0.6)); PicC(x, y, z_x * 0.6, z_y * 1.8, "glow-white", C_HALO, 0.07);
	for (i = 0; i < 28; i++) {
		life = 3 + 2.5 * Hash(i * 7 + 1); u = (ui_t + 19 * Hash(i * 13 + 5)) / life; n = Mod(floor(u), 512); k = u - floor(u); x = p_x + 12 + (z_x - 24) * Hash(i * 97 + n * 13) + 10 * sin(k * 3 + 6.28 * Hash(n + i)); y = p_y + z_y * (0.35 + 0.65 * Hash(i * 31 + n * 17)) - (18 + 30 * Hash(i + n * 3)) * k;
		sz = 1 + 1.6 * Hash(i * 3 + n * 7); a = sin(k * 3.14159) * (0.25 + 0.35 * Hash(n * 5 + i)); PicC(x, y, 6 * sz, 6 * sz, "glow-white", Mix(C_BRASS, C_CORE, Hash(i + n)), a * 0.5); PicC(x, y, sz, sz, "glow-white", C_CORE, a);
	}
	ui_add = 0; ClipEnd(); Nine(p, z, 16, "rim-white", C_BRASS, 0.6); Nine(p + '7 7 0', z - '14 14 0', 11, "rim-white", C_BRASS, 0.2);
	for (i = 0; i < 4; i++) { cx = Mod(i, 2) ? p_x + z_x - 17 : p_x + 17; cy = i > 1 ? p_y + z_y - 17 : p_y + 17; u = VaultNow(100 + i, 9, 0.7); PicC(cx, cy, 18, 18, "glow-white", C_BRASS, 0.35); PicC(cx, cy, 7, 7, "diamond", C_BRASS, 1); if (u >= 0) { ui_add = 1; VaultGlint(cx, cy, 30, u); ui_add = 0; } }
};
string(float i, float brief) ActLabel = { return it_own[i] ? (Worn(i) ? "EQUIPPED" : "EQUIP") : it_off[i] ? "NOT FOR SALE" : (rune_n >= 0 && rune_n < it_price[i]) ? (brief ? "GET RUNES" : "GET MORE RUNES") : (sp_conf && sp_sel == i) ? (brief ? "CONFIRM" : strcat("CONFIRM  -  ", Thousands(it_price[i]), " RUNES")) : "BUY"; };
float(float i) ActKind = { return ((it_own[i] && !Worn(i)) || (!it_own[i] && !it_off[i] && !(rune_n >= 0 && rune_n < it_price[i]))) ? BTN_PRIMARY : BTN_MUTED; };
void(vector p, vector z, float i) CardLight = {      // now and then a light runs down it
	local float u, e, sh;
	u = VaultNow(200 + i, 7, 0.9); if (u < 0) return;
	e = u * u * (3 - 2 * u); sh = z_y * 0.5; ui_add = 1; Clip(p + '1 1 0', z - '2 2 0'); PicT(V2(p_x - 4, p_y - sh + e * (z_y + sh)), V2(z_x + 8, sh), "glow-white", C_CORE, 0.22 * sin(u * 3.14159)); ClipEnd(); ui_add = 0;
};
void(vector p, vector z, float i) VaultCard = {
	local float id, id2, k, cx, foot, u, br, bob, hot, w, sel;
	local vector b;
	id = Do(SP_ITEM, "", i); id2 = Do(SP_ACT, "", i); hot = (Hot(id) || Hot(id2)); k = max(HotK(id), HotK(id2)); cx = p_x + z_x / 2; foot = p_y + z_y + 10; sel = sp_sel == i; bob = 2.5 * sin(ui_t * (0.8 + 0.3 * Hash(i * 3)) + 6.28 * Hash(i * 7 + 2)); br = 0.5 + 0.5 * sin(ui_t * (0.6 + 0.25 * Hash(i * 5)) + 6.28 * Hash(i * 11 + 4));
	ui_add = 1; PicT(V2(cx - z_x * 0.55, p_y - 30), V2(z_x * 1.1, z_y + 50), "glow-white", C_BRASS, 0.06 + 0.05 * br + 0.12 * k); PicT(V2(cx - z_x * 0.8, foot - 10), V2(z_x * 1.6, 20), "glow-white", C_AMBER, 0.18 + 0.1 * br + 0.2 * k); ui_add = 0; PicT(V2(cx - z_x * 0.62, foot), V2(z_x * 1.24, 1.5), "line-fade", C_BRASS, 0.75);
	Hit(id, p - '6 6 0', V2(z_x + 12, foot + 64 - p_y)); p_y += bob - 7 * k; an_live = k > 0.5 ? 1 : -1; CoverCard(p, z, i); an_live = 1; CardLight(p, z, i);
	u = VaultNow(300 + i, 6, 0.6); if (u >= 0) { ui_add = 1; VaultGlint(Hash(vn_n * 7 + i) < 0.5 ? p_x + 1 : p_x + z_x - 1, p_y + z_y * (0.1 + 0.8 * Hash(vn_n * 19 + i)), 28, u); ui_add = 0; }
	if (it_own[i]) OwnedTag(p_x + 6, p_y + 6, 0.7, Worn(i)); PreviewTag(cx, p_y + z_y - 22, 0.8, k);
	if (sel && wa_st > 1) BodyC(cx, foot + 12, wa_msg, 10.5, wa_st == 2 ? C_WIN : C_LOSS); else { tf = F_DISP; ttr = 0.16; TextIn(V2(cx - z_x, foot + 12), V2(z_x * 2, CapH(10.5)), strtoupper(it_name[i]), 10.5, CENTER, C_WHITE); }
	b = V2(cx - z_x * 0.42, foot + 28);
	if (sel && sp_conf && !it_own[i] && wa_st != 1) btn_glow = 0.45;
	if (hot || (sel && (sp_conf || wa_st == 1))) Button(id2, b, V2(z_x * 0.84, 24), (sel && wa_st == 1) ? BTN_MUTED : ActKind(i), (sel && wa_st == 1) ? "ONE MOMENT..." : ActLabel(i, 1));
	else if (it_own[i]) LabelC(cx, foot + 34, Worn(i) ? "EQUIPPED" : "OWNED", 8, 0.25, C_WIN);
	else if (it_off[i]) LabelC(cx, foot + 34, "NOT FOR SALE", 8, 0.25, C_DIM);
	else { tf = F_DISP; ttr = 0.01; w = 13 * RUNE_A + 5.2 + TextW(Thousands(it_price[i]), 13); RuneSum(cx - w / 2, foot + 34 + CapH(13) / 2, 13, Thousands(it_price[i]), 13, C_CREAM); }
};
float(float x, float y, float w) Vault = {
	local float e, o, i, n, cw, ch, gap, x0;
	local float v[8];
	ShopPick(SC_PREM, 8); n = ls_n; if (!n) return 0;
	for (i = 0; i < n; i++) v[i] = ls_i[i];
	e = HeadIn_(3, 0.05, 0.5); o = PushA(e); y += 16 * (1 - e); ch = 172; cw = min(128, ch * 308 / 416); ch = cw * 416 / 308; gap = n > 1 ? min(40, (w - 52 - n * cw) / (n - 1)) : 0; x0 = x + (w - (n * cw + (n - 1) * gap)) / 2; VaultPlate(V2(x, y), V2(w, 300)); for (i = 0; i < n; i++) VaultCard(V2(x0 + i * (cw + gap), y + 36), V2(cw, ch), v[i]);
	PopA(o); return 322;
};

// --- a kind's page

void(vector p, vector z, float i) ShopCell = {
	local float id, s, k, prem, cw, ch, sh, x, y;
	local vector c;
	id = Do(SP_ITEM, "", i); s = z_x / 229; k = HotK(id); prem = it_feat[i] >= 0; cw = 160 * s; ch = cw * 416 / 308; sh = 350 * s; Grow(id, p, z); Nine(p, z, 12 * s, "rr-white", prem ? C_PCARD : C_S1, 1);
	Clip(p, V2(z_x, sh)); Nine(p, z, 12 * s, "rr-white", prem ? C_PSTAGE : C_S2, prem ? 1 : 0.4); if (prem) PicT(p + V2(-z_x * 0.1, -sh * 0.78), V2(z_x * 1.2, sh * 1.56), "glow-white", C_WHITE, 0.06); ClipEnd();
	c = p + V2((z_x - cw) / 2, (sh - ch) / 2); CardThumb(c, V2(cw, ch), i); if (it_own[i]) OwnedTag(c_x + 6 * s, c_y + 6 * s, s, Worn(i)); PreviewTag(p_x + z_x / 2, c_y + ch + (p_y + sh - c_y - ch) / 2 - 10 * s, s, k);
	x = p_x + 16 * s; y = p_y + sh; Fill(V2(p_x, y), V2(z_x, 1), C_BORDER, 0.5); y += 16 * s; tf = F_DISP; ttr = prem ? 0.1 : 0.01; ch = prem ? 12.5 * s : 14 * s; TextAt(V2(x, y), Fit(prem ? strtoupper(it_name[i]) : it_name[i], ch, z_x - 32 * s), ch, prem ? C_WHITE : C_FG); y += 22 * s;
	TBody(); TextAt(V2(x, y), Fit(strcat(it_kind[i] == K_FRAME ? "Avatar frames" : it_kind[i] == K_AVATAR ? "Avatars" : "Profile covers", it_sea[i] ? strcat("  -  Season ", ftos(it_sea[i])) : "  -  Legacy"), 12 * s, z_x - 32 * s), 12 * s, C_DIM); y += 26 * s;
	if (it_own[i]) { tf = F_DISP; ttr = 0.01; TextAt(V2(x, y), "In your collection", 14 * s, C_WIN); } else if (it_off[i]) { tf = F_DISP; ttr = 0.01; TextAt(V2(x, y), "Not for sale", 14 * s, C_DIM); } else { Pic(V2(x + 2 * s, y - 2 * s), V2(16 * s * RUNE_A, 16 * s), "rune", 1); tf = F_DISP; ttr = 0.01; TextAt(V2(x + 22 * s, y), Thousands(it_price[i]), 16 * s, C_FG); }
	Nine(p, z, 12 * s, "rim-white", prem ? C_BRASS : C_BORDER, prem ? 0.42 + 0.2 * k : 0.6); Hit(id, p, z); GrowEnd();
};
float(float x, float y, float w, string title, float want, float clip) ShopTier = {      // its foot
	local float cols, cw, ch, i, cy, e, o;
	ShopOrder(want, 0); if (!ls_n) return y;
	cols = max(1, floor((w + 12) / 180)); cw = (w - 12 * (cols - 1)) / cols; ch = cw * 450 / 229;
	if (title != "") { o = PushA(Clamp01((y + SEC - clip) / 20)); SectionTitle(V2(x, y), V2(w, SEC), title, ""); PopA(o); y += SEC + 8; }
	for (i = 0; i < ls_n; i++) { cy = y + floor(i / cols) * (ch + 12); if (cy + ch < clip - 30 || cy > PB) continue; e = HeadIn_(4 + min(i, 18), 0.02, 0.45); o = PushA(e); ShopCell(V2(x + Mod(i, cols) * (cw + 12), cy + 14 * (1 - e)), V2(cw, ch), ls_i[i]); PopA(o); }
	return y + ceil(ls_n / cols) * (ch + 12) + 18;
};
void(float t) ShopKind = {
	local float w, x, top, gy, y, n, e, o, k;
	w = min(1560, CW - 2 * Margin()); x = (CW - w) / 2; top = SUB_END + 22; e = HeadIn_(2, 0.06, 0.5); o = PushA(e); n = ShopCount(CatWant(t)); tf = F_DISP; ttr = 0.02; TextAt(V2(x, top + 6), ShopCat(t, 0), 28, C_WHITE); TBody(); TextAt(V2(x, top + 18 + CapH(28)), strcat(ftos(n), " ", ShopCat(t, 2), strcat("  -  you own ", ftos(ls_own))), 12, C_DIM); Wallet(x + w, top);
	if (t < 2) Chips(V2(x, top + 64), 30, 10.5, strcat("ALL|", TierNames(t)), sp_tier, SP_TIER, ""); PopA(o);
	gy = top + 64 + (t < 2 ? 48 : 0); Clip(V2(x - 24, gy - 4), V2(w + 48, PB - gy + 4)); y = gy + 6 - sc_pos;
	if (!t && !sp_tier) y += Vault(x, y, w);
	if (t > 1) y = ShopTier(x, y, w, "", TierWant(t, 0), gy); else if (sp_tier) y = ShopTier(x, y, w, "", TierWant(t, sp_tier - 1), gy); else for (k = 0; k < TierN(t); k++) y = ShopTier(x, y, w, Part(TierNames(t), k), TierWant(t, k), gy);
	ClipEnd(); ScrollEnd(y);
};

// --- STORE

void(vector p, vector z) HeroFan = {
	local float n, i, j, k, step, mid, top, cw, d, sc, cx, cy, t;
	local float ord[8], ids[8], v[8];
	local vector a, b;
	ShopPick(SC_PREM, 6); n = ls_n; if (!n) return;
	cw = z_y * 308 / 416; step = n > 1 ? min(cw * 0.78, (z_x - cw) / (n - 1)) : 0; mid = (n - 1) / 2; top = -1;
	for (i = 0; i < n; i++) { v[i] = ls_i[i]; ids[i] = Do(SP_ITEM, "", v[i]); if (Hot(ids[i])) top = i; for (j = i; j > 0 && fabs(i - mid) > fabs(ord[j - 1] - mid); j--) ord[j] = ord[j - 1]; ord[j] = i; }
	for (i = 0; i <= n; i++) {
		t = i < n ? ord[i] : top; if (t < 0 || (i < n && t == top)) continue;
		d = fabs(t - mid); k = HotK(ids[t]); sc = (1 - 0.08 * d) * (1 + 0.05 * k); b = V2(cw * sc, z_y * sc); cx = p_x + (z_x - cw - step * (n - 1)) / 2 + cw / 2 + step * t; cy = p_y + z_y / 2 + 5 * d * d - 12 * k; a = V2(cx, cy) - b * 0.5;
		an_live = k > 0.5 ? 1 : -1; CoverCard(a, b, v[t]); an_live = 1; if (it_own[v[t]]) OwnedTag(a_x + 8, a_y + 8, 0.8, Worn(v[t])); Hit(ids[t], a, b);
	}
};
void(vector p, vector z) StoreHero = {
	local float i, from, x, y, fx, fy, n;
	ShopPick(SC_PREM, 6); n = ls_n; from = 0; for (i = 0; i < n; i++) if (!it_off[ls_i[i]] && (!from || it_price[ls_i[i]] < from)) from = it_price[ls_i[i]];
	Drop(p, z, 26, 0.6); Nine(p, z, 16, "rr-white", C_PCARD, 1); ShopFacets(p, z, 16); Clip(p + '2 2 0', z - '4 4 0'); PicT(p + V2(z_x * 0.35, -z_y * 0.6), V2(z_x * 0.75, z_y * 2.2), "glow-white", C_BRASS, 0.12); PicT(p + V2(-z_x * 0.2, -z_y * 0.5), V2(z_x * 0.6, z_y * 2), "glow-white", C_HALO, 0.05); ClipEnd(); Nine(p, z, 16, "rim-white", C_BRASS, 0.5);
	x = p_x + 40; y = p_y + 40; Label(V2(x, y), strcat("SEASON ", ftos(SHOP_SEASON), "  -  LIMITED"), 9, 0.35, C_BRASS); y += CapH(9) + 16; tf = F_DISP; ttr = 0.01; TextAt(V2(x, y), Fit("PREMIUM COLLECTION", 36, z_x * 0.38), 36, C_WHITE); y += CapH(36) + 20; Para(V2(x, y), strcat(ftos(n), " hand-made covers. They leave the shop for good when Season ", strcat(ftos(SHOP_SEASON), " ends.")), 14, z_x * 0.38, 20, C_DIM);
	Button(Do(SP_CAT, "", 0), V2(x, p_y + z_y - 78), V2(210, 42), BTN_PRIMARY, "VIEW COLLECTION"); if (from) { fx = x + 234; fy = p_y + z_y - 57; Label(V2(fx, fy - CapH(8) / 2), "FROM", 8, 0.3, C_DIM); fx += LabelW("FROM", 8, 0.3) + 10; RuneSum(fx, fy, 18, "", 18, C_CREAM); tf = F_DISP; ttr = 0.01; TextAt(V2(fx + 18 * RUNE_A + 8, fy - CapH(18) / 2), Thousands(from), 18, C_CREAM); }
	HeroFan(p + V2(z_x * 0.44, 22), V2(z_x * 0.56 - 30, z_y - 44));
};
void(vector p, vector z, float want, float d, float k, float art) Comb = {      // round art, a honeycomb
	local float px, py, cols, rows, r, c, i, x0, y0, cx, cy;
	ShopPick(want, 40); px = d * 1.04 + 6 * k; py = d * 0.9 + 4 * k; cols = max(1, floor((z_x - d) / px) + 1); rows = max(1, floor((z_y - d) / py) + 1); i = 0; x0 = p_x + (z_x - (d + px * (cols - 1) + px / 2)) / 2; y0 = p_y + (z_y - (d + py * (rows - 1))) / 2;
	for (r = 0; r < rows; r++) for (c = 0; c < cols && i < ls_n; c++) { cx = x0 + c * px + Mod(r, 2) * px / 2; cy = y0 + r * py; if (art) { Disc(cx + d / 2, cy + d / 2, d / 2 + 3, C_BG, 1); Face(V2(cx + 1, cy + 1), d - 2, it_id[ls_i[i]], 0); } else { an_live = -1; ItemArt(V2(cx, cy), V2(d, d), ls_i[i]); an_live = 1; } i++; }
};
void(vector p, vector z, float c) StoreCat = {
	local float id, k, sh, x, gw, n, ch, cw, sp, a, b, v;
	local vector s, sz;
	id = Do(SP_CAT, "", c); k = HotK(id); sh = z_y - 86; Grow(id, p, z); Drop(p, z, 20, 0.5); Nine(p, z, 14, "rr-white", C_S1, 1); Clip(p, V2(z_x, sh)); Nine(p, z, 14, "rr-white", C_S2, 0.5); PicT(p + V2(-z_x * 0.1, sh * 0.05), V2(z_x * 1.2, sh * 1.1), "glow-white", C_WHITE, 0.04 + 0.05 * k); PicT(p + V2(z_x * 0.15, sh * 0.55), V2(z_x * 0.7, sh * 0.9), "glow-white", C_ACCENT, 0.12 * k); s = p + '16 14 0'; sz = V2(z_x - 32, sh - 28);
	if (c == 0) { ShopPick(SC_STAT, 2); a = ls_i[0]; b = ls_i[1]; ShopPick(SC_LIVE, 1); v = ls_i[0]; ch = sz_y - 36; cw = ch * 308 / 416; sp = cw * 0.66 + 22 * k; x = s_x + sz_x / 2; an_live = -1; CoverCard(V2(x - sp - cw * 0.42, s_y + (sz_y - ch * 0.84) / 2 + 8), V2(cw, ch) * 0.84, a); CoverCard(V2(x + sp - cw * 0.42, s_y + (sz_y - ch * 0.84) / 2 + 8), V2(cw, ch) * 0.84, b); if (k > 0.5) an_live = 1; CoverCard(V2(x - cw / 2, s_y + (sz_y - ch) / 2 - 4 * k), V2(cw, ch), v); an_live = 1; }
	else if (c == 1) Comb(s, sz, SC_NEWF, sz_y * 0.42, k, 0); else Comb(s, sz, SC_AV, sz_y * 0.4, k, 1);
	ClipEnd(); Fill(p + V2(0, sh), V2(z_x, 1), C_BORDER, 0.5); tf = F_DISP; ttr = 0.02; TextAt(p + V2(22, sh + 22), ShopCat(c, 0), 20, C_WHITE); n = ShopCount(CatWant(c)); TBody(); TextAt(p + V2(22, sh + 36 + CapH(20)), strcat(ftos(n), " ", ShopCat(c, 2), strcat("  -  you own ", ftos(ls_own))), 12, C_DIM);
	gw = LabelW("BROWSE ALL", 9, 0.25); Label(p + V2(z_x - 36 - gw - 6 * k, sh + 30), "BROWSE ALL", 9, 0.25, Mix(C_DIM, C_HOT, k)); PicT(p + V2(z_x - 34 + 4 * k, sh + 27), V2(12, 12), "icon-chevron", Mix(C_DIM, C_HOT, k), 1); Nine(p, z, 14, "rim-white", C_BORDER, 0.6); if (k > 0.01) Nine(p, z, 14, "rim-accent", C_WHITE, 0.9 * k); Hit(id, p, z); GrowEnd();
};
void(vector p, vector z) StoreLegacy = {
	local float id, k, ch, cw, x, i, n, gw;
	id = Do(SP_CAT, "", 3); k = HotK(id); Grow(id, p, z); Drop(p, z, 20, 0.5); Nine(p, z, 14, "rr-white", C_S1, 1); Clip(p + '0 1 0', z - '0 2 0'); ShopPick(SC_LEG, 16); ch = z_y * 1.15; cw = ch * 308 / 416; x = p_x + z_x * 0.36; an_live = -1; for (i = 0; i < ls_n && x + cw < p_x + z_x - 24; i++) { CoverCard(V2(x, p_y + 22 - 10 * k * (Mod(i, 2) ? 0.6 : 1)), V2(cw, ch), ls_i[i]); x += cw + 12; } an_live = 1; ClipEnd();
	tf = F_DISP; ttr = 0.02; TextAt(p + '28 34 0', ShopCat(3, 0), 20, C_WHITE); n = ShopCount(SC_LEG); TBody(); TextAt(p + V2(28, 48 + CapH(20)), strcat(ShopCat(3, 1), "  ", ftos(n), strcat(" covers, you own ", ftos(ls_own), ".")), 12, C_DIM); gw = LabelW("BROWSE ALL", 9, 0.25); Label(p + V2(28 + 6 * k, z_y - 32), "BROWSE ALL", 9, 0.25, Mix(C_DIM, C_HOT, k)); PicT(p + V2(36 + gw + 10 * k, z_y - 35), V2(12, 12), "icon-chevron", Mix(C_DIM, C_HOT, k), 1);
	Nine(p, z, 14, "rim-white", C_BORDER, 0.6); if (k > 0.01) Nine(p, z, 14, "rim-accent", C_WHITE, 0.9 * k); Hit(id, p, z); GrowEnd();
};
void() ShopPage = {
	local float t, w, x, y, c, o, e, cw, y0;
	ShopReady(); t = pg_tab[SCR_SHOP]; if (t) { ShopKind(t - 1); return; }
	w = min(1560, CW - 2 * Margin()); x = (CW - w) / 2; y0 = SUB_END + 22; Clip(V2(x - 24, y0 - 8), V2(w + 48, PB - y0 + 8)); y = y0 - sc_pos; cw = (w - 36) / 3;
	e = HeadIn_(3, 0.06, 0.55); o = PushA(e); y += 18 * (1 - e); tf = F_DISP; ttr = 0.02; TextAt(V2(x, y + 4), "SHOP", 30, C_WHITE); TBody(); TextAt(V2(x, y + 16 + CapH(30)), "Covers, frames and avatars for your card. Bought with Runes, earned every match.", 13, C_DIM); Wallet(x + w, y); PopA(o); y = y0 - sc_pos + 70;
	e = HeadIn_(4, 0.06, 0.55); o = PushA(e); StoreHero(V2(x, y + 18 * (1 - e)), V2(w, 250)); PopA(o); y += 268;
	for (c = 0; c < 3; c++) { e = HeadIn_(5 + c, 0.06, 0.55); o = PushA(e); StoreCat(V2(x + c * (cw + 18), y + 18 * (1 - e)), V2(cw, 300), c); PopA(o); } y += 318;
	e = HeadIn_(8, 0.06, 0.55); o = PushA(e); StoreLegacy(V2(x, y + 18 * (1 - e)), V2(w, 124)); PopA(o); ClipEnd(); ScrollEnd(y + 140);
};

// --- the showroom

float show_at;
void(float i) ShowList = {      // what the arrows step through: the page it's sold on, as its grid stands
	local float t, k, j;
	local float only;
	t = ShopTabOf(i); only = (t < 2 && pg_tab[SCR_SHOP] == t + 1) ? sp_tier : 0; if (t == 0 && !only) ShopPick(SC_PREM, 8); else ls_n = 0;      // (a chip picked: its tier alone)
	for (k = 0; k < TierN(t); k++) if (!only || only - 1 == k) ShopOrder(TierWant(t, k), 1);
	show_at = -1; for (j = 0; j < ls_n; j++) if (ls_i[j] == i) show_at = j;
};
void(float i) ShopOpen = { sp_show = i; if (sp_sel != i) { sp_sel = i; sp_conf = 0; WaClear(); } if (over != "show") { over = "show"; over_t0 = ui_t; } Sound("tick"); };
void(float d) ShowStep = { if (sp_show < 0) return; ShowList(sp_show); if (ls_n > 1 && show_at >= 0) ShopOpen(ls_i[Mod(show_at + d + ls_n, ls_n)]); };
void(float k) ShowRoom = {
	local float i, n, prem, sw, cw, ch, br, fl, x, y, d, id, j, cx, cy;
	local vector tone, s, z, you, it, col, b;
	local string kd, a, c, f;
	i = sp_show; if (i < 0) return;
	ShowList(i); n = ls_n; prem = it_feat[i] >= 0; tone = prem ? C_BRASS : RarityRGB(it_rar[i]); cw = 308 * W; ch = 416 * W; sw = 60 * W + 2 * cw + 40 * W; kd = it_kind[i] == K_AVATAR ? "AVATAR" : strcat(strtoupper(it_tier[i]), it_kind[i] == K_FRAME ? " FRAME" : " COVER");
	DialogBegin(sw + 340 * W, 100 * W + ch, strcat(prem ? strcat("SEASON ", ftos(it_sea[i]), " PREMIUM") : RarityName(it_rar[i]), "  -  ", kd), strtoupper(it_name[i]), tone, k); s = dg_p; z = V2(sw, dg_z_y); br = 0.5 + 0.5 * sin(ui_t * 0.9); y = s_y + 30 * W; fl = y + ch; you = V2(s_x + 30 * W, y); it = you + V2(cw + 40 * W, 0);
	Nine(s, z, 14 * W, "rr-white", prem ? C_PCARD : '0.0784 0.0824 0.0980', 1); if (prem) ShopFacets(s, z, 14 * W); Clip(s, z); ui_add = 1; PicT(s + V2(-z_x * 0.1, -z_y * 0.5), V2(z_x * 1.2, z_y * 1.3), "glow-white", tone, 0.07 + 0.03 * br); PicT(V2(s_x + z_x * 0.05, fl - 18 * W), V2(z_x * 0.9, 36 * W), "glow-white", tone, 0.16 + 0.08 * br); ui_add = 0; ClipEnd(); PicT(V2(s_x + z_x * 0.06, fl + 8 * W), V2(z_x * 0.88, 1.5), "line-fade", tone, 0.6); Nine(s, z, 14 * W, "rim-white", prem ? C_BRASS : C_BORDER, 0.5);
	a = me_avatar; c = me_cover; f = me_frame; if (it_kind[i] == K_COVER) c = it_id[i]; else if (it_kind[i] == K_FRAME) f = it_id[i]; else a = it_id[i]; Drop(you, V2(cw, ch), cw * 0.08, 0.75); PCard(you, V2(cw, ch), me_name, a, c, f, 1);
	if (it_kind[i] == K_COVER) { CoverCard(it, V2(cw, ch), i); if (prem) CardLight(it, V2(cw, ch), i); } else { d = it_kind[i] == K_FRAME ? min(cw, 256 * 1.15 / ui_px) : min(cw * 0.8, 128 * 1.15 / ui_px); cx = it_x + cw / 2; cy = it_y + ch / 2; if (it_kind[i] == K_FRAME) { j = d * FrameInner(it_id[i]) * 0.92; Face(V2(cx - j / 2, cy - j / 2), j, me_avatar, 0); FrameArt(cx, cy, d, it_id[i]); } else { Disc(cx, cy, d / 2 + 3, C_WHITE, 0.086); Face(V2(cx - d / 2, cy - d / 2), d, it_id[i], 0); } }
	LabelC(you_x + cw / 2, fl + 22 * W, "ON YOUR CARD", 9 * W, 0.3, C_DIM); LabelC(it_x + cw / 2, fl + 22 * W, it_kind[i] == K_FRAME ? "THE FRAME" : it_kind[i] == K_AVATAR ? "THE PORTRAIT" : "THE COVER", 9 * W, 0.3, C_DIM);
	col = V2(dg_p_x + dg_z_x - 300 * W, dg_p_y); z = V2(300 * W, dg_z_y); y = col_y + 10 * W;
	kd = it_evt[i] ? "On sale only while its event is on. Yours for good once you have it." : prem ? strcat("Season ", ftos(it_sea[i]), " premium. Leaves the shop for good when the season ends.") : it_kind[i] == K_COVER ? (it_anim[i] ? "A living cover: it moves behind your card everywhere it's shown." : "Behind your card on the ladder, in lobbies and on your profile.") : it_kind[i] == K_FRAME ? (it_anim[i] ? "Animated, round your portrait wherever your card is shown." : "Round your portrait wherever your card is shown.") : "Your face on your card, in lobbies, on the ladder and in chat.";
	y += Para(V2(col_x, y), kd, 15 * W, z_x, 23 * W, C_FG2) + 16 * W; Para(V2(col_x, y), it_kind[i] == K_COVER ? "Shown on your own card: your portrait and name, this cover behind them." : it_kind[i] == K_FRAME ? "Shown on your own card: your portrait and name, this frame round them." : "Shown on your own card: this portrait, with your cover, frame and name.", 13 * W, z_x, 20 * W, C_DIM);
	b = V2(col_x, col_y + z_y - 46 - 34 * W); y = b_y - 50; if (n > 1 && show_at >= 0) Label(V2(col_x, y - 38 * W), strcat(ftos(show_at + 1), " OF ", ftos(n)), 9 * W, 0.3, C_DIM);
	if (!it_own[i]) { Pic(V2(col_x, y - 3), V2(22 * RUNE_A, 22), "rune", 1); THead(); TextAt(V2(col_x + 22 * RUNE_A + 10, y), Thousands(it_price[i]), 26, C_CREAM); LabelR(col_x + z_x, y + 6, rune_n >= 0 ? strcat("YOU HAVE ", Thousands(rune_n)) : "RUNES", 8, 0.3, C_DIM); } else Label(V2(col_x, y + 6), Worn(i) ? "EQUIPPED" : "IN YOUR COLLECTION", 11, 0.3, Worn(i) ? C_HOT : C_WIN);
	if (wa_st > 1) BodyC(col_x + z_x / 2, b_y + 56, wa_msg, 11, wa_st == 2 ? C_WIN : C_LOSS); if (sp_conf && sp_sel == i && !it_own[i] && wa_st != 1) btn_glow = 0.45; Button(Do(SP_ACT, "", i), b, V2(z_x, 46), wa_st == 1 ? BTN_MUTED : ActKind(i), wa_st == 1 ? "ONE MOMENT..." : ActLabel(i, 0));
	if (n > 1) for (j = 0; j < 2; j++) { id = Do(SP_STEP, "", j ? 1 : -1); cx = j ? dg_p_x + dg_z_x + 84 * W : dg_p_x - 84 * W; cy = CH / 2; Disc(cx, cy, 26 * W + 1, Hot(id) ? C_DIM : C_BORDER, 1); Disc(cx, cy, 26 * W, Hot(id) ? C_S3 : C_S1, 1); PicC(cx, cy, 18 * W, 18 * W, j ? "icon-chevron" : "icon-chevron-left", Hot(id) ? C_WHITE : C_FG2, 1); Hit(id, V2(cx - 26 * W, cy - 26 * W), V2(52 * W, 52 * W)); }
	DialogEnd();
};
void(float i) ShopAct = {
	local float web;
	if (wa_st == 1 || i < 0) return;
	if (i != sp_sel) { sp_sel = i; sp_conf = 0; WaClear(); }
	if (it_own[i]) { if (!Worn(i)) Wear(i); return; }
	if (it_off[i]) return;
	if (rune_n >= 0 && rune_n < it_price[i]) { web = WebOpen("https://qwleague.com/shop"); Toast("Runes are bought on the site", web ? "It's open in your browser." : "qwleague.com/shop is copied: paste it in your browser.", 0); Sound("tick"); return; }
	if (!sp_conf) { sp_conf = 1; WaClear(); Sound("tick"); return; }
	sp_conf = 0; Buy(i);
};
float(float k, string s, float f) ShopPress = {
	if (k == SP_ITEM) ShopOpen(f);
	else if (k == SP_CAT) { pg_tab[SCR_SHOP] = f + 1; sp_tier = 0; ViewNew(); Sound("tick"); }
	else if (k == SP_TIER) { sp_tier = f; ViewNew(); Sound("tick"); }
	else if (k == SP_ACT) ShopAct(f);
	else if (k == SP_STEP) ShowStep(f);
	else return 0;
	return 1;
};
