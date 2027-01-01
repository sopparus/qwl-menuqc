// preview.qc -- the client QC of the setup page's own local game (qwlpreview.dat): the view where the menu says it goes.
// The menu sets qwl_pv_rect to "x y w h" while its frame is up; empty, the view is the whole screen's, as ever.
#pragma flag enable lo
#pragma flag enable iffloat
#pragma forcecrc 5927
entity self, other, world;
float time;
void end_sys_globals;
.float modelindex;
.vector origin;
void end_sys_fields;

float(string s) stof = #81;
string(string n) cvar_string = #448;
float(string s) tokenize = #441;
string(float n) argv = #442;
float(float prop, ...) setproperty = #303;
void() clearscene = #300;
void(float mask) addentities = #301;
void() renderscene = #304;

void(float api, string engine, float ver) CSQC_Init = { };
void(float w, float h, float menu) CSQC_UpdateView = {
	vector p, z;
	if (tokenize(cvar_string("qwl_pv_rect")) < 4) return;
	p_x = stof(argv(0)); p_y = stof(argv(1)); p_z = 0; z_x = stof(argv(2)); z_y = stof(argv(3)); z_z = 0;
	clearscene(); setproperty(1, p); setproperty(4, z); setproperty(19, 1); setproperty(20, 0); setproperty(21, 0);      // the crosshair and the status bar are the frame's own
	addentities(3); renderscene();
};
void(vector a, vector b, vector c, vector d) Room = { };      // never called: room at the globals' end. The compiler counts the last function's temporaries among its locals but not among the globals, and ezQuake won't have such a file
