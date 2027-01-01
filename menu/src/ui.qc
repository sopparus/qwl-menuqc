// The canvas, after the QWLeague client's UI (qwl_ui.c): CH units tall whatever the screen, CW as
// wide as it is. Everything is drawn in its units, faded by ui_alpha, through one optional scale (a
// thing growing under the pointer), clipped to at most one rectangle inside another.

float ui_h;                           // the canvas's height: 720 / qwl_ui_scale (0.78: 923; smaller, more room)
const float RAD = 4;                  // a card's corners
const vector C_STRONG = '0.2275 0.2275 0.2706';      // the client's stronger border
const vector C_NIGHT = '0.0431 0.0431 0.0549';       // ...and its band's
const float PI2 = 6.2831853;

float off_k, PB, CW, CH;
float ui_v;                           // canvas unit -> the engine's virtual pixel
float ui_px;                          // canvas unit -> a real pixel
float ui_alpha;
float ui_add;                         // 1: light added
float ui_t;                           // the menu's clock (its own: the engine's keeps running with the game's)
float ui_dt;
float ui_inert;                       // what's drawn can't be pressed
vector ui_mouse;

vector tx_c, tx_k;                    // the scale: about here, this much
float  ui_ox;                         // ...and all of it this far to the right (a view sliding)
float  tx_on;
vector clip_p, clip_z;
float  clip_on;

float(float x) Clamp01 = { return bound(0, x, 1); };
float(float x) OutCubic = { x = 1 - x; return 1 - x * x * x; };
float(float x) InCubic = { return x * x * x; };
float(float x) InOutCubic = { if (x < 0.5) return 4 * x * x * x; x = 2 - 2 * x; return 1 - x * x * x / 2; };
float(float x) OutBack = { x = x - 1; return 1 + 2.70158 * x * x * x + 1.70158 * x * x; };
float(float t, float at, float over) Arrive = { return OutCubic(Clamp01((t - at) / over)); };
float(float now, float to, float dt, float speed) Ease = { return now + (to - now) * (1 - pow(2.71828, -speed * dt)); };
float(float a, float b) Mod = { return a - b * floor(a / b); };
vector(vector a, vector b, float k) Mix = { return a + (b - a) * k; };
// The client's own random numbers, bit for bit: 32-bit whole numbers, each in two halves of 16 (a float holds 24)
float hm_h, hm_l;
void(float h, float l, float mh, float ml) Mul32 = {      // (h, l) times (mh, ml), its low 32 bits
	local float l0, l1, m0, m1, b, t;
	l0 = l & 255; l1 = (l - l0) / 256; m0 = ml & 255; m1 = (ml - m0) / 256;
	b = l0 * m1 + l1 * m0; t = b & 255; hm_h = l1 * m1 + (b - t) / 256; t = l0 * m0 + t * 256; hm_l = t & 65535; hm_h += (t - hm_l) / 65536;
	t = h & 255; h = (h - t) / 256; hm_h += t * m0 + ((t * m1 + h * m0) & 255) * 256;
	m0 = mh & 255; m1 = (mh - m0) / 256; hm_h = (hm_h + l0 * m0 + ((l0 * m1 + l1 * m0) & 255) * 256) & 65535;
};
void(float n) HashShift = {      // ^= itself moved n bits down (13, 15)
	local float d, up, h, l; d = n == 15 ? 32768 : 8192; up = 65536 / d;
	h = hm_h & (d - 1); l = h * up; h = (hm_h - h) / d; l += (hm_l - (hm_l & (d - 1))) / d;
	hm_h += h - 2 * (hm_h & h); hm_l += l - 2 * (hm_l & l);
};
float(float n) Hash = {      // (Hash01) a whole number's, 0..1
	local float l; n = floor(n); l = n & 65535; Mul32(((n - l) / 65536) & 65535, l, 40503, 31153); HashShift(15); Mul32(hm_h, hm_l, 34283, 51831); HashShift(13);
	return ((hm_h & 255) * 65536 + hm_l) / 16777216;
};
vector(float x, float y) V2 = { local vector v; v_x = x; v_y = y; v_z = 0; return v; };
vector(float x, float y, float z) V3 = { local vector v; v_x = x; v_y = y; v_z = z; return v; };

float(float a) PushA = { local float o; o = ui_alpha; ui_alpha = ui_alpha * a; return o; };
void(float o) PopA = { ui_alpha = o; };

// canvas -> virtual pixels, through the scale
vector(vector p) SP = {
	if (tx_on) { p_x = tx_c_x + (p_x - tx_c_x) * tx_k_x; p_y = tx_c_y + (p_y - tx_c_y) * tx_k_y; }
	p_x += ui_ox; return p * ui_v;
};
vector(vector z) SZ = {
	if (tx_on) { z_x = z_x * tx_k_x; z_y = z_y * tx_k_y; }
	return z * ui_v;
};
// ...onto whole screen pixels
float() MouseX = { return ui_mouse_x / ui_v * ui_px; };      // in real pixels (what's turned by dragging goes by them)
float(float v) SnapU = { return floor(v * ui_px + 0.5) / ui_px; };      // (a place on whole pixels)
float(float v) SnapV = { local float k; k = ui_px / ui_v; return floor(v * k + 0.5) / k; };

float(vector p, vector z) Culled = { p_x += ui_ox; return p_x > CW || p_y > CH || p_x + z_x < 0 || p_y + z_y < 0; };

string(string n) Art = { if (substring(n, 0, 11) == "anim/cover-") return strcat("gfx/qwl/", n, ".jpg"); return strcat("gfx/qwl/", n, ".png"); };

// Light added: the engine counts a picture's alpha twice there (its shader, once more on what's premultiplied already), so
// it's given the root of ours, and the picture that has its own rooted (tools/addart.py)
string add_art = " aura-halo-challenger aura-halo-diamond aura-halo-grandmaster aura-halo-master aura-rays-challenger aura-rays-diamond aura-rays-grandmaster aura-rays-master aura-sheen-challenger aura-sheen-diamond aura-sheen-grandmaster aura-sheen-master beam-down beam-up edge-beam edge-beam-r edgelive-white-beams edgelive-white-shine glow-line edge-glare edge-glare-r facet-down facet-up fuse-flare glow-white glint light-band line-fade mote-diamond mote-grandmaster mote-master relic-shaft ring-soft ";
// A picture as big as it's asked for, w real pixels across the whole of it: the engine shrinks without smoothing, so what's shown small has smaller
// copies of itself (art.qc: tools/lod.py), and it's the one nearest above. The engine's pictures go round, and one
// showed its far side in a line along the near: half a texel's left out at its edges (in_p, in_z), what's opaque to them (pic_in) stretched over that.
vector in_p, in_z;
string(string n, float w) LodArt = {
	local float k;
	in_p = '0 0 0'; in_z = '1 1 0'; PicKind(n); if (!pic_w) return Art(n);
	k = 1; if (pic_n && !(ui_add && strstrofs(add_art, strcat(" ", n, " ")) >= 0)) { w /= pic_w; k = w > 0.7 ? 1 : w > 0.35 ? 2 : w > 0.175 ? 4 : w > 0.0875 ? 8 : 16; k = min(k, pic_n); }
	in_p = V2(0.5 * k / pic_w, 0.5 * k / pic_h); in_z = V2(1 - 2 * in_p_x, 1 - 2 * in_p_y);
	return k == 1 ? Art(n) : strcat(k == 2 ? "gfx/qwl/2/" : k == 4 ? "gfx/qwl/4/" : k == 8 ? "gfx/qwl/8/" : "gfx/qwl/16/", n, ".png");
};
string(string n) AddArt = { return (n == "glow-white" || strstrofs(add_art, strcat(" ", n, " ")) >= 0) ? strcat("gfx/qwl/add/", n, ".png") : ""; };
string(string n, float w) PicArt = { local string s; w *= ui_px; if (tx_on) w *= tx_k_x; if (ui_add) { s = AddArt(n); if (s != "") { LodArt(n, 9999); return s; } } return LodArt(n, w); };
// a picture in its own colours takes the fades twice over in the client (its engine counts them once as it's asked for and once as it's drawn), one that's tinted once
float(string n, vector rgb) Own = { return rgb == '1 1 1' && substring(n, 0, 5) != "icon-" && strstrofs(n, "white") < 0; };
void(vector p, vector z, string n, vector rgb, float a) PicRaw = {
	a = min(a, 1) * ui_alpha; if (ui_alpha < 0.996) if (Own(n, rgb)) a *= ui_alpha;
	if (a < 0.004 || Culled(p, z)) return;
	n = PicArt(n, z_x); if (ui_add) a = sqrt(a);
	if (pic_w && !pic_in) { p_x += z_x * in_p_x; p_y += z_y * in_p_y; z_x *= in_z_x; z_y *= in_z_y; }
	drawsubpic(SP(p), SZ(z), n, in_p, in_z, rgb, a, ui_add);
};
void(vector p, vector z, string n, float a) Pic = { PicRaw(p, z, n, '1 1 1', a); };
void(vector p, vector z, string n, vector rgb, float a) PicT = { PicRaw(p, z, n, rgb, a); };
// about its middle
void(float cx, float cy, float w, float h, string n, vector rgb, float a) PicC = {
	PicRaw(V2(cx - w / 2, cy - h / 2), V2(w, h), n, rgb, a);
};
void(vector p, vector z, string n, vector sp, vector sz, vector rgb, float a) SubPic = {
	a = min(a, 1) * ui_alpha; if (ui_alpha < 0.996) if (Own(n, rgb)) a *= ui_alpha;
	if (a < 0.004 || Culled(p, z)) return;
	if (ui_add) a = sqrt(a);
	drawsubpic(SP(p), SZ(z), PicArt(n, z_x / sz_x), sp, sz, rgb, a, ui_add);
};
void(vector p, vector z, vector rgb, float a) Fill = {      // cut down to whole screen pixels, where it is and its size each (as his client's are), one at least
	local float k; local vector q, e;
	a = min(a, 1) * ui_alpha;
	if (a < 0.004 || z_x <= 0 || z_y <= 0 || Culled(p, z)) return;
	k = ui_px / ui_v; q = SP(p) * k; e = SZ(z) * k;
	q_x = floor(q_x + 0.002); q_y = floor(q_y + 0.002); e_x = max(1, floor(e_x + 0.002)); e_y = max(1, floor(e_y + 0.002));
	drawfill(q * (1 / k), e * (1 / k), rgb, a, ui_add);
};
void(vector p, vector z, vector rgb, float a) Solid = {      // one that meets the pictures beside it: from the pixel edge nearest to the nearest
	local vector q, e;
	a = min(a, 1) * ui_alpha;
	if (a < 0.004 || z_x <= 0 || z_y <= 0 || Culled(p, z)) return;
	q = SP(p); e = SP(p + z);
	q_x = SnapV(q_x); q_y = SnapV(q_y);
	e_x = max(SnapV(e_x), q_x + ui_v / ui_px); e_y = max(SnapV(e_y), q_y + ui_v / ui_px);
	drawfill(q, e - q, rgb, a, ui_add);
};

// clips, one inside another: each what it shares with the one it's in
const float CLIPS = 8;
vector clip_ps[CLIPS], clip_zs[CLIPS]; float clip_ons[CLIPS], clip_n;
void() ClipSet = {
	local vector q, e;
	if (!clip_on) { drawresetcliparea(); return; }
	q = SP(clip_p); e = SP(clip_p + clip_z);
	q_x = SnapV(q_x); q_y = SnapV(q_y); e_x = SnapV(e_x); e_y = SnapV(e_y);
	drawsetcliparea(q_x, q_y, max(0, e_x - q_x), max(0, e_y - q_y));
};
void(vector p, vector z) Clip = {
	local vector e;
	if (clip_n < CLIPS) { clip_ons[clip_n] = clip_on; clip_ps[clip_n] = clip_p; clip_zs[clip_n] = clip_z; }
	clip_n++;
	e = p + z;
	if (clip_on) {
		p_x = max(p_x, clip_p_x); p_y = max(p_y, clip_p_y);
		e_x = min(e_x, clip_p_x + clip_z_x); e_y = min(e_y, clip_p_y + clip_z_y);
	}
	clip_on = 1; clip_p = p; clip_z = V2(max(0, e_x - p_x), max(0, e_y - p_y));
	ClipSet();
};
void() ClipEnd = { if (clip_n) clip_n--; if (clip_n < CLIPS) { clip_on = clip_ons[clip_n]; clip_p = clip_ps[clip_n]; clip_z = clip_zs[clip_n]; } ClipSet(); };

// a picture of three by three equal parts, its corners r big: whole pixels, there on its sheet (tools/lod.py) in every size to 16 and a few to 32
void(vector p, vector z, float r, string n, vector rgb, float a) Nine = {
	local float k, c, x, y, w; local vector q, e, u, t;
	a = min(a, 1) * ui_alpha; if (ui_alpha < 0.996) if (Own(n, rgb)) a *= ui_alpha; if (a < 0.004 || z_x <= 0 || z_y <= 0 || Culled(p, z)) return;
	k = ui_px / ui_v; q = SP(p); e = q + SZ(z); if (tx_on) r *= tx_k_y; if (ui_add) a = sqrt(a);
	if (tx_on < 2) { q_x = floor(q_x * k + 0.5) / k; q_y = floor(q_y * k + 0.5) / k; e_x = floor(e_x * k + 0.5) / k; e_y = floor(e_y * k + 0.5) / k; }
	z = e - q; w = min(z_x, z_y) * k; if (w < 1) return;
	r = min(r * ui_px, w / 2); c = max(floor(r + 0.5), str2chr(n, 1) == 105 ? 4 : 2); if (tx_on < 2 || c < 3) c = min(c, max(1, floor(w / 2 + 0.01)));      // ("rim-": its line's an eighth of the corner, gone under four)
	if (c <= 16) { if (tx_on < 2) r = c; c = max(c, 2); x = 1.5 * c * c + 0.5 * c - 7; y = 98; }
	else { y = 0; if (c <= 18) { c = 18; x = 320; } else if (c <= 20) { c = 20; x = 258; } else if (c <= 24) { c = 24; x = 184; } else if (c <= 28) { c = 28; x = 98; } else { c = 32; x = 0; } }
	r /= k; n = strcat("gfx/qwl/n/", n, ".png"); u = V2(x / 436, y / 148); t = V2(c / 436, c / 148); x = z_x - 2 * r; y = z_y - 2 * r; e = e - V2(r, r); p = V2(r, r);
	drawsubpic(q, p, n, u, t, rgb, a, ui_add);
	drawsubpic(V2(e_x, q_y), p, n, u + V2(2 * t_x, 0), t, rgb, a, ui_add);
	drawsubpic(V2(q_x, e_y), p, n, u + V2(0, 2 * t_y), t, rgb, a, ui_add);
	drawsubpic(e, p, n, u + t * 2, t, rgb, a, ui_add);
	w = 0.01 / k; if (x > w) {
		drawsubpic(V2(q_x + r, q_y), V2(x, r), n, u + V2(t_x, 0), t, rgb, a, ui_add);
		drawsubpic(V2(q_x + r, e_y), V2(x, r), n, u + V2(t_x, 2 * t_y), t, rgb, a, ui_add);
	}
	if (y > w) {
		drawsubpic(V2(q_x, q_y + r), V2(r, y), n, u + V2(0, t_y), t, rgb, a, ui_add);
		drawsubpic(V2(e_x, q_y + r), V2(r, y), n, u + V2(2 * t_x, t_y), t, rgb, a, ui_add);
		if (x > w) drawsubpic(q + p, V2(x, y), n, u + t, t, rgb, a, ui_add);
	}
};
void(vector p, vector z, vector rgb, float a) Card = { Nine(p, z, RAD, "rr-white", rgb, a); };
void(vector p, vector z, vector rgb) Box = { Card(p, z, rgb, 1); Nine(p, z, RAD, "rim-white", C_BOXRIM, 1); };
void(vector p, vector z, float spread, float a) Drop = {
	Nine(p - V2(spread * 0.7, spread * 0.4), z + V2(spread * 1.4, spread * 1.6), spread, "drop-soft", '1 1 1', a);
};
void(float cx, float cy, float r, vector rgb, float a) Disc = { PicC(cx, cy, r * 2, r * 2, "disc", rgb, a); };

// a picture (laid at ap, az) seen through a rounded rectangle: strips a pixel tall down its corners
string sp_art;
void(vector p, vector z, vector ap, vector az, vector rgb, float a) Slice = {      // (sp_art, in_p, in_z: PicArt's)
	local vector e, ae, q, s;
	e = p + z; ae = ap + az;
	p_x = max(p_x, ap_x); p_y = max(p_y, ap_y); e_x = min(e_x, ae_x); e_y = min(e_y, ae_y);
	if (e_x <= p_x || e_y <= p_y) return;
	q = p - ap; s = e - p; if (ui_add) a = sqrt(a);
	drawsubpic(SP(p), SZ(s), sp_art, in_p + V2(q_x / az_x * in_z_x, q_y / az_y * in_z_y), V2(s_x / az_x * in_z_x, s_y / az_y * in_z_y), rgb, a, ui_add);
};
void(vector p, vector z, vector ap, vector az, string n, vector rgb, float a) StripPic = { a = min(a, 1) * ui_alpha; if (a < 0.004 || Culled(p, z)) return; sp_art = PicArt(n, az_x); Slice(p, z, ap, az, rgb, a); };
void(vector p, vector z, vector ap, vector az, string n, vector rgb, float r) RoundPic = {
	local float px, k, dy, dx, m, a;
	a = min(ui_alpha, 1); if (a < 0.996) if (Own(n, rgb)) a *= a; if (a < 0.004 || Culled(p, z)) return;
	sp_art = PicArt(n, az_x);
	px = 1 / ui_px;
	m = ceil(r / px);
	for (k = 0; k < m; k++) {
		dy = r - (k + 0.5) * px;
		dx = r - sqrt(max(0, r * r - dy * dy));
		Slice(p + V2(dx, k * px), V2(z_x - 2 * dx, px), ap, az, rgb, a);
		Slice(p + V2(dx, z_y - (k + 1) * px), V2(z_x - 2 * dx, px), ap, az, rgb, a);
	}
	Slice(p + V2(0, m * px), z - V2(0, 2 * m * px), ap, az, rgb, a);
};
// filling it, kept to its own shape (asp: width over height), cut top and bottom or at the sides
void(vector p, vector z, string n, float asp, float r) CoverPic = {
	local vector az;
	az = z;
	if (z_x / z_y > asp) az_y = z_x / asp; else az_x = z_y * asp;
	RoundPic(p, z, p + (z - az) * 0.5, az, n, '1 1 1', r);
};

// ---------------------------------------------------------------------------
// text: the client's two baked fonts, a glyph a piece. Its size is in canvas units, never under 11
// real pixels; a y is its capitals' top.

const float F_BODY = 0;
const float F_DISP = 1;
float tf;              // the font...
float ttr;             // ...and its tracking (em) of what's measured and drawn next
const float LEFT = 0;
const float CENTER = 1;
const float RIGHT = 2;

float(float px) TPx = { return max(px, 11 / ui_px); };
float(float px) CapTop = { return (tf ? 0.3636 : 0.3864) * TPx(px); };
float(float px) CapH = { return 0.7045 * TPx(px); };
float(string s, float px) TextW = {
	local float i, n, w, c;
	n = strlen(s); w = 0;
	for (i = 0; i < n; i++) {
		c = str2chr(s, i);
		if (c < 32 || c > 126) c = 63;
		w += tf ? qwl_display_adv[c - 32] : qwl_font_adv[c - 32];
	}
	return n ? (w + ttr * (n - 1)) * TPx(px) : 0;
};
string tx_gold; float tx_g;
void(string m) Gold = { tx_gold = m; tx_g = m != ""; };      // the very next text's characters in gold, "0110": QuakeWorld's coloured ones in a clan's tag
// Drawn as the client rasterises it: at its size in whole pixels, each letter's pen and the line's foot on one. Every size to 40 has its picture, and above
// a ladder by 10 %, shrunk to fit (tools/fonts.py, the cells by the same sums).
void(vector p, string s, float px, vector rgb) TextAt = {
	local float i, n, c, a, em, g, e, r, k, u, f, ox, oy;
	local string pic;
	local vector q, z, o;
	a = ui_alpha; g = tx_g; tx_g = 0;
	em = TPx(px);
	if (a < 0.012 || p_y > CH || p_y + em < 0) return; if (ui_add) a = sqrt(a);
	e = floor(em * ui_px * (tx_on ? tx_k_y : 1) + 0.5); r = max(e, 11);
	if (e > 40) { r = 40; while (r < e && r < 138.5) r *= 1.1; r = ceil(r - 0.01); if (!tf && r > 59) r = 59; }
	pic = strcat(tf ? "gfx/qwl/f/d" : "gfx/qwl/f/b", ftos(r), ".png");
	i = floor(r / 50); k = ui_px / ui_v; f = e / r / k;
	z = V2(ceil(r * (tf ? 0.78 : 0.93) - 0.001) + 3 + i, ceil(r * 1.02 - 0.001) + 4) * f; ox = (2 + i) * f; oy = (ceil(r * 0.8 - 0.001) + 2) * f;
	q = SP(V2(p_x, p_y + (tf ? 0.7046 : 0.7045) * em)); u = q_x; q_y = floor(q_y * k + 0.5) / k - oy; em *= ui_v; if (tx_on) em *= tx_k_x;
	n = strlen(s);
	for (i = 0; i < n; i++) {
		c = str2chr(s, i);
		if (c < 32 || c > 126) c = 63;
		if (c != 32) {
			q_x = floor(u * k + 0.5) / k - ox; r = floor(c / 16); o_x = c / 16 - r; o_y = (r - 2) / 6;
			drawsubpic(q, z, pic, o, '0.0625 0.1666667 0', (g && str2chr(tx_gold, i) == 49) ? C_GOLD : rgb, a, ui_add);
		}
		u += ((tf ? qwl_display_adv[c - 32] : qwl_font_adv[c - 32]) + ttr) * em;
	}
};
// in a box: aligned across, its capitals centred down it
void(vector p, vector z, string s, float px, float align, vector rgb) TextIn = {
	local float w;
	w = align ? TextW(s, px) : 0;
	p_y += (z_y - CapH(px)) / 2;
	p_x += align == CENTER ? (z_x - w) / 2 : align == RIGHT ? z_x - w : 0;
	TextAt(p, s, px, rgb);
};
string(string s, float px, float w) Fit = {
	local float n;
	if (TextW(s, px) <= w) return s;
	n = strlen(s);
	while (n > 1 && TextW(strcat(substring(s, 0, n), "..."), px) > w) n--;
	s = substring(s, 0, n); if (n == 1) if (TextW(strcat(s, "..."), px) > w) return s;      // (no room for that either: its first character alone)
	return strcat(s, "...");
};
void() THead = { tf = F_DISP; ttr = 0.03; };           // capitals (their callers', upper-cased)
void(float track) TLabel = { tf = F_DISP; ttr = track; };
void() TBody = { tf = F_BODY; ttr = 0; };

void(vector p, string s, float px, vector rgb) Head = { THead(); TextAt(p, strtoupper(s), px, rgb); };
void(vector p, vector z, string s, float px, float align, vector rgb) HeadIn = { THead(); TextIn(p, z, strtoupper(s), px, align, rgb); };
float(string s, float px) HeadW = { THead(); return TextW(strtoupper(s), px); };
void(vector p, string s, float px, float track, vector rgb) Label = { TLabel(track); TextAt(p, strtoupper(s), px, rgb); };
void(vector p, vector z, string s, float px, float track, float align, vector rgb) LabelIn = { TLabel(track); TextIn(p, z, strtoupper(s), px, align, rgb); };
float(string s, float px, float track) LabelW = { TLabel(track); return TextW(strtoupper(s), px); };
void(vector p, vector z, string s, float px, float align, vector rgb) BodyIn = { TBody(); TextIn(p, z, s, px, align, rgb); };
void(float cx, float y, string s, float px, vector rgb) BodyC = { TBody(); TextAt(V2(cx - TextW(s, px) / 2, y), s, px, rgb); };      // in the middle, its top at y
void(float cx, float y, string s, float px, vector rgb) HeadC = { THead(); TextAt(V2(cx - TextW(s, px) / 2, y), s, px, rgb); };

string(float n) Num = { return ftos(floor(n + 0.5)); };
string(float n) Thousands = {
	local float k, m; local string s;
	n = floor(n + 0.5); if (n < 1000) return ftos(n);
	k = floor(n / 1000); s = strcat(",", substring(ftos(1000 + n - k * 1000), 1, 3)); if (k < 1000) return strcat(ftos(k), s);
	m = floor(k / 1000); return strcat(ftos(m), ",", substring(ftos(1000 + k - m * 1000), 1, 3), s);
};
string(float s) Clock = {
	s = max(0, floor(s));
	return strcat(ftos(floor(s / 60)), ":", substring(ftos(100 + Mod(s, 60)), 1, 2));
};

// ---------------------------------------------------------------------------
// what can be pressed: the last region drawn under the pointer has it

const float HITS = 640;
float hit_now, hit_next;            // under the pointer (as last frame was drawn); as this one's being
float hit_k[HITS];                  // how lit each is
float hit_flash[HITS];              // when each was last pressed
void(float id, vector p, vector z) Hit = {
	local vector q, e;
	if (ui_inert || ui_alpha < 0.3) return;
	q = SP(p); e = SP(p + z);
	if (ui_mouse_x < q_x || ui_mouse_y < q_y || ui_mouse_x >= e_x || ui_mouse_y >= e_y) return;
	if (clip_on) {
		q = SP(clip_p); e = SP(clip_p + clip_z);
		if (ui_mouse_x < q_x || ui_mouse_y < q_y || ui_mouse_x >= e_x || ui_mouse_y >= e_y) return;
	}
	hit_next = id;
};
float hit_hush; void(float id, vector p, vector z) HitQuiet = { Hit(id, p, z); if (hit_next == id) hit_hush = id; };      // something dragged round: no tick as the pointer comes onto it
float(float id) Hot = { return id > 0 && hit_now == id; };
float(float id) HotK = { return hit_k[id]; };
float(float id) FlashU = { return Clamp01((ui_t - hit_flash[id]) / 0.45); };
void(float k, vector p, vector z) GrowK = {      // k: how far under the pointer
	if (k <= 0) { tx_on = 0; return; }
	tx_on = 1; tx_c = p + z * 0.5; tx_k = V2(1 + min(0.04, 12 / max(1, z_x)) * k, 1 + min(0.02, 6 / max(1, z_y)) * k);
};
void(float id, vector p, vector z) Grow = { GrowK(Hot(id), p, z); };      // at once, no ease
void(vector c, float k) ScaleAt = { tx_on = 2; tx_c = c; tx_k = V2(k, k); };      // ...what's on the move isn't held to whole pixels
void() GrowEnd = { tx_on = 0; };

const float BTN_PRIMARY = 0;
const float BTN_MUTED = 1;
const float BTN_DANGER = 2;
float btn_glow;      // the next button's halo, pointed at or not
void(float id, vector p, vector z, float kind, string label) Button = {
	local float r, k, g;
	r = min(10, z_y * 0.22); k = Hot(id); g = (k ? 0.22 : 0) + max(0, btn_glow - 0.35); btn_glow = 0;
	Grow(id, p, z);
	if (kind == BTN_DANGER) Nine(p, z, r, "rr-white", k ? C_DANGERHOT : C_DANGER, 1);
	else {
		if (kind == BTN_PRIMARY && g > 0) PicC(p_x + z_x / 2, p_y + z_y / 2, z_x * 1.6, z_x * 0.72, "glow-white", C_ACCENT, g);
		Nine(p, z, r, kind ? (k ? "rr-button-dark-hot" : "rr-button-dark") : k ? "rr-accent-hot" : "rr-accent", '1 1 1', 1);
	}
	LabelIn(p, z, label, z_y * 0.32, 0.2, CENTER, (kind == BTN_MUTED && !k) ? C_FG : '1 1 1');
	Hit(id, p, z);
	GrowEnd();
};

string(string n, float d) SpinArt = { d *= ui_px; return strcat("gfx/menuqc/", n, d > 67 ? ".png" : d > 34 ? "-2.png" : d > 17 ? "-4.png" : "-8.png"); };      // (its smaller copies: tools/lod.py)
void(float x, float y, float d, string n, float turn, vector rgb, float a) PicSpin = {      // one of those sheets' 32 turns, about its middle, `turn` of the way round
	local float f; a = min(a, 1) * ui_alpha; if (a < 0.004) return; if (ui_add) a = sqrt(a); f = floor(Mod(turn, 1) * 32);
	drawsubpic(SP(V2(x - d / 2, y - d / 2)), SZ(V2(d, d)), SpinArt(n, d), V2(Mod(f, 8) / 8, floor(f / 8) / 4), '0.125 0.25 0', rgb, a, ui_add);
};
void(float cx, float cy, float r, vector rgb) Spinner = {
	local float f, d;
	f = floor(Mod(ui_t / 1.1, 1) * 32);
	drawsubpic(SP(V2(cx - r, cy - r)), SZ(V2(2 * r, 2 * r)), SpinArt("spin-blades", 2 * r), V2(Mod(f, 8) / 8, floor(f / 8) / 4), '0.125 0.25 0', rgb, ui_alpha, ui_add);
	d = r * (0.86 + 0.14 * sin(ui_t * 3.1));
	f = floor(Mod(ui_t / 2.6, 1) * 32);
	drawsubpic(SP(V2(cx - d / 2, cy - d / 2)), SZ(V2(d, d)), SpinArt("spin-tri", d), V2(Mod(f, 8) / 8, floor(f / 8) / 4), '0.125 0.25 0', rgb, ui_alpha * 0.9, ui_add);
};

float(string id) AvatarCell = {
	local float i, n, at, len;
	if (!id || id == "") id = "default-1";
	if (substring(id, 0, 8) == "default-") id = strcat("avatar-", id);
	at = strstrofs(avatar_ids, strcat(" ", id, " "));
	if (at < 0) return 0;
	n = 0; len = at + 1;                // its place: the names before it
	for (i = 0; i < len; i++) if (str2chr(avatar_ids, i) == 32) n++;
	return n - 1;
};
void(vector p, vector z, float cell, float square, float a) Avatar = {
	SubPic(p, z, square ? "avatar-atlas-sq" : "avatar-atlas", V2(Mod(cell, 16) / 16, floor(cell / 16) / 8), '0.0625 0.125 0', '1 1 1', a);
};

// --- sounds. `playvol` goes louder than the file, `localsound` doesn't. The loop under the menu has a channel of its own, the rest any that's free

const float SNDS = 31;
string snd_tab = "|splash_rise| 1.21 2.6 |splash_hit|  3.86 2.7 |hover|       0.09 0   |tick|        0.09 0   |confirm|     0.26 0   |back|        0.14 0   |notify|      0.55 0   |whoosh|      1.02 0   |clock|       0.12 0   |rise|        2.40 0   |reveal|      2.20 2.6 |reveal_last| 2.34 3.6 |queue|       4.60 4   |voice_vote|  2.27 0   |vote_hit|    6.50 2   |ready|       2.14 0   |enter|       5.00 2.4 |intro|       2.50 2.1 |vs_bass|     5.00 0   |victory|     2.60 2   |defeat|      2.60 2   |sting_bass|  5.00 2   |potg|        3.00 2   |rankup_rise| 4.00 3.3 |rankup|      4.00 2.1 |dm|          1.20 0   |series_up|   4.80 2.7 |start_1|     0.95 2   |start_2|     0.95 2   |start_3|     0.95 2   |braam|       5.88 3.4 ";      // a kind: its name, how long it lasts, how much louder than its file (tools/bakesound.py)
float snd_till[SNDS], snd_warm, snd_next;
string(string k) SvKey;
string(float v, float dec) Fixed;
float() SndFree = {      // the strict rulesets refuse `play` but on a server that's on standby, or in a demo
	local string r; r = strtolower(cvar_string("ruleset")); if (r == "default" || r == "mtfl") return 1;
	return clientstate() == 2 && SvKey("constate") == "active" && (isdemo() || strtolower(SvKey("status")) == "standby");
};
void(string file, float gain) SndGo = {
	file = strcat("qwl/", file, ".wav"); if (!SndFree()) { localsound(file); return; }
	localcmd(strcat("playvol ", file, " ", Fixed(max(1, min(gain, 0.9 / max(cvar("volume"), 0.01))), 2), "\n"));      // (never past full scale at the player's volume)
};
void(string s, float over) SoundOf = {      // over: one of its kind still heard goes on under it; else that one does and the new one's let go (stopped dead, it would pop)
	local float i; if (!cvar("qwl_menu_sounds")) return;
	i = strstrofs(snd_tab, strcat("|", s, "|")); if (i < 0) { SndGo(s, 2); return; }      // (the announcer's maps)
	i = floor(i / 23); if (!over && ui_t < snd_till[i]) return;
	snd_till[i] = ui_t + stof(substring(snd_tab, i * 23 + 14, 5)); SndGo(s, stof(substring(snd_tab, i * 23 + 19, 4)));
};
void(string s) Sound = { SoundOf(s, s == "reveal"); };
void(string s) SoundOver = { SoundOf(s, 1); };
void() SndWarm = {      // their files read ahead one at a time: read as they first play, they'd hold a frame up
	local string s;
	if (snd_warm > SNDS || ui_t < snd_next) return;
	if (snd_warm == SNDS) { precache_sound("qwl/vote_bed_in.wav"); snd_warm++; return; }
	s = substring(snd_tab, snd_warm * 23 + 1, 12); precache_sound(strcat("qwl/", substring(s, 0, strstrofs(s, "|")), ".wav")); snd_warm++; snd_next = snd_warm < 2 ? 0 : ui_t + 0.05;      // (the opening's two at once)
};

// the loop under the menu, another while the maps are voted on: faded in as the menu opens, out as it's left. One that's playing can't be
// made quieter: its way in is in its file, its way out is a piece cut near where it's come to, put in its place
const float AM_CHAN = 7; const float AM_IN = 1.5; const float AM_OUT = 0.6; const float AM_VOTE_OUT = 2.1;
float am_on, am_k, am_at, am_lv, am_next, am_vote, am_state;      // which (0 none, 1 the menu's, 2 the vote's), how far in, since when, how loud, none before; the vote last on; the game it began over
float() AmLevel = { local float v; v = cvar("volume"); return bound(0, cvar("qwl_ambience"), 1) * (v > 0.15 ? 0.15 / v : 1); };      // (never louder than at 0.15: a calm loop, not gunfire)
void() AmStop = {
	local float u, vote; if (!am_on) return; vote = am_on == 2; u = ui_t - am_at;
	u = vote ? floor((u < 30 ? u : 5.9 + Mod(u - 5.9, 24.1)) / 5) : floor(Mod(u, 16.28) / 2.035);
	localsound(strcat("qwl/", vote ? "vote_bed_out_" : "ambience_out_", ftos(bound(0, u, vote ? 5 : 7)), ".wav"), AM_CHAN, am_lv * sin(am_k * 1.5708)); am_on = 0; am_k = 0; am_next = ui_t + (vote ? AM_VOTE_OUT : AM_OUT);
};
void(float up) Ambience = {      // up: the menu's
	local float want, on;
	want = (up && !isdemo() && cvar("qwl_ambience") > 0 && cvar("qwl_menu_sounds")) ? (ui_t - am_vote < 0.15 ? 2 : 1) : 0;
	on = clientstate() + 4 * (SvKey("constate") == "active"); if (on != am_state) { am_state = on; if (am_on) { am_on = 0; am_next = ui_t + 0.3; } }      // (a server joined or left: the engine has stopped every sound)
	if (am_on) { am_k = min(1, am_k + ui_dt / AM_IN); if (want != am_on || (am_k == 1 && fabs(AmLevel() - am_lv) > 0.02)) AmStop(); return; }
	if (!want || ui_t < am_next) return;
	am_on = want; am_at = ui_t; am_k = 0; am_lv = AmLevel(); localsound(want == 2 ? "qwl/vote_bed_in.wav" : "qwl/ambience_in.wav", AM_CHAN, am_lv);
};
