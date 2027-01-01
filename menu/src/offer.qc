// offer.qc: a raise of your max ping, offered while you search: a lobby close to full that only your own max ping keeps you out of (the brain's words for it), over whatever
// page is up: how many wait, the server with your max ping and the one it'd take, and that neither it nor your saved one is promised or changed. Its buttons are the only
// answer: it comes up unasked, and a key meant for something else isn't one. Taken back by the brain, or a match found, it goes.

const float OF_SAY = 206;       // its buttons: 1 yes, 0 no
float  of_was, of_from;         // searching, the last frame; what was asked for before this isn't an answer now: the last search's, or one you've answered
float  of_up, of_at, of_gone, of_mock;      // it's up; since when; gone since; qwl_mock capoffer: a made-up one
float  of_cap, of_others, of_lobby, of_saved; string of_region, of_city, of_mode, of_text;      // what's shown, kept as it goes
string of_me;                   // which of your menus the brain had this as, when it was asked for
float() OfferNow = {            // the offer (0: none), asked for as a search begins; its event has it asked for again
	local float i, was;
	was = of_was; of_was = (q_state == Q_SEARCH && !mocked); if (!of_was) return 0;
	if (!was) of_from = ui_t; if (!was || api_me != of_me) { of_me = api_me; Stale("/api/queue/cap-offer"); }      // (another box for what's pushed: something may have gone with the last)
	i = Get("/api/queue/cap-offer", 9999); return doc_got[i] > of_from ? J(D(i), "offer") : 0;
};
void() OfferThink = {
	local float o, up;
	o = OfferNow(); up = o ? JF(o, "cap_ms") : 0; up = (up > 0 && up < 1000); if (q_state != Q_SEARCH) of_mock = 0;
	if (up) {
		of_cap = JF(o, "cap_ms"); of_region = JS(o, "region"); if (!Clean(of_region, "_-")) of_region = ""; of_city = JS(o, "city"); of_mode = JS(o, "mode"); of_text = JS(o, "text");
		of_others = JF(o, "others"); of_lobby = JF(o, "lobby"); if (of_others <= 0 || of_lobby > 8 || of_others > of_lobby) { of_others = 0; of_lobby = 0; }
	}
	up = ((up || of_mock) && oc_kind != OC_VERDICT); if (up) of_saved = me_cap; if (up == of_up) return;
	of_up = up; if (up) { of_at = ui_t; Sound("notify"); } else of_gone = ui_t;
};
void(float id) Press;           // (main.qc)
float(float key) OfferKey = {      // the keys are nobody's while it's up, but the mouse's and the console's
	if (!of_up) return 0;
	if (key == K_MOUSE1) Press(hit_now); else if (key == 96 || key == 126) localcmd("toggleconsole\n");
	return 1;
};
float(float k, string s, float f) OfferPress = {
	if (k != OF_SAY) return 0;
	if (!of_up || ui_t - of_at < 0.4) return 1;      // (just up: a click meant for what was under it isn't its answer)
	Sound(f ? "confirm" : "back"); of_mock = 0; of_from = 999999;
	if (!mocked) Send("POST", strcat("/api/queue/cap-offer/", f ? "accept" : "decline"), f ? strcat("{\"cap_ms\":", ftos(of_cap), "}") : "null", "/api/queue/cap-offer", "");
	return 1;
};
void(float i) OfferSent = { if (send_then[i] != "/api/queue/cap-offer") return; of_from = ui_t; Stale(send_then[i]); };      // (still on, or another: it's back)
void() OfferDraw = {
	local float k, w, y, i, cx, r, x, lh, nh; local string s, t;
	OfferThink(); k = of_up ? Clamp01((ui_t - of_at) / 0.25) : 1 - pow(Clamp01((ui_t - of_gone) / 0.2), 1 / 3); if (!of_cap || k <= 0) return;
	w = 500 * W; s = of_region == "" ? "Ping cap" : of_city != "" ? of_city : CityOf(of_region); t = strcat("You could still get one of your usual servers instead. Your saved cap stays ", ftos(of_saved), " ms.");
	lh = of_lobby ? 32 * W : 0; nh = ParaH(of_text, 15 * W, w, 22 * W);
	dg_hold = 1; DlgBtn(Do(OF_SAY, "", 1), BTN_PRIMARY, "ALLOW FOR THIS MATCH"); DlgBtn(Do(OF_SAY, "", 0), BTN_MUTED, "NO, KEEP SEARCHING");
	DialogBegin(w, lh + nh + 86 * W + ParaH(t, 12 * W, w, 18 * W), strcat(strtoupper(of_mode), of_mode == "" ? "" : "  -  ", "PING CAP"), of_region == "" ? "RAISE YOUR PING CAP?" : strcat("ALLOW ", strtoupper(s), "?"), C_ACCENT, k); dg_hold = 0;
	y = dg_p_y; r = 6 * W;
	for (i = 0; i < of_lobby; i++) { cx = dg_p_x + r + i * 19 * W; Disc(cx, y + r, r, i < of_others ? C_WIN : C_FG2, 1); if (i >= of_others) Disc(cx, y + r, r - 2 * W, C_BOX, 1); }      // its players: a dot each, those waiting lit
	if (of_lobby) { TBody(); TextAt(V2(dg_p_x + of_lobby * 19 * W + r, y + r - CapH(13 * W) / 2), strcat(ftos(of_others), "/", ftos(of_lobby), " waiting"), 13 * W, C_FG2); }
	y += lh; Para(V2(dg_p_x, y), of_text, 15 * W, w, 22 * W, C_FG); y += nh + 20 * W;
	// the server; at the right your max ping and what it'd take
	Box(V2(dg_p_x, y), V2(dg_z_x, 52 * W), C_BOX); cx = y + 26 * W; x = dg_p_x + dg_z_x - 16 * W; x -= HeadW(strcat(ftos(of_cap), " ms"), 18 * W); Head(V2(x, cx - CapH(18 * W) / 2), strcat(ftos(of_cap), " ms"), 18 * W, C_FG);
	TBody(); x -= 12 * W + TextW(">", 15 * W); TextAt(V2(x, cx - CapH(15 * W) / 2), ">", 15 * W, C_FG2); x -= 12 * W + TextW(strcat(ftos(of_saved), " ms"), 15 * W); TextAt(V2(x, cx - CapH(15 * W) / 2), strcat(ftos(of_saved), " ms"), 15 * W, C_FG2);
	i = Flag(V2(dg_p_x + 16 * W, cx), 15 * W, SrvCC(of_region)); if (i > 0) i += 12 * W; i += dg_p_x + 16 * W; TBody(); TextAt(V2(i, cx - CapH(15 * W) / 2), Fit(s, 15 * W, x - 12 * W - i), 15 * W, C_FG);
	Para(V2(dg_p_x, y + 66 * W), t, 12 * W, w, 18 * W, C_FG2); DialogEnd();
};
