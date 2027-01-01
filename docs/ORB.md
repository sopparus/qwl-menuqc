# Orb mode in a stock ezQuake

From KTX's `src/orb.c` ([niQQe/ktx](https://github.com/niQQe/ktx), branch `qwleague`) and the menu (`menu/src/hud.qc`, `menu/src/orb.qc`).

## The rules
- Every player has an orb. `cmd orb` throws it, `cmd orb` again teleports you to it, in the air or once it's stuck.
- It flies straight ahead at 900 units/s, through players, and sticks to a wall, a door or a teleporter's frame. It goes through a teleporter.
- It's stuck for 2.5 s (`k_orb_life`), then it blows: 100 damage in the middle, none 140 units out, half to yourself.
- A teleport never fails: you end up at the nearest place you fit.
- Reload: 8 s on QWLeague (`k_orb_cooldown`; KTX's own value is 30).

## When it's on
1on1 on the ladder and in Quick Play, and in a custom game when the captain turns *Orb mode* on. Never in tournaments or pracs.

## With the menu

| | |
|---|---|
| Throw, teleport, blast, damage | works, it's all on the server |
| The key (`cmd orb`), in SETTINGS and in the introduction THE ORB | done |
| The sounds of the throw, the hum and the teleport | done, in the packed menu |
| The badge (ready, thrown, the ring, the key) | done in the menu, **shown once KTX sends `qwl_orb`** |
| The orb's look | a plain sprite with a white light. The original draws a white ball with lightning and bent air |
| The blast and the teleport | ezQuake's usual effects. The original has its own |
| The badge when you watch others (QTV, demo) | missing: a menu can't read what KTX puts in the demo |

A menu sees neither the `//qwl orb` lines nor the entities in the game. So the badge needs a line in KTX, and the look needs a client
module (CSQC) or changes to ezQuake.

## The line in KTX
- `mm_tell(p, "qwl_orb", ...)` in `orb_tell`: `<ready in> <reload> <0 none, 1 flying, 2 stuck> <left> <life> <time>`, or `off <time>`.
- It goes to that client alone, and only if it says `setinfo qwl 2`. No one else sees your orb.
- It's in `docs/testserver/ktx-ready.patch`, on top of [niQQe/ktx #32](https://github.com/niQQe/ktx/pull/32), and is offered once that's in.
- The test: `review/rig/count.py`.
