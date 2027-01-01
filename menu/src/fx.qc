// The grounds and the flow's shared pieces, after the client's qwl_ground.c and qwl_match_fx.c.

const float HEX_TRI = 0.8660254;

// The menu's ground: triangles in greys, no two alike side by side, some in the picked mode's colour, breathing.
float gr_above[64], gr_row[64];
float(float r, float a, float b) GrTone = {      // its own step, or the next that's neither neighbour's
	local float i, t, n;
	t = min(3, floor(r * 4)); for (i = 0; i < 4; i++) { n = Mod(t + i, 4); if (n != a && n != b) return n; } return t;
};
float(float i, float j, float up, float k) GrHash = {      // (GR_Hash) a cell's own number for k, 0..1
	local float h, l, t;
	t = i & 65535; Mul32(((i - t) / 65536) & 65535, t, 36262, 45891); h = hm_h; l = hm_l;
	t = j & 65535; Mul32(((j - t) / 65536) & 65535, t, 55318, 14401); h += hm_h - 2 * (h & hm_h); l += hm_l - 2 * (l & hm_l);
	Mul32(0, k * 2 + up, 51994, 45855); h += hm_h - 2 * (h & hm_h); l += hm_l - 2 * (l & hm_l);
	l += h - 2 * (l & h); Mul32(h, l, 34283, 51819); HashShift(13); Mul32(hm_h, hm_l, 49842, 44597); return (hm_l + hm_h - 2 * (hm_l & hm_h)) / 65535;
};
float(float i, float j, float up) GrCol = {      // one of the coloured scattering: over its three neighbours'
	local float r; r = GrHash(i, j, up, 29);
	if (up) return r > GrHash(i - 1, j, 0, 29) && r > GrHash(i, j, 0, 29) && r > GrHash(i, j + 1, 0, 29);
	return r > GrHash(i, j, 1, 29) && r > GrHash(i + 1, j, 1, 29) && r > GrHash(i, j - 1, 1, 29);
};
float(vector c) Luma = { return 0.2126 * c_x + 0.7152 * c_y + 0.0722 * c_z; };
const float GC_MAX = 128;         // the cells that show in a window this wide: the middle of each (z: a ▲), its own numbers (when it's built; its breath's two), how light it is (+ 10: a coloured one)
vector gc_p[128], gc_s[128];
float gc_v[128], gc_n, gc_w;
void() GrCells = {
	local float side, h, i, j, up, rows, cols, out, x, y, gy, left, tone;
	gc_w = CW; gc_n = 0; side = CH * 0.52; h = side * HEX_TRI; rows = floor(CH / h / 2) + 2; cols = min(30, floor(CW / side / 2) + rows + 2); for (i = 0; i <= 2 * cols; i++) gr_above[i] = -1;
	for (j = 0 - rows; j <= rows; j++) {
		left = -1; y = CH * 0.45 + j * h;
		for (i = 0 - cols; i <= cols; i++) for (up = 1; up >= 0; up--) {
			tone = GrTone(GrHash(i, j, up, 5), left, up ? -1 : gr_above[i + cols]); left = tone; if (up) gr_row[i + cols] = tone;
			x = CW / 2 - j * side / 2 + i * side + (up ? 0 : side / 2); if (x > CW || x + side < 0 || y > CH || y + h < 0 || gc_n >= GC_MAX) continue;
			x += side / 2; gy = y + h * (up ? 2 : 1) / 3; out = Clamp01(fabs(x - CW / 2) / (CW / 2)); gc_p[gc_n] = V3(x, gy, up); gc_s[gc_n] = V3(GrHash(i, j, up, 17), GrHash(i, j, up, 11), GrHash(i, j, up, 13));
			gc_v[gc_n] = (0.7 * (tone == 0 ? 0 : tone == 1 ? 0.38 : tone == 2 ? 0.68 : 1) + 1.1 * Clamp01(1 - gy / CH)) * (0.8 + 0.2 * out) + (GrCol(i, j, up) ? 10 : 0); gc_n++;
		}
		for (i = 0; i <= 2 * cols; i++) gr_above[i] = gr_row[i];
	}
};
vector(float v, vector hue, float k) GrCell = {      // v of the way from the deepest grey to the lightest, or as bright a touch of the page's colour; then k times as far from the black
	local vector c; local float l, g;
	c = C_GDEEP + (C_GMID - C_GDEEP) * v;
	if (hue != '0 0 0') { l = Luma(c) * 1.35; g = l / max(0.004, Luma(hue)); c_x = l + (min(1, hue_x * g) - l) * 0.65; c_y = l + (min(1, hue_y * g) - l) * 0.65; c_z = l + (min(1, hue_z * g) - l) * 0.65; }
	c = C_SEAM + (c - C_SEAM) * k; return V3(max(0, c_x), max(0, c_y), max(0, c_z));
};
// Built t seconds ago, from both sides in, each cell coming up out of the look it's leaving (was) into hue's; then breathing. Only what shows between y0 and y1
void(vector hue, vector was, float t, float y0, float y1) GroundCells = {
	local float side, h, n, e, q, g, v, y, k, cols; local vector c, p, s, no;
	if (gc_w != CW) GrCells();
	no = '0 0 0'; side = CH * 0.52; h = side * HEX_TRI; g = 1 + 3 / (ui_px * side); cols = (hue != no || was != no);
	for (n = 0; n < gc_n; n++) {
		p = gc_p[n]; y = p_y - h * (p_z ? 2 : 1) / 3; if (y > y1 || y + h < y0) continue;
		s = gc_s[n]; v = gc_v[n]; q = v >= 10; if (q) v -= 10; if (!cols) q = 0;
		e = 1; if (t < 0.22) { e = 1 - Clamp01((t - 0.14 * (0.92 * (1 - Clamp01(fabs(p_x - CW / 2) / (CW / 2))) + 0.08 * s_x)) / 0.07); if (e >= 1) continue; e = 1 - e * e * e * e * e; }
		k = ui_t * 0.3 * (0.5 + s_y); k = 0.5 + 0.5 * e + e * 0.12 * (0.65 * sin(k + s_z * 6.283) + 0.35 * sin(k * 2.37 + s_y * 6.283));
		c = GrCell(v, q ? hue : no, k); if (e < 1) c = Mix(GrCell(v, q ? was : no, k), c, e);
		k = g * (0.5 + 0.5 * e); PicT(V2(p_x - side * k / 2, p_y - (p_y - y) * k), V2(side * k, h * k), p_z ? "facet-up" : "facet-down", c, 1);
	}
	PicT('0 0 0', V2(CW * 0.28, CH), "ramp-x-r", C_GGLOW, 0.88); PicT(V2(CW * 0.72, 0), V2(CW * 0.28, CH), "ramp-x", C_GGLOW, 0.88);
};
void(vector hue, vector was, float t) Ground = { Fill('0 0 0', V2(CW, CH), C_SEAM, 1); GroundCells(hue, was, t, 0, CH); };
// A page's: its place and its own colour (none: '0 0 0'). Changed, or back after a while away, it's built again
float gr_in, gr_seen, gr_page; vector gr_hue, gr_was;
void(float page, vector hue) GroundAt = {
	if (ui_t - gr_seen > 1 || ui_t < gr_seen) { gr_in = ui_t; gr_was = hue; } else if (page != gr_page || hue != gr_hue) { gr_in = ui_t; gr_was = gr_hue; }
	gr_page = page; gr_hue = hue; gr_seen = ui_t;
};
// PLAY's lit stage over it, `a` of it: an even haze, small soft cells fading into it down the screen
string gs_tone; float gs_w;      // (their steps, 0 to 3, one after the other)
void(float a) GroundStage = {
	local float side, h, pad, rows, cols, i, j, up, x, y, gy, f, k, n;
	if (a <= 0.003) return;
	side = CH * 0.13; h = side * HEX_TRI; pad = side * 0.12; rows = floor(CH * 0.65 / h) + 2; cols = floor(CW / side / 2) + rows + 2;
	if (gs_w != CW) {
		local string s; s = ""; gs_w = CW;
		for (j = -1; j <= rows; j++) for (i = 0 - cols; i <= cols; i++) { s = strcat(s, ftos(min(3, floor(GrHash(i, j, 1, 41) * 4))), ftos(min(3, floor(GrHash(i, j, 0, 41) * 4)))); }
		gs_tone = s;
	}
	Fill('0 0 0', V2(CW, CH), '0.0510 0.0549 0.0627', a);
	for (j = -1; j <= rows; j++) {
		y = j * h;
		for (i = 0 - cols; i <= cols; i++) {
			x = CW / 2 - j * side / 2 + i * side; if (x > CW || x + side * 1.5 < 0) continue;
			for (up = 1; up >= 0; up--) {
				gy = y + h * (up ? 2 : 1) / 3; f = 1 - Clamp01((gy / CH - 0.05) / 0.6); if (f <= 0) continue;
				f = Clamp01(f / 0.85); f = f * f * (3 - 2 * f); n = str2chr(gs_tone, ((j + 1) * (2 * cols + 1) + i + cols) * 2 + 1 - up) - 48;
				k = 1 + (0.42 * (n == 0 ? -1 : n == 1 ? -0.33 : n == 2 ? 0.33 : 1) + 0.25 * (1 - gy / (CH * 0.65))) * f;
				PicT(V2(x + (up ? 0 : side / 2) - pad, y - pad), V2(side + 2 * pad, h + 2 * pad), up ? "facet-soft-up" : "facet-soft-down", '0.0510 0.0549 0.0627' * k, a);
			}
		}
	}
};
// A match's: a soft gradient and the mark, huge and faint
void(float k) Backdrop = {
	local float h, w;
	if (k <= 0) return;
	Pic('0 0 0', V2(CW, CH), "summary-ground", k);
	h = CH * 2.6 * (1.12 - 0.12 * OutCubic(k)); w = h * 52 / 58;
	PicC(CW / 2, CH / 2, w, h, "logo-big", C_FG, 0.015 * k);
};
vector ed_a[28], ed_b[28], ed_c[28]; float ed_ok;      // (its beams' own numbers, either side's)
void(float right, float e) SideEdge = {
	local float i, y, w, far, sd, by, hgt, on;
	local vector c, h;
	if (!ed_ok) { ed_ok = 1; for (i = 0; i < 28; i++) { y = i >= 14; sd = y * 101; y = i - 14 * y; ed_a[i] = V3(Hash(sd + y * 3), Hash(sd + y * 41), Hash(sd + y * 43)); ed_b[i] = V3(Hash(sd + y * 5), Hash(sd + y * 17), Hash(sd + y * 11)); ed_c[i] = V3(Hash(sd + y * 13), Hash(sd + y * 19), 0); } }
	c = right ? cs_them : cs_us; sd = right * 14;
	ui_add = 1;
	PicT(V2(right ? CW - 130 : 0, 0), V2(130, CH), right ? "edge-glare-r" : "edge-glare", c, 0.05 * e);
	for (y = -48; y < CH + 48; y += 24) {        // (a third of the client's slices, each three times as strong)
		w = 0.5 * sin(y * 0.0045 + ui_t * 0.21 + right * 2.1) + 0.3 * sin(y * 0.011 - ui_t * 0.13 + right * 4.2) + 0.2 * sin(y * 0.019 + ui_t * 0.29 + right * 6.3);
		far = 95 * (0.68 + 0.32 * w);
		PicT(V2(right ? CW - far : 0, y - 24), V2(far, 48), right ? "edge-beam-r" : "edge-beam", c, 0.054 * (0.8 + 0.2 * w) * e);
	}
	for (i = 0; i < 14; i++) {
		h = ed_a[sd + i]; by = CH * (i + 0.5 + 0.6 * (h_x - 0.5)) / 14 + 70 * sin(ui_t * (0.14 + 0.18 * h_y) + 6.28 * h_z);
		h = ed_b[sd + i]; hgt = 210 * (0.8 + 0.4 * h_x); w = 6.28 * h_y; far = 0.3 + 0.5 * h_z;
		h = ed_c[sd + i]; on = 0.5 + 0.5 * sin(ui_t * far + w) * sin(ui_t * (0.7 + 1.1 * h_x) * 0.37 + w * 2);
		far = 105 * (0.65 + 0.35 * h_y) * (0.62 + 0.38 * on);
		PicT(V2(right ? CW - far : 0, by - hgt / 2), V2(far, hgt), right ? "edge-beam-r" : "edge-beam", c, 0.1 * (0.35 + 0.65 * on) * e);
	}
	ui_add = 0;
};
// triangles drifting up inside something: PLAY's while you search
void(vector p, vector z) FacetDrift = {
	local float rh, side, rise, row0, j, i, up, jw, ph, k, y, x, cols;
	rh = z_y / 2.4; side = rh / HEX_TRI;
	rise = Mod(ui_t * 9, rh); row0 = floor(ui_t * 9 / rh); cols = floor(z_x / side) + 3;
	Clip(p, z);
	ui_add = 1;
	for (j = -1; j <= 3; j++) {
		y = p_y + z_y - (j + 1) * rh - rise; jw = j - row0;
		for (i = -1; i < cols; i++) for (up = 0; up < 2; up++) {
			x = p_x + i * side + (up ? 0 : side / 2) - (Mod(jw, 2) ? side / 2 : 0);
			ph = Hash(jw * 977 + i * 31 + up);
			k = sin(PI2 * (ui_t / (2 + 2.5 * Hash(jw * 131 + i * 7 + up + 5000)) + ph));
			PicT(V2(x, y), V2(side, rh), up ? "facet-up" : "facet-down", '1 1 1', 0.04 + 0.3 * pow(max(0, k), 6));
		}
	}
	ui_add = 0;
	ClipEnd();
};

// the flow's band across the screen, a darker strip under it (sh tall), as one: h tall in all
vector band_p, band_z, strip_p, strip_z;
void(float cy, float h, float sh) ModalBand = {
	band_p = V2(0, SnapU(cy - h / 2)); band_z = V2(CW, SnapU(cy + h / 2 - sh) - band_p_y);
	strip_p = V2(0, band_p_y + band_z_y); strip_z = V2(CW, SnapU(strip_p_y + sh) - strip_p_y);
	if (strip_z_y > 0) Fill(strip_p - '0 2 0', strip_z + '0 2 0', C_STRIP, 1);
	Fill(band_p, band_z, C_BAND, 1);
};
void(string what, float dx) Entering = {      // on the band, the spinner after it
	local float w, x;
	TLabel(0.06);
	w = TextW(what, 30);
	x = CW / 2 - (w + 56) / 2 + dx;
	Clip(band_p, band_z);
	LabelIn(V2(x, band_p_y), V2(w, band_z_y), what, 30, 0.06, LEFT, C_WHITE);
	Spinner(x + w + 39, band_p_y + band_z_y / 2, 17, C_WHITE);
	ClipEnd();
};
// on the way into a game: all under it to black, the band, why it's stuck (should it be)
void(float t, string what, string why) JoinBand = {
	local float grow, e, o;
	Hit(1, '0 0 0', V2(CW, CH));
	Fill('0 0 0', V2(CW, CH), C_BLACK, OutCubic(Clamp01(t / 0.45)));
	grow = OutCubic(Clamp01(t / 0.16));
	ModalBand(CH / 2 + 14 * grow, 168 * grow, 28 * grow);
	e = Arrive(t, 0.2, 0.13);
	if (e <= 0) return;
	o = PushA(e);
	Entering(what, -23 * (1 - e));
	if (why != "") LabelIn(strip_p, strip_z, why, 12, 0.3, CENTER, C_LOSS);
	PopA(o);
};
// a phase, said across the middle: opening, its words sliding in, closing to a line
void(float t, float secs, string what, vector c) PhaseBand = {
	local float close, p, go, out, line, h, e, fade, o, lit;
	if (t < 0 || t >= secs) return;
	close = secs - 0.35;
	p = Clamp01((t - close) / 0.25); go = InOutCubic(p);
	out = 1 - Clamp01((t - close) / 0.35); line = 1 - Clamp01((t - secs + 0.1) / 0.1);
	lit = OutCubic(Clamp01(t / 0.25));
	h = max(CH * 0.095 * OutCubic(Clamp01(t / 0.16)) * (1 - go), p > 0 ? 2 : 0);
	Fill('0 0 0', V2(CW, CH), c * 0.14, 0.62 * OutCubic(Clamp01(t / 0.15)) * out);
	if (h < 1) return;
	ui_add = 1;
	PicC(CW / 2, CH / 2, CW * 1.4, h * 3.2, "glow-white", c, 0.22 * lit * out);
	ui_add = 0;
	o = PushA((0.4 + 0.6 * (1 - go)) * line);
	Fill(V2(0, SnapU(CH / 2 - h / 2)), V2(CW, SnapU(CH / 2 + h / 2) - SnapU(CH / 2 - h / 2)), Mix(c * 0.5, c, lit), 1);
	PopA(o);
	e = Arrive(t, 0.6, 0.45); fade = 1 - Clamp01((t - close + 0.2) / 0.2);
	if (e * fade <= 0) return;
	o = PushA(e * fade);
	Clip(V2(0, CH / 2 - h / 2), V2(CW, h));
	LabelIn(V2(-150 * (1 - e), CH / 2 - h / 2), V2(CW, h), what, CH * 0.036, 0.04, CENTER, C_WHITE);
	ClipEnd();
	PopA(o);
};
// the vote's time as a fuse, burning in from its outer end (dir: -1 left of x0, 1 right)
void(float x0, float y, float dir, float left) Fuse = {
	local float bw, tip, flick, i, u, w, life, cyc, ph, gen, spd, ang, tt, sx, sy, sz, fl, x, burst;
	local vector burnt;
	burnt = Mix(C_ACCENT, C_BG, 0.82);
	bw = 160 * left; tip = x0 + dir * bw;
	Fill(V2(dir < 0 ? x0 - 160 : x0, y - 4.5), V2(160, 9), burnt, 1);
	Fill(V2(dir < 0 ? tip : x0, y - 4.5), V2(bw, 9), C_ACCENT, 1);
	for (i = 0; i < 40; i++) {
		u = (i + 0.5) / 40;
		w = 44 / 40;
		x = tip - dir * 44 * (1 - u);
		if (44 * (1 - u) < bw) Fill(V2(dir < 0 ? x : x - w, y - 4.5), V2(w + 0.5, 9), Mix(C_ACCENT, C_HOT, u * u * (3 - 2 * u)), 1);
		w = 70 / 40;
		x = tip + dir * 70 * u;
		if (70 * u < 160 - bw) Fill(V2(dir < 0 ? x - w : x, y - 4.5), V2(w + 0.5, 9), Mix(C_HOT, burnt, u * u * (3 - 2 * u)), 1);
	}
	flick = 0.8 + 0.2 * sin(ui_t * 31 + dir) * sin(ui_t * 17 + 1.3) + 0.1 * sin(ui_t * 53);
	u = Mod(ui_t / 0.85 + (dir > 0 ? 0.37 : 0), 1); burst = u < 0.18 ? sin(PI2 / 2 * u / 0.18) : 0;      // now and then it flares up
	fl = 64 * (flick + 0.6 * burst);
	ui_add = 1;
	PicC(tip + dir * 22, y, 70, 20, "glow-white", C_HOT, 0.5 * flick);
	PicC(tip, y, 30, 16, "glow-white", C_WHITE, 0.9 * flick);
	PicC(tip, y, fl, fl, "fuse-flare", C_HOT, 1);
	PicC(tip, y, fl * 0.45, fl * 0.45, "fuse-flare", C_WHITE, 0.6 + 0.4 * burst);
	for (i = 0; i < 22; i++) {
		life = 0.3 + 0.45 * Hash(i * 7 + dir); cyc = ui_t / life + Hash(i * 13 + dir); gen = floor(cyc); ph = cyc - gen;
		gen = Mod(gen, 97);
		spd = 40 + 160 * Hash(gen * 31 + i) * (1 + burst); ang = -0.25 + 1.2 * Hash(gen * 17 + i * 3); tt = ph * life;
		sx = tip + dir * spd * cos(ang) * tt; sy = y - spd * sin(ang) * tt + 160 * tt * tt;
		sz = (2.5 + 5 * Hash(gen * 5 + i)) * (1 - ph);
		PicC(sx, sy, sz * (1 + 2.5 * (1 - ph) * spd / 180), sz, "glow-white", ph < 0.3 ? C_WHITE : C_HOT, 1 - ph);
	}
	for (i = 0; i < 6; i++) {      // embers drifting up off it, swaying
		life = 1.2 + Hash(i * 11 + dir * 5); cyc = ui_t / life + Hash(i * 19 + dir); gen = floor(cyc); ph = cyc - gen; gen = Mod(gen, 97);
		PicC(tip + dir * (4 + 18 * Hash(gen * 7 + i)) * ph + 5 * sin(ui_t * 3 + i), y - 40 * ph * (0.6 + 0.8 * Hash(gen + i * 9)), 4, 4, "glow-white", C_HOT, 0.8 * sin(PI2 / 2 * ph));
	}
	ui_add = 0;
};

// the blast something's born of (VS, a map's name), m seconds in, sz its size: a point erupting, a ring going out, a jet up, sparks
void(float cx, float cy, float m, float sz) Blast = {
	local float pt, burst, ring, rd, head, tail, jet, i, born, life, u, vx, vy, tt, d;
	pt = Clamp01((m - 0.05) / 0.06) * (1 - Clamp01((m - 0.12) / 0.05));
	burst = m < 0.1 ? 0 : m < 0.17 ? OutCubic((m - 0.1) / 0.07) : (1 - InOutCubic(Clamp01((m - 0.17) / 0.3)));
	ring = Clamp01((m - 0.1) / 0.5); rd = sz * 2.1 * OutCubic(ring);
	head = cy - sz * 0.75 * OutCubic(Clamp01((m - 0.1) / 0.32)); tail = cy - sz * 0.75 * InCubic(Clamp01((m - 0.16) / 0.32));
	jet = Clamp01((m - 0.1) / 0.03) * (1 - Clamp01((m - 0.352) / 0.128));
	if (m > 1.1) return;
	ui_add = 1;
	if (pt > 0) PicC(cx, cy, sz * 0.083, sz * 0.083, "glow-white", C_WHITE, pt);
	if (burst > 0) {
		PicC(cx, cy, sz * 1.15, sz * 1.05, "glow-white", '1 0.945 0.816', min(1, burst * 1.2));
		PicC(cx, cy, sz * 0.55, sz * 0.5, "glow-white", C_WHITE, burst);
		PicC(cx, cy, sz * 1.9, sz * 1.3, "fuse-flare", '1 0.851 0.627', burst * 0.95);
	}
	if (ring > 0 && ring < 1) PicC(cx, cy, rd, rd, "ring-soft", '1 0.878 0.69', (1 - ring) * (1 - ring) * 0.7);
	if (tail - head > 2) {
		PicT(V2(cx - sz * 0.042 * (1 + burst), head), V2(sz * 0.083 * (1 + burst), tail - head), "light-band", '1 0.812 0.502', min(1, jet * 0.8));
		PicT(V2(cx - sz * 0.008, head), V2(sz * 0.017, tail - head), "light-band", C_WHITE, jet);
	}
	for (i = 0; i < 46; i++) {
		born = 0.1 + 0.08 * Hash(i * 3); life = 0.45 + 0.35 * Hash(i * 5); u = (m - born) / life;
		if (u <= 0 || u >= 1) continue;
		vx = (Hash(i * 7) - 0.5) * sz * 0.62; vy = 0 - sz * (0.7 + Hash(i * 11)); tt = u * life;
		d = (4 + 8 * Hash(i * 13)) * sz / 1080;
		PicC(cx + vx * tt, cy + vy * tt + 0.8 * sz * tt * tt, d, d * 3, "glow-white", u < 0.3 ? C_WHITE : '1 0.753 0.439', (1 - u) * 0.95);
	}
	ui_add = 0;
};

string(string map) Shot = { return strcat("mapshot/", map); };
float(string map) HasShot = { return strstrofs(" aerowalk anwalked aztek bravado cmt3 cmt4 defer dm2 dm2dmm4 dm3 dm3hill dm3ra dm4 dm6 dmm4_3 dmm4_6 e1m2 end2 hammerv3 obsidian outpost phantombase povdmm4b q30_citadel qobblestone qube rocka schloss schlossdmm4 skull steam stroggopolis stronghold ztndm3 ", strcat(" ", map, " ")) >= 0; };
void(vector p, vector z, string map, float r) MapShot = { CoverPic(p, z, HasShot(map) ? Shot(map) : "mapshot/_none", 16 / 9, r); };

// a mode's living art on a tile (qwl_match_modes.c): t its moment, idle still and grey; k its size
string(float m, float what) ArtPic = {
	if (m == 0) { if (what == 0) return "play/warrior-leap"; if (what == 1) return "play/warrior-punch"; if (what == 2) return "play/warrior-punch-mask"; return "play/warrior-punch-mono"; }
	if (m == 1) { if (what == 0) return "play/warrior-stand"; if (what == 1) return "play/warrior-aim"; if (what == 2) return "play/warrior-aim-mask"; return "play/warrior-aim-mono"; }
	if (m == 2) { if (what == 0) return "play/buddies-back"; if (what == 1) return "play/buddies-front"; if (what == 2) return "play/buddies-front-mask"; return "play/buddies-front-mono"; }
	if (what == 0) return "play/squad-line"; if (what == 1) return "play/squad-salute"; if (what == 2) return "play/squad-salute-mask"; return "play/squad-salute-mono";
};
void(float m, vector cp, vector cz, vector p, vector z, float t, float idle, float k) ModeArt = {
	local float asp, atx, fk, fy, fromx, fromy, k0, k1, ty, drop, cut, glide, swap, h, w, x, y, hh, f, i, sc, down, flash, o;
	if (m == 0)      { asp = 2 / 3; atx = 0.62; fk = 1.3;  fy = 0;    fromx = 0.6; fromy = 0.6; k0 = 0.85; k1 = 1.10; ty = 0.3;  drop = 0.3; cut = 0; }
	else if (m == 1) { asp = 2 / 3; atx = 0.62; fk = 1.15; fy = 0.22; fromx = 1.6; fromy = 0;   k0 = 1;    k1 = 1.18; ty = 0.2;  drop = 0.2; cut = 0; }
	else if (m == 2) { asp = 2 / 3; atx = 0.62; fk = 1;    fy = 0.08; fromx = 0;   fromy = 0.9; k0 = 1;    k1 = 1.18; ty = 0.2;  drop = 0.2; cut = 0; }
	else             { asp = 4 / 3; atx = 0.52; fk = 1.15; fy = 0.15; fromx = 0;   fromy = 0.9; k0 = 1.35; k1 = 1.35; ty = 0.55; drop = 0;   cut = 1; }
	h = z_y * 1.9 * k; w = h * asp; x = p_x + z_x * atx - w / 2; y = p_y - h * 0.06;
	if (idle) t = 99;
	glide = InOutCubic(Clamp01(t / 0.34));
	swap = cut ? (t >= 0.44 ? 1 : 0) : Arrive(t, 0.44, 0.28);
	if (!idle) {
		hh = z_y * (1 + 92 / 208);
		RoundPic(cp, cz, V2(p_x, p_y + z_y - hh * OutCubic(Clamp01(t / 0.3))), V2(z_x, hh), "play/paint-rise", ModeRGB(m), RAD);
		f = Arrive(t, 0.44, 0.22) * 13; i = floor(f);
		if (f > 0) RoundPic(cp, cz, p, z, strcat("play/paint-white-", substring(ftos(100 + i), 1, 2)), C_WHITE, RAD);
		if (swap < 1) {
			o = PushA(Clamp01(t / 0.17) * (1 - swap));
			RoundPic(cp, cz, V2(x + w / 2 - w * fk / 2 + z_y * k * fromx * (1 - glide), y + z_y * k * (fy + fromy * (1 - glide))), V2(w * fk, h * fk), ArtPic(m, 0), C_WHITE, RAD);
			PopA(o);
		}
	}
	if (swap > 0) {
		sc = k0 + (k1 - k0) * swap; down = z_y * k * (ty - drop * (1 - swap));
		p = V2(x + w / 2 - w * sc / 2, y + h / 2 + down - h * sc / 2); z = V2(w * sc, h * sc);
		o = PushA(swap);
		RoundPic(cp, cz, p, z, ArtPic(m, idle ? 3 : 1), idle ? C_IDLE : C_WHITE, RAD);
		PopA(o);
		flash = 1 - Clamp01((t - 0.44) / 0.42);
		if (flash > 0) { o = PushA(flash * flash); RoundPic(cp, cz, p, z, ArtPic(m, 2), C_IMPACT, RAD); PopA(o); }
	}
};

// tiers, by points
float(float elo) TierOf = { if (elo >= 1850) return 6; if (elo >= 1750) return 5; if (elo >= 1650) return 4; if (elo >= 1550) return 3; if (elo >= 1400) return 2; if (elo >= 1250) return 1; return 0; };
float(float t) TierMin = { if (t == 6) return 1850; if (t == 5) return 1750; if (t == 4) return 1650; if (t == 3) return 1550; if (t == 2) return 1400; if (t == 1) return 1250; return 0; };
string(float t) TierName = { if (t == 6) return "grandmaster"; if (t == 5) return "master"; if (t == 4) return "diamond"; if (t == 3) return "platinum"; if (t == 2) return "gold"; if (t == 1) return "silver"; return "bronze"; };
vector(float t) TierRGB = { if (t == 6) return C_GMASTER; if (t == 5) return C_MASTER; if (t == 4) return C_DIAMOND; if (t == 3) return C_PLAT; if (t == 2) return C_TGOLD; if (t == 1) return C_SILVER; return C_BRONZE; };
void(float cx, float cy, float d, string n, float frames, float k, float a) AuraCell = {      // one of a sheet eight across
	k = Mod(k, frames); SubPic(V2(cx - d / 2, cy - d / 2), V2(d, d), n, V2(Mod(k, 8) / 8, floor(k / 8) / (frames / 8)), V2(1 / 8, 8 / frames), C_WHITE, a);
};
float aura_up;      // the big sheet read: a moment after the badge is first seen
// aura: Diamond and up alive, the client's numbers. A halo breathing and a slow fan of rays behind it, a sheen sweeping it, a glint on its rim, sparks off it.
void(vector p, float sz, float t, float aura) TierBadge = {
	local string n; local float cx, cy, q, i, u, k, a, r;
	n = TierName(t); cx = p_x + sz / 2; cy = p_y + sz / 2; q = t - 4; aura = (aura && q >= 0);
	if (aura) {
		if (!aura_up) aura_up = ui_t; ui_add = 1;
		PicC(cx, cy, sz * 1.7, sz * 1.7, strcat("aura-halo-", n), C_WHITE, (0.18 + 0.03 * q) * 1.6 * (0.75 + 0.25 * sin(ui_t * 1.6)));
		if (ui_t - aura_up > 0.5) { u = ui_t * 9; k = floor(u); a = (0.055 + 0.015 * q) * 3.2; AuraCell(cx, cy, sz * 1.65, strcat("aura-rays-", n), 72, k, a * (1 - u + k)); AuraCell(cx, cy, sz * 1.65, strcat("aura-rays-", n), 72, k + 1, a * (u - k)); }
		ui_add = 0;
	}
	Pic(p, V2(sz, sz), strcat("tier-", n), 1); if (!aura) return; ui_add = 1;
	u = q == 2 ? 3.5 : q ? 4 : 4.4; k = floor((Mod(ui_t, u) - 0.4) * 24); if (k >= 0 && k < 16) AuraCell(cx, cy, sz, strcat("aura-sheen-", n), 16, k, (0.62 + 0.08 * q) * 0.45);
	u = q == 2 ? 2.2 : q ? 2.6 : 3; k = Mod(ui_t, u) / 0.45; if (k < 1) { a = Hash(floor(ui_t / u)) * PI2; r = sz * 0.55 * sin(k * PI2 / 2); PicC(cx + cos(a) * sz * 0.4, cy + sin(a) * sz * 0.4, r, r, "glint", C_WHITE, 0.95); }
	for (i = 0; i < 7 + q * 1.5 - 0.5 * (q == 1); i++) {
		u = ui_t / (2.2 + 1.2 * Hash(i * 7 + 1)) + Hash(i * 13 + 5); u -= floor(u); a = Hash(i * 31 + 3) * PI2; r = sz * (0.28 + 0.55 * u); k = sz * (0.11 - 0.05 * u);
		PicC(cx + cos(a) * r, cy + sin(a) * r * 0.6 - u * sz * 0.7, k, k, strcat("mote-", n), C_WHITE, 0.6 * sin(u * PI2 / 2));
	}
	ui_add = 0;
};
