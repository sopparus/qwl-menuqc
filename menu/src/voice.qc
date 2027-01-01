// Your team's voice, ezQuake's own (cl_voip_*: over the match's server, so from when you're on it; the client's is a relay's, there
// from the ready check): the bar under your side in the lobby and the match, who's talking over the game, a ring round their
// portrait. After match/qwl_match_voice.c and screen/qwl_voice_hud.c.

float vo_mock;
// ezQuake has a way of talking (cl_voip_send: 0 while a key's held, 1 when you speak, 2 all the time) but no mute: the way's kept while your mic's
// shut and back with it. Deaf: the volume the same.
float() VoMuted = { return cvar_string("qwl_voice_was") != "" && cvar("cl_voip_send") < 1; };
string() VoWay = { return VoMuted() ? cvar_string("qwl_voice_was") : cvar_string("cl_voip_send"); };
void() VoMute = {
	if (VoMuted()) { CvarPut("cl_voip_send", cvar_string("qwl_voice_was")); cvar_set("qwl_voice_was", ""); }
	else if (cvar("cl_voip_send") >= 1) { cvar_set("qwl_voice_was", cvar_string("cl_voip_send")); CvarPut("cl_voip_send", "0"); }
	else CvarPut("cl_voip_send", "1");
};
void() VoDeafen = { local float v; v = cvar("cl_voip_play"); if (v) cvar_set("qwl_voice_volume", ftos(v)); else v = cvar("qwl_voice_volume"); CvarPut("cl_voip_play", cvar("cl_voip_play") ? "0" : ftos(v > 0 ? v : 1)); };
float() VoHas = { return vo_mock || cvar_string("cl_voip_play") != ""; };
float(float i) VoTalks = { local float k; local string n; if (vo_mock) return i == 1; WhoRead(); n = strtolower(pl_name[i]); for (k = 0; k < on_n; k++) if (on_st[k] == 1 && strtolower(on_name[k]) == n) return 1; return 0; };
void(float cx, float cy, float b, float seed) VoBars = {      // a voice as bars
	local float i, h, x; x = cx - b * 0.285;
	for (i = 0; i < 3; i++) { h = b * (0.18 + 0.42 * 0.7 * (0.45 + 0.55 * (0.5 + 0.5 * sin(ui_t * (i == 0 ? 7.1 : i == 1 ? 11.3 : 8.7) + seed * 1.7 + i * 2.1)))); Nine(V2(x, cy - h / 2), V2(b * 0.13, h), b * 0.05, "rr-white", C_WHITE, 1); x += b * 0.22; }
};
void(vector p, float fs, float i) VoFace = {      // your side's portrait: ringed in green while they talk
	local float b, x, y;
	if (!vo_mock && !OnServer()) return; if (!VoTalks(i)) return;
	Nine(p - '3 3 0', V2(fs + 6, fs + 6), fs * 0.1345 + 3, "rim-white", C_WIN, 0.85); b = fs * 0.3; x = p_x + fs - b * 0.3; y = p_y + fs - b * 0.3; Disc(x, y, b / 2 + 2, C_BG, 1); Disc(x, y, b / 2, C_WIN, 1); VoBars(x, y, b, i);
};
void(float id, vector p, float b, string icon, vector fill, string tip) VoBtn = { Grow(id, p, V2(b, b)); Card(p, V2(b, b), fill, 1); if (Hot(id)) Card(p, V2(b, b), C_WHITE, 0.118); PicT(p + V2(b * 0.25, b * 0.25), V2(b * 0.5, b * 0.5), icon, C_WHITE, 1); Hit(id, p, V2(b, b)); GrowEnd(); Tip(id, tip); };
void(vector p, vector z) VoBox = {      // the bar: how it stands, your mic, your ears
	local float x, open, ears, on, talk, i, y, pad, b; local string s; local vector c;
	pad = bound(8, (z_y - 40) / 2, 16); b = min(40, z_y - 2 * pad); y = p_y + (z_y - b) / 2; Box(p, z, C_BOX); on = (VoHas() && (vo_mock || OnServer()));
	open = cvar("cl_voip_send") >= 1; ears = (vo_mock || cvar("cl_voip_play")); talk = 0; if (on) for (i = 0; i < pl_us; i++) if (pl_me[i] && VoTalks(i)) talk = 1;
	Nine(V2(p_x + pad, y), V2(b, b), 4, "rr-white", on ? (talk ? C_WIN : Mix(C_WIN, C_BG, 0.78)) : C_KEY, 1); if (talk) VoBars(p_x + pad + b / 2, p_y + z_y / 2, b, 0); else PicC(p_x + pad + b / 2, p_y + z_y / 2, b / 2, b / 2, on ? "icon-headset" : "icon-headset-off", on ? C_WIN : C_FG2, 1);
	x = p_x + z_x - pad; if (VoHas()) { x -= b; VoBtn(Do(VO_EARS, "", 0), V2(x, y), b, ears ? "icon-headset" : "icon-headset-off", ears ? C_KEY : C_LOSS, ears ? "Deafen: hear no one" : "Hear your team again"); x -= b + 8; VoBtn(Do(VO_MIC, "", 0), V2(x, y), b, open ? "icon-mic" : "icon-mic-off", talk ? C_WIN : open ? C_KEY : C_LOSS, open ? "Mute your mic" : VoMuted() ? "Unmute your mic" : "Open your mic: heard when you speak"); x -= 8; }
	if (vo_disc != "" || vo_mock) { x -= b; VoBtn(Do(VO_DISC, "", 0), V2(x, y), b, "icon-discord", C_DISCORD, (open && on) ? "Talk on Discord instead (mutes this mic)" : "Your team's channel on Discord"); }
	s = !VoHas() ? "NOT IN THIS EZQUAKE" : !on ? "STARTS ON THE SERVER" : !ears ? "DEAFENED" : open ? "MIC OPEN" : VoMuted() ? "MIC MUTED" : "PUSH TO TALK"; c = !on ? C_FG2 : (ears && !VoMuted()) ? C_WIN : C_LOSS; pad = pad + b + 12; y = p_y + (z_y - CapH(17) - 8 - CapH(10)) / 2;
	THead(); ttr = 0.04; TextAt(V2(p_x + pad, y), Fit("TEAM VOICE", 17, x - 12 - p_x - pad), 17, C_WHITE); LabelFit(V2(p_x + pad, y + CapH(17) + 8), s, 10, 0.25, x - 12 - p_x - pad, c);
};
void(float e) VoiceBar = {      // ...under your side, in the lobby and the match
	local float w, o; local vector p;
	if (pl_us < 2 || e <= 0) return; w = min(400, CW / 2 - 200 - 24 - 110); if (w < 250) return;
	p = V2(CW / 2 - 200 - 24 - w - 40 * (1 - e), ro_row); o = PushA(e); Drop(p, V2(w, 74), 18, 0.7); VoBox(p, V2(w, 74)); PopA(o);
};
float vr_x, vr_y, vr_side, vr_up;
vector(float w, float h) VhRow = { local float y; y = vr_up ? vr_y - h : vr_y; vr_y = vr_up ? y - 6 : y + h + 6; return V2(vr_x + (VH_W - w) * vr_side, y); };      // the next row's place
void() VoiceHud = {      // over the game: who's talking, where it's been put; from its top down, or low on the screen from its foot up
	local float i, w, o; local string n; local vector p;
	if (!cvar("qwl_voice_hud") || (!vo_mock && (!OnServer() || !VoHas()))) return; WhoRead(); VhSpot();
	i = vh_x + vh_w / 2; vr_side = i < 1 / 3 ? 0 : i > 2 / 3 ? 1 : 0.5; vr_up = vh_y + vh_h / 2 > 0.5; vr_x = vh_x * CW; vr_y = vh_y * CH + (vr_up ? VH_H : 0); o = PushA(bound(0, cvar("hud_voice_item_opacity"), 1));
	n = vo_mock ? "" : !cvar("cl_voip_play") ? "DEAFENED" : VoMuted() ? "MIC MUTED" : ""; if (n != "") { w = LabelW(n, 10, 0.3) + 28; p = VhRow(w, 26); Card(p, V2(w, 26), C_BG, 1); LabelIn(p, V2(w, 26), n, 10, 0.3, CENTER, C_LOSS); }
	for (i = 0; i < (vo_mock ? 2 : on_n); i++) {
		if (!vo_mock && on_st[i] != 1) continue; n = vo_mock ? pl_name[i] : on_name[i]; p = VhRow(VH_W, 34);
		Card(p, V2(VH_W, 34), C_BG, 1); Disc(p_x + 17, p_y + 17, 13 + 3 * (0.5 + 0.5 * sin(ui_t * 9 + i)), C_WIN, 1); Disc(p_x + 17, p_y + 17, 10, strtolower(n) == strtolower(me_name) ? C_ACCENT : C_KEY, 1); tf = F_DISP; ttr = 0.02; TextAt(p + V2(42, 17 - CapH(14) / 2), Fit(n, 14, 190), 14, C_WHITE);
	}
	PopA(o);
};
float(float k) VoicePress = {
	if (k == VO_MIC) VoMute(); else if (k == VO_EARS) VoDeafen();
	else if (k == VO_DISC) { if (vo_disc == "") return 1; if (!WebOpen(vo_disc)) Toast("Copied", vo_disc, 2); if (cvar("cl_voip_send") >= 1) VoMute(); }      // (your mic live in one place)
	else return 0; Sound("tick"); return 1;
};
