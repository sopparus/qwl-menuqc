// A match's thread: comments and the replies under them, votes, reactions, emoji. After
// qwl_page_match_comments.c and qwl_emoji.c. An emoji travels as its :code: (the relay turns it).

const float MP_UP = 82; const float MP_DOWN = 83; const float MP_REPLY = 84; const float MP_FOLD = 85; const float MP_RX = 86; const float MP_ADD = 87; const float MP_DEL = 88;
const float MP_POST = 89; const float MP_RPOST = 90; const float MP_CANCEL = 91; const float MP_SMILE = 92; const float MP_PICK = 93; const float MP_PSHUT = 94;
const float EMOJIS = 56;
string em_ids = "grin|joy|rofl|sweat_smile|wink|cool|thinking|upside_down|wow|scream|mind_blown|sob|smiling_tear|triumph|rage|sleeping|thumbsup|thumbsdown|clap|raised_hands|handshake|muscle|pray|eyes|fire|skull|poop|dart|boom|goat|clown|imp|axe|gun|bomb|rocket|zap|shield|blood|gamepad|trophy|gold|tada|heart|broken_heart|sparkles|popcorn|salt|peppe|linkbox|diehuman|leo|cryEyes|faceQuad|facePent|quad";
string em_code[EMOJIS]; float em_ready;
void() EmReady = { local float i, n; if (em_ready) return; em_ready = 1; n = tokenizebyseparator(em_ids, "|"); for (i = 0; i < n; i++) em_code[i] = argv(i); };
float em_len;
float(string s, float i, float n) EmAt = {      // a :code: at i: which, its length in em_len
	local float j, c, k;
	local string w;
	for (j = i + 1; j < n && j < i + 16; j++) { c = str2chr(s, j); if (c == 58) break; if (c <= 32) return -1; }
	if (j >= n || str2chr(s, j) != 58 || j == i + 1) return -1;
	w = substring(s, i + 1, j - i - 1); EmReady();
	for (k = 0; k < EMOJIS; k++) if (em_code[k] == w) { em_len = j - i + 1; return k; }
	return -1;
};
void(float x, float y, float d, float k) EmPic = { EmReady(); Pic(V2(x, y), V2(d, d), strcat("emoji/", em_code[k]), 1); };
float em_first;                 // its first line starts this far in
float(vector p, string s, float px, float w, float lh, vector rgb, float draw) EmPara = {      // body type with emoji in; its height
	local float i, n, x, y, c, j, k, ww, e, ew, run, lines, t;
	n = strlen(s); x = em_first; y = 0; lines = 1; ew = lh * 0.9; i = 0; TBody();
	while (i < n) {
		c = str2chr(s, i);
		if (c == 10) { x = 0; y += lh; lines++; i++; continue; }
		if (c <= 32) { if (x > 0) x += TextW("_", px) * 0.55; i++; continue; }
		for (j = i; j < n && str2chr(s, j) > 32; j++) {}
		ww = 0; t = i; run = i;                      // the word measured...
		while (t < j) { e = str2chr(s, t) == 58 ? EmAt(s, t, n) : -1; if (e >= 0) { ww += TextW(substring(s, run, t - run), px) + ew; t += em_len; run = t; } else t++; }
		ww += TextW(substring(s, run, j - run), px);
		if (x > 0 && x + ww > w) { x = 0; y += lh; lines++; }
		t = i; run = i;                              // ...and laid
		while (t < j) {
			e = str2chr(s, t) == 58 ? EmAt(s, t, n) : -1;
			if (e >= 0) { k = em_len; if (t > run) { if (draw) TextAt(p + V2(x, y), substring(s, run, t - run), px, rgb); x += TextW(substring(s, run, t - run), px); } if (draw) EmPic(p_x + x + ew * 0.05, p_y + y + CapH(px) / 2 - ew * 0.45, ew * 0.9, e); TBody(); x += ew; t += k; run = t; }
			else { t++; if (x + TextW(substring(s, run, t - run), px) > w && t - run > 1) { if (draw) TextAt(p + V2(x, y), substring(s, run, t - 1 - run), px, rgb); x = 0; y += lh; lines++; run = t - 1; } }
		}
		if (t > run) { if (draw) TextAt(p + V2(x, y), substring(s, run, t - run), px, rgb); x += TextW(substring(s, run, t - run), px); }
		i = j;
	}
	return lines * lh;
};

// --- the thread laid out
const float TC = 100;
float tc_n, tc_node[TC], tc_id[TC], tc_par[TC], tc_score[TC], tc_dep[TC], tc_rep[TC];      // as they came
float to_n, to_i[TC], to_top[TC], to_h[TC], to_b[TC], to_total;                            // as they're shown
float tc_for, tc_got, tc_w, tc_dirty, tc_closed, tc_reply, tc_armed, tc_armed_at, tc_pick, tc_px, tc_py, tc_pick_t0, tc_pick_seen;      // tc_pick: 0 shut, -1 the first box's, -2 a reply's, else a comment's
string tc_shut;                        // " 12 15 ": their replies folded away
float(float id) TcShut = { return strstrofs(tc_shut, strcat(" ", ftos(id), " ")) >= 0; };
float(float id) TcOf = { local float i; for (i = 0; i < tc_n; i++) if (tc_id[i] == id) return i; return -1; };
float(float a, float b) TcBefore = { return tc_score[a] != tc_score[b] ? tc_score[a] > tc_score[b] : tc_id[a] > tc_id[b]; };
void(float slot, float w) TcLayout = {
	local float a, i, j, k, sp, p, y, h, tw, n;
	local float st[TC];
	a = J(D(slot), "comments"); tc_closed = JF(D(slot), "closed");
	if (tc_got != doc_got[slot]) { tc_got = doc_got[slot]; tc_dirty = 1; tc_n = min(TC, JLen(a)); for (i = 0; i < tc_n; i++) { j = JAt(a, i); tc_node[i] = j; tc_id[i] = JF(j, "id"); tc_par[i] = Nil(J(j, "parent_id")) ? 0 : JF(j, "parent_id"); tc_score[i] = JF(j, "score"); } for (i = 0; i < tc_n; i++) if (tc_par[i] && TcOf(tc_par[i]) < 0) tc_par[i] = 0; }
	if (!tc_dirty && tc_w == w) return;
	tc_dirty = 0; tc_w = w; to_n = 0; sp = 0; for (i = 0; i < tc_n; i++) { tc_dep[i] = -1; tc_rep[i] = 0; }
	for (i = 0; i < tc_n; i++) { p = tc_par[i]; for (k = 0; p && k < 8; k++) { j = TcOf(p); if (j < 0) break; tc_rep[j] = tc_rep[j] + 1; p = tc_par[j]; } }
	p = 0; k = 0;                                    // depth first: a parent's pushed the last first
	while (1) {
		n = sp;
		for (i = 0; i < tc_n; i++) if (tc_par[i] == p && tc_dep[i] < 0 && sp < TC) { for (j = sp; j > n && TcBefore(st[j - 1], i); j--) st[j] = st[j - 1]; st[j] = i; tc_dep[i] = k; sp++; }
		if (!sp) break;
		sp--; i = st[sp]; to_i[to_n] = i; to_n++; p = (TcShut(tc_id[i]) || tc_dep[i] >= 5) ? -1 : tc_id[i]; k = tc_dep[i] + 1;
	}
	y = 0;
	for (k = 0; k < to_n; k++) {
		i = to_i[k]; tw = w - tc_dep[i] * 54 * W - 54 * W; j = JF(tc_node[i], "deleted"); to_b[k] = EmPara('0 0 0', j ? "This comment was taken down." : JS(tc_node[i], "body"), 15 * W, tw, 23 * W, '0 0 0', 0);
		h = 56 * W + to_b[k]; if (!j) h += 38 * W; if (tc_reply && tc_reply == tc_id[i]) h += 130 * W; if (tc_rep[i] && TcShut(tc_id[i])) h += 30 * W; h = max(h, 68 * W); to_top[k] = y; to_h[k] = h; y += h;
	}
	to_total = y;
};

// --- the boxes written in
void(vector b, float w, string f, string hint, float reply) TcBox = {      // 118 tall
	local float id, len, right, from, x, y, open, busy;
	local string s;
	local vector l;
	s = Fld(f); len = strlen(s); right = b_x + w - 18 * W; l = b + V2(18 * W, 18 * W); x = right - l_x; if (fld_on == f) fld_max = 500;
	Nine(b, V2(w, 118 * W), RAD, fld_on == f ? "rim-dim" : "rim-border", C_WHITE, 1); id = Do(A_FIELD, f, 0); TBody(); from = 0;
	if (s == "") BodyIn(l, V2(x, 34 * W), hint, 14, LEFT, C_DIM);
	if (fld_on == f) while (from < fld_pos && TextW(substring(s, from, fld_pos - from), 14) > x - 8) from++;
	Clip(l, V2(x, 36 * W)); BodyIn(l, V2(x, 34 * W), substring(s, from, 400), 14, LEFT, C_FG); ClipEnd(); Fill(l + V2(0, 36 * W - (fld_on == f ? 2 : 1)), V2(x, fld_on == f ? 2 : 1), fld_on == f ? C_ACCENT : Hot(id) ? C_DIM : C_STRONG, 1);
	if (fld_on == f && Mod(ui_t * 2, 2) < 1) { TBody(); Fill(V2(l_x + 1 + TextW(substring(s, from, fld_pos - from), 14), l_y + 8 * W), V2(1.5, 20 * W), C_ACCENT, 1); } Hit(id, l, V2(x, 36 * W));
	y = b_y + 66 * W; id = Do(MP_SMILE, "", reply ? -2 : -1); open = tc_pick == (reply ? -2 : -1); if (open) { tc_px = l_x - 6 * W; tc_py = y; tc_pick_seen = 1; }
	PicC(l_x + 11 * W, y + 17 * W, 20 * W, 20 * W, "icon-smile", open ? C_ACCENT : Hot(id) ? C_WHITE : C_DIM, 1); Hit(id, V2(l_x - 6 * W, y), V2(34 * W, 34 * W)); Tip(id, "Emoji"); Label(V2(l_x + 38 * W, y + 17 * W - CapH(9 * W) / 2), strcat(ftos(len), " / 500"), 9 * W, 0.22, len >= 500 ? C_LOSS : len >= 440 ? C_DIM : C_FAINT);
	busy = send_busy > 0; Button(Do(reply ? MP_RPOST : MP_POST, "", 0), V2(right - 104 * W, y), V2(104 * W, 34 * W), len ? BTN_PRIMARY : BTN_MUTED, busy ? "POSTING..." : reply ? "REPLY" : "POST"); if (reply) Button(Do(MP_CANCEL, "", 0), V2(right - 216 * W, y), V2(104 * W, 34 * W), BTN_MUTED, "CANCEL");
};
void() TcPicker = {
	local float x, y, w, h, i, id, o, d, mine, k;
	local string s;
	if (!tc_pick) return;
	if (!tc_pick_seen) { tc_pick = 0; return; }
	w = 324 * W; h = 286 * W; x = bound(16 * W, tc_px, CW - 16 * W - w); y = tc_py + 42 * W; if (y + h > PB) y = tc_py - 8 * W - h; y = max(y, BAR_H + 8 * W); mine = -1;
	if (tc_pick > 0) { i = TcOf(tc_pick); if (i >= 0) { s = JS(tc_node[i], "my_reaction"); for (k = 0; k < EMOJIS; k++) if (em_code[k] == s) mine = k; } }
	Hit(Do(MP_PSHUT, "", 0), '0 0 0', V2(CW, CH)); o = PushA(OutCubic(Clamp01((ui_t - tc_pick_t0) / 0.15))); Drop(V2(x, y), V2(w, h), 18, 0.8); Box(V2(x, y), V2(w, h), C_BOX); EmReady();
	for (i = 0; i < EMOJIS; i++) {
		id = Do(MP_PICK, "", i); local vector c; c = V2(x + 10 * W + Mod(i, 8) * 38 * W, y + 10 * W + floor(i / 8) * 38 * W); d = 24 * W * (1 + 0.12 * HotK(id));
		if (Hot(id) || i == mine) Nine(c + V2(2 * W, 2 * W), V2(34 * W, 34 * W), 8 * W, i == mine ? "rr-accent-dim" : "rr-surface-row-hot", C_WHITE, 1); EmPic(c_x + 19 * W - d / 2, c_y + 19 * W - d / 2, d, i); Hit(id, c, V2(38 * W, 38 * W)); Tip(id, strcat(":", em_code[i], ":"));
	}
	PopA(o);
};

// --- a comment
float() TcOpen = { return !tc_closed && api_token != ""; };
void(float x, float cy, float i, float open) TcActions = {
	local float n, v, k, id, id2, w, mine, r, cnt, d;
	local string s;
	n = tc_node[i]; v = JF(n, "my_vote"); id = open ? Do(MP_UP, "", i) : 0; id2 = open ? Do(MP_DOWN, "", i) : 0; x -= 6 * W;
	PicC(x + 14 * W, cy, 18 * W, 18 * W, "icon-chevron-up", v > 0 ? C_ACCENT : Hot(id) ? C_WHITE : C_DIM, 1); if (id) { Hit(id, V2(x, cy - 14 * W), V2(28 * W, 28 * W)); Tip(id, v > 0 ? "Take your upvote back" : "Upvote"); } x += 30 * W;
	s = ftos(tc_score[i]); THead(); w = TextW(s, 14 * W); TextAt(V2(x, cy - CapH(14 * W) / 2), s, 14 * W, v > 0 ? C_ACCENT : v < 0 ? C_T2 : C_FG); x += w + 2 * W;
	PicC(x + 14 * W, cy, 18 * W, 18 * W, "icon-chevron-down", v < 0 ? C_T2 : Hot(id2) ? C_WHITE : C_DIM, 1); if (id2) { Hit(id2, V2(x, cy - 14 * W), V2(28 * W, 28 * W)); Tip(id2, v < 0 ? "Take your downvote back" : "Downvote"); } x += 46 * W;
	if (open && tc_dep[i] < 5) { id = Do(MP_REPLY, "", i); k = (Hot(id) || tc_reply == tc_id[i]); PicT(V2(x, cy - 8.5 * W), V2(17 * W, 17 * W), "icon-feedback", k ? C_WHITE : C_DIM, 1); Label(V2(x + 24 * W, cy - CapH(10 * W) / 2), "REPLY", 10 * W, 0.22, k ? C_WHITE : C_DIM); w = 24 * W + LabelW("REPLY", 10 * W, 0.22); Hit(id, V2(x - 6 * W, cy - 15 * W), V2(w + 12 * W, 30 * W)); x += w + 20 * W; }
	r = J(n, "reactions"); cnt = 0; EmReady();
	if (JLen(r)) for (k = 0; k < EMOJIS && cnt < 5; k++) {
		d = JF(r, em_code[k]); if (!d) continue;
		cnt++; mine = JS(n, "my_reaction") == em_code[k]; id = open ? Do(MP_RX, ftos(k), i) : 0; s = ftos(d); w = 43 * W + LabelW(s, 10 * W, 0.2); if (mine) Nine(V2(x, cy - 14 * W), V2(w, 28 * W), 14 * W, "rr-accent-dim", C_WHITE, 1); Nine(V2(x, cy - 14 * W), V2(w, 28 * W), 14 * W, mine ? "rim-accent" : Hot(id) ? "rim-dim" : "rim-border", C_WHITE, 1);
		EmPic(x + 10 * W, cy - 8.5 * W, 17 * W, k); Label(V2(x + 33 * W, cy - CapH(10 * W) / 2), s, 10 * W, 0.2, mine ? C_WHITE : C_FG2); if (id) { Hit(id, V2(x, cy - 14 * W), V2(w, 28 * W)); Tip(id, strcat(":", em_code[k], mine ? ":  -  yours (press to take it back)" : ":")); } x += w + 6 * W;
	}
	if (!open) return;
	id = Do(MP_ADD, "", i); if (tc_pick == tc_id[i]) { tc_px = x; tc_py = cy - 14 * W; tc_pick_seen = 1; } k = (Hot(id) || tc_pick == tc_id[i]); Nine(V2(x, cy - 14 * W), V2(42 * W, 28 * W), 14 * W, k ? "rim-dim" : "rim-border", C_WHITE, 1); PicC(x + 21 * W, cy, 16 * W, 16 * W, "icon-smile", k ? C_WHITE : C_DIM, 1); Hit(id, V2(x, cy - 14 * W), V2(42 * W, 28 * W)); Tip(id, "React");
};
void(float lx, float cy, float i, float shut) TcFold = {
	local float id, hot;
	id = Do(MP_FOLD, "", i); hot = Hot(id); Disc(lx, cy, 9.75 * W, hot ? C_DIM : C_BOXRIM, 1); Disc(lx, cy, 8 * W, C_S1, 1); Fill(V2(lx - 3.6 * W, cy - 0.9 * W), V2(7.2 * W, 1.75 * W), hot ? C_WHITE : C_FG2, 1); if (shut) Fill(V2(lx - 0.9 * W, cy - 3.6 * W), V2(1.75 * W, 7.2 * W), hot ? C_WHITE : C_FG2, 1);
	Hit(id, V2(lx - 12 * W, cy - 12 * W), V2(24 * W, 24 * W)); Tip(id, shut ? "Show the replies" : "Fold the replies away");
};
void(float x0, float y, float w, float k, float open) TcComment = {
	local float i, n, x, tx, right, ty, del, au, nw, id, shut, cy;
	local string s;
	i = to_i[k]; n = tc_node[i]; x = x0 + tc_dep[i] * 54 * W; tx = x + 54 * W; right = x0 + w; ty = y + 14 * W; del = JF(n, "deleted"); au = J(n, "author"); if (Nil(au)) au = 0; shut = (tc_rep[i] && TcShut(tc_id[i]));
	if (del) Disc(x + 20 * W, ty + 20 * W, 20 * W, C_S3, 1); else Face(V2(x, ty), 40 * W, au ? JS(au, "avatar_id") : "", 0); cy = ty + 12 * W;
	if (!au) { Name(V2(tx, cy - CapH(15 * W) / 2), del ? "Deleted" : "Deleted account", 15 * W, C_DIM); nw = NameW(del ? "Deleted" : "Deleted account", 15 * W); } else nw = MrName(V2(tx, cy - CapH(15 * W) / 2), JS(au, "username"), JS(au, "username"), 15 * W, (right - tx) / 2, C_WHITE);
	Label(V2(tx + nw + 12 * W, cy - CapH(9.5 * W) / 2), Ago(JF(n, "created_at_in") - (ui_t - tc_got), On(n, "created_at")), 9.5 * W, 0.2, C_FAINT);
	if (JF(n, "can_delete") && !del) { id = Do(MP_DEL, "", i); shut = shut; au = (tc_armed == tc_id[i] && ui_t - tc_armed_at < 3); PicC(right - 16 * W, cy, 20 * W, 20 * W, "icon-trash", au ? C_LOSS : Hot(id) ? C_WHITE : C_DIM, 1); Hit(id, V2(right - 32 * W, cy - 16 * W), V2(32 * W, 32 * W)); Tip(id, au ? "Press again to take it down" : "Take this comment down"); }
	ty += 28 * W; TBody(); EmPara(V2(tx, ty + (23 * W - CapH(15 * W)) / 2), del ? "This comment was taken down." : JS(n, "body"), 15 * W, right - tx, 23 * W, del ? C_FAINT : C_FG, 1); ty += to_b[k];
	if (!del) { ty += 8 * W; TcActions(tx, ty + 15 * W, i, open); if (tc_rep[i]) TcFold(x + 20 * W, ty + 15 * W, i, shut); ty += 30 * W; } else if (tc_rep[i]) TcFold(x + 20 * W, ty - to_b[k] / 2, i, shut);
	if (tc_reply && tc_reply == tc_id[i]) { au = J(n, "author"); TcBox(V2(tx, ty + 12 * W), right - tx, "mrep", strcat("Reply to ", Nil(au) ? "them" : JS(au, "username"), "..."), 1); ty += 130 * W; }
	if (shut) { id = Do(MP_FOLD, "", i); s = Count(tc_rep[i], "REPLY", "REPLIES"); Label(V2(tx, ty + 15 * W - CapH(10 * W) / 2), s, 10 * W, 0.22, Hot(id) ? C_WHITE : C_HOT); Hit(id, V2(tx - 6 * W, ty), V2(LabelW(s, 10 * W, 0.22) + 12 * W, 30 * W)); }
};
void(float x0, float y0, float k) TcThread = {      // from its portrait down to its replies', an elbow into each
	local float i, lx, top, end, j, cy, d, ax, r, t;
	i = to_i[k]; d = tc_dep[i]; lx = x0 + d * 54 * W + 20 * W; top = y0 + to_top[k] + 58 * W; end = top; r = 14 * W; t = 1.75 * W;
	for (j = k + 1; j < to_n && tc_dep[to_i[j]] > d; j++) {
		if (tc_dep[to_i[j]] != d + 1) continue;
		cy = y0 + to_top[j] + 34 * W; ax = x0 + (d + 1) * 54 * W; Clip(V2(lx - t / 2 - 1, cy - r), V2(ax - lx - 2 * W, r + t)); Nine(V2(lx - t / 2, cy + t / 2 - 2 * r), V2(ax - lx + r, 2 * r), r, "rim-white", C_BOXRIM, 1); ClipEnd(); end = cy - r;
	}
	if (end > top) Fill(V2(lx - t / 2, top), V2(t, end - top), C_BOXRIM, 1);
};
float(float id) MrSaid = {
	local float s, i, n, c;
	s = Get(strcat("/api/matches/", ftos(id), "/comments"), 30); n = J(D(s), "comments"); c = 0; for (i = 0; i < JLen(n); i++) if (!JF(JAt(n, i), "deleted")) c++; return c;
};
float(float x0, float y, float w) MrComments = {
	local float s, k, open, top;
	if (tc_for != mr_id) { tc_for = mr_id; tc_got = -1; tc_reply = 0; tc_pick = 0; tc_shut = " "; FldSet("mcmt", ""); FldSet("mrep", ""); }
	s = Get(strcat("/api/matches/", ftos(mr_id), "/comments"), 30); y = MrHeading(x0, y, w, "COMMENTS", mr_said ? ftos(mr_said) : "");
	if (!D(s)) { Box(V2(x0, y), V2(w, FETCH), C_BOX); Fetching(V2(x0, y), V2(w, FETCH), s, "THE COMMENTS"); return y + FETCH; }
	TcLayout(s, w); open = TcOpen(); tc_pick_seen = 0;
	if (!open) { Nine(V2(x0, y), V2(w, 72 * W), RAD, "rim-border", C_WHITE, 1); LabelIn(V2(x0, y), V2(w, 72 * W), tc_closed ? "COMMENTS ARE CLOSED ON THIS MATCH" : "SIGN IN TO COMMENT ON THIS MATCH", 10 * W, 0.2, CENTER, C_DIM); y += 72 * W; }
	else { Face(V2(x0, y + 18 * W), 40 * W, me_avatar, 0); TcBox(V2(x0 + 56 * W, y), w - 56 * W, "mcmt", "Say something about the match...", 0); y += 118 * W; }
	y += 18 * W; if (!to_n) { BodyIn(V2(x0, y + 30 * W), V2(w, CapH(13 * W)), tc_closed ? "No comments." : "No comments yet. Be the first to say something about the match.", 13 * W, CENTER, C_DIM); return y + 80 * W; }
	for (k = 0; k < to_n; k++) TcThread(x0, y, k);
	for (k = 0; k < to_n; k++) { top = y + to_top[k]; if (top + to_h[k] > 0 && top < CH) TcComment(x0, top, w, k, open); }
	TcPicker(); return y + to_total;
};

// --- pressed
string() TcStale = { return strcat("/api/matches/", ftos(mr_id), "/comments"); };
void(float reply) TcSend = {
	local string f;
	f = reply ? "mrep" : "mcmt"; if (Fld(f) == "" || (reply && !tc_reply)) return;
	Send("POST", TcStale(), strcat("{\"body\":\"", Esc(Fld(f)), "\"", strcat(reply ? strcat(",\"parent_id\":", ftos(tc_reply)) : "", "}")), TcStale(), ""); FldSet(f, ""); FldFocus(""); tc_pick = 0; if (reply) { tc_reply = 0; tc_dirty = 1; } Sound("confirm");
};
void(float i, float k) TcReact = {      // k's yours already: taken back
	local string p;
	p = strcat("/api/comments/", ftos(tc_id[i]), "/reaction"); if (JS(tc_node[i], "my_reaction") == em_code[k]) Send("DELETE", p, "null", TcStale(), ""); else Send("PUT", p, strcat("{\"emoji\":\"", em_code[k], "\"}"), TcStale(), "");
};
float() CommentsEsc = { if (tc_pick && scr == SCR_MATCH) { tc_pick = 0; return 1; } return 0; };
float(float k, string s, float f) CommentsPress = {
	local float v, i;
	local string t, c;
	if (k < MP_UP || k > MP_PSHUT) return 0;
	if (k == MP_UP || k == MP_DOWN) { v = k == MP_UP ? 1 : -1; if (JF(tc_node[f], "my_vote") == v) v = 0; Send("PUT", strcat("/api/comments/", ftos(tc_id[f]), "/vote"), strcat("{\"value\":", ftos(v), "}"), TcStale(), ""); }
	else if (k == MP_REPLY) { FldSet("mrep", ""); if (tc_reply == tc_id[f]) tc_reply = 0; else { tc_reply = tc_id[f]; FldFocus("mrep"); } tc_dirty = 1; }
	else if (k == MP_FOLD) { t = strcat(" ", ftos(tc_id[f]), " "); if (TcShut(tc_id[f])) tc_shut = strreplace(t, " ", tc_shut); else tc_shut = strcat(tc_shut, ftos(tc_id[f]), " "); tc_dirty = 1; }
	else if (k == MP_RX) TcReact(f, stof(s));
	else if (k == MP_ADD || k == MP_SMILE) { v = k == MP_ADD ? tc_id[f] : f; tc_pick = tc_pick == v ? 0 : v; tc_pick_t0 = ui_t; tc_pick_seen = 1; if (f == -2) FldFocus("mrep"); else if (k == MP_SMILE) FldFocus("mcmt"); }
	else if (k == MP_DEL) { if (tc_armed == tc_id[f] && ui_t - tc_armed_at < 3) { Send("DELETE", strcat("/api/comments/", ftos(tc_id[f])), "null", TcStale(), ""); tc_armed = 0; Sound("back"); return 1; } tc_armed = tc_id[f]; tc_armed_at = ui_t; }
	else if (k == MP_POST || k == MP_RPOST) { TcSend(k == MP_RPOST); return 1; }
	else if (k == MP_CANCEL) { tc_reply = 0; tc_dirty = 1; Sound("back"); return 1; }
	else if (k == MP_PSHUT) tc_pick = 0;
	else if (k == MP_PICK) {
		if (tc_pick < 0) { t = tc_pick == -1 ? "mcmt" : "mrep"; c = Fld(t); i = strlen(c); c = strcat(c, (i && substring(c, i - 1, 1) != " ") ? " " : "", ":", em_code[f], ": "); if (strlen(c) <= 500) FldSet(t, c); FldFocus(t); }
		else { i = TcOf(tc_pick); if (i >= 0) TcReact(i, f); }
		tc_pick = 0;
	}
	Sound("tick"); return 1;
};
