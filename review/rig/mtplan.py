"""mtplan.py: of all that mtlist.py found, what there's reason to press: the bar's once, of rows alike the first and the last; settings' rows are mtset.py's -> run/mt/plan.json"""
import json, glob, collections
from rig import Q
def plan():
    L = {}; [L.update(json.load(open(f))) for f in sorted(glob.glob(str(Q/'run/mt/list-*.json')))]; out = []; bar = set()
    for p, r in L.items():
        if p.startswith('settings all') and p != 'settings all 7': continue
        by = collections.OrderedDict()
        for h in r['h']:
            if h['y'] < 66 and h['name'] != 'A_TAB' and p not in ('home . 0 friends', 'home . 0 news', 'home . 0 bell', 'home . 0 orb'):
                k = (h['name'], h['f'], h['s']); 
                if k in bar: continue
                bar.add(k); by[k] = [h]; continue
            if h['name'] == 'A_TAB':      # (a page's tabs are on all its views)
                k = ('A_TAB', p.split()[0], (p.split() + ['.'])[1], h['f'], p.split('.')[0] if h['f'] >= 100 else '')
                if k in bar: continue
                bar.add(k); by[k] = [h]; continue
            uniq = h['name'].split('/')[0] in ('A_PLAYER', 'A_MATCH', 'SP_ITEM', 'PP_ITEM', 'SU_GLY', 'PP_REL', 'CP_MAP', 'PC_PLAY', 'PC_RX', 'PC_PICK', 'P_NROW', 'P_NX', 'P_FADD', 'P_CHAT', 'P_FDEL', 'MP_UP', 'MP_DOWN', 'MP_REPLY', 'MP_RX', 'MP_ADD', 'MP_DEL', 'P_SDAY', 'SU_VAL', 'SP_ACT', 'A_DEMO', 'MP_WATCH', 'MP_MAP', 'SU_CTL', 'CP_ASK', 'HE_PART', 'A_REEL', 'P_LPAGE', 'A_NONE')
            by.setdefault((h['name'],) if uniq else (h['name'], h['f'], h['s'], h['lab'] if h['name'] == 'A_GO' else ''), []).append(h)
        for k, hs in by.items():
            for h in ([hs[0]] if len(hs) == 1 else [hs[0], hs[-1]]): out.append(dict(view=p, **h))
    return L, out
if __name__ == '__main__':
    L, out = plan(); json.dump(out, open(Q/'run/mt/plan.json', 'w')); c = collections.Counter(o['view'].split()[0] for o in out); print(len(L), 'views', sum(len(r['h']) for r in L.values()), 'buttons ->', len(out), dict(c)); print(collections.Counter(o['name'] for o in out).most_common(70))
