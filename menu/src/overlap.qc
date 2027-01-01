// An official game of yours near, told before a match takes you away from it: a tournament game you play in (a 1on1's you, a team mode's one
// of your clans) that kicks off within 90 minutes, or is due and not started, or is on now. Starting a search asks first, and once queued
// anyway not again for that game; the ready check says it under its strip. After match/qwl_match_overlap.c.

const float OV_AHEAD = 5400;     // within this many seconds (a series or so)...
const float OV_LATE = 7200;      // ...or due and not started, this long past its kickoff at most
const float OV_GO = 261;         // QUEUE ANYWAY
float ov_q, ov_passed, ov_at; string ov_say;      // the queue it was asked for; the game queued anyway; asked since; what it says

float(float g, float s) OvYours = {      // whether side s is you or one of your clans
	local float a, i, c;
	g = J(g, s == 1 ? "side1" : "side2"); c = JF(J(g, "player"), "user_id"); if (c) return c == me_id;
	c = JF(J(g, "clan"), "id"); if (!c) return 0;
	a = J(D(Get("/api/clans/mine", 60)), "memberships"); for (i = JLen(a) - 1; i >= 0; i--) if (JF(J(JAt(a, i), "clan"), "id") == c) return 1;
	return 0;
};
float(float s) OvFind = {      // the soonest (the schedule's soonest first), 0 none or not in yet
	local float a, i, n, g, t;
	if (!me_state || mocked) return 0;
	a = J(D(s), "items"); n = JLen(a);
	for (i = 0; i < n; i++) {
		g = JAt(a, i); if (JS(g, "type") != "official") continue;
		if (JS(g, "status") != "live") { if (JS(g, "status") != "upcoming" || Nil(J(g, "scheduled_at"))) continue; t = SecsIn(s, g, "scheduled_at"); if (t > OV_AHEAD || t < -OV_LATE) continue; }
		if (OvYours(g, 1) || OvYours(g, 2)) return g;
	}
	return 0;
};
string(float s, float g) OvWhen = {      // after its sides: "kicks off at 20:00, in 45 minutes"
	local float m;
	if (JS(g, "status") == "live") return "is being played now";
	m = ceil(SecsIn(s, g, "scheduled_at") / 60);
	return m <= 0 ? strcat("was due at ", DTime(On(g, "scheduled_at")), " and hasn't started yet") : strcat("kicks off at ", DTime(On(g, "scheduled_at")), ", in ", strcat(ftos(m), m == 1 ? " minute" : " minutes"));
};
void() OvWatch = { if (me_state && !mocked) { Get("/api/upcoming", 60); Get("/api/clans/mine", 60); } };      // (PLAY up: in before a queue is pressed)
string() OvLine = {      // the ready check's ("" none near; a tournament's own match isn't told of itself)
	local float s, g;
	if (ar_on) return "";
	s = Get("/api/upcoming", 60); g = OvFind(s); if (!g) return "";
	return strcat("Your official game, ", UpName(g, 1), " vs ", strcat(UpName(g, 2), ", ", OvWhen(s, g), ". This match may overlap it."));
};
float(float q) OvAsk = {      // a search about to start: 1 asked first
	local float s, g; local string e;
	s = Get("/api/upcoming", 60); g = OvFind(s); if (!g || (ov_passed && JF(g, "fixture_id") == ov_passed)) return 0;
	e = JS(J(g, "tournament"), "name");
	ov_say = strcat(UpName(g, 1), " vs ", UpName(g, 2), strcat(e != "" ? strcat(" (", e, ")") : "", " ", OvWhen(s, g), ". A match now may overlap it."));
	ov_q = q; ov_at = ui_t; if (over != "overlap") OverSet("overlap"); Sound("notify"); return 1;
};
void() OvGo = {      // queued anyway
	local float s, g;
	if (over != "overlap" || ui_t - ov_at < 0.4) return;      // (just up: a press meant for what was under it isn't its answer)
	s = Get("/api/upcoming", 60); g = OvFind(s); ov_passed = JF(g, "fixture_id"); OverSet(""); if (q_state == Q_IDLE) QueueStart(ov_q);
};
void(float k) OverlapBox = {
	if (q_state != Q_IDLE && over == "overlap") OverSet("");      // (a search begun meanwhile, from elsewhere)
	DlgBtn(Do(OV_GO, "", 0), BTN_PRIMARY, "QUEUE ANYWAY"); DlgBtn(Do(A_OVER, "", 0), BTN_MUTED, "CANCEL");
	DialogBegin(520 * W, ParaH(ov_say, 15 * W, 520 * W, 22 * W), "OFFICIAL GAME", "YOU HAVE A GAME COMING UP", C_GOLD, k); Para(dg_p, ov_say, 15 * W, dg_z_x, 22 * W, C_FG2); DialogEnd();
};
