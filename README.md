# qwl-menuqc

The QWLeague client as a menu in a stock ezQuake: one `menu.dat` (QuakeC, run by ezQuake's MenuQC) with what QWLeague's
own client has. Queue, ready check, map vote, the series, results, ladder, clans, tournaments, shop, clips, settings.
One file for every platform, and no changes to ezQuake.

It's modelled on [niQQe](https://github.com/niQQe)'s QWLeague client, page by page and sound by sound. He and the others made
the original, its look and the league itself. This is a rebuild of it for the ezQuake people already have.

**State:** the menu works and is tested locally. It can't sign in on `qwleague.com` yet: the site needs an API for it, and that's
up for review. Nothing is released. See [STATUS.md](STATUS.md).

## Needs
- An ezQuake with MenuQC, from 28 December 2026 or later. That will be 3.7; the released 3.6.9 is too old.
- The art, models and sounds (about 400 MB). They're QWLeague's, all rights reserved, and aren't in this repo: see their
  [ART-LICENSE.md](https://github.com/niQQe/ezquake-qwleague/blob/dev/ART-LICENSE.md). The menu uses the art with their OK (1 January 2027).
- `+pr_enable_uriget 1` on ezQuake's command line, so the menu may talk to the site.

## Read

| | |
|---|---|
| [STATUS.md](STATUS.md) | what's done, what's left, what's decided, and the traps in MenuQC and QuakeC |
| [docs/SETUP.md](docs/SETUP.md) | building, the local servers, the tests |
| [docs/DIFFERENCES.md](docs/DIFFERENCES.md) | where the menu differs from the original, and why |
| [docs/ORB.md](docs/ORB.md) | orb mode in a stock ezQuake |
| [AGENTS.md](AGENTS.md) | the rules for working here, for people and agents |

## Folders

| | |
|---|---|
| `menu/src` | the menu, about 50 QuakeC files |
| `menu/csqc` | `match.qc`: a small client module a match server can send, optional. `preview.qc`: the preview in SET UP |
| `tools` | building, packing, art and sound tools, whole match flows |
| `review/rig` | the test rig: comparisons with the original, broken answers, random clicks |
| `docs/testserver` | KTX patches for the local test server |

## Build

    tools/build.sh        # menu/menu.dat; needs fteqcc as tools/fteqcc64
    tools/build-csqc.sh   # the two client modules

The scripts expect the repo at `~/qwl-menuqc`.

## Licence
GPL-2.0, see [LICENSE](LICENSE), as ezQuake and the client it's modelled on. It covers the code. QWLeague's art, sounds, name and logo aren't ours to license.
