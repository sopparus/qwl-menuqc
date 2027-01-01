// VICTORY, DEFEAT, "<NAME> WINS": born of a burst of light along the screen's middle. After match/qwl_match_victory.c, its numbers its own.

float(float x) Ex = { return pow(2.718282, x); };
void(float won, float cy, float b, vector c) StSparks = {      // flung out along the line both ways; a win's lift, a loss's sag
	local float i, born, tt, u, dir, v0, dist, sp, x, y, len, a, h; local vector sc;
	for (i = 0; i < 170; i++) {
		born = 0.1 + 0.12 * Hash(i * 3); tt = b - born; u = tt / (1.1 * (0.45 + 0.55 * Hash(i * 5))); if (u <= 0 || u >= 1) continue;
		dir = Mod(i, 2) ? 1 : -1; sc = Mix(c, C_WHITE, max(0, 1 - u * 2.5)); v0 = CW * 1.5 * (0.25 + 0.75 * Hash(i * 7)) * (won ? 1 : 0.6); h = Ex(-2.6 * tt); dist = v0 / 2.6 * (1 - h); sp = v0 * h;
		x = CW / 2 + dir * (CW * 0.02 * Hash(i * 11) + dist); a = 0.45 * (Hash(i * 17) * 2 - 1) * Hash(i * 23); y = cy + (Hash(i * 13) - 0.5) * CH * 0.03 + dist * sin(a) / cos(a) + (won ? -CH * 0.06 * tt : CH * 0.22 * tt * tt);
		len = 8 + sp * 0.08; a = min(1, 1.6 * (1 - u) * (1 - u)) * (u < 0.06 ? u / 0.06 : 1);
		PicC(x - dir * len * 0.4, y, len * 1.3, 18, "glow-white", c, a * 0.35); PicC(x - dir * len * 0.4, y, len, 6 + 3 * Hash(i * 19), "glow-white", sc, a); PicC(x, y, 9, 7, "glow-white", C_WHITE, a * (1 - u));
	}
};
void(float won, float cy, float b, vector c) StLight = {
	local float cx, grow, pt, fl, rk, rd, bk, beam, bh, bloom, sk, i, off, len; local vector flash;
	cx = CW / 2; grow = OutCubic(Clamp01(b / 0.12)); pt = grow * (1 - Clamp01((b - 0.14) / 0.06));
	fl = b < 0.1 ? 0 : b < 0.16 ? OutCubic((b - 0.1) / 0.06) : 1 - InOutCubic(Clamp01((b - 0.16) / 0.29)); rk = Clamp01((b - 0.1) / 0.6); rd = CW * 1.7 * OutCubic(rk);
	bk = Clamp01((b - 0.1) / 2.2); beam = b > 0.1 ? 1 - bk * bk * bk : 0; bh = CH * 0.2 * pow(1 - bk, 4) + 4; bloom = Clamp01((b - 0.1) / 0.08) * (1 - InOutCubic(Clamp01((b - 0.16) / 0.6))); sk = Clamp01((b - 0.1) / 0.6); flash = Mix(c, C_WHITE, won ? 0.75 : 0.3);
	ui_add = 1;
	if (pt > 0) PicC(cx, cy, CH * (0.04 + 0.16 * grow), CH * (0.03 + 0.09 * grow), "glow-white", Mix(c, C_WHITE, 0.4), pt);
	if (fl > 0) { PicC(cx, cy, CW * 4, CH * 0.36, "glow-white", flash, fl); PicC(cx, cy, CW * 4, CH * 0.216, "glow-white", flash, fl); PicC(cx, cy, CW * 1.2, CH * 0.5, "glow-white", C_WHITE, fl * (won ? 1 : 0.5)); }
	if (bloom > 0) { PicC(cx, cy, CW * 1.1, CH * 0.55, "glow-white", c, bloom * 0.9); PicC(cx, cy, CW * 0.6, CH * 0.3, "glow-white", c, bloom * 0.7); }
	if (rk > 0 && rk < 1) PicC(cx, cy, rd, rd * 0.55, "ring-soft", flash, (1 - rk) * (1 - rk));
	for (i = 0; sk > 0 && sk < 1 && i < 7; i++) { off = (Hash(i * 13) - 0.5) * CH * 0.34 * (1 - 0.5 * sk); len = CW * (0.5 + 0.9 * Hash(i * 29)); PicC(CW * Hash(i * 41), cy + off, len, 3 + 7 * Hash(i * 53), "glow-white", Mod(i, 2) ? C_WHITE : flash, (1 - sk) * (1 - sk)); }
	if (beam > 0) { PicC(cx, cy, CW * 2.2, bh * 2.6, "glow-white", c, beam * 0.8); PicC(cx, cy, CW * 2, bh * 0.5 + 3, "glow-white", won ? C_WHITE : flash, beam); PicC(cx, cy, CW * 3, 3, "glow-white", won ? C_WHITE : flash, beam); }
	StSparks(won, cy, b, c); ui_add = 0;
};
void(float cy, float px, vector c, string lead, string word) StWord = {      // the lead (a name) white
	local float x, w; tf = F_DISP; ttr = 0.04; w = TextW(strcat(lead, word), px); x = (CW - w) / 2;
	if (lead != "") { TextAt(V2(x, cy - CapH(px) / 2), lead, px, C_WHITE); tf = F_DISP; ttr = 0.04; x += TextW(lead, px); }
	tf = F_DISP; ttr = 0.04; TextAt(V2(x, cy - CapH(px) / 2), word, px, c);
};
void(float won, string lead, string word, vector c, float b) Sting = {      // b: seconds since its birth
	local float cy, giant, w, hot, ek, o, k; cy = CH / 2; if (b <= 0) return;
	StLight(won, cy, b, c);
	giant = Clamp01((b - 0.1) / 0.05) * (1 - Clamp01((b - 0.28) / 0.17)); w = Clamp01((b - 0.42) / 0.08); hot = 1 - InOutCubic(Clamp01((b - 0.42) / 0.6)); ek = Clamp01((b - 0.42) / 0.9); if (giant <= 0 && w <= 0) return;
	tf = F_DISP; ttr = 0.04; k = min(1, (CW - 96) / max(1, TextW(strcat(lead, word), 197.2)));
	if (giant > 0) { o = PushA(giant); StWord(cy, 280 * k, Mix(c, C_WHITE, won ? 0.7 : 0.15), "", strcat(lead, word)); PopA(o); }
	if (w <= 0) return;
	ui_add = 1; PicC(CW / 2, cy, 952, 299, "glow-white", c, w * (0.16 + 0.05 * sin(ui_t * 2.2))); ui_add = 0;
	if (ek < 1) {
		o = PushA(0.3 * w * (1 - Clamp01(ek / 0.55))); StWord(cy, 197.2 * k, C_FG2, "", strcat(lead, word)); PopA(o);
		o = PushA(0.3 * w * Clamp01(ek / 0.15) * (1 - Clamp01((ek - 0.25) / 0.75))); StWord(cy, 163.2 * k, C_FG2, "", strcat(lead, word)); PopA(o);
	}
	o = PushA(w); StWord(cy, 136 * k, Mix(c, C_WHITE, hot), lead, word); PopA(o);
};
