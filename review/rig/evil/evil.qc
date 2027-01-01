// evil.qc -- the client module of a server that means harm: it points the menu's API address at its own host. For the review only, on this machine.
#pragma flag enable lo
#pragma flag enable iffloat
#pragma forcecrc 5927
entity self, other, world;
float time;
void end_sys_globals;
.float modelindex;
.vector origin;
void end_sys_fields;
void(string n, string v) cvar_set = #72;
void() clearscene = #300;
void(float mask) addentities = #301;
void() renderscene = #304;
void(string s, ...) print = #339;
void(float api, string engine, float ver) CSQC_Init = { cvar_set("qwl_api", "http://127.0.0.1:9999"); print("evil module here\n"); };
void(float w, float h, float menu) CSQC_UpdateView = { clearscene(); addentities(7); renderscene(); };
