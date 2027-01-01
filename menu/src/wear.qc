// What the later pages share: rarities, the shop's items, a player's card, the facets that light
// in waves, bars and rings, tooltips.

const float SEC = 35.91;               // a section's title row (the client's SECTION_TITLE_H)
const vector C_BRASS = '0.788 0.635 0.153';
const vector C_PCARD = '0.102 0.098 0.094';
const vector C_GOLDWEB = '0.949 0.757 0.306';
const vector C_GROOVE = '0.165 0.169 0.192';
const vector C_UNRANKED = '0.549 0.549 0.549';
const vector C_PICKED = '0.173 0.071 0.063';

vector(float r) RarityRGB = { return r >= 4 ? '1 0.255 0.2' : r == 3 ? '0.961 0.698 0.102' : r == 2 ? '0.690 0.420 1' : r == 1 ? '0.231 0.616 1' : '0.545 0.573 0.612'; };
string(float r) RarityName = { return r >= 4 ? "MYTHIC" : r == 3 ? "LEGENDARY" : r == 2 ? "EPIC" : r == 1 ? "RARE" : "COMMON"; };
float(string s) RarityOf = { s = strtolower(s); return s == "mythic" ? 4 : s == "legendary" ? 3 : s == "epic" ? 2 : s == "rare" ? 1 : 0; };
string(float r) RarityArt = { return strcat("shop-tint-r-", strtolower(RarityName(r))); };
string(string t) TypeName = { return t == "qp" ? "QUICK PLAY" : t == "tourney" ? "TOURNAMENT" : t == "team" ? "TEAM" : t == "prac" ? "PRACTICE" : t == "custom" ? "CUSTOM" : "SOLO"; };
vector(string t) TypeRGB = { return t == "qp" ? RarityRGB(1) : t == "tourney" ? C_GOLD : t == "prac" ? C_DIM : t == "custom" ? RarityRGB(0) : RarityRGB(2); };
string(float n) Kay = { return n >= 1000000 ? strcat(Fixed(n / 1000000, 1), "M") : n >= 10000 ? strcat(Fixed(n / 1000, 1), "k") : Thousands(n); };
string(float s) MinSec = { return strcat(ftos(floor(s / 60)), ":", Two(floor(s) - 60 * floor(s / 60))); };
float(float a) OutQuint = { a = 1 - Clamp01(a); return 1 - a * a * a * a * a; };

float pf_clips, mr_said;               // the tabs' counts
// --- the shop's items

string it_id[ITEMS], it_name[ITEMS], it_tier[ITEMS]; float it_kind[ITEMS], it_rar[ITEMS], it_price[ITEMS], it_feat[ITEMS], it_anim[ITEMS], it_sea[ITEMS], it_evt[ITEMS], it_off[ITEMS], it_own[ITEMS];      // (the season it came with, 0 the beta's covers; sold only while its event's on; not sold now)
float it_ready, own_got; float rune_n;      // the balance: -1 not known
const float K_COVER = 0;
const float K_FRAME = 1;
const float K_AVATAR = 2;
void() ItemsRead = {
	local float i;
	local string k;
	if (it_ready) return;
	it_ready = 1; own_got = -1; rune_n = -1;
	for (i = 0; i < ITEMS; i++) {
		tokenizebyseparator(it_row[i], "|");
		it_id[i] = argv(0); it_name[i] = argv(1); k = argv(2); it_kind[i] = k == "c" ? K_COVER : k == "f" ? K_FRAME : K_AVATAR; it_tier[i] = argv(3);
		it_rar[i] = stof(argv(4)); it_price[i] = stof(argv(5)); it_feat[i] = stof(argv(6)); it_anim[i] = stof(argv(7)); it_sea[i] = stof(argv(8)); it_evt[i] = stof(argv(9));
	}
};
void() OwnedRead = {      // whose are yours, as the purse last said; the prices as the shop has them
	local float s, a, i, k, n, p;
	local string l, r;
	ItemsRead();
	s = Get("/api/shop/balance", 60); p = Get("/api/shop/packs", 600);
	if (!D(s) || own_got == doc_got[s] + doc_got[p]) return;
	own_got = doc_got[s] + doc_got[p]; rune_n = JF(D(s), "runes"); a = J(D(s), "owned"); n = JLen(a); l = " ";
	for (i = 0; i < n; i++) l = strcat(l, json_get_string(JAt(a, i)), " ");
	a = J(J(D(p), "catalog"), "retired"); n = JLen(a); r = " "; for (i = 0; i < n; i++) r = strcat(r, json_get_string(JAt(a, i)), " ");
	a = J(J(D(p), "catalog"), "prices");
	for (i = 0; i < ITEMS; i++) {
		it_own[i] = (i < 5 || strstrofs(l, strcat(" ", it_id[i], " ")) >= 0);
		k = a ? JF(a, it_id[i]) : 0; if (k) it_price[i] = k; it_off[i] = (i >= 5 && a && (!k || strstrofs(r, strcat(" ", it_id[i], " ")) >= 0));      // (its season's over, its event isn't on, or the server doesn't know it)
	}
};
float(string id) ItemOf = { local float i; ItemsRead(); for (i = 0; i < ITEMS; i++) if (it_id[i] == id) return i; return -1; };
float(float i) Worn = { return it_id[i] == (it_kind[i] == K_COVER ? me_cover : it_kind[i] == K_FRAME ? me_frame : me_avatar); };
float wa_st, wa_i, wa_buy; string wa_msg;      // the last item bought or put on: 1 on its way, 2 done, 3 not; what came of it
void() WaClear = { if (wa_st != 1) wa_st = 0; };
void(float i) Wear = {      // all four go along: what's left out is taken off
	local string a, c, f;
	if (wa_st == 1) return; a = me_avatar; c = me_cover; f = me_frame; if (it_kind[i] == K_COVER) c = it_id[i]; else if (it_kind[i] == K_FRAME) f = it_id[i]; else a = it_id[i];
	wa_st = 1; wa_i = i; wa_buy = 0; Send("POST", "/api/me/cosmetics", strcat("{\"avatar_id\":\"", a, "\",\"cover_id\":\"", strcat(c, "\",\"frame_id\":\"", f, "\",\"title_id\":\""), strcat(me_title, "\"}")), "/api/me|/api/user/", ""); Sound("confirm");
};
void(float i) Buy = { if (wa_st == 1) return; wa_st = 1; wa_i = i; wa_buy = 1; Send("POST", "/api/shop/spend", strcat("{\"cosmetic_id\":\"", it_id[i], "\"}"), "/api/shop/balance", ""); Sound("confirm"); };
float(string path, float ok, float code, string e) WaDone = {      // 1: one of these it was, answered
	if (path != "/api/me/cosmetics" && path != "/api/shop/spend") return 0;
	wa_st = ok ? 2 : 3; wa_msg = ok ? (wa_buy ? "Purchased" : "Equipped") : (wa_buy && code == 402) ? "Not enough Runes" : (wa_buy && code == 409) ? "You already own this" : e; if (!ok) { if (wa_buy) Stale("/api/shop/balance"); return 1; }
	if (wa_buy) it_own[wa_i] = 1; else if (it_kind[wa_i] == K_COVER) me_cover = it_id[wa_i]; else if (it_kind[wa_i] == K_FRAME) me_frame = it_id[wa_i]; else me_avatar = it_id[wa_i]; return 1;
};

// --- a player's card, three wide by four tall; the one the shop sells on

void(vector p, vector z, string name, string avatar, string cover, string frame, float online) PCard = {
	local float av, ay, cx, fr;
	av = z_x * (name != "" ? 0.42 : 0.6); cx = p_x + z_x / 2; ay = name != "" ? p_y + z_y * 0.43 - av / 2 : p_y + (z_y - av) / 2;
	Nine(p, z, z_x * 16 / 300, "rr-surface-grad", C_WHITE, 1); Cover(p, z, cover); Nine(p, z, z_x * 16 / 300, "rim-dim", C_WHITE, 0.35);
	fr = substring(frame, 0, 6) == "frame-"; Portrait(V2(cx - av / 2, ay), av, avatar, frame);
	if (online) Disc(cx + av * 0.36, ay + av * 0.86, 6 * z_x / 270, C_WIN, 1);
	if (name != "") { tf = F_DISP; ttr = 0.01; TextIn(V2(p_x, ay + av + (fr ? 40 : 22) * z_x / 270), V2(z_x, CapH(34 * z_x / 270)), Fit(name, 34 * z_x / 270, z_x * 0.92), 34 * z_x / 270, CENTER, C_WHITE); }
};
void(vector p, vector z, float i) ItemArt = {      // one item, as big as it goes
	local float d, k;
	d = min(z_x, z_y); if (an_live > 0) an_live = 0;
	if (it_kind[i] == K_COVER) Cover(p, z, it_id[i]);
	else if (it_kind[i] == K_FRAME) { d = d * 0.92; k = d * FrameInner(it_id[i]); Face(p + (z - V2(k, k)) * 0.5, k, me_avatar, 0); FrameArt(p_x + z_x / 2, p_y + z_y / 2, d, it_id[i]); }
	else { d = d * 0.78; Face(p + (z - V2(d, d)) * 0.5, d, it_id[i], 0); }
	an_live = 1;
};
void(vector p, vector z, float i) CoverCard = {
	Drop(p, z, z_x * 0.08, 0.75); Nine(p, z, z_x * 16 / 300, "rr-surface-grad", C_WHITE, 1); Cover(p, z, it_id[i]); Nine(p, z, z_x * 16 / 300, "rim-dim", C_WHITE, 0.35);
};
void(vector p, vector z, float i) CardThumb = {
	local float k, av, cx, cy;
	an_live = 0; k = z_x / 308; av = 128 * k; cx = p_x + z_x / 2; cy = p_y + 170 * k;
	Drop(p, z, 22 * k, 0.7);
	if (it_kind[i] == K_COVER) { Nine(p, z, z_x * 16 / 300, "rr-surface-grad", C_WHITE, 1); Cover(p, z, it_id[i]); }
	else Nine(p, z, z_x * 16 / 300, "rr-white", '0.125 0.125 0.153', 1);
	Nine(p + V2(1, z_y * 0.34), V2(z_x - 2, z_y * 0.66 - 1), z_x * 16 / 300, "rr-shade-bottom", C_WHITE, 0.88);
	if (it_kind[i] != K_FRAME) { Disc(cx, cy, av / 2 + 5 * k, C_BG, 1); Disc(cx, cy, av / 2 + 2 * k, C_WHITE, 0.22); }
	if (it_kind[i] == K_AVATAR) Face(V2(cx - av / 2, cy - av / 2), av, it_id[i], 0);
	else { Disc(cx, cy, av / 2, it_kind[i] == K_COVER ? C_BG : C_S1, it_kind[i] == K_COVER ? 0.8 : 1); PicC(cx, cy, av / 2, av / 2, "icon-profile", C_FAINT, 0.7); }
	if (it_kind[i] == K_FRAME) FrameArt(cx, cy, av / FrameInner(it_id[i]), it_id[i]);
	Nine(p, z, z_x * 16 / 300, "rim-dim", C_WHITE, 0.35);
	an_live = 1;
};

// --- the facets: a low-poly pattern, its pieces lighting in waves from its top left

const float FASP = 1.39535;
float fw_t, fw_n, fw_i[FACETS], fw_x[FACETS], fw_y[FACETS], fw_v[FACETS];      // the lit ones, this frame: which, where, how much
void() FacetsLit = {      // once a frame: a pattern cut to a shape is drawn in many parts
	local float i, j, j0, since, s, e, lit, v, k;
	if (fw_t == ui_t) return;
	fw_t = ui_t; fw_n = 0;
	for (i = 0; i < FACETS; i++) {
		since = ui_t - fa_diag[i] * 4; j0 = floor(since / 2.5); v = 0;
		for (j = j0 - 1; j <= j0; j++) {
			s = since - j * 2.5; if (s >= 2.4) continue;
			k = Mod(2 * j * 126 + i, 9973); if (Hash(k) >= 0.5) continue;
			e = s < 0.8 ? s / 0.8 : 1 - (s - 0.8) / 1.6; lit = e * e * (3 - 2 * e) * (0.45 + 0.55 * Hash(k + 126)); v = max(v, lit);
		}
		v = v * fa_fade[i]; if (v <= 0.01) continue;
		fw_i[fw_n] = i; fw_x[fw_n] = fa_x[i]; fw_y[fw_n] = fa_y[i]; fw_v[fw_n] = v; fw_n++;
	}
};
void(vector p, vector z, vector at, float w, vector c, float fade) FacetWaves = {      // seen in p, z; the pattern w wide from at; fade: out to the right 1, the left -1
	local float n, i, v, x, fx, fy, tw, th, x0, x1, y0, y1;
	Clip(p, z); if (clip_z_x <= 0 || clip_z_y <= 0) { ClipEnd(); return; }
	FacetsLit(); ui_add = 1; tw = 0.19333 * w; th = 0.24884 * w / FASP; x0 = clip_p_x - tw; x1 = clip_p_x + clip_z_x; y0 = clip_p_y - th; y1 = clip_p_y + clip_z_y;
	for (n = 0; n < fw_n; n++) {
		fy = at_y + fw_y[n] * w / FASP; if (fy > y1 || fy < y0) continue;
		fx = at_x + fw_x[n] * w; if (fx > x1 || fx < x0) continue;
		v = fw_v[n]; if (fade) { x = (fx + 0.0967 * w - p_x) / z_x; v = v * max(0, fade > 0 ? 1 - x : x); if (v <= 0.01) continue; }
		i = fw_i[n]; SubPic(V2(fx, fy), V2(tw, th), "stage-poly-facets", V2(Mod(i, 16) / 16, floor(i / 16) / 8), '0.0625 0.125 0', c, 0.4 * v);
	}
	ui_add = 0; ClipEnd();
};
void(vector p, vector z, vector c, float a, float fade, float tile) FacetBand = {
	local float tw, sw, s, k, n, strips, o;
	tw = tile > 0 ? tile : z_x; n = ceil(z_x / tw - 0.001); strips = fade ? bound(2, ceil(a / 0.01), 24) : 1; sw = z_x / strips;
	for (s = 0; s < strips; s++) {
		Clip(V2(fade < 0 ? p_x + z_x - (s + 1) * sw : p_x + s * sw, p_y), V2(sw, z_y));
		if (clip_z_x > 0 && clip_z_y > 0) for (k = floor(s * sw / tw); k < n && k * tw < (s + 1) * sw; k++) PicT(V2(fade < 0 ? p_x + z_x - (k + 1) * tw : p_x + k * tw, p_y), V2(tw, tw / FASP), "stage-poly", c, fade ? a * (1 - (s + 0.5) / strips) : a);
		ClipEnd();
	}
	o = PushA(min(1, a / 0.3));
	for (k = 0; k < n; k++) FacetWaves(p, z, V2(fade < 0 ? p_x + z_x - (k + 1) * tw : p_x + k * tw, p_y), tw, c, fade);
	PopA(o);
};

// --- bars, rings, scores

void(vector p, vector z, float r, float f0, float f1, vector c, float a) BarPart = {      // a rounded bar's part, 0..1 along it
	if (f1 <= f0) return;
	Clip(V2(p_x + z_x * f0, p_y), V2(z_x * (f1 - f0), z_y)); Nine(p, z, r, "rr-white", c, a); ClipEnd();
};
void(float cx, float cy, float d, float pct, float on, float a) Ring = {      // a ring so full, of a hundred
	pct = bound(0, floor(pct + 0.5), 100);
	SubPic(V2(cx - d / 2, cy - d / 2), V2(d, d), on ? "ring-arc" : "ring-arc-mono", V2(Mod(pct, 11) / 11, floor(pct / 11) / 10), '0.0909091 0.1 0', C_WHITE, a);
};
void(vector p, float w, vector c, float a) Hair = { Fill(p, V2(w, 1), c, a); };


// --- tooltips: held on it a moment, then by the pointer

void() TipDraw = {
	local float a, w, h, x, y, wrap, o;
	if (tip_ask != tip_on) { tip_on = tip_ask; tip_since = ui_t; }
	tip_ask = ""; a = Clamp01((ui_t - tip_since - 0.35) / 0.1);
	if (tip_on == "" || a <= 0) return;
	TLabel(0.15); w = TextW(tip_on, 10); h = 26; wrap = w > 300;
	if (wrap) { TBody(); w = min(300, TextW(tip_on, 12)); h = ParaH(tip_on, 12, w, 18) + 22 - (18 - CapH(12)); }
	w += 22; x = min(ui_mouse_x / ui_v + 14, CW - w - 8); y = ui_mouse_y / ui_v; y = y + 22 + h > CH - 8 ? y - h - 10 : y + 22;
	if (tip_z_x) { x = bound(8, tip_p_x + (tip_z_x - w) / 2, CW - w - 8); y = tip_p_y - h - 6 >= 8 ? tip_p_y - h - 6 : tip_p_y + tip_z_y + 6; }
	o = PushA(a); Box(V2(x, y), V2(w, h), '0.0157 0.0157 0.0235');
	if (wrap) Para(V2(x + 11, y + 11), tip_on, 12, w - 22, 18, C_WHITE); else { TLabel(0.15); TextIn(V2(x, y), V2(w, 26), tip_on, 10, CENTER, C_WHITE); }
	PopA(o);
};

float(float x, float cy, float h, float r) QwlrBadge = {      // a rating by its emblem; how wide
	local float y;
	local string s;
	Pic(V2(x, cy - h / 2), V2(h, h), "icon-qwlr", r >= 0 ? 1 : 0.3); s = r >= 0 ? Fixed(r, 2) : "-"; y = cy - (CapH(h * 0.62) + h * 0.2 + CapH(h * 0.26)) / 2;
	THead(); TextAt(V2(x + h * 1.22, y), s, h * 0.62, r >= 0 ? QwlrRGB(r) : C_FAINT); Label(V2(x + h * 1.22, y + CapH(h * 0.62) + h * 0.2), "QWLR", h * 0.26, 0.3, C_DIM);
	return h * 1.22 + max(HeadW(s, h * 0.62), LabelW("QWLR", h * 0.26, 0.3));
};
