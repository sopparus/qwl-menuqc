#!/usr/bin/env python3
# seed.py : my local test database given clans, tournaments, clips, comments, relics and cosmetics, so every page has something to show. Run again: starts over.
import os, sqlite3, time, random, json
P = os.environ["QWLEAGUE_DB_PATH"]; assert "/qwl-menuqc/run/" in P, "only ever my own test database"
c = sqlite3.connect(P); c.row_factory = sqlite3.Row; now = int(time.time()); D = 86400; random.seed(7)
def ins(t, **k):
    return c.execute(f"INSERT INTO {t} ({','.join(k)}) VALUES ({','.join('?' * len(k))})", tuple(k.values())).lastrowid
for t in ("tournament_placings", "tournament_challenges", "tournament_fixtures", "tournament_playoff_trees", "tournament_team_players", "tournament_teams", "tournament_prizes", "tournament_divisions", "tournaments", "clan_pracs", "clan_invites", "clan_members", "clans",
          "clip_views", "clip_reactions", "saved_clips", "match_comment_reactions", "match_comment_votes", "match_comments", "user_relics", "user_cosmetics"):
    c.execute(f"DELETE FROM {t}")
U = {r["username"]: r["id"] for r in c.execute("SELECT id, username FROM users")}; me = U["Blaze"]; ids = list(U.values())
CL = [("KOFF", "koff", "FI", 12, 13, "Blaze", "Milton,Peppe,bps", "Finnish rocket science since forever."), ("Slackers", "sr", "SE", 4, 4, "Locust", "Xantom,reppie,LocKtar", "Old-school Swedish 4on4 outfit. Back for one more season."),
      ("Rebel Souls", "rs", "PL", 3, 3, "speedball", "ParadokS,bernkaoch,Sim_Alpha", "Polish 4on4 revival project."), ("Tribe of Tjernobyl", "tot", "SE", 6, 6, "Sim_Bravo", "Sim_Charlie,Sim_Delta,Sim_Echo", "Glowing since 1986."),
      ("Red Alert", "ra", "RU", 4, 1, "Sim_Foxtrot", "Sim_Golf,Sim_A", "Rush dm3, ask questions later."), ("Polonez", "pol", "PL", 5, 5, "Sim_B", "Sim_C", "Steady, patient, map-control first.")]
clan = []
for i, (n, tag, co, top, bot, cap, mem, info) in enumerate(CL):
    k = ins("clans", name=n, team=tag, mode="4on4", info=info, country=co, topcolor=top, bottomcolor=bot, captain_id=U[cap], created_at=now - (90 - i) * D, slug=n.lower().replace(" ", "-")); clan.append(k)
    for j, u in enumerate([cap] + mem.split(",")):
        ins("clan_members", clan_id=k, user_id=U[u], role="captain" if not j else "member", mode="4on4", joined_at=now - (80 - j) * D)
k2 = ins("clans", name="Two Barrels", team="2b", mode="2on2", info="Two of us, that's all.", country="SE", topcolor=13, bottomcolor=4, captain_id=me, created_at=now - 20 * D, slug="two-barrels")
ins("clan_members", clan_id=k2, user_id=me, role="captain", mode="2on2", joined_at=now - 20 * D); ins("clan_members", clan_id=k2, user_id=U["Xantom"], role="member", mode="2on2", joined_at=now - 19 * D)
ss = [r["id"] for r in c.execute("SELECT id FROM match_sessions WHERE status='finished' ORDER BY id DESC LIMIT 12")]
def prac(a, b, st, at, **k): ins("clan_pracs", mode="4on4", clan1_id=clan[a], clan2_id=clan[b], initiator_user_id=me, bestof=3, region="eu", scheduled_at=at, status=st, created_at=now - 5 * D, **k)
prac(0, 1, "accepted", now + 2 * D); prac(2, 0, "pending", now + 3 * D); prac(0, 3, "completed", now - 4 * D, winner_clan_id=clan[0], c1_map_wins=2, c2_map_wins=1); prac(4, 0, "completed", now - 9 * D, winner_clan_id=clan[4], c1_map_wins=2, c2_map_wins=0)
def tourn(name, mode, st, fmt, start, **k):
    return ins("tournaments", name=name, slug=name.lower().replace(" ", "-"), mode=mode, status=st, region="eu", created_by=1, created_at=now - 40 * D, starts_at=start, tournament_format=fmt, signup_opens_at=now - 30 * D, signup_closes_at=start - D, ends_at=start + 30 * D,
               rules_md="# Rules\n\nBest of three, KTX defaults.\n\n- Be on time: fifteen minutes, then it's a walkover.\n- Maps: loser picks.\n\n## Contact\n\nAsk an admin on Discord.", **k)
t = tourn("Winter Cup", "4on4", "active", "groups_playoffs", now - 12 * D, map_pool="dm2,dm3,e1m2,schloss,phantombase", team_formation="clan")
dv = ins("tournament_divisions", tournament_id=t, name="Division 1", ordinal=1); tm = [ins("tournament_teams", tournament_id=t, clan_id=k, division_id=dv, seed=i + 1, status="approved", created_at=now - 25 * D) for i, k in enumerate(clan)]
n = 0
for rnd in range(1, 6):
    order = [0] + [1 + (j + rnd - 1) % 5 for j in range(5)]
    for a, b in ((order[0], order[5]), (order[1], order[4]), (order[2], order[3])):
        done = rnd <= 3; w = random.random() < .6; l = random.randint(0, 1)
        ins("tournament_fixtures", tournament_id=t, division_id=dv, stage="group", round=rnd, team1_id=tm[a], team2_id=tm[b], deadline=now + (rnd - 3) * 5 * D, status="finished" if done else "pending", winner_team_id=(tm[a] if w else tm[b]) if done else None,
            t1_map_wins=(2 if w else l) if done else 0, t2_map_wins=(l if w else 2) if done else 0, created_at=now - 12 * D, session_id=None)
fx = c.execute("SELECT id, team1_id, team2_id FROM tournament_fixtures WHERE status='pending' AND (team1_id=? OR team2_id=?)", (tm[0], tm[0])).fetchall()
ins("tournament_challenges", fixture_id=fx[0]["id"], initiator_team_id=fx[0]["team1_id"] if fx[0]["team1_id"] != tm[0] else fx[0]["team2_id"], initiator_user_id=1, status="pending", scheduled_at=now + 2 * D, created_at=now - 3600)
if len(fx) > 1: ins("tournament_challenges", fixture_id=fx[1]["id"], initiator_team_id=tm[0], initiator_user_id=me, status="accepted", scheduled_at=now + 4 * D, created_at=now - 7200, responded_at=now - 3600, acceptor_user_id=1)
t2 = tourn("Duel Open", "1on1", "signup", "playoffs_only", now + 9 * D, map_pool="aerowalk,dm2,dm4,dm6,ztndm3", entry_policy="open"); dv2 = ins("tournament_divisions", tournament_id=t2, name="Division 1", ordinal=1)
for i, u in enumerate(ids[:7]): ins("tournament_teams", tournament_id=t2, user_id=u, division_id=dv2, seed=i + 1, status="approved", created_at=now - 4 * D)
t3 = tourn("Autumn Duel", "1on1", "completed", "playoffs_only", now - 60 * D, map_pool="aerowalk,dm2,dm4,dm6,ztndm3"); dv3 = ins("tournament_divisions", tournament_id=t3, name="Division 1", ordinal=1); tr = ins("tournament_playoff_trees", tournament_id=t3, division_id=dv3, name="Playoffs", ordinal=1, seed_start=1, seed_end=8, created_at=now - 60 * D)
tt = [ins("tournament_teams", tournament_id=t3, user_id=u, division_id=dv3, seed=i + 1, status="approved", created_at=now - 62 * D) for i, u in enumerate([8, 1, 2, 3, 4, 5, 6, 7])]
def tie(r, s, a, b, w, l, note=None): ins("tournament_fixtures", tournament_id=t3, division_id=dv3, tree_id=tr, stage="playoff", round=r, bracket_slot=s, bracket_note=note, team1_id=tt[a], team2_id=tt[b], status="finished", winner_team_id=tt[a], t1_map_wins=w, t2_map_wins=l, created_at=now - 58 * D)
tie(1, 0, 0, 7, 2, 0); tie(1, 1, 3, 4, 2, 1); tie(1, 2, 1, 6, 2, 0); tie(1, 3, 2, 5, 2, 1); tie(2, 0, 0, 3, 2, 1); tie(2, 1, 1, 2, 2, 0); tie(3, 0, 0, 1, 3, 2)
for i in range(3): ins("tournament_placings", tournament_id=t3, division_id=dv3, place=i + 1, team_id=tt[i], awarded_at=now - 40 * D)
ms = c.execute("SELECT m.id, m.duration, m.map FROM matches m WHERE m.duration > 60 ORDER BY m.id DESC LIMIT 14").fetchall(); T = ["Quad run through the ring", "Last second rocket", "Three with one LG", "Nobody saw that coming", "Pent denied", "From 12 health", "Bunny to RA", "Airshot from the lift"]
for i, m in enumerate(ms[:9]):
    ps = c.execute("SELECT id FROM match_players WHERE match_id=?", (m["id"],)).fetchall()
    if not ps: continue
    a = random.randint(5, 20); k = ins("saved_clips", owner_id=me if i % 3 == 0 else ids[i % 7], match_id=m["id"], participant_id=random.choice(ps)["id"], title=T[i % 8], start_seconds=a, end_seconds=min(m["duration"], a + random.randint(8, 25)), created_at=now - i * 7000, is_public=0 if i == 6 else 1)
    for u in random.sample(ids, random.randint(0, 6)): ins("clip_reactions", clip_id=k, user_id=u, emoji=random.choice(["fire", "gg", "wow", "laugh", "clap"]), created_at=now)
    for v in range(random.randint(1, 60)): ins("clip_views", clip_id=k, viewer_key=f"a:{v}", created_at=now)
m = ms[0]["id"]; a = ins("match_comments", match_id=m, user_id=1, body="What a finish. That last quad was yours by half a second.", created_at=now - 5000); b = ins("match_comments", match_id=m, user_id=me, body="Timed it off the RL sound :) gg", created_at=now - 4200, parent_id=a)
ins("match_comments", match_id=m, user_id=U["Peppe"], body="gg wp both", created_at=now - 3000, parent_id=b); d = ins("match_comments", match_id=m, user_id=U["Milton"], body="Rematch on dm3 when?", created_at=now - 1500)
cols = {t: [r[1] for r in c.execute(f"PRAGMA table_info({t})")] for t in ("match_comment_votes", "match_comment_reactions")}; print(cols)
for u in ids[:5]: c.execute(f"INSERT INTO match_comment_votes ({','.join(x for x in cols['match_comment_votes'] if x in ('comment_id','user_id','vote','value','created_at'))}) VALUES ({','.join('?' for x in cols['match_comment_votes'] if x in ('comment_id','user_id','vote','value','created_at'))})", [dict(comment_id=a, user_id=u, vote=1, value=1, created_at=now)[x] for x in cols["match_comment_votes"] if x in ("comment_id", "user_id", "vote", "value", "created_at")])
ins("user_relics", user_id=me, relic_id="beta-tester", context="", earned_at=now - 50 * D)
rows = [l.split("|") for l in open(os.path.expanduser("~/qwl-menuqc/tools/items.txt"))]
for r in random.sample([r for r in rows if r[0] and not r[0].startswith("default")], 42): ins("user_cosmetics", user_id=me, kind={"c": "cover", "f": "frame", "a": "avatar"}[r[2]], cosmetic_id=r[0], price_paid=int(r[5] or 0), acquired_at=now - 9 * D)
ins("rune_ledger", user_id=me, delta=5000, reason="grant", created_at=now); c.commit(); print("seeded", {t: c.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0] for t in ("clans", "tournaments", "tournament_fixtures", "saved_clips", "match_comments", "user_cosmetics")})
