// PLAY, signing in, settings: after the client's pages/qwl_page_play.c.

float(float v) WP = { return v * 0.855; };
float col_mode, col_prev, col_t0;          // the left column's mode, the one going, since when
float art_tile, art_t0;                    // the tile playing its art

float(float t, float at, float over) In = { return Arrive(t, at, over); };

void(float i, vector p, vector z, float t) ModeTile = {
	local float sel, k, n, y, id, on, arrive;
	local vector c;
	id = H_TILE + i; sel = mode_pick == i; k = HotK(id); c = ModeRGB(i);
	on = (sel || Hot(id));
	if (Hot(id) && art_tile != i) { art_tile = i; art_t0 = ui_t; }
	Grow(id, p, z);
	if (sel) Card(p, z, Mix(c, C_BOX, 0.5), 1); else Box(p, z, C_BOX);
	ModeArt(i, p, z, p + V2(z_x * 0.42, 0), V2(z_x * 0.58, z_y), art_tile == i ? ui_t - art_t0 : 99, !on, 1);
	n = waiting_solo[i] + waiting_qp[i];
	y = waiting_known ? (z_y - CapH(WP(26)) - WP(9) - CapH(WP(11))) / 2 : (z_y - CapH(WP(26))) / 2;
	Head(p + V2(WP(24), y), ModeLabel(i), WP(26), C_WHITE);
	if (waiting_known) Label(p + V2(WP(24), y + CapH(WP(26)) + WP(9)), strcat(ftos(n), " SEARCHING"), WP(11), 0.25, n ? C_WIN : C_DIM);
	arrive = sel ? 1 : k;
	if (arrive > 0.01) Nine(p, z, RAD, "rim-white-thick", c, arrive);
	Hit(id, p, z);
	GrowEnd();
};

// signing in: a code to type on the website, where you're signed in already
float si_copied, si_cocopied;      // the address, the code

