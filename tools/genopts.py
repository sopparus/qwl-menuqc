#!/usr/bin/env python3
# genopts.py: ezQuake's option pages (menu_options.c) -> menu/src/opts.qc
import glob,re,os
Q=os.path.expanduser('~/qwl-menuqc'); s=open(Q+'/ezquake/src/menu_options.c').read()
s=s.replace('	ADDSET_BIND("Move Forward", "+forward"),','	ADDSET_BIND("Orb", "cmd orb"),\n	ADDSET_BIND("Move Forward", "+forward"),',1)      # (the league's own)
s=s.replace('	ADDSET_BIND	("Teamchat", "messagemode2"),','	ADDSET_BIND("Teamchat", "messagemode2"),\n	ADDSET_BIND("Push to talk", "+voip"),\n	ADDSET_BIND("Voice: mute mic", "qwl_voice_mutetoggle"),\n	ADDSET_BIND("Voice: deafen", "qwl_voice_deafentoggle"),',1)      # (voice's binds, as the league's client has them there)
s=re.sub(r'/\*.*?\*/','',s,flags=re.S)
s=re.sub(r'^\s*//.*$','',s,flags=re.M)
s=re.sub(r'#if(def _WIN32| defined)[^\n]*\n(.*?)#endif[^\n]*',lambda m:'' if 'def _WIN32' in m[1] and 'defined' not in m[1] else m[2],s,flags=re.S)
s=re.sub(r'^#(ifdef|endif).*$','',s,flags=re.M)
STR=r'"((?:[^"\\]|\\.)*)"'
en={m[1]:re.findall(STR,m[2]) for m in re.finditer(r'const char ?\*\s*(\w+)\[\]\s*=\s*\{(.*?)\};',s,re.S)}
# a row names the C variable, the menu needs the setting's own name: `cvar_t scr_fov = {"fov", ...` (fields of a struct aside)
name={}
for f in sorted(glob.glob(Q+'/ezquake-master/src/*.[ch]')):
    for m in re.finditer(r'\bcvar_t\s+([^;(]*?=\s*\{.*?\});',open(f,errors='replace').read(),re.S):
        for v in re.finditer(r'(\w+)\s*=\s*\{\s*"([^"]+)"',m[1]): name.setdefault(v[1],v[2])
pages=['player','fps','view','binds','misc','system','config']
out=[];first=[];lost=[];renamed=0
for pg in pages:
    a=re.search(r'setting sett%s_arr\[\] = \{(.*?)\n\};'%pg,s,re.S)[1]; adv=0; first.append(len(out))
    for m in re.finditer(r'ADDSET_(\w+)\s*\(((?:[^()"]|"(?:[^"\\]|\\.)*"|\([^)]*\))*)\)',a):
        t,arg=m[1],m[2]; parts=[p.strip() for p in re.findall(r'(?:"(?:[^"\\]|\\.)*"\s*)+|[^,"]+',arg) if p.strip()]
        un=lambda x:''.join(re.findall(STR,x)) if x.startswith('"') else x
        parts=[un(p) for p in parts]
        if t=='ADVANCED_SECTION': adv=1; continue
        if t=='BASIC_SECTION': adv=0; continue
        k={'SEPARATOR':'-','BOOL':'b','BOOLLATE':'b','STRING':'s','SKIN':'s','NUMBER':'n','NAMED':'m','ENUM':'e','COLOR':'c','BIND':'k','CUSTOM':'u','ACTION':'a'}[t]
        lab=parts[0]; var=parts[1] if len(parts)>1 else ''; lo=hi=st=''; x=''
        if t=='NUMBER': lo,hi,st=parts[2:5]
        if t in('BOOL','BOOLLATE','STRING','SKIN','NUMBER','NAMED','ENUM','COLOR'):
            if var in name: renamed+=name[var]!=var; var=name[var]
            else: lost.append(var)
            if var == 'qizmo_dir': continue      # (gone from ezQuake: the row set nothing)
        if t=='COLOR': lo,hi,st='-1','16','1'
        if t in('NAMED','ENUM'): x='^'.join(en[parts[2]])
        if t=='CUSTOM': x=parts[3]; var=var.replace('Read','')
        if t=='ACTION': x=parts[2] if len(parts)>2 else ''
        out.append('|'.join([k,str(adv),lab,var,lo,hi,st,x]))
first.append(len(out))
def after(label, row):      # a row of the QWLeague client's own, under one of ezQuake's
    i=next(i for i,r in enumerate(out) if r.split('|')[2]==label); out.insert(i+1,row)
    for j,f in enumerate(first):
        if f>i: first[j]=f+1
after('Primary Volume','n|0|Menu Ambience|qwl_ambience|0|1|0.05|'); after('Quality','e|0|Buffer size|s_desiredsamples||||(default)^0^128^128^256^256^512^512^1024^1024'); after('Quality','e|0|Smooth Resampling|s_linearresample||||off^0^upsampling^1^on^2')
q=lambda r:'"'+r.replace('\\"','"').replace('"','\\"')+'"'
o=['// opts.qc -- made by tools/genopts.py from ezQuake\'s own option pages (menu_options.c)',f'const float OPT_ROWS = {len(out)};','string op_row[OPT_ROWS];','float(float t) OptFirst = {'+''.join(f' if (t == {i}) return {f};' for i,f in enumerate(first))+' return OPT_ROWS; };']
for c in range(0,len(out),100): o+=['void() OptRows%d = {'%(c//100)]+[f'	op_row[{i}] = {q(out[i])};' for i in range(c,min(c+100,len(out)))]+['};']
o+=['void() OptRows = {'+''.join(f' OptRows{c//100}();' for c in range(0,len(out),100))+' };']
open(Q+'/menu/src/opts.qc','w').write('\n'.join(o)+'\n'); print(len(out),first,renamed,'renamed; not found:',lost)
