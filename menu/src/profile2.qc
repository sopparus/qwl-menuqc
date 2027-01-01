// --- STATISTICS

const float SG = 20.52;                // the grid's gap
float  pf_all;                         // every season, not the one OVERVIEW and this share
string ps_items = "red-armor|yellow-armor|green-armor|mega-health|quad|pent|ring";
string ps_ikeys = "ra|ya|ga|mh|quad|pent|ring";
float(float x, float y, float w, string t, string hint, float o) StatHead = { local float a; a = PushA(o); SectionTitle(V2(x, y), V2(w, OVT), t, hint); PopA(a); return y + OVT + 12 * W; };
void(vector p, vector z, string v, string l, vector c, float px) StatTile = {
	local float t;
	Box(p, z, C_BOX); t = p_y + (z_y - (CapH(px) + 27 * W + CapH(9.5 * W))) / 2;
	THead(); TextIn(V2(p_x, t), V2(z_x, CapH(px)), v, px, CENTER, c); Hair(V2(p_x + 18 * W, t + CapH(px) + 14 * W), z_x - 36 * W, C_WHITE, 0.055); LabelC(p_x + z_x / 2, t + CapH(px) + 27 * W, l, 9.5 * W, 0.25, C_FG2);
};
vector(float i) ItemRGB = { return (i == 0 || i == 5) ? '1 0.180 0.263' : i == 1 ? '0.961 0.773 0.259' : i == 2 ? C_WIN : i == 3 ? C_WHITE : i == 4 ? '0.290 0.639 1' : '0.902 0.706 0.302'; };
void(float x, float y, float w, float h, float wins, float losses) StatWinRate = {
	local float g, wr, cx, cy, u, by, e, o, bw, fy, bar, vw;
	local string s;
	g = wins + losses; wr = g ? floor(100 * wins / g + 0.5) : -1; e = PartIn(1, 0, 0.7); o = PushA(e); by = StatHead(x, y, w, "WIN RATE", "", 1) + 12 * W * (1 - e); u = OutQuint(PartIn(2, 0, 1.1));
	Box(V2(x, by), V2(w, h), C_BOX); cx = x + w / 2; cy = by + 20 * W + 72.5 * W; PicC(cx, cy, 186 * W, 186 * W, "glow-white", C_ACCENT, 0.12); Ring(cx, cy, 145 * W, max(0, wr) * u, 1, 1);
	s = wr >= 0 ? ftos(floor(wr * u + 0.5)) : "-"; THead(); vw = TextW(s, 36 * W); g = wr >= 0 ? TextW("%", 18 * W) : 0; TextAt(V2(cx - (vw + g) / 2, cy - CapH(36 * W) / 2), s, 36 * W, C_WHITE);
	if (wr >= 0) TextAt(V2(cx - (vw + g) / 2 + vw + 2 * W, cy + CapH(36 * W) / 2 - CapH(18 * W)), "%", 18 * W, C_ACCENT);
	x += 20 * W; bw = w - 40 * W; fy = by + h - 84 * W; bar = fy + CapH(26 * W) + 22 * W; g = CapH(26 * W) - CapH(9 * W);
	THead(); s = ftos(wins); TextAt(V2(x, fy), s, 26 * W, C_WIN); Label(V2(x + HeadW(s, 26 * W) + 8 * W, fy + g), "WINS", 9 * W, 0.25, C_DIM);
	THead(); s = ftos(losses); vw = TextW(s, 26 * W); TextAt(V2(x + bw - vw, fy), s, 26 * W, C_LOSS); LabelR(x + bw - vw - 8 * W, fy + g, "LOSSES", 9 * W, 0.25, C_DIM);
	Nine(V2(x, bar), V2(bw, 8 * W), 4 * W, "rr-white", C_LOSS, 1); if (wins) Nine(V2(x, bar), V2(max(8 * W, bw * wins / (wins + losses) * u), 8 * W), 4 * W, "rr-white", C_WIN, 1);
	LabelC(cx, bar + 20 * W, strcat(ftos(wins + losses), " GAMES"), 9 * W, 0.25, C_DIM); PopA(o);
};
void(float x, float y, float w, float h, float d) StatQwlr = {
	local float r, n, i, g, m, sum, e, o, by, cx;
	r = -1; sum = 0; n = 0;
	for (i = 0; i < PM; i++) { if (Opt("smode") && i != Opt("smode") - 1) continue; m = J(J(d, "modes"), ModeId(i)); g = JF(m, "wins") + JF(m, "losses"); if (Nil(J(m, "qwlr")) || !g) continue; sum += JF(m, "qwlr") * g; n += g; }
	if (n) r = sum / n;
	e = PartIn(1, 0.05, 0.7); o = PushA(e); by = StatHead(x, y, w, "QWLR", "", 1) + 12 * W * (1 - e); cx = x + w / 2; Box(V2(x, by), V2(w, h), C_BOX);
	PicC(cx, by + h * 0.34, 150 * W, 130 * W, "glow-white", r >= 0 ? QwlrRGB(r) : C_FAINT, 0.14); PicC(cx, by + h * 0.34, 64 * W, 64 * W, r >= 0 ? "icon-qwlr" : "icon-qwlr-mono", C_WHITE, r >= 0 ? 1 : 0.35);
	THead(); by = by + h * 0.6; TextIn(V2(x, by), V2(w, CapH(36 * W)), r >= 0 ? Fixed(r, 2) : "-", 36 * W, CENTER, r >= 0 ? QwlrRGB(r) : C_FAINT); by += CapH(36 * W) + 14 * W;
	LabelC(cx, by, "AVERAGE QWLR", 9.5 * W, 0.25, C_FG2); tf = F_BODY; ttr = 0.02; TextIn(V2(x, by + CapH(9.5 * W) + 10 * W), V2(w, CapH(12 * W)), r >= 0 ? QwlrTier(r) : "No rated matches yet", 12 * W, CENTER, C_DIM); PopA(o);
};
float(float c, float i, float k) TableRow = {      // the three tables' lines; k: 0 how many, 1 draws nothing here
	return 0;
};
float cb_n; string cb_l[10], cb_v[10];
void(string l, float v) Combat = { cb_l[cb_n] = l; cb_v[cb_n] = Thousands(v); cb_n++; };
float(float x, float y, float w) StatsTab = {
	local float s, d, c, cd, y0, season, all, type, mode, c1, cq, c3, c2, rh, by, i, j, k, n, e, o, o2, tw, th, wins, losses, a, v, g, xx, yy, bw, r, ms, acc;
	local string key, t, f;
	y0 = y; y += 68 * W; all = pf_all; season = all ? 0 : SeasonPicked("pseason", 0);
	mode = Opt("smode"); type = Opt("stype_set") ? Opt("stype") : 1; s = PfStats(season); d = D(s);
	t = type == 0 ? "all" : type == 1 ? "solo" : type == 2 ? "qp" : "tourney";
	c = Get(UserPath(strcat("/career?mode=", mode ? ModeId(mode - 1) : "overall", "&type=", strcat(t, all ? "&season_id=0" : season ? strcat("&season_id=", ftos(season)) : ""))), 60); cd = D(c);
	if (!d) { Fetching(V2(x, y), V2(w, FETCH), s, "THE SEASON"); y += FETCH; }
	else if (!cd) { Fetching(V2(x, y), V2(w, FETCH), c, "STATS"); y += FETCH; }
	else if (!JF(cd, "matches")) {
		o = PushA(PartIn(1, 0, 0.6)); Box(V2(x, y), V2(w, 150 * W), C_BOX); LabelC(x + w / 2, y + 52 * W, strcat("NO ", type > 1 ? strcat(type == 2 ? "QUICK PLAY" : "TOURNAMENT", " ") : "", strcat(mode ? ModeLabel(mode - 1) : "OVERALL", " MATCHES ", season ? "THAT SEASON" : "YET")), 13 * W, 0.2, C_FG2);
		BodyC(x + w / 2, y + 80 * W, strcat("Stats appear here once ", pf_who, strcat(" plays ", type == 2 ? "Quick Play" : "these", " games.")), 12 * W, C_DIM); PopA(o); y += 150 * W;
	}
	else {
		wins = 0; losses = 0; a = J(cd, "maps");
		if (type == 1 && !all) for (i = 0; i < PM; i++) { if (mode && i != mode - 1) continue; j = J(J(d, "modes"), ModeId(i)); wins += JF(j, "wins"); losses += JF(j, "losses"); }
		else for (i = 0; i < JLen(a); i++) { wins += JF(JAt(a, i), "wins"); losses += JF(JAt(a, i), "losses"); }
		c1 = w * 0.17; cq = w * 0.13; c3 = (w - c1 - cq - 3 * SG) * 0.48; c2 = w - c1 - cq - c3 - 3 * SG; rh = 252 * W;
		StatWinRate(x, y, c1, rh, wins, losses); StatQwlr(x + c1 + SG, y, cq, rh, d);
		xx = x + c1 + cq + 2 * SG; by = StatHead(xx, y, c2, "CAREER", strcat(ftos(JF(cd, "matches")), " MATCHES  -  ", ftos(JF(cd, "maps_played")), " MAPS"), PartIn(2, 0, 0.7)); tw = (c2 - 20 * W) / 3; th = (rh - 10 * W) / 2;
		for (i = 0; i < 6; i++) {
			e = PartIn(3 + i, 0.04, 0.5); o = PushA(e);
			f = i == 0 ? strcat(ftos(JF(cd, "efficiency")), "%") : i == 1 ? Fixed(JF(cd, "kd"), 2) : i == 2 ? Fixed(JF(cd, "avg_frags"), 1) : i == 3 ? ftos(JF(cd, "matches")) : i == 4 ? (JF(cd, "best_spree") ? ftos(JF(cd, "best_spree")) : "-") : JF(cd, "best_quad_run") ? ftos(JF(cd, "best_quad_run")) : "-";
			StatTile(V2(xx + Mod(i, 3) * (tw + 10 * W), by + floor(i / 3) * (th + 10 * W) + 8 * W * (1 - e)), V2(tw, th), f, Part("EFFICIENCY|K / D|AVG FRAGS|MATCHES|FRAGSTREAK|QUAD SPREE", i), i ? C_WHITE : C_WIN, 34 * W); PopA(o);
		}
		xx = x + w - c3; e = PartIn(4, 0, 0.6); o = PushA(e); by = StatHead(xx, y, c3, "POINTS OVER THE SEASON", "", 1); yy = by + 12 * W * (1 - e);
		if (type > 1 || !mode) {
			Box(V2(xx, yy), V2(c3, rh), C_BOX); LabelC(xx + c3 / 2, yy + rh / 2 - 18 * W, type > 1 ? strcat(type == 2 ? "QUICK PLAY" : "TOURNAMENT", " MOVES NO POINTS") : "POINTS ARE KEPT PER MODE", 10 * W, 0.25, C_FG2);
			BodyC(xx + c3 / 2, yy + rh / 2 + 6 * W, type > 1 ? "Pick a ladder to see its points over the season." : "Pick a mode to see its points over the season.", 12 * W, C_DIM);
		}
		else { ms = PfSeason(season); PointsOf(J(D(ms), "items"), ModeId(mode - 1)); PointsMoved(xx + c3, y + (OVT - CapH(17 * W)) / 2); PointsChart(V2(xx, yy), V2(c3, rh), ms, ModeId(mode - 1), season ? "x" : "", OutCubic(PartIn(1, 0.55, 1.1))); }
		PopA(o); y = by + rh + SG + 8 * W;
		if (JF(cd, "mvp_eligible") > 0) {
			by = StatHead(x, y, w, "MATCH AWARDS", strcat(ftos(JF(cd, "mvp_eligible")), " TEAM SERIES"), PartIn(5, 0, 0.6)); tw = (w - 2 * SG) / 3; th = 124 * W;
			for (i = 0; i < 3; i++) {
				e = PartIn(6 + i, 0.05, 0.5); o = PushA(e); xx = x + i * (tw + SG); yy = by + 8 * W * (1 - e); g = min(84 * W, th - 28 * W); Box(V2(xx, yy), V2(tw, th), C_BOX);
				a = xx + 26 * W + g / 2; v = yy + th / 2; PicC(a, v, g * 2.2, g * 2.2, "glow-white", i ? C_ACCENT : C_GOLD, 0.16); PicC(a, v, g, g, "hex-badge", C_NIGHT, 1); PicC(a, v, g, g, "hex-badge", i ? C_ACCENT : C_GOLD, 0.14); PicC(a, v, g, g, "hex-badge-rim", i ? C_ACCENT : C_GOLD, 0.9);
				PicC(a, v, g * 0.58, g * 0.58, Part("icon-award-trophy|icon-award-medal|icon-award-laurel", i), i ? C_ACCENT : C_GOLD, 1); a = xx + 52 * W + g; v = yy + (th - (CapH(32 * W) + 31 * W + CapH(9.5 * W))) / 2;
				THead(); TextAt(V2(a, v), i == 0 ? ftos(JF(cd, "match_mvps")) : i == 1 ? ftos(JF(cd, "map_mvps")) : strcat(ftos(floor(100 * JF(cd, "match_mvps") / JF(cd, "mvp_eligible") + 0.5)), "%"), 32 * W, i ? C_WHITE : C_GOLD);
				Hair(V2(a, v + CapH(32 * W) + 16 * W), xx + tw - 26 * W - a, C_WHITE, 0.055); Label(V2(a, v + CapH(32 * W) + 31 * W), Part("MATCH MVP|MAP MVPS|MVP RATE", i), 9.5 * W, 0.25, C_FG2); PopA(o);
			}
			y = by + th + SG + 8 * W;
		}
		// what they hold on to
		rh = 170 * W; a = w - c3 - SG; by = StatHead(x, y, a, "ITEM CONTROL", "AVG PER MAP  -  TOTAL", PartIn(5, 0, 0.6)); tw = (a - 60 * W) / 7;
		for (i = 0; i < 7; i++) {
			key = Part(ps_ikeys, i); n = JF(J(cd, "items"), key); e = PartIn(6 + i, 0.04, 0.5); o = PushA(e * (n ? 1 : 0.45)); xx = x + i * (tw + 10 * W); Box(V2(xx, by), V2(tw, rh), C_BOX);
			o2 = PushA(0.3); RoundPic(V2(xx + 1, by + 1), V2(tw - 2, rh - 2), V2(xx, by), V2(tw, rh * 0.85), "ramp-down", i == 3 ? '1 1 0.999' : ItemRGB(i), RAD - 1); PopA(o2);      // (tinted white, not left alone)
			PicC(xx + tw / 2, by + 72 * W, 88 * W, 64 * W, "glow-white", ItemRGB(i), 0.35 * e); th = 57.6 * W; g = th * stof(Part("1.34|1.34|1.333|1.02|0.719|0.953|0.961", i)); Pic(V2(xx + tw / 2 - g / 2, by + 82 * W - th + 6 * W * (1 - e)), V2(g, th), strcat("items/", Part(ps_items, i)), 1);
			v = J(J(cd, "items_avg"), key); THead(); TextIn(V2(xx, by + 108 * W), V2(tw, CapH(24 * W)), Nil(v) ? "-" : Fixed(json_get_float(v), 1), 24 * W, CENTER, C_WHITE); LabelC(xx + tw / 2, by + 119 * W + CapH(24 * W), strcat(Thousands(n), " TOTAL"), 9 * W, 0.2, C_DIM); PopA(o);
		}
		xx = x + w - c3; by = StatHead(xx, y, c3, "WEAPON CONTROL", "AVG PER MAP", PartIn(7, 0, 0.6)); th = (rh - 10 * W) / 2; tw = (c3 - 104 * W) / 4;
		for (i = 0; i < 2; i++) {
			key = i ? "lg" : "rl"; yy = by + i * (th + 10 * W); o = PushA(PartIn(8 + i, 0.05, 0.5)); Box(V2(xx, yy), V2(c3, th), C_BOX); PanelLeft(V2(xx, yy), V2(c3, th), 96 * W, C_S3); g = 30 * W * (i ? 1.803 : 1.984); Pic(V2(xx + 48 * W - g / 2, yy + th / 2 - 20 * W), V2(g, 30 * W), strcat("items/", key), 1); LabelC(xx + 48 * W, yy + th / 2 + 14 * W, key, 9 * W, 0.3, C_FG2);
			for (j = 0; j < 4; j++) {
				t = Part("taken|dropped|enemy_kills|xfer", j); n = JF(J(J(cd, "control"), key), t); v = J(J(J(cd, "control_avg"), key), t); o2 = PushA(n ? 1 : 0.4); a = xx + 100 * W + j * tw; g = yy + (th - CapH(20 * W) - 10 * W - CapH(8 * W)) / 2;
				THead(); TextIn(V2(a, g), V2(tw, CapH(20 * W)), Nil(v) ? "-" : Fixed(json_get_float(v), 1), 20 * W, CENTER, C_WHITE); LabelC(a + tw / 2, g + CapH(20 * W) + 10 * W, Part("TAKEN|DROPPED|KILLS|PASSED", j), 8 * W, 0.15, C_DIM); PopA(o2);
			}
			PopA(o);
		}
		y = by + rh + SG + 8 * W;
		// the tables: totals, accuracy, the maps
		cb_n = 0; Combat("KILLS", JF(cd, "kills")); Combat("SPAWN FRAGS", JF(cd, "spawn_frags")); Combat("SUICIDES", JF(cd, "suicides")); if (JF(cd, "teamkills") > 0) Combat("TEAMKILLS", JF(cd, "teamkills"));
		Combat("DAMAGE GIVEN", JF(cd, "dmg_given")); Combat("DAMAGE TAKEN", JF(cd, "dmg_taken")); Combat("DAMAGE / DEATH", JF(cd, "avg_taken_to_die")); if (JF(cd, "dmg_team") > 0) Combat("TEAM DAMAGE", JF(cd, "dmg_team")); if (JF(cd, "dmg_self") > 0) Combat("SELF DAMAGE", JF(cd, "dmg_self"));
		tw = (w - 2 * SG) / 3; e = PartIn(9, 0, 0.6); a = J(cd, "maps"); n = max(max(cb_n, 8), JLen(a)); by = StatHead(x, y, tw, "COMBAT", "TOTALS", e); StatHead(x + tw + SG, y, tw, "WEAPON ACCURACY", "", e); if (JLen(a)) StatHead(x + 2 * (tw + SG), y, tw, "WIN RATE PER MAP", "", e);
		for (i = 0; i < n; i++) {
			yy = by + i * 40 * W; rh = 36 * W; o = PushA(PartIn(10 + min(i, 10), 0.03, 0.5));
			if (i < cb_n) { Box(V2(x, yy), V2(tw, rh), C_BOX); LabelIn(V2(x + 16 * W, yy), V2(tw, rh), cb_l[i], 10 * W, 0.2, LEFT, C_FG2); THead(); TextIn(V2(x, yy), V2(tw - 16 * W, rh), cb_v[i], 15 * W, RIGHT, C_WHITE); }
			if (i < 8) {
				key = Part("axe|sg|ssg|ng|sng|gl|rl|lg", i); r = J(J(cd, "weapons"), key); acc = Nil(J(r, "accuracy")) ? -1 : JF(r, "accuracy"); o2 = PushA((acc < 0 && !JF(r, "kills")) ? 0.4 : 1); xx = x + tw + SG; bw = tw - 214 * W; Box(V2(xx, yy), V2(tw, rh), C_BOX);
				LabelIn(V2(xx + 16 * W, yy), V2(tw, rh), key, 10 * W, 0.2, LEFT, C_FG2); Nine(V2(xx + 64 * W, yy + 15 * W), V2(bw, 6 * W), 3 * W, "rr-white", C_NIGHT, 1); if (acc > 0) Nine(V2(xx + 64 * W, yy + 15 * W), V2(max(6 * W, bw * acc / 100 * OutQuint(PartIn(11 + i, 0.04, 0.9))), 6 * W), 3 * W, "rr-white", C_ACCENT, 1);
				THead(); TextIn(V2(xx, yy), V2(tw - 80 * W, rh), acc >= 0 ? strcat(ftos(acc), "%") : "-", 15 * W, RIGHT, acc >= 0 ? C_WHITE : C_FAINT); BodyIn(V2(xx, yy), V2(tw - 16 * W, rh), Thousands(JF(r, "kills")), 11 * W, RIGHT, C_DIM); PopA(o2);
			}
			if (i < JLen(a)) {
				r = JAt(a, i); xx = x + 2 * (tw + SG); bw = tw - 294 * W; v = JF(r, "winrate"); Box(V2(xx, yy), V2(tw, rh), C_BOX); LabelFit(V2(xx + 16 * W, yy + (rh - CapH(10 * W)) / 2), JS(r, "map"), 10 * W, 0.2, 104 * W, C_FG2);
				Nine(V2(xx + 124 * W, yy + 15 * W), V2(bw, 6 * W), 3 * W, "rr-white", C_NIGHT, 1); Nine(V2(xx + 124 * W, yy + 15 * W), V2(max(6 * W, bw * max(2, v) / 100 * OutQuint(PartIn(11 + i, 0.03, 0.9))), 6 * W), 3 * W, "rr-white", v >= 50 ? C_WIN : C_LOSS, 1);
				THead(); TextIn(V2(xx, yy), V2(tw - 90 * W, rh), strcat(ftos(v), "%"), 15 * W, RIGHT, v >= 50 ? C_WIN : C_LOSS); BodyIn(V2(xx, yy), V2(tw - 16 * W, rh), strcat(ftos(JF(r, "wins")), "-", ftos(JF(r, "losses"))), 11 * W, RIGHT, C_DIM);
				if (JF(r, "streak") >= 3) PicT(V2(xx + tw - 76 * W, yy + rh / 2 - 7 * W), V2(14 * W, 14 * W), "icon-flame", C_HOT, 1);
			}
			PopA(o);
		}
		y = by + n * 40 * W;
	}
	o = PushA(ViewIn(0, 0, 0.5)); OptSet("sseason", pf_all ? 0 : 1 + Opt("pseason")); Dropdown("sseason", V2(x, y0), V2(200 * W, OVD), strcat("ALL TIME|", LadderSeasons()), Opt("sseason"), 0);
	Dropdown("smode", V2(x + 210 * W, y0), V2(280 * W, OVD), "OVERALL|1ON1|AIM|2ON2|4ON4|4ON4 X", mode, 0);
	Dropdown("stype", V2(x + 500 * W, y0), V2(240 * W, OVD), "ALL GAME TYPES|RANKED|QUICK PLAY|TOURNAMENTS", type, 0); PopA(o);
	return y;
};

// --- MASTERY

void(vector p, vector z, float f, float idx) MasteryCard = {
	local float cur, n, tier, i, goal, maxed, prev, next, pct, e, o, x, sx, by, bw, g, r, cx, cw, ly, th, b, t;
	local string key, s;
	local vector c, q;
	cur = JF(f, "current"); t = J(f, "tiers"); n = JLen(t); tier = 0; for (i = 0; i < n; i++) if (cur >= JF(JAt(t, i), "threshold")) tier = i + 1;
	maxed = tier >= n; goal = maxed ? n - 1 : tier; prev = tier ? JF(JAt(t, tier - 1), "threshold") : 0; next = JF(JAt(t, goal), "threshold"); pct = maxed ? 1 : Clamp01((cur - prev) / max(1, next - prev));
	c = tier ? RarityRGB(RarityOf(JS(JAt(t, tier - 1), "rarity"))) : '0.353 0.380 0.420'; e = ViewIn(1 + idx, 0.045, 0.6); o = PushA(e); p_y += 10 * W * (1 - e);
	Box(p, z, C_BOX); q = p + V2(16 * W, 16 * W); Card(q, V2(64 * W, 64 * W), C_NIGHT, 1); PicT(q + V2(0, 19.2 * W), V2(64 * W, 44.8 * W), "vwash", c, tier ? 0.35 : 0.12);
	key = JS(f, "id"); i = strstrofs(key, "-kills"); if (i >= 0) key = substring(key, 0, i);
	if (strstrofs("|axe|damage|frags|gl|lg|matches|ng|rl|sg|sng|ssg|wins|", strcat("|", key, "|")) >= 0) Pic(q, V2(64 * W, 64 * W), strcat("mastery/", key), 1); else { THead(); TextIn(q, V2(64 * W, 64 * W), strtoupper(substring(JS(f, "name"), 0, 1)), 16 * W, CENTER, c); }
	x = q_x + 78 * W; THead(); TextAt(V2(x, q_y + 12 * W), Fit(strtoupper(JS(f, "name")), 19 * W, z_x - (x - p_x) - 110 * W), 19 * W, C_WHITE); sx = x;
	if (tier) { s = RarityName(RarityOf(JS(JAt(t, tier - 1), "rarity"))); Label(V2(sx, q_y + 42 * W), s, 9.5 * W, 0.15, c); sx += LabelW(s, 9.5 * W, 0.15); Label(V2(sx, q_y + 42 * W), "  -  ", 9.5 * W, 0.15, C_DIM); sx += LabelW("  -  ", 9.5 * W, 0.15); }
	LabelFit(V2(sx, q_y + 42 * W), JS(f, "unit"), 9.5 * W, 0.15, p_x + z_x - 16 * W - sx, C_DIM); s = Thousands(cur); THead(); TextAt(V2(p_x + z_x - 16 * W - TextW(s, 28 * W), q_y + 10 * W), s, 28 * W, tier ? C_WHITE : C_FAINT);
	x = p_x + 16 * W; bw = z_x - 32 * W; by = p_y + 118 * W; g = OutQuint(ViewIn(2 + idx, 0.05, 1.1)); th = 7 * W;
	Label(V2(x, by - 17 * W), maxed ? "MASTERED" : strcat("TO ", RarityName(RarityOf(JS(JAt(t, goal), "rarity")))), 9.5 * W, 0.15, c); s = strcat(ftos(floor(pct * 100 + 0.5)), "%"); THead(); TextAt(V2(x + bw - TextW(s, 13 * W), by - 18 * W), s, 13 * W, c);
	Nine(V2(x, by), V2(bw, th), th / 2, "rr-bg", C_WHITE, 1);
	if (pct * g > 0.005) {
		r = max(th, bw * pct * g); PicT(V2(x - 6 * W, by - 8 * W), V2(r + 12 * W, 23 * W), "glow-line", c, 0.3); Nine(V2(x, by), V2(r, th), th / 2, "rr-white", c, 0.45); StripPic(V2(x + th / 2, by), V2(max(0, r - th), th), V2(x, by), V2(r, th), "ramp-x", c, 1);
		if (!maxed) { b = 0.5 + 0.5 * sin(ui_t * 1.9 + idx * 2.3); PicC(x + r - th / 2, by + th / 2, 40 * W, 24 * W, "glow-white", c, 0.35 + 0.35 * b); Nine(V2(x + r - th / 2 - 2.5 * W, by + th / 2 - 2.5 * W), V2(5 * W, 5 * W), 2.5 * W, "rr-white", C_WHITE, 0.55 + 0.45 * b); }
	}
	LabelR(x + bw, by + 14 * W, maxed ? "MAXED" : strcat(Thousands(next - cur), " TO GO"), 9 * W, 0.3, C_FG2);
	ly = p_y + z_y - 60 * W; cw = bw / max(1, n); Hair(V2(x, ly - 10 * W), bw, C_WHITE, 0.055);
	for (i = 0; i < n; i++) {
		cx = x + cw * (i + 0.5); r = RarityOf(JS(JAt(t, i), "rarity")); b = cur >= JF(JAt(t, i), "threshold"); g = (!b && i == tier); q = (b || g) ? RarityRGB(r) : '0.290 0.310 0.341';
		LabelC(cx, ly, RarityName(r), 8.5 * W, 0.06, q);
		if (b) PicC(cx, ly + 19 * W, 18 * W, 18 * W, "diamond", q, 1); else if (g) PicC(cx, ly + 19 * W, 18 * W, 18 * W, "diamond-ring", q, 0.6 + 0.4 * sin(ui_t * 3.9)); else PicC(cx, ly + 19 * W, 14 * W, 14 * W, "diamond-ring", '0.165 0.180 0.208', 1);
		BodyIn(V2(cx - cw / 2, ly + 34 * W), V2(cw, CapH(10.5 * W)), Kay(JF(JAt(t, i), "threshold")), 10.5 * W, CENTER, b ? q : g ? C_FG2 : '0.290 0.310 0.341');
	}
	PopA(o);
};
float(float x, float y, float w) MasteryTab = {
	local float s, a, n, i, j, g, k, cw, ch, tot, got, f, t;
	s = Get(UserPath("/achievements"), 60); a = J(D(s), "families"); if (!D(s)) { Fetching(V2(x, y), V2(w, FETCH), s, "MASTERY"); return y + FETCH; }
	n = JLen(a); cw = (w - 42 * W) / 4; ch = 218 * W; tot = 0; got = 0;
	for (i = 0; i < n; i++) { f = JAt(a, i); t = J(f, "tiers"); for (j = 0; j < JLen(t); j++) { tot++; got += JF(f, "current") >= JF(JAt(t, j), "threshold"); } }
	for (g = 0; g < 2; g++) {
		SectionTitle(V2(x, y), V2(w, OVT), g ? "ARSENAL" : "CAREER", g ? "WEAPON KILLS" : strcat(ftos(got), " / ", ftos(tot), " TIERS")); y += OVT + 12 * W; k = 0;
		for (i = 0; i < n; i++) { f = JAt(a, i); if ((strstrofs(JS(f, "id"), "-kills") >= 0) != g || !JLen(J(f, "tiers"))) continue; MasteryCard(V2(x + Mod(k, 4) * (cw + 14 * W), y + floor(k / 4) * (ch + 14 * W)), V2(cw, ch), f, k + g * 4); k++; }
		y += ceil(k / 4) * (ch + 14 * W) + 22 * W;
	}
	return y;
};

// --- ACHIEVEMENTS

string ach_art = "|apocalypse|armor-hoarder|arms-dealer|axe-murderer|axe-peppe|big-game-hunter|bulldozer|crusher|deadeye|discharge-quad|discharge-team-wipe|dominator|eternal|exterminator|first-blood|flawless-1on1|flawless-2on2|flawless-4on4|ghost|glutton|godlike|grandmaster|grave-robber|high-voltage|holy-shit|hot-streak|juggernaut|kamikaze|killing-spree|killstreak|lava-diver|ludicrous|marksman|master|nemesis|opening-statement|overwhelm|pent-all-4on4|pent-up|pineapple-express|quad-all-2on2|quad-all-4on4|quad-god|quad-runner|quad-telefrag|rampage|right-on-schedule|ring-all-4on4|rocket-arsenal|rocket-surgeon|sharpshooter|spawn-camper|speedfreak|stomping-grounds|telefrag|tournament-victor|traitor|triple-crown|unstoppable|untouchable|wicked-sick|wrecking-ball|yellow-fever|";
void(vector p, vector z, float a, float idx) FeatCard = {
	local float e, o, got, x, tw, mw, ic, d, ty, foot, block, f, dh, id, nw, r;
	local string s;
	local vector c, q;
	r = RarityOf(JS(a, "rarity")); c = RarityRGB(r); got = JF(a, "earned"); e = PartIn(2 + min(idx, 20), 0.03, 0.55); o = PushA(e); p_y += 8 * W * (1 - e);
	Box(p, z, C_BOX); if (got) WashLeft(p, z, c, 0.09, z_x * 0.7);
	s = JS(a, "achievement_id"); d = min(z_y * 0.78, 128 / ui_px); q = p + V2(z_y / 2, z_y / 2);
	if (strstrofs(ach_art, strcat("|", s, "|")) >= 0) { if (got) PicC(q_x, q_y, d * 1.7, d * 1.7, "glow-white", c, 0.3); PicC(q_x, q_y, d, d, strcat("ach/", s), C_WHITE, 1); } else PicC(q_x, q_y, z_y * 0.3, z_y * 0.3, got ? "icon-check" : "icon-lock", got ? c : C_DIM, 1);
	x = p_x + z_y + 18 * W; tw = p_x + z_x - x - 16 * W; ic = 11 * W; s = got ? "EARNED" : "LOCKED"; mw = LabelW(s, 9.5 * W, 0.2) + ic + 7 * W + (got ? 22 * W : 0); q = V2(x + tw - mw, p_y + 12 * W);
	if (got) { Nine(q, V2(mw, 22 * W), 11 * W, "rr-white", C_WINDEEP, 1); q_x += 10 * W; }
	PicT(q + V2(0, 5.5 * W), V2(ic, ic), got ? "icon-check" : "icon-lock", got ? C_WHITE : C_DIM, 1); LabelIn(q + V2(ic + 7 * W, 0), V2(mw, 22 * W), s, 9.5 * W, 0.2, LEFT, got ? C_WHITE : C_DIM);
	s = (JF(a, "desc_hidden") && !got) ? "" : JS(a, "desc"); dh = 0; if (s != "") dh = min(ParaH(s, 12 * W, tw, 17 * W), 51 * W);
	foot = got ? !Nil(J(a, "earned_at")) : JF(a, "target") > 1; block = CapH(15 * W) + (dh ? 14 * W + dh - 17 * W + CapH(12 * W) : 0); ty = p_y + (z_y - block - (foot ? 12 * W + CapH(9.5 * W) : 0)) / 2;
	THead(); TextAt(V2(x, ty), Fit(strtoupper(JS(a, "name")), 15 * W, tw - mw - 12 * W), 15 * W, C_WHITE); if (dh) { para_lines = 3; Para(V2(x, ty + CapH(15 * W) + 14 * W), s, 12 * W, tw, 17 * W, C_FG2); }
	ty += block + 12 * W;
	if (foot && got) {
		s = strcat("EARNED ", DDateY(On(a, "earned_at"))); Label(V2(x, ty), s, 9.5 * W, 0.15, C_DIM); f = JF(a, "evidence_match_id"); if (!f) f = JF(a, "match_id");
		if (f > 0) { id = Do(A_MATCH, "", f); x += LabelW(s, 9.5 * W, 0.15) + 10 * W; Label(V2(x, ty), "MATCH REPORT", 9.5 * W, 0.15, Hot(id) ? C_WHITE : c); f = LabelW("MATCH REPORT", 9.5 * W, 0.15); PicT(V2(x + f + 2, ty), V2(CapH(9.5 * W), CapH(9.5 * W)), "icon-chevron", Hot(id) ? C_WHITE : c, 1); Hit(id, V2(x - 6 * W, ty - 6 * W), V2(f + 20 * W, 18 * W)); }
	}
	else if (foot) { f = Clamp01(JF(a, "current") / JF(a, "target")); s = strcat(Thousands(JF(a, "current")), " / ", Thousands(JF(a, "target"))); nw = LabelW(s, 9.5 * W, 0.15); q = V2(x, ty + CapH(9.5 * W) / 2 - 2.5 * W); Nine(q, V2(tw - nw - 10 * W, 5 * W), 2.5 * W, "rr-white", C_GROOVE, 1); if (f) BarPart(q, V2(tw - nw - 10 * W, 5 * W), 2.5 * W, 0, max(f, 0.03), c, 1); Label(V2(x + tw - nw, ty), s, 9.5 * W, 0.15, C_DIM); }
	PopA(o);
};
float(float x, float y, float w) AchTab = {
	local float s, a, n, i, g, k, idx, lw, gx, gw, cw, ch, y0, id, o, ps, gy, r, tot, got, shown;
	local float all[6], had[6];
	s = Get(UserPath("/achievements"), 60); a = J(D(s), "items"); if (!D(s)) { Fetching(V2(x, y), V2(w, FETCH), s, "ACHIEVEMENTS"); return y + FETCH; }
	n = JLen(a); for (i = 0; i < 6; i++) { all[i] = 0; had[i] = 0; }
	for (i = 0; i < n; i++) { r = 1 + RarityOf(JS(JAt(a, i), "rarity")); g = JF(JAt(a, i), "earned") != 0; all[0] = all[0] + 1; all[r] = all[r] + 1; had[0] = had[0] + g; had[r] = had[r] + g; }
	y0 = y; lw = w * 0.2; o = PushA(ViewIn(0, 0, 0.6)); THead(); TextAt(V2(x, y + 8 * W), strcat(ftos(had[0]), " / ", ftos(all[0]), " EARNED"), 26 * W, C_WHITE); id = DYN + act_n; for (i = 0; i < 6; i++) Do(PP_CAT, "", i); gy = y + 52 * W;
	for (i = 0; i < 6; i++) { Grow(id + i, V2(x, gy + i * 60 * W), V2(lw, 52 * W)); Box(V2(x, gy + i * 60 * W), V2(lw, 52 * W), Hot(id + i) ? C_BOXHOT : C_BOX); GrowEnd(); }
	PickedRow(id + pf_cat, V2(x, gy + Glide(1, pf_cat * 60 * W)), V2(lw, 52 * W), 1);
	for (i = 0; i < 6; i++) {
		gx = gy + i * 60 * W; Grow(id + i, V2(x, gx), V2(lw, 52 * W)); PicT(V2(x + 14 * W, gx + 17 * W), V2(18 * W, 18 * W), "diamond", i == pf_cat ? C_WHITE : i ? RarityRGB(i - 1) : C_DIM, 1); THead(); TextIn(V2(x + 42 * W, gx), V2(lw, 52 * W), i ? RarityName(i - 1) : "ALL", 17 * W, LEFT, C_WHITE);
		tf = F_DISP; ttr = 0.02; TextIn(V2(x, gx), V2(lw - 18 * W, 52 * W), strcat(ftos(had[i]), "/", ftos(all[i])), 14 * W, RIGHT, i == pf_cat ? C_WHITE : C_FG2); Hit(id + i, V2(x, gx), V2(lw, 52 * W)); GrowEnd();
	}
	PopA(o); gx = x + lw + 36 * W; gw = w - lw - 36 * W; cw = (gw - 28 * W) / 3; ch = 118 * W; y = y0 + 60 * W; idx = 0; shown = 0;
	for (g = 0; g < 5; g++) {
		if (pf_cat && pf_cat - 1 != g) continue;
		k = 0;
		for (ps = 0; ps < 2; ps++) {
			if ((ps == 0 && Opt("afilt") == 2) || (ps == 1 && Opt("afilt") == 1)) continue;
			for (i = 0; i < n; i++) {
				r = JAt(a, i); if ((JF(r, "earned") != 0) != (ps == 0) || RarityOf(JS(r, "rarity")) != g) continue;
				if (!pf_cat && !k) { o = PushA(PartIn(2 + min(idx, 20), 0.03, 0.55)); tf = F_DISP; ttr = 0.02; TextIn(V2(gx, y), V2(gw, OVT), RarityName(g), 24 * W, LEFT, RarityRGB(g)); LabelIn(V2(gx, y), V2(gw, OVT), strcat(ftos(had[1 + g]), " / ", ftos(all[1 + g])), 10 * W, 0.25, RIGHT, C_DIM); PopA(o); y += OVT + 6 * W; }
				gy = y + floor(k / 3) * (ch + 12 * W); if (gy < PB && gy + ch > BAR_H) FeatCard(V2(gx + Mod(k, 3) * (cw + 14 * W), gy), V2(cw, ch), r, idx);
				k++; idx++;
			}
		}
		if (k) y += ceil(k / 3) * (ch + 12 * W) + (pf_cat ? 0 : 22 * W);
		shown += k;
	}
	if (!shown) { Box(V2(gx, y), V2(gw, 90 * W), C_BOX); LabelIn(V2(gx, y), V2(gw, 90 * W), Opt("afilt") == 1 ? "NONE EARNED HERE YET" : "NOTHING HERE", 10 * W, 0.25, CENTER, C_DIM); y += 102 * W; }
	o = PushA(ViewIn(0, 0, 0.6)); Dropdown("afilt", V2(gx + gw - 240 * W, y0), V2(240 * W, OVD), "ALL|EARNED|LOCKED", Opt("afilt"), 0); PopA(o);
	return max(y, y0 + 412 * W);
};

// --- RELICS: a room, the one picked hanging in its light

void(float cx, float cy, float h, vector c, float k) RelicLight = { ui_add = 1; PicC(cx, cy, h * 0.5, h * 2.6, "relic-shaft", c, 0.8 * k); PicC(cx, cy, h * 1.1, h * 1.1, "glow-white", c, 0.16 * k); ui_add = 0; };
// the catalog (the site's tokens/relics.ts): id, name, kind, rarity, picture, its width by its height, what for; a tournament's own name, rarity and light go over it.
// (Its 3D trophy from the site's library: not here, a menu can't fetch a model. It hangs as its medal, as it does in the original till its model's in.)
string rl_cat[5] = {"beta-tester|Beta Tester|EVENT|1|beta-tester|0.654|Played 10+ games during the QWLeague beta.", "tournament-trophy|Tournament Trophy|TOURNAMENT|3|gold-medal|0.483|Won a QWLeague tournament.",
"gold-medal|Gold Medal|TOURNAMENT|3|gold-medal|0.483|Won a division of a QWLeague tournament.", "silver-medal|Silver Medal|TOURNAMENT|2|silver-medal|0.471|Finished 2nd in a QWLeague tournament.", "bronze-medal|Bronze Medal|TOURNAMENT|1|bronze-medal|0.5125|Finished 3rd in a QWLeague tournament."};
string rk_art, rk_name, rk_kind, rk_for; float rk_rar, rk_asp; vector rk_c;
void(float r) RelicLook = {      // row r as it hangs; 0: the one a locked place holds
	local float i;
	local string s;
	s = r ? JS(r, "relic_id") : "beta-tester"; if (s == "") s = JS(r, "id"); for (i = 0; i < 4 && Part(rl_cat[i], 0) != s; i++) {} if (i == 4 && Part(rl_cat[4], 0) != s) i = 0;
	rk_name = Part(rl_cat[i], 1); rk_kind = Part(rl_cat[i], 2); rk_rar = stof(Part(rl_cat[i], 3)); rk_art = Part(rl_cat[i], 4); rk_asp = stof(Part(rl_cat[i], 5)); rk_for = Part(rl_cat[i], 6); if (!r) return;
	s = JS(r, "name"); if (s != "") rk_name = s; s = JS(r, "rarity"); i = s == "rare" ? 1 : s == "epic" ? 2 : s == "legendary" ? 3 : 0; if (i) rk_rar = i; s = JS(r, "context"); if (s != "") rk_for = s;
	s = JS(r, "light"); rk_c = (strlen(s) == 7 && substring(s, 0, 1) == "#") ? HexRGB(substring(s, 1, 6)) : rk_rar == 3 ? '0.949 0.757 0.306' : rk_rar == 2 ? '0.655 0.545 0.980' : '0.376 0.647 0.980';
};
// its model as the original client drew it, all the way round (tools/bakerelic.py): RT_N of it, RT_COLS across the sheet, a cell RT_W by RT_H with its foot RT_FOOT down when it's 330 tall
const float RT_N = 180, RT_COLS = 15, RT_W = 224, RT_H = 341, RT_FOOT = 309;
float(string id) RelicTurns = { return id == "beta-tester"; };
void(float k, float cx, float base, float at, vector c, float a) RelicCell = { SubPic(V2(cx - RT_W * k / 2, base - RT_FOOT * k), V2(RT_W, RT_H) * k, "relics/beta-tester-turn", V2(Mod(at, RT_COLS) / RT_COLS, floor(at / RT_COLS) / (RT_N / RT_COLS)), V2(1 / RT_COLS, RT_COLS / RT_N), c, a); };
void(string id, float cx, float base, float h, float lit, float a, float seed) RelicArt = {
	local float turn, w;
	base += sin(ui_t * 0.9 + seed) * h * 0.03;
	if (RelicTurns(id)) {      // the one in the middle (seed 3) as the pointer turned it, the rest by themselves
		turn = (seed == 3 ? rl_yaw : ui_t * 22 + seed * 40) * RT_N / 360; turn -= floor(turn / RT_N) * RT_N; w = floor(turn); turn -= w; w = Mod(w, RT_N);
		if (lit <= 0) { RelicCell(h / 330, cx, base, w, C_BG, 0.85 * a); return; }
		RelicCell(h / 330, cx, base, turn < 0.5 ? w : Mod(w + 1, RT_N), '1 1 1' * (0.45 + 0.55 * lit), a); if (fabs(turn - 0.5) < 0.49) RelicCell(h / 330, cx, base, turn < 0.5 ? Mod(w + 1, RT_N) : w, '1 1 1' * (0.45 + 0.55 * lit), a * (turn < 0.5 ? turn : 1 - turn)); return;
	}
	turn = 0.5 * sin(ui_t * 0.45 + seed); w = h * rk_asp * fabs(cos(turn)); id = strcat("relics/", id);
	PicT(V2(cx - w / 2, base - h), V2(w, h), id, lit > 0 ? C_WHITE : C_BG, lit > 0 ? a : 0.85 * a); if (lit > 0) { ui_add = 1; PicT(V2(cx - w / 2, base - h), V2(w, h), id, C_WHITE, 0.12 * (0.5 + 0.5 * sin(turn * 3)) * lit * a); ui_add = 0; }
};
float(float at, float dur) RoomIn = { return OutCubic(Clamp01((ui_t - rl_t0 - at) / dur)); };
void() RelicsTab = {
	local float s, a, n, i, cx, cy, fw, k, px, h, id, e, o, y, r, has, j;
	local vector c;
	local string t;
	s = Get(UserPath("/relics"), 60); a = J(D(s), "items"); n = JLen(a); rl_sel = bound(0, rl_sel, max(0, n - 1)); fw = max(CW, CH * 16 / 9); cx = CW / 2; cy = CH * 0.44; r = JAt(a, rl_sel); RelicLook(r); c = rk_c;
	if (rl_t0 < view_t0) { rl_t0 = view_t0; rl_yaw = 0; he_touch = -100; he_drag = 0; }
	if (he_drag) { i = MouseX(); rl_yaw += (i - he_dx) * 0.45; he_dx = i; he_touch = ui_t; } else if (ui_t - he_touch > 4) rl_yaw += 18 * min(ui_dt, 0.1); rl_yaw = Mod(rl_yaw + 3600, 360);
	ui_add = 1; PicC(cx, cy, fw * 0.55, CH * 0.8, "glow-white", n ? c : C_ACCENT, 0.1 * RoomIn(0, 1.2)); ui_add = 0; j = 0;
	for (i = 0; i < 4; i++) {
		k = Part("1|2|0|3", i) == "" ? 0 : stof(argv(i)); px = cx + fw * (k == 0 ? -0.3 : k == 1 ? -0.17 : k == 2 ? 0.17 : 0.3); h = CH * 0.2 * ((k == 0 || k == 3) ? 0.6 : 0.75); if (j == rl_sel) j++; has = (n && j < n); RelicLook(has ? JAt(a, j) : 0); id = has ? Do(PP_REL, "", j) : 0; o = PushA(RoomIn(0.3 + 0.8 * fabs(px - cx) / fw, 0.9)); e = id ? HotK(id) : 0;
		RelicLight(px, cy - CH * 0.02, h, has ? rk_c : '0.227 0.227 0.275', (has ? 0.45 + 0.35 * e : 0.25) * RoomIn(0, 1.2)); RelicArt(rk_art, px, cy - CH * 0.02 + h / 2, h * (1 + 0.06 * e), has ? 0.55 + 0.45 * e : 0, 0.75 + 0.25 * e, 11 + k * 5);
		if (id) Hit(id, V2(px - h * 0.45, cy - CH * 0.02 - h * 0.6), V2(h * 0.9, h * 1.2)); PopA(o); j++;
	}
	if (n) {
		e = RoomIn(0.5, 1); h = CH * 0.36; RelicLook(r); RelicLight(cx, cy, h, c, 1); t = rk_art; y = cy + h / 2 + CH * 0.04 * (1 - e); RelicArt(t, cx, y, h, 1, e, 3); if (RelicTurns(t)) HitQuiet(Do(PP_RTURN, "", 0), V2(cx - h / 2, y - h), V2(h, h));
		e = RoomIn(0.8, 0.7); o = PushA(e); y = cy + h * 0.62 + 28 * W + 16 * W * (1 - e); LabelC(cx, y, strcat(Part("RARE|RARE|EPIC|LEGENDARY", rk_rar), "  -  ", rk_kind), 10 * W, 0.35, c); THead(); HeadC(cx, y + 20 * W, Fit(strtoupper(rk_name), 40 * W, 900 * W), 40 * W, C_WHITE);
		BodyC(cx, y + 72 * W, rk_for, 14 * W, C_FG2); LabelC(cx, y + 124 * W, strcat("EARNED  ", Month(stof(substring(On(r, "earned_at"), 5, 2)), 1), " ", substring(On(r, "earned_at"), 0, 4)), 9 * W, 0.35, C_DIM); PopA(o);
	}
	y = SUB_END + 14 * W; o = PushA(RoomIn(0.2, 0.6)); Label(V2(70 * W, y), "TROPHY ROOM", 10 * W, 0.45, C_DIM); THead(); TextAt(V2(70 * W, y + 20 * W), pf_who, 34 * W, C_WHITE); k = TextW(pf_who, 34 * W); TextAt(V2(70 * W + k, y + 20 * W), "'S RELICS", 34 * W, C_WHITE);
	if (D(s)) Label(V2(70 * W, y + 64 * W), strcat(Count(n, "RELIC", "RELICS"), "  -  ", ftos(n ? rl_sel + 1 : 0), strcat(" OF ", ftos(n))), 10 * W, 0.3, C_FG2); PopA(o);
	if (!D(s)) { if (doc_st[s] == 3) Box(V2((CW - 560 * W) / 2, (CH - FETCH) / 2), V2(560 * W, FETCH), C_BOX); Fetching(V2((CW - 560 * W) / 2, (CH - FETCH) / 2), V2(560 * W, FETCH), s, "RELICS"); }
	else if (!n) { HeadC(cx, CH * 0.42, "AN EMPTY ROOM", 22 * W, C_FG2); BodyC(cx, CH * 0.42 + 34 * W, "Relics are won: tournaments, season finishes, special awards and events.", 13 * W, C_DIM); }
	else if (n > 1) { ChevBtn(Do(PP_REL, "", Mod(rl_sel + n - 1, n)), V2(cx - 150 * W, PB - 64 * W), 44 * W, -1); ChevBtn(Do(PP_REL, "", Mod(rl_sel + 1, n)), V2(cx + 106 * W, PB - 64 * W), 44 * W, 1); }
	sc_max = 0;
};

// --- CUSTOMIZATION: what's yours, tried on and kept

float(float i, float g) InGroup = {      // the kind's groups, as the client has them
	if (it_kind[i] == K_AVATAR) return g == 0 ? i < 5 : g == 1 ? i >= 5 : 0;
	if (it_kind[i] == K_COVER) return g == 3 ? !it_sea[i] : (it_sea[i] && it_tier[i] == (g == 0 ? "premium" : g == 1 ? "living" : "static"));
	return g < 2 && it_sea[i] == 2 - g;
};
float cu_seen;
void() CustomTab = {
	local float x, right, top, bot, i, k, g, n, id, y, h, w, gx, gw, th, tw, cols, c, e, o, shown, show, wk, iw, ch;
	local string s;
	local vector p, lit;
	if (cu_t0 != view_t0) { cu_t0 = view_t0; he_yaw = 0; he_drag = 0; he_touch = -100; if (cu_view == pg_sub[SCR_PROFILE] + 1 || ui_t - cu_seen > 0.3) { cu_try = -1; he_try = -1; WaClear(); } cu_view = pg_sub[SCR_PROFILE] + 1; } cu_seen = ui_t;
	if (HeroOn() && pg_sub[SCR_PROFILE] == 1) { HeroTab(); return; }
	OwnedRead(); x = 68; right = CW - 68; top = (HeroOn() ? SUB_END : BAR_H) + 22 * W; bot = PB - 22 * W; wk = 290 * W; id = DYN + act_n; for (i = 0; i < 3; i++) Do(PP_KIND, "", i); h = 48 * W;
	for (i = 0; i < 3; i++) { if (i == cu_kind) continue; p = V2(x, top + i * (h + 6 * W)); o = PushA(ViewIn(1 + i, 0.03, 0.5)); Grow(id + i, p, V2(wk, h)); Box(p, V2(wk, h), Hot(id + i) ? C_BOXHOT : C_BOX); GrowEnd(); PopA(o); }
	PickedRow(id + cu_kind, V2(x, top + Glide(2, cu_kind * (h + 6 * W))), V2(wk, h), 1);
	for (i = 0; i < 3; i++) {
		k = i == 0 ? K_AVATAR : i == 1 ? K_COVER : K_FRAME; n = 0; for (g = 0; g < ITEMS; g++) n += (it_kind[g] == k && it_own[g]); p = V2(x, top + i * (h + 6 * W)); o = PushA(ViewIn(1 + i, 0.03, 0.5)); Grow(id + i, p, V2(wk, h));
		tf = F_DISP; ttr = 0.05; TextIn(p + V2(18 * W, 0), V2(wk, h), Part("PORTRAITS|COVERS|FRAMES", i), 15 * W, LEFT, i == cu_kind ? C_WHITE : C_FG2); LabelIn(p, V2(wk - 18 * W, h), ftos(n), 10 * W, 0.2, RIGHT, i == cu_kind ? C_WHITE : C_DIM); Hit(id + i, p, V2(wk, h)); GrowEnd(); PopA(o);
	}
	k = cu_kind == 0 ? K_AVATAR : cu_kind == 1 ? K_COVER : K_FRAME; if (cu_try >= 0 && it_kind[cu_try] != k) cu_try = -1;
	show = cu_try; if (show < 0) for (i = 0; i < ITEMS; i++) if (it_kind[i] == k && Worn(i)) show = i;
	// the card it's tried on
	y = top + 3 * (h + 6 * W) + 24 * W; lit = show >= 0 ? RarityRGB(it_rar[show]) : C_ACCENT; o = PushA(ViewIn(4, 0.03, 0.5)); Label(V2(x, y), "PREVIEW", 10 * W, 0.35, C_DIM); g = LabelW("PREVIEW", 10 * W, 0.35) + 12 * W; Hair(V2(x + g, y + CapH(10 * W) / 2), wk - g, C_WHITE, 0.055); y += CapH(10 * W) + 20 * W;
	iw = 20 * W + CapH(19 * W) + 14 * W + CapH(10 * W) + 16 * W + 22 * W + 42 * W; w = min(240 * W, (bot - y - iw) * 3 / 4); ch = w * 4 / 3; e = ViewIn(4, 0.03, 0.5); p = V2(x + (wk - w) / 2, y + 10 * W * (1 - e));
	ui_add = 1; PicC(p_x + w / 2, p_y + ch / 2, w * 1.8, ch * 1.3, "glow-white", lit, 0.16 * e); ui_add = 0; Drop(p, V2(w, ch), 18, 1);
	PCard(p, V2(w, ch), me_name, (cu_try >= 0 && k == K_AVATAR) ? it_id[cu_try] : me_avatar, (cu_try >= 0 && k == K_COVER) ? it_id[cu_try] : me_cover, (cu_try >= 0 && k == K_FRAME) ? it_id[cu_try] : me_frame, 1);
	y += ch + 20 * W; HeadC(x + wk / 2, y, show >= 0 ? strtoupper(it_name[show]) : Part("DEFAULT PORTRAIT|DEFAULT COVER|NO FRAME", cu_kind), 19 * W, C_WHITE); y += CapH(19 * W) + 14 * W;
	if (show >= 0) { s = RarityName(it_rar[show]); g = LabelW(s, 10 * W, 0.3) + 28 * W; Card(V2(x + (wk - g) / 2, y), V2(g, CapH(10 * W) + 16 * W), C_S1, 1); LabelC(x + wk / 2, y + 8 * W, s, 10 * W, 0.3, lit); }
	g = (cu_try >= 0 && !Worn(cu_try)); Button(Do(PP_WEAR, "", cu_try), V2(x, bot - 42 * W), V2(wk, 42 * W), g ? BTN_PRIMARY : BTN_MUTED, wa_st == 1 ? "ONE MOMENT..." : g ? "EQUIP" : "EQUIPPED"); if (wa_st > 1) LabelC(x + wk / 2, bot + 10 * W, wa_msg, 9 * W, 0.25, wa_st == 2 ? C_WIN : C_LOSS); PopA(o);
	// what's yours of the kind
	gx = x + wk + 30 * W; gw = right - gx; n = 0; for (i = 0; i < ITEMS; i++) n += (it_kind[i] == k && it_own[i]);
	o = PushA(PartIn(0, 0.03, 0.5)); tf = F_DISP; ttr = 0.05; s = Part("PORTRAITS|COVERS|FRAMES", cu_kind); y = top + (36 * W - CapH(22 * W)) / 2; TextAt(V2(gx, y), s, 22 * W, C_WHITE); Label(V2(gx + TextW(s, 22 * W) + 14 * W, y + CapH(22 * W) - CapH(10 * W)), strcat(ftos(n), " OWNED"), 10 * W, 0.25, C_DIM); Button(Do(A_GO, "", SCR_SHOP), V2(right - 220 * W, top), V2(220 * W, 36 * W), BTN_MUTED, "GET MORE IN THE SHOP"); Fill(V2(gx, top + 50 * W), V2(gw, 1), C_WHITE, 0.055); PopA(o);
	y = top + 66 * W; Clip(V2(gx - 10 * W, y - 6 * W), V2(gw + 20 * W, bot - y + 6 * W)); y -= sc_pos; tw = 112 * W; th = k == K_COVER ? tw * 4 / 3 : tw; cols = max(1, floor((gw + 10 * W) / (tw + 10 * W))); shown = 0;
	for (g = 0; g < 4; g++) {
		c = 0; n = 0; for (i = 0; i < ITEMS; i++) n += (it_kind[i] == k && it_own[i] && InGroup(i, g)); if (!n) continue;
		if (shown) y += 16 * W; s = Part(cu_kind == 0 ? "STARTER|SEASON 1" : cu_kind == 1 ? "PREMIUM|LIVING|STATIC|LEGACY" : "SEASON 2|SEASON 1", g); Label(V2(gx, y), s, 10 * W, 0.3, C_FG2); LabelR(gx + gw, y, ftos(n), 10 * W, 0.2, C_DIM); Hair(V2(gx, y + CapH(10 * W) + 10 * W), gw, C_WHITE, 0.055); y += 30 * W;
		for (i = 0; i < ITEMS; i++) {
			if (it_kind[i] != k || !it_own[i] || !InGroup(i, g)) continue;
			p = V2(gx + c * (tw + 10 * W), y);
			if (y < bot + 20 * W && y + th > top + 46 * W) {
				id = Do(PP_ITEM, "", i); e = PartIn(min(1 + shown, 24), 0.03, 0.5); o = PushA(e); Grow(id, p, V2(tw, th)); Box(p, V2(tw, th), Hot(id) ? C_BOXHOT : C_BOXTOP); if (k != K_COVER) Nine(p, V2(tw, th), RAD, RarityArt(it_rar[i]), C_WHITE, 0.3);
				if (k == K_COVER) { ItemArt(p, V2(tw, th), i); Nine(p, V2(tw, th), RAD, RarityArt(it_rar[i]), C_WHITE, 0.45); } else ItemArt(p + V2(tw * 0.08, tw * 0.08), V2(tw * 0.84, th * 0.84), i);
				if (Worn(i)) { Disc(p_x + tw - 17.92 * W, p_y + 17.92 * W, 12.32 * W, C_ACCENT, 1); PicC(p_x + tw - 17.92 * W, p_y + 17.92 * W, 16 * W, 16 * W, "icon-check", C_WHITE, 1); } if (i == cu_try) Nine(p, V2(tw, th), RAD, "rim-accent", C_WHITE, 1); else if (Hot(id)) Nine(p, V2(tw, th), RAD, "rim-dim", C_WHITE, 1);
				Tip(id, it_name[i]); Hit(id, p, V2(tw, th)); GrowEnd(); PopA(o);
			}
			c++; shown++; if (c == cols) { c = 0; y += th + 10 * W; }
		}
		if (c) y += th + 10 * W; y -= 10 * W;
	}
	if (!shown) { o = PushA(PartIn(1, 0.03, 0.5)); y = top + 96 * W; THead(); TextAt(V2(gx, y), strcat("NO ", Part("PORTRAITS|COVERS|FRAMES", cu_kind), " YET"), 16 * W, C_FG2); TBody(); TextAt(V2(gx, y + CapH(16 * W) + 12 * W), "Every one you buy in the Shop lands here.", 12.5 * W, C_DIM); PopA(o); sc_max = 0; } else sc_max = max(0, y + sc_pos - bot);
	if (sc_max > 0) Pic(V2(gx - 10 * W, bot - 40 * W), V2(gw + 20 * W, 40 * W), "shade-bottom", 0.85); ClipEnd();
};

void() ProfilePage = {
	local float x, w, y, e, o, d, t;
	pf_who = pg_arg == "" ? me_name : pg_arg; pf_own = pf_who == me_name; t = pg_tab[SCR_PROFILE]; ClipsOf(pf_who); pf_s = PfStats(0); d = D(pf_s);
	if (t == PF_RELICS) { RelicsTab(); return; }
	if (t == PF_CUSTOM) { CustomTab(); return; }
	x = Margin(); w = CW - 2 * x; y = BAR_H + 30 * W - sc_pos; e = HeadIn_(0, 0, 0.7); o = PushA(e); ProfileHead(V2(x, y + 18 * W * (1 - e)), w, d, e); PopA(o); y += 280 * W;
	if (t == PF_OVER) y = OverviewTab(x, y, w); else if (t == PF_MATCHES) y = MatchesTab(x, y, w); else if (t == PF_STATS) y = StatsTab(x, y, w); else if (t == PF_MASTERY) y = MasteryTab(x, y, w); else if (t == PF_ACH) y = AchTab(x, y, w); else y = ClipsTab(x, y, w, pf_who);
	ScrollEnd(y + 10 * W);
};
float(float k, string s, float f) ProfilePress = {
	if (k == PP_MODE) { if (pf_mode != f) { pf_mode = f; part_t0 = ui_t; Sound("tick"); } }
	else if (k == PP_CAT) { if (pf_cat != f) { pf_cat = f; part_t0 = ui_t; } Sound("tick"); }
	else if (k == PP_REL) { rl_sel = f; rl_t0 = ui_t - 0.45; rl_yaw = 0; he_touch = -100; Sound("tick"); }
	else if (k == PP_RTURN) { if (ui_t - he_click < 0.35) { rl_yaw = 0; he_touch = -100; } else { he_drag = 1; he_dx = MouseX(); } he_click = ui_t; }
	else if (k == PP_KIND) { if (cu_kind != f) { cu_kind = f; cu_try = -1; part_t0 = ui_t; sc_pos = 0; sc_to = 0; WaClear(); } Sound("tick"); }
	else if (k == PP_ITEM) { cu_try = cu_try == f ? -1 : f; WaClear(); Sound("tick"); }
	else if (k == PP_WEAR) { if (f >= 0 && !Worn(f)) Wear(f); }
	else if (k == A_MATCH) { if (f) Go(SCR_MATCH, ftos(f)); }
	else return 0;
	return 1;
};
