// matchset.qc -- SET UP YOUR QUAKE's MATCHMAKING: where you're matched, all of it, as the website's settings have it: your
// account's, nothing of it in the config, so with a SAVE of its own. On the left your continent and your max ping; on the right
// your ping to each server there, as the matchmaker reads it, and your choice for each: AUTO (your max ping decides), ALWAYS or
// NEVER. What's changed shows at once in the list (a server you couldn't be put on dims) and is saved with SAVE, the choices for
// other continents' servers kept. RE-MEASURE measures your ping again and saves it. After pages/qwl_page_setup_servers.c.

const float MS_CONT = 233, MS_PICK = 234, MS_SAVE = 235, MS_AGAIN = 236;
const float MS_CAP = 195;       // (SuDrag's)
const float MF_LIST = 7;        // (SuWheel's)
const float MF = 32;
string mf_cont, mf_always, mf_never, mf_err; float mf_cap, mf_touched, mf_owner, mf_save, mf_again;      // the form; mf_save: 0 nothing, 1 on its way, 2 saved, 3 refused (mf_err)
string mf_rg[MF], mf_via[MF], mf_key; float mf_ms[MF], mf_n, mf_got;                                      // your ping to each there, the lowest first (-1 none)

float(string r) MfChoice = { return SetHas(mf_never, r) ? 2 : SetHas(mf_always, r) ? 1 : 0; };
float(float ms, string r) MfOpen = { local float c; c = MfChoice(r); if (c) return c == 1; return ms >= 0 && ms <= mf_cap; };
float() MfLocked = { return mf_save == 1 || q_state != Q_IDLE || api_token == ""; };
void() MfEnter = { mf_touched = 0; mf_again = 0; mf_save = 0; mf_err = ""; su_whs[MF_LIST] = 0; su_whp[MF_LIST] = 0; };
void() MfSync = {      // the account's own till it's touched
	if (mf_owner != me_id) { MfEnter(); mf_owner = me_id; } if (mf_touched) return;
	mf_cont = api_continent; mf_cap = bound(CAP_MIN, me_cap, CAP_MAX); mf_always = me_always; mf_never = me_never;
};
void() MfTouch = { mf_touched = 1; mf_save = 0; };
void(float s) MfTake = {      // a newer answer: its servers in order
	local float a, b, i, k, n, v; local string r;
	if (mf_got == doc_got[s] && mf_key == doc_key[s]) return; mf_got = doc_got[s]; mf_key = doc_key[s]; mf_n = 0; a = J(D(s), "servers"); n = JLen(a);
	for (i = 0; i < n && mf_n < MF; i++) {
		b = JAt(a, i); r = JS(b, "region"); if (!Clean(r, "_-") || strlen(r) > 15) continue; v = Nil(J(b, "ms")) ? -1 : JF(b, "ms"); if (v < 0 || v > 9999) v = -1;
		k = mf_n; mf_n++; while (k > 0 && v >= 0 && (mf_ms[k - 1] < 0 || mf_ms[k - 1] > v)) { mf_rg[k] = mf_rg[k - 1]; mf_ms[k] = mf_ms[k - 1]; mf_via[k] = mf_via[k - 1]; k--; }
		mf_rg[k] = r; mf_ms[k] = v; mf_via[k] = JS(b, "via");
	}
};

// --- WHERE YOU'RE MATCHED

float() MfNone = {      // nowhere you could be put, though there's something to go by
	local float i, known; known = 0;
	for (i = 0; i < mf_n; i++) { if (MfOpen(mf_ms[i], mf_rg[i])) return 0; if (mf_ms[i] >= 0 || MfChoice(mf_rg[i]) == 2) known = 1; }
	return known;
};
void(vector p, vector z) MfWhere = {
	local float x, y, w, u, lock, on, id; local vector q, c; local string s;
	Box(p, z, C_BOX); Head(p + V2(28 * W, 28 * W), "WHERE YOU'RE MATCHED", 20 * W, C_WHITE); x = p_x + 28 * W; y = p_y + 64 * W; w = z_x - 56 * W; lock = MfLocked();
	Label(V2(x, y), "REGION", 11 * W, 0.3, C_FG2); y += 26 * W; if (ContChips(V2(x, y), 34 * W, 12 * W, mf_cont, lock, MS_CONT, 0) < 0) { TBody(); TextIn(V2(x, y), V2(w, 34 * W), cch_failed ? "Couldn't get the servers." : "Finding the servers...", 13 * W, LEFT, C_DIM); } y += 48 * W;
	y += Para(V2(x, y), "You're only matched with players in the same region.", 13 * W, w, 20 * W, C_DIM) + 34 * W;
	Label(V2(x, y), "MAX PING", 11 * W, 0.3, C_FG2); y += 26 * W; q = V2(w - 86 * W, 34 * W); on = 0; id = 0;
	if (!lock) { on = SuDrag(MS_CAP, V2(x, y), q); id = DYN + act_n - 1; if (on) { u = CAP_MIN + floor(DragU() * (CAP_MAX - CAP_MIN) + 0.5); if (u != mf_cap) { mf_cap = u; MfTouch(); } } }
	HeadIn(V2(x, y), V2(w, 34 * W), strcat(ftos(mf_cap), " MS"), 20 * W, RIGHT, C_WHITE); CapTrack(V2(x, y + 14 * W), V2(q_x, 6 * W), (mf_cap - CAP_MIN) / (CAP_MAX - CAP_MIN), on || (id && Hot(id)), lock); y += 44 * W;
	y += Para(V2(x, y), "You're matched on servers you ping at or below your max. Higher finds matches faster.", 13 * W, w, 20 * W, C_DIM) + 34 * W;
	if (MfNone()) Para(V2(x, y), "No server is open to you with these settings, so you can't be matched. Raise your max ping or set a server to Always.", 14 * W, w, 20 * W, C_GOLD);
	q = V2(x, p_y + z_y - 70 * W); if (lock || !mf_touched) ButtonOff(0, q, V2(180 * W, 42 * W), mf_save == 1 ? "SAVING..." : "SAVE", 0); else Button(Do(MS_SAVE, "", 0), q, V2(180 * W, 42 * W), BTN_PRIMARY, "SAVE");
	s = ""; c = C_DIM; if (mf_save == 3) { s = mf_err; c = C_LOSS; } else if (mf_save == 2) { s = "Matchmaking settings saved."; c = C_WIN; } else if (q_state != Q_IDLE) s = "You can't change these while you're searching or in a match."; else if (mf_touched && !mf_save) s = "Not saved yet.";
	x += 198 * W; w -= 198 * W; if (s != "") Para(V2(x, q_y + (42 * W - ParaH(s, 13 * W, w, 20 * W)) / 2 + 4 * W), s, 13 * W, w, 20 * W, c);
};

// --- YOUR PING TO EACH SERVER

void(vector p, vector z) MfAgain = {      // RE-MEASURE at the card's top right (p, z: its head), how it went before it
	local float id, w, on; local vector b; b = V2(p_x + z_x - 170 * W, p_y); on = (ping_phase || again_st == 1);
	if (on) ButtonOff(0, b, V2(170 * W, z_y), "MEASURING...", 0); else if (MfLocked()) ButtonOff(0, b, V2(170 * W, z_y), "RE-MEASURE", 0); else Button(Do(MS_AGAIN, "", 0), b, V2(170 * W, z_y), BTN_MUTED, "RE-MEASURE");
	w = z_x - 186 * W; if (!mf_again || again_cont != mf_cont) return; if (again_st == 2) LabelIn(p, V2(w, z_y), "UPDATED", 11 * W, 0.3, RIGHT, C_WIN); if (again_st != 3) return;
	TBody(); BodyIn(p, V2(w, z_y), Fit(again_err, 12 * W, w), 12 * W, RIGHT, C_LOSS); id = Do(A_NONE, "", 0); Hit(id, p, V2(w, z_y)); Tip(id, again_err);
};
void(vector p, vector z, float i, float lock) MfRow = {
	local float w, o, x, cy, r, id; local string s, a, rg; rg = mf_rg[i]; cy = p_y + z_y / 2; Card(p, z, '0.0784 0.0824 0.0980', 1); w = PickW("AUTO|ALWAYS|NEVER", 34 * W); r = p_x + z_x - 10 * W - w;
	o = PushA(MfOpen(mf_ms[i], rg) ? 1 : 0.45); Flag(V2(p_x + 18 * W, cy), 15 * W, SrvCC(rg)); x = p_x + 50 * W; s = City(rg); if (s == "") s = "Unknown city";
	a = mf_via[i] == "" ? "" : strcat("via ", mf_via[i]); if (!MfChoice(rg) && mf_ms[i] > mf_cap) a = a == "" ? "over your max" : strcat("over your max, ", a);
	w = r - 152 * W - x; TBody(); s = Fit(s, 15 * W, w); TextAt(V2(x, a == "" ? cy - CapH(15 * W) / 2 : cy - 3 * W - CapH(15 * W)), s, 15 * W, C_WHITE); if (a != "") { a = Fit(a, 12 * W, w); TextAt(V2(x, cy + 6 * W), a, 12 * W, C_FG2); }
	if (mf_ms[i] >= 0) HeadIn(V2(r - 140 * W, p_y), V2(120 * W, z_y), strcat(ftos(ceil(mf_ms[i])), " MS"), 16 * W, RIGHT, C_WHITE); else BodyIn(V2(r - 140 * W, p_y), V2(120 * W, z_y), "no reading", 13 * W, RIGHT, C_DIM); PopA(o);
	id = ui_inert; if (lock) ui_inert = 1; x = DYN + act_n; pick_soft = 1; PickRow(V2(r, cy - 17 * W), 34 * W, "AUTO|ALWAYS|NEVER", MfChoice(rg), MS_PICK, rg); ui_inert = id;
	if (Hot(x)) Tip(x, "Your max ping decides"); else if (Hot(x + 1)) Tip(x + 1, "Play here whatever ping we measured"); else if (Hot(x + 2)) Tip(x + 2, "Never play here");
};
void(vector p, vector z, float s) MfServers = {
	local float i, y, w, h, mx, lock; local vector l; local string t; w = z_x - 56 * W; lock = MfLocked(); t = "The measured ping can be off. Auto follows your max ping. Set a server to Always if you know you ping fine there, or to Never if you don't want to play on it.";
	Box(p, z, C_BOX); Head(p + V2(28 * W, 28 * W), "YOUR PING TO EACH SERVER", 20 * W, C_WHITE); MfAgain(V2(p_x + 28 * W + w * 0.45, p_y + 15 * W), V2(w * 0.55, 36 * W));
	h = ParaH(t, 13 * W, w, 20 * W); Para(V2(p_x + 28 * W, p_y + z_y - 28 * W - h), t, 13 * W, w, 20 * W, C_DIM); l = V2(p_x + 28 * W, p_y + 64 * W); h = z_y - 64 * W - 28 * W - 16 * W - h;
	if (!mf_n) { TBody(); TextAt(l + V2(0, 10 * W), doc_st[s] == 3 ? "Couldn't load your pings." : doc_st[s] == 2 ? "No servers are up here right now." : "Loading your pings...", 13 * W, C_DIM); return; }
	mx = max(0, mf_n * 60 * W - 6 * W - h); SuWheel(MF_LIST, l, V2(w, h), mx); Clip(l, V2(w, h)); y = l_y - su_whp[MF_LIST];
	for (i = 0; i < mf_n; i++) { if (y + 54 * W >= l_y && y <= l_y + h) MfRow(V2(l_x, y), V2(w - (mx > 0 ? 16 * W : 0), 54 * W), i, lock); y += 60 * W; } ClipEnd(); Thumb(l + V2(w - 6 * W, 0), V2(4 * W, h), su_whp[MF_LIST], mx);
};

void(vector p, vector z) MatchSet = {
	local float w, o, s; MfSync(); s = Get(strcat("/api/pings/mine?continent=", mf_cont), 60); MfTake(s); PingWant(); w = (z_x - 22 * W) * 0.4;
	o = PushA(HeadIn_(0, 0, 0.6)); MfWhere(p, V2(w, z_y)); PopA(o); o = PushA(HeadIn_(1, 0.05, 0.6)); MfServers(p + V2(w + 22 * W, 0), V2(z_x - w - 22 * W, z_y), s); PopA(o);
};

// --- pressed

void() MfSave = {
	mf_save = 1; mf_err = ""; Call(RQ_MMSAVE, "POST", "/api/me/matchmaking", strcat("{\"continent\":\"", mf_cont, "\",\"ping_cap_ms\":", ftos(mf_cap), strcat(",\"allowed_regions\":", SetJson(mf_always), ",\"blocked_regions\":", SetJson(mf_never), "}")));
};
void(float ok, float d, string err) MfSaved = {      // what came of it
	if (!ok) { mf_save = 3; mf_err = err == "" ? "Couldn't save your settings - try again" : err; return; }
	TakeWay(d); mf_save = 2; mf_touched = 0;
};
float(float k, string s, float f) MatchSetPress = {
	if (k == MS_AGAIN) { mf_again = 1; PingAgain(mf_cont); }
	else if (k != MS_CONT && k != MS_PICK && k != MS_SAVE) return 0;
	else if (MfLocked()) return 1;
	else if (k == MS_CONT) { if (mf_cont == s) return 1; mf_cont = s; su_whs[MF_LIST] = 0; su_whp[MF_LIST] = 0; MfTouch(); }
	else if (k == MS_SAVE) MfSave();
	else { if (MfChoice(s) == f) return 1; MfTouch(); mf_always = SetDrop(mf_always, s); mf_never = SetDrop(mf_never, s); if (f == 1) mf_always = strcat(mf_always, s, "|"); else if (f == 2) mf_never = strcat(mf_never, s, "|"); }
	Sound("tick"); return 1;
};
