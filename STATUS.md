# Where it stands, 1 January 2027

**The menu is done and tested locally. The server's side of it is up for review. Nothing is released.**
Without the server's side the menu can't sign in on `qwleague.com`, so that's what everything waits for.

## How it fits together

    ezQuake (official)                      qwleague.com
    ┌──────────────────────┐   POST        ┌─────────────────────────────────┐
    │ menu.dat             │ ────────────► │ /api/menu/state   (long poll)   │
    │  pages, queue, match │   JSON        │ /api/menu/call    → the usual API│
    │                      │               │ /api/menu/login/* , /link        │
    └─────────▲────────────┘               └─────────────────────────────────┘
              │ who's in, the end of a map (cvars, serverinfo)
    ┌─────────┴────────────┐
    │ match.qc (CSQC)      │  optional: sent by the match server
    └──────────────────────┘

A menu in ezQuake can only GET and POST, and read answers with code 200. It can't send headers, keep cookies or read errors. So it needs a
door of its own on the server. Nothing about matches is written twice: `call` runs the site's own endpoints, with the site's rules.

**The match server needn't change.** What's lost without `match.qc` is in [docs/DIFFERENCES.md](docs/DIFFERENCES.md).

**Rather a line in KTX than a client module.** With [niQQe/ktx #32](https://github.com/niQQe/ktx/pull/32) a stock ezQuake shows, without `match.qc`:
- the warmup and the countdown instead of KTX's centre print (`qwl_count`: `w <ready> <players> <seconds>`, `c <seconds>`)
- who's ready, by name on either side of it (`qwl_ready`: the accounts' numbers, `-` while no one is)

The menu says `setinfo qwl 2` (the original says 1, and gets KTX's text as before, like everyone else). KTX then writes the values to **that
client's own copy** of the serverinfo. The server's own, and its status reply, don't grow. The orb's badge works the same way, see
[docs/ORB.md](docs/ORB.md). Tests: `review/rig/ready.py`, `review/rig/count.py`.

## Done

| | |
|---|---|
| The menu, every page and the whole match | `menu/src`, about 50 files |
| What the original had up to 1 January | in, but the site's own 3D trophies (see [DIFFERENCES](docs/DIFFERENCES.md)) |
| Compared with the original, page by page and sound by sound | no known differences but [these](docs/DIFFERENCES.md) |
| Every button on every page and box pressed, every setting changed, saved and read back | 31 December, six errors found and fixed |
| The server's side | done and tested, PR open in QWLeague's repo (private) |
| `match.qc` | done, tried on a local server, not in KTX |

### Tested on the version of 31 December
- Nine whole match flows, from signing in to the result: 134 steps, all fine.
- 45 smaller checks: a lost server, proxies, rooms, pings, replays, a minimised window and more.
- Broken answers from the server, ten kinds on every page. Random clicks, some 3,000 events.
- 1,483 of the menu's 1,490 functions reached by a test.
- Before that: 85 public pages with real data from `qwleague.com`, and a whole match without a client module against QWLeague's agent and KTX.

### Added on 1 January, each with a test of its own (`JAN` in `review/rig/mtdeep.py`)
Seasons by name, everyone in a match report (subs too), a quit button that asks first, a dot while games are on, out of the ready check
while the others answer, a warning before you queue when a game of yours is near, a Discord button in the match room, MATCHES by season,
Season 2 in the shop (75 new covers and frames), each relic's own name and light, and the announcer for qube.

### Not tested
- The Discord button in a real Windows client, and a watched series that ends on a real stream.
- Two people in a real match, real voice, a real QTV broadcast, the sound by ear.
- The finished menu on Windows, by more than a few tries.
- Signed-in pages with real data, as the server's side isn't on the site.
- Signing in through `/link` with real Discord and Google accounts.
- That the mouse slows down in KTX's drawn-out end (only read in the code).

## Left
1. The server's side merged, then the menu tried on the dev site: `qwl_api https://dev.qwleague.com`, then `menu_restart`.
2. A real try-out: Windows, two people, voice, QTV, sound.
3. A release. QWLeague's OK for the art in this project came on 1 January 2027 (asked for by
   [their terms](https://github.com/niQQe/ezquake-qwleague/blob/dev/ART-LICENSE.md)). Answers to these are needed:
   - Where do players download it? The message to menus that are too old points at `/downloads`.
   - How do new versions reach them? A menu can't update itself.
   - 395 MB is a lot (Season 2 added 85). What can be made smaller, or split?

## Decided, and facts not to work out again
- **It needs no changes in ezQuake**, and it's for 3.7 and later. Older ones needn't be supported. When a PR of ours is in master, what the
  menu did instead is removed.
- The server's `_OLDEST_MENU` is only raised for a change an older menu can't take. The field `v` in the requests and `old` in the
  answers must never change, or old menus can't be told. The menu's own number is `MENU_V` in `api.qc`.
- The menu only takes `qwleague.com`, `dev.qwleague.com` and `127.0.0.1` as its API, so a Quake server can't point it elsewhere.
- Gamma is neutral while the menu is up, as in the original (`Gamma` in `state.qc`, tested by `review/rig/gamma.py`). Once
  [#1375](https://github.com/QW-Group/ezquake-source/pull/1375) is in it's only needed with `vid_framebuffer` 0 or 1.

## ezQuake
None of this holds the menu up.

| PR | What | 1 January |
|---|---|---|
| [#1332](https://github.com/QW-Group/ezquake-source/pull/1332) | MenuQC | in |
| [#1336](https://github.com/QW-Group/ezquake-source/pull/1336) | restore a minimised fullscreen window on Windows | in |
| [#1373](https://github.com/QW-Group/ezquake-source/pull/1373), [#1374](https://github.com/QW-Group/ezquake-source/pull/1374), [#1420](https://github.com/QW-Group/ezquake-source/pull/1420) | stereo files and channels for a menu's sounds | in |
| [#1413](https://github.com/QW-Group/ezquake-source/pull/1413) | `openurl`. The menu uses it (`WebOpen` in `state.qc`), and copies the address where it's missing | in |
| [#1338](https://github.com/QW-Group/ezquake-source/pull/1338) | `raisewindow`, for when a match is found | open |
| [#1340](https://github.com/QW-Group/ezquake-source/pull/1340) | the server's and the players' data for a menu | open |
| [#1375](https://github.com/QW-Group/ezquake-source/pull/1375) | `gl_gamma` and `gl_contrast` off the HUD and the menu | open |
| [#1411](https://github.com/QW-Group/ezquake-source/pull/1411) | the map behind a menu, from the menu's camera | open |
| [#1421](https://github.com/QW-Group/ezquake-source/pull/1421) | `uri_get` with a saved sign-in, so the menu needn't keep its own in the game folder | open |
| [#1422](https://github.com/QW-Group/ezquake-source/pull/1422) | ask before `openurl` opens a link | open |

**The camera behind the board** (`FlyCam` in `intro.qc`) uses #1411. If the server sends `match.qc`, that flies it. Otherwise the menu does, and
an ezQuake without #1411 shows the still. `fly.qc` holds each map's flight; its sixth number is how far ahead the camera may glide.
New maps: `tools/genfly.py <bsp>`.

## Traps
**ezQuake**
- `cvar_set` from a menu is refused for many cvars, without a word. Use `CvarPut`, which goes through the console.
- `m_draw` isn't run while the window is minimised. Answers from the web still come, so what must happen then belongs there.
- With the menu open `m_state` is `m_none`: ezQuake's own scoreboard is drawn beneath it.
- A server module's `cvar_set` refuses quotes and newlines, without a word. Lists are split with a backslash.
- `localsound` is never louder than the file. `playvol` is, but strict rulesets refuse it: see `SndGo` in `ui.qc`.
- Transparent pictures without a colour get their transparency twice. The menu reckons with it.
- A script error unloads the whole menu. `menu_restart` loads it again.

**QuakeC (fteqcc)**
- `s != "x"` gives strcmp's difference, not 0 or 1. `a && b ? x : y` is read as `a && (b ? x : y)`; `tools/parens.py` catches it.
- Locals are static. A global `float x = 0.02;` is a constant, write `var float`. At most 8 parameters.
- Numbers are 32-bit floats: ids over 16.7 million and clock times in seconds don't fit. That's why the server sends `<field>_in`.
- Some 56,500 of 65,535 global slots are used. Go easy on big tables.
- No loop may be steered by a number from the server without a cap: `review/rig/loops.py` finds them.
