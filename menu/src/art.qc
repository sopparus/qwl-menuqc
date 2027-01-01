// Made by tools/lod.py: how big a picture is and the smallest copy of it there is (pic_n: 2, 4, 8, 16: that part of its size; 0: none).
float pic_w, pic_h, pic_n, pic_in;      // pic_w 0: not one of these; pic_in 1: opaque to its edge
void(float w, float h, float n, float in) PicIs = { pic_w = w; pic_h = h; pic_n = n; pic_in = in; };
void(string n) PicKind = {
	local float c; pic_w = 0; pic_n = 0; pic_in = 0; c = str2chr(n, 0) * 256 + str2chr(n, 1);
	if (c == 26979) { if (substring(n, 0, 5) == "icon-") PicIs(96, 96, 8, 0); return; }
	if (c == 26220) { if (substring(n, 0, 5) == "flag-") PicIs(64, 40, 4, 1); return; }
	if (c == 29801) { if (substring(n, 0, 5) == "tier-") PicIs(260, 260, 8, 0); return; }
	if (c == 24950) { if (substring(n, 0, 12) == "avatar-atlas") PicIs(2048, 1024, 8, 0); return; }
	if (c == 25705) { if (substring(n, 0, 4) == "disc") PicIs(256, 256, 16, 0); return; }
	if (c == 25455) { if (substring(n, 0, 7) == "covers/") PicIs(600, 800, 8, 1); return; }
	if (c == 28001) { if (substring(n, 0, 8) == "mapshot/") PicIs(1280, 720, 16, 1); else if (substring(n, 0, 8) == "mapcard/") PicIs(640, 360, 8, 1); else if (substring(n, 0, 8) == "mastery/") PicIs(128, 128, 8, 0); return; }
	if (c == 25185) { if (substring(n, 0, 7) == "banner/") PicIs(256, 384, 16, 0); return; }
	if (c == 28780) { if (substring(n, 0, 17) == "play/paint-white-") PicIs(512, 208, 2, 1); else if (substring(n, 0, 15) == "play/paint-rise") PicIs(512, 300, 2, 1); else if (substring(n, 0, 11) == "play/squad-") PicIs(768, 576, 8, 1); else if (substring(n, 0, 5) == "play/") PicIs(512, 768, 8, 1); return; }
	if (c == 26226) { if (substring(n, 0, 7) == "frames/") PicIs(256, 256, 8, 0); return; }
	if (c == 29285) { if (substring(n, 0, 6) == "react/") PicIs(72, 72, 8, 0); else if (substring(n, 0, 23) == "relics/beta-tester-turn") PicIs(3360, 4092, 2, 0); else if (substring(n, 0, 7) == "relics/") PicIs(471, 720, 4, 0); return; }
	if (c == 25965) { if (substring(n, 0, 6) == "emoji/") PicIs(72, 72, 8, 0); return; }
	if (c == 24931) { if (substring(n, 0, 4) == "ach/") PicIs(128, 128, 8, 0); return; }
	if (c == 26996) { if (substring(n, 0, 6) == "items/") PicIs(256, 256, 8, 0); return; }
	if (c == 29544) { if (substring(n, 0, 5) == "shop-") PicIs(96, 96, 8, 0); else if (substring(n, 0, 6) == "shade-") PicIs(64, 1024, 0, 1); return; }
	if (c == 27759) { if (substring(n, 0, 15) == "logo-mark-white") PicIs(356, 375, 16, 0); return; }
	if (c == 29301) { if (substring(n, 0, 4) == "rune") PicIs(99, 128, 8, 0); return; }
	if (c == 28530) { if (substring(n, 0, 7) == "orb-hud") PicIs(256, 128, 4, 0); else if (substring(n, 0, 8) == "orb-ring") PicIs(1024, 512, 4, 0); return; }
	if (c == 29548) { if (substring(n, 0, 10) == "slant-cap-") PicIs(96, 256, 16, 0); return; }
	if (c == 26209) { if (substring(n, 0, 11) == "facet-soft-") PicIs(634, 565, 4, 0); else if (substring(n, 0, 6) == "facet-") PicIs(1024, 887, 4, 0); return; }
	if (c == 29556) { if (substring(n, 0, 17) == "stage-poly-facets") PicIs(1856, 856, 4, 0); else if (substring(n, 0, 10) == "stage-poly") PicIs(600, 430, 4, 1); return; }
	if (c == 25711) { if (substring(n, 0, 8) == "dot-tile") PicIs(256, 256, 4, 0); return; }
	if (c == 29289) { if (substring(n, 0, 8) == "ring-arc") PicIs(2112, 1920, 4, 0); return; }
	if (c == 29807) { if (substring(n, 0, 16) == "topbar-play-aura") PicIs(704, 348, 2, 0); else if (substring(n, 0, 11) == "topbar-play") PicIs(553, 197, 2, 0); else if (substring(n, 0, 11) == "topbar-home") PicIs(136, 112, 2, 0); else if (substring(n, 0, 16) == "tourn/stage-mono") PicIs(1920, 760, 0, 1); else if (substring(n, 0, 12) == "tourn/stage-") PicIs(1920, 860, 0, 1); else if (substring(n, 0, 6) == "tourn/") PicIs(600, 760, 4, 0); return; }
	if (c == 29281) { if (substring(n, 0, 9) == "ramp-down") PicIs(8, 512, 0, 1); else if (substring(n, 0, 7) == "ramp-up") PicIs(8, 512, 0, 1); else if (substring(n, 0, 5) == "ramp-") PicIs(512, 8, 0, 1); else if (substring(n, 0, 4) == "ramp") PicIs(8, 512, 0, 1); return; }
	if (c == 26743) { if (substring(n, 0, 5) == "hwash") PicIs(512, 8, 0, 1); return; }
	if (c == 30327) { if (substring(n, 0, 5) == "vwash") PicIs(8, 512, 0, 1); return; }
	if (c == 27753) { if (substring(n, 0, 9) == "line-fade") PicIs(1024, 4, 0, 1); else if (substring(n, 0, 10) == "light-band") PicIs(64, 256, 0, 1); return; }
	if (c == 26476) { if (substring(n, 0, 9) == "glow-line") PicIs(128, 24, 0, 1); else if (substring(n, 0, 10) == "glow-white") PicIs(256, 160, 0, 1); return; }
	if (c == 25189) { if (substring(n, 0, 5) == "beam-") PicIs(48, 256, 0, 1); return; }
};
