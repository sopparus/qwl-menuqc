// What the engine gives a MenuQC module, as far as this menu uses it.
#pragma flag enable lo
#pragma flag enable iffloat
#pragma forcecrc 10020
#pragma warning disable F302
entity self;
float time, frametime;
void end_sys_globals;
.float chain;
void end_sys_fields;

void(string s, ...) print = #4;
void(string s, ...) localcmd = #13;
float(string n) cvar = #14;
void(string n, string v) cvar_set = #15;
string(float f) ftos = #17;
string(string s) precache_sound = #29;
float(float f) floor = #35;
float() random = #12;
float(float f) ceil = #36;
float(float f) fabs = #18;
float(float f) sin = #38;
float(float f) cos = #39;
float(float f) sqrt = #40;
void(string n, string v, float flags) registercvar = #42;
float(float a, float b) min = #43;
float(float a, float b) max = #44;
float(float lo, float v, float hi) bound = #45;
float(float a, float b) pow = #46;
float(string n, float mode) fopen = #48;
void(float f) fclose = #49;
string(float f) fgets = #50;
void(float f, string s) fputs = #51;
float(string s) strlen = #52;
string(string a, string b, ...) strcat = #53;
string(string s, float at, float n) substring = #54;
float(string s) stof = #21;
float(string s) tokenize = #58;
string(float n) argv = #59;
float() clientstate = #62;
string(float slot, string k) getplayerkeyvalue = #348;    // (an ezQuake without it: checkbuiltin says 0)
string(string k) serverkey = #354;
void(string sample, optional float chan, optional float vol) localsound = #65;
string(string sample) precache_sound = #29;
vector() getmousepos = #66;
float(optional float timer) gettime = #67;
string(string n) cvar_string = #71;
float(string n) cvar_type = #495;      // bit 1: there is one
float(string s, string sub, optional float from) strstrofs = #221;
float(string s, float i) str2chr = #222;
void(float mode, optional string img, optional vector hot_and_scale) setcursormode = #343;
float() isdemo = #349;
void(string n, optional string d) registercommand = #352;
string(string n, optional float f) precache_pic = #452;
float(vector p, string pic, vector z, vector rgb, float a, float flag) drawpic = #456;
float(vector p, vector z, vector rgb, float a, float flag) drawfill = #457;
void(float x, float y, float w, float h) drawsetcliparea = #458;
void() drawresetcliparea = #459;
vector(string pic) drawgetimagesize = #460;
void(vector p, vector z, string pic, vector sp, vector sz, vector rgb, float a, float flag) drawsubpic = #469;
void(float w, vector a, vector b, vector rgb, float al, optional float flag) drawline = #466;
string(float key, optional float map, optional float mod) getkeybind = #342;
void(float key, string cmd, optional float map, optional float mod) setkeybind = #630;
string(string n) cvar_defstring = #482;
string(string n) cvar_description = #518;
vector(float mode, optional float full) getresolution = #608;      // the display's sizes, smallest first; -1 the desktop's
string(float key) keynumtostring = #609;
float(string name) stringtokeynum = #614;
string(string cmd, optional float map) findkeysforcommand = #610;
float(string s, string sep, ...) tokenizebyseparator = #479;
string(float c, ...) chr2str = #78;
string(string s) strtolower = #480;
string(string s) strtoupper = #481;
string(string find, string rep, string s) strreplace = #484;
string(string s) uri_escape = #510;
float(string url, float id, string type, string data) uri_post = #513;
float(string url, float id) uri_get = #513;
float(float f, string data, float size) fwrite = #0:fwrite;      // (size an int, as URI_Get_Callback gives it)
void(float d) setkeydest = #601;
float() getkeydest = #602;
float(float fld, float host) gethostcachenumber = #621;
string(float fld, float host) gethostcachestring = #612;
float(float type) gethostcachevalue = #611;
void() resethostcachemasks = #615;
void(float mask, float fld, string str, float op) sethostcachemaskstring = #616;
void() resorthostcache = #618;
void(optional float purge) refreshhostcache = #620;
float(string key) gethostcacheindexforkey = #622;
string(string fmt, ...) sprintf = #627;
void(float t, string s) clipboard_set = #0:clipboard_set;
void(float t) clipboard_get = #0:clipboard_get;
float(__variant f) checkbuiltin = #0:checkbuiltin;
float(string url) openurl = #0:openurl;                 // (an ezQuake without it: checkbuiltin says 0. Only in m_keydown, once a press)
void() raisewindow = #0:raisewindow;
void() flashwindow = #0:flashwindow;                     // (an ezQuake without it: checkbuiltin says 0)
// A node is an opaque number: it's only ever handed back (its bits are an int's).
float(string s) json_parse = #0:json_parse;
void(float node) json_free = #0:json_free;
float(float node) json_get_float = #0:json_get_float;
string(float node) json_get_string = #0:json_get_string;
float(float node, string n) json_find_object_child = #0:json_find_object_child;
float(float node) json_get_length_raw = #0:json_get_length;
float(float node, float i) json_get_child_at_index = #0:json_get_child_at_index;
float(float node) json_get_value_type_raw = #0:json_get_value_type;
float(float i) itof = #0:itof;
float(float f) ftoi = #0:ftoi;

// files found, characters of the player's charset, and a small scene of the game's models
float(string a, string b) strcasecmp = #229;
float(string pattern, float flags, float quiet) search_begin = #74;
void(float h) search_end = #75;
float(float h) search_getsize = #76;
string(float h, float n) search_getfilename = #77;
string(float h, float n) search_getfilemtime = #0:search_getfilemtime;
float(vector p, float c, vector z, vector rgb, float a, float flag) drawcharacter = #454;
.vector origin, angles, mins, maxs, colormod;
.float skin, frame, frame2, lerpfrac, alpha, colormap, renderflags, modelindex;
.string model;
entity() spawn = #22;
void(entity e, string m) setmodel = #90;
void(string m) precache_model = #91;
void() clearscene = #300;
void(entity e) addentity = #302;
float(float prop, ...) setproperty = #303;
void() renderscene = #304;
vector(float prop) getproperty = #309;
