# Setting it up

A clone is enough to read and change the menu, and with fteqcc to build it. The tests need more: they start real clients against a local
QWLeague server. All of it lives in `~/qwl-menuqc`, beside what's in git, and the scripts have that path in them. Linux, or WSL2 on Windows.

| Folder | What | From |
|---|---|---|
| `tools/fteqcc64` | the QuakeC compiler | [FTE](https://www.fteqw.org/), or build it from [its source](https://github.com/fte-team/fteqw) |
| `ezquake-master/` | the official ezQuake | clone and build |
| `ezquake-dbgm/` | the same with prints and commands on stdin | `review/rig/dbg-master.patch` |
| `brain/` | QWLeague's API and site, with the menu's endpoints | QWLeague's repo, **private** |
| `fork/` | the original client, for comparisons only | QWLeague's, **private** |
| `run/art/` | art and sounds, some of it made from the original's with `tools/bake*` | the original client |
| `run/base-menu/` | the Quake folder the menu is tried in | |
| `run/data/` | a local test database with made-up players | `tools/seed.py`, `tools/mkuser.py` |
| `run/sv/` | a local match server (mvdsv and KTX) | |

So without access to QWLeague's repos you can build the menu, but not run the rig.

## Build and try
Take the lock for everything here: `flock ~/qwl-menuqc/run/rig.lock …`, see [AGENTS.md](../AGENTS.md).

| What | Command | Time |
|---|---|---|
| Build the menu | `tools/build.sh` | seconds |
| Build the client modules | `tools/build-csqc.sh` | seconds |
| Build the one with prints, for comparisons. After `build.sh` | `python3 review/rig/dumpmenu.py` | seconds |
| Pack it to `run/dist/qwl.pk3` | `tools/pack.sh` | seconds |
| Try it yourself, with made-up opponents. Opens a window | `tools/play.sh 1on1` | |
| Start the local API (port 8001), which the rig needs | `run/api.sh` | |
| Nine whole match flows → `run/all-<flow>.log` | `ENG=ezquake-master LANES=3 tools/all.sh` | 6 min |
| 45 smaller checks → `run/group/` | `review/rig/group.sh` | 12 min |
| Every page, tab and box | `python3 review/rig/walk.py` | 2 min |
| Every button, with real presses | `review/rig/mtdeep.py`, `mtpress.py`, `mtrest.py`, `mtset.py` | |
| A page, ours against the original's | `python3 review/rig/dumps.py ladder`, then `dumpdiff.py ladder` | |
| Broken answers | `review/rig/fuzz.sh <seed> neg count …` | 1 min a kind |
| A broken match state | `review/rig/r.sh 8590 statefuzz.py <seed>` | 2 min |
| Random clicks | `review/rig/monkey.sh 75 <seed> …` | |
| Gamma, with a real config | `python3 review/rig/gamma.py <config.cfg>` | 1 min |
| The package on its own | `python3 review/rig/pk3only.py` | 1 min |
| Functions no test has reached | `python3 review/rig/cov.py` | |

The player in the test database is Blaze, with the password quake123. It exists nowhere else.

### Windows, against a test server of its own
`tools/winplay.sh`, run from WSL, starts an API (8003), the site (5173), QWLeague's real agent with its KTX, and made-up players whose places
bots take. Then it starts Quake from `C:\qwl-test` (`QWLTEST` changes the folder), and stops it all when that's closed. A map is 2 minutes,
`MINUTES` changes it. Logs: `run/devsrv/logs/`. With `--no-client` it only starts the server.

- The folder holds an official ezQuake as `ezquake-qwltest.exe`, and `qw\qwl.pk3`.
- `qw\autoexec.cfg` sets `qwl_api`. A config that's loaded resets what's only on the command line.
- `run/devsrv/` holds the agent and an nQuakesv with QWLeague's KTX at 67dca1db plus `docs/testserver/ktx-bots.patch` (bots count as
  players, for the test only) and `ktx-ready.patch` (the warmup, the countdown, who's ready and the orb, told to the menu).
