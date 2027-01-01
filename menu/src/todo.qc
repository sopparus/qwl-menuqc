// pages not written yet

// --- where the pages' own presses, answers and overlays go

void() PagesOver = {
	if (over_was == "quit") QuitBox(over_k);
	else if (over_was == "overlap") OverlapBox(over_k);
	else if (over_was == "rename") RenameBox(over_k);
	else if (over_was == "show") ShowRoom(over_k);
	else if (over_was == "clan") ClanAsk(over_k);
	else if (over_was == "off") CallOff(over_k);
	else if (over_was == "prac") PracBox(over_k);
	else if (over_was == "tchal") TourChal(over_k);
	else if (over_was == "toff") TourOff(over_k);
	else if (over_was == "smaps") MapsBox(over_k);
	else if (over_was == "orb") OrbBox(over_k);
	else if (over_was == "cuask") CuAsk(over_k);
	else if (over_was == "optfile") OptFileBox(over_k);
	else if (over_was == "glyphs") GlyphBox(over_k);
	else if (over_was == "suleave") SuLeaveBox(over_k);
	else if (over_was == "suname") SuNameBox(over_k);
	else if (over_was == "arlag") AlBox(over_k);
	else if (over_was == "arserv") ServBox(over_k);
	else if (over_was == "cuback") BackBox(over_k);
	else if (over_was == "optvid") OptVidBox(over_k);
};
void(string n) PagesOpt = { if (CustomOpt(n)) return; if (n == "stype") OptSet("stype_set", 1); };
void() PagesTab = { cu_try = -1; he_try = -1; sp_tier = 0; };
void(float k, string s, float f) PagesPress = {
	if (RoomPress(k, s, f)) return; if (SignPress(k, s, f)) return; if (VoicePress(k)) return; if (k == OV_GO) { OvGo(); return; }
	if (PlayPress(k, s, f)) return;
	if (CustomPress(k, s, f)) return;
	if (OrbPress(k, s, f)) return;
	if (HeroPress(k, f)) return;
	if (SettingsPress(k, f)) return;
	if (SetupPress(k, s, f)) return;
	if (MatchSetPress(k, s, f)) return;
	if (OfferPress(k, s, f)) return;
	if (ProfilePress(k, s, f)) return;
	if (ClipsPress(k, s, f)) return;
	if (ReportPress(k, s, f)) return;
	if (ShopPress(k, s, f)) return;
	if (ClansPress(k, s, f)) return;
	if (TournPress(k, s, f)) return;
	if (CommentsPress(k, s, f)) return;
};
void(float i, float ok, float d) PagesSent = {
	GlSent(i, ok); OfferSent(i);
	if (cut_st == 1 && send_then[i] == "/api/clips|/api/user/") { cut_st = ok ? 2 : 3; if (!ok) cut_err = send_err; }
};
float(string n) PagesEnter = {      // ENTER in a field: 1 it did something
	if (n == "clinv") { ClanInviteGo(); return 1; }
	if (SettingsEnter(n)) return 1;
	if (SetupEnter(n)) return 1;
	if (n == "reason") { CallOffGo(); return 1; }
	if (n == "rename") { RenameSend(); return 1; }
	if (n == "mcmt" || n == "mrep") { TcSend(n == "mrep"); return 1; }
	return 0;
};
float() PagesEsc = { return CommentsEsc(); };      // ESC shuts what's open on the page first
float(float key) PagesOverKey = { if (over == "orb") return OrbKey(key);
	if (over == "overlap" && (key == K_ENTER || key == 172)) { OvGo(); return 1; }
	if (over == "cuask" && (key == K_ENTER || key == 172)) { CustomPress(CU_GO, "yes", 0); return 1; }
	if (over == "smaps" && (key == K_LEFT || key == K_RIGHT)) { sm_tab = Mod(sm_tab + (key == K_RIGHT ? 1 : -1), max(1, JLen(J(D(Get("/api/season/maps", 600)), "modes")))); Sound("tick"); return 1; }
	if (over == "show" && (key == K_LEFT || key == K_RIGHT)) { ShowStep(key == K_LEFT ? -1 : 1); return 1; }
	if (over == "tchal" || over == "prac") {
		if (key == K_LEFT || key == K_RIGHT) { KoStep(key == K_RIGHT ? 3 : 2); return 1; }
		if (key == K_UP || key == K_DOWN) { KoStep(key == K_UP); return 1; }
		if (key == K_ENTER || key == 172) { if (over == "tchal") ChalSend(); else PracSend(); return 1; }
	}
	return 0; };      // an overlay's own
