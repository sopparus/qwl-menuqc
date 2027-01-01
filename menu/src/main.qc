// The QWLeague menu: queueing and matches in a MenuQC module. The menu's opened as any is (togglemenu,
// ESC); a match found opens it by itself.

float vid_known;
float pre_at, tick_was, mock_done, clock_at;
const float PRE_N = 80;
string(float i) Preload = {                // read ahead, one a frame, as big as they'll be shown (LodArt): nothing stalls when it's first needed
	local float m, h, tw; local string s; tw = (CW - 182 * W) / 4 * 0.58; h = 84 * W;      // (PLAY's tiles; then the card of a match found)
	if (i >= 31 && i < 62) { i -= 31; tw = 240; h = 190; }
	if (i < 16) { m = Mod(i, 4); i = floor(i / 4); h *= 1.9 * (m == 3 ? 4 / 3 : 2 / 3); if (i) h *= m == 0 ? 1.10 : m == 3 ? 1.35 : 1.18; else h *= m == 0 ? 1.3 : m == 2 ? 1 : 1.15; return PicArt(ArtPic(m, i), h); }
	i -= 16; if (i < 14) return PicArt(strcat("play/paint-white-", substring(ftos(100 + i), 1, 2)), tw);
	i -= 14; if (!i) return PicArt("play/paint-rise", tw);
	i -= 32; s = Part("summary-ground|logo-big|vs-mark|vs-mark-white|shade-top|lb-frame-band|lb-frame-dark|glow-white|fuse-flare|light-band|ring-soft", i); if (s != "") return Art(s);
	s = Part("glow-white|fuse-flare|light-band|ring-soft|beam-up|beam-down", i - 11); return s == "" ? "" : strcat("gfx/qwl/add/", s, ".png");
};

// the menu's own settings, kept: an engine's config only has the engine's
string pr_was; float pr_at;
const float PREFS = 18;
string(float i) PrefName = { return Part("qwl_menu_sounds|qwl_mouse_dpi|qwl_orb_intro|qwl_hero|qwl_voice_hud|hud_voice_align_x|hud_voice_align_y|hud_voice_pos_x|hud_voice_pos_y|hud_voice_item_opacity|qwl_voice_was|qwl_voice_volume|qwl_sysmsg|qwl_ambience|qwl_ui_scale|hud_orb_pos_x|hud_orb_pos_y|hud_orb_scale", i); };      // (a new one last: a file has them in this order)
string() PrefsNow = { local float i; local string s; s = ""; for (i = 0; i < PREFS; i++) s = strcat(s, cvar_string(PrefName(i)), "\n"); return s; };
void() PrefsRead = {
	local float f, i; local string s; f = fopen("qwleague_prefs.txt", 0);
	if (f >= 0) { for (i = 0; i < PREFS; i++) { s = fgets(f); if (s && strlen(s) < 12 && Clean(s, ".-")) cvar_set(PrefName(i), s); } fclose(f); } pr_was = PrefsNow();
};
void() PrefsKeep = { local float f; local string s; if (ui_t < pr_at) return; pr_at = ui_t + 1; s = PrefsNow(); if (s == pr_was) return; pr_was = s; f = fopen("qwleague_prefs.txt", 2); if (f < 0) return; fputs(f, s); fclose(f); };

void() m_init = {
	local float f, i;
	registercvar("qwl_fly", "", 0); registercvar("qwl_flying", "", 0); registercvar("qwl_who", "", 0); registercvar("qwl_end", "", 0); registercvar("qwl_tab", "", 0); registercvar("qwl_left", "", 0); registercvar("qwl_phase", "", 0); registercvar("qwl_cprint", "", 0); registercvar("qwl_ours", "", 0);
	SetupInit(); registercvar("qwl_watch", "", 0); registercvar("qwl_api", "https://qwleague.com", 0);
	registercvar("qwl_menu_sounds", "1", 0); registercvar("qwl_orb_intro", "", 0); registercvar("qwl_noorb", "0", 0); registercvar("qwl_nosplash", "0", 0); registercvar("qwl_hero", "0", 0); registercvar("qwl_sysmsg", "", 0); registercvar("qwl_ambience", "1", 0); registercvar("qwl_ui_scale", "0.78", 0); VhInit(); ObInit(); PrefsRead(); he_worn = bound(0, cvar("qwl_hero"), 2); he_try = -1; he_touch = -100;
	registercommand("qwl_mock"); registercommand("qwl_signout"); registercommand("qwl_dt"); registercommand("qwl_saved"); registercommand("qwl_go"); registercommand("qwl_voice_mutetoggle"); registercommand("qwl_voice_deafentoggle");
	api_base = ""; api_for = ""; api_token = ""; api_tag = ""; api_me = ""; api_crowd = ""; old_say = ""; old_do = ""; old_at = ""; api_continent = ""; si_error = ""; si_code = ""; si_url = "";
	me_name = ""; me_avatar = ""; me_country = ""; ss_server = ""; ss_token = ""; ss_route = ""; fr_say = ""; ping_on = ""; ping_for = ""; ping_error = ""; ss_route_name = "DIRECT";
	SideColours(); rt_mine = ""; ar_tour = ""; ss_region = "";
	ss_status = ""; ss_end_title = ""; ss_end_body = ""; oc_kick = ""; oc_title = ""; oc_body = ""; alert = "";
	for (i = 0; i < MODES; i++) st_recent[i] = "";
	for (i = 0; i < HITS; i++) hit_flash[i] = -9;
	if (cvar_string("scr_scoreboard_posx") == "20000") { CvarPut("scr_scoreboard_posx", "0"); CvarPut("scr_scoreboard_fadescreen", "0"); }      // (kept so by a client that went down under a map's end)
	GmLoad(); mm_enabled = 1; api_retry = 0; art_tile = -1; ui_t = 10; menu_t0 = 10; col_t0 = 0; ig_t0 = 0;
	f = fopen("qwleague_menu.txt", 0);
	if (f >= 0) {
		api_token = fgets(f);
		if (!api_token || !Clean(api_token, "._-")) api_token = "";
		api_for = fgets(f); if (!api_for) api_for = "";
		fclose(f);
	}
	AvatarTable(); QwColours(); scr = SCR_HOME; cu_try = -1; tip_on = ""; tip_ask = ""; ItemsRead();
	drop_on = ""; cu_mode = ""; cu_ask = ""; cu_maps = ""; cu_q = ""; cu_typed = ""; po_note = ""; over = ""; over_was = ""; fld_on = ""; pg_arg = ""; dr_labels = ""; sn_was = ""; fr_find = ""; fr_q = ""; ch_name = "";
	registercvar("qwl_now", "", 0); an_live = 1;
	last_t = time; frame_t = last_t; join_sv = ""; join_via = ""; spec_was = "";
	print("QWLeague menu loaded\n");
};
float sb_off; string sb_x, sb_fade;
void(float on) Rankings = {      // ezQuake's own scoreboard off the screen's side (0), as it was (1): at an intermission nothing else hides it
	if (on != sb_off) return; sb_off = !on;
	if (!on) { sb_x = cvar_string("scr_scoreboard_posx"); sb_fade = cvar_string("scr_scoreboard_fadescreen"); }
	CvarPut("scr_scoreboard_posx", on ? sb_x : "20000"); CvarPut("scr_scoreboard_fadescreen", on ? sb_fade : "0");
};
void() m_shutdown = { Rankings(1); Gamma(0); };

float lit_n, lit_id[32];
void() Lights = {      // what's under the pointer lights up, what was goes out: only those lit are gone through (this is every frame)
	local float i, n, id, k;
	for (i = 0; i < lit_n && lit_id[i] != hit_now; i++) {}
	if (hit_now && i == lit_n) {
		if (lit_n == 32) { hit_k[lit_id[0]] = 0; for (i = 1; i < 32; i++) lit_id[i - 1] = lit_id[i]; lit_n = 31; }
		lit_id[lit_n] = hit_now; lit_n++;
	}
	n = 0;
	for (i = 0; i < lit_n; i++) {
		id = lit_id[i]; k = Ease(hit_k[id], id == hit_now, ui_dt, 16); if (id != hit_now && k < 0.002) { hit_k[id] = 0; continue; }
		hit_k[id] = k; lit_id[n] = id; n++;
	}
	lit_n = n;
};
float ours_was, sp_was;
void() MatchClears = {      // a match of yours: whatever's over the menu goes, the ready check can't wait (said before its server's joined: these disconnect)
	if (rp_st) RpStop(); if (pg_play) PotgEnd(); WtStop(); PvEnd();
	over = ""; over_was = ""; over_k = 0; drop_on = ""; ch_peer = 0; op_bind = -1; op_drag = -1; su_wait = 0; FldFocus("");
};
void() Tick = {
	local float now, s;
	now = time; ui_dt = bound(0, now - frame_t, 0.1); frame_t = now; TimeGoes();
	PhaseTick(); LeftTick();
	if (ui_t >= clock_at) { clock_ok = ui_t < clock_at + 5; clock_at = ui_t + 15; localcmd("set qwl_now $dateiso\n"); }      // (there next frame: one read long ago isn't gone by)
	else { clock_ok = 1; if (docs_late) DocsLate(); }
	s = q_state;
	ApiTick(); PrefsKeep(); Ambience(menu_open); if (menu_open) SndWarm();
	if (menu_open && me_state && !mocked) NotesWatch();
	CustomRead(); ScrollStep();
	MatchTick();
	if (q_state != tick_was) {
		if (q_state >= Q_FOUND && q_state < Q_OVER && (tick_was < Q_FOUND || tick_was == Q_OVER)) { scr = SCR_PLAY; if (!(q_state == Q_FOUND && !menu_open && !mocked && clientstate() == 2 && ReadyLeft() < 120)) MenuShow(1); }      // (playing somewhere: FoundHud says it, the keys still the game's. Not a tournament's half an hour)
		else if (tick_was == Q_FOUND && q_state > Q_FOUND && q_state <= Q_LOBBY) MenuShow(1);      // (readied elsewhere)
		else if (tick_was == Q_READY && away_id == ss_id && ss_id && q_state >= Q_FOUND && q_state <= Q_INGAME) {      // stepped out of it, and everyone's in: back for the vote (or your ready turned down)
			away_id = 0; if (q_state != Q_FOUND || clientstate() != 2) { over = ""; over_was = ""; over_k = 0; scr = SCR_PLAY; MenuShow(1); }
		}
		if (q_state == Q_INGAME && OnServer() && !join_shut && !mocked) MenuShow(0);
		if (q_state == Q_INGAME) menu_t0 = ui_t;
		if (q_state == Q_OVER) { scr = SCR_PLAY; af_down = (!mocked && OnServer() && SvKey("qwl_epilogue") != ""); MenuShow(!af_down); }      // (KTX has the game go on a few seconds, slowed: the word over it, yours to walk about in)
		tick_was = q_state;
	}
	if (oc_up) { oc_up = 0; MenuShow(1); }
	if (over == "quit" && (!menu_open || scr == SCR_SIGNIN)) { over = ""; over_was = ""; over_k = 0; }      // (not waiting there for you)
	if (join_shut && ui_t - join_at > 0.5 && (InGame() || (ui_t - join_at > 12 && OnServer() && SvKey("constate") == ""))) {      // its map's up: its way in, once; then the game has the screen
		join_shut = 0;
		if (q_state == Q_INGAME && !mocked && drawn_t0 > 0 && in_for != ss_id) IntroStart(1); else MenuShow(0);
	}
	if (OnServer() != ours_was) { ours_was = OnServer(); cvar_set("qwl_ours", ours_was ? "1" : ""); }
	Gamma(menu_open && !pv_on);      // (its preview is of your own look)
	Rankings(!((menu_open || af_down) && !mocked && !wt_on && (ig_t0 || q_state == Q_OVER) && OnServer() && cvar_string("qwl_left") == ""));      // (under a map's end; a server with our client QC, csqc/match.qc, has seen to it)
	IntroTick(); FlyTick();
	WatchTick(); PotgTick();
	ReplayTick();
	if (menu_open) Lights();
};

// a menu too old for the brain: nothing else till there's a new one in its place, as the client's own update has it (never over a game or a match)
float() OldUp = { return old_say != "" && sp_done && clientstate() != 2 && q_state <= Q_SEARCH; };
float old_t0;
void() OldDraw = {
	local float h1, h2, w;
	if (!OldUp()) { old_t0 = 0; return; }
	if (!old_t0) old_t0 = ui_t;
	hit_next = 0; act_n = min(act_n, 440); w = 580 * W; h1 = ParaH(old_say, 19 * W, w, 28.5 * W); h2 = ParaH(old_do, 19 * W, w, 28.5 * W);
	dg_hold = 1; DlgBtn(Do(A_OLD, "", 0), BTN_PRIMARY, (old_copied && ui_t - old_copied < 2) ? "COPIED" : CanOpen() ? "OPEN THE BROWSER" : "COPY THE ADDRESS"); DlgBtn(Do(A_OLD, "", 1), BTN_MUTED, "QUIT");
	DialogBegin(w, h1 + h2 + 14 * W + CapH(14 * W), "QWLEAGUE UPDATE", "UPDATE REQUIRED", C_ACCENT, Clamp01((ui_t - old_t0) / 0.3)); dg_hold = 0;
	Para(dg_p, old_say, 19 * W, w, 28.5 * W, C_FG); Para(dg_p + V2(0, h1), old_do, 19 * W, w, 28.5 * W, C_FG);
	BodyIn(dg_p + V2(0, h1 + h2 + 14 * W), V2(w, 16 * W), old_at, 14 * W, LEFT, C_ACCENT);
	DialogEnd();
};
void() OfflineStrip = {      // over the foot while it can't be reached
	local vector p;
	local float o, x;
	off_k = Ease(off_k, api_down && !mocked, ui_dt, 8); if (off_k < 0.01) return;
	o = PushA(off_k); p = V2(CW / 2 - 280, PB - 54 + (1 - OutCubic(off_k)) * 54);
	Pic(p, V2(1, 1), "glow-white", 0); PicT(p - V2(40, 24), V2(640, 90), "glow-white", C_LOSS, 0.14); Card(p, V2(560, 42), Mix(C_LOSS, C_BG, 0.86), 1);
	PicT(p + V2(14, 11), V2(20, 20), "icon-offline", C_LOSS, 1); Button(H_RETRY, p + V2(442, 7), V2(104, 28), BTN_MUTED, "TRY NOW");
	LabelIn(p + V2(48, 0), V2(300, 42), "CAN'T REACH QWLEAGUE", 12, 0.2, LEFT, C_WHITE); x = p_x + 48 + LabelW("CAN'T REACH QWLEAGUE", 12, 0.2) + 22;
	Spinner(x, p_y + 21, 8, C_WHITE); BodyIn(V2(x + 15, p_y), V2(200, 42), "Reconnecting...", 12, LEFT, C_FG2); PopA(o);
};
string wa_was; float mock_ph;
void() Watch = {      // the tests': the cvars named in qwl_watch, printed as they change
	local string s, o; local float i, n; s = cvar_string("qwl_watch"); if (s == "") return; n = tokenize(s); o = "";
	for (i = 0; i < n; i++) { tokenize(s); o = strcat(o, " ", strcat(argv(i), "=", cvar_string(argv(i)))); }
	o = strcat(o, " page=", ftos(scr), strcat(".", ftos(pg_tab[scr]), " over=", over)); if (o != wa_was) { wa_was = o; print(strcat("watch", o, "\n")); }
};
void(vector vid, vector px) m_draw = {
	local string s; local float in;
	ui_h = 720 / bound(0.5, cvar("qwl_ui_scale"), 1.25); ui_v = vid_y / ui_h; CH = ui_h; CW = vid_x / ui_v; PB = CH - (SysUp() ? FOOT : 0);
	ui_px = px_y / ui_h;
	Tick(); FlyCam(); SetupFrame(); Watch(); sg_was = sg_on; sg_on = 0; lc_on = 0;      // (what's drawn this time says so)
	ui_alpha = 1; ui_add = 0; ui_inert = 0; tx_on = 0; clip_on = 0; clip_n = 0; hit_next = 0; act_n = 0;
	ui_mouse = getmousepos();
	PointerOff(((rp_st == RP_OPEN || rp_st == RP_ON) ? rp_vis < 0.3 : (pg_play || in_on || in_black || ig_t0 || mock_done || (wt_on && wt_ph) || (q_state == Q_OVER && af_ph < 2) || (sp_at && !sp_done && !sp_out && scr != SCR_SIGNIN))) ? 1 : 0);      // (a view with the whole screen has none, nothing to press on it)

	if (pg_play) { PotgDraw(); return; }
	if (rp_st == RP_OPEN || rp_st == RP_ON) { ReplayDraw(); TipDraw(); if (hit_next != hit_now) hit_now = hit_next; return; }
	if (in_on) { IntroDraw(); return; }
	if (in_black == 1) { in_black = 0; Fill('0 0 0', V2(CW, CH), C_BLACK, 1); return; }
	if (in_black) { in = 1 - (ui_t - in_blk0) / 0.45; if (in > 0) { Fill('0 0 0', V2(CW, CH), C_BLACK, in); return; } in_black = 0; }
	if (WatchDraw()) { if (hit_next != hit_now) hit_now = hit_next; return; }
	if (mock_done) { MapDone(); mock_done = ig_t0 != 0; return; }
	if (ig_t0) { MapDone(); if (ig_t0) return; }
	if (af_down && q_state == Q_OVER) { tab_dn = cvar_string("qwl_tab") == "1" ? 1 : 0; Result(); if (af_ph) { af_down = 0; tab_dn = 0; MenuShow(1); } return; }
	if (!menu_open) { OrbHud(); CountHud(); VoiceHud(); FoundHud(); return; }
	if (pre_at < PRE_N) { s = Preload(pre_at); pre_at++; if (s != "") precache_pic(s); }
	if (q_state == Q_OVER) { if (mock_ph && af_q0 == q_state_t0) { AfTo(mock_ph); mock_ph = 0; } Result(); }
	else if (WayIn() ? away_id != ss_id : join_shut && q_state == Q_INGAME && ui_t - join_at < 12) JoinBand(9, "ENTERING GAME", Stalled());
	else if (scr == SCR_SIGNIN) { GroundAt(scr, '0 0 0'); Ground(gr_hue, gr_was, ui_t - gr_in); SignInDraw(); }
	else {
		if (!(q_state == Q_LOBBY && away_id != ss_id && ui_t - rm_in > 1.4)) {
			if (scr == SCR_PLAY && q_state == Q_INGAME && !WayIn()) Room();
			else {
				GroundAt(TabOf(scr), scr == SCR_PLAY ? ModeRGB(mode_pick) : pg_ground);
				if (scr == SCR_SETUP && ui_t - pv_hole < 1 && clientstate() == 2) PvGround(); else if (scr != SCR_HOME) Ground(gr_hue, gr_was, ui_t - gr_in);
				in = OutCubic(Clamp01((ui_t - menu_t0) / 0.12)); if (scr == SCR_PLAY) { GroundStage(OutCubic(Clamp01((ui_t - menu_t0 - 0.28) / 0.7))); in = PushA(in); PlayPage(); PopA(in); } else { pg_ground = '0 0 0'; he_st = Ease(he_st, HeroOn() && scr == SCR_PROFILE && pg_tab[scr] == PF_CUSTOM && pg_sub[scr] == 1, ui_dt, 5); if (he_st > 0.01) GroundStage(he_st); in = PushA(in); PageDraw(); PopA(in); SubGround(); }
			}
			QueueBox(); OutcomeNotice();
			SubNav(); if (scr == SCR_SETUP && pg_tab[SCR_SETUP] != SU_MATCH) SuRow();      // (nothing on MATCHMAKING is the config's)
			TopBar();      // (PLAY's light falls on the tabs)
			DropsEnd();
			SystemMessage(); OfflineStrip();
			Overlay();
		}
		else OfflineStrip();
		OfferDraw(); ReadyModal(); OutcomeDraw();
	}
	OldDraw();
	if (ch_mock || wh_mock) CountHud(); if (vo_mock == 2) VoiceHud();
	if (mocked != sp_was) { sp_was = mocked; if (!sp_mock) sp_done = 1; } if (cvar("qwl_nosplash")) sp_done = 1; SplashDraw();
	SuLoadBox(); Handoff(); TipDraw();
	if (hit_next != hit_now) { if (hit_next > H_BACK && hit_next != hit_hush) Sound("hover"); hit_now = hit_next; }
	Ahead();
};

void(float id) Press = {
	if (id <= H_BACK) { drop_on = ""; if (over == "") FldFocus(""); return; }
	hit_flash[id] = ui_t;
	if (id >= DYN) { DynPress(id); return; }
	if (id == H_PLAY) { if (scr != SCR_PLAY) Go(SCR_PLAY, ""); }
	else if (id == H_GEAR) { if (scr == SCR_SETUP) { if (!SetupBack()) GoBack(); } else if (scr == SCR_SETTINGS) GoBack(); else Go(SCR_SETTINGS, ""); }
	else if (id == H_RETRY) { local float ri; for (ri = 0; ri < DOCS; ri++) if (doc_st[ri] == 3) doc_at[ri] = -99; AskState(RQ_NOW, 0); Sound("tick"); }
	else if (id == H_QUEUE) {
		if (q_state == Q_SEARCH) QueueCancel();
		else if (away_id == ss_id && ss_id) { away_id = 0; if (WayIn() && Off()) { join_tries = 0; Join(); } }      // back to the way in (given up on: in again)
		else if (OnServer()) { if (ph_now == PH_WARM && !rc_ready) RoomPress(RC_CMD, "ready", 0); MenuShow(0); }
		else { join_tries = 0; Join(); }
	}
	else if (id == H_READY) Ready();
	else if (id == H_DECLINE) Decline();
	else if (id == H_AWAY) StepAway();
	else if (id == H_QUIT) OverSet("quit");
	else if (id == H_QUITYES) QuitNow();
	else if (id == H_OUTCOME) OutcomeDone();
	else if (id == H_NEXT) AfNext(K_ENTER);
	else if (id == H_REPORT) { id = ss_report; Sound("confirm"); MatchDone(); Go(SCR_MATCH, ftos(id)); }
	else if (id == H_REQUEUE) { id = ss_mode + (ss_qp ? QP : 0); Sound("confirm"); MatchDone(); menu_t0 = ui_t; QueueToggle(id); }
	else if (id == H_POTG) PotgPlay();
	else if (id == H_COPY) { if (si_state == 3) { si_state = 0; si_error = ""; SignInStart(); } else { if (!WebOpen(si_url)) si_copied = ui_t; Sound("tick"); } }
	else if (id == H_SIGNOUT) { Sound("back"); SignOut(); }
	else if (id >= H_TILE && id < H_TILE + MODES) { if (mode_pick != id - H_TILE) Sound("tick"); mode_pick = id - H_TILE; }
	else if (id >= H_CARD && id < H_CARD + 2) QueueToggle(mode_pick + (id > H_CARD ? QP : 0));
	else if (id >= H_PICK && id < H_PICK + POOL) Vote(id - H_PICK, 1);
	else if (id >= H_BAN && id < H_BAN + POOL) Vote(id - H_BAN, -1);
};


void(string n) FieldEnter = { if (!PagesEnter(n)) FldFocus(""); };
void(float key, float chr) m_keydown = {
	local float mode_was;
	if (key == K_TAB) tab_dn = 1;
	if (pg_play || in_on) {      // on past it
		if (key == K_ESC || key == K_ENTER || key == K_SPACE || key == K_MOUSE1) { if (pg_play) PotgEnd(); else IntroSkip(); }
		return;
	}
	if (ig_t0 && !wt_on) { if (key == K_ESC || key == K_ENTER || key == K_SPACE) MdEnd(); return; }      // a map's end left early: the game, its own board
	if (WatchKey(key)) return;
	if (OldUp() && rp_st != RP_OPEN && rp_st != RP_ON) { if (key == K_MOUSE1) Press(hit_now); else if (key == 96 || key == 126) localcmd("toggleconsole\n"); return; }
	if (SignKey(key, chr)) return; if (OutcomeKey(key)) return; if (QuitKey(key)) return;
	if (rp_st != RP_OPEN && rp_st != RP_ON && OfferKey(key)) return;
	if (ReplayKey(key, chr)) return;
	if (SettingsKey(key)) return;
	if (SetupKey(key, chr)) return;
	if (RoomKey(key, chr)) return;
	if (key == K_MOUSE1) { if (q_state == Q_OVER && af_ph == 1) AfNext(key); else Press(hit_now); return; }
	if (fld_on != "") {
		mode_was = FldKey(key, chr);
		if (mode_was == 2 && fld_on == "chat") { ChatSay(ch_peer, Fld("chat")); FldSet("chat", ""); }
		else if (mode_was == 2) FieldEnter(fld_on);
		if (mode_was) return;
	}
	if (key == K_MOUSE2) return;
	if (scr != SCR_SIGNIN && (q_state <= Q_SEARCH || Away()) && PageKey(key)) return;
	if (key == K_ESC) {
		if (q_state == Q_OVER) { if (StateAge() > 1) AfNext(K_ESC); return; }
		if (away_id != ss_id && ((q_state >= Q_FOUND && q_state <= Q_LOBBY) || WayIn())) { StepAway(); return; }      // (held to it, but not to look at it)
		if (scr != SCR_HOME && scr != SCR_SIGNIN && !(q_state == Q_INGAME && clientstate() == 2)) Go(SCR_HOME, ""); else if (clientstate() == 2) MenuShow(0); else if (scr != SCR_SIGNIN) OverSet("quit");      // (up to HOME, there back to the game, in a match at once, in none whether to quit: never the console, that's ~)
		return;
	}
	if (key == 96 || key == 126) {
		localcmd("toggleconsole\n"); return;
	}
	if (WayIn() && away_id != ss_id) { if (key == K_ENTER && join_tries > JOIN_TRIES) { join_tries = 0; Join(); } return; }
	if (q_state == Q_FOUND) { if ((key == K_ENTER || key == K_SPACE) && StateAge() > 0.9) Press(H_READY); return; }
	if (q_state == Q_OVER) { if (key == K_ENTER || key == K_SPACE) Press(H_NEXT); return; }
	if (scr != SCR_PLAY || q_state > Q_SEARCH) return;
	if (key == K_LEFT) Press(H_TILE + Mod(mode_pick + MODES - 1, MODES));
	if (key == K_RIGHT || key == K_TAB) Press(H_TILE + Mod(mode_pick + 1, MODES));
	if (key >= 49 && key < 49 + MODES) Press(H_TILE + key - 49);
	if (key == K_ENTER || key == K_SPACE) Press(H_CARD);
	if (key == K_BACK && q_state == Q_SEARCH) QueueCancel();
};
void(float key, float chr) m_keyup = { ReplayKeyUp(key); if (key == K_TAB) tab_dn = 0; if (key == K_MOUSE1) { DockUp(); he_drag = 0; op_drag = -1; su_drag = 0; } };
void(float mode) m_toggle = {
	if (pv_on) { if (mode) { pv_walk = 0; menu_open = 0; MenuShow(1); } return; }      // the preview's map loading, or walked and ESC
	if (af_down && q_state == Q_OVER) { if (mode) { AfTo(1); af_down = 0; MenuShow(1); } return; }      // ESC over the slowed end: on to its board
	if (wt_on && wt_ph == 2 && !menu_open && mode) { wt_at = min(wt_at, ui_t - 6); return; }      // over a watched match's: on to its board
	if (mode < 0) mode = !menu_open;
	MenuShow(mode);
};
void() Menu_RendererRestarted = { pre_at = 0; };

// --- made-up states, for screenshots: qwl_mock play|search|found|lobby|draw|room|mapdone|victory|defeat|aborted [n a side]

float mk_id;
void(float side) MockPlayers = {
	local float i;
	pl_us = side; pl_n = side * 2;
	for (i = 0; i < pl_n; i++) {
		pl_name[i] = i ? Part("|bps|Milton|ParadokS|Peppe|reppie|LocKtar|Blaze", i) : me_name;      // (the client's own made-up ones: its names, its faces)
		pl_elo[i] = i ? 900 + floor(Hash(mk_id * 7919 + i * 97) * 1500) : me_elo; pl_ranked[i] = 1; pl_ready[i] = i == 1; pl_me[i] = !i;
		pl_avatar[i] = i ? strcat("avatar-", ftos(1 + floor(Hash(mk_id * 7919 + i * 53) * 60))) : me_avatar; pl_cell[i] = AvatarCell(pl_avatar[i]);
	}
};
void(string s, float side) Mock = {
	local float i, m;
	mocked = 1; api_down = 0; MenuShow(1); scr = SCR_PLAY;
	if (me_state != 1 || me_name == "") { me_name = "Blaze"; me_avatar = "default-3"; me_country = "se"; me_elo = 1612; } me_state = 1; waiting_known = 1; mk_id = cvar("qwl_mock_id"); mm_enabled = 1; st_known = 1;
	for (i = 0; i < MODES; i++) { st_elo[i] = 1612 - i * 120; st_w[i] = 11 + i; st_l[i] = 10; st_rank[i] = 3 + i * 4; st_streak[i] = 2 - i; st_played[i] = i < 4; st_qwlr[i] = 1.12; st_recent[i] = "WWLWLWWLLWWLWLW"; waiting_solo[i] = i == 0 ? 3 : 0; }
	gm_n = 5; for (i = 0; i < 5; i++) { gm_won[i] = i != 2; gm_mode[i] = i == 3 ? 2 : 0; gm_score[i] = "24-11"; gm_map[i] = i == 1 ? "aerowalk" : "dm4"; }
	side = max(1, side); MockPlayers(side); ss_id = 1; ss_mode = side == 1 ? 0 : side == 2 ? 2 : 3; ss_bestof = 3; ss_qp = 0; ss_status = "active"; MatchFresh();
	ss_route_name = "DIRECT  -  24 MS"; t_ready = ui_t + 24; t_ready_win = 30; t_vote = ui_t + 40; t_vote_win = 45; picks_max = 2; bans_max = 2;
	m = tokenize("dm2 dm4 dm6 aerowalk ztndm3 bravado skull"); po_n = m;
	for (i = 0; i < m; i++) { po_map[i] = argv(i); po_pick[i] = (i == 2 || i == 3); po_ban[i] = 0; po_mine[i] = 0; po_weight[i] = po_pick[i] ? 7 : 1; }
	ChancesMoved();
	sr_n = 3; sr_map[0] = "dm6"; sr_map[1] = "aerowalk"; sr_map[2] = "dm4";
	for (i = 0; i < 3; i++) sr_win[i] = 0;
	sr_us = 0; sr_them = 0; SetState(Q_IDLE); rm_open = 0; rm_in = 0; ent_t0 = 0; menu_t0 = ui_t;
	if (s == "capoffer") { in_q[3] = 1; queued = 1; q_joined = ui_t - 12; SetState(Q_SEARCH); of_mock = 1; of_cap = 44; of_region = "de"; of_city = "Hamburg"; of_mode = "4on4"; of_others = 7; of_lobby = 8; of_text = "7 players are waiting for 4on4. Allow Hamburg (44 ms) for your next match?"; }
	if (s == "search") { in_q[0] = 1; in_q[QP] = 1; queued = 2; q_joined = ui_t - 12; SetState(Q_SEARCH); }
	if (s == "found") SetState(Q_FOUND);
	if (s == "lobby" || s == "draw") SetState(Q_LOBBY);
	RouteMock(); ss_team = 2; ss_custom = 0; ar_on = 0; sc_clans = cvar("qwl_mock_clan"); sc_nm[1] = ""; sc_nm[2] = "";
	if (sc_clans) { sc_nm[2] = "Black Book"; sc_top[2] = 12; sc_bot[2] = 13; sc_nm[1] = "Slackers"; sc_top[1] = sc_clans > 1 ? 16 : 0; sc_bot[1] = sc_clans > 1 ? 16 : 4; } SideColours(); lc_sess = -1; rc_mock = 0;
	ch_mock = 0; wh_mock = 0; if (s == "countdown") { ch_left = 0; ch_mock = ui_t; } if (s == "warm") { wh_mock = ui_t; wh_mine = side > 1; }
	old_say = s == "old" ? "A new version of the QWLeague menu is out." : ""; old_do = "Download it, put it in place of the one you have and start ezQuake again."; old_at = "https://qwleague.com/downloads";
	if (s == "splash") { sp_at = 0; sp_done = 0; sp_was = 1; sp_mock = side > 1; if (sp_mock) { scr = SCR_SIGNIN; api_token = ""; } me_state = 1; }
	if (s == "watch") { WtMock(side == 2 || side == 4, side == 3); if (side == 4) { wt_ph = 3; } }
	if (s == "voice") { vo_mock = 1; SetState(Q_LOBBY); } if (s == "voicehud") vo_mock = 2;
	if (s == "watchlive") { mocked = 0; WtStart(side); }
	if (s == "veto") { ArMock(side); rm_in = ui_t; }
	if (s == "warmup" || s == "live") { sr_win[0] = 1; sr_us = 1; ss_custom = s == "live"; rc_mock = s == "live" ? 3 : 1; SetState(Q_INGAME); }
	if (s == "draw") { drawn_t0 = ui_t + 1; rm_in = ui_t - 9; rm_open = 1; rm_t0 = ui_t - 9; rm_k = 1; }
	if (s == "room" || s == "warmup" || s == "live") { sr_map[0] = "dm3"; sr_map[1] = "dm2"; sr_map[2] = "e1m2"; }
	if (s == "room" || s == "mapdone" || s == "victory" || s == "defeat") { sr_win[0] = 1; sr_fus[0] = 30; sr_fthem[0] = 18; sr_us = 1; }
	if (s == "room") SetState(Q_INGAME);
	if (s == "mapdone") { ss_report = 231; mock_docs = 1; for (i = 1; i < pl_n; i++) pl_name[i] = Part("|Sim_A|Sim_B|Sim_C", i);  SetState(Q_INGAME); ig_map = 0; ig_t0 = ui_t; mock_done = 1; }
	if (s == "victory" || s == "defeat" || s == "rankup") { pg_for = ss_id; pg_st = PG_NONE; }
	if (s == "victory" || s == "defeat") {
		i = s == "victory"; sr_win[1] = 2; sr_them = 1; sr_fus[1] = 9; sr_fthem[1] = 14; sr_win[2] = i ? 1 : 2; sr_us += i; sr_them += !i;
		ss_status = "finished"; ss_delta = i ? 18 : -16; ss_delta_known = 1; st_elo[0] = 1712; SetState(Q_OVER); su_q_for = ss_id; su_q = i ? 1.62 : 0.84; rw_for = ss_id; rw_at = -1; rw_n = i ? 100 : 25; rw_bal = 1237 + rw_n; rw_ev = side == 2 ? "2X WEEKEND EVENT" : "";
	}
	i = cvar("qwl_mock_kind"); if (i && q_state == Q_OVER) { ss_qp = i == 1; pl_ranked[0] = (i < 2 || i > 3); su_done = i == 3; if (i == 4) { ss_end_title = "Won by forfeit"; ss_end_body = "The other side left and didn't come back in time."; } if (i == 1) { ss_bestof = 1; sr_n = 1; sr_us = 1; sr_them = 0; } }      // (a game with no rating to show: 1 Quick Play, 2 a placement, 3 the last of them; 4 a forfeit)
	if (s == "rankup") { sr_win[0] = 1; sr_fus[0] = 30; sr_fthem[0] = 18; sr_win[1] = 1; sr_fus[1] = 14; sr_fthem[1] = 9; sr_us = 2; ss_status = "finished"; ss_delta = 18; ss_delta_known = 1; st_elo[0] = 1758; SetState(Q_OVER); su_q_for = ss_id; su_q = 2.04; rw_for = ss_id; rw_at = -1; rw_n = 100; rw_bal = 1337; rw_ev = ""; }
	if (s == "board" || s == "summary" || s == "progress") { ss_report = 231; mock_docs = 1; for (i = 1; i < pl_n; i++) pl_name[i] = Part("|Sim_A|Sim_B|Sim_C", i); ss_id = 1; sr_win[0] = 1; sr_fus[0] = 30; sr_fthem[0] = 18; sr_us = 1; sr_win[1] = 1; sr_us = 2; ss_status = "finished"; ss_delta = 18; ss_delta_known = 1; SetState(Q_OVER); mock_ph = s == "board" ? 1 : s == "summary" ? 2 : 3; }
	if (s == "aborted") {      // 1 the notice, 2 the verdict in its game, 3 with a cooldown, 4 with a ban, 5 back in the queue
		SetState(side == 5 ? Q_SEARCH : Q_IDLE); q_joined = ui_t - 42; if (side == 5) { in_q[0] = 1; queued = 1; } oc_title = "Match called off"; oc_body = side == 1 ? "A player declined the ready check." : (side == 2 || side == 5) ? "Its server stopped responding." : "You didn't ready up in time."; ss_mode = 0;
		oc_kick = strcat(MatchName(), (side == 2 || side == 5) ? "  -  MAP 2 OF 3" : ""); oc_kind = side == 1 ? OC_NOTICE : OC_VERDICT; oc_at = ui_t; oc_go = 0; oc_cool = side == 3 ? ui_t + 180 : 0; oc_ban = side == 4 ? ui_t + 7500 : 0;
	}
	if (s == "intro") { SetState(Q_INGAME); ss_city = "Stockholm"; IntroStart(1); }
	if (s == "nextmap") { SetState(Q_INGAME); sr_win[0] = 1; sr_us = 1; IntroStart(2); }
	if (s == "potg") { SetState(Q_OVER); ss_status = "finished"; pg_who = "Blaze"; pg_len = 9; pg_c = 0; pg_play = PG_ON; }
	if (s == "replay") { SetState(Q_OVER); ss_status = "finished"; mocked = 2; pg_who = "stepcop"; pg_file = "data/qwl_potg.mvd.gz"; pg_from = 128; pg_len = 9; pg_st = PG_READY; PotgPlay(); }
	if (s == "signin") { scr = SCR_SIGNIN; sp_done = 1; api_token = side == 4 ? "x" : ""; si_error = side == 5 ? "That email and password don't match an account." : ""; si_state = side == 2 ? 2 : side == 3 ? 4 : 0; si_code = "K7QF-2MWD"; si_url = "https://qwleague.com/link"; }
	if (s == "settings") scr = SCR_SETTINGS;
	if (s == "page") { mocked = 0; api_booted = 1; }
	if (s == "off") { mocked = 0; api_booted = 0; me_state = 0; ss_id = 0; }
};
void(string p, string arg, float tab, string ov) GoCmd = {      // qwl_go <page> [about|-] [view] [overlay]: a page opened, for the scripts
	local float i;
	i = tokenize("signin play settings home ladder shop clans tournaments active recent schedule clips profile match clan event custom setup");
	for (i = 0; i < SCREENS; i++) if (argv(i) == p) { Go(i, arg == "." ? "" : arg); if (arg == "all") { pg_arg = ""; se_choose = 0; } pg_tab[i] = floor(tab + 0.01); pg_sub[i] = floor((tab - pg_tab[i]) * 10 + 0.5); }
	if (ov != "") OverSet(ov);
	MenuShow(1);
};
float(string line) m_consolecommand = {
	local string s;
	tokenize(line);
	if (argv(0) == "qwl_mock") { Mock(argv(1), stof(argv(2))); return 1; }
	if (argv(0) == "qwl_voice_mutetoggle") { VoMute(); return 1; } if (argv(0) == "qwl_voice_deafentoggle") { VoDeafen(); return 1; }
	if (argv(0) == "qwl_saved") { CfSaved(); return 1; }
	if (argv(0) == "qwl_go") { GoCmd(argv(1), argv(2), stof(argv(3)), argv(4)); return 1; }
	if (argv(0) == "qwl_dt") { s = argv(1); PotgAt(stof(s)); ReplayAt(stof(s)); return 1; }
	if (argv(0) == "qwl_signout") { SignOut(); return 1; }
	return 0;
};
