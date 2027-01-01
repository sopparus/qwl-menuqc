"""mtdeep.py <lane>/<of> [part of a name]: whole errands, start to end, as a player does them (a real mouse, real keys), each one's outcome read off the screen, the API and the database -> run/mt/deep-<lane>.json"""
import sys, collections, sqlite3; from mt import *
lane, of = map(int, sys.argv[1].split('/')); only = sys.argv[2] if len(sys.argv) > 2 else ''; W_, H_ = 1280, 720; T = MT(lane, size=(W_, H_)); c = T.c; out = []; now = ['']
def ok(what, v, *more): out.append(dict(flow=now[0], what=what, ok=bool(v), more=' '.join(map(str, more))[:300])); print('  OK ' if v else '  FAIL', what, *([] if v else more), flush=True)
def q(s, *a):
    d = sqlite3.connect(T.db, timeout=20); r = d.execute(s, a).fetchall(); d.commit(); d.close(); return r
def scan(name, f=None, s=None, lab=None):
    v = T.dumpv(); P = v.presses(W_, H_) if v else []; return [h for h in P if (h['name'] == name or name in h['name'].split('/')) and (f is None or abs(h['f'] - f) < .01) and (s is None or s in h['s']) and (lab is None or lab.lower() in h['lab'].lower())]
def tap(name, f=None, s=None, lab=None, wait=.8, last=False):
    for t in range(6):
        h = scan(name, f, s, lab)
        if h: T.press(h[-1 if last else 0], wait); return True
        v = T.dumpv()
        if v and float(v.st['sc']) < float(v.st['max']) - 1: c.cmd(f"qwl_scroll {float(v.st['sc']) + 350}")
        c.wait(.5)
    ok(f'the button {name} {f if f is not None else ""} {s or ""} {lab or ""} is there', 0, [(h['name'], h['f'], h['lab'][:16]) for h in (T.dumpv().presses(W_, H_) or [])][:30]); T.shot(f'../mt/pic/deep-missing-{name.replace("/", "-")}'); return False
KEYS = {' ': 'space', '.': 'period', '-': 'minus', '_': 'underscore', '!': 'exclam', "'": 'apostrophe', '"': 'quotedbl', '/': 'slash', '\\': 'backslash', '|': 'bar', '%': 'percent', '$': 'dollar', ';': 'semicolon'}
SH = {c_: k for c_, k in zip('!"#$%&*()_+|:?<>@', ('1', "apostrophe", '3', '4', '5', '7', '8', '9', '0', 'minus', 'equal', 'backslash', 'semicolon', 'slash', 'comma', 'period', '2'))}
def shifted(k):
    from Xlib import X, XK; from Xlib.ext import xtest; c.key('Shift_L'); d = c.d; s = d.keysym_to_keycode(XK.string_to_keysym('Shift_L')); xtest.fake_input(d, X.KeyPress, s); d.sync(); time.sleep(.04); c.key(k); xtest.fake_input(d, X.KeyRelease, s); d.sync(); time.sleep(.04)
def typ(s): [shifted(SH[ch]) if ch in SH else shifted(ch.lower()) if ch.isupper() else c.key(KEYS.get(ch, ch)) for ch in s]; c.wait(.15)
def twice(h):      # two clicks, the pointer still between them
    from Xlib import X; from Xlib.ext import xtest; T.press(h, .35); d = c.d; xtest.fake_input(d, X.ButtonPress, 1); d.sync(); time.sleep(.12); xtest.fake_input(d, X.ButtonRelease, 1); d.sync(); c.wait(.8)
def tx(*w): v = T.dumpv(); t = ' ¤ '.join(v.texts()) if v else ''; return all(x.lower() in t.lower() for x in w)
def till(f, secs=6):
    e = time.time() + secs
    while time.time() < e:
        if f(): return True
        time.sleep(.25)
    return False
def st(k): return T.dumpv().st[k]
def pic(n): T.shot(f'../mt/pic/deep-{n}')
def friends():
    me, ax, bo = [q('select id from users where username=?', n)[0][0] for n in ('Blaze', 'Milton', 'reppie')]; now_ = int(time.time())
    q('insert into friendships (user_lo, user_hi, created_at) values (?,?,?)', min(me, ax), max(me, ax), now_); q('insert into friend_requests (from_user_id, to_user_id, status, created_at) values (?,?,?,?)', bo, me, 'pending', now_)
    n0 = q('select count(*) from friend_requests')[0][0]; T.go('home'); T.sent(); tap('A_OVER', s='friends'); pic('friends'); ok('the panel opens', st('over') == 'friends'); tap('A_FIELD', s='find'); typ('locust'); c.wait(1.2); pic('friends-search'); ok('the search finds Locust', tx('Locust'))
    if tap('P_FADD', s='Locust'): ok('the request is sent', any('/api/friends/request' in x for x in T.sent())); ok('the notice shows', till(lambda: tx('REQUEST SENT'), 3)); ok('the request is in the database', q('select count(*) from friend_requests')[0][0] > n0)
    c.key('Escape'); c.wait(.5); ok('ESC closes the panel', st('over') == '' or st('fld') == ''); T.go('home . 0 friends'); v = T.dumpv(); print('   the friends panel:', [(h['name'], h['f'], h['s'], h['lab'][:20]) for h in v.presses(W_, H_) if h['name'].startswith('P_')], v.st)
    for n, w in (('P_FOK', '/accept'), ('P_CHAT', ''), ('P_FDEL', '')):
        if n != 'P_FDEL' and scan(n): ok(f'{n}', tap(n)); T.sent()
        if n == 'P_CHAT' and scan('P_CHATSEND'):
            typ("hej 100% \"du\" \\ ;$x"); pic('chat'); T.sent(); c.key('Return'); c.wait(1); s = T.sent(); ok('the message goes with ENTER', any('POST' in x for x in s), s); ok('it shows in the chat, word for word', tx('hej 100% "du" \\ ;$x'), [x for x in T.dumpv().texts() if 'hej' in x]); tap('P_CHATBACK'); ok('back to the list', not scan('P_CHATSEND'))
        if n == 'P_FDEL' and scan(n): T.sent(); twice(scan(n)[0]); ok('the second press removes the friend', any('DELETE' in x for x in T.sent()))
def bell():
    T.go('home . 0 bell'); pic('bell'); a = scan('P_NX'); n = len(a); T.sent(); tap('P_NX'); ok('the cross removes the row', any('DELETE /api/notifications/' in x for x in T.sent())); c.wait(.8); m = q("select count(*) from notifications")[0][0] if q("select count(*) from sqlite_master where name='notifications'")[0][0] else -1; print('   rows', n, len(scan('P_NX')), m)
    r = [h for h in scan('P_NROW') if 'call' not in h['lab']]; l = r[0]['lab'] if r else ''; T.press(r[0], 1); ok('a row leads to its page', st('scr') != 'home' and st('over') == '', l, st('scr'), st('over')); T.go('home . 0 bell'); T.dumpv(); v = T.dumpv(); print('   the rest of the inbox', {h['name'] for h in v.presses(W_, H_)})
def shop():
    T.go('shop . 1'); T.sent(); it = [h for h in scan('SP_ITEM') if 'OWNED' not in h['lab']]; T.press(it[0]); pic('shop-box'); ok('the box opens', st('over') == 'show'); a = st('open'); f0 = T.dumpv().texts(); c.key('Right'); c.wait(.6); ok('right arrow: the next item', T.dumpv().texts() != f0); c.key('Left'); c.wait(.6); v = T.dumpv(); print('   the box:', [(h['name'], h['f'], h['lab'][:24]) for h in v.presses(W_, H_)]); c.key('Escape'); c.wait(.5); ok('ESC closes', st('over') == '')
def clan():
    T.go('clan 4on4/koff 0'); T.sent(); tap('A_FIELD', s='clinv'); typ('finnsinte9'); c.key('Return'); c.wait(1); ok('unknown name: an error that makes sense', any('invit' in x for x in T.sent()) and tx('no ') or tx('not found') or tx("isn't") or tx('player'), T.dumpv().texts()[-8:]); pic('clan-error'); T.go('clan 4on4/koff 0'); tap('A_FIELD', s='clinv'); typ('Locust'); tap('CP_INVITE'); s = T.sent(); ok('the invite is sent', any('POST' in x for x in s), s); pic('clan-invited')
    tap('CP_ASK', s='disband'); pic('clan-ask'); ok('DISBAND asks first', st('over') == 'clan'); v = T.dumpv(); print('   the box:', [(h['name'], h['f'], h['s'], h['lab'][:24]) for h in v.presses(W_, H_)]); c.key('Escape'); c.wait(.5); ok('ESC takes it back', st('over') == '' and not T.sent())
def prac():
    T.go('clan 4on4/koff 1'); T.sent(); v = T.dumpv(); print('   PRACS:', [(h['name'], h['f'], h['s'], h['lab'][:24]) for h in v.presses(W_, H_) if h['y'] > 60]); tap('CP_OFF'); pic('cancel'); ok('cancelling opens the box', st('over') == 'off', st('over')); typ('Ill'); T.sent(); c.key('Return'); c.wait(1.2); s = T.sent(); ok('the cancel goes with its reason', any('/cancel' in x for x in s), s); T.go('clan 4on4/koff 1'); ok('the match is gone from the list', not scan('CP_OFF'), [h['s'] for h in scan('CP_OFF')])
def tournament():
    T.go('event duel-open 0'); T.sent(); v = T.dumpv(); print('   duel-open:', [(h['name'], h['f'], h['s'], h['lab'][:24]) for h in v.presses(W_, H_) if h['y'] > 60]); 
    D_ = sqlite3.connect(T.db); D_.execute("INSERT INTO tournament_team_players (tournament_id, joined_at, team_id, user_id) SELECT f.tournament_id, 1, CASE WHEN ch.initiator_team_id = f.team1_id THEN f.team2_id ELSE f.team1_id END, (SELECT id FROM users WHERE username = 'Blaze') FROM tournament_challenges ch JOIN tournament_fixtures f ON f.id = ch.fixture_id WHERE ch.status = 'pending' LIMIT 1"); D_.commit(); D_.close()      # (the seed has nobody on a roster)
    T.go('event winter-cup 0', 2); n = len(scan('TP_ANS', 1)); tap('TP_ANS', 1); s = T.sent(); ok('ACCEPT is sent', any('POST' in x and 'tournaments' in x for x in s), s); c.wait(2); ok('the challenge is answered', len(scan('TP_ANS', 1)) < n, n, T.dumpv().texts()[:0]); pic('tournament'); tap('TP_OFF'); ok('CANCEL MATCH asks for a reason', st('over') == 'toff', st('over')); c.key('Escape'); c.wait(.4); c.key('Escape'); c.wait(.5); ok('ESC twice takes it back', st('over') == '')
def clip():
    T.go('clips . 0'); n0 = scan('PC_REN'); T.sent(); tap('PC_REN'); ok('the RENAME box', st('over') == 'rename'); [c.key('BackSpace') for _ in range(60)]; typ('New name 7'); pic('rename'); tap('PC_RENOK'); s = T.sent(); ok('PATCH is sent', any('PATCH' in x for x in s), s); c.wait(1); ok('the new name shows', tx('New name 7')); T.go('clips . 0'); ok('there when the page is opened again', tx('New name 7'))
    a = scan('PC_RX'); T.sent(); T.press(a[0], 1.2); b = scan('PC_RX'); ok('the reaction is sent', T.sent()); ok('the number changes', a[0]['lab'] != (b[0]['lab'] if b else ''), a[0]['lab'], b[0]['lab'] if b else ''); tap('PC_PICK'); pic('reactions'); v = T.dumpv(); print('   the picker:', collections.Counter(h['name'] for h in v.presses(W_, H_)), v.st['over'])
def comment():
    T.go('match 282 3'); T.sent(); tap('A_FIELD', s='mcmt'); typ('Good match 100%!'); c.key('Return'); c.wait(2.5); s = T.sent(); ok('ENTER sends', any('POST' in x for x in s), s); ok('the comment shows', tx('Good match 100%!')); pic('comment'); v = T.dumpv(); print('   my buttons:', [(h['name'], h['f'], h['lab'][:20]) for h in v.presses(W_, H_) if h['name'].startswith('MP_')])
def room():
    T.go('play', 1.5); T.sent(); tap('CU_MAKE', wait=1.5); s = T.sent(); ok('the room is made', any('/api/custom' in x for x in s), s); ok('the room shows', bool(scan('CU_GO'))); pic('custom'); v = T.dumpv(); print('   the room:', [(h['name'], h['f'], h['s'][:20], h['lab'][:24]) for h in v.presses(W_, H_) if h['y'] > 60]); T.go('home'); T.go('play', 1.5); ok('PLAY shows the room again', bool(scan('CU_GO'))); tap('CU_GO', s='leave', wait=1.2); v = T.dumpv(); print('   after LEAVE:', v.st, [(h['name'], h['s'][:20], h['lab'][:24]) for h in v.presses(W_, H_) if h['name'].startswith('CU')])
    if v.st['over']: tap('CU_GO', s='yes', wait=1.2)
    ok('the room is left', till(lambda: not scan('CU_GO')), st('scr'))
def find():
    T.go('play', 1.5); T.sent(); tap('H_CARD', wait=1.5); s = T.sent(); ok('the search goes out', any('POST' in x for x in s), s); v = T.dumpv(); ok('the menu searches', v.st['q'] == '1', v.st); pic('search'); print('   while searching:', [(h['name'], h['f'], h['lab'][:24]) for h in v.presses(W_, H_) if h['y'] < 80 or h['name'] in ('H_CARD',)][-14:]); T.sent(); tap('H_CARD', wait=1.5); s = T.sent(); ok('the same card takes it back', st('q') == '0', s, st('q'))
def colour():
    T.go('profile . 7', 1.6); pic('customize'); T.sent(); it = scan('PP_ITEM'); T.press(it[-1], 1.2); v = T.dumpv(); s = T.sent(); print('   PP_ITEM:', s, v.st, [(h['name'], h['lab'][:20]) for h in v.presses(W_, H_) if h['name'].startswith(('PP_W', 'PP_K'))]); tap('PP_WEAR'); s2 = T.sent(); ok('EQUIP is sent', s or s2, s, s2); pic('customize-after')
def outin():
    T.go('home'); c.wait(.5); v = T.dumpv(); T.go('settings', 1.2); h = scan('SG_OUT'); print('   SG_OUT is on settings:', len(h), {h['name'] for h in T.dumpv().presses(W_, H_)})
def clanyes():
    T.go('clan 4on4/koff 0'); T.sent(); tap('CP_ASK', s='captain|Milton'); ok('asks first', st('over') == 'clan' and tx('Make Milton the captain')); tap('CP_YES', wait=1.5); s = T.sent(); ok('the handover is sent', any('/transfer' in x for x in s), s); r = q("select u.username from clans c join users u on u.id=c.captain_id where c.name like 'KOFF' and c.mode='4on4'"); ok('Milton is captain in the database', r and r[0][0] == 'Milton', r); T.go('clan 4on4/koff 0'); pic('clan-member'); v = T.dumpv(); print('   as a member:', [(h['name'], h['f'], h['s'], h['lab'][:20]) for h in v.presses(W_, H_) if h['name'].startswith('CP')]); ok('the captain\'s buttons are gone', not [h for h in v.presses(W_, H_) if h['name'] == 'CP_ASK' and 'disband' in h['s']])
    if tap('CP_ASK', s='leave'): tap('CP_YES', wait=1.5); s = T.sent(); ok('LEAVE is sent', any('/leave' in x for x in s), s); T.go('clan 4on4/koff 0'); ok('not a member any more', not scan('CP_ASK'))
def pracnew():
    for cl in ('4on4/slackers', '4on4/red-alert'):
        T.go(f'clan {cl} 1', 1.6); v = T.dumpv(); B = [h for h in v.presses(W_, H_) if h['y'] > 60 and h['name'].startswith('CP')]; print('  ', cl, [(h['name'], h['f'], h['s'][:20], h['lab'][:24]) for h in B])
        T.go(f'clan {cl} 0', 1.6); v = T.dumpv(); B = [h for h in v.presses(W_, H_) if h['y'] > 60 and h['name'].startswith('CP')]; print('  ', cl, 0, [(h['name'], h['f'], h['s'][:20], h['lab'][:24]) for h in B]); ch = [h for h in B if 'prac' in h['lab'].lower() or 'chall' in h['lab'].lower()]
        if ch:
            T.sent(); T.press(ch[0], 1.2); ok('the challenge box opens', st('over') == 'prac', st('over')); pic('prac'); v = T.dumpv(); P = [h for h in v.presses(W_, H_)]; print('   the box:', [(h['name'], h['f'], h['s'][:16], h['lab'][:18]) for h in P][-40:]); a = v.texts(); c.key('Right'); c.wait(.3); c.key('Up'); c.wait(.4); ok('the arrows move the time', T.dumpv().texts() != a); c.key('Return'); c.wait(1.5); s = T.sent(); ok('ENTER sends the challenge', any('prac-challenges' in x for x in s), s, T.dumpv().texts()[-6:]); T.shot('../mt/pic/deep-prac-after'); return
    ok('there is a clan to challenge', 0)
def save():
    T.go('setup . 2', 1.5); a = T.cv('crosshair', 'fov'); tap('SU_LOOK', 23 if a['crosshair'] != '3' else 24); b = T.cv('crosshair'); ok('the crosshair changes', a['crosshair'] != b['crosshair'], a, b); c.key('Escape'); c.wait(.6); ok('ESC with changes: asks', st('over') == 'suleave', st('over')); pic('suleave'); c.key('Escape'); c.wait(.5); ok('ESC again: still on SET UP', st('over') == '' and st('scr') == 'setup', T.dumpv().st)
    T.go('setup . 2', 1.2); tap('SU_SAVE', 2); ok('the box for a name', st('over') == 'suname', st('over')); typ('Prov ett!'); pic('suname'); c.key('Return'); c.wait(.8); ok('"!" is refused: the box stays', st('over') == 'suname', st('over')); c.key('BackSpace'); c.key('Return'); c.wait(2); f = list(T.c.B.rglob('prov_ett.cfg')) + list(T.c.B.rglob('*/configs/prov*')); ok('the file is there', f, [str(x)[-60:] for x in T.c.B.rglob('*.cfg')][:12]); T.go('setup . 7', 1.5); ok('it is listed in CONFIGS', tx('prov ett')); pic('configs')
    tap('SU_LOOK' if 0 else 'SU_CFG', 100, wait=4); ok('LOAD config: the crosshair back', T.cv('crosshair')['crosshair'] == a['crosshair'], a, T.cv('crosshair')); T.go('setup . 7', 1.5); r = [h for h in scan('SU_CFG') if h['f'] >= 100]; r = [h for h in r if h['f'] == 100 + [x for x in T.dumpv().texts() if x in ('config', 'lan', 'prov ett')].index('prov ett')]; T.press(r[0], 4); ok('LOAD prov ett: the crosshair on', T.cv('crosshair')['crosshair'] == b['crosshair'], b, T.cv('crosshair')); pic('configs-loaded'); ok('the menu is up after LOAD', T.dumpv() is not None and st('scr') == 'setup')
    c.key('Escape'); c.wait(.6); ok('the question again', st('over') == 'suleave'); tap('SU_SAVE', 4, wait=2); ok('SAVE leaves the page', st('scr') != 'setup', st('scr')); T.c.close(); globals().__setitem__('c', T.start(keep=True)); ok('saved after a restart', T.cv('crosshair')['crosshair'] == b['crosshair'], b, T.cv('crosshair'))
def renamed():
    T.go('setup . 0', 1.4); T.sent(); tap('SU_GLY', 308); ok('the tag\'s box', st('over') == 'glyphs', st('over')); typ('ab'); pic('tag'); c.key('Return'); c.wait(.8); ok('the tag is set', T.cv('team')['team'] == 'ab', T.cv('team')); T.go('setup . 0', 1.4); tap('SU_GLY', 309); ok('the name\'s box', st('over') == 'glyphs'); [c.key('BackSpace') for _ in range(20)]; typ('Blaze2'); pic('name'); T.sent(); c.key('Return'); c.wait(.7); w = T.dumpv(); ok('the first ENTER asks', st('over') == 'glyphs' and not T.sent()); pic('name-ask'); c.key('Return'); c.wait(1.6); s = T.sent(); ok('the second one sends', s, s); print('   after:', T.dumpv().st['over'], T.cv('name'), q("select username, id from users where username like 'Blaze%'"), T.dumpv().texts()[-5:])
def roomfull():
    T.go('play', 1.5); tap('CU_MAKE', wait=1.8); pic('room'); done = set()
    for n in range(26):
        v = T.dumpv(); P = [h for h in v.presses(W_, H_) if h['name'].startswith('CU_') and (h['name'], h['s'] if h['name'] in ('CU_FLIP', 'CU_SEAT') else '') not in done and not (h['name'] == 'CU_GO')] if v and any(h['name'] == 'CU_GO' for h in v.presses(W_, H_)) else []
        if not P: break
        h = P[0]; done.add((h['name'], h['s'] if h['name'] in ('CU_FLIP', 'CU_SEAT') else '')); T.sent(); T.press(h, 1); w = T.dumpv(); s = T.sent(); ok(f"{h['name']} {h['f']:g} {h['s'][:20]} [{h['lab'][:20]}]", s or (w and (w.texts() != v.texts() or w.st != v.st)), s); e = c.errors(); e and ok('script errors', 0, e)
    pic('room-after'); v = T.dumpv(); G = [h for h in v.presses(W_, H_) if h['name'] == 'CU_GO']; print('   CU_GO:', [(h['s'], h['lab'][:20]) for h in G]); g = [h for h in G if h['s'] in ('askclose', 'leave')]; T.press(g[0], 1.2)
    if st('over') == 'cuask': pic('room-ask'); tap('CU_GO', s='yes', wait=1.5)
    ok('the room is closed', till(lambda: not scan('CU_GO')), st('scr'))
def rest():
    T.go('play', 1.6); ok('the ORB row opens the box', tap('PO_OPEN') and st('over') == 'orb', st('over')); T.go('play', 1.6); v = T.dumpv(); a = v.st; f = tap('PY_SERVERS', wait=1.2); w = T.dumpv(); pic('play-servers'); ok('the ping list does something', f and (w.st != a or w.texts() != v.texts()), w.st)
    T.go('clips . 0', 1.8); v = T.dumpv(); tap('PC_PICK'); pic('picker'); w = T.dumpv(); n = len(w.presses(W_, H_)) - len(v.presses(W_, H_)); ok('the picker opens', len(set(h['s'] for h in w.presses(W_, H_) if h['name'] == 'PC_RX')) >= 5, n); r = [h for h in w.presses(W_, H_) if h['name'] == 'PC_RX' and (h['f'], h['s']) not in {(x['f'], x['s']) for x in v.presses(W_, H_)}]; T.sent(); r and T.press(r[-1], 1.2); s = T.sent(); ok('a choice in the picker is sent', any('react' in x for x in s), s, r[-1:]); pic('picker-after')
    T.go('clips . 0', 1.8); v = T.dumpv(); tap('PC_PLAY', wait=1.5); w = T.dumpv(); pic('clip-without-demo'); print('   clip 0:', w and w.st, w and [x for x in w.texts() if x not in v.texts()], T.sent(True)[-4:])
    T.go('profile . 0', 1.5); v = T.dumpv(); tap('A_URL', wait=1); w = T.dumpv(); nw = [x for x in w.texts() if x not in v.texts()]; ok('EDIT PROFILE gives a notice', nw, nw); pic('notice'); x = scan('P_TOASTX'); ok('the notice has a cross', x); x and T.press(x[0], .9); ok('the cross removes it', not scan('P_TOASTX'), T.dumpv().texts()[-4:])
    T.go('recent . 0', 1.8); v = T.dumpv().texts(); c.cmd('qwl_scroll 99999'); c.wait(.8); ok('NEXT', tap('P_RPAGE', wait=1.8)); w = T.dumpv(); ok('the next page has other matches', w.texts() != v and w.st['sc'] == '0', w.st); pic('recent-2'); z = [h for h in scan('P_RPAGE') if 'PREV' in h['lab']]
    if not z: c.cmd('qwl_scroll 99999'); c.wait(.6); z = [h for h in scan('P_RPAGE') if 'PREV' in h['lab']]
    ok('PREV is there', z); z and T.press(z[0], 1.8); ok('back on the first', T.dumpv().texts()[8:40] == v[8:40] or not z)
    T.go('shop . 3', 1.8); c.cmd('qwl_scroll 99999'); c.wait(1); h = scan('SP_ITEM'); ok('the last avatar opens', h and (T.press(h[-1], .9) or st('over') == 'show')); pic('shop-last')
    T.go('home', 1); [T.http('/_ctl') for _ in range(0)]; q("delete from notifications"); c.cmd('menu_restart'); c.wait(5); T.go('home . 0 bell', 1.5, restart=False); pic('bell-empty'); ok('empty inbox inside the panel', all(947 <= t['x'] and t['x'] + t['w'] <= 1281 for t in T.dumpv().t if t['a'] > .2 and 'obbies' in t['s'] or 'tournaments land' in t['s']), [(t['s'], t['x'], t['w']) for t in T.dumpv().t if t['x'] > 850][-4:])
def news():
    b = 'An **important** paragraph that is long enough to break over several lines in the box, with [a link](https://example.com) and `code`. ' * 3 + '\n\n## Heading\n\n- a point\n- one more, 100% sure\n\n1. one\n2. two'
    for n in range(1, 7): q("INSERT INTO changelog (version, title, body, published_at) VALUES (?, ?, ?, ?)", n, f'News number {n} with a heading that is rather long', b, int(time.time()) - (7 - n) * 86400)
    c.cmd('menu_restart'); c.wait(5); T.go('home', 1.5, restart=False); pic('news-card'); T.go('home . 0 news', 2); v = T.dumpv(); ok('all the news is fetched, the newest first', tx('UPDATE 6', 'NEWS NUMBER 6'), v.texts()[-12:]); pic('news')
    a = [t['y'] for t in v.t if 'UPDATE 6' in t['s']]; c.click(640, 400, 5); c.wait(1); w = T.dumpv(); ok('the wheel scrolls', [t['y'] for t in w.t if 'UPDATE 6' in t['s']] != a); [c.key('Next') for _ in range(9)]; c.wait(1.2); ok('the last news is reached', tx('UPDATE 1')); pic('news-end'); c.key('Escape'); c.wait(.6); ok('ESC closes', st('over') == '')
def ut(names=()):      # texts off the screen or off what they're clipped by
    v = T.dumpv(); return [(t['s'][:30], round(t['x']), round(t['w'])) for t in v.t if t['a'] > .3 and t['h'] > 2 and 0 < t['y'] < H_ - 10 and t['x'] < W_ and (t['x'] < -2 or t['x'] + t['w'] > W_ + 2) and t['clip'][2] > W_]
def longnames():
    L_ = 'WWWWWWWWWWWWWWWWWWWWWWWW'; ids = [r[0] for r in q("select id from users where username != 'Blaze' order by id")]
    for n, i in enumerate(ids): q('update users set username = ? where id = ?', (chr(65 + n % 26) + chr(65 + n // 26) + L_)[:24], i)
    q("update users set username = ? where username = 'Blaze'", 'MMMMMMMMMMMMMMMMMMMMMMMM'); q("update clans set name = substr('The Extraordinarily Wide Mammoth Clan Wwww' || id, 1, 37) || (100 + id), team = substr(upper(team) || 'WWWW', 1, 4)"); q("update tournaments set name = 'The Very Long Winter Championship Number ' || id"); q("update saved_clips set title = 'WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW'")
    c.cmd('menu_restart'); c.wait(5); bad = {}
    for p in ('home', 'play', 'ladder . 0', 'clans', 'clan 4on4/koff 0', 'clan 4on4/koff 1', 'tournaments', 'event winter-cup 0', 'event winter-cup 1', 'event winter-cup 2', 'event winter-cup 5', 'event autumn-duel 3', 'recent', 'schedule', 'clips', 'profile . 0', 'profile . 1', 'profile . 6', 'match 282 0', 'match 282 1', 'match 282 2', 'match 231 1', 'home . 0 friends', 'home . 0 bell', 'settings all 7', 'setup . 0', 'shop . 1'):
        T.go(p, 1.8, restart=False); u = ut(); u and bad.update({p: u}); pic('lang-' + re.sub(r'\W+', '-', p)); e = c.errors(); e and ok('no script error on ' + p, 0, e); c.key('Escape') if len(p.split()) > 3 else 0
    ok('no text outside the screen', not bad, bad)
PG = ('home', 'ladder . 0', 'clans', 'clan 4on4/koff 0', 'tournaments', 'event winter-cup 0', 'recent', 'schedule', 'clips', 'profile Locust 0', 'match 282 0', 'shop . 1', 'active', 'home . 0 friends', 'home . 0 bell', 'home . 0 news', 'play')
def failing():
    for mode in ('err', 'garbage', 'empty'):
        T.http(f'/_ctl?mode={mode}&rate=1&only=/api/(?!me|menu)'); c.cmd('menu_restart'); c.wait(3)
        for p in PG[:15]:
            T.go(p, 1.6, restart=False); v = T.dumpv(); w = [x for x in v.texts() if re.search(r"couldn't|try|wrong|went|answer|error|again|no |yet", x, re.I)]; print('   ', mode, p, w[:5]); mode != 'empty' and ok(f'{mode}: {p} says it did not work', any('AGAIN' in x.upper() or "OULDN'T" in x.upper() or 'WRONG' in x.upper() for x in w) or p in ('home', 'play', 'home . 0 friends', 'home . 0 bell'), v.texts()[:14]); mode == 'err' and pic('fel-' + re.sub(r'\W+', '-', p)); e = c.errors(); e and ok(f'no script error: {mode} {p}', 0, e)
            if len(p.split()) > 3: c.key('Escape'); c.wait(.2)
    T.http('/_ctl?mode=err&rate=1&only=/api/(?!me|menu)'); T.go('ladder . 0', 2); r = [h for h in T.dumpv().presses(W_, H_) if 'AGAIN' in h['lab']]; T.http('/_ctl?mode=pass'); ok('TRY AGAIN is there', r); r and T.press(r[0], 2); ok('TRY AGAIN fetches', tx('GAMES PLAYED'), T.dumpv().texts()[:20])
def dropped():
    import signal; T.go('home', 2); T.pr[1].terminate(); T.pr[1].wait(); c.wait(6); pic('lost-home'); print('   home without a server:', T.dumpv().texts()[:60])
    for p in ('ladder . 0', 'play', 'profile Locust 0', 'shop . 1'): T.go(p, 2.5, restart=False); pic('lost-' + p.split()[0]); v = T.dumpv(); print('   ', p, [x for x in v.texts() if len(x) > 9][:14]); ok(f'lost: {p} says something that makes sense', re.search(r"can't|couldn't|connect|reach|offline|again|lost", ' '.join(v.texts()), re.I), v.texts()[:20])
    T.go('play', 1.5, restart=False); ok('line lost: no script errors', not (e := c.errors()), e); T.pr[1] = subprocess.Popen([sys.executable, str(Q/'review/rig/proxy.py'), str(T.port), f'http://127.0.0.1:{T.api}'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL); c.wait(9); T.go('ladder . 0', 9, restart=False); ok('recovers without a restart', tx('GAMES PLAYED'), T.dumpv().texts()[:20]); pic('lost-after')
def signout():
    r = subprocess.run([str(pathlib.Path.home()/'qwleague/backend/api/.venv/bin/python'), '-c', "from app.security import hash_pw; print(*hash_pw('hemligt123'))"], cwd=Q/'brain/backend/api', capture_output=True, text=True).stdout.split(); q("update users set pw_hash = ?, pw_salt = ?, email_verified = 1 where username = 'Blaze'", *r)
    T.go('settings', 1.5); tap('H_SIGNOUT', wait=2.5); ok('SIGN OUT leads to the sign-in', st('scr') == 'signin', st('scr')); pic('signedout'); T.c.close(); globals().__setitem__('c', T.start(keep=True, signed=None)); c.cmd('togglemenu') if T.dumpv() and T.dumpv().st['open'] == '0' else 0; c.wait(1); ok('signed out after a restart too', st('scr') in ('signin', 'home') and not scan('A_OVER', s='bell'), st('scr')); c.cmd('qwl_go signin'); c.wait(2); print('   buttons:', [(h['name'], h['f'], h['s'], h['lab']) for h in T.dumpv().presses(W_, H_)])
    tap('A_FIELD', s='siemail'); typ('blaze@dev.local'); c.key('Tab'); typ('wrongpass1'); c.key('Return'); c.wait(2.5); pic('wrong-password'); ok('wrong password: said in plain words', st('scr') == 'signin' and tx('password'), T.dumpv().texts()[-12:])
    tap('A_FIELD', s='sipass'); [c.key('BackSpace') for _ in range(14)]; typ('hemligt123'); tap('SG_LOG', wait=4); ok('right password: signed in', st('scr') != 'signin' and tx('LADDER'), st('scr'), T.dumpv().texts()[-12:]); pic('signedin'); T.c.close(); globals().__setitem__('c', T.start(keep=True, signed=None)); c.cmd('qwl_go home'); c.wait(2); ok('signed in after a restart', st('scr') == 'home' and scan('A_OVER', s='bell'), st('scr')); T.go('profile . 0', 3.5); pic('signedin-profile'); ok('the right player', tx('Blaze', 'EDIT PROFILE'), T.dumpv().texts()[:16])
NOTE = [('match_invalidated', {'match_id': 282}, 'match', None, 0), ('achievement_granted', {}, 'profile', None, 0), ('friend_request', {}, 'home', None, 0), ('prac_match_scheduled', {}, 'schedule', None, 0), ('tournament_challenge', {'tournament_slug': 'winter-cup'}, 'event', '0', 0), ('tournament_match_scheduled', {'tournament_slug': 'winter-cup'}, 'event', '2', 0),
    ('tournament_match_finished', {'tournament_slug': 'winter-cup'}, 'event', '2', 0), ('clan_invite_needs_approval', {'tournament_slug': 'winter-cup'}, 'home', None, 1), ('tournament_sub_request', {'tournament_slug': 'winter-cup'}, 'home', None, 1), ('tournament_roster_change', {'tournament_slug': 'winter-cup'}, 'home', None, 1), ('match_comment', {'match_id': 282}, 'home', None, 0)]
def notices():      # each kind of notification pressed: where the original has it lead (qwl_notify.c, Nt_Dest and Nt_Follow); last: the web (its address copied)
    me = q("select id from users where username = 'Blaze'")[0][0]
    for n, (kind, d, scr_, tab, web) in enumerate(NOTE):
        q('delete from notifications'); q('insert into notifications (user_id, kind, title, body, data_json, read, created_at) values (?, ?, ?, ?, ?, 1, ?)', me, kind, 'Testnotice', 'Rad', json.dumps(d), int(time.time()) - 60); c.cmd('menu_restart'); c.wait(2.5); T.go('home . 0 bell', 1.5, restart=False); r = scan('P_NROW')
        if not r: ok(f'{kind}: the line shows', 0); continue
        web and pic('notice-' + kind); T.press(r[0], 1.2); v = T.dumpv(); s = v.st; t = ' '.join(v.texts()); got = (s['scr'], s['tab'], s['over'], 'LINK COPIED' in t); ok(f'{kind} leads right', s['scr'] == scr_ and (tab is None or s['tab'] == tab) and ('LINK COPIED' in t) == bool(web), 'got', got, 'expected', (scr_, tab, bool(web)))
def nots(title):      # a new notification: it comes as a toast by itself
    q("insert into notifications (user_id, kind, title, body, data_json, read, created_at) select id, 'match_invalidated', ?, 'Rad', '{\"match_id\": 282}', 0, ? from users where username = 'Blaze'", title, int(time.time()))
def gamekeys():      # PLAY's own buttons, the toast, the web's button, the ladder sideways
    T.go('play', 2); tap('PO_OPEN'); ok('THE ORB opens the box', st('over') == 'orb', st('over')); c.key('Escape'); c.wait(.6); T.go('play', 2); a = T.dumpv().texts(); tap('PY_SERVERS'); v = T.dumpv(); pic('ping-servers'); ok('YOUR PING TO EACH SERVER shows something', v.texts() != a or v.st['scr'] != 'play', v.st)
    T.go('profile . 0', 2.5); tap('A_URL'); ok('EDIT PROFILE: the link is copied', tx('COPIED'), T.dumpv().texts()[-6:]); T.go('recent', 2); T.sent(True); c.cmd(f"qwl_scroll {float(T.dumpv().st['max'])}"); c.wait(1); tap('P_RPAGE', wait=1.5); c.cmd(f"qwl_scroll {float(T.dumpv().st['max'])}"); c.wait(1); s = T.sent(True); ok('NEXT in RECENT GAMES fetches the next page', any('match' in x or 'recent' in x for x in s) and tx('PREV'), s)
    T.go('shop . 3', 2); n = 0
    while float(T.dumpv().st['sc']) < float(T.dumpv().st['max']) - 1 and n < 40: c.cmd(f"qwl_scroll {float(T.dumpv().st['sc']) + 900}"); c.wait(.2); n += 1
    h = scan('SP_ITEM'); T.press(h[-1], 1); pic('shop-last-item'); ok('the last item in the shop opens', tx('BUY') or tx('OWNED') or tx('RUNES'), T.dumpv().texts()[-12:])
    T.go('home', 4); nots('Toast one'); ok('the notice comes by itself', till(lambda: tx('Toast one'), 75)); tap('P_TOAST'); ok('the notice leads to the match', st('scr') == 'match', st('scr')); T.go('home', 4); nots('Toast two'); ok('the next notice shows', till(lambda: tx('Toast two'), 75)); pic('toast'); tap('P_TOASTX'); ok('the cross removes the notice', not tx('Toast two') and st('scr') == 'home', st('scr'))
def matchroom():      # the match room's chat and its boxes; a found match turned down
    sys.argv = ['match.py', str(T.port)]; import match as M
    def mock(s, n=1): M.put(None); c.cmd('menu_restart'); c.wait(1.2); c.cmd(f'qwl_mock {s} {n}'); c.wait(2.2)
    mock('veto', 4); c.wait(2); tap('A_FIELD', s='lobby'); typ('hello team 50% done'); c.key('Return'); c.wait(.6); ok('the chat: the line shows (Enter)', ' '.join(T.dumpv().texts()).count('hello team 50% done') == 1, T.dumpv().texts()[-14:]); tap('A_FIELD', s='lobby'); typ('one more'); tap('244'); ok('the chat: the line shows (the button)', 'one more' in ' '.join(T.dumpv().texts())); pic('roomchat'); tap('243', last=True); pic('roomchat-tab')
    for b in ('arserv', 'arlag'):
        mock('veto', 4); c.wait(2)
        if not scan('252', s=b): print('   not there now:', b); continue
        tap('252', s=b); ok(f'the box {b} opens', st('over') == b); pic('room-' + b); m = scan('247') or scan('246'); print('   in the box:', [(h['name'], h['s'], h['lab'][:24]) for h in m])
        if m: T.sent(); T.press(m[0], 1); print('   sent:', T.sent())
        c.key('Escape'); c.wait(.7); ok(f'the box {b} closes with ESC', st('over') == '', st('over'))
    mock('live', 1); print('   buttons:', [(h['name'], h['f'], h['s'], h['lab'][:20]) for h in T.dumpv().presses(W_, H_)][:20])
    if tap('250'): ok('BACK TO LOBBY asks first', st('over') == 'cuback' and tx('The match stops for everyone')); pic('room-cuback'); tap('A_OVER', s=''); ok('CANCEL closes', st('over') == ''); tap('250'); T.sent(); tap('251'); print('   after yes:', st('over'), st('q'), T.sent())
    M.put(M.ses('ready_check')); c.cmd('menu_restart'); c.wait(3); T.sent(); tap('H_DECLINE'); s = T.sent(); ok('DECLINE asks the server', any('decline' in x for x in s), s); pic('turneddown'); M.put(None); c.cmd('menu_restart'); c.wait(1)
def copycut():      # a purchase that gets no answer: said, nothing stuck, and it goes through the next time
    q('update users set runes = 99999 where username = ?', 'Blaze') if any(r[1] == 'runes' for r in q('pragma table_info(users)')) else None
    T.go('shop . 3', 2); it = [h for h in scan('SP_ITEM') if 'OWNED' not in h['lab']]; T.press(it[1], 1.2); T.http('/_ctl?mode=cut&only=/api/shop/'); b = [h for h in T.dumpv().presses(W_, H_) if 'BUY' in h['lab'] or 'CONFIRM' in h['lab']]; print('   buy button:', [(h['name'], h['f'], h['lab']) for h in b]); T.sent(); T.press(b[-1], 1.2)
    b = [h for h in T.dumpv().presses(W_, H_) if 'BUY' in h['lab'] or 'CONFIRM' in h['lab'] or 'YES' in h['lab']]; print('   then:', [(h['name'], h['f'], h['lab']) for h in b]); b and T.press(b[-1], 1); pic('buy-no-answer'); c.wait(9); v = T.dumpv(); pic('buy-no-answer2'); print('   notice:', v.texts()[-16:]); T.http('/_ctl?mode=pass&only='); c.wait(6)
    n = 0; T.sent()
    while n < 4 and not any('spend' in x or 'buy' in x for x in T.sent()):
        n += 1; b = [h for h in T.dumpv().presses(W_, H_) if 'BUY' in h['lab'] or 'CONFIRM' in h['lab'] or 'YES' in h['lab']]
        if not b: break
        T.press(b[-1], 1.5)
    c.wait(1); pic('buy-again'); ok('the purchase goes through afterwards', tx('EQUIP') or tx('OWNED') or tx('YOURS'), T.dumpv().texts()[-14:])
def replay():      # a replay: the next player by SPACE, the one before by the arrow
    T.http('/_ctl?demo=1'); T.go('match 282 0', 3); b = [h for h in T.dumpv().presses(W_, H_) if 'WATCH' in h['lab'] and h['y'] > 60]; print('   ', [(h['name'], h['lab'][:20]) for h in b][:4]); T.press(b[0], 8); pic('replay1'); a = T.dumpv().texts(); c.key('space'); c.wait(1); v = T.dumpv(); pic('replay2'); print('   ', a[:14], v.texts()[:14]); ok('SPACE changes player', a != v.texts())
    c.key('Escape'); c.wait(1.5); T.http('/_ctl?demo='); ok('ESC leaves the replay', T.dumpv().st['open'] == '1', T.dumpv().st)
def bank():      # your own room with someone waiting: put on a team, on the other, out again
    T.go('play', 1.5); tap('CU_MAKE', wait=1.8); lob = q("select id from custom_lobbies where status = 'open' order by id desc")[0][0]; q("update custom_lobbies set mode = '2on2' where id = ?", lob); u = q("select id from users where username = 'Milton'")[0][0]
    q('delete from custom_lobby_members where user_id = ?', u); q("insert into custom_lobby_members values (?, ?, 'bench', ?, ?)", u, lob, int(time.time()), int(time.time()) + 600); ok('the one waiting shows', till(lambda: tx('Milton'), 12)); pic('bank'); h = scan('CU_SEAT', f=0); print('   ', [(x['s'], x['lab']) for x in scan('CU_SEAT')])
    for seat in ('team2', 'team1'):
        q("update custom_lobby_members set seat = 'bench', last_seen_at = ? where user_id = ?", int(time.time()) + 600, u); till(lambda: scan('CU_SEAT', s=f'{seat}|{u}'), 10); T.sent(); tap('CU_SEAT', s=f'{seat}|{u}', wait=1.5); s = q('select seat from custom_lobby_members where user_id = ?', u); ok(f'moved to {seat}', s and s[0][0] == seat, s, T.sent())
    pic('bank2'); q("update custom_lobbies set status = 'closed'"); q('delete from custom_lobby_members')
def watching():      # another's match watched: the points off the feed, the map's end
    g = json.load(open(Q/'review/rig/live.json')); g['items'][0].update(id=2, started_at=int(time.time()) - 600, live_at=int(time.time())); give = lambda: urllib.request.urlopen(urllib.request.Request(f'http://127.0.0.1:{T.port}/_give', data=json.dumps({'GET /api/active-games': g}).encode())).read(); give(); T.go('active', 3); pic('watch-list'); ok('the match in ACTIVE GAMES', tx('Xantom'))
    c.cmd('map dm4'); c.wait(6); c.cmd('serverinfo status Standby', 'qwl_mock watchlive 2'); c.wait(1); c.cmd('serverinfo status normal'); c.wait(8); print('   fr', c.g('wt_on', 'wt_ph', 'wt_live', 'pl_n')); pic('watch1'); g['items'][0]['team1'][0]['frags'] = 25; give(); c.wait(26); pic('watch2'); c.cmd('serverinfo status Standby'); c.wait(1.5); s = c.g('wt_on', 'wt_ph'); pic('watch3'); print('   after the map', s); ok('the end of the map is noticed', s[1] in ('1', '2'), s); c.wait(4); T.http('/_give', {}); c.cmd('disconnect'); c.wait(2)
def clancolour():      # a tournament's match between clans: their colours by the sides
    sys.argv = ['match.py', str(T.port)]; import match as M; C1 = dict(team='KOFF', name='KOFF', topcolor=4, bottomcolor=11); C2 = dict(team='SR', name='Slackers', topcolor=13, bottomcolor=4)
    T.go('play', 2); M.put(M.ses('banning', 4, team1_clan=C1, team2_clan=C2, tournament_fixture_id=1, my_lobby_state='joined')); c.wait(6); pic('clancolour'); ok('the clans\' colours are taken', c.g('q_state', 'sc_clans')[1] == '1' and tx('MAP VETO'), c.g('q_state', 'sc_clans')); M.put(None); c.cmd('menu_restart'); c.wait(1)
def give(d): T.http('/_give', d)
def real(p): return json.load(urllib.request.urlopen(f'http://127.0.0.1:8001{p}'))
def seasons():      # a season goes by its name: the number counts the beta's too
    S = [dict(id=6, number=6, name='Season 2', active=True, starts_at=int(time.time()) - 86400, ends_at=None), dict(id=5, number=5, name='Season 1', active=False), dict(id=4, number=4, name='', active=False)]
    give({'GET /api/seasons': {'items': S}, 'GET /api/season': {'season': S[0]}}); T.go('ladder', 2); pic('seasons'); v = T.dumpv().texts(); ok('the ladder says SEASON 2', any(x.startswith('SEASON 2  -') for x in v) and not tx('SEASON 6'), v[:20])
    [T.press(h) for h in T.dumpv().presses(W_, H_) if h['lab'] == 'SEASON 2'][:1]; pic('seasons-open'); ok('the list: by name, by number without one', tx('SEASON 1', 'SEASON 4') and not tx('SEASON 6') and not tx('SEASON 5'), T.dumpv().texts()[-12:]); give({})
def subs():      # a clans' series with subs between its maps: everyone is in the report, each with their own figures
    d = real('/api/matches/282'); p0 = d['series']['maps'][0]['players'][0]; r0 = d['raw']['players'][0]; d['mode'] = '4on4'; mk = lambda n, t, f: {**json.loads(json.dumps(p0)), 'name': n, 'username': n, 'team': t, 'frags': f, 'raw': {**p0['raw'], 'stats': {**p0['raw']['stats'], 'frags': f}}, 'rating': 1 + f / 100}
    M = [[mk(f'{"Red" if t == 1 else "Blu"}{i + (m * 2 if i > 1 else 0)}', t, 10 * t + i + m) for t in (1, 2) for i in range(4)] for m in range(3)]; s = d['series']; s['maps'] = [{**json.loads(json.dumps(s['maps'][0])), 'players': x, 'map': n} for x, n in zip(M, ('dm2', 'dm3', 'e1m2'))]; s['unplayed'] = []; s['player_of_match'] = []
    al = {p['name']: p for x in M for p in x}; d['players'] = [{**p, 'elo_before': 1500 + i, 'elo_after': 1510 + i, 'ranked': True} for i, p in enumerate(al.values())]; d['raw']['players'] = [dict(name=n, team='koff' if p['team'] == 1 else 'sr') for n, p in al.items()]; print('   ', len(al), 'played')
    give({'GET /api/matches/282': d}); T.go('match 282 0', 2); v = T.dumpv().texts(); c.cmd('qwl_scroll 500'); c.wait(.6); v += T.dumpv().texts(); pic('subs'); T.go('match 282 2', 2); c.cmd('qwl_scroll 400'); c.wait(.6); w = T.dumpv().texts(); c.cmd('qwl_scroll 900'); c.wait(.6); w += T.dumpv().texts(); pic('subs-all'); miss = lambda t: [n for n in al if not any(n.lower() == x.lower() for x in t)]
    ok('SUMMARY has them all', not miss(v), miss(v)); ok('OVERALL has them all', not miss(w), miss(w)); print('   ', c.g('mm_n#9', 'mr_v#1440', 'mr_v#1660')); give({})
def quitting():      # the top bar's quit and ESC on HOME ask first, and say what it does to a search
    T.go('home', 1.5); tap('H_QUIT'); pic('quit'); ok('it asks', st('over') == 'quit' and tx('QUIT THE GAME?', 'back at your desktop'), T.dumpv().texts()[-6:]); c.key('Escape'); c.wait(.7); ok('ESC: no', st('over') == '' and st('scr') == 'home', st('over'))
    c.key('Escape'); c.wait(.7); ok('ESC on HOME asks too', st('over') == 'quit'); tap('A_OVER', s='', lab='CANCEL'); ok('CANCEL', st('over') == '')
    c.cmd('qwl_mock search 1'); c.wait(1); tap('H_QUIT'); ok('searching: said', tx('Quitting ends the search'), T.dumpv().texts()[-6:]); c.key('Escape'); c.cmd('menu_restart'); c.wait(1.5); T.go('shop', 1.2); c.key('Escape'); c.wait(.7); ok('ESC elsewhere goes to HOME', st('scr') == 'home' and st('over') == '', st('scr'))
def livedot():      # a green dot after ACTIVE GAMES while anything is played
    g = json.load(open(Q/'review/rig/live.json')); give({'GET /api/active-games': {'items': []}}); T.go('home', 2); pic('dot-none'); a = c.g('LiveGames'); give({'GET /api/active-games': g}); T.go('home', 2); pic('dot'); T.go('shop', 1); pic('dot-shop'); give({})
def stepout():      # ready, out of the ready check while the rest say so; back for the vote by itself
    sys.argv = ['match.py', str(T.port)]; import match as M; a = M.ses('ready_check', 2); M.put(a); c.cmd('menu_restart'); c.wait(3.5); c.key('Escape'); c.wait(.5); ok('before READY it holds you', bool(scan('H_READY'))); pic('found'); tap('H_READY', wait=.3)
    a = dict(a); a['players'] = [dict(p, ready=p['username'] == 'Blaze' or p['ready']) for p in a['players']]; M.put(a); c.wait(1.5); pic('ready'); ok('MINIMIZE is there', tx("YOU'RE READY", 'MINIMIZE'), T.dumpv().texts()[-8:]); tap('H_AWAY'); pic('ready-away'); ok('the modal is down, RETURN in the queue box', tx('RETURN') and not tx("YOU'RE READY"), T.dumpv().texts()[-8:]); T.go('recent', 1.5, restart=False); ok('the menu is yours', st('scr') == 'recent', st('scr')); y = float(st('sc')); c.key('Next'); c.wait(.8); ok('the page scrolls', float(st('sc')) > y, st('sc'))
    tap('H_QUEUE'); ok('RETURN brings it back', tx("YOU'RE READY")); c.key('Escape'); c.wait(.6); ok('ESC steps out too', not tx("YOU'RE READY")); M.put(dict(M.ses('banning', 2, new=False), id=a['id'])); c.wait(5); pic('ready-back'); ok('everyone in: back for the vote', tx('VOTE FOR YOUR MAPS'), T.dumpv().texts()[:12]); M.put(None); c.cmd('menu_restart'); c.wait(1)
def overlap():      # an official game of yours near: a search asks first, the ready check says it
    sys.argv = ['match.py', str(T.port)]; import match as M; u = real('/api/upcoming'); g = json.loads(json.dumps(next(i for i in u['items'] if i['type'] == 'official'))); me = q("select id from users where username = 'Blaze'")[0][0]
    g.update(fixture_id=77, status='upcoming', mode='1on1', scheduled_at=int(time.time()) + 45 * 60); g['side1'] = {'clan': None, 'player': {'user_id': me, 'username': 'Blaze', 'avatar_id': 'default-3'}, 'seed': 1}; g['side2'] = {'clan': None, 'player': {'user_id': 999, 'username': 'Milton', 'avatar_id': 'default-4'}, 'seed': 2}
    far = json.loads(json.dumps(g)); far.update(scheduled_at=int(time.time()) + 3 * 3600); give({'GET /api/upcoming': {'items': [far]}}); T.go('play', 2.5); T.sent(); tap('H_CARD'); ok('three hours off: not asked', st('over') == ''); c.key('BackSpace'); c.wait(.6); c.cmd('menu_restart'); c.wait(1)
    give({'GET /api/upcoming': {'items': [g]}}); T.go('play', 2.5); T.sent(); tap('H_CARD'); pic('overlap'); s = T.sent(); ok('it asks, nothing sent', tx('YOU HAVE A GAME COMING UP', 'Blaze vs Milton', 'in 45 minutes') and not any('queue/join' in x for x in s), s, T.dumpv().texts()[-6:]); c.key('Escape'); c.wait(.6); ok('CANCEL: no search', st('over') == '' and st('q') in (0, '0', 'idle', '0.0'), st('q'))
    tap('H_CARD'); c.wait(.5); tap('261', lab='QUEUE ANYWAY'); s = []; till(lambda: s.extend(T.sent()) or any('queue' in x for x in s), 12); ok('QUEUE ANYWAY searches', st('q') == '1' or st('q') == 1, st('q')); ok('...and tells the server', any('queue' in x for x in s), s); c.key('BackSpace'); c.wait(1); tap('H_QUEUE') if scan('H_QUEUE') else None; tap('H_CARD'); ok('not asked again for it', st('over') == '', st('over')); tap('H_QUEUE')
    M.put(M.ses('ready_check')); c.cmd('menu_restart'); c.wait(4); pic('overlap-ready'); ok('the ready check says it', tx('This match may overlap it'), T.dumpv().texts()[-6:]); M.put(None); give({}); c.cmd('menu_restart'); c.wait(1)
def discord():      # your team's channel there, when the match has one
    sys.argv = ['match.py', str(T.port)]; import match as M; L = 'discord://discord.com/channels/123456789012345678/987654321098765432'
    for link, want in ((L, 1), (L + '?x=1', 0), ('https://evil.example/1/2', 0), (None, 0)):
        M.put(M.ses('banning', 4, my_voice_link=link)); c.cmd('menu_restart'); c.wait(5); h = scan('VO_DISC'); pic('discord') if link == L else None; print('   ', c.g('vo_disc', 'pl_us', 'ss_id')); ok(f'{link}: {"there" if want else "not there"}', bool(h) == bool(want), h); link == L and (pic('discord'), T.press(h[0], .8), ok('pressed: the address', tx('https://discord.com/channels/1234567'), T.dumpv().texts()[-5:]), pic('discord-copied')) if h else None
    M.put(None); c.cmd('menu_restart'); c.wait(1)
def matchseason():      # MATCHES by the season, all of them first
    S = [dict(id=6, number=6, name='Season 2', active=True, starts_at=int(time.time()) - 86400, ends_at=None), dict(id=5, number=5, name='Season 1', active=False)]; give({'GET /api/seasons': {'items': S}, 'GET /api/season': {'season': S[0]}}); T.sent(True); T.go('profile . 1', 2.5); s = T.sent(True); pic('hist'); ok('ALL SEASONS first, no season asked for', tx('ALL SEASONS') and any('matches?limit=50' in x for x in s), [x for x in s if 'matches' in x])
    [T.press(h) for h in T.dumpv().presses(W_, H_) if h['lab'] == 'ALL SEASONS'][:1]; pic('hist-open'); tap('A_OPT', f=2, s='hseason', wait=1.5); s = T.sent(True); pic('hist-picked'); ok('SEASON 1: asked for by its id', any('season_id=5' in x for x in s), s); give({})
def hero():      # CUSTOMIZATION without HERO, and back with qwl_hero
    T.go('profile . 7', 2); v = T.dumpv().texts(); pic('custom'); ok('no HERO tab', 'HERO' not in v, v[:14]); c.cmd('set qwl_hero 1'); c.wait(.6); ok('qwl_hero 1: there', 'HERO' in T.dumpv().texts()); c.cmd('set qwl_hero 0')
def season2():      # the shop's Season 2: its parts by their chips, what isn't sold, a frame as big as its ring
    P = json.load(open(Q/'review/rig/packs2.json')); own = ['s1-54', 's1-1', 's1-39', 's2-22', 'cover-1', 'frame-tide', 'frame-crown', 'frame-versus', 'frame-halo', 's2-16']; give({'GET /api/shop/packs': P, 'GET /api/shop/balance': {'runes': 50000, 'owned': own}}); c.cmd('menu_restart'); c.wait(2)
    T.go('shop . 0', 2.5); pic('s2-store'); v = T.dumpv().texts(); ok('STORE: the premium ones are Season 2', tx('SEASON 2  -  LIMITED') and tx('Season 2 ends'), v[:20]); T.go('shop . 1', 2.5); pic('s2-covers'); v = T.dumpv().texts(); ok('COVERS: the chips', all(x in v for x in ('SEASON 2 LIVING', 'SEASON 2', 'SEASON 1 LIVING', 'SEASON 1', 'EVENTS')), v[:30])
    for i, k in enumerate(('s2live', 's2', 's1live', 's1', 'events')): tap('SP_TIER', f=i + 1, wait=1.6); pic('s2-chip-' + k); h = scan('SP_ITEM'); print('   ', k, len(h), h[0]['lab'][:60], '|', h[-1]['lab'][:60])
    h = scan('SP_ITEM'); ok('EVENTS: not for sale, said on each', tx('Not for sale'), T.dumpv().texts()[-12:]); T.sent(); T.press(h[0], 1.4); pic('s2-event-box'); ok('the box: why, and NOT FOR SALE', tx('On sale only while', 'NOT FOR SALE'), T.dumpv().texts()[-14:]); tap('SP_ACT', wait=.6); tap('SP_ACT', wait=.6); ok('BUY: nothing is sent', not [x for x in T.sent() if 'spend' in x]); ok('the arrows keep to the chip', tx('1 OF 12'), T.dumpv().texts()[-14:]); c.key('Escape'); c.wait(.5)
    T.go('shop . 2', 2.5); pic('s2-frames'); print('    frames', len(scan('SP_ITEM'))); tap('SP_TIER', f=1, wait=1.5); pic('s2-frames-2'); h = scan('SP_ITEM'); T.press(h[0], 1.5); ok('SEASON 2: 30 frames', tx('1 OF 30'), T.dumpv().texts()[-14:]); pic('s2-frame-box'); c.key('Escape'); c.wait(.5)
    T.go('profile . 7', 2); [(tap('PP_KIND', f=k, wait=1.3), pic(f's2-own-{k}')) for k in (1, 2)]; v = T.dumpv().texts(); ok('your frames: by season', 'SEASON 2' in v and 'SEASON 1' in v, v[-20:]); give({})
def relics():      # RELICS: each one's own name, rarity, light and medal
    R = [dict(id=1, relic_id='tournament-trophy', name='Winter Cup <b>\u00c5bo</b> ' + 'x' * 70, context='Champions', earned_at=1798700000, rarity='epic', light='#ff8800', model=dict(id=3, key='0' * 16, files={})), dict(id=2, relic_id='gold-medal', context='1st place', earned_at=1798600000), dict(id=3, relic_id='silver-medal', name='Duel Open', context='2nd place', earned_at=1798500000, rarity='konstig', light='javascript'), dict(id=4, relic_id='bronze-medal', context='', earned_at=1798400000), dict(id=5, relic_id='finns-inte', context='', earned_at=1798300000)]
    give({'GET /api/user/Blaze/relics': {'items': R}}); c.cmd('menu_restart'); c.wait(1.5); T.go('profile . 5', 3); pic('relics'); v = T.dumpv().texts(); ok('the trophy: its rarity, its name', tx('EPIC  -  TOURNAMENT', 'WINTER CUP', 'Champions'), v[-12:])
    for i, k in enumerate(('LEGENDARY  -  TOURNAMENT', 'EPIC  -  TOURNAMENT', 'RARE  -  TOURNAMENT', 'RARE  -  EVENT')): tap('PP_REL', f=i + 1, wait=2); pic(f'relic-{i + 1}'); ok(k, tx(k), T.dumpv().texts()[-8:])
    give({})
JAN = [seasons, subs, quitting, livedot, stepout, overlap, discord, matchseason, hero, season2, relics]
NEW = [notices, news, longnames, failing, dropped, signout, gamekeys, matchroom, copycut, replay, bank, watching, clancolour]
FL = [friends, bell, shop, clan, prac, tournament, clip, comment, room, find, colour, outin, clanyes, pracnew, save, renamed, roomfull, rest] + NEW + JAN
for i, f in enumerate(FL):
    if (only and f.__name__ not in only.split(',')) or (only and 'ALL' not in os.environ and only.split(',').index(f.__name__) % of != lane - 1) or (not only and i % of != lane - 1): continue
    now[0] = f.__name__; print(f'{lane} == {f.__name__}', flush=True)
    try: f()
    except Exception as e: ok('the test ran to its end', 0, type(e).__name__, e)
    e = c.errors(); ok('no script errors', not e, e); 'COV' in os.environ and c.cov(); T.go('home', .8)
json.dump(out, open(Q/f'run/mt/deep-{lane}.json', 'w')); print(lane, sum(o['ok'] for o in out), 'ok', sum(not o['ok'] for o in out), 'errors', f'{time.time() - c.t0:.0f} s', flush=True); T.stop()
