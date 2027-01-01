#!/usr/bin/env python3
# seed_stats.py : full KTX figures for the test database's games, so reports have something in every column. Mine only.
import os, sqlite3, json, random
P = os.environ["QWLEAGUE_DB_PATH"]; assert "/qwl-menuqc/run/" in P
c = sqlite3.connect(P); c.row_factory = sqlite3.Row; random.seed(3); R = random.randint
def row(name, team, f, d):
    rl, lg, sg = R(20, 90), R(100, 700), R(80, 400)
    return {"name": name, "team": team, "stats": {"frags": f, "deaths": d, "suicides": R(0, 3), "tk": R(0, 2), "kills": f, "spawn-frags": R(0, 6)}, "frags": f,
        "dmg": {"given": f * R(110, 150), "taken": d * R(120, 170), "self": R(50, 400), "team": R(0, 300), "enemy-weapons": R(500, 4000)}, "spree": {"max": R(2, 9), "quad": R(0, 6)},
        "items": {"ya": {"took": R(3, 14), "time": R(100, 300)}, "ra": {"took": R(0, 9), "time": R(60, 300)}, "ga": {"took": R(0, 5)}, "health_100": {"took": R(0, 9)}, "q": {"took": R(0, 4), "time": R(0, 90)}, "p": {"took": R(0, 2)}, "r": {"took": R(0, 2)}},
        "weapons": {"sg": {"acc": {"attacks": sg, "hits": int(sg * R(20, 40) / 100)}, "kills": {"total": R(0, 5), "enemy": R(0, 5)}, "deaths": R(0, 5)}, "lg": {"acc": {"attacks": lg, "hits": int(lg * R(22, 45) / 100)}, "kills": {"total": R(1, 12), "enemy": R(1, 10)}, "pickups": {"taken": R(1, 9), "dropped": R(0, 4)}, "deaths": R(0, 9)},
            "rl": {"acc": {"attacks": rl, "hits": int(rl * .3), "virtual": int(rl * .4)}, "kills": {"total": R(4, 25), "enemy": R(3, 22)}, "pickups": {"taken": R(2, 14), "dropped": R(0, 6)}, "deaths": R(1, 12)}}}
n = 0
for m in c.execute("SELECT id, raw_json FROM matches ORDER BY id DESC LIMIT 30").fetchall():
    raw = json.loads(m["raw_json"]); by = {}
    for p in c.execute("SELECT id, name, team, frags, deaths FROM match_players WHERE match_id=?", (m["id"],)).fetchall():
        x = row(p["name"], "red" if p["team"] == 1 else "blue", p["frags"], p["deaths"]); by[p["name"]] = x; c.execute("UPDATE match_players SET stats_json=? WHERE id=?", (json.dumps(x), p["id"]))
    raw["players"] = [by.get(p.get("name"), p) for p in raw.get("players", [])]; c.execute("UPDATE matches SET raw_json=? WHERE id=?", (json.dumps(raw), m["id"])); n += 1
c.commit(); print(n, "games")
